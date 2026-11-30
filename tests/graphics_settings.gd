extends "res://tests/support/test_runtime.gd"


func _initialize() -> void:
	call_deferred("_run")

func _frames(policy: AdaptiveGraphics, fps: int, count: int) -> void:
	for frame in range(count):
		policy.observe_frame(1.0 / fps)

func _check_adaptive_policy() -> void:
	var policy: AdaptiveGraphics = load("res://scripts/systems/adaptive_graphics.gd").new()
	check(not policy.economy, "automatic graphics start at reduced resolution")
	check(not policy.observe_frame(3.0) and not policy.economy, "startup stall reduced the resolution")
	_frames(policy, 16, 32)
	check(not policy.economy, "two low-FPS windows triggered the fallback")
	_frames(policy, 32, 32)
	check(policy.low_fps_windows == 0, "recovered FPS did not interrupt the low-FPS streak")
	policy.observe_frame(2.0)
	check(not policy.economy, "a single long stall triggered the fallback")
	_frames(policy, 32, 32)
	_frames(policy, 20, 80)
	check(not policy.economy and policy.low_fps_windows == 0, "exactly 20 FPS triggered the fallback")
	_frames(policy, 16, 32)
	policy.suspend()
	check(policy.low_fps_windows == 0 and policy.sample_frames == 0, "pause retained a partial FPS sample")
	policy.observe_frame(3.0)
	_frames(policy, 16, 32)
	check(not policy.economy, "pause retained a prior low-FPS streak")
	_frames(policy, 16, 16)
	check(policy.economy, "three low-FPS windows did not trigger the fallback")
	_frames(policy, 60, 240)
	policy.suspend()
	check(policy.economy, "recovered FPS or a pause switched the resolution back during a run")
	policy.reset()
	check(not policy.economy and policy.warmup_elapsed == 0, "new run did not restore full resolution")

func _check_render_steps_policy() -> void:
	check(DynamicRenderScale.render_height(2160.0, 0) == 2160 and DynamicRenderScale.render_height(1000.0, 1728) == 1000, "render height ignores the native size")
	check(DynamicRenderScale.next_cap(2160) == 1728 and DynamicRenderScale.next_cap(800) == 720 and DynamicRenderScale.next_cap(720) == 0, "render steps do not shrink by a fifth down to the layout height")
	check(is_equal_approx(DynamicRenderScale.scale_for(2160.0, 1728), 0.8) and is_equal_approx(DynamicRenderScale.scale_for(1000.0, 1728), 1.0), "render scale does not match the cap")
	var steps := DynamicRenderScale.new()
	check(not steps.observe_frame(3.0), "startup stall lowered the resolution")
	for frame in 60:
		check(not steps.observe_frame(1.0 / 55.0), "55 FPS lowered the resolution")
	var stepped := false
	for frame in 80:
		stepped = steps.observe_frame(1.0 / 40.0) or stepped
	check(stepped and steps.warmup_elapsed < DynamicRenderScale.WARMUP_SECONDS, "two slow seconds did not lower the resolution and settle again")

func _check_session_render_steps(session: Node) -> void:
	session.display_profile_override = &"web"
	session.set_graphics_mode(0)
	session.native_render_height = 2160.0
	check(session.render_height() == 0, "native web resolution reported as lowered")
	session.render_scale.observe_frame(3.0)
	for frame in 40:
		session.render_scale.observe_frame(1.0 / 40.0)
	for frame in 39:
		session.render_scale.observe_frame(1.0 / 40.0)
	session.graphics_sample_us = Time.get_ticks_usec() - 62500
	session.update_graphics_performance(true)
	check(session.render_height() == 1728 and not session.economy_graphics(), "slow web combat did not lower the resolution one step")
	var saved := ConfigFile.new()
	saved.load(session.settings_path)
	check(int(saved.get_value("display", "web_render_height", 0)) == 1728, "the lowered resolution was not remembered")
	var heights: Array[int] = []
	for step in 6:
		session.step_render_down()
		heights.append(session.render_height())
	check(heights.slice(0, 4) == [1382, 1105, 884, 720], "steps did not shrink evenly to the layout height: %s" % [heights])
	check(session.economy_graphics(), "the lowest resolution did not hand over to economy mode")
	session.begin_graphics_run()
	check(not session.economy_graphics() and session.render_height() == 720, "a new run forgot the found resolution")
	session.set_graphics_mode(0)
	check(session.render_height() == 0, "choosing a graphics mode did not restart at native resolution")
	session.set_graphics_mode(2)
	session.settings_data.web_render_height = 1000
	check(session.render_height() == 0, "full mode used the automatic resolution steps")
	session.display_profile_override = &""
	session.native_render_height = 0.0
	session.set_graphics_mode(0)
	check(session.render_height() == 0, "desktop used the web resolution steps")

