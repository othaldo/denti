class_name WaveSpawner
extends Node2D
## Places theme events and hordes in formations (docs/WAVE_THEMES.md).
## Spawns outside the view arrive at once; spawns inside the view are announced
## by a marker first, stampede rows by their lanes, so nothing appears unseen
## on top of Denti. Pending announcements are part of the run save.

const SPAWN_WARNING := 0.9
const STAMPEDE_WARNING := 1.15
const SCATTER_STAGGER := 0.35
## Ring radius relative to the smaller half of the view.
const RING_VIEW_FRACTION := 0.8
## Opening of the ring, centered on a random angle.
const RING_GAP := deg_to_rad(62.0)
const CLUSTER_DISTANCE := Vector2(270.0, 380.0)
const PAIR_DISTANCE := 290.0
const MIN_PLAYER_DISTANCE := 170.0
const SCATTER_MIN_DISTANCE := 230.0
const VIEW_INSET := 56.0
const LANE_SPACING := 96.0
const LANE_MEMBER_SPACING := 2.8
const LANE_HALF_WIDTH := 30.0
const MAX_LANES := 3
const SPAWN_COLOR := Color(0.62, 0.2, 0.55)
const LANE_COLOR := Color(1.0, 0.42, 0.3)

class Pending:
	var data: EnemyData
	var at := Vector2.ZERO
	var time := 0.0
	var total := 0.0
	var rush_direction := Vector2.ZERO
	var rush_distance := 0.0
	var rush_factor := 1.0
	## Members with the same pair key are tethered once both exist.
	var pair := -1

var game: Node
var pending: Array[Pending] = []
var lanes: Array[Dictionary] = []
var next_pair_key := 0
var _pairs_waiting: Dictionary = {}


func _ready() -> void:
	z_index = 2
	z_as_relative = false


func clear() -> void:
	pending.clear()
	lanes.clear()
	_pairs_waiting.clear()
	queue_redraw()


func spawn_event(event: WaveEventData, roster: Array[EnemyData]) -> void:
	if roster.is_empty():
		return
	_place(event.formation, roster, event.rush_speed_factor)


## A big horde picks one of the plain formations; late hordes may encircle.
func spawn_horde(data: EnemyData, count: int, wave_number: int) -> void:
	var roster: Array[EnemyData] = []
	for _index in count:
		roster.append(data)
	var options: Array[int] = [WaveEventData.Formation.EDGE_LINE, WaveEventData.Formation.PINCER]
	if wave_number >= 6:
		options.append(WaveEventData.Formation.RING)
	_place(options.pick_random(), roster)


func _place(formation: int, roster: Array[EnemyData], rush_factor: float = 2.2) -> void:
	match formation:
		WaveEventData.Formation.PINCER: _pincer(roster)
		WaveEventData.Formation.RING: _ring(roster)
		WaveEventData.Formation.STAMPEDE: _stampede(roster, rush_factor)
		WaveEventData.Formation.CLUSTER: _cluster(roster)
		WaveEventData.Formation.SCATTER: _scatter(roster)
		WaveEventData.Formation.PAIRS: _pairs(roster)
		_: _edge_line(roster, game._spawn_edge())
	# Spawns outside the view arrive right away.
	_release()
	queue_redraw()


# --- Formations -------------------------------------------------------------

func _edge_line(roster: Array[EnemyData], edge: int, along_from: float = 0.0, along_to: float = 1.0) -> void:
	var center: Vector2 = game._spawn_position(edge)
	var view := view_rect()
	var horizontal := edge % 2 == 0
	var span := view.size.x if horizontal else view.size.y
	var spacing := _spacing(roster)
	var per_row := maxi(floori(span * (along_to - along_from) / spacing), 1)
	var row_center := (view.position.x if horizontal else view.position.y) + span * (along_from + along_to) * 0.5
	if along_from == 0.0 and along_to == 1.0:
		row_center = center.x if horizontal else center.y
	var outward := Vector2(0.0, -1.0) if edge == 0 else (Vector2(1.0, 0.0) if edge == 1 else (Vector2(0.0, 1.0) if edge == 2 else Vector2(-1.0, 0.0)))
	for index in roster.size():
		var row := index / per_row
		var slot := index % per_row
		var in_row := mini(per_row, roster.size() - row * per_row)
		var along := row_center + (float(slot) - float(in_row - 1) * 0.5) * spacing
		var at := Vector2(along, center.y) if horizontal else Vector2(center.x, along)
		at += outward * float(row) * spacing
		_queue(roster[index], at)


