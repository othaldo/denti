class_name ChoicePanel
extends CanvasLayer

signal upgrade_chosen(upgrade: UpgradeData)
signal level_reroll_requested
signal relic_reroll_requested
signal chest_resolved(keep: bool)
signal relic_chosen(id: StringName)
signal starter_chosen(weapon: WeaponData)
signal starter_preview_changed
signal restart_requested
signal main_menu_requested
signal endless_requested
const UPGRADE_COUNT := 4

var title_label: Label
var subtitle_label: Label
var dialog_panel: Control
var cards: GridContainer
var level_actions: HBoxContainer
var level_coins: Label
var reroll_button: Button
var buttons: Array[UpgradeCard] = []
var stage: RewardStage
var reward_view: RewardChoices
var starter_selection: StarterSelection
var current_upgrades: Array[UpgradeData] = []
var starter_options: Array[WeaponData] = []
var mode: StringName = &"upgrade"
var end_won := false
var end_coins := 0
var chest_item: ShopOfferData
var relic_options: Array[RelicData] = []
var end_recap: Dictionary = {}
var block_controller_accept := false
var end_notices: RunEndNotices
var result_header: HBoxContainer
var result_hero: RunResultHero
var result_view: RunResultView
var result_glow: TextureRect
var dialog_surface: StyleBox
var result_surface: StyleBoxFlat

@onready var results := $Root/Center/Results as BoxContainer
@onready var legacy_panel: PanelContainer = $Root/Center/Results/Panel
@onready var legacy_margin: MarginContainer = $Root/Center/Results/Panel/Margin
@onready var legacy_cards: GridContainer = $Root/Center/Results/Panel/Margin/Rows/Cards
@onready var legacy_title: Label = $Root/Center/Results/Panel/Margin/Rows/Title
@onready var legacy_subtitle: Label = $Root/Center/Results/Panel/Margin/Rows/Subtitle
@onready var legacy_portrait: TextureRect = $Root/Center/Results/Panel/Margin/Rows/Portrait
var legacy_buttons: Array[UpgradeCard] = []

func _ready() -> void:
	visible = false
	$Root.theme = DentiUIStyle.make_theme()
	$Root/Dim.color = Color(0.12, 0.06, 0.13, 0.78)
	DentiUIStyle.style_dialog(legacy_panel)
	dialog_surface = legacy_panel.get_theme_stylebox("panel")
	result_surface = dialog_surface.duplicate()
	result_surface.set_border_width_all(2)
	legacy_margin.get_node("Rows/LevelActions").hide()
	end_notices = RunEndNotices.new()
	end_notices.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	results.add_child(end_notices)
	_build_result_layout()
	legacy_panel.minimum_size_changed.connect(_fit_end_notices)
	for index in UPGRADE_COUNT:
		legacy_buttons.append(legacy_cards.get_child(index))
		legacy_buttons[index].pressed.connect(_on_choice_pressed.bind(index))
	stage = RewardStage.new()
	$Root.add_child(stage)
	reward_view = RewardChoices.new()
	stage.present("Aufstieg", reward_view)
	for index in reward_view.buttons.size():
		reward_view.buttons[index].pressed.connect(_on_choice_pressed.bind(index))
	level_actions = HBoxContainer.new()
	level_actions.add_theme_constant_override("separation", 8)
	level_actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.footer.add_child(level_actions)
	level_coins = Label.new()
	level_coins.add_theme_font_size_override("font_size", 16)
	level_coins.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	level_actions.add_child(level_coins)
	var coin := TextureRect.new()
	coin.texture = DentiUIIcons.hud(2)
	coin.custom_minimum_size = Vector2(24, 24)
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	level_actions.add_child(coin)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level_actions.add_child(spacer)
	reroll_button = Button.new()
	MenuStyle.action(reroll_button)
	reroll_button.icon = preload("res://assets/ui/reload_light.svg")
	reroll_button.add_theme_constant_override("icon_max_width", 20)
	reroll_button.custom_minimum_size = Vector2(96, 48)
	level_actions.add_child(reroll_button)
	reroll_button.pressed.connect(_on_reroll_pressed)
	starter_selection = StarterSelection.new()
	$Root.add_child(starter_selection)
	starter_selection.hide()
	starter_selection.chosen.connect(func(weapon: WeaponData) -> void:
		visible = false
		starter_chosen.emit(weapon))
	starter_selection.selection_changed.connect(func() -> void: starter_preview_changed.emit())
	_use_legacy(&"upgrade")
	get_viewport().size_changed.connect(_update_layout)
	ControllerFocus.register($Root)
	ControllerPrompt.bind(reroll_button, &"ui_reroll", false)
	stage.set_meta("controller_shortcuts", _controller_shortcuts)
	get_node("/root/GameInput").changed.connect(_update_layout)

