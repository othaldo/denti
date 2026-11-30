class_name MenuSettings
extends VBoxContainer

## The menu stage owns the heading, safe area, scrolling and UI scale.
## This form only presents settings and forwards changes to GameSession.

const TWO_COLUMN_WIDTH := 740.0
const ROW_HEIGHT := 48.0
const LABEL_SIZE := 18
const OPTION_WIDTH := 168.0

var master_slider: HSlider
var music_slider: HSlider
var sfx_slider: HSlider
## Nur im Browser; Desktop nutzt window_mode_option, Mobilgeräte nichts davon.
var fullscreen_toggle: CheckButton
var fps_toggle: CheckButton
var graphics_option: OptionButton
var window_mode_option: OptionButton
var window_size_option: OptionButton
var monitor_option: OptionButton
var vsync_toggle: CheckButton
var fps_limit_option: OptionButton
var shake_toggle: CheckButton
var enemy_warnings_toggle: CheckButton
var damage_numbers_option: OptionButton
var ui_sound_toggle: CheckButton
var motion_toggle: CheckButton
var report_toggle: CheckButton
var controller_option: OptionButton
var controller_row: BoxContainer

var session: Node
var columns: GridContainer
var audio_section: VBoxContainer
var other_sections: VBoxContainer
var _window_sizes: Array[Vector2i] = []
var _fps_choices: Array[int] = []
var _built := false


class SettingToggle extends CheckButton:

	const INNER_PADDING := 10.0
	const SWITCH_SIZE := Vector2(44, 24)

	func switch_rect() -> Rect2:
		return Rect2(Vector2(size.x - SWITCH_SIZE.x - INNER_PADDING, (size.y - SWITCH_SIZE.y) * 0.5), SWITCH_SIZE)

	func _draw() -> void:
		var track_rect := switch_rect()
		var fill := DentiUIStyle.GOLD if button_pressed else DentiUIStyle.RAISED.lightened(0.10)
		var track := StyleBoxFlat.new()
		track.bg_color = fill
		track.set_corner_radius_all(12)
		draw_style_box(track, track_rect)
		var knob_x := track_rect.end.x - 12.0 if button_pressed else track_rect.position.x + 12.0
		var knob_color := DentiUIStyle.GOLD_INK if button_pressed else DentiUIStyle.MUTED
		draw_circle(Vector2(knob_x, size.y * 0.5), 8.0, knob_color)


func configure(value: Node) -> void:
	assert(value != null, "MenuSettings needs a GameSession instance.")
	session = value
	if not _built:
		_build()
	_sync_values()


func _ready() -> void:
	resized.connect(_update_columns)
	if get_window() != null:
		get_window().size_changed.connect(_sync_window)
	_update_columns()


func _build() -> void:
	_built = true
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 0)
	columns = GridContainer.new()
	columns.name = "SettingsColumns"
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("h_separation", 64)
	columns.add_theme_constant_override("v_separation", 26)
	add_child(columns)
	var profile: StringName = session.call(&"display_profile")
	var left := _column()
	audio_section = _section("Audio", left)
	master_slider = _audio_row(audio_section, "Gesamt", "set_master_volume")
	music_slider = _audio_row(audio_section, "Musik", "set_music_volume")
	sfx_slider = _audio_row(audio_section, "SFX", "set_sfx_volume")
	other_sections = _column()
	if profile == &"desktop":
		_display_section(_section("Anzeige", other_sections))
	var graphics := _section("Grafik" if profile == &"desktop" else "Darstellung", left)
	if profile == &"web":
		fullscreen_toggle = _toggle(graphics, "Vollbild", "set_fullscreen")
	elif profile == &"mobile":
		fps_limit_option = _fps_limit_row(graphics)
	graphics_option = _option_row(graphics, "Qualität", ["Automatisch", "Sparsam", "Voll"],
		func(index: int) -> void: session.call(&"set_graphics_mode", index))
	damage_numbers_option = _option_row(graphics, "Schadenszahlen", ["Alle", "Wenige", "Aus"],
		func(index: int) -> void: session.call(&"set_damage_numbers", index))
	shake_toggle = _toggle(graphics, "Bildschirmwackeln", "set_screen_shake")
	enemy_warnings_toggle = _toggle(graphics, "Gegnerwarnungen", "set_enemy_warnings")
	enemy_warnings_toggle.tooltip_text = "Bosse und Elite warnen immer"
	fps_toggle = _toggle(graphics, "FPS anzeigen", "set_show_fps")
	var controls := _section("Bedienung", other_sections)
	ui_sound_toggle = _toggle(controls, "UI-Klänge", "set_ui_sounds")
	motion_toggle = _toggle(controls, "Reduzierte Bewegung", "set_reduced_ui_motion")
	if ReportUploader.configured():
		report_toggle = _toggle(controls, "Run-Daten teilen", "set_report_upload")
		report_toggle.tooltip_text = "Anonyme Run-Berichte an die Entwicklung senden"
	_controller_row(controls)
	_update_columns()


