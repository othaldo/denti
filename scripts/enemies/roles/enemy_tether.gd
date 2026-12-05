class_name EnemyTether
extends EnemyRole

const THREAD := Color(0.84, 1.0, 0.94)
const THREAD_EDGE := Color(0.09, 0.29, 0.27, 0.92)
const SLACK := Color(0.68, 0.90, 0.82, 0.55)

var partner_ref: WeakRef
var pair_key := ""
var leader := false
var axis_angle := 0.0
var sweep_phase := 0.0
var hit_cooldown := 0.0


func partner() -> Enemy:
	var other := partner_ref.get_ref() as Enemy if partner_ref != null else null
	return other if other != null and other.is_targetable() else null


static func link(first: Enemy, second: Enemy) -> void:
	if not is_instance_valid(second) or first == second or first.target != second.target:
		return
	var a := first.role as EnemyTether
	var b := second.role as EnemyTether
	if a == null or b == null or not first.is_targetable() or not second.is_targetable() or a.partner() == second:
		return
	a.detach(first)
	b.detach(second)
	a.pair_key = Crypto.new().generate_random_bytes(16).hex_encode()
	b.pair_key = a.pair_key
	a.leader = true
	a.axis_angle = (first.global_position - second.global_position).angle()
	a.sweep_phase = 0.0
	a.hit_cooldown = 0.0
	_attach(first, second, a, b)


static func _attach(first: Enemy, second: Enemy, a: EnemyTether, b: EnemyTether) -> void:
	a.partner_ref = weakref(second)
	b.partner_ref = weakref(first)
	first.queue_redraw()
	second.queue_redraw()


func detach(enemy: Enemy) -> void:
	var other := partner_ref.get_ref() as Enemy if partner_ref != null else null
	_clear_link()
	enemy.queue_redraw()
	if other != null:
		var mate := other.role as EnemyTether
		mate._clear_link()
		other.queue_redraw()


func _clear_link() -> void:
	partner_ref = null
	pair_key = ""
	leader = false


func on_death(enemy: Enemy) -> void:
	detach(enemy)


func step(enemy: Enemy, delta: float) -> bool:
	var other := partner()
	if other == null:
		return false
	var active := other.rush_time <= 0.0
	var driver := self if leader else other.role as EnemyTether
	var data := enemy.data
	if leader:
		hit_cooldown = maxf(hit_cooldown - delta, 0.0)
		if active:
			var turn := deg_to_rad(data.tether_rotation_degrees) * delta
			axis_angle = fposmod(axis_angle + turn, TAU)
			sweep_phase = fposmod(sweep_phase + turn, TAU)
	var axis := Vector2.from_angle(driver.axis_angle)
	# Swing the midpoint across Denti; the axis also turns, so stepping off
	# one side of the thread keeps working as the spools circle the player.
	var centre := enemy.target.global_position + axis.orthogonal() * (cos(driver.sweep_phase) * data.tether_sweep_offset)
	var side := 1.0 if leader else -1.0
	var reach := minf(data.tether_orbit_radius, data.tether_max_length * 0.5)
	var destination := centre + axis * (side * reach)
	enemy.global_position = enemy.global_position.move_toward(destination, enemy._movement_speed() * data.tether_move_factor * delta)
	enemy.confine_to_arena()
	if leader and active and hit_cooldown <= 0.0 and _taut(enemy, other):
		_try_hit(enemy, other)
	if not enemy.markers_batched:
		(enemy if leader else other).queue_redraw()
	return true


func _taut(enemy: Enemy, other: Enemy) -> bool:
	var limit := enemy.data.tether_max_length
	return enemy.rush_time <= 0.0 and other.rush_time <= 0.0 and enemy.global_position.distance_squared_to(other.global_position) <= limit * limit