func _build_result_layout() -> void:
	# A soft outcome-coloured glow behind the result; gold for victories, coral for defeats.
	result_glow = TextureRect.new()
	result_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result_glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	result_glow.stretch_mode = TextureRect.STRETCH_SCALE
	var gradient := Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1, 1, 1, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.45)
	texture.fill_to = Vector2(0.5, 1.05)
	result_glow.texture = texture
	result_glow.hide()
	$Root.add_child(result_glow)
	$Root.move_child(result_glow, $Root/Dim.get_index() + 1)
	var rows := legacy_title.get_parent()
	result_header = HBoxContainer.new()
	result_header.alignment = BoxContainer.ALIGNMENT_CENTER
	result_header.add_theme_constant_override("separation", 18)
	rows.add_child(result_header)
	rows.move_child(result_header, legacy_title.get_index())
	result_hero = RunResultHero.new()
	result_hero.custom_minimum_size = Vector2(120, 120)
	result_header.add_child(result_hero)
	var heading := VBoxContainer.new()
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	heading.add_theme_constant_override("separation", 2)
	result_header.add_child(heading)
	legacy_title.reparent(heading)
	legacy_subtitle.reparent(heading)
	result_view = RunResultView.new()
	rows.add_child(result_view)
	rows.move_child(result_view, result_header.get_index() + 1)

func _controller_shortcuts() -> Dictionary:
	return {&"ui_reroll": "Würfeln · %s" % reroll_button.text} if mode in [&"upgrade", &"relic"] and not reroll_button.disabled else {}

func _on_reroll_pressed() -> void:
	if mode == &"relic": relic_reroll_requested.emit()
	else: level_reroll_requested.emit()

func _input(event: InputEvent) -> void:
	if visible and block_controller_accept and event is InputEventJoypadButton and event.device == get_node("/root/GameInput").controller_device and event.button_index == JOY_BUTTON_A:
		if not event.pressed: block_controller_accept = false
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if visible and ControllerFocus.active($Root) and mode == &"credits" and event.is_action_pressed("ui_cancel"):
		_display_end(true)
		get_viewport().set_input_as_handled()
		return
	if visible and ControllerFocus.active($Root) and mode in [&"upgrade", &"relic"] and event.is_action_pressed("ui_reroll") and not reroll_button.disabled:
		_on_reroll_pressed()
		get_viewport().set_input_as_handled()

func _use_rewards(next: StringName) -> void:
	mode = next
	$Root/Center.hide()
	starter_selection.hide()
	buttons = reward_view.buttons
	cards = reward_view.cards
	dialog_panel = stage.panel
	title_label = stage.title_label
	subtitle_label = stage.progress_label
	reward_view.kind = mode
	for index in buttons.size():
		var button := buttons[index]
		if button.get_parent() != cards: button.reparent(cards)
		cards.move_child(button, index)
		button.hide()
	level_actions.visible = mode in [&"upgrade", &"relic"]
	stage.show()
	stage.body_scroll.scroll_vertical = 0

func _use_legacy(next: StringName) -> void:
	for button in legacy_buttons:
		var prompt := button.get_node_or_null("ControllerPrompt") as ControllerPrompt
		if prompt != null:
			prompt.action = &"ui_accept"
			prompt.focused_only = true
			prompt.refresh()
	mode = next
	stage.hide()
	level_actions.hide()
	starter_selection.visible = mode == &"starter"
	$Root/Center.visible = mode != &"starter"
	end_notices.visible = mode == &"end" and end_notices.has_entries()
	buttons = legacy_buttons
	cards = legacy_cards
	dialog_panel = legacy_panel
	title_label = legacy_title
	subtitle_label = legacy_subtitle

