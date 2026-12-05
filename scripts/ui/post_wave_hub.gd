class_name PostWaveHub
extends CanvasLayer

## Short breather inside the arena after a wave (docs/POST_WAVE_HUB_IMPLEMENTATION.md):
## a compact wave report over the dimmed arena, one dominant "start next wave"
## action and small optional entries into shop, talents and enchanting.
## The hub only reads values; loot is booked during collection, never here.
## The celebration (pop-in, coins flying from Denti into the counter, point
## badges) plays once at the real wave end and never with reduced UI motion.

signal next_requested
signal shop_requested
signal talents_requested
signal enchant_requested

const CAPSULE: Texture2D = preload("res://assets/loot/upgrade_capsule.png")
const COIN_TICK: AudioStream = preload("res://assets/audio/sfx/pickup.wav")
const COUNT_DELAY := 0.3
const COUNT_SECONDS := 0.9
const COIN_FLIGHT := 0.42
const MAX_FLYING_COINS := 12
const PANEL_WIDTH := 980.0
const MARGIN := 16.0
## Portrait/narrow views keep the bottom HUD (health and level teeth) uncovered.
const HUD_CLEARANCE := 150.0
## Presses still held from the previous screen must not skip the hub.
const INPUT_GATE_MS := 250
const SHINE_PERIOD := 3.2
## Keeps the wave label at the top of the HUD readable.
const TOP_CLEARANCE := 64.0
const STAMP_AT := 0.32
const PAPER_GOLD := Color("a86b08")
const PAPER_MINT := Color("1d6e57")
const ENCHANT_ACCENT := Color("c3a3ff")
const STAMP_THUD: AudioStream = preload("res://assets/audio/sfx/bonus_stamp.wav")

var root: Control
var column: VBoxContainer
var panel_style: StyleBoxFlat
var dim: ColorRect
var panel: PanelContainer
var title_label: Label
var coin_icon: TextureRect
var coin_label: Label
var report_row: GridContainer
var gains_row: VBoxContainer
## Report entries and damage tubes; scrolls once they outgrow the stamp page.
var report_scroll: ScrollContainer
var report_header: HBoxContainer
var page_prev: Button
var page_next: Button
var model := {}
var history: Array = []
var selected_wave := 1
var actions: HBoxContainer
var shop_button: Button
var talent_button: Button
var enchant_button: Button
var next_button: Button
var shine: TextureRect
var gained_coins := 0
var shown_coins := 0
var count_tween: Tween
var count_pending := false
var input_ready_ms := 0
var return_focus: Button
var layout_queued := false
var slide := 0.0
var base_y := 0.0
var factor := 1.0
var coin_origin := Vector2(-1, -1)
var tick_player: AudioStreamPlayer
var effects: Array[Tween] = []
var shine_tween: Tween
var booklet: BonusBooklet
var shake := Vector2.ZERO
var _applied_shake_x := 0.0
var at_top := false
var stamp_player: AudioStreamPlayer
var report_texts := PackedStringArray()
var gain_texts := PackedStringArray()


