extends "res://tests/support/test_runtime.gd"
## Layered arena themes (docs/ARENA_THEMES.md): deterministic layout, safe
## placement, legacy fallback without images and the saved layout seed.

func _initialize() -> void:
	call_deferred("_run")


func _placeholder(size: Vector2i, color: Color) -> ImageTexture:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(color)
	return ImageTexture.create_from_image(image)


func _layout(arena: DentiArena) -> Array:
	return [arena.decals.duplicate(true), arena.landmarks.duplicate(true), arena.props.duplicate(true)]


func _run() -> void:
	check(ArenaThemeCatalog.ALL.size() == 5, "five arena themes expected")
	for chapter in StoryCatalog.CHAPTERS:
		check(ArenaThemeCatalog.for_chapter(chapter).id == chapter.id, "chapter has no matching theme: " + str(chapter.id))
	check(ArenaThemeCatalog.for_chapter(null).id == &"temple", "free run does not use the temple")
	var expected := {1: &"pillow", 5: &"pillow", 6: &"sugar", 11: &"acid", 16: &"palace", 20: &"palace", 21: &"temple", 26: &"pillow"}
	for index in StoryCatalog.CHAPTERS.size():
		check(ArenaThemeCatalog.for_wave(index * 5 + 1).id == StoryCatalog.CHAPTERS[index].id, "free run leaves the story route")
	for wave_number: int in expected:
		check(ArenaThemeCatalog.for_wave(wave_number).id == expected[wave_number], "wave %d uses the wrong area" % wave_number)

	var arena := DentiArena.new()
	root.add_child(arena)
	await process_frame
	arena.layout_seed = 4242
	arena.set_theme(ArenaThemeCatalog.by_id(&"pillow"))
	var first := _layout(arena)
	check(arena.decals.size() == arena.theme.decal_count and arena.props.size() == arena.theme.prop_count, "layout counts do not follow the theme")
	arena.layout_seed = 7
	check(_layout(arena) != first, "a new seed keeps the same layout")
	arena.layout_seed = 4242
	check(_layout(arena) == first, "the same seed and theme give a different layout")

	var center := arena.arena_size / 2.0
	var inner := arena.inner_rect(DentiArena.WALL_WIDTH)
	for landmark in arena.landmarks:
		check(Vector2(landmark.at).distance_to(center) >= DentiArena.LANDMARK_CENTER_CLEARANCE, "landmark covers the spawn point")
	for prop in arena.props:
		check(not inner.has_point(prop.at), "prop stands on the playable floor")
	for decal in arena.decals:
		check(inner.has_point(decal.at) and float(decal.alpha) >= arena.theme.decal_center_alpha - 0.001 and float(decal.alpha) <= 1.0, "decal outside the floor or with a wrong opacity")

	# Without painted images every layer falls back to the legacy look.
	var palace := ArenaThemeCatalog.by_id(&"palace")
	arena.set_story_chapter(StoryCatalog.CHAPTERS[3])
	check(arena.theme == palace and arena.floor_texture == StoryCatalog.CHAPTERS[3].floor_texture, "story chapter did not switch theme and legacy floor")
	# A theme may only take floor at the bottom, where its painted edge stands in front.
	var expected_inset := palace.edge_block if palace.is_massive() else 0.0
	check(arena.inner_rect(DentiArena.WALL_WIDTH) == Rect2(Vector2.ONE * DentiArena.WALL_WIDTH, arena.arena_size - Vector2.ONE * DentiArena.WALL_WIDTH * 2.0 - Vector2(0.0, expected_inset)), "theme changed the playable area beyond its bottom edge")

	# Painted layers draw from the theme cache; placeholders stand in for Codex art.
	var temple := ArenaThemeCatalog.by_id(&"temple")
	var saved_cache: Dictionary = temple._textures.duplicate()
	# "boundary"/"mass": null keep the old straight border although real art exists.
	temple._textures = {"boundary": null, "mass": null, "floor": _placeholder(Vector2i(256, 256), Color(0.4, 0.42, 0.5)), "void": _placeholder(Vector2i(64, 64), Color(0.1, 0.1, 0.15)),
		"decals": _placeholder(Vector2i(256, 256), Color(1, 1, 1, 0.5)), "landmarks": _placeholder(Vector2i(256, 256), Color(1, 1, 1, 0.3)),
		"props": _placeholder(Vector2i(384, 256), Color(1, 1, 1)), "border_edge": _placeholder(Vector2i(256, 64), Color(0.8, 0.7, 0.5)),
		"border_corner": _placeholder(Vector2i(64, 64), Color(0.8, 0.7, 0.5))}
	arena.set_theme(temple)
	await process_frame
	await process_frame
	check(ArenaTheme.cell(temple.texture("decals"), ArenaTheme.DECAL_GRID, 5) == Rect2(64, 64, 64, 64), "decal atlas cell is wrong")
	check(not arena.has_boundary() and arena.get_node("Boundary").get_child_count() == 0, "boundary sprites without boundary art")

	# Boundary objects replace the straight border once their atlas exists.
	temple._textures["boundary"] = _placeholder(Vector2i(512, 256), Color(0.6, 0.5, 0.8))
	temple._textures["boundary_corner"] = _placeholder(Vector2i(256, 128), Color(0.6, 0.5, 0.8))
	temple._textures["details"] = _placeholder(Vector2i(256, 256), Color(1, 1, 1, 0.2))
	arena.set_theme(temple)
	await process_frame
	var _field := Rect2(Vector2.ZERO, arena.arena_size)
	var sides := 0
	for item in arena.boundary:
		if bool(item.get("corner", false)): continue
		# Upright objects line the walls: none stands out in the open room.
		check(absf(float(item.angle)) < 0.1, "boundary object is not upright")
		var edge_distance := minf(minf(item.at.x, arena.arena_size.x - item.at.x), minf(item.at.y, arena.arena_size.y - item.at.y))
		check(edge_distance <= float(item.size) * 0.5, "boundary object stands away from the walls")
	for corner in arena.boundary.filter(func(item: Dictionary) -> bool: return item.get("corner", false)):
		sides += 1
	check(sides == 4, "expected four corner groups, got %d" % sides)
	check(arena.details.size() == temple.detail_count, "floor details missing")
	check(arena.get_node("Boundary").get_child_count() == arena.boundary.size(), "boundary sprites do not match the layout")
	var body: Polygon2D = arena.get_node("Boundary").get_child(0)
	var lowest := -INF
	for point in body.polygon: lowest = maxf(lowest, point.y)
	check(is_zero_approx(lowest) and body.polygon.size() == 6, "boundary body is not pivoted at its foot with a knee")
	# The placeholder cells are uniform, so every body bends at most a little.
	var cell_flex: PackedFloat32Array = temple.boundary_flex
	check(cell_flex.size() == ArenaTheme.BOUNDARY_GRID.x * ArenaTheme.BOUNDARY_GRID.y and cell_flex.has(0.0), "temple has no rigid boundary cells")
	temple._textures = {"boundary": null}
	arena.set_theme(temple)
	check(arena.get_node("Boundary").get_child_count() == 0, "boundary sprites stay after the art is gone")
	temple._textures = saved_cache

	# Massive style: one painted terrain replaces boundary objects and decals.
	var pillow := ArenaThemeCatalog.by_id(&"pillow")
	var pillow_cache: Dictionary = pillow._textures.duplicate()
	pillow._textures["mass"] = _placeholder(Vector2i(128, 128), Color(0.25, 0.2, 0.4))
	pillow._textures["edge_h"] = _placeholder(Vector2i(128, 48), Color(0.2, 0.15, 0.3))
	pillow._textures["edge_v"] = _placeholder(Vector2i(48, 128), Color(0.2, 0.15, 0.3))
	pillow._textures["boundary"] = _placeholder(Vector2i(512, 256), Color(1, 1, 1))
	pillow._textures["edge_corner"] = _placeholder(Vector2i(96, 96), Color(0.2, 0.15, 0.3))
	pillow._textures["ambient"] = _placeholder(Vector2i(1024, 512), Color(0.8, 0.7, 0.4))
	var camera := Camera2D.new()
	root.add_child(camera)
	arena.bind_camera(camera)
	arena.set_story_chapter(StoryCatalog.CHAPTERS[0])
	await process_frame
	check(arena.is_massive() and not arena.has_boundary(), "mass art did not switch to the massive style")
	check(arena.get_node("Boundary").get_child_count() == 0, "massive style still spawns boundary objects")
	check(camera.limit_left == int(-pillow.camera_overscan), "massive style does not widen the camera band")
	var floor_end := arena.arena_size.y - DentiArena.PLAYER_MARGIN - pillow.edge_block
	check(is_equal_approx(arena.clamp_player(Vector2(500, 1e6)).y, floor_end), "Denti can walk onto the bottom edge")
	check(is_equal_approx(arena.clamp_player(Vector2(500, -1e6)).y, DentiArena.PLAYER_MARGIN), "the top edge blocks Denti too")
	check(is_equal_approx(arena.inner_rect(DentiArena.PLAYER_MARGIN).end.y, floor_end), "inner rect ignores the bottom edge")
	await _check_ambient(arena)
	# "mass": null simulates missing mass art even though the pillow now has it.
	pillow._textures = {"mass": null}
	arena.set_story_chapter(StoryCatalog.CHAPTERS[0])
	check(camera.limit_left == int(-DentiArena.CAMERA_OVERSCAN), "camera band stays wide without mass art")
	pillow._textures = pillow_cache
	camera.queue_free()
	arena.set_theme(temple)

	arena.set_boss_mood(true, true)
	check(arena.modulate == temple.boss_tint, "boss mood does not tint the floor")
	arena.set_boss_mood(false, true)
	check(arena.modulate == Color.WHITE, "boss mood does not reset")
	arena.queue_free()

	# The run saves the seed, so continuing shows the same arena.
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_arena_themes.json"
	session.resume_requested = false
	session.clear_run()
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	check(game.arena.theme.id == &"pillow", "free run does not start under the pillow")
	game.debug_start_wave(7)
	check(game.arena.theme.id == &"sugar", "wave 7 of the free run is not in the sugar area")
	paused = true
	var seed_value: int = game.arena.layout_seed
	var layout := _layout(game.arena)
	game._save_run()
	game.queue_free()
	await process_frame
	session.resume_requested = true
	var resumed: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(resumed)
	current_scene = resumed
	await process_frame
	check(resumed.arena.layout_seed == seed_value and _layout(resumed.arena) == layout, "continue changed the arena layout")
	check(resumed.arena.theme.id == &"sugar", "continue lost the area of the current wave")
	paused = false
	session.clear_run()
	finish_checks()


