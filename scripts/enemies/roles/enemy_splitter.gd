class_name EnemySplitter
extends EnemyRole


func on_death(enemy: Enemy) -> void:
	var data := enemy.data
	var angle := randf() * TAU
	for index in data.split_count:
		if enemy.is_queued_for_deletion():
			break
		var direction := Vector2.from_angle(angle + TAU * index / data.split_count)
		spawn_at(enemy, data.split_data, direction * data.split_radius * randf_range(0.8, 1.15))