func _update_layout() -> void:
	var controller: bool = get_node("/root/GameInput").controller_active
	if controller and reroll_button.has_focus(): block_controller_accept = true
	if not controller: block_controller_accept = false
	reroll_button.visible = not controller
	$Root.set_meta("controller_back", "Zurück" if mode == &"credits" else "")
	$Root/Center.offset_bottom = -ControllerActionBar.reserve($Root)
	if mode in [&"upgrade", &"chest", &"relic"] and stage.visible:
		stage.relayout()
		stage.refresh_focus()
		return
	if mode == &"starter": return
	var extent: Vector2 = $Root.size
	var panel_width := minf(extent.x - 24, 900)
	legacy_portrait.visible = extent.y >= 600
	legacy_portrait.custom_minimum_size.y = 64
	if end_notices.visible:
		results.vertical = extent.x < 540
		if results.vertical:
			legacy_portrait.visible = extent.y >= 650
		else:
			panel_width = minf(extent.x - 24, 1180) - _end_notices_width() - results.get_theme_constant("separation")
	legacy_panel.custom_minimum_size = Vector2(panel_width, 0)
	var compact := panel_width < 576 or extent.y < 600
	var ending := mode == &"end"
	var celebrating := end_won or bool(end_recap.get("base_victory", false))
	var short_view := extent.y < 420
	if ending:
		legacy_portrait.visible = false
		result_view.layout(panel_width, short_view, not (results.vertical and end_notices.visible) and extent.y >= 560)
	result_view.visible = ending and result_view.has_meta("has_stats")
	result_header.alignment = BoxContainer.ALIGNMENT_BEGIN if ending else BoxContainer.ALIGNMENT_CENTER
	result_hero.visible = ending and not short_view
	result_hero.custom_minimum_size = Vector2.ONE * (56.0 if panel_width < 340 else (72.0 if compact else 132.0))
	for label: Label in [title_label, subtitle_label]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if result_hero.visible else HORIZONTAL_ALIGNMENT_CENTER
	# Long titles wrap beside the hero on phones instead of widening the panel.
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if ending and result_hero.visible and panel_width < 420 else TextServer.AUTOWRAP_OFF
	title_label.add_theme_font_size_override("font_size", ((22 if panel_width < 340 else 26) if compact else 42) if ending else (22 if compact else 30))
	title_label.add_theme_color_override("font_color", (DentiUIStyle.GOLD if celebrating else DentiUIStyle.INK) if ending else DentiUIStyle.INK)
	subtitle_label.visible = true
	subtitle_label.custom_minimum_size.y = 0
	subtitle_label.add_theme_font_size_override("font_size", 14 if compact else 17)
	subtitle_label.add_theme_color_override("font_color", DentiUIStyle.MUTED if ending else DentiUIStyle.TEXT)
	result_glow.visible = ending
	result_surface.border_color = (DentiUIStyle.GOLD if celebrating else DentiUIStyle.LINE)
	legacy_panel.add_theme_stylebox_override("panel", result_surface if ending else dialog_surface)
	result_glow.modulate = Color(DentiUIStyle.GOLD, 0.22) if celebrating else Color(DentiUIStyle.CORAL, 0.14)
	$Root/Dim.color = Color(0.07, 0.05, 0.09, 0.93) if ending else Color(0.12, 0.06, 0.13, 0.78)
	for edge in ["left", "right", "top", "bottom"]:
		legacy_margin.add_theme_constant_override("margin_" + edge, 8 if compact else (26 if ending else 14))
	var shown_actions := buttons.filter(func(button: UpgradeCard) -> bool: return button.visible).size()
	cards.columns = (shown_actions if not compact and shown_actions <= 3 else 2) if mode == &"end" else 1
	cards.add_theme_constant_override("h_separation", 8 if compact else 12)
	cards.add_theme_constant_override("v_separation", 8 if compact else 12)
	if mode == &"end":
		subtitle_label.text = _end_summary(end_won, end_coins, end_recap, compact)
		var labels := ["Neuer Run", "Credits", "Hauptmenü", "Endlos"] if compact else ["Noch einmal spielen", "Credits", "Hauptmenü", "Endlos weiterspielen"]
		if end_won: labels[2] = "Fertig"
		for index in buttons.size():
			buttons[index].custom_minimum_size = Vector2(0, 40 if compact else 48)
			buttons[index].add_theme_font_size_override("font_size", 14 if compact else 18)
			buttons[index].text = labels[index]
			buttons[index].set_meta("controller_action_label", labels[index])
		_fit_end_notices()
		# Tiles and fonts shrink in the same pass; sort again so the panel follows its new minimum.
		results.queue_sort()
	ControllerFocus.style_buttons(legacy_panel, get_node("/root/GameInput").navigation_active)