func _ready() -> void:
	layer = 12
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.theme = MenuStyle.make_theme()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	# The arena stays visible; the dim only separates the report from the field.
	dim = ColorRect.new()
	dim.color = Color(DentiUIStyle.BACKGROUND, 0.32)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(dim)
	panel = PanelContainer.new()
	DentiUIStyle.style_dialog(panel)
	panel_style = (panel.get_theme_stylebox("panel") as StyleBoxFlat).duplicate()
	panel_style.bg_color = Color(DentiUIStyle.BACKGROUND, 0.95)
	panel_style.border_color = Color(DentiUIStyle.GOLD, 0.9)
	panel_style.set_border_width_all(2)
	panel_style.border_width_top = 5
	panel_style.set_corner_radius_all(20)
	panel_style.shadow_color = Color(0, 0, 0, 0.45)
	panel_style.shadow_size = 14
	panel_style.shadow_offset = Vector2(0, 6)
	panel_style.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", panel_style)
	root.add_child(panel)
	column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)

	# Bonusheft: stamp page left, this wave's report on the ruled right page.
	booklet = BonusBooklet.new()
	column.add_child(booklet)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	booklet.right.add_child(header)
	report_header = header
	page_prev = _flip_button("‹", "hub:page_prev", -1)
	header.add_child(page_prev)
	title_label = _label("", 30, BonusBooklet.INK)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.clip_text = true
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	header.add_child(title_label)
	page_next = _flip_button("›", "hub:page_next", 1)
	header.add_child(page_next)
	coin_icon = _icon(DentiUIIcons.hud(2), 34)
	header.add_child(coin_icon)
	coin_label = _label("+0", 28, PAPER_GOLD)
	coin_label.custom_minimum_size.x = 60
	coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(coin_label)
	report_row = GridContainer.new()
	report_row.columns = 1
	report_row.add_theme_constant_override("h_separation", 18)
	report_row.add_theme_constant_override("v_separation", 0)
	report_scroll = ScrollContainer.new()
	report_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	report_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	var bar := report_scroll.get_v_scroll_bar()
	var track := StyleBoxFlat.new()
	track.bg_color = Color(BonusBooklet.INK, 0.08)
	track.set_corner_radius_all(3)
	track.content_margin_left = 3
	track.content_margin_right = 3
	var grabber := StyleBoxFlat.new()
	grabber.bg_color = Color(BonusBooklet.INK, 0.4)
	grabber.set_corner_radius_all(3)
	grabber.content_margin_left = 3
	grabber.content_margin_right = 3
	bar.add_theme_stylebox_override("scroll", track)
	for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
		bar.add_theme_stylebox_override(state, grabber)
	booklet.right.add_child(report_scroll)
	var entries := VBoxContainer.new()
	entries.add_theme_constant_override("separation", 0)
	entries.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	entries.mouse_filter = Control.MOUSE_FILTER_IGNORE
	report_scroll.add_child(entries)
	entries.add_child(report_row)
	entries.add_child(booklet.tubes)
	# Earned points stay visible below the scrolling report.
	gains_row = VBoxContainer.new()
	gains_row.add_theme_constant_override("separation", 0)
	booklet.right.add_child(gains_row)
	booklet.right.add_child(booklet.ruled_fill)
	booklet.stamp_page.wave_picked.connect(_show_wave)

	actions = HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	column.add_child(actions)
	shop_button = _secondary("Einkaufen", DentiUIIcons.hud(2), "hub:shop")
	shop_button.pressed.connect(_activate.bind(shop_button, shop_requested))
	talent_button = _secondary("Talente", DentiUIIcons.hud(3), "hub:talents")
	talent_button.pressed.connect(_activate.bind(talent_button, talents_requested))
	enchant_button = _secondary("Verzaubern", CAPSULE, "hub:enchant")
	enchant_button.pressed.connect(_activate.bind(enchant_button, enchant_requested))

	next_button = Button.new()
	MenuStyle.action(next_button, true)
	next_button.custom_minimum_size.y = 58
	next_button.add_theme_font_size_override("font_size", 24)
	next_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_button.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	next_button.pressed.connect(_request_next)
	column.add_child(next_button)
	shine = TextureRect.new()
	shine.texture = _shine_texture()
	shine.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shine.stretch_mode = TextureRect.STRETCH_SCALE
	shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shine.visible = false
	next_button.add_child(shine)
	DentiUIMotion.bind_action(next_button)
	ControllerFocus.tag(next_button, "hub:next")
	ControllerPrompt.bind(next_button, &"ui_confirm", false)

	tick_player = AudioStreamPlayer.new()
	tick_player.stream = COIN_TICK
	tick_player.bus = &"SFX"
	tick_player.volume_db = -8.0
	tick_player.max_polyphony = 4
	add_child(tick_player)
	stamp_player = AudioStreamPlayer.new()
	stamp_player.stream = STAMP_THUD
	stamp_player.bus = &"SFX"
	stamp_player.volume_db = -3.0
	add_child(stamp_player)

	ControllerFocus.register(panel, _default_focus, 10)
	root.resized.connect(_queue_layout)
	panel.minimum_size_changed.connect(_queue_layout)
	get_viewport().size_changed.connect(_queue_layout)
	get_node("/root/GameInput").changed.connect(_sync_input_mode)
	visibility_changed.connect(_on_visibility_changed)
	hide()


## Small page-turn arrow beside the title; flips between the waves of this run.
func _flip_button(text: String, key: String, step: int) -> Button:
	var button := Button.new()
	button.text = text
	button.flat = true
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size = Vector2(34, 34)
	button.add_theme_font_size_override("font_size", 30)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, BonusBooklet.PEN if state != "font_color" else Color(BonusBooklet.INK, 0.55))
	button.add_theme_color_override("font_disabled_color", Color(BonusBooklet.INK, 0.12))
	button.tooltip_text = "Zurückblättern" if step < 0 else "Vorblättern"
	ControllerFocus.tag(button, key)
	button.pressed.connect(func() -> void: _show_wave(selected_wave + step, true))
	return button


func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _icon(texture: Texture2D, extent: float) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(extent, extent)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


## Entry tile: big icon, verb and what is waiting there. With something to
## spend it fills with its colour and carries a bobbing count badge.
func _secondary(text: String, icon: Texture2D, key: String) -> Button:
	var button := Button.new()
	MenuStyle.action(button)
	button.custom_minimum_size.y = 76
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.clip_text = true
	ControllerFocus.tag(button, key)
	var row := HBoxContainer.new()
	row.name = "Row"
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 12
	row.offset_right = -12
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(row)
	var art := _icon(icon, 44)
	art.name = "Art"
	row.add_child(art)
	var words := VBoxContainer.new()
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", -2)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(words)
	var verb := _label(text, 20, DentiUIStyle.INK)
	verb.name = "Verb"
	verb.clip_text = true
	words.add_child(verb)
	var note := _label("", 14, DentiUIStyle.MUTED)
	note.name = "Note"
	note.clip_text = true
	words.add_child(note)
	var badge := Label.new()
	badge.name = "Badge"
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_theme_font_size_override("font_size", 17)
	badge.add_theme_color_override("font_color", DentiUIStyle.GOLD_INK)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	badge.offset_left = -22
	badge.offset_top = -12
	badge.offset_right = 8
	badge.offset_bottom = 16
	# Wider amounts (coins) grow to the left, inside the tile.
	badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	badge.visible = false
	button.add_child(badge)
	actions.add_child(button)
	return button