func _pincer(roster: Array[EnemyData]) -> void:
	var edges: Array[int] = game._open_spawn_edges()
	var pair: Array[int] = []
	for candidate in [Vector2i(1, 3), Vector2i(0, 2)]:
		if edges.has(candidate.x) and edges.has(candidate.y):
			pair = [candidate.x, candidate.y]
			break
	var half := roster.size() / 2
	var first: Array[EnemyData] = roster.slice(0, roster.size() - half)
	var second: Array[EnemyData] = roster.slice(roster.size() - half)
	if pair.is_empty():
		# Only one side is open: both halves come from it, at its two ends.
		var edge: int = game._spawn_edge()
		_edge_line(first, edge, 0.0, 0.45)
		_edge_line(second, edge, 0.55, 1.0)
		return
	if randf() < 0.5:
		pair.reverse()
	_edge_line(first, pair[0])
	_edge_line(second, pair[1])


func _ring(roster: Array[EnemyData]) -> void:
	var view := view_rect()
	var center := player_position()
	var radius := minf(view.size.x, view.size.y) * 0.5 * RING_VIEW_FRACTION
	var gap_at := randf() * TAU
	var arc := TAU - RING_GAP
	for index in roster.size():
		var angle := gap_at + RING_GAP * 0.5 + arc * (float(index) + 0.5) / float(roster.size())
		_queue(roster[index], center + Vector2.RIGHT.rotated(angle) * radius)


func _stampede(roster: Array[EnemyData], rush_factor: float) -> void:
	var view := view_rect()
	var center := player_position()
	var horizontal := randf() < 0.6 if view.size.x >= view.size.y else randf() < 0.4
	var heading := 1.0 if randf() < 0.5 else -1.0
	var lane_count := clampi(ceili(float(roster.size()) / 5.0), 1, MAX_LANES)
	var direction := Vector2(heading, 0.0) if horizontal else Vector2(0.0, heading)
	var across := view.size.x if horizontal else view.size.y
	# One lane runs through Denti; the others flank it.
	var offsets: Array[float] = []
	for lane in lane_count:
		offsets.append((float(lane) - float(lane_count - 1) * 0.5) * LANE_SPACING + randf_range(-20.0, 20.0))
	var start_line := (view.position.x if heading > 0.0 else view.end.x) if horizontal else (view.position.y if heading > 0.0 else view.end.y)
	start_line -= heading * game.SPAWN_PADDING
	var spacing := _spacing(roster)
	for index in roster.size():
		var lane := index % lane_count
		var depth := index / lane_count
		var cross := (center.y if horizontal else center.x) + offsets[lane]
		var along := start_line - heading * float(depth) * spacing * LANE_MEMBER_SPACING * 0.5
		var at := Vector2(along, cross) if horizontal else Vector2(cross, along)
		var entry := _queue(roster[index], at, STAMPEDE_WARNING, true)
		entry.rush_direction = direction
		entry.rush_distance = across + game.SPAWN_PADDING * 2.0 + float(depth) * spacing * LANE_MEMBER_SPACING * 0.5
		entry.rush_factor = rush_factor
	for lane in lane_count:
		var cross := (center.y if horizontal else center.x) + offsets[lane]
		var from := Vector2(start_line, cross) if horizontal else Vector2(cross, start_line)
		lanes.append({"from": from, "to": from + direction * (across + game.SPAWN_PADDING * 2.0), "time": STAMPEDE_WARNING, "total": STAMPEDE_WARNING})


func _cluster(roster: Array[EnemyData]) -> void:
	var anchor := _point_in_view(randf_range(CLUSTER_DISTANCE.x, CLUSTER_DISTANCE.y))
	var spacing := _spacing(roster) * 0.8
	for index in roster.size():
		# Sunflower spiral: tight, even and without overlaps.
		var angle := float(index) * 2.39996
		var distance := spacing * 0.75 * sqrt(float(index))
		_queue(roster[index], anchor + Vector2.RIGHT.rotated(angle) * distance)


func _scatter(roster: Array[EnemyData]) -> void:
	for index in roster.size():
		var at := _point_in_view(SCATTER_MIN_DISTANCE, true)
		_queue(roster[index], at, SPAWN_WARNING + randf() * SCATTER_STAGGER)


