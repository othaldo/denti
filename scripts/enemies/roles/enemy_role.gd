class_name EnemyRole
extends RefCounted


## True when the role has handled movement, including intentionally standing still.
func step(_enemy: Enemy, _delta: float) -> bool:
	return false


func on_hit(_enemy: Enemy, _direct: bool) -> void:
	pass


func on_death(_enemy: Enemy) -> void:
	pass


func draw_overlay(_enemy: Enemy) -> void:
	pass


func save_data() -> Dictionary:
	return {}


func restore(_enemy: Enemy, _saved: Dictionary) -> void:
	pass


static func spawn_at(source: Enemy, data: EnemyData, offset: Vector2) -> void:
	var at := source.global_position + offset
	if is_instance_valid(source.target) and source.target.arena != null:
		at = source.target.arena.clamp_enemy(at, data.radius)
	source.spawn_requested.emit(data, at, source)
