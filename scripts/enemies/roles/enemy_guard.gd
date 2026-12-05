class_name EnemyGuard
extends EnemyRole

const SHIELD_COLOR := Color(0.22, 0.90, 0.69, 0.89)
const MAX_REDUCTION := 0.75

var pulse_timer := 0.0


func step(enemy: Enemy, delta: float) -> bool:
	var data := enemy.data
	pulse_timer -= delta
	if pulse_timer <= 0.0:
		pulse_timer = data.guard_aura_interval
		var at := enemy.global_position
		var allies := enemy.spatial_index.in_circle(at, data.guard_aura_radius, false, false) if enemy.spatial_index != null \
			else EnemySpatialIndex.circle(enemy.get_tree(), null, at, data.guard_aura_radius, false)
		for ally in allies:
			if ally != enemy and not (ally.data.is_elite or ally.data.is_boss or ally.data.is_boss_objective):
				ally.apply_guard_aura(data.guard_aura_reduction, data.guard_aura_duration)
	var player_at := enemy.target.global_position
	var away := player_at.direction_to(enemy.global_position)
	if away.is_zero_approx():
		away = Vector2.RIGHT
	var destination := player_at + away * data.guard_standoff
	enemy.global_position = enemy.global_position.move_toward(destination, enemy._movement_speed() * delta)
	enemy.confine_to_arena()
	return true


func draw_overlay(enemy: Enemy) -> void:
	CombatDrawCache.arc(enemy, Vector2.ZERO, enemy.data.guard_aura_radius, 0.0, TAU, 48, Color(SHIELD_COLOR, 0.28), 2.0)


func save_data() -> Dictionary:
	return {"pulse_timer": pulse_timer}


func restore(enemy: Enemy, saved: Dictionary) -> void:
	pulse_timer = clampf(float(saved.get("pulse_timer", 0.0)), 0.0, enemy.data.guard_aura_interval)