func _run() -> void:
	_check_adaptive_policy()
	_check_render_steps_policy()
	var session: Node = root.get_node("GameSession")
	var prior_path: String = session.settings_path
	var prior_mode: int = session.graphics_mode
	session.settings_path = "user://test_graphics_settings.cfg"
	check(not session.use_economy_graphics(0, false) and session.use_economy_graphics(0, true), "automatic graphics do not follow the measured fallback state")
	check(session.use_economy_graphics(1, false) and not session.use_economy_graphics(2, true), "explicit graphics choice does not override automatic selection")
	root.size = Vector2i(2400, 1080)
	root.content_scale_size = Vector2i(1040, 600)
	var menu: GameMenu = load("res://scenes/ui/game_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	menu._show_options()
	menu.graphics_option.select(1)
	menu.graphics_option.item_selected.emit(1)
	await process_frame
	await process_frame
	check(session.graphics_mode == 1 and root.content_scale_mode == Window.CONTENT_SCALE_MODE_VIEWPORT, "economy choice did not limit rendering resolution")
	check(root.content_scale_size == Vector2i(1040, 600), "graphics mode changed the logical mobile layout")
	var logical_size := menu.root_control.size
	check(is_equal_approx(logical_size.y, 600), "economy mode changed logical height")
	var panel := menu.stage.panel.get_global_rect()
	check(panel.position.y >= 0 and panel.end.y <= 600, "landscape graphics options overflow the screen")
	check(menu.graphics_option.get_global_rect().end.x <= logical_size.x, "graphics selector overflowed the panel")
	menu.graphics_option.select(2)
	menu.graphics_option.item_selected.emit(2)
	await process_frame
	await process_frame
	check(root.content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS and menu.root_control.size.is_equal_approx(logical_size), "full mode changed layout instead of rendering quality")
	var saved := ConfigFile.new()
	check(saved.load(session.settings_path) == OK and saved.get_value("display", "graphics_mode", -1) == 2, "graphics preference was not saved")
	session.graphics_mode = 0
	session._ready()
	check(session.graphics_mode == 2, "restart lost the graphics preference")
	menu._show_options()
	check(menu.graphics_option.selected == 2, "reopened options show the wrong preference")
	session.set_graphics_mode(0)
	check(not session.economy_graphics() and root.content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS, "automatic selection did not start at full resolution")
	session.adaptive_graphics.observe_frame(3.0)
	_frames(session.adaptive_graphics, 16, 32)
	session.graphics_sample_us = Time.get_ticks_usec() - 62500
	session.update_graphics_performance(false)
	check(session.graphics_sample_us == -1 and session.adaptive_graphics.low_fps_windows == 0, "intermission did not reset sampling")
	session.adaptive_graphics.observe_frame(3.0)
	_frames(session.adaptive_graphics, 16, 32)
	paused = true
	session.update_graphics_performance(true)
	check(session.graphics_sample_us == -1 and session.adaptive_graphics.low_fps_windows == 0, "paused combat retained sampling")
	paused = false
	session.adaptive_graphics.observe_frame(3.0)
	_frames(session.adaptive_graphics, 16, 32)
	session._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	session.update_graphics_performance(true)
	check(session.graphics_sample_us == -1 and session.adaptive_graphics.low_fps_windows == 0, "background tab retained sampling")
	session._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	session.adaptive_graphics.observe_frame(3.0)
	_frames(session.adaptive_graphics, 16, 47)
	session.graphics_sample_us = Time.get_ticks_usec() - 62500
	session.update_graphics_performance(true)
	check(session.economy_graphics() and root.content_scale_mode == Window.CONTENT_SCALE_MODE_VIEWPORT, "measured low FPS did not change the rendering mode")
	check(menu.root_control.size.is_equal_approx(logical_size), "automatic fallback changed logical layout")
	saved.load(session.settings_path)
	check(session.graphics_mode == 0 and saved.get_value("display", "graphics_mode", -1) == 0, "automatic fallback overwrote the saved preference")
	session.update_graphics_performance(false)
	check(session.economy_graphics(), "intermission undid the automatic fallback")
	session.begin_graphics_run()
	check(not session.economy_graphics() and root.content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS, "new run retained automatic low resolution")
	session.adaptive_graphics.economy = true
	session.set_graphics_mode(2)
	check(not session.economy_graphics(), "manual full mode did not override the fallback")
	_check_session_render_steps(session)
	menu.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(session.settings_path))
	session.settings_path = prior_path
	session.graphics_mode = prior_mode
	root.size = Vector2i(1280, 720)
	root.content_scale_size = Vector2i(1280, 720)
	session.apply_graphics()
	if failures.is_empty():
		print("Denti graphics settings test passed")
	finish_checks()
