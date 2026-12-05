class_name EnemySpatialIndex
extends Node2D

# Queries return live enemies passing the precise circle/segment hit test.
const CELL_SIZE := 128.0
var cells: Dictionary[Vector2i, Array] = {}
var membership: Dictionary[int, Vector2i] = {}
var bosses: Array[Enemy] = []
var maximum_radius: float = 0.0
var next_order: int = 0
var shadow_batch := EnemyShadowBatch.new()
var fuse_enemies: Array[Enemy] = []
var had_attack_visuals := false
var had_markers := false
var motion := EnemyMotion.new()
var warning_density := WarningVisualDensity.new()

func _ready() -> void:
	process_priority = 1
	set_process(not membership.is_empty())
	set_physics_process(not membership.is_empty())

func _physics_process(delta: float) -> void:
	motion.step(self, delta)

func _process(delta: float) -> void:
	var session := get_node_or_null(^"/root/GameSession")
	shadow_batch.show_normal_warnings = session == null or bool(session.get(&"enemy_warnings"))
	var has_attack_visuals := shadow_batch.update()
	warning_density.update(delta, shadow_batch.attack_enemies, shadow_batch.warning_count)
	for enemy in fuse_enemies:
		if (enemy.role as EnemyFuse).warning_visible(enemy):
			has_attack_visuals = true
			break
	var has_markers := not shadow_batch.markers.is_empty()
	if has_attack_visuals or had_attack_visuals or has_markers or had_markers:
		queue_redraw()
	had_attack_visuals = has_attack_visuals
	had_markers = has_markers

func _draw() -> void:
	draw_multimesh(shadow_batch.multimesh, shadow_batch.texture)
	# Draw telegraphs together below all sprites instead of alternating between
	# each enemy's primitive geometry and texture. No extra gameplay children.
	# Keep all faded fills together, then draw precise boundaries/timers above
	# them. This also avoids a primitive/rectangle batch switch per enemy.
	var fallback := WarningVisualDensity.FULL_SCALES if not warning_density.scales.is_empty() else WarningVisualDensity.NO_SCALES
	for priority in 2:
		for enemy in shadow_batch.attack_enemies:
			if enemy.health <= 0.0 or not enemy.visible or enemy.is_queued_for_deletion() or enemy.special_phase != Enemy.SpecialPhase.WARNING or enemy.data.is_boss != (priority == 1):
				continue
			draw_set_transform_matrix(enemy.transform)
			enemy.draw_warning_fill(self, enemy.transform, warning_density.scales.get(enemy.get_instance_id(), fallback))
	for enemy in shadow_batch.attack_enemies:
		if enemy.health <= 0.0 or not enemy.visible or enemy.is_queued_for_deletion():
			continue
		if enemy.special_phase != Enemy.SpecialPhase.COOLDOWN:
			draw_set_transform_matrix(enemy.transform)
			enemy.draw_attack_visuals(self, enemy.transform, WarningVisualDensity.NO_SCALES, false)
	for enemy in fuse_enemies:
		var fuse := enemy.role as EnemyFuse
		if fuse.warning_visible(enemy):
			fuse.draw_warning(enemy, self, enemy.transform, enemy.modulate * enemy.self_modulate)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	# Status markers of all enemies in two or three batched commands instead
	# of breaking the sprite batch on every marked enemy.
	shadow_batch.markers.draw(self)

func register(enemy: Enemy) -> void:
	var id := enemy.get_instance_id()
	if membership.has(id):
		return
	enemy.spatial_order = next_order
	next_order += 1
	maximum_radius = maxf(maximum_radius, enemy.hit_radius())
	var cell := _cell(enemy.position)
	membership[id] = cell
	motion.register(enemy, cell)
	if not cells.has(cell):
		cells[cell] = []
	cells[cell].append(enemy)
	shadow_batch.enemies.append(enemy)
	if enemy.role is EnemyFuse:
		fuse_enemies.append(enemy)
	enemy.markers_batched = true
	enemy.queue_redraw()
	warning_density.invalidate()
	set_process(true)
	set_physics_process(true)
	queue_redraw()
	if enemy.data.is_boss:
		bosses.append(enemy)

func update(enemy: Enemy) -> void:
	var id := enemy.get_instance_id()
	if not membership.has(id):
		return
	var cell := _cell(enemy.position)
	motion.track(enemy, cell)
	var previous := membership[id]
	if cell == previous:
		return
	_remove_from_cell(enemy, previous)
	membership[id] = cell
	if not cells.has(cell):
		cells[cell] = []
	cells[cell].append(enemy)

func unregister(enemy: Enemy) -> void:
	var id := enemy.get_instance_id()
	if membership.has(id):
		motion.unregister(enemy)
		_remove_from_cell(enemy, membership[id])
		membership.erase(id)
	bosses.erase(enemy)
	shadow_batch.enemies.erase(enemy)
	shadow_batch.attack_enemies.erase(enemy)
	if enemy.role is EnemyFuse:
		fuse_enemies.erase(enemy)
	if enemy.markers_batched:
		enemy.markers_batched = false
		enemy.queue_redraw()
	warning_density.invalidate()
	queue_redraw()
	if membership.is_empty():
		warning_density.update(0.0, shadow_batch.enemies, 0)
		maximum_radius = 0.0
		next_order = 0
		shadow_batch.multimesh.visible_instance_count = 0
		set_process(false)
		set_physics_process(false)

func _remove_from_cell(enemy: Enemy, cell: Vector2i) -> void:
	cells[cell].erase(enemy)
	if cells[cell].is_empty():
		cells.erase(cell)

