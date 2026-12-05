extends "res://tests/support/test_runtime.gd"
## Status markers of registered enemies are drawn by the spatial index in one
## shared batch (discs + multilines) instead of per enemy, where they broke the
## sprite batch. Unregistered enemies still draw their own markers.


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_enemy_marker_batch.json"
	session.clear_run()
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	game.wave.active = false
	var index: EnemySpatialIndex = game.get_node("Enemies")
	game._create_enemy(WaveController.PLAQUE, game.player.position + Vector2(200.0, 0.0))
	var enemy: Enemy = index.get_child(-1)
	enemy.set_physics_process(false)
	check(enemy.markers_batched, "registered enemy still draws its own markers")
	await process_frame
	check(index.shadow_batch.markers.is_empty(), "unmarked enemy produced batch markers")
	enemy.wet_time = 5.0
	enemy.bleed_stacks = 2
	enemy.stun_time = 1.0
	await process_frame
	var markers := index.shadow_batch.markers
	# Wet (23 segments, width 3), bleed (23, width 4.5) and three stun dots (7 each, width 3).
	check(markers.lines.has(3.0) and markers.lines[3.0][0].size() == (23 + 3 * 7) * 2, "wet ring and stun dots missing from the batch")
	check(markers.lines.has(4.5) and markers.lines[4.5][0].size() == 23 * 2, "bleed ring missing from the batch")
	var first: Vector2 = markers.lines[4.5][0][0]
	check(first.is_equal_approx(enemy.position + Vector2(enemy.data.radius + 4.0, 0.0)), "bleed ring not centered on the enemy")
	index.unregister(enemy)
	check(not enemy.markers_batched, "unregistered enemy lost its own markers")
	session.clear_run()
	game.queue_free()
	await process_frame
	finish_checks()