func _pairs(roster: Array[EnemyData]) -> void:
	var center := player_position()
	var index := 0
	while index + 1 < roster.size():
		var axis := Vector2.RIGHT.rotated(randf() * PI)
		var key := next_pair_key
		next_pair_key += 1
		_queue(roster[index], center + axis * PAIR_DISTANCE).pair = key
		_queue(roster[index + 1], center - axis * PAIR_DISTANCE).pair = key
		index += 2
	if index < roster.size():
		_scatter(roster.slice(index))


# --- Queue, countdown and spawning -----------------------------------------

func _queue(data: EnemyData, at: Vector2, warning: float = SPAWN_WARNING, force_warning: bool = false) -> Pending:
	var entry := Pending.new()
	entry.data = data
	entry.at = _safe_point(at)
	var visible := view_rect().grow(-8.0).has_point(entry.at)
	entry.time = warning if visible or force_warning else 0.0
	entry.total = entry.time
	pending.append(entry)
	return entry


func _process(delta: float) -> void:
	if pending.is_empty() and lanes.is_empty():
		return
	for lane in lanes:
		lane.time = float(lane.time) - delta
	var live_lanes: Array[Dictionary] = []
	for lane in lanes:
		if float(lane.time) > 0.0:
			live_lanes.append(lane)
	lanes = live_lanes
	for entry in pending:
		entry.time -= delta
	_release()
	queue_redraw()


func _release() -> void:
	var due: Array[Pending] = []
	var waiting: Array[Pending] = []
	for entry in pending:
		if entry.time <= 0.0: due.append(entry)
		else: waiting.append(entry)
	if due.is_empty():
		return
	pending = waiting
	for entry in due:
		var enemy: Enemy = game.spawn_wave_enemy(entry.data, entry.at)
		if enemy == null:
			continue
		if entry.rush_direction != Vector2.ZERO:
			var speed := maxf(enemy.move_speed * entry.rush_factor, 1.0)
			enemy.begin_rush(entry.rush_direction, entry.rush_factor, entry.rush_distance / speed)
		if entry.pair >= 0:
			var partner: Enemy = _pairs_waiting.get(entry.pair)
			if is_instance_valid(partner) and partner.health > 0.0:
				_pairs_waiting.erase(entry.pair)
				enemy.link_tether(partner)
			else:
				_pairs_waiting[entry.pair] = enemy
	queue_redraw()


# --- Geometry helpers -------------------------------------------------------

func view_rect() -> Rect2:
	var half: Vector2 = game.get_viewport_rect().size * 0.5
	return Rect2(game._view_center() - half, half * 2.0)


func player_position() -> Vector2:
	return game.player.global_position


func _spacing(roster: Array[EnemyData]) -> float:
	var radius := 14.0
	for data in roster:
		radius = maxf(radius, data.radius)
	return radius * 2.6


## A random point in the view at least `min_distance` from Denti.
func _point_in_view(min_distance: float, anywhere: bool = false) -> Vector2:
	var view := view_rect().grow(-VIEW_INSET)
	var center := player_position()
	var best := center
	var best_distance := -1.0
	for _attempt in 10:
		var at: Vector2
		if anywhere:
			at = Vector2(randf_range(view.position.x, view.end.x), randf_range(view.position.y, view.end.y))
		else:
			at = center + Vector2.RIGHT.rotated(randf() * TAU) * min_distance
			at = Vector2(clampf(at.x, view.position.x, view.end.x), clampf(at.y, view.position.y, view.end.y))
		at = game.arena.clamp_inside(at, DentiArena.SPAWN_MARGIN)
		var distance := at.distance_to(center)
		if distance >= min_distance:
			return at
		if distance > best_distance:
			best = at
			best_distance = distance
	return best


## Inside the arena and never right on top of Denti.
func _safe_point(at: Vector2) -> Vector2:
	at = game.arena.clamp_inside(at, DentiArena.SPAWN_MARGIN)
	var center := player_position()
	if at.distance_squared_to(center) < MIN_PLAYER_DISTANCE * MIN_PLAYER_DISTANCE:
		var away := center.direction_to(at) if not at.is_equal_approx(center) else Vector2.RIGHT.rotated(randf() * TAU)
		at = game.arena.clamp_inside(center + away * MIN_PLAYER_DISTANCE, DentiArena.SPAWN_MARGIN)
	return at


# --- Telegraphs ---------------------------------------------------------------