func _end_notices_width() -> float:
	var width: float = $Root.size.x
	return minf(width - 24, 900) if results.vertical else clampf(width * 0.28, 250, 316)


func _fit_end_notices() -> void:
	if not end_notices.visible: return
	var available_height: float = $Root.size.y + $Root/Center.offset_bottom - 24
	if results.vertical:
		available_height -= legacy_panel.get_combined_minimum_size().y + results.get_theme_constant("separation")
	end_notices.fit(_end_notices_width(), maxf(RunEndNotices.CARD_HEIGHT, available_height))

func set_progress(current: int, total: int) -> void:
	stage.set_progress(current, total)

func update_level_reroll(coins: int, cost: int, earned_level: int = 0) -> void:
	level_coins.text = ("Level %d · " % earned_level if earned_level > 0 else "") + str(coins)
	reroll_button.text = str(cost)
	reroll_button.disabled = coins < cost
	reroll_button.tooltip_text = "Neu würfeln · %d Münzen" % cost

func show_upgrades(options: Array[UpgradeData], stats: PlayerStats = null) -> void:
	_use_rewards(&"upgrade")
	current_upgrades = options
	title_label.text = "Aufstieg"
	for index in buttons.size():
		buttons[index].visible = index < options.size()
		if index < options.size(): buttons[index].show_upgrade(options[index], stats)
	_finish_reward()

func show_starters(options: Array[WeaponData], selected_id: StringName = &"") -> void:
	_use_legacy(&"starter")
	starter_options = options
	for button in buttons: button.hide()
	starter_selection.show_options(options, selected_id)
	visible = true

func show_chest(item: ShopOfferData, scrap_coins: int) -> void:
	_use_rewards(&"chest")
	chest_item = item
	title_label.text = "Fund"
	buttons[0].show_item(item)
	buttons[0].show()
	buttons[1].show_action("Zerlegen · %d Münzen" % scrap_coins)
	MenuStyle.action(buttons[1], false, true)
	buttons[1].reparent(stage.footer)
	buttons[1].show()
	_finish_reward()

func show_relics(options: Array[RelicData]) -> void:
	_use_rewards(&"relic")
	relic_options = options
	title_label.text = "Relikt"
	for index in buttons.size():
		buttons[index].visible = index < options.size()
		if index < options.size(): buttons[index].show_relic(options[index])
	_finish_reward()

func _finish_reward() -> void:
	visible = true
	_update_layout()
	if not buttons.is_empty() and buttons[0].visible: buttons[0].grab_focus()
	DentiUIMotion.reveal(reward_view)

func show_end(won: bool, coins: int, recap: Dictionary = {}) -> void:
	end_won = won
	end_coins = coins
	end_recap = recap.duplicate(true)
	end_notices.present(end_recap)
	var celebrating := won or bool(recap.get("base_victory", false))
	result_hero.present(ClassCatalog.by_id(StringName(str(recap.get("class_id", "")))), celebrating)
	if result_view.present(end_recap, coins, _weapon_name, _proc_name): result_view.set_meta("has_stats", true)
	else: result_view.remove_meta("has_stats")
	_display_end()


func _end_title() -> String:
	if not end_won and bool(end_recap.get("endless_enabled", false)) and bool(end_recap.get("base_victory", false)):
		return "Endlich Feierabend!"
	return "Strahlend sauber!" if end_won else "Denti ist ausgefallen!"


func _weapon_name(id: StringName) -> String:
	var weapon := WeaponCatalog.by_id(id)
	return weapon.display_name if weapon != null else str(id).replace("_", " ").capitalize()


