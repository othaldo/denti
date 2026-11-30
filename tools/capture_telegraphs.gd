extends SceneTree
## Every telegraph shape, phase and progress on one sheet, to compare shader
## changes pixel by pixel:
##   godot --path . --script res://tools/capture_telegraphs.gd -- <dir>
## With --bench (VSync off via override.cfg) it measures the GPU time of the
## sheet drawn into a very large viewport instead; --empty measures the sheet
## without telegraphs.

const PROGRESS := [0.08, 0.5, 0.97]


class Sheet extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(-100, -100, 1500, 1000), Color(0.18, 0.19, 0.23))
		if OS.get_cmdline_user_args().has("--empty"):
			return
		var y := 40.0
		for phase in 3:
			for progress: float in PROGRESS:
				var x := 30.0
				var at := Vector2(x, y)
				WarningEffects.lane(self, at, at + Vector2(150, 0), 2.5, Color(1, 0.48, 0.19, 0.9), progress, Transform2D.IDENTITY, PackedFloat32Array(), phase)
				WarningEffects.lane(self, at + Vector2(0, 30), at + Vector2(170, 10), 16.0, Color(0.5, 0.88, 0.14, 0.9), progress, Transform2D.IDENTITY, PackedFloat32Array(), phase)
				if phase == 0:
					WarningEffects.charge(self, at + Vector2(190, 10), at + Vector2(330, 10), 14.0, 90.0, Color(1, 0.28, 0.18, 0.95), progress)
				WarningEffects.capsule(self, at + Vector2(350, 10), at + Vector2(430, 30), 14.0, Color(1, 0.43, 0.25, 0.8), progress, Transform2D.IDENTITY, phase)
				WarningEffects.circle(self, at + Vector2(500, 15), 26.0, progress, WarningEffects.DEFAULT_COLOR, Transform2D.IDENTITY, phase)
				WarningEffects.ring(self, at + Vector2(570, 15), 14.0, 28.0, progress, phase > 0, phase == 1)
				WarningEffects.sector(self, at + Vector2(620, 15), Vector2.RIGHT, 60.0, 0.4, progress, phase > 0, phase == 1)
				WarningEffects.sector(self, at + Vector2(760, 15), Vector2.UP.rotated(0.3), 34.0, 2.2, progress, phase > 0, phase == 1)
				WarningEffects.timer(self, at + Vector2(830, 15), 16.0, progress, Color(1, 0.72, 0.27))
				AttackEffects.danger(self, at + Vector2(900, 15), 30.0, Color(1, 0.34, 0.29, 0.9), progress)
				AttackEffects.warning_ring(self, at + Vector2(980, 15), 22.0, progress, Color(1, 0.72, 0.27))
				y += 72.0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var bench := OS.get_cmdline_user_args().has("--bench")
	var viewport := SubViewport.new()
	viewport.size = Vector2i(16384, 9216) if bench else Vector2i(2560, 1440)
	viewport.size_2d_override = Vector2i(1280, 720)
	viewport.size_2d_override_stretch = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var sheet := Sheet.new()
	viewport.add_child(sheet)
	if bench:
		Engine.max_fps = 0
		RenderingServer.viewport_set_measure_render_time(viewport.get_viewport_rid(), true)
		var best := INF
		for round in 5:
			for frame in 20:
				await process_frame
			var gpu := 0.0
			for frame in 60:
				await process_frame
				gpu += RenderingServer.viewport_get_measured_render_time_gpu(viewport.get_viewport_rid())
			best = minf(best, gpu / 60.0)
		print("telegraph sheet: %.2f ms GPU" % best)
		quit()
		return
	for frame in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var out := OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else OS.get_user_data_dir()
	viewport.get_texture().get_image().save_png(out.path_join("telegraphs.png"))
	quit()
