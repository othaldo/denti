class_name EnemySpawner
extends EnemyRole

var until_spawn: float
var children: Array[WeakRef] = []


func _init(interval: float) -> void:
	until_spawn = interval


func register_child(child: Enemy) -> void:
	if not is_instance_valid(child) or not child.is_targetable():
		return
	for ref in children:
		if ref.get_ref() == child:
			return
	children.append(weakref(child))


func step(enemy: Enemy, delta: float) -> bool:
	var data := enemy.data
	var available := data.spawner_cap - _live_count()
	var warning_time := minf(data.spawner_warning_time, data.spawner_interval)
	var was_warning := until_spawn < warning_time
	if available <= 0:
		until_spawn = maxf(until_spawn - delta, warning_time)
	else:
		until_spawn -= delta
		if until_spawn <= 0.0:
			until_spawn = data.spawner_interval
			var count := mini(available, data.spawner_batch)
			var angle := randf() * TAU
			for index in count:
				if not enemy.is_targetable() or enemy.target.stats.health <= 0.0:
					break
				spawn_at(enemy, data.spawner_data, Vector2.from_angle(angle + TAU * index / count) * data.spawner_radius)
	if was_warning or until_spawn < warning_time:
		enemy.queue_redraw()
	return true


func _live_count() -> int:
	for index in range(children.size() - 1, -1, -1):
		var child := children[index].get_ref() as Enemy
		if child == null or child.health <= 0.0 or child.is_queued_for_deletion():
			children.remove_at(index)
	return children.size()


func draw_overlay(enemy: Enemy) -> void:
	var warning_time := minf(enemy.data.spawner_warning_time, enemy.data.spawner_interval)
	if until_spawn < warning_time and enemy.rush_time <= 0.0:
		var progress := 1.0 - until_spawn / warning_time
		CombatDrawCache.arc(enemy, Vector2.ZERO, lerpf(enemy.hit_radius(), enemy.data.spawner_radius, progress),
			0.0, TAU, 28, Color(0.95, 0.48, 0.72, lerpf(0.45, 0.95, progress)), 3.0)


func save_data() -> Dictionary:
	return {"until_spawn": until_spawn}


func restore(enemy: Enemy, saved: Dictionary) -> void:
	until_spawn = clampf(float(saved.get("until_spawn", enemy.data.spawner_interval)), 0.0, enemy.data.spawner_interval)
	# Live children are separate enemies in the snapshot. Their nest ownership is transient.
	children.clear()