## Integrated GPUs pay per shaded pixel: the floor, its variation and its light
## are one pass, nothing is drawn under the opaque floor, and the dark shadow
## pass of the edges skips the mass life shader.
func _check_single_floor_pass(arena: DentiArena) -> void:
	var floor_layer := arena.get_node("Floor") as CanvasItem
	var floor_material := floor_layer.material as ShaderMaterial
	check(floor_material != null and floor_material.shader == DentiArena.FLOOR_SHADER, "floor overlay is not baked into the floor pass")
	var overlay := floor_material.get_shader_parameter("overlay") as Texture2D
	check(overlay != null and overlay.get_width() >= int(arena.arena_size.x / DentiArena.OVERLAY_CELL), "floor overlay does not cover the arena")
	check(arena.get_node("MassEdgeShadow").material == null, "the edge shadow runs the mass life shader")
	var bands := DentiArena.VoidLayer._bands_around(Rect2(-100, -100, 1200, 900), Rect2(0, 0, 1000, 700))
	var covered := 0.0
	for band in bands:
		check(not band.intersects(Rect2(0, 0, 1000, 700)), "void band reaches under the floor")
		covered += band.get_area()
	check(is_equal_approx(covered, 1200.0 * 900.0 - 1000.0 * 700.0), "void bands leave gaps around the floor")
	# The light used to be a layer over the details; its tint must land on the
	# same colour for a detail of the cell's mean colour.
	var mean := Color(0.3, 0.35, 0.4)
	var at := arena.arena_size * Vector2(0.9, 0.85)
	var light := arena._light_at(at / arena.arena_size)
	var expected := mean * (1.0 - light.a) + light * light.a
	var tinted := mean * arena._light_tint(at, mean)
	check(absf(tinted.r - expected.r) < 0.002 and absf(tinted.b - expected.b) < 0.002, "details lose the light they had under the old layer")