func _draw() -> void:
	for lane in lanes:
		var progress := 1.0 - clampf(float(lane.time) / maxf(float(lane.total), 0.01), 0.0, 1.0)
		var from: Vector2 = lane.from
		var to: Vector2 = lane.to
		var direction := from.direction_to(to)
		var side := direction.orthogonal() * LANE_HALF_WIDTH
		var band := PackedVector2Array([from + side, to + side, to - side, from - side])
		draw_colored_polygon(band, Color(LANE_COLOR, 0.10 + 0.14 * progress))
		draw_line(from + side, to + side, Color(LANE_COLOR, 0.55), 2.0)
		draw_line(from - side, to - side, Color(LANE_COLOR, 0.55), 2.0)
		# Chevrons travel along the lane in the rush direction.
		var length := from.distance_to(to)
		var step := 110.0
		var shift := fmod(progress * step * 2.0, step)
		var at := shift
		while at < length:
			var tip := from + direction * at
			var back := direction * -18.0
			draw_polyline(PackedVector2Array([tip + back + side * 0.5, tip, tip + back - side * 0.5]), Color(LANE_COLOR, 0.75), 4.0)
			at += step
	for entry in pending:
		if entry.total <= 0.0 or entry.rush_direction != Vector2.ZERO:
			continue
		var progress := 1.0 - clampf(entry.time / entry.total, 0.0, 1.0)
		var radius := entry.data.radius
		# A closing ring and a growing core: "something emerges here".
		draw_circle(entry.at, radius * (0.35 + 0.65 * progress), Color(SPAWN_COLOR, 0.18 + 0.22 * progress))
		draw_arc(entry.at, radius * (2.2 - 1.1 * progress), 0.0, TAU, 28, Color(SPAWN_COLOR, 0.55 + 0.4 * progress), 3.0)
		if entry.pair >= 0:
			draw_arc(entry.at, radius * 0.6, 0.0, TAU, 16, Color(0.75, 1.0, 0.9, 0.8), 2.0)


# --- Save / resume ------------------------------------------------------------

func save_data() -> Dictionary:
	var entries: Array[Dictionary] = []
	for entry in pending:
		entries.append({"type": entry.data.resource_path, "at": SnapshotValues.vector_data(entry.at), "time": entry.time, "total": entry.total,
			"rush_direction": SnapshotValues.vector_data(entry.rush_direction), "rush_distance": entry.rush_distance, "rush_factor": entry.rush_factor, "pair": entry.pair})
	var saved_lanes: Array[Dictionary] = []
	for lane in lanes:
		saved_lanes.append({"from": SnapshotValues.vector_data(lane.from), "to": SnapshotValues.vector_data(lane.to), "time": lane.time, "total": lane.total})
	return {"pending": entries, "lanes": saved_lanes, "next_pair_key": next_pair_key}


func restore(saved: Dictionary) -> void:
	clear()
	next_pair_key = maxi(int(saved.get("next_pair_key", 0)), 0)
	for raw in saved.get("pending", []):
		if not raw is Dictionary:
			continue
		var data := EnemyCatalog.by_path(str(raw.get("type", "")))
		if data == null:
			continue
		var entry := Pending.new()
		entry.data = data
		entry.at = SnapshotValues.read_vector(raw.get("at", [0.0, 0.0]))
		entry.total = clampf(float(raw.get("total", SPAWN_WARNING)), 0.0, 5.0)
		entry.time = clampf(float(raw.get("time", 0.0)), 0.0, entry.total)
		entry.rush_direction = SnapshotValues.read_vector(raw.get("rush_direction", [0.0, 0.0]))
		entry.rush_distance = maxf(float(raw.get("rush_distance", 0.0)), 0.0)
		entry.rush_factor = clampf(float(raw.get("rush_factor", 1.0)), 0.1, 6.0)
		entry.pair = int(raw.get("pair", -1))
		pending.append(entry)
	for raw in saved.get("lanes", []):
		if raw is Dictionary:
			lanes.append({"from": SnapshotValues.read_vector(raw.get("from", [0.0, 0.0])), "to": SnapshotValues.read_vector(raw.get("to", [0.0, 0.0])),
				"time": clampf(float(raw.get("time", 0.0)), 0.0, 5.0), "total": clampf(float(raw.get("total", STAMPEDE_WARNING)), 0.01, 5.0)})
	queue_redraw()
