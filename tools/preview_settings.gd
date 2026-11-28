extends SceneTree

## Native Aufnahmen der Einstellungsseite je Plattformprofil, mit getrennten
## Spielständen und Einstellungen.
const OUTPUT := "res://.godot/settings_preview/"
var session: Node


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	session = root.get_node("GameSession")
	session.save_path = OUTPUT + "run.json"
	session.settings_path = OUTPUT + "settings.cfg"
	session.progression_path = OUTPUT + "progression.cfg"
	session.settings_data = SessionSettings.new()
	session.reduced_ui_motion = true
	AudioServer.set_bus_mute(0, true)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	for shot in [[&"desktop", Vector2i(1280, 720)], [&"desktop", Vector2i(1920, 1080)], [&"web", Vector2i(1280, 720)], [&"mobile", Vector2i(568, 320)], [&"mobile", Vector2i(360, 640)]]:
		session.display_profile_override = shot[0]
		var extent: Vector2i = shot[1]
		root.content_scale_size = session.mobile_base_size(extent) if extent.x < 1000 else Vector2i(1280, 720)
		DisplayServer.window_set_size(extent)
		root.size = extent
		for frame in 5: await process_frame
		var menu: GameMenu = load("res://scenes/ui/game_menu.tscn").instantiate()
		root.add_child(menu)
		current_scene = menu
		menu._show_options()
		await _capture("%s_%dx%d" % [shot[0], extent.x, extent.y])
		menu.stage.body_scroll.scroll_vertical = 10000
		await _capture("%s_%dx%d_bottom" % [shot[0], extent.x, extent.y])
		menu.free()
		await process_frame
	session.display_profile_override = &""
	quit()


func _capture(view: String) -> void:
	if root.gui_get_focus_owner() != null: root.gui_get_focus_owner().release_focus()
	for frame in 12: await process_frame
	await RenderingServer.frame_post_draw
	var path := ProjectSettings.globalize_path(OUTPUT + "%s.png" % view)
	root.get_texture().get_image().save_png(path)
	print("SETTINGS PREVIEW: ", path)
