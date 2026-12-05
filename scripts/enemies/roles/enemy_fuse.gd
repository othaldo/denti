class_name EnemyFuse
extends EnemyRole

var remaining := 0.0


func step(enemy: Enemy, delta: float) -> bool:
	var data := enemy.data
	if remaining <= 0.0:
		if not enemy.target.damage_circle_at(enemy.global_position, data.fuse_range):
			return false
		remaining = data.fuse_time
		if enemy.spatial_index == null:
			enemy.queue_redraw()
		return true
	var impact_after := remaining
	remaining = maxf(remaining - delta, 0.0)
	if remaining <= 0.0:
		var at := enemy.global_position
		var player := enemy.target
		enemy._self_destruct()
		if player.damage_circle_at(at, data.fuse_radius, impact_after):
			player.take_hit(enemy.attack_damage, enemy.inflicted_statuses, &"fizz_explosion", at, enemy)
		enemy.self_destructed.emit(enemy)
	elif enemy.spatial_index == null:
		enemy.queue_redraw()
	return true


func draw_overlay(enemy: Enemy) -> void:
	if enemy.spatial_index == null and warning_visible(enemy):
		draw_warning(enemy, enemy, Transform2D.IDENTITY, Color.WHITE)


func warning_visible(enemy: Enemy) -> bool:
	return remaining > 0.0 and enemy.rush_time <= 0.0 and enemy.health > 0.0 and enemy.visible and not enemy.is_queued_for_deletion()


func draw_warning(enemy: Enemy, canvas: CanvasItem, at: Transform2D, tint: Color) -> void:
	EnemyVisuals.draw_pulse_warning(canvas, enemy.data.fuse_radius, 1.0 - remaining / enemy.data.fuse_time, tint, at)


func save_data() -> Dictionary:
	return {"remaining": remaining}


func restore(enemy: Enemy, saved: Dictionary) -> void:
	remaining = clampf(float(saved.get("remaining", 0.0)), 0.0, enemy.data.fuse_time)
