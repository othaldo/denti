extends SceneTree
## Renders the Hüter shield arc at low load, high load (cracked) and broken,
## with enemies pressing from the front, to .godot/guardian_preview/*.png.

const OUTPUT := "res://.godot/guardian_preview/"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	var session: Node = root.get_node("GameSession")
	session.save_path = OUTPUT + "run.json"
	session.progression_path = OUTPUT + "progression.cfg"
	session.reduced_ui_motion = true
	session.resume_requested = false
	session.clear_run()
	session.pending_start_class_id = &"guardian"
	session.pending_start_weapon_id = &"turbo_drill"
	session.pending_talent_run = true
	AudioServer.set_bus_mute(0, true)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	root.size = Vector2i(1280, 720)
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	for frame in 5: await process_frame
	game.wave.set_process(false)
	game.wave.active = true
	var guard: GuardianSkills = game.player.skill_module(&"guardian")
	var origin: Vector2 = game.player.global_position
	for index in 5:
		game._create_enemy(WaveController.PLAQUE, origin + Vector2(150, -100 + index * 50))
	for enemy in game.get_node("Enemies").get_children(): enemy.set_simulation_enabled(false)
	for shot in [["low", 20.0, 0.0], ["ready", 60.0, 0.0], ["high", 90.0, 0.0], ["broken", 0.0, 1.2]]:
		game.player.locomotion.facing = DentiLocomotion.Heading.EAST
		game.player.locomotion._refresh_heading()
		guard.facing = Vector2.RIGHT
		guard.guard_load = shot[1]
		guard.broken = shot[2]
		guard.quiet = 0.0
		for frame in 3: await process_frame
		guard.guard_load = shot[1]
		guard.broken = shot[2]
		guard.queue_redraw()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUTPUT + "%s.png" % shot[0]))
	session.clear_run()
	quit()
