extends SceneTree
## Renders every arena theme (docs/ARENA_THEMES.md) twice: the whole arena and
## a gameplay-size crop near a wall with Denti, an enemy and a warning circle.
## Output: res://.godot/arena_themes/<id>_full.png, <id>_play.png and a 2x <id>_corner.png.
## Run with a window: godot --path . --script res://tools/preview_arena_themes.gd

const OUT := "res://.godot/arena_themes"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	root.size = Vector2i(1280, 720)
	var arena := DentiArena.new()
	root.add_child(arena)
	var denti := Sprite2D.new()
	denti.texture = load("res://assets/denti/denti_unarmed.png")
	denti.scale = Vector2.ONE * 0.067  # same as scenes/player/player.tscn
	root.add_child(denti)
	var enemy := Sprite2D.new()
	enemy.texture = load("res://assets/enemies/plaque.png")
	enemy.scale = Vector2.ONE * 56.0 / enemy.texture.get_height()
	root.add_child(enemy)
	var warning := Line2D.new()
	warning.width = 4.0
	warning.default_color = Color(1.0, 0.35, 0.3, 0.9)
	for index in 49:
		warning.add_point(Vector2.from_angle(index / 48.0 * TAU) * 90.0)
	root.add_child(warning)
	var camera := Camera2D.new()
	root.add_child(camera)
	camera.make_current()
	arena.layout_seed = 2026
	for theme in ArenaThemeCatalog.ALL:
		var chapter: StoryChapter = null
		for candidate in StoryCatalog.CHAPTERS:
			if candidate.id == theme.id: chapter = candidate
		arena.set_story_chapter(chapter)
		camera.limit_left = -10000000
		camera.limit_top = -10000000
		camera.limit_right = 10000000
		camera.limit_bottom = 10000000
		var full_zoom := minf(1280.0 / (arena.arena_size.x + 360.0), 720.0 / (arena.arena_size.y + 360.0))
		camera.zoom = Vector2.ONE * full_zoom
		camera.position = arena.arena_size / 2.0
		denti.position = arena.arena_size / 2.0
		warning.position = arena.arena_size / 2.0 + Vector2(160, 40)
		enemy.position = warning.position
		await _capture("%s/%s_full.png" % [OUT, theme.id])
		camera.zoom = Vector2.ONE
		arena.bind_camera(camera)
		camera.position = Vector2(arena.arena_size.x * 0.08, arena.arena_size.y * 0.12)
		denti.position = camera.position + Vector2(-60, 30)
		warning.position = camera.position + Vector2(180, -20)
		enemy.position = warning.position
		await _capture("%s/%s_play.png" % [OUT, theme.id])
		camera.limit_left = -10000000
		camera.limit_top = -10000000
		camera.limit_right = 10000000
		camera.limit_bottom = 10000000
		camera.zoom = Vector2.ONE * 2.0
		camera.position = Vector2(DentiArena.WALL_WIDTH, DentiArena.WALL_WIDTH) + Vector2(60, 40)
		await _capture("%s/%s_corner.png" % [OUT, theme.id])
		# Denti at the lowest reachable spot: feet must stay in front of the bottom edge.
		camera.zoom = Vector2.ONE * 1.5
		denti.position = arena.clamp_player(Vector2(arena.arena_size.x * 0.4, arena.arena_size.y))
		camera.position = denti.position + Vector2(0, 40)
		warning.position = denti.position + Vector2(220, 0)
		enemy.position = arena.clamp_enemy(warning.position + Vector2(0, 200), 28.0)
		await _capture("%s/%s_bottom.png" % [OUT, theme.id])
	print("Arena theme previews: ", ProjectSettings.globalize_path(OUT))
	quit()


func _capture(path: String) -> void:
	for frame in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