func _column() -> VBoxContainer:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 18)
	columns.add_child(column)
	return column


func _display_section(parent: VBoxContainer) -> void:
	window_mode_option = _option_row(parent, "Modus", ["Fenster", "Randlos", "Exklusiv"], func(index: int) -> void:
		session.call(&"set_window_mode", index)
		_sync_window.call_deferred()
	)
	# Im Fenster wählbar; im Vollbild gilt immer die Monitorauflösung.
	window_size_option = _option_row(parent, "Auflösung", [], func(index: int) -> void:
		if index >= 0 and index < _window_sizes.size():
			session.call(&"set_window_size", _window_sizes[index])
	)
	var screens := int(session.call(&"monitor_count"))
	if screens > 1:
		var names: Array[String] = []
		for index in screens:
			names.append("Monitor %d" % (index + 1))
		monitor_option = _option_row(parent, "Monitor", names, func(index: int) -> void:
			session.call(&"set_monitor", index)
			_sync_window.call_deferred()
		)
	vsync_toggle = _toggle(parent, "VSync", "set_vsync")
	vsync_toggle.toggled.connect(func(_enabled: bool) -> void: _sync_fps_limits())
	fps_limit_option = _fps_limit_row(parent)


func _fps_limit_row(parent: VBoxContainer) -> OptionButton:
	return _option_row(parent, "Bildrate", [], func(index: int) -> void:
		if index >= 0 and index < _fps_choices.size():
			session.call(&"set_fps_limit", _fps_choices[index])
	)


## Mit VSync heißt „ohne Limit“ Monitortakt; höhere Limits fehlen, weil sie
## nichts bewirken würden.
func _sync_fps_limits() -> void:
	if fps_limit_option == null:
		return
	_fps_choices = session.call(&"fps_limit_choices")
	var hz := int(session.call(&"refresh_rate"))
	var synced: bool = bool(session.get("vsync")) or session.call(&"display_profile") == &"mobile"
	fps_limit_option.clear()
	for limit in _fps_choices:
		if limit != 0:
			fps_limit_option.add_item(str(limit))
		elif synced and hz > 0:
			fps_limit_option.add_item("%d Hz" % hz)
		else:
			fps_limit_option.add_item("Unbegrenzt")
	fps_limit_option.select(maxi(_fps_choices.find(int(session.get("fps_limit"))), 0))


func _section(title: String, parent: Node) -> VBoxContainer:
	var section := VBoxContainer.new()
	section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	section.add_theme_constant_override("separation", 8)
	parent.add_child(section)
	var heading := Label.new()
	heading.text = title
	heading.add_theme_font_size_override("font_size", 22)
	heading.add_theme_color_override("font_color", DentiUIStyle.INK)
	section.add_child(heading)
	return section


## Zeilen erhalten denselben Innenabstand wie die Schalter, damit Beschriftungen
## und rechte Kanten aller Einstellungen fluchten.
func _row(parent: VBoxContainer) -> BoxContainer:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", int(SettingToggle.INNER_PADDING))
	margin.add_theme_constant_override("margin_right", int(SettingToggle.INNER_PADDING))
	parent.add_child(margin)
	var row := BoxContainer.new()
	row.custom_minimum_size.y = ROW_HEIGHT
	row.add_theme_constant_override("separation", 12)
	margin.add_child(row)
	return row


