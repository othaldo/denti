extends SceneTree

# Real wave end -> post-wave hub over the arena, captured mid count-up and
# settled, wide and compact. Isolated run save; output directory as user arg:
#   Godot --path . --fixed-fps 60 --script res://tools/preview_post_wave_hub.gd -- <dir>

var out_dir := ""


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("user://hub_preview")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://post_wave_hub_preview.json"
	session.resume_requested = false
	session.clear_run()
	session.reduced_ui_motion = false
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Master"), true)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	_resize(Vector2i(1280, 720))
	session.selected_story_mode = false
	session.pending_start_class_id = ClassCatalog.DEFAULT.id
	session.pending_start_weapon_id = &"turbo_drill"
	session.pending_talent_run = true
	session.pending_post_wave_hub = true
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	# Sketch only: pretend ten waves are behind us so the Bonusheft has history.
	if args.has("--late"):
		for number in range(1, 11):
			var taken := 0.0 if number in [3, 7] else 30.0 + number * 12.0
			game.telemetry.wave_history.append({"wave": number, "kills": 60 + number * 11, "damage_taken": taken + 90.0,
				"healing": 40.0 + number * 6.0, "damage_dealt": 5000.0, "boss_ttk": 24.0 if number % 5 == 0 else 0.0,
				"weapon_damage": {"turbo_drill": 3600.0, "floss_whip": 900.0}, "proc_damage": {"bleed": 400.0},
				"hits_by_source": {"self_cost": [9, 90.0]}})
		game.wave.current_wave = 11
		game.telemetry.current_wave = 11
	# Play the last seconds of the wave for real, then let the timer end it.
	game.wave.remaining = 9.0
	game.rewards.weapon_upgrades.points += WeaponUpgrades.POINTS_PER_CAPSULE
	for frame in 1200:
		await process_frame
		if args.has("--late"): game.player.stats.health = game.player.stats.max_health
		if game.hub.visible: break
	print("step %s wave %s active %s ended %s choice %s" % [game.rewards.step, game.wave.current_wave, game.wave.active, game.ended, game.choice_panel.visible])
	print("hub visible: %s  coins +%d  report: %s" % [game.hub.visible, game.rewards.hub_coins_gained, game.hub.report_text()])
	await _capture("hub_1280x720_pop.png", 8)
	await _capture("hub_1280x720_stamp.png", 13)
	await _capture("hub_1280x720_counting.png", 9)
	print("mid count shown: +%d of +%d" % [game.hub.shown_coins, game.hub.gained_coins])
	await _capture("hub_1280x720.png", 60)
	print("settled shown: +%d" % game.hub.shown_coins)
	if args.has("--late"):
		game.hub._show_wave(7, true)
		await _capture("hub_1280x720_page7.png", 30)
		game.hub._show_wave(11)
	for extent in [Vector2i(1920, 1080), Vector2i(1040, 600), Vector2i(568, 320), Vector2i(720, 1280)]:
		_resize(extent)
		await _capture("hub_%dx%d.png" % [extent.x, extent.y], 20)
		var rect: Rect2 = game.hub.panel.get_global_rect()
		print("%s panel %s inside=%s" % [extent, rect, Rect2(Vector2.ZERO, Vector2(extent)).encloses(rect)])
	session.clear_run()
	quit(0)


func _resize(extent: Vector2i) -> void:
	root.content_scale_size = extent
	DisplayServer.window_set_size(extent)
	root.size = extent


func _capture(filename: String, frames: int) -> void:
	for frame in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := out_dir.path_join(filename)
	root.get_texture().get_image().save_png(path)
	print(path)
