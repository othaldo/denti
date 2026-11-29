extends "res://tests/support/test_runtime.gd"

## Renders the run result for victory, defeat and endless outcomes:
## Godot --path . --script res://tools/preview_run_end.gd
const OUTPUT := "res://.godot/run-end-preview/"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	var session := root.get_node("GameSession")
	session.save_path = OUTPUT + "run.json"
	session.settings_path = OUTPUT + "settings.cfg"
	session.progression_path = OUTPUT + "progression.cfg"
	session.report_dir = OUTPUT + "reports"
	session.settings_data = SessionSettings.new()
	session.reduced_ui_motion = true
	session.resume_requested = false
	session.pending_start_weapon_id = &"magic_toothbrush"
	AudioServer.set_bus_mute(0, true)
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.wave.active = false
	game.wave.set_process(false)
	game.set_process(false)
	var telemetry := {"elapsed": 1184, "kills": 4821, "bosses_defeated": 5, "total_damage": 3_412_880, "damage_taken": 2140,
		"coins_collected": 1830, "xp_collected": 9100, "chests_found": 6, "chests_kept": 4, "chests_scrapped": 2,
		"weapon_damage": {"turbo_drill": 1_620_000, "magic_toothbrush": 980_000, "floss_whip": 512_000, "fluoride_sprayer": 300_880},
		"proc_damage": {"bleed": 210_000, "chain": 90_000}}
	var victory := {"class_id": "good_old_molar", "wave_reached": 20, "final_level": 38, "difficulty_id": "hard", "base_victory": true, "endless_enabled": false,
		"telemetry": telemetry, "hell_unlocked_now": true, "weapon_unlocks": ["cavity_grinder"],
		"weapon_mastery": {"starter_id": "turbo_drill", "earned": ["exam", "bronze"]}}
	var defeat := {"class_id": "good_old_molar", "wave_reached": 11, "final_level": 19, "difficulty_id": "normal", "base_victory": false, "endless_enabled": false,
		"telemetry": telemetry.merged({"elapsed": 640, "kills": 1210, "total_damage": 412_300, "bosses_defeated": 2, "weapon_damage": {"turbo_drill": 300_000, "magic_toothbrush": 112_300}}, true),
		"near_unlocks": [{"id": "cavity_grinder", "text": "Erreiche Welle 15", "current": 11, "goal": 15}]}
	var endless := victory.merged({"class_id": "ember", "endless_enabled": true, "wave_reached": 34, "final_level": 51, "hell_unlocked_now": false}, true)
	for extent in [Vector2i(1920, 1080), Vector2i(1280, 720), Vector2i(360, 640), Vector2i(640, 360)]:
		root.size = extent
		root.content_scale_size = extent
		DisplayServer.window_set_size(extent)
		for outcome in [["victory", true, victory], ["defeat", false, defeat], ["endless", false, endless]]:
			game.ended = true
			game.choice_panel.show_end(outcome[1], 120, outcome[2])
			for frame in 12: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUTPUT + "%s_%dx%d.png" % [outcome[0], extent.x, extent.y])
	game.queue_free()
	await process_frame
	finish(0)