## Fills one tile. `amount` > 0 means something is waiting to be spent there.
func _set_entry(button: Button, verb: String, note: String, accent: Color, amount: int, entry: String) -> void:
	var row := button.get_node("Row")
	(row.get_child(1).get_child(0) as Label).text = verb
	var note_label: Label = row.get_child(1).get_child(1)
	note_label.text = note
	var hot := amount > 0
	button.set_meta("entry_text", entry)
	button.set_meta("hot", hot)
	var verb_label: Label = row.get_child(1).get_child(0)
	verb_label.add_theme_color_override("font_color", accent.lightened(0.35) if hot else DentiUIStyle.INK)
	note_label.add_theme_color_override("font_color", accent if hot else DentiUIStyle.MUTED)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(16)
		style.set_border_width_all(2 if hot else 1)
		style.bg_color = Color(accent, 0.24 if state == "normal" else 0.34) if hot else Color(DentiUIStyle.RAISED, 0.9 if state == "normal" else 1.0)
		style.border_color = accent if hot else Color(DentiUIStyle.LINE, 0.8 if state == "normal" else 1.0)
		if state == "focus":
			style.bg_color = Color.TRANSPARENT
			style.border_color = DentiUIStyle.INK
			style.set_border_width_all(3)
		button.add_theme_stylebox_override(state, style)
	var badge: Label = button.get_node("Badge")
	badge.visible = hot
	badge.text = str(amount)
	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = accent
	badge_style.border_color = DentiUIStyle.BACKGROUND
	badge_style.set_border_width_all(2)
	badge_style.set_corner_radius_all(14)
	badge_style.content_margin_left = 7
	badge_style.content_margin_right = 7
	badge.add_theme_stylebox_override("normal", badge_style)


## Label of a tile as one line, e.g. "Talente verteilen · 2" (tests, tooltips).
func entry_text(button: Button) -> String:
	return str(button.get_meta("entry_text", ""))


## One pill of the wave report or the point gains.
func _chip(icon: Texture2D, text: String, color: Color, fill: Color, border: Color) -> PanelContainer:
	var chip := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(16)
	style.content_margin_left = 8
	style.content_margin_right = 12
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	chip.add_theme_stylebox_override("panel", style)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	chip.add_child(row)
	if icon != null: row.add_child(_icon(icon, 24))
	var label := _label(text, 16, color)
	label.name = "Text"
	row.add_child(label)
	return chip


## `model`: wave, coins, coins_gained, levels, levels_new, points, points_new,
## talents_available, can_continue, origin (Denti on screen) and the wave
## report (kills, taken, top_weapon, top_weapon_id, top_share, boss_seconds).
## `count_up` celebrates once per wave end; returning from a menu or resuming
## passes false.
func present(new_model: Dictionary, count_up: bool = false) -> void:
	var model := new_model
	var wave := int(model.get("wave", 1))
	var coins := maxi(int(model.get("coins", 0)), 0)
	var levels := maxi(int(model.get("levels", 0)), 0)
	var levels_new := clampi(int(model.get("levels_new", 0)), 0, levels)
	var points := maxi(int(model.get("points", 0)), 0)
	var points_new := clampi(int(model.get("points_new", 0)), 0, points)
	gained_coins = maxi(int(model.get("coins_gained", 0)), 0)
	coin_origin = model.get("origin", Vector2(-1, -1))
	self.model = model
	history = model.get("history", [])
	coin_label.tooltip_text = "%d Münzen in dieser Welle · %d verfügbar" % [gained_coins, coins]
	booklet.setup(history, wave, new_model.get("boss_preview", []))
	report_texts = report_parts(model)
	_build_gains(levels_new, points_new)
	_show_wave(wave)
	_set_entry(shop_button, "Einkaufen", ("1 Münze" if coins == 1 else "%d Münzen" % coins), DentiUIStyle.GOLD, coins, "Einkaufen · %d" % coins)
	shop_button.tooltip_text = "Shop öffnen"
	talent_button.visible = bool(model.get("talents_available", true))
	var talent_verb := "Talente verteilen" if levels > 0 else "Talentbaum"
	_set_entry(talent_button, talent_verb, ("%d %s frei" % [levels, "Punkt" if levels == 1 else "Punkte"]) if levels > 0 else "ansehen", DentiUIStyle.MINT, levels, "%s · %d" % [talent_verb, levels] if levels > 0 else talent_verb)
	talent_button.tooltip_text = "Levelpunkte: %d verfügbar" % levels
	# Always open for a look; points are only spent there by choice.
	_set_entry(enchant_button, "Verzaubern", ("%d %s frei" % [points, "Punkt" if points == 1 else "Punkte"]) if points > 0 else "ansehen", ENCHANT_ACCENT, points, "Verzaubern · %d" % points if points > 0 else "Verzaubern")
	enchant_button.tooltip_text = "Verzauberungspunkte: %d verfügbar" % points
	next_button.text = "Welle %d starten" % (wave + 1)
	next_button.tooltip_text = next_button.text
	next_button.disabled = not bool(model.get("can_continue", true))
	var appearing := not visible
	show()
	_stop_count()
	_stop_effects()
	if appearing:
		input_ready_ms = Time.get_ticks_msec() + INPUT_GATE_MS
	var motion := DentiUIMotion.enabled(self)
	if count_up and gained_coins > 0 and motion:
		_set_shown(0)
		count_pending = true
	else:
		_set_shown(gained_coins)
	_sync_input_mode()
	_layout()
	_queue_layout()
	if count_up and motion:
		_celebrate()
	elif appearing and motion:
		DentiUIMotion.reveal(panel)
	if motion: _start_shine()
	_focus_default.call_deferred()