func _audio_row(parent: VBoxContainer, title: String, method: StringName) -> HSlider:
	var row := _row(parent)
	var label := _label(title)
	label.custom_minimum_size.x = 64.0
	row.add_child(label)
	var slider := HSlider.new()
	slider.name = "%sVolume" % title
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.step = 1.0
	slider.custom_minimum_size.y = ROW_HEIGHT
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.tooltip_text = "%s-Lautstärke" % title
	DentiUIStyle.style_slider(slider)
	var focus := _focus_box()
	slider.add_theme_stylebox_override("focus", focus)
	row.add_child(slider)
	var value_label := _label("100 %")
	value_label.custom_minimum_size.x = 56.0
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_color_override("font_color", DentiUIStyle.GOLD)
	row.add_child(value_label)
	slider.value_changed.connect(func(amount: float) -> void:
		var percent := roundi(amount)
		value_label.text = "%d %%" % percent
		session.call(method, percent)
	)
	slider.set_meta("value_label", value_label)
	return slider


func _toggle(parent: VBoxContainer, title: String, method: StringName) -> CheckButton:
	var toggle := SettingToggle.new()
	toggle.text = title
	toggle.custom_minimum_size.y = ROW_HEIGHT
	toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toggle.add_theme_font_size_override("font_size", LABEL_SIZE)
	DentiUIStyle.style_check_button(toggle)
	# Keep the native CheckButton semantics, input and focus. The quiet switch is
	# painted independently so the OS/default-theme check graphic cannot leak in.
	var image := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	var blank := ImageTexture.create_from_image(image)
	for icon in ["checked", "unchecked", "checked_disabled", "unchecked_disabled", "checked_mirrored", "unchecked_mirrored", "checked_disabled_mirrored", "unchecked_disabled_mirrored"]:
		toggle.add_theme_icon_override(icon, blank)
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var surface := StyleBoxEmpty.new()
		surface.content_margin_left = SettingToggle.INNER_PADDING
		surface.content_margin_right = 60.0 + SettingToggle.INNER_PADDING
		toggle.add_theme_stylebox_override(state, surface)
	toggle.add_theme_stylebox_override("focus", _focus_box())
	parent.add_child(toggle)
	DentiUIMotion.bind_button(toggle)
	toggle.toggled.connect(func(enabled: bool) -> void:
		session.call(method, enabled)
		toggle.queue_redraw()
		if method == &"set_fullscreen":
			_sync_window.call_deferred()
	)
	return toggle


func _option_row(parent: VBoxContainer, title: String, items: Array, on_select: Callable) -> OptionButton:
	var row := _row(parent)
	row.add_to_group(&"settings_option_rows")
	var label := _label(title)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var option := OptionButton.new()
	option.name = title
	option.custom_minimum_size = Vector2(OPTION_WIDTH, ROW_HEIGHT)
	option.clip_text = true
	for item in items:
		option.add_item(str(item))
	DentiUIStyle.style_button(option)
	var surface := DentiUIStyle._box(DentiUIStyle.PANEL, Color.TRANSPARENT, 10, 0)
	option.add_theme_stylebox_override("normal", surface)
	option.add_theme_stylebox_override("focus", _focus_box())
	option.add_theme_font_size_override("font_size", LABEL_SIZE)
	var popup := option.get_popup()
	popup.add_theme_font_size_override("font_size", LABEL_SIZE)
	popup.add_theme_constant_override("v_separation", 28)
	row.add_child(option)
	option.item_selected.connect(on_select)
	return option


func _controller_row(parent: VBoxContainer) -> void:
	controller_option = _option_row(parent, "Controller-Modus", ["Automatisch", "Xbox", "PlayStation", "Aus"],
		func(index: int) -> void: session.set_controller_symbols(index))
	controller_option.name = "ControllerSymbols"
	controller_row = controller_option.get_parent() as BoxContainer


func _label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", LABEL_SIZE)
	label.add_theme_color_override("font_color", DentiUIStyle.MUTED)
	return label


