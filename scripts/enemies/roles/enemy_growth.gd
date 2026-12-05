class_name EnemyGrowth
extends EnemyRole

var steps := 0
var unhit_time := 0.0
var shrink_cooldown := 0.0


func step(enemy: Enemy, delta: float) -> bool:
	var data := enemy.data
	shrink_cooldown = maxf(0.0, shrink_cooldown - delta)
	if steps < data.growth_max_steps:
		unhit_time += delta
		var earned := mini(floori(unhit_time / data.growth_interval), data.growth_max_steps - steps)
		if earned > 0:
			_set_steps(enemy, steps + earned)
			unhit_time = 0.0 if steps == data.growth_max_steps else unhit_time - earned * data.growth_interval
	return false


func on_hit(enemy: Enemy, direct: bool) -> void:
	unhit_time = 0.0
	if direct and enemy.data.growth_resets_on_hit and steps > 0 and shrink_cooldown <= 0.0:
		_set_steps(enemy, steps - 1)
		shrink_cooldown = enemy.data.growth_shrink_cooldown


func _set_steps(enemy: Enemy, value: int) -> void:
	if value == steps:
		return
	var data := enemy.data
	var body_scale := 1.0 + data.growth_size_per_step * value
	enemy.move_speed *= (1.0 + data.growth_speed_per_step * value) / (1.0 + data.growth_speed_per_step * steps)
	enemy.contact_damage *= (1.0 + data.growth_contact_per_step * value) / (1.0 + data.growth_contact_per_step * steps)
	var scale_ratio := body_scale / enemy.body_scale
	enemy.body_scale = body_scale
	enemy.sprite_base_scale *= scale_ratio
	enemy.sprite.scale *= scale_ratio
	if enemy.spatial_index != null:
		enemy.spatial_index.maximum_radius = maxf(enemy.spatial_index.maximum_radius, enemy.hit_radius())
	steps = value
	enemy.queue_redraw()


func save_data() -> Dictionary:
	return {"steps": steps, "unhit_time": unhit_time, "shrink_cooldown": shrink_cooldown}


func restore(enemy: Enemy, saved: Dictionary) -> void:
	var data := enemy.data
	_set_steps(enemy, clampi(int(saved.get("steps", 0)), 0, data.growth_max_steps))
	unhit_time = clampf(float(saved.get("unhit_time", 0.0)), 0.0, data.growth_interval)
	shrink_cooldown = clampf(float(saved.get("shrink_cooldown", 0.0)), 0.0, data.growth_shrink_cooldown)