## Right page: the report of one wave of this run. The current wave shows its
## coins and new points; earlier waves come from the saved wave summaries.
func _show_wave(wave: int, flip: bool = false) -> void:
	var current := int(model.get("wave", 1))
	var first_wave := int(history[0].wave) if not history.is_empty() else current
	wave = clampi(wave, first_wave, current)
	var changed := wave != selected_wave
	selected_wave = wave
	var entry: Dictionary = model if wave == current else _history_entry(wave)
	var page := booklet.stamp_page
	if wave < page.first or wave >= page.first + BonusBooklet.StampPage.COUNT:
		page.first = int((wave - 1) / BonusBooklet.StampPage.COUNT) * BonusBooklet.StampPage.COUNT + 1
	page.selected = wave
	page_prev.disabled = wave <= first_wave
	page_next.disabled = wave >= current
	if flip and changed and DentiUIMotion.enabled(self):
		_flip_page(func() -> void: _fill_page(entry, wave == current))
	else:
		_fill_page(entry, wave == current)


func _history_entry(wave: int) -> Dictionary:
	for entry in history:
		if int(entry.wave) == wave: return entry
	return {"wave": wave}


func _fill_page(entry: Dictionary, current: bool) -> void:
	var wave := int(entry.get("wave", 1))
	title_label.text = "Welle %d geschafft!" % wave if current else "Welle %d" % wave
	coin_icon.visible = current
	coin_label.visible = current
	gains_row.visible = current and not gain_texts.is_empty()
	_clear(report_row)
	var rows: Array = []
	if entry.has("kills"): rows.append(["Besiegt", str(int(entry.kills)), BonusBooklet.PEN, DentiUIIcons.stat(8)])
	if entry.has("taken"):
		var enemy := int(entry.get("enemy_taken", entry.taken))
		rows.append(["Gegnertreffer", str(enemy), BonusBooklet.PEN_RED if enemy > 0 else BonusBooklet.PEN_GREEN, DentiUIIcons.hud(0)])
	if int(entry.get("self_paid", 0)) > 0:
		rows.append(["Eigenschaden", str(int(entry.self_paid)), BonusBooklet.PEN, DentiUIIcons.stat(3)])
	if int(entry.get("healed", 0)) > 0:
		rows.append(["Geheilt", "+%d" % int(entry.healed), BonusBooklet.PEN_GREEN, DentiUIIcons.stat(5)])
	if int(entry.get("fee", 0)) > 0:
		rows.append([DentiAttributes.name_for(DentiAttributes.Type.HARVEST), "+%d" % int(entry.fee), PAPER_GOLD, DentiUIIcons.stat(DentiAttributes.ICONS[DentiAttributes.Type.HARVEST])])
	if float(entry.get("boss_seconds", 0.0)) > 0.0:
		rows.append(["Bosszeit", "%d s" % roundi(float(entry.boss_seconds)), PAPER_GOLD, DentiUIIcons.hud(5)])
	for row in rows:
		report_row.add_child(BonusBooklet.LedgerRow.new(row[0], row[1], row[2], false, row[3]))
	report_row.visible = not rows.is_empty()
	booklet.tubes.set_parts(entry.get("damage_parts", []))
	booklet.tubes.visible = not booklet.tubes.parts.is_empty()
	_queue_layout()


