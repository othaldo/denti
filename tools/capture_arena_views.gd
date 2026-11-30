extends SceneTree
## Saves the arena of every theme in the middle and in a corner as PNG, to
## compare rendering changes: godot --path . --script res://tools/capture_arena_views.gd -- <dir>

const THEMES := [&"pillow", &"sugar", &"acid", &"palace", &"temple"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var out := OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else OS.get_user_data_dir()
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var arena := DentiArena.new()
	viewport.add_child(arena)
	var camera := Camera2D.new()
	viewport.add_child(camera)
	arena.bind_camera(camera)
	for theme_id in THEMES:
		arena.set_theme(ArenaThemeCatalog.by_id(theme_id))
		arena.ambient.visible = false
		arena.get_node("Ambient").visible = false
		for spot in [["middle", arena.arena_size / 2.0], ["corner", Vector2(300, 260)]]:
			camera.position = spot[1]
			camera.reset_smoothing()
			for frame in 4:
				await process_frame
			await RenderingServer.frame_post_draw
			viewport.get_texture().get_image().save_png("%s/%s_%s.png" % [out, theme_id, spot[0]])
	quit()