## The mass animates by colour; moments come and go but never touch the floor.
func _check_ambient(arena: DentiArena) -> void:
	var material := arena.get_node("MassEdges").material as ShaderMaterial
	check(material != null and material.shader == DentiArena.MASS_LIFE_SHADER, "massive arena has no mass life")
	check(arena.material == null, "the floor must not run the mass life shader")
	check(arena.get_node("Void").material == material, "surrounding mass does not share the mass life")
	check(float(material.get_shader_parameter("sparkle")) == arena.theme.life_sparkle, "mass life ignores the theme values")
	_check_single_floor_pass(arena)
	var ambient := arena.ambient
	var keep_out := ambient.floor_rect()
	check(ambient.active() and ambient.get_child_count() == 0, "moments started without a reason")
	var spawned := 0
	for attempt in 6:
		if ambient.spawn_moment(Rect2(Vector2.ZERO, arena.arena_size).grow(160.0)): spawned += 1
	check(spawned > 0 and ambient.moment_count() == spawned, "no moment started on the mass")
	var first: Array = ambient._moments.map(func(moment: Dictionary) -> Sprite2D: return moment.sprite)
	check(not ambient.spawn_moment(keep_out.grow(-200.0)), "a moment started over the floor")
	for step in 140:
		ambient._update_moments(0.05)
		for moment in ambient._moments:
			check(not keep_out.has_point((moment.sprite as Sprite2D).position), "moment drifted onto the floor")
	check(first.all(func(sprite: Sprite2D) -> bool: return not ambient._moments.any(func(moment: Dictionary) -> bool: return moment.sprite == sprite)), "moments never end")
	# Reduced motion: no moments, no animated mass.
	var session: Node = root.get_node("GameSession")
	var reduced: bool = session.reduced_ui_motion
	session.reduced_ui_motion = true
	arena.set_story_chapter(StoryCatalog.CHAPTERS[0])
	check(arena.get_node("MassEdges").material == null and ambient.moment_count() == 0, "reduced motion keeps the mass moving")
	session.reduced_ui_motion = reduced
	# Without the atlas there are no moments; the mass still lives.
	var atlas: Texture2D = arena.theme._textures["ambient"]
	arena.theme._textures["ambient"] = null
	arena.set_story_chapter(StoryCatalog.CHAPTERS[0])
	check(not ambient.active() and not ambient.spawn_moment(Rect2(Vector2.ZERO, arena.arena_size).grow(160.0)), "moments without art")
	check(arena.get_node("MassEdges").material != null, "mass life needs the moment atlas")
	arena.theme._textures["ambient"] = atlas
	await process_frame
