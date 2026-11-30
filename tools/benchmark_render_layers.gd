extends SceneTree
## GPU cost of the arena layers. Renders the arena into one very large
## SubViewport (many 4K frames per frame), so fill cost dominates even on a fast
## GPU, then hides one layer at a time. The share each layer costs is what an
## integrated GPU pays per pixel; absolute times are only for comparison.
##
## Needs VSync off (an override.cfg with display/window/vsync/vsync_mode=0).
##   godot --path . --rendering-driver opengl3 --script res://tools/benchmark_render_layers.gd

const RENDER_SIZE := Vector2i(16384, 9216)
const LOGICAL_SIZE := Vector2i(1280, 720)
const WARMUP_FRAMES := 30
const FRAMES := 90
const THEMES := [&"pillow", &"sugar", &"acid", &"palace", &"temple"]

var viewport: SubViewport
var arena: DentiArena
var camera: Camera2D
var lines: PackedStringArray = []


func _initialize() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	viewport = SubViewport.new()
	viewport.size = RENDER_SIZE
	viewport.size_2d_override = LOGICAL_SIZE
	viewport.size_2d_override_stretch = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	arena = DentiArena.new()
	viewport.add_child(arena)
	camera = Camera2D.new()
	viewport.add_child(camera)
	arena.bind_camera(camera)
	RenderingServer.viewport_set_measure_render_time(viewport.get_viewport_rid(), true)
	_run.call_deferred()


func _run() -> void:
	for theme_id in THEMES:
		arena.set_theme(ArenaThemeCatalog.by_id(theme_id))
		for spot in [["middle", arena.arena_size / 2.0], ["corner", Vector2(300, 260)]]:
			camera.position = spot[1]
			camera.reset_smoothing()
			lines.append("%s / %s" % [theme_id, spot[0]])
			var full := await _measure()
			lines.append("  %-22s %7.2f ms" % ["all layers", full])
			for case in ["void", "floor", "edge_shadow", "edges", "mass_life", "details", "ambient", "boundary"]:
				var restore := _hide(case)
				var without := await _measure()
				restore.call()
				lines.append("  %-22s %7.2f ms  (%4.1f %%)" % ["- " + case, full - without, (full - without) / full * 100.0])
	print("\n".join(lines))
	FileAccess.open("user://render_layers.txt", FileAccess.WRITE).store_string("\n".join(lines))
	quit()


func _measure() -> float:
	for frame in WARMUP_FRAMES:
		await process_frame
	var start := Time.get_ticks_usec()
	var gpu := 0.0
	for frame in FRAMES:
		await process_frame
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(viewport.get_viewport_rid())
	if gpu > 0.0:
		return gpu / FRAMES
	return float(Time.get_ticks_usec() - start) / FRAMES / 1000.0


## Hides one layer and returns a callable that brings it back.
func _hide(case: String) -> Callable:
	match case:
		"void", "floor", "edge_shadow", "edges", "ambient", "boundary":
			var node: CanvasItem = {
				"void": arena.get_node("Void"), "floor": arena.get_node("Floor"),
				"edge_shadow": arena.get_node("MassEdgeShadow"), "edges": arena.get_node("MassEdges"),
				"ambient": arena.get_node("EdgeLife"), "boundary": arena.get_node("Boundary"),
			}[case]
			node.visible = false
			return func() -> void: node.visible = true
		"mass_life":
			var edge: CanvasItem = arena.get_node("MassEdges")
			var void_layer: CanvasItem = arena.get_node("Void")
			var held := edge.material
			edge.material = null
			void_layer.material = null
			return func() -> void:
				edge.material = held
				void_layer.material = held
		"details":
			var held := arena.details.duplicate()
			arena.details.clear()
			arena.queue_redraw()
			return func() -> void:
				arena.details.assign(held)
				arena.queue_redraw()
	return func() -> void: pass