func _display_end(from_credits := false) -> void:
	_use_legacy(&"end")
	current_upgrades.clear()
	title_label.text = _end_title()
	var can_continue := end_won and not bool(end_recap.get("endless_enabled", false)) and int(end_recap.get("wave_reached", 0)) == WaveController.MAX_WAVES
	buttons[0].show_action("Noch einmal spielen", not can_continue)
	buttons[1].show_action("Credits")
	MenuStyle.quiet(buttons[1])
	buttons[2].show_action("Hauptmenü")
	buttons[3].show_action("Endlos weiterspielen", true)
	for index in 3: buttons[index].show()
	buttons[1].visible = MenuHome.SHOW_CREDITS
	buttons[3].visible = can_continue
	buttons[3].tooltip_text = "Mit diesem Build in Welle 21 weiterspielen. Dein Sieg bleibt erhalten."
	cards.move_child(buttons[3], 0)
	cards.move_child(buttons[0], 1)
	cards.move_child(buttons[2], 2)
	cards.move_child(buttons[1], 3)
	_update_layout()
	visible = true
	buttons[1 if from_credits else (3 if can_continue else 0)].grab_focus()

func _on_choice_pressed(index: int) -> void:
	match mode:
		&"starter": starter_selection.select_weapon(index)
		&"upgrade":
			if index >= current_upgrades.size(): return
			visible = false
			upgrade_chosen.emit(current_upgrades[index])
		&"chest":
			if index > 1: return
			visible = false
			chest_resolved.emit(index == 0)
		&"relic":
			if index >= relic_options.size(): return
			visible = false
			relic_chosen.emit(relic_options[index].id)
		&"end":
			if index == 0:
				visible = false
				restart_requested.emit()
			elif index == 1 and buttons[1].visible: _show_credits()
			elif index == 2: main_menu_requested.emit()
			elif index == 3 and buttons[3].visible: endless_requested.emit()
		&"credits": _display_end(true)


func _end_summary(won: bool, coins: int, recap: Dictionary, _compact: bool) -> String:
	var run: Dictionary = recap.get("telemetry", {})
	if run.is_empty():
		return "Run beendet · %d Münzen übrig" % coins
	# The tiles below carry the numbers; this line only names the outcome.
	var parts := PackedStringArray([
		"Sieg" if won or bool(recap.get("base_victory", false)) else "Niederlage",
		DifficultyCatalog.by_id(StringName(str(recap.get("difficulty_id", "normal")))).display_name,
		"Level %d" % int(recap.get("final_level", 1)),
	])
	var profile := ClassCatalog.by_id(StringName(str(recap.get("class_id", ""))))
	if profile != null: parts.insert(1, profile.display_name)
	if bool(recap.get("endless_enabled", false)): parts.append("Endlos")
	return " · ".join(parts)


func _proc_name(id: StringName) -> String:
	var labels := {
		"affix_fire": "Feuer", "affix_ice": "Eis", "affix_poison": "Gift", "affix_bleed": "Blutungsverzauberung", "affix_electric": "Elektro",
		"affix_electric_chain": "Elektro-Kette", "affix_ice_shatter": "Eissplitter", "affix_holy": "Lichtstoß",
		"bleed": "Blutung", "chain": "Kettenblitz", "water_puddle": "Spülpfützen",
		"splash": "Spritzer", "crit_burst": "Krit-Blitz", "crit_beam": "Glanzstrahl",
		"thorns": "Keramiksplitter", "shield_shards": "Schildsplitter", "kill_burst": "Zahnblitz",
		"blood_moon_tooth": "Blutmond", "tidal_seal": "Gezeitenwelle", "sun_mark": "Sonnenmal",
		"pilgrim_compass": "Kompasssprung",
	}
	return str(labels.get(str(id), str(id).replace("_", " ").capitalize()))


func _show_credits() -> void:
	mode = &"credits"
	end_notices.hide()
	dialog_panel.custom_minimum_size = Vector2(800, 420)
	_update_layout()
	title_label.text = "Credits"
	subtitle_label.text = "Schrift: Fredoka · The Fredoka Project Authors\nSIL Open Font License 1.1\n\nDenti-, Waffen-, Gegner-, Arena- und Icon-Grafiken: OpenAI ImageGen\nMusik: othaldo · erstellt mit Suno\nSoundeffekte: eigens synthetisiert\nUI-Elemente: eigenes Godot-Design"
	subtitle_label.custom_minimum_size.y = 120.0
	buttons[0].show_action("Zurück", true)
	ControllerPrompt.bind(buttons[0], &"ui_cancel", false)
	buttons[1].visible = false
	buttons[2].visible = false
	buttons[3].visible = false
	ControllerFocus.style_buttons(legacy_panel, get_node("/root/GameInput").navigation_active)
	buttons[0].grab_focus()