## Page turn: the right page folds to its spine, the next page unfolds.
func _flip_page(swap: Callable) -> void:
	var page: Control = booklet.right.get_parent()
	page.pivot_offset = Vector2(0, page.size.y * 0.5)
	var tween := _effect()
	tween.tween_property(page, "scale:x", 0.0, 0.09).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_callback(swap)
	tween.tween_property(page, "scale:x", 1.0, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _build_gains(levels_new: int, points_new: int) -> void:
	_clear(gains_row)
	gain_texts = PackedStringArray()
	if levels_new > 0:
		var text := "+%d %s" % [levels_new, "Talentpunkt" if levels_new == 1 else "Talentpunkte"]
		gain_texts.append(text)
		gains_row.add_child(BonusBooklet.LedgerRow.new("", text, BonusBooklet.PEN_GREEN, true, DentiUIIcons.hud(3)))
	if points_new > 0:
		var text := "+%d %s" % [points_new, "Verzauberungspunkt" if points_new == 1 else "Verzauberungspunkte"]
		gain_texts.append(text)
		gains_row.add_child(BonusBooklet.LedgerRow.new("", text, BonusBooklet.PEN_GREEN, true, CAPSULE))
	gains_row.visible = not gain_texts.is_empty()


func _clear(row: Container) -> void:
	for chip in row.get_children():
		row.remove_child(chip)
		chip.queue_free()


## Plain text of the shown wave report, e.g. for tests and tooltips.
func report_text() -> String:
	return " · ".join(report_texts)


func gains_text() -> String:
	return " · ".join(gain_texts)


## Real values of this wave only. Missing data is left out, never estimated.
static func report_parts(model: Dictionary) -> PackedStringArray:
	var parts := PackedStringArray()
	if model.has("kills"): parts.append("%d besiegt" % int(model.kills))
	if model.has("taken"): parts.append("%d Schaden erlitten" % int(model.taken))
	if str(model.get("top_weapon", "")) != "":
		parts.append("%s %d %%" % [model.top_weapon, roundi(float(model.get("top_share", 0.0)) * 100.0)])
	if float(model.get("boss_seconds", 0.0)) > 0.0:
		parts.append("Boss %d s" % roundi(float(model.boss_seconds)))
	return parts


## Wave report from the per-wave combat counters (reset in begin_wave, saved
## with the run). Damage share covers all damage dealt in this wave.
static func wave_report(telemetry: RunTelemetry, boss_wave: bool) -> Dictionary:
	return summary_report(telemetry.current_wave_summary(), boss_wave)


## Report values of one wave from its telemetry summary (current or saved).
## Optional values are only present when they happened.
static func summary_report(summary: Dictionary, boss_wave: bool) -> Dictionary:
	var taken := float(summary.get("damage_taken", 0.0))
	var result := {"kills": int(summary.get("kills", 0)), "taken": roundi(taken)}
	var self_paid := self_cost(summary)
	if roundi(self_paid) > 0:
		result["self_paid"] = roundi(self_paid)
		result["enemy_taken"] = roundi(maxf(taken - self_paid, 0.0))
	if roundi(float(summary.get("healing", 0.0))) > 0:
		result["healed"] = roundi(float(summary.healing))
	var fee := int((summary.get("gold_sources", {}) as Dictionary).get("harvest", 0))
	if fee > 0: result["fee"] = fee
	var weapon_damage: Dictionary = summary.get("weapon_damage", {})
	var total := float(summary.get("damage_dealt", 0.0))
	var best := ""
	var best_damage := 0.0
	for key in weapon_damage:
		var amount := float(weapon_damage[key])
		if amount > best_damage:
			best = str(key)
			best_damage = amount
	if best != "" and total > 0.0:
		var weapon := WeaponCatalog.by_id(StringName(best))
		result["top_weapon"] = weapon.display_name if weapon != null else best.replace("_", " ").capitalize()
		result["top_weapon_id"] = best
		result["top_share"] = clampf(best_damage / total, 0.0, 1.0)
	if boss_wave and float(summary.get("boss_ttk", 0.0)) > 0.0:
		result["boss_seconds"] = float(summary.boss_ttk)
	var parts := damage_parts(total, weapon_damage, summary.get("proc_damage", {}))
	if not parts.is_empty(): result["damage_parts"] = parts
	return result


## Health paid on purpose (Brausebatterie), not taken from enemies.
static func self_cost(summary: Dictionary) -> float:
	var hits: Dictionary = summary.get("hits_by_source", {})
	var entry: Array = hits.get("self_cost", [0, 0.0])
	return float(entry[1])


## All damage of one wave by source: the two strongest weapon types, other
## weapons, item/relic/talent effects and unattributed damage (rest).
static func damage_parts(total: float, weapon_damage: Dictionary, proc_damage: Dictionary) -> Array:
	if total <= 0.0: return []
	var weapons: Array = []
	var weapon_sum := 0.0
	for key in weapon_damage:
		var amount := float(weapon_damage[key])
		weapons.append([str(key), amount])
		weapon_sum += amount
	weapons.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	var effects := 0.0
	for key in proc_damage: effects += float(proc_damage[key])
	var parts: Array = []
	var shown := 0.0
	for index in mini(weapons.size(), 2):
		var weapon := WeaponCatalog.by_id(StringName(weapons[index][0]))
		var name: String = weapon.display_name if weapon != null else str(weapons[index][0]).capitalize()
		parts.append({"name": name, "share": weapons[index][1] / total, "color": Color("37b38e") if index == 0 else Color("4fa3d9")})
		shown += weapons[index][1]
	parts.append({"name": "Weitere Waffen", "share": (weapon_sum - shown) / total, "color": Color("8fb6c9")})
	parts.append({"name": "Effekte", "share": effects / total, "color": Color("a77de0")})
	parts.append({"name": "Sonstiges", "share": maxf(total - weapon_sum - effects, 0.0) / total, "color": Color("b8a99a")})
	return parts.filter(func(part: Dictionary) -> bool: return float(part.share) >= 0.01)


## Bonusheft stamp of one wave from its real values. Only enemy hits count:
## health paid on purpose for a weapon does not spoil a clean wave.
static func stamp_kind(wave: int, enemy_taken: float) -> StringName:
	if wave > WaveController.MAX_WAVES: return &"endless"
	if wave == WaveController.MAX_WAVES: return &"final"
	if WaveController.is_boss_wave(wave): return &"boss"
	return &"clean" if enemy_taken <= 0.0 else &"normal"


## Every wave of this run (current one included) as stamp plus report.
static func run_history(telemetry: RunTelemetry) -> Array:
	var result: Array = []
	for summary in telemetry.wave_summaries():
		var wave := int(summary.get("wave", 0))
		if wave <= 0: continue
		var entry := summary_report(summary, WaveController.is_boss_wave(wave))
		entry["wave"] = wave
		entry["kind"] = stamp_kind(wave, float(entry.get("enemy_taken", entry.taken)))
		result.append(entry)
	return result


func input_ready() -> bool:
	return visible and Time.get_ticks_msec() >= input_ready_ms


func _default_focus() -> Control:
	return return_focus if return_focus != null and ControllerFocus.available(return_focus) else next_button


func _focus_default() -> void:
	if not is_inside_tree() or not visible or not get_node("/root/GameInput").navigation_active: return
	var target := _default_focus()
	if not ControllerFocus.available(target): return
	target.grab_focus()


func _sync_input_mode() -> void:
	if not is_inside_tree(): return
	ControllerFocus.style_buttons(panel, get_node("/root/GameInput").navigation_active)
	if visible: _queue_layout()


func _queue_layout() -> void:
	if layout_queued or not is_inside_tree(): return
	layout_queued = true
	_layout.call_deferred()


## Bottom center of the safe area, so Denti in the middle of the arena stays free.
func _layout() -> void:
	layout_queued = false
	if not is_inside_tree() or root.size.x < 1: return
	factor = MenuLayout.ui_scale(get_viewport())
	var safe := ControllerActionBar.content_rect(root, HUDLayout.safe_rect(root.size))
	var width := minf(PANEL_WIDTH, safe.size.x / factor - MARGIN * 2.0)
	var compact := safe.size.y / factor < 420.0
	panel_style.set_content_margin_all(12 if compact else 18)
	column.add_theme_constant_override("separation", 6 if compact else 10)
	booklet.set_compact(compact, safe.size.x / factor < PANEL_WIDTH + MARGIN * 2.0)
	title_label.add_theme_font_size_override("font_size", 18 if compact else 30)
	coin_label.add_theme_font_size_override("font_size", 20 if compact else 28)
	coin_icon.custom_minimum_size = Vector2.ONE * (24 if compact else 34)
	# Compact views write the entries in two columns to stay on one page.
	report_row.columns = 2 if compact else 1
	for row in report_row.get_children() + gains_row.get_children():
		if row is BonusBooklet.LedgerRow: row.set_compact(compact)
	_fit_report()
	for button in [page_prev, page_next]:
		button.custom_minimum_size = Vector2.ONE * (24 if compact else 34)
		button.add_theme_font_size_override("font_size", 22 if compact else 30)
	for button in [shop_button, talent_button, enchant_button]:
		button.custom_minimum_size.y = 46 if compact else 76
		var art: TextureRect = button.get_node("Row").get_child(0)
		art.custom_minimum_size = Vector2.ONE * (26 if compact else 44)
		var words: Node = button.get_node("Row").get_child(1)
		words.get_child(0).add_theme_font_size_override("font_size", 15 if compact else 20)
		words.get_child(1).add_theme_font_size_override("font_size", 11 if compact else 14)
	next_button.custom_minimum_size.y = 44 if compact else 66
	next_button.add_theme_font_size_override("font_size", 18 if compact else 26)
	var bottom := (8.0 if compact else MARGIN) * factor
	if not compact and safe.size.x / factor < width + HUD_CLEARANCE * 2.0:
		bottom = HUD_CLEARANCE * factor
	panel.scale = Vector2.ONE * factor
	panel.custom_minimum_size.x = width
	panel.size = Vector2(width, panel.get_combined_minimum_size().y)
	var extent := panel.size * factor
	panel.position = Vector2(safe.get_center().x - extent.x * 0.5, safe.end.y - extent.y - bottom)
	# Denti in the lower half: the booklet moves up so Denti stays in view.
	at_top = coin_origin.y > safe.get_center().y and coin_origin.y < root.size.y
	if at_top: panel.position.y = safe.position.y + (TOP_CLEARANCE if not compact else 8.0) * factor
	base_y = maxf(panel.position.y, safe.position.y)
	_place()
	shine.size = Vector2(90, next_button.size.y + 20)
	shine.position = Vector2(-shine.size.x - 20, -10)


## The right page is never taller than the stamp page: the report scrolls.
func _fit_report() -> void:
	var content := (report_scroll.get_child(0) as Control).get_combined_minimum_size().y
	var room := booklet.stamp_page.get_combined_minimum_size().y - booklet.vertical_margin() - report_header.get_combined_minimum_size().y
	if gains_row.visible: room -= gains_row.get_combined_minimum_size().y
	# Whole ruled lines only, so no entry is cut in half at the page edge.
	var row := booklet.tubes.row_height
	report_scroll.custom_minimum_size.y = minf(content, maxf(floorf(room / row) * row, row * 2.0))
	report_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if content > report_scroll.custom_minimum_size.y + 0.5 else ScrollContainer.SCROLL_MODE_DISABLED


func _activate(button: Button, request: Signal) -> void:
	if button.disabled or not button.visible or not input_ready(): return
	return_focus = button
	request.emit()


func _request_next() -> void:
	if next_button.disabled or not input_ready(): return
	return_focus = null
	next_requested.emit()


# --- Celebration ---------------------------------------------------------

func _effect() -> Tween:
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	effects.append(tween)
	return tween


func _set_slide(value: float) -> void:
	slide = value
	_place()


func _place() -> void:
	panel.position.y = base_y + (-slide if at_top else slide) * factor + shake.y
	panel.position.x = round(panel.position.x - _applied_shake_x + shake.x)
	_applied_shake_x = shake.x


func _set_shake(strength: float) -> void:
	shake = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength * factor
	_place()


## Panel rises out of the arena, the title stamps in, report chips pop one by
## one, coins fly from Denti into the counter, then the new points light up.
func _celebrate() -> void:
	panel.modulate.a = 0.0
	slide = 48.0
	var rise := _effect().set_parallel()
	rise.tween_method(_set_slide, 48.0, 0.0, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	rise.tween_property(panel, "modulate:a", 1.0, 0.18)
	_pop(title_label, 0.08, 0.45, 1.0, -0.06, 8)
	var delay := 0.2
	for chip in report_row.get_children():
		_pop(chip, delay, 0.6)
		delay += 0.07
	for chip in gains_row.get_children():
		chip.modulate.a = 0.0
	var gains_at := COUNT_DELAY + COUNT_SECONDS if count_pending else delay + 0.1
	_begin_count()
	_stamp_in()
	booklet.tubes.grow = 0.0
	var squeeze := _effect()
	squeeze.tween_interval(STAMP_AT + 0.2)
	squeeze.tween_property(booklet.tubes, "grow", 1.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var index := 0
	for chip in gains_row.get_children():
		_pop(chip, gains_at + index * 0.12, 0.3, 1.0, 0.0, 5)
		index += 1


## The stamp of this wave drops onto its field and thuds into the page.
func _stamp_in() -> void:
	var page := booklet.stamp_page
	var kind: StringName = page.entries.get(page.current, &"normal")
	page.landing = 0.0
	page.tool_lift = 1.0
	page.tool_alpha = 0.0
	var tween := _effect()
	# Hover above the field, wind up a little, slam down.
	tween.tween_interval(STAMP_AT - 0.2)
	tween.tween_property(page, "tool_alpha", 1.0, 0.1)
	tween.tween_property(page, "tool_lift", 1.15, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(page, "tool_lift", 0.0, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(func() -> void:
		page.landing = 1.0
		if DisplayServer.get_name() != "headless" and stamp_player.is_inside_tree():
			# Star and crown stamps land a little heavier.
			stamp_player.pitch_scale = 1.0 if kind == &"normal" else 0.84
			stamp_player.play()
		_ink_burst(page.get_global_transform() * page.current_center())
	)
	tween.set_parallel()
	tween.tween_method(func(t: float) -> void: _set_shake(7.0 * (1.0 - t)), 0.0, 1.0, 0.24)
	tween.set_parallel(false)
	tween.tween_callback(func() -> void: _set_shake(0.0))
	tween.tween_property(page, "tool_lift", 1.3, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(page, "tool_alpha", 0.0, 0.22).set_delay(0.06)


## Ink drops flung from the landing stamp.
func _ink_burst(center: Vector2) -> void:
	var color: Color = BonusBooklet.STAMP_COLORS.get(booklet.stamp_page.entries.get(booklet.stamp_page.current, &"normal"), BonusBooklet.STAMP_COLORS[&"normal"])
	for index in 9:
		var drop: Control
		var atlas := booklet.stamp_page.impressions
		if atlas:
			var splash := AtlasTexture.new()
			splash.atlas = atlas
			splash.region = BonusBooklet.stamp_region(BonusBooklet.FIRST_SPLAT + index % 3)
			var sprite := TextureRect.new()
			sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			sprite.texture = splash
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			drop = sprite
		else:
			drop = ColorRect.new()
		drop.self_modulate = Color(color, 0.85)
		drop.size = Vector2.ONE * randf_range(3.0, 7.0) * factor
		drop.pivot_offset = drop.size * 0.5
		drop.position = center - drop.size * 0.5
		drop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(drop)
		var angle := TAU * (float(index) + randf_range(-0.3, 0.3)) / 9.0
		var tween := _effect().set_parallel()
		tween.tween_property(drop, "position", drop.position + Vector2.from_angle(angle) * randf_range(26.0, 54.0) * factor, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(drop, "rotation", randf_range(-3.0, 3.0), 0.32)
		tween.tween_property(drop, "modulate:a", 0.0, 0.2).set_delay(0.22)
		tween.chain().tween_callback(drop.queue_free)


func _pop(control: Control, delay: float, from_scale: float, to_alpha: float = 1.0, from_rotation: float = 0.0, sparkles: int = 0) -> void:
	control.modulate.a = 0.0
	control.scale = Vector2.ONE * from_scale
	control.rotation = from_rotation
	var tween := _effect()
	tween.tween_interval(delay)
	tween.tween_callback(func() -> void:
		control.pivot_offset = control.size * 0.5
		if sparkles > 0: _burst_at(control, sparkles, 0.0)
	)
	tween.set_parallel()
	tween.tween_property(control, "modulate:a", to_alpha, 0.12)
	tween.tween_property(control, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(control, "rotation", 0.0, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Small sparkles thrown out of a control's center, behind nothing important.
func _burst_at(control: Control, count: int, delay: float) -> void:
	if not visible or not is_instance_valid(control): return
	var center := control.get_global_rect().get_center()
	for index in count:
		var star := _icon(DentiUIIcons.hud(1), 24)
		star.size = Vector2.ONE * 24 * factor
		star.pivot_offset = star.size * 0.5
		star.position = center - star.size * 0.5
		star.modulate.a = 0.0
		root.add_child(star)
		var angle := TAU * (float(index) + randf_range(-0.25, 0.25)) / float(count)
		var reach := randf_range(60.0, 110.0) * factor
		var tween := _effect().set_parallel()
		tween.tween_property(star, "modulate:a", 1.0, 0.05).set_delay(delay)
		tween.tween_property(star, "position", star.position + Vector2.from_angle(angle) * reach, 0.5).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(star, "rotation", randf_range(-2.0, 2.0), 0.5).set_delay(delay)
		tween.tween_property(star, "scale", Vector2.ONE * 0.3, 0.5).set_delay(delay)
		tween.tween_property(star, "modulate:a", 0.0, 0.22).set_delay(delay + 0.28)
		tween.chain().tween_callback(star.queue_free)


## Waits for a running screen blend; the count must be seen, not hidden behind it.
func _begin_count() -> void:
	if not count_pending or not visible: return
	var transitions := get_node_or_null("/root/SceneTransitions")
	if transitions != null and transitions.active:
		if not transitions.completed.is_connected(_begin_count):
			transitions.completed.connect(_begin_count, CONNECT_ONE_SHOT)
		return
	count_pending = false
	coin_label.pivot_offset = coin_label.size * 0.5
	count_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	count_tween.tween_method(func(value: float) -> void: _set_shown(roundi(value)), 0.0, float(gained_coins), COUNT_SECONDS).set_delay(COUNT_DELAY).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	count_tween.tween_property(coin_label, "scale", Vector2.ONE * 1.3, 0.08)
	count_tween.tween_property(coin_label, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_fly_coins.call_deferred()


## Coins arc from Denti (or the arena above the panel) into the counter; each
## arrival bumps the coin and ticks a little higher.
func _fly_coins() -> void:
	if not visible: return
	var amount := mini(gained_coins, MAX_FLYING_COINS)
	if amount <= 0: return
	var target := coin_icon.get_global_rect().get_center()
	var origin := coin_origin
	if origin.x < 0 or not root.get_rect().has_point(origin):
		origin = Vector2(panel.get_global_rect().get_center().x, panel.position.y - 160.0 * factor)
	var travel := COIN_FLIGHT
	var spread := maxf(COUNT_DELAY + COUNT_SECONDS - travel, 0.1)
	for index in amount:
		var coin := _icon(DentiUIIcons.hud(2), 26)
		coin.size = Vector2.ONE * 26 * factor
		coin.pivot_offset = coin.size * 0.5
		coin.modulate.a = 0.0
		root.add_child(coin)
		var start := origin + Vector2(randf_range(-26, 26), randf_range(-20, 10)) * factor
		var bend := (start + target) * 0.5 + Vector2(randf_range(-120, 120), randf_range(-170, -90)) * factor
		var delay := spread * float(index) / float(amount)
		var pitch := 0.9 + 0.6 * float(index) / float(maxi(amount - 1, 1))
		var path := func(t: float) -> void:
			var a := start.lerp(bend, t)
			var b := bend.lerp(target, t)
			coin.position = a.lerp(b, t) - coin.size * 0.5
			coin.scale = Vector2.ONE * lerpf(1.15, 0.7, t)
		path.call(0.0)
		var tween := _effect()
		tween.tween_interval(delay)
		tween.tween_property(coin, "modulate:a", 1.0, 0.06)
		tween.tween_method(path, 0.0, 1.0, travel).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_callback(func() -> void:
			coin.queue_free()
			_bump_coin(pitch)
		)


func _bump_coin(pitch: float) -> void:
	coin_icon.pivot_offset = coin_icon.size * 0.5
	coin_icon.scale = Vector2.ONE * 1.28
	var tween := _effect()
	tween.tween_property(coin_icon, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if DisplayServer.get_name() != "headless" and tick_player.is_inside_tree():
		tick_player.pitch_scale = pitch
		tick_player.play()


## A soft light sweep across the main action now and then: "this is the way on".
func _start_shine() -> void:
	if shine_tween != null and shine_tween.is_valid(): return
	# Badges of tiles with waiting points bob gently: "something to collect here".
	var bob := _effect().set_loops()
	bob.tween_method(_bob_badges, 0.0, TAU, 1.1)
	shine_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_loops()
	shine_tween.tween_interval(1.4)
	shine_tween.tween_callback(func() -> void:
		shine.visible = not next_button.disabled
		shine.size = Vector2(90, next_button.size.y + 20)
		shine.position = Vector2(-shine.size.x - 20, -10)
	)
	shine_tween.tween_method(func(x: float) -> void: shine.position.x = x * (next_button.size.x + shine.size.x + 40.0) - shine.size.x - 20.0, 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	shine_tween.tween_callback(func() -> void: shine.visible = false)
	shine_tween.tween_interval(SHINE_PERIOD - 1.4)


func _bob_badges(phase: float) -> void:
	for button in [shop_button, talent_button, enchant_button]:
		var badge: Label = button.get_node("Badge")
		badge.pivot_offset = badge.size * 0.5
		badge.scale = Vector2.ONE * (1.0 + 0.12 * maxf(sin(phase), 0.0))
		badge.position.y = -12.0 - 3.0 * maxf(sin(phase), 0.0)


func _shine_texture() -> Texture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	gradient.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.42), Color(1, 1, 1, 0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0, 0.3)
	texture.fill_to = Vector2(1, 0.7)
	texture.width = 64
	texture.height = 64
	return texture


func _stop_effects() -> void:
	for tween in effects:
		if tween != null and tween.is_valid(): tween.kill()
	effects.clear()
	if shine_tween != null and shine_tween.is_valid(): shine_tween.kill()
	shine_tween = null
	shine.visible = false
	for child in root.get_children():
		if child != dim and child != panel:
			root.remove_child(child)
			child.queue_free()
	slide = 0.0
	shake = Vector2.ZERO
	panel.modulate.a = 1.0
	if booklet != null:
		booklet.stamp_page.landing = 1.0
		booklet.stamp_page.tool_alpha = 0.0
		booklet.tubes.grow = 1.0
	for control: Control in [title_label, coin_icon] + report_row.get_children() + gains_row.get_children():
		control.scale = Vector2.ONE
		control.rotation = 0.0
		control.modulate.a = 1.0


func counting() -> bool:
	return count_pending or (count_tween != null and count_tween.is_valid() and count_tween.is_running())


func _stop_count() -> void:
	count_pending = false
	var transitions := get_node_or_null("/root/SceneTransitions")
	if transitions != null and transitions.completed.is_connected(_begin_count):
		transitions.completed.disconnect(_begin_count)
	if count_tween != null and count_tween.is_valid():
		count_tween.kill()
	count_tween = null
	coin_label.scale = Vector2.ONE


func _set_shown(value: int) -> void:
	shown_coins = value
	coin_label.text = "+%d" % value


func _on_visibility_changed() -> void:
	if visible: return
	_stop_count()
	_stop_effects()
	_set_shown(gained_coins)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not ControllerFocus.active(panel): return
	if event.is_action_pressed("ui_confirm"):
		get_viewport().set_input_as_handled()
		_request_next()
