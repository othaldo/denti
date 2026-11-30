extends "res://tests/support/test_runtime.gd"

## Audio 3, Anzeige 4 (ein Monitor), Grafik 4, Bedienung 3.
var DESKTOP_CONTROLS := 15 + (1 if ReportUploader.configured() else 0)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.size = Vector2i(1280, 720)
	await process_frame
	var session: Node = root.get_node("GameSession")
	session.settings_path = "user://test_options_settings.cfg"
	var previous_master: int = session.master_volume_percent
	var previous_music: int = session.music_volume_percent
	var previous_sfx: int = session.sfx_volume_percent
	var previous_show_fps: bool = session.show_fps
	var previous_ui_sounds: bool = session.ui_sounds
	var previous_motion: bool = session.reduced_ui_motion
	var menu: GameMenu = load("res://scenes/ui/game_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	menu._show_options()
	await process_frame
	await process_frame
	if _setting_control_count(menu.stage.content) != DESKTOP_CONTROLS:
		_fail("options page has duplicate controls")
		return
	var controller_option: OptionButton = menu.settings_view.controller_option
	if controller_option.item_count != 4 or controller_option.get_item_text(3) != "Aus":
		_fail("controller mode choices are incomplete")
		return
	controller_option.select(3)
	controller_option.item_selected.emit(3)
	if session.controller_symbols != 3 or root.get_node("GameInput").using_controller:
		_fail("Off in the options menu did not disable controller input")
		return
	controller_option.select(0)
	controller_option.item_selected.emit(0)
	var master_bus := AudioServer.get_bus_index("Master")
	var music_bus := AudioServer.get_bus_index("Music")
	var sfx_bus := AudioServer.get_bus_index("SFX")
	if master_bus < 0 or music_bus < 0 or sfx_bus < 0:
		_fail("music or sound effects have no separate audio bus")
		return
	var master_slider: HSlider = menu.master_slider
	var music_slider: HSlider = menu.music_slider
	var sfx_slider: HSlider = menu.sfx_slider
	var track: StyleBox = master_slider.get_theme_stylebox("slider")
	var fill: StyleBox = master_slider.get_theme_stylebox("grabber_area")
	if track.get_minimum_size().y < 10.0 or fill.get_minimum_size().y < 10.0:
		_fail("audio sliders have no visible track")
		return
	var fps_toggle: CheckButton = menu.fps_toggle
	var ui_sound_toggle: CheckButton = menu.ui_sound_toggle
	var motion_toggle: CheckButton = menu.motion_toggle
	ui_sound_toggle.button_pressed = false
	motion_toggle.button_pressed = true
	var selected_fps: bool = not session.show_fps
	fps_toggle.button_pressed = selected_fps
	master_slider.value = 37.0
	music_slider.value = 62.0
	sfx_slider.value = 15.0
	await process_frame
	if _setting_control_count(menu.stage.content) != DESKTOP_CONTROLS or menu.fps_toggle != fps_toggle or menu.master_slider != master_slider or menu.music_slider != music_slider or menu.sfx_slider != sfx_slider or menu.ui_sound_toggle != ui_sound_toggle or menu.motion_toggle != motion_toggle:
		_fail("moving sliders duplicated options")
		return
	if session.ui_sounds or not session.reduced_ui_motion:
		_fail("UI sound and motion controls did not update independently")
		return
	if session.show_fps != selected_fps:
		_fail("FPS toggle did not change the setting")
		return
	if session.master_volume_percent != 37 or session.music_volume_percent != 62 or session.sfx_volume_percent != 15:
		_fail("sliders did not update independent volume settings")
		return
	if not is_equal_approx(AudioServer.get_bus_volume_linear(master_bus), 0.37) or not is_equal_approx(AudioServer.get_bus_volume_linear(music_bus), 0.62) or not is_equal_approx(AudioServer.get_bus_volume_linear(sfx_bus), 0.15):
		_fail("audio bus levels do not match the sliders")
		return
	if not _contains_text(master_slider.get_parent().get_parent(), "37%") or not _contains_text(music_slider.get_parent().get_parent(), "62%") or not _contains_text(sfx_slider.get_parent().get_parent(), "15%"):
		_fail("slider percentages did not update")
		return
	var saved_settings := ConfigFile.new()
	if saved_settings.load(session.settings_path) != OK or int(saved_settings.get_value("audio", "master", -1)) != 37 or int(saved_settings.get_value("audio", "music", -1)) != 62 or int(saved_settings.get_value("audio", "sfx", -1)) != 15 or bool(saved_settings.get_value("display", "show_fps", not selected_fps)) != selected_fps:
		_fail("options settings were not saved")
		return
	if not Rect2(0, 0, 1280, 720).encloses(menu.stage.panel.get_global_rect()):
		_fail("options panel exceeds the viewport")
		return
	var view: MenuSettings = menu.settings_view
	if menu.fullscreen_toggle != null or view.window_mode_option == null or view.vsync_toggle == null or view.fps_limit_option == null or view.monitor_option != null:
		_fail("desktop options do not offer window mode, VSync and frame limit")
		return
	view.window_mode_option.select(2)
	view.window_mode_option.item_selected.emit(2)
	await process_frame
	if session.window_mode != SessionSettings.WindowMode.EXCLUSIVE or not session.is_fullscreen() or not view.window_size_option.disabled or view.window_size_option.item_count != 1:
		_fail("exclusive fullscreen did not apply or offers resolutions it cannot render")
		return
	view.window_mode_option.select(0)
	view.window_mode_option.item_selected.emit(0)
	await process_frame
	if session.window_mode != SessionSettings.WindowMode.WINDOWED or view.window_size_option.disabled or view.window_size_option.item_count < 1:
		_fail("windowed mode did not offer window sizes")
		return
	if SessionSettings.usable_fps_limits(60, true) != [0, 30] or SessionSettings.usable_fps_limits(144, true) != [0, 30, 60, 120] or SessionSettings.usable_fps_limits(60, false) != SessionSettings.FPS_LIMITS:
		_fail("frame limits ignore VSync and refresh rate")
		return
	view.window_size_option.select(view.window_size_option.item_count - 1)
	view.window_size_option.item_selected.emit(view.window_size_option.item_count - 1)
	var chosen_size: Vector2i = session.window_size
	var limit_index := SessionSettings.FPS_LIMITS.find(144)
	view.fps_limit_option.select(limit_index)
	view.fps_limit_option.item_selected.emit(limit_index)
	view.vsync_toggle.button_pressed = false
	view.shake_toggle.button_pressed = false
	view.damage_numbers_option.select(2)
	view.damage_numbers_option.item_selected.emit(2)
	await process_frame
	if Engine.max_fps != 144 or session.vsync or session.screen_shake or session.damage_numbers != SessionSettings.DamageNumbers.OFF or chosen_size == Vector2i.ZERO:
		_fail("frame limit, VSync, shake or damage numbers did not apply")
		return
	saved_settings.load(session.settings_path)
	if int(saved_settings.get_value("display", "fps_limit", -1)) != 144 or bool(saved_settings.get_value("display", "vsync", true)) or bool(saved_settings.get_value("display", "screen_shake", true)) or int(saved_settings.get_value("display", "damage_numbers", -1)) != 2 or saved_settings.get_value("display", "window_size", Vector2i.ZERO) != chosen_size or int(saved_settings.get_value("display", "window_mode", -1)) != 0:
		_fail("display settings were not saved")
		return
	if _setting_control_count(menu.stage.content) != DESKTOP_CONTROLS:
		_fail("display options duplicated controls")
		return
	var back_button: Button = menu.actions[&"back"]
	back_button.pressed.emit()
	await process_frame
	if menu.page != &"home" or not menu.home.visible or not menu.actions.has(&"settings"):
		_fail("options back button failed")
		return
	var options_button: Button = menu.actions[&"settings"]
	options_button.pressed.emit()
	await process_frame
	if menu.page != &"options" or _setting_control_count(menu.stage.content) != DESKTOP_CONTROLS or menu.fps_toggle.button_pressed != selected_fps or int(menu.master_slider.value) != 37 or int(menu.music_slider.value) != 62 or int(menu.sfx_slider.value) != 15 or menu.ui_sound_toggle.button_pressed or not menu.motion_toggle.button_pressed:
		_fail("opening options again duplicated controls")
		return
	session.master_volume_percent = 100
	session.music_volume_percent = 100
	session.sfx_volume_percent = 100
	session.show_fps = not selected_fps
	session._ready()
	if session.master_volume_percent != 37 or session.music_volume_percent != 62 or session.sfx_volume_percent != 15 or session.show_fps != selected_fps or session.ui_sounds or not session.reduced_ui_motion:
		_fail("options settings did not load after a restart")
		return
	if session.fps_limit != 144 or session.vsync or session.screen_shake or session.damage_numbers != SessionSettings.DamageNumbers.OFF or session.window_size != chosen_size:
		_fail("display settings did not load after a restart")
		return
	if not await _check_profiles(session):
		return
	session.save_path = "user://test_options_run.json"
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	menu.queue_free()
	choose_panel(game.choice_panel, 0)
	if game.hud.fps_panel.visible != selected_fps:
		_fail("HUD did not apply saved FPS visibility")
		return
	var limits: Array[int] = [game._damage_number_limit()]
	session.set_damage_numbers(SessionSettings.DamageNumbers.FEW)
	limits.append(game._damage_number_limit())
	session.set_damage_numbers(SessionSettings.DamageNumbers.ALL)
	limits.append(game._damage_number_limit())
	if limits != [0, game.MAX_FEW_DAMAGE_NUMBERS, game.MAX_DAMAGE_NUMBERS]:
		_fail("damage number setting did not change the cosmetic budget: %s" % [limits])
		return
	game.camera_shake_time = 0.4
	await process_frame
	if game.camera_shake_time != 0.0 or game.player.get_node("Camera2D").offset != Vector2.ZERO:
		_fail("disabled screen shake still moved the camera")
		return
	if game.music.player.bus != &"Music" or game.music.outgoing.bus != &"Music":
		_fail("background music is not routed to Music")
		return
	for voice: AudioStreamPlayer in game.sound.voices:
		if voice.bus != &"SFX":
			_fail("sound effect is not routed to SFX")
			return
	game.wave.active = false
	game.game_menu.open_pause()
	if not paused or not game.game_menu.visible or not game.game_menu.actions.has(&"settings"):
		_fail("pause menu did not open")
		return
	var pause_options_button: Button = game.game_menu.actions[&"settings"]
	pause_options_button.pressed.emit()
	await process_frame
	if game.game_menu.page != &"options" or _setting_control_count(game.game_menu.stage.content) != DESKTOP_CONTROLS:
		_fail("pause options did not open cleanly")
		return
	var pause_music_slider: HSlider = game.game_menu.music_slider
	game.game_menu.fps_toggle.button_pressed = not selected_fps
	if session.show_fps == selected_fps or game.hud.fps_panel.visible == selected_fps:
		_fail("FPS display did not update while paused")
		return
	game.game_menu.fps_toggle.button_pressed = true
	await process_frame
	if not game.hud.fps_panel.visible or game.hud.fps_label.text == "FPS --":
		_fail("FPS counter did not refresh while paused")
		return
	game.game_menu.fps_toggle.button_pressed = false
	if game.hud.fps_panel.visible:
		_fail("FPS counter stayed visible after switching it off")
		return
	pause_music_slider.value = 23.0
	await process_frame
	if _setting_control_count(game.game_menu.stage.content) != DESKTOP_CONTROLS or game.game_menu.music_slider != pause_music_slider or session.music_volume_percent != 23:
		_fail("pause options duplicated controls")
		return
	(game.game_menu.actions[&"back"] as Button).pressed.emit()
	await process_frame
	if game.game_menu.page != &"home" or not game.game_menu.actions.has(&"continue") or not paused:
		_fail("pause options back button failed")
		return
	game.game_menu.close_pause()
	if paused:
		_fail("pause menu did not resume")
		return
	var legacy_path := "user://test_options_legacy.cfg"
	var legacy_settings := ConfigFile.new()
	legacy_settings.set_value("audio", "volume", 42)
	legacy_settings.save(legacy_path)
	session.settings_path = legacy_path
	session.master_volume_percent = 100
	session.music_volume_percent = 100
	session.sfx_volume_percent = 100
	session._ready()
	if session.master_volume_percent != 42 or session.music_volume_percent != 100 or session.sfx_volume_percent != 100:
		_fail("old volume setting was not migrated to Gesamt")
		return
	session.settings_path = "user://test_options_settings.cfg"
	session.clear_run()
	session.set_master_volume(previous_master)
	session.set_music_volume(previous_music)
	session.set_sfx_volume(previous_sfx)
	session.set_show_fps(previous_show_fps)
	session.set_ui_sounds(previous_ui_sounds)
	session.set_reduced_ui_motion(previous_motion)
	session.set_fullscreen(false)
	session.set_fps_limit(0)
	session.set_vsync(true)
	session.set_screen_shake(true)
	session.set_damage_numbers(SessionSettings.DamageNumbers.ALL)
	if FileAccess.file_exists(session.settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(session.settings_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(legacy_path))
	print("Denti options menu test passed")
	finish(0)


## Browser: nur Vollbild statt Fensteroptionen. Mobil: nur das Bildratenlimit.
func _check_profiles(session: Node) -> bool:
	var expected := {&"web": [true, false], &"mobile": [false, true]}
	for profile: StringName in expected:
		session.display_profile_override = profile
		var view := MenuSettings.new()
		root.add_child(view)
		view.configure(session)
		var has_fullscreen := view.fullscreen_toggle != null
		var has_limit := view.fps_limit_option != null
		var desktop_only := view.window_mode_option != null or view.window_size_option != null or view.vsync_toggle != null
		var count := view.setting_controls().size()
		view.free()
		if has_fullscreen != bool(expected[profile][0]) or has_limit != bool(expected[profile][1]) or desktop_only or count != 11 + (1 if ReportUploader.configured() else 0):
			session.display_profile_override = &""
			_fail("%s options show the wrong display settings" % profile)
			return false
	session.display_profile_override = &""
	await process_frame
	return true


func _fail(message: String) -> void:
	push_error(message)
	finish(1)


func _setting_control_count(node: Node) -> int:
	var count := int(node is HSlider or node is CheckButton or node is OptionButton)
	for child in node.get_children():
		count += _setting_control_count(child)
	return count


func _contains_text(node: Node, value: String) -> bool:
	if node is Label and node.text.replace(" ", "") == value:
		return true
	for child in node.get_children():
		if _contains_text(child, value):
			return true
	return false
