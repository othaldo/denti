extends SceneTree

## Rendered stress test for the Galvanist's lightning (docs/CLASS_GALVANIST.md):
## a full Funkenkriecher tree with piercing, splitting, homing sparks that leave
## floor spots, two Ionenbürsten, Elektrotom and Pulpentester at Mk IV among
## durable enemies. Denti walks a circle and dashes so charge and discharge
## rings keep happening. Run with rendering enabled:
##   Godot --path . --script res://tools/galvanist_performance_probe.gd -- --label=local

const POWERS := {"galv_ground": 1, "galv_afterglow": 1, "galv_split": 1, "galv_storm_floor": 1,
	"galv_hunter": 1, "galv_restless": 2, "galv_spark_flight": 2, "skill_spark_swarm": 1, "galv_collector": 1,
	"galv_reach": 1, "galv_high_voltage": 1}
var game: Node2D
var results: Array[Dictionary] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://galvanist_performance_probe.json"
	session.resume_requested = false
	session.clear_run()
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	AudioServer.set_bus_mute(0, true)
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	seed(20261202)
	game.choice_panel.buttons[0].pressed.emit()
	if game.choice_panel.mode == &"starter": game.choice_panel.starter_selection.confirm_selection()
	var player: Player = game.player
	player.stats.switch_class(ClassCatalog.by_id(&"galvanist"))
	assert(GalvanistSkills.for_player(player) != null)
	player.class_combat.profile = player.stats.class_data
	player.class_combat.powers = POWERS.duplicate()
	player.stats.max_health = 1e9
	player.stats.health = 1e9
	player.stats.attack_speed = 60
	game.wave.difficulty_id = &"normal"
	game.wave.current_wave = 16
	var loadout: Array[Dictionary] = []
	for id in ["ion_brush", "ion_brush", "electrotome", "pulp_tester"]:
		loadout.append({"id": id, "tier": 4})
	if OS.get_cmdline_user_args().has("--no-weapons"): loadout.clear()
	player.loadout.restore(loadout)
	game._start_combat_wave()
	game.wave.set_process(false)
	game.wave.remaining = 1000
	var center := player.global_position
	# A crowd spread over the screen. By default it chases Denti and piles up
	# (immortal enemies, worst case); --spread keeps it standing.
	for number in 160:
		game._create_enemy(WaveController.PLAQUE, center + Vector2(-760 + number % 20 * 80, -420 + number / 20 * 105) + Vector2(randf_range(-20, 20), randf_range(-20, 20)))
		var enemy: Enemy = game.get_node("Enemies").get_child(-1)
		enemy.health = 1e9
		enemy.max_health = 1e9
	if OS.get_cmdline_user_args().has("--spread"): player.enemy_index.set_physics_process(false)
	var field := LightningField.for_player(player)
	if OS.get_cmdline_user_args().has("--hide-lightning"): field.visible = false
	if OS.get_cmdline_user_args().has("--hide-numbers"): game.get_node("DamageNumbers").visible = false
	if OS.get_cmdline_user_args().has("--hide-enemies"): game.get_node("Enemies").visible = false
	await _measure("galvanist_spark_build", center)
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--capture="): root.get_texture().get_image().save_png(argument.trim_prefix("--capture="))
	results.append({"scenario": "lightning_state_end", "sparks": field.sparks.size(), "spots": field.spots.size(), "bolts": field.bolts.size(), "orbs": field.orbs.size(), "pulses": field.pulses.size()})
	_write_report()
	session.clear_run()
	quit()


func _measure(label: String, center: Vector2, duration_us: int = 8000000) -> void:
	var player: Player = game.player
	var galv := GalvanistSkills.for_player(player)
	var field := LightningField.for_player(player)
	var frames: Array[float] = []
	var draw_calls := 0.0
	var process_ms := 0.0
	var physics_ms := 0.0
	var peak := {"sparks": 0, "spots": 0, "bolts": 0}
	var started := Time.get_ticks_usec()
	var previous := started
	var dash_timer := 0.0
	var angle := 0.0
	while Time.get_ticks_usec() - started < duration_us + 1000000:
		await process_frame
		var now := Time.get_ticks_usec()
		var delta := (now - previous) / 1000000.0
		previous = now
		# Walk a small circle; every 1.2 s discharge like a dash.
		angle += delta * 1.5
		player.global_position = center + Vector2.from_angle(angle) * 60.0
		dash_timer += delta
		if dash_timer > 1.2 and galv != null and not OS.get_cmdline_user_args().has("--no-weapons"):
			dash_timer = 0.0
			galv.charge = galv.cap()
			galv.on_dash_ended(player.global_position, player.global_position + Vector2.from_angle(angle) * 80.0)
		if now - started < 1000000: continue
		frames.append(delta * 1000.0)
		draw_calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		process_ms += Performance.get_monitor(Performance.TIME_PROCESS) * 1000
		physics_ms += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000
		if field != null:
			peak.sparks = maxi(peak.sparks, field.sparks.size())
			peak.spots = maxi(peak.spots, field.spots.size())
			peak.bolts = maxi(peak.bolts, field.bolts.size())
	frames.sort()
	var mean := 0.0
	for frame in frames: mean += frame
	var record := {"scenario": label, "frames": frames.size(), "frame_ms_mean": mean / frames.size(), "frame_ms_p95": frames[floori((frames.size() - 1) * 0.95)],
		"frame_ms_max": frames[-1], "draw_calls_mean": draw_calls / frames.size(), "process_ms_mean": process_ms / frames.size(), "physics_ms_mean": physics_ms / frames.size(),
		"enemies": game.get_node("Enemies").get_child_count(), "peak": peak, "damage_per_second": game.telemetry.total_damage / ((Time.get_ticks_usec() - started) / 1000000.0)}
	results.append(record)
	print(JSON.stringify(record))


func _write_report() -> void:
	var label := "local"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--label="): label = argument.trim_prefix("--label=").validate_filename()
	var report := {"label": label, "renderer": RenderingServer.get_current_rendering_method(), "adapter": RenderingServer.get_video_adapter_name(), "samples": results}
	var file := FileAccess.open("res://docs/galvanist_performance_%s.json" % label, FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	print(JSON.stringify(report))
