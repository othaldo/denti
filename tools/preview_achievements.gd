extends "res://tests/support/test_runtime.gd"
## Native preview of the general achievements tab with a partly earned profile.

const OUTPUT := "res://docs/screenshots/achievements/"
var menu: GameMenu


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var session := root.get_node("GameSession")
	session.save_path = "user://achievements_preview_run.json"
	session.progression_path = "user://achievements_preview_progression.cfg"
	DirAccess.remove_absolute(session.progression_path)
	session.load_progression()
	session.clear_run()
	RunStore.clear(session.save_path + ".setup.json")
	session.add_meta_progress({"kills": 4200, "bosses": 7, "coins": 3100, "runs": 6, "deaths": 4})
	session.add_achievement_stats({"burn_kills": 1450, "chill_kills": 320, "zaps": 1800, "crits": 2600, "wins": 1, "wins_normal": 1, "flawless_waves": 3}, {"run_kills": 3400})
	session.progression_data.weapon_masteries["uv_lamp"] = 3
	session.progression_data.discovered_fusions.append("halo")
	session.progression_data.class_victories.append("ember")
	session.add_achievement_stats({"class_win_ember_normal": 1})
	session.reduced_ui_motion = true
	AudioServer.set_bus_mute(0, true)
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	menu = load("res://scenes/ui/game_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	for extent in [Vector2i(1280, 720), Vector2i(360, 640), Vector2i(568, 320)]:
		root.content_scale_size = extent
		root.size = extent
		DisplayServer.window_set_size(extent)
		menu._show_home()
		menu.actions[&"achievements"].pressed.emit()
		await _capture("overview_%dx%d.png" % [extent.x, extent.y])
	root.content_scale_size = Vector2i(1280, 720)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(root.size)
	for category in [5, 6, 9]:
		menu.achievement_list.category.select(category)
		menu.achievement_list._rebuild()
		await _capture("category_%d.png" % category)
	session.clear_run()
	DirAccess.remove_absolute(session.progression_path)
	print("PASS achievements preview")
	finish()


func _capture(filename: String) -> void:
	for frame in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUTPUT + filename)