func _focus_box() -> StyleBoxFlat:
	var focus := DentiUIStyle._box(Color.TRANSPARENT, DentiUIStyle.INK, 10, 2)
	focus.draw_center = false
	focus.content_margin_left = 0.0
	focus.content_margin_right = 0.0
	focus.content_margin_top = 0.0
	focus.content_margin_bottom = 0.0
	return focus


func _sync_values() -> void:
	var sliders: Array[HSlider] = [master_slider, music_slider, sfx_slider]
	var values: Array[int] = [int(session.get("master_volume_percent")), int(session.get("music_volume_percent")), int(session.get("sfx_volume_percent"))]
	for index in sliders.size():
		var slider := sliders[index]
		slider.set_value_no_signal(values[index])
		var value_label := slider.get_meta("value_label") as Label
		value_label.text = "%d %%" % values[index]
	_sync_window()
	fps_toggle.set_pressed_no_signal(bool(session.get("show_fps")))
	shake_toggle.set_pressed_no_signal(bool(session.get("screen_shake")))
	enemy_warnings_toggle.set_pressed_no_signal(bool(session.get("enemy_warnings")))
	damage_numbers_option.select(clampi(int(session.get("damage_numbers")), 0, SessionSettings.DamageNumbers.OFF))
	_sync_fps_limits()
	if vsync_toggle != null:
		vsync_toggle.set_pressed_no_signal(bool(session.get("vsync")))
	ui_sound_toggle.set_pressed_no_signal(bool(session.get("ui_sounds")))
	motion_toggle.set_pressed_no_signal(bool(session.get("reduced_ui_motion")))
	if report_toggle != null:
		report_toggle.set_pressed_no_signal(bool(session.get("report_upload")))
	graphics_option.select(clampi(int(session.get("graphics_mode")), 0, 2))
	controller_option.select(clampi(int(session.get("controller_symbols")), 0, SessionSettings.ControllerMode.DISABLED))
	for control in setting_controls():
		if control is CheckButton:
			control.queue_redraw()


## Alle Bedienelemente der aktuellen Plattform, in Anzeigereihenfolge.
func setting_controls() -> Array[Control]:
	var controls: Array[Control] = []
	for control: Control in [master_slider, music_slider, sfx_slider, graphics_option, damage_numbers_option,
			shake_toggle, fps_toggle, fullscreen_toggle, window_mode_option, window_size_option, monitor_option,
			vsync_toggle, fps_limit_option, ui_sound_toggle, motion_toggle, report_toggle, controller_option]:
		if control != null:
			controls.append(control)
	return controls


func _sync_window() -> void:
	if session == null:
		return
	if is_instance_valid(fullscreen_toggle):
		fullscreen_toggle.set_pressed_no_signal(bool(session.call(&"is_fullscreen")))
		fullscreen_toggle.queue_redraw()
	if not is_instance_valid(window_mode_option):
		return
	session.call(&"sync_window_mode")
	var mode := int(session.get("window_mode"))
	window_mode_option.select(mode)
	var windowed := mode == SessionSettings.WindowMode.WINDOWED
	window_size_option.clear()
	if windowed:
		_window_sizes = session.call(&"window_size_choices")
		for option_size in _window_sizes:
			window_size_option.add_item("%d × %d" % [option_size.x, option_size.y])
		window_size_option.select(_window_sizes.find(session.call(&"current_window_size")))
	else:
		_window_sizes = []
		var native: Vector2i = session.call(&"monitor_size")
		window_size_option.add_item("Nativ" if native == Vector2i.ZERO else "%d × %d" % [native.x, native.y])
		window_size_option.select(0)
	window_size_option.disabled = not windowed
	_sync_fps_limits()
	if is_instance_valid(monitor_option):
		monitor_option.select(int(session.call(&"current_monitor")))


func _update_columns() -> void:
	if not is_instance_valid(columns):
		return
	columns.columns = 2 if size.x >= TWO_COLUMN_WIDTH else 1
	if is_instance_valid(controller_row): controller_row.vertical = size.x < 400
	for row in find_children("*", "BoxContainer", true, false):
		if row.is_in_group(&"settings_option_rows"):
			row.vertical = size.x < 400