func _try_hit(enemy: Enemy, other: Enemy) -> void:
	var player := enemy.target
	var start := enemy.global_position
	var end := other.global_position
	var nearest := Geometry2D.get_closest_point_to_segment(player.global_position, start, end)
	var radius := enemy.data.tether_contact_radius
	var during_dash := player.swept_dash_this_frame()
	if nearest.distance_squared_to(player.global_position) > radius * radius:
		if not during_dash or Geometry2D.segment_intersects_segment(start, end, player.motion_start, player.motion_end) == null:
			return
	hit_cooldown = enemy.data.tether_hit_cooldown
	var damage := enemy.data.tether_damage * WaveController.enemy_damage_multiplier(enemy.data, enemy.spawn_wave) * enemy.difficulty.damage_factor(enemy.spawn_wave)
	player.take_contact_hit(damage, [], during_dash, &"floss_tether", enemy)


func draw_overlay(enemy: Enemy) -> void:
	if enemy.markers_batched or not leader:
		return
	var other := partner()
	if other == null:
		return
	var end := enemy.to_local(other.global_position)
	if _taut(enemy, other):
		enemy.draw_line(Vector2.ZERO, end, THREAD_EDGE, 7.0, true)
		enemy.draw_line(Vector2.ZERO, end, THREAD, 3.0, true)
	else:
		var bend := _slack_midpoint(Vector2.ZERO, end)
		enemy.draw_line(Vector2.ZERO, bend, SLACK, 2.0, true)
		enemy.draw_line(bend, end, SLACK, 2.0, true)


func collect_thread(enemy: Enemy, batch: CanvasShapeBatch) -> void:
	if not leader:
		return
	var other := partner()
	if other == null:
		return
	var start := enemy.position
	var end := enemy.spatial_index.to_local(other.global_position)
	if _taut(enemy, other):
		batch.line(start, end, THREAD_EDGE, 7.0)
		batch.line(start, end, THREAD, 3.0)
	else:
		var bend := _slack_midpoint(start, end)
		batch.line(start, bend, SLACK, 2.0)
		batch.line(bend, end, SLACK, 2.0)


static func _slack_midpoint(start: Vector2, end: Vector2) -> Vector2:
	return start.lerp(end, 0.5) + Vector2.DOWN * minf(start.distance_to(end) * 0.15, 75.0)


func save_data() -> Dictionary:
	if pair_key.is_empty():
		return {}
	if leader:
		return {"pair_key": pair_key, "leader": true, "axis_angle": axis_angle, "sweep_phase": sweep_phase, "hit_cooldown": hit_cooldown}
	return {"pair_key": pair_key}


func restore(enemy: Enemy, saved: Dictionary) -> void:
	detach(enemy)
	pair_key = str(saved.get("pair_key", ""))
	leader = bool(saved.get("leader", false))
	axis_angle = float(saved.get("axis_angle", 0.0))
	sweep_phase = float(saved.get("sweep_phase", 0.0))
	hit_cooldown = clampf(float(saved.get("hit_cooldown", 0.0)), 0.0, enemy.data.tether_hit_cooldown)


## Run after all enemies have been restored. Orphaned spools resume pursuit.
static func relink(enemies: Array) -> void:
	var unmatched: Dictionary[String, Enemy] = {}
	for node in enemies:
		var enemy := node as Enemy
		if enemy == null or not enemy.is_targetable():
			continue
		var tether := enemy.role as EnemyTether
		if tether == null or tether.pair_key.is_empty() or tether.partner() != null:
			continue
		var other: Enemy = unmatched.get(tether.pair_key)
		if other == null:
			unmatched[tether.pair_key] = enemy
		else:
			var other_tether := other.role as EnemyTether
			if enemy.target == other.target and tether.leader != other_tether.leader:
				_attach(enemy, other, tether, other_tether)
				unmatched.erase(tether.pair_key)
			else:
				tether.detach(enemy)
	for enemy in unmatched.values():
		(enemy.role as EnemyTether).detach(enemy)
