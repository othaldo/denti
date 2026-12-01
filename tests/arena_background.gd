extends "res://tests/support/test_runtime.gd"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_arena_run.json"
	session.clear_run()
	root.size = Vector2i(1280, 720)
	await process_frame
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.wave.active = false
	game.wave.current_wave = 1
	var arena: DentiArena = game.get_node("Arena")
	var player: Player = game.player
	var camera: Camera2D = player.get_node("Camera2D")
	if arena.FLOOR == null or arena.arena_size.distance_to(DentiArena.SIZE) > 1.0:
		_fail("arena must be larger than the base viewport")
		return
	game.choice_panel.visible = false
	paused = false
	for corner in [Vector2.ZERO, Vector2(arena.arena_size.x, 0.0), Vector2(0.0, arena.arena_size.y), arena.arena_size]:
		player.global_position = corner
		player._physics_process(0.0)
		camera.force_update_scroll()
		var screen_position := player.get_global_transform_with_canvas().origin
		var expected: Vector2 = corner.clamp(Vector2.ONE * DentiArena.PLAYER_MARGIN, arena.arena_size - Vector2.ONE * DentiArena.PLAYER_MARGIN - Vector2(0.0, arena.bottom_inset()))
		if player.global_position.distance_to(expected) > 1.0 or not Rect2(Vector2.ZERO, Vector2(root.size)).grow(-DentiArena.PLAYER_MARGIN * 0.5).has_point(screen_position):
			_fail("player crossed the wall or camera lost the player at an arena corner")
			return
		for index in 10:
			var edge: int = game._spawn_edge()
			var at: Vector2 = game._spawn_position(edge)
			var delta: Vector2 = (at - game._view_center()).abs()
			if at.x < DentiArena.WALL_WIDTH or at.y < DentiArena.WALL_WIDTH or at.x > arena.arena_size.x - DentiArena.WALL_WIDTH or at.y > arena.arena_size.y - DentiArena.WALL_WIDTH or (delta.x <= 640.0 and delta.y <= 360.0):
				_fail("enemy spawn is inside the camera view or outside the wall")
				return
	# Wave start teleports Denti to the centre while the camera still shows the
	# last wave's corner; spawns must follow Denti, not the stale view.
	player.global_position = arena.arena_size - Vector2.ONE * DentiArena.PLAYER_MARGIN
	camera.force_update_scroll()
	player.global_position = arena.arena_size / 2.0
	for index in 20:
		var spawn: Vector2 = game._spawn_position(game._spawn_edge())
		var gap: Vector2 = (spawn - player.global_position).abs()
		if gap.x <= 640.0 and gap.y <= 360.0:
			_fail("wave-start spawn used the stale camera and landed next to Denti")
			return
	# In landscape, top and bottom have the shortest approach from the centre.
	for number in [1, 4, 6]:
		game.wave.current_wave = number
		seed(81275)
		var short_edges := 0
		var sides: Dictionary = {}
		for draw in 256:
			var edge: int = game._spawn_edge()
			sides[edge] = true
			if edge % 2 == 0: short_edges += 1
		if sides.size() != 4 or (number <= 4 and short_edges < 160) or (number == 6 and absi(short_edges - 128) > 30):
			_fail("spawn-side distribution lost variety or opening preference in wave %d" % number)
			return
	player.global_position = Vector2.ONE * DentiArena.PLAYER_MARGIN
	camera.force_update_scroll()
	# Life now lives at the bottom on desktop; only the top timer is relevant
	# when checking the upper wall's reserved camera space.
	var hud_bottom: float = game.hud.wave_frame.get_global_rect().end.y
	var top_wall_screen := (arena.get_global_transform_with_canvas() * Vector2.ZERO).y
	if top_wall_screen <= hud_bottom:
		_fail("HUD still overlaps the arena when Denti reaches the top wall")
		return
	root.size = Vector2i(1280, 960)
	await process_frame
	await process_frame
	if arena.arena_size.y <= 960.0 or arena.arena_size.x <= 1280.0:
		_fail("arena did not expand vertically at 4:3")
		return
	root.size = Vector2i(1920, 720)
	await process_frame
	await process_frame
	if arena.arena_size.x <= 1920.0 or arena.arena_size.y <= 720.0:
		_fail("arena did not expand horizontally on ultrawide")
		return
	var expanded_size := arena.arena_size
	root.size = Vector2i(1280, 720)
	await process_frame
	await process_frame
	if arena.arena_size != expanded_size:
		_fail("arena shrank after a viewport rotation")
		return
	session.clear_run()
	print("Denti arena background test passed")
	finish(0)


func _fail(message: String) -> void:
	paused = false
	root.get_node("GameSession").clear_run()
	push_error(message)
	finish(1)