func _cell(at: Vector2) -> Vector2i:
	return Vector2i(floori(at.x / CELL_SIZE), floori(at.y / CELL_SIZE))

func in_circle(at: Vector2, radius: float, include_radius: bool = true, ordered: bool = true) -> Array[Enemy]:
	var padding := radius + (maximum_radius if include_radius else 0.0)
	var bounds := global_transform.affine_inverse() * Rect2(at - Vector2.ONE * padding, Vector2.ONE * padding * 2.0)
	var first := _cell(bounds.position)
	var last := _cell(bounds.end)
	var result: Array[Enemy] = []
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var cell := Vector2i(x, y)
			if not cells.has(cell):
				continue
			for enemy: Enemy in cells[cell]:
				var reach := radius + (enemy.hit_radius() if include_radius else 0.0)
				if at.distance_squared_to(enemy.global_position) <= reach * reach and enemy.is_targetable():
					result.append(enemy)
	if ordered: _sort(result)
	return result

func along_segment(start: Vector2, end: Vector2, radius: float, ordered: bool = true, excluded_ids: Array[int] = []) -> Array[Enemy]:
	var padding := Vector2.ONE * (radius + maximum_radius)
	var bounds := global_transform.affine_inverse() * Rect2(start.min(end) - padding, (end - start).abs() + padding * 2.0)
	var first := _cell(bounds.position)
	var last := _cell(bounds.end)
	var result: Array[Enemy] = []
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var cell := Vector2i(x, y)
			if not cells.has(cell):
				continue
			for enemy: Enemy in cells[cell]:
				if not enemy.is_targetable() or excluded_ids.has(enemy.get_instance_id()):
					continue
				var position_world := enemy.global_position
				var closest_point := Geometry2D.get_closest_point_to_segment(position_world, start, end)
				var reach := radius + enemy.hit_radius()
				if closest_point.distance_squared_to(position_world) <= reach * reach:
					result.append(enemy)
	if ordered:
		_sort(result)
	return result

## `excluded_ids` (instance id -> anything) skips several enemies at once.
func closest(at: Vector2, radius: float, include_radius: bool = true, excluded: Enemy = null, distance_origin: Vector2 = Vector2.INF, excluded_ids: Dictionary = {}) -> Enemy:
	var padding := radius + (maximum_radius if include_radius else 0.0)
	var bounds := Rect2(at - Vector2.ONE * padding, Vector2.ONE * padding * 2.0)
	var local_bounds := global_transform.affine_inverse() * bounds
	var first := _cell(local_bounds.position)
	var last := _cell(local_bounds.end)
	var origin := at if distance_origin == Vector2.INF else distance_origin
	var best_enemy: Enemy = null
	var best := INF
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var cell := Vector2i(x, y)
			if not cells.has(cell):
				continue
			for enemy: Enemy in cells[cell]:
				var position_world := enemy.global_position
				var reach := radius + (enemy.hit_radius() if include_radius else 0.0)
				var range_squared := at.distance_squared_to(position_world)
				if range_squared > reach * reach: continue
				var distance := range_squared if distance_origin == Vector2.INF else origin.distance_squared_to(position_world)
				if distance > best or (distance == best and best_enemy != null and enemy.spatial_order >= best_enemy.spatial_order): continue
				if enemy == excluded or excluded_ids.has(enemy.get_instance_id()) or not enemy.is_targetable(): continue
				best = distance
				best_enemy = enemy
	return best_enemy

func _sort(enemies: Array[Enemy]) -> void:
	# Preserve spawn order for tied targets and chained item effects.
	if enemies.size() > 1:
		enemies.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.spatial_order < b.spatial_order)

static func circle(tree: SceneTree, index: EnemySpatialIndex, at: Vector2, radius: float, include_radius: bool = true) -> Array[Enemy]:
	if is_instance_valid(index):
		return index.in_circle(at, radius, include_radius)
	var result: Array[Enemy] = []
	for enemy in _fallback(tree):
		var reach := radius + (enemy.hit_radius() if include_radius else 0.0)
		if at.distance_squared_to(enemy.global_position) <= reach * reach:
			result.append(enemy)
	return result

static func segment(tree: SceneTree, index: EnemySpatialIndex, start: Vector2, end: Vector2, radius: float, ordered: bool = true, excluded_ids: Array[int] = []) -> Array[Enemy]:
	if is_instance_valid(index):
		return index.along_segment(start, end, radius, ordered, excluded_ids)
	var result: Array[Enemy] = []
	for enemy in _fallback(tree):
		if excluded_ids.has(enemy.get_instance_id()):
			continue
		var closest_point := Geometry2D.get_closest_point_to_segment(enemy.global_position, start, end)
		var reach := radius + enemy.hit_radius()
		if closest_point.distance_squared_to(enemy.global_position) <= reach * reach:
			result.append(enemy)
	return result

static func nearest(tree: SceneTree, index: EnemySpatialIndex, at: Vector2, radius: float, include_radius: bool = true, excluded: Enemy = null, distance_origin: Vector2 = Vector2.INF) -> Enemy:
	if is_instance_valid(index):
		return index.closest(at, radius, include_radius, excluded, distance_origin)
	var origin := at if distance_origin == Vector2.INF else distance_origin
	var result: Enemy
	var best := INF
	for enemy in circle(tree, null, at, radius, include_radius):
		var distance := origin.distance_squared_to(enemy.global_position)
		if enemy != excluded and distance < best:
			best = distance
			result = enemy
	return result

static func _fallback(tree: SceneTree) -> Array[Enemy]:
	var result: Array[Enemy] = []
	for node in tree.get_nodes_in_group("enemies"):
		if node is Enemy and node.is_targetable():
			result.append(node)
	return result
