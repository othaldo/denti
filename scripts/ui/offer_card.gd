class_name OfferCard
extends Button

const ICONS: Script = preload("res://scripts/ui/denti_ui_icons.gd")
const PIN_ICON: Texture2D = preload("res://assets/ui/pin.svg")
const PIN_LIGHT: Texture2D = preload("res://assets/ui/pin_light.svg")
const INFO_ICON: Texture2D = preload("res://assets/ui/info.svg")

signal purchase_requested
signal reservation_requested
signal inspection_requested

var buy_button: Button
var reserve_button: Button
var selection_only := false
var content: BoxContainer
var catalog_header: HBoxContainer
var info_box: VBoxContainer
var action_box: BoxContainer
var action_spacer: Control
var card_margin: MarginContainer
var icon_rect: TextureRect
var name_label: Label
var rarity_label: Label
var effect_label: Label
## Effects and costs; scrolls inside a desktop card instead of growing it.
var effect_scroll: ScrollContainer
## Costs and drawbacks, below the effects in coral; never left off a card.
var drawback_label: Label
var price_label: Label
var buy_caption: Label
var info_badge: TextureRect
var catalog_minimum_height := 100.0
var summary_row: GridContainer
var category_label: Label
var stat_font_size := 17
var secondary_font_size := 14
var compact_catalog := false
var aligned_catalog := true
var fit_queued := false
var shown_offer: ShopOfferData

func set_catalog_layout(vertical: bool, dense: bool = false, compact_grid: bool = false, inline_actions: bool = false, aligned_columns: bool = true) -> void:
	compact_catalog = compact_grid
	aligned_catalog = aligned_columns
	content.vertical = vertical
	action_box.vertical = not vertical
	action_spacer.visible = vertical
	action_box.size_flags_vertical = Control.SIZE_SHRINK_END
	info_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	_place_catalog_parts(inline_actions)
	var action_height := 44.0
	buy_button.custom_minimum_size = Vector2(80, action_height)
	reserve_button.custom_minimum_size = Vector2(action_height, action_height)
	buy_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	reserve_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	buy_button.size_flags_vertical = Control.SIZE_SHRINK_END
	reserve_button.size_flags_vertical = Control.SIZE_SHRINK_END
	catalog_minimum_height = (104.0 if inline_actions else 132.0) if compact_grid else (356.0 if dense else 436.0)
	custom_minimum_size.y = catalog_minimum_height
	icon_rect.custom_minimum_size = Vector2(40, 40) if compact_grid else (Vector2(88, 88) if dense else Vector2(112, 112))
	icon_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER if compact_grid else Control.SIZE_FILL
	name_label.add_theme_font_size_override("font_size", 17 if dense else (18 if compact_grid else 20))
	effect_label.add_theme_font_size_override("font_size", 13 if dense else 14)
	drawback_label.add_theme_font_size_override("font_size", 13 if dense else 14)
	stat_font_size = 14 if dense else 17
	secondary_font_size = 13 if dense else 14
	category_label.custom_minimum_size.y = 2.0 * ceilf(category_label.get_theme_font("font").get_height(category_label.get_theme_font_size("font_size"))) + category_label.get_theme_constant("line_spacing")
	if summary_row != null:
		for cell in summary_row.get_children():
			for child in cell.get_children():
				if child is Label:
					child.add_theme_font_size_override("font_size", stat_font_size if bool(cell.get_meta("primary", true)) else secondary_font_size)
	# Desktop cards keep a two-line name and at least two effect lines.
	name_label.custom_minimum_size.y = 2.0 * ceilf(name_label.get_theme_font("font").get_height(name_label.get_theme_font_size("font_size"))) + name_label.get_theme_constant("line_spacing")
	effect_label.custom_minimum_size.y = 2.0 * ceilf(effect_label.get_theme_font("font").get_height(effect_label.get_theme_font_size("font_size")))
	# Desktop cards keep the row's height; a long effect list scrolls in place.
	# Stacked layouts grow with their text and scroll as a whole.
	effect_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if aligned_columns else ScrollContainer.SCROLL_MODE_DISABLED
	effect_scroll.mouse_filter = Control.MOUSE_FILTER_PASS if aligned_columns else Control.MOUSE_FILTER_IGNORE
	effect_scroll.custom_minimum_size.y = effect_label.custom_minimum_size.y if aligned_columns else 0.0
	# Wrapped lines of one effect sit tight; a small gap separates effects.
	for label: Label in [effect_label, drawback_label]:
		label.add_theme_constant_override("line_spacing", 0)
		label.add_theme_constant_override("paragraph_spacing", 4)
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	effect_label.max_lines_visible = -1
	info_box.add_theme_constant_override("separation", 6 if compact_grid or dense else 8)
	effect_scroll.get_child(0).add_theme_constant_override("separation", info_box.get_theme_constant("separation"))
	content.add_theme_constant_override("separation", 6 if compact_grid or dense else 8)
	action_box.add_theme_constant_override("separation", 4)
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	effect_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	for edge in ["left", "right"]:
		card_margin.add_theme_constant_override("margin_" + edge, 10 if dense else 14)
	for edge in ["top", "bottom"]:
		card_margin.add_theme_constant_override("margin_" + edge, 6 if compact_grid else (10 if dense else 16))
	_update_catalog_title()
	_sync_catalog_slots()
	_queue_fit()

func _place_catalog_parts(inline_actions: bool) -> void:
	if compact_catalog:
		_move_part(icon_rect, catalog_header, 0)
		_move_part(name_label, catalog_header, 1)
		# Desktop columns end in their actions, like the larger cards.
		_move_part(action_box, catalog_header if inline_actions else content, 2 if inline_actions else (content.get_child_count() if aligned_catalog else 1))
		_move_part(info_badge, catalog_header, 3)
		name_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		action_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		action_spacer.visible = not inline_actions
	else:
		_move_part(icon_rect, content, 1)
		_move_part(name_label, info_box, 0)
		_move_part(action_box, content, content.get_child_count())
		name_label.size_flags_vertical = Control.SIZE_FILL
		if info_badge.get_parent() != self:
			info_badge.reparent(self, false)
			_position_info_badge()
	catalog_header.visible = compact_catalog
	info_badge.visible = selection_only and shown_offer != null and not inline_actions

func _move_part(part: Control, parent: Container, index: int) -> void:
	if part.get_parent() != parent: part.reparent(parent)
	parent.move_child(part, mini(index, parent.get_child_count() - 1))

func _position_info_badge() -> void:
	info_badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	info_badge.offset_left = -32
	info_badge.offset_right = -12
	info_badge.offset_top = 10
	info_badge.offset_bottom = 30


func _update_catalog_title() -> void:
	if shown_offer == null: return
	var weapon := shown_offer.weapon_data
	name_label.text = shown_offer.display_name
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if compact_catalog or weapon == null else TextServer.AUTOWRAP_OFF
	category_label.text = ""
	if weapon != null:
		var tier := WeaponPresentation.tier_text(weapon, shown_offer.weapon_tier)
		var category := "%s\n%s · %s" % [weapon.scaling_label(), weapon.roots_text(), weapon.damage_type_label()]
		if compact_catalog: category = "%s · %s · %s\n%s" % [tier, weapon.roots_text(), weapon.damage_type_label(), weapon.scaling_label()]
		else: name_label.text += "\n" + tier
		category_label.text = category


func _ready() -> void:
	custom_minimum_size.y = 100.0
	_build_content()
	if selection_only:
		# One focus stop per offer. Its two painted actions stay clickable.
		buy_button.focus_mode = Control.FOCUS_NONE
		reserve_button.focus_mode = Control.FOCUS_NONE
	DentiUIStyle.style_card(self)
	resized.connect(func() -> void: pivot_offset = size / 2.0)
	resized.connect(_queue_fit)
	card_margin.minimum_size_changed.connect(_queue_fit)
	name_label.resized.connect(_queue_fit)
	mouse_entered.connect(_on_hover.bind(true))
	mouse_exited.connect(_on_hover.bind(false))
	pressed.connect(_activate)

func _activate() -> void:
	if not selection_only: return
	if get_node("/root/GameInput").navigation_active:
		buy()
	else:
		inspection_requested.emit()

func buy() -> void:
	if not disabled and not buy_button.disabled:
		purchase_requested.emit()

func pin() -> void:
	if not disabled and not reserve_button.disabled:
		reservation_requested.emit()

func controller_actions() -> Dictionary:
	var result := {&"ui_pin": "Freigeben" if reserve_button.icon == PIN_ICON else "Merken", &"ui_details": "Details"}
	if not buy_button.disabled: result[&"ui_accept"] = "Kaufen"
	return result


func show_offer(offer: ShopOfferData, coins: int, available: bool = true, _owned_count: int = 0, dps: float = 0.0) -> void:
	shown_offer = offer
	if offer == null:
		content.visible = false
		info_badge.visible = false
		text = "Ausverkauft"
		disabled = true
		tooltip_text = ""
		DentiUIStyle.style_button(self)
		return
	content.visible = true
	effect_scroll.scroll_vertical = 0
	info_badge.visible = selection_only and action_box.get_parent() != catalog_header
	text = ""
	icon_rect.texture = offer.weapon_data.sprite if offer.weapon_data != null else (offer.icon_texture if offer.icon_texture != null else ICONS.item(offer.icon_index))
	_update_catalog_title()
	rarity_label.text = "%s" % DentiRarity.name_for(offer.rarity_tier)
	if offer.weapon_data != null:
		rarity_label.text += " · %s\n%s" % [["I", "II", "III", "IV"][offer.weapon_tier - 1], offer.weapon_data.damage_type_label().to_upper()]
	rarity_label.visible = false
	category_label.visible = selection_only
	category_label.tooltip_text = offer.weapon_data.scaling_description() if offer.weapon_data != null else ""
	_show_summary(offer)
	price_label.text = "%d" % offer.price
	buy_button.disabled = coins < offer.price or not available
	buy_button.get_child(0).modulate = Color.WHITE
	buy_caption.text = "Zu teuer" if coins < offer.price else (("Belegt" if offer.weapon_data != null else "Limit") if not available else "Kaufen")
	var price_color := DentiUIStyle.CORAL if coins < offer.price else (DentiUIStyle.MUTED if not available else DentiUIStyle.GOLD_INK)
	price_label.add_theme_color_override("font_color", price_color)
	buy_caption.add_theme_color_override("font_color", price_color)
	buy_button.mouse_default_cursor_shape = Control.CURSOR_ARROW if buy_button.disabled else Control.CURSOR_POINTING_HAND
	if buy_button.disabled:
		DentiUIMotion.reset(buy_button)
		buy_button.set_meta("denti_action_hovered", false)
	buy_button.tooltip_text = "Es fehlen %d Münzen" % (offer.price - coins) if coins < offer.price else (("Alle Wurzeln belegt" if offer.weapon_data != null else "Stapellimit erreicht") if not available else "Kaufen")
	var blocked := buy_button.get_theme_stylebox("disabled") as StyleBoxFlat
	blocked.border_color = DentiUIStyle.CORAL if coins < offer.price else DentiUIStyle.LINE
	reserve_button.disabled = false
	reserve_button.visible = selection_only
	disabled = (coins < offer.price or not available) and not selection_only
	if offer.weapon_data != null:
		if offer.weapon_data.attack_mode == &"command":
			tooltip_text = "%s\n%s\n%s" % [offer.display_name, offer.description, offer.weapon_data.stats_text(offer.weapon_tier)]
		else:
			tooltip_text = "%s\nSchadensart: %s\n%s\n%s\n%s\nca. %.1f DPS pro Ziel" % [offer.display_name, offer.weapon_data.damage_type_label(), "\n".join(EffectLines.full_texts(offer.weapon_data.effect_lines(offer.weapon_tier))), offer.weapon_data.scaling_description(), offer.weapon_data.stats_text(offer.weapon_tier), dps]
		if not available:
			tooltip_text += "\nAusrüstung voll: Platz schaffen oder passende Waffe verschmelzen"
	else:
		tooltip_text = "%s\n%s\n%s" % [offer.display_name, offer.effect_text(), offer.limit_text()]
		if not available:
			tooltip_text += "\nLimit erreicht"
	if offer.weapon_data != null and not offer.weapon_data.rolls.is_empty():
		tooltip_text += "\n" + WeaponRolls.description(offer.weapon_data)
	tooltip_text += "\nSeltenheit: " + DentiRarity.name_for(offer.rarity_tier)
	DentiUIStyle.style_card(self, offer.weapon_tier if offer.weapon_data != null else offer.rarity_tier)
	_queue_fit()


func show_reservation(reserved: bool) -> void:
	reserve_button.text = ""
	reserve_button.icon = PIN_ICON if reserved else PIN_LIGHT
	reserve_button.tooltip_text = "Gemerkt · Angebot freigeben" if reserved else "Merken · Kostenlos für später merken; der Preis bleibt gleich."
	reserve_button.visible = selection_only
	DentiUIStyle.style_button(reserve_button, reserved)
	reserve_button.add_theme_font_size_override("font_size", 13)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var style := reserve_button.get_theme_stylebox(state)
		style.content_margin_left = 8
		style.content_margin_right = 8
		style.content_margin_top = 6
		style.content_margin_bottom = 6


func _queue_fit() -> void:
	if fit_queued:
		return
	fit_queued = true
	call_deferred("_fit_content")


func _fit_content() -> void:
	fit_queued = false
	if selection_only and shown_offer != null:
		if not aligned_catalog:
			# Clipped labels report no automatic height. Reserve exactly their
			# visible wrapped lines rather than a blank two-line slot on each item.
			var line_height := ceilf(name_label.get_theme_font("font").get_height(name_label.get_theme_font_size("font_size")))
			# Compact cards hold price and pin right under the name: a fixed
			# two-line name keeps them in place when a reroll changes the name.
			name_label.custom_minimum_size.y = line_height * (2 if compact_catalog else clampi(name_label.get_line_count(), 1, 2))
		var height := maxf(catalog_minimum_height, card_margin.get_combined_minimum_size().y)
		if not is_equal_approx(custom_minimum_size.y, height):
			custom_minimum_size.y = height


func _sync_catalog_slots() -> void:
	if not selection_only:
		return
	# Cards show only the fields the offer fills: an empty category or stat
	# row must not take space the effects need. Actions stay at the bottom.
	category_label.visible = not category_label.text.is_empty()
	effect_label.visible = aligned_catalog or not effect_label.text.is_empty()
	effect_scroll.visible = effect_label.visible or drawback_label.visible
	if not aligned_catalog:
		name_label.custom_minimum_size.y = ceilf(name_label.get_theme_font("font").get_height(name_label.get_theme_font_size("font_size"))) * (2.0 if compact_catalog else 1.0)
		category_label.custom_minimum_size.y = 0
		effect_label.custom_minimum_size.y = 0
	if summary_row != null:
		summary_row.visible = summary_row.get_child_count() > 0


func set_compact(compact: bool) -> void:
	custom_minimum_size.y = 80.0 if compact else 100.0
	icon_rect.custom_minimum_size = Vector2(58, 58) if compact else Vector2(78, 78)
	card_margin.add_theme_constant_override("margin_top", 6 if compact else 9)
	card_margin.add_theme_constant_override("margin_bottom", 6 if compact else 9)


func _build_content() -> void:
	var info := TextureRect.new()
	info_badge = info
	info.visible = selection_only
	info.texture = INFO_ICON
	info.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	info.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.custom_minimum_size = Vector2(18, 18)
	info.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	add_child(info)
	_position_info_badge()
	card_margin = MarginContainer.new()
	card_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card_margin.add_theme_constant_override("margin_left", 13)
	card_margin.add_theme_constant_override("margin_right", 13)
	card_margin.add_theme_constant_override("margin_top", 4)
	card_margin.add_theme_constant_override("margin_bottom", 4)
	card_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(card_margin)
	content = BoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_margin.add_child(content)
	catalog_header = HBoxContainer.new()
	catalog_header.add_theme_constant_override("separation", 6)
	catalog_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	catalog_header.visible = false
	content.add_child(catalog_header)
	icon_rect = TextureRect.new()
	icon_rect.custom_minimum_size = Vector2(78, 78)
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(icon_rect)
	var details := VBoxContainer.new()
	info_box = details
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	details.add_theme_constant_override("separation", 1)
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(details)
	name_label = Label.new()
	name_label.add_theme_color_override("font_color", DentiUIStyle.INK)
	name_label.add_theme_font_size_override("font_size", 21)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.clip_text = true
	name_label.max_lines_visible = 2
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.add_child(name_label)
	rarity_label = Label.new()
	rarity_label.add_theme_font_size_override("font_size", 13)
	rarity_label.clip_text = true
	rarity_label.size_flags_horizontal = Control.SIZE_FILL
	rarity_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.add_child(rarity_label)
	category_label = Label.new()
	category_label.add_theme_color_override("font_color", DentiUIStyle.MUTED)
	category_label.add_theme_font_size_override("font_size", 13)
	category_label.clip_text = true
	category_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.add_child(category_label)
	effect_scroll = ScrollContainer.new()
	effect_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	effect_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	effect_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	effect_scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.add_child(effect_scroll)
	var effects := VBoxContainer.new()
	effects.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	effects.add_theme_constant_override("separation", 1)
	effects.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effect_scroll.add_child(effects)
	effect_label = Label.new()
	effect_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	effect_label.add_theme_color_override("font_color", DentiUIStyle.TEXT)
	effect_label.add_theme_font_size_override("font_size", 16)
	effect_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effects.add_child(effect_label)
	drawback_label = Label.new()
	drawback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	drawback_label.add_theme_color_override("font_color", DentiUIStyle.CORAL)
	drawback_label.add_theme_font_size_override("font_size", 16)
	drawback_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drawback_label.visible = false
	effects.add_child(drawback_label)
	var price_chip := Button.new()
	buy_button = price_chip
	buy_button.pressed.connect(func() -> void: purchase_requested.emit())
	price_chip.custom_minimum_size.x = 76.0
	price_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	price_chip.custom_minimum_size.y = 48
	DentiUIStyle.style_button(price_chip, true)
	DentiUIMotion.bind_action(price_chip)
	var actions := BoxContainer.new()
	action_box = actions
	actions.vertical = true
	actions.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	content.add_child(actions)
	actions.add_child(price_chip)
	action_spacer = Control.new()
	action_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	action_spacer.visible = false
	actions.add_child(action_spacer)
	reserve_button = Button.new()
	reserve_button.custom_minimum_size = Vector2(86, 36)
	reserve_button.icon = PIN_ICON
	reserve_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reserve_button.expand_icon = true
	reserve_button.add_theme_constant_override("icon_max_width", 18)
	reserve_button.pressed.connect(func() -> void: reservation_requested.emit())
	actions.add_child(reserve_button)
	reserve_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	DentiUIMotion.bind_action(reserve_button)
	show_reservation(false)
	var buy_content := VBoxContainer.new()
	buy_content.alignment = BoxContainer.ALIGNMENT_CENTER
	buy_content.add_theme_constant_override("separation", 0)
	buy_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price_chip.add_child(buy_content)
	buy_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	buy_caption = Label.new()
	buy_caption.text = "Kaufen"
	buy_caption.clip_text = true
	buy_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	buy_caption.add_theme_font_size_override("font_size", 12)
	buy_caption.add_theme_color_override("font_color", DentiUIStyle.GOLD_INK)
	buy_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	buy_content.add_child(buy_caption)
	var price_row := HBoxContainer.new()
	price_row.alignment = BoxContainer.ALIGNMENT_CENTER
	price_row.add_theme_constant_override("separation", 3)
	price_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	buy_content.add_child(price_row)
	var coin_icon := TextureRect.new()
	coin_icon.custom_minimum_size = Vector2(22, 22)
	coin_icon.texture = ICONS.hud(2)
	coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price_row.add_child(coin_icon)
	price_label = Label.new()
	price_label.clip_text = true
	price_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	price_label.add_theme_color_override("font_color", DentiUIStyle.GOLD)
	price_label.add_theme_font_size_override("font_size", 19)
	price_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price_row.add_child(price_label)
	price_row.move_child(price_label, 0)


func _on_hover(hovered: bool) -> void:
	if disabled:
		return
	DentiUIMotion.hover_art(icon_rect, hovered)


func _show_summary(offer: ShopOfferData) -> void:
	if summary_row == null:
		summary_row = GridContainer.new()
		summary_row.columns = 2
		summary_row.add_theme_constant_override("h_separation", 5)
		summary_row.add_theme_constant_override("v_separation", 3)
		summary_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_box.add_child(summary_row)
		info_box.move_child(summary_row, effect_scroll.get_index())
	for child in summary_row.get_children():
		summary_row.remove_child(child)
		child.queue_free()
	effect_label.visible = true
	if offer.weapon_data != null:
		show_weapon_values(offer.weapon_data, offer.weapon_tier, null)
		return
	for key: StringName in offer.stat_changes:
		var type := DentiAttributes.from_key(key)
		if type < 0:
			continue
		var value := float(offer.stat_changes[key])
		var row := _stat_cell(ICONS.stat(DentiAttributes.ICONS[type]), DentiAttributes.bonus_text(type, value).trim_suffix(" " + DentiAttributes.NAMES[type]), DentiAttributes.NAMES[type], true)
		var number: Label = row.get_child(1)
		number.add_theme_color_override("font_color", DentiUIStyle.CORAL if value < 0 else DentiUIStyle.INK)
	_show_lines(offer.card_effect_lines())
	_sync_catalog_slots()


func show_weapon_values(data: WeaponData, tier: int, player: Player) -> void:
	var lines := EffectLines.without_kind(data.effect_lines(tier, WeaponPresentation.viewer_class(player)), [&"crit"])
	if lines.is_empty(): lines.append(EffectLines.line(WeaponPresentation.role(data)))
	_show_lines(lines)
	for child in summary_row.get_children():
		summary_row.remove_child(child)
		child.queue_free()
	var values := WeaponPresentation.values(data, tier, player)
	if data.attack_mode == &"command":
		_stat_cell(ICONS.RANGE, "%d" % roundi(values.range), "Befehlsreichweite", true)
		_sync_catalog_slots()
		return
	for entry in [[ICONS.stat(0), "%.1f" % values.damage, "Trefferschaden", "damage", true], [ICONS.hud(5), "%.2f s" % values.pause, WeaponPresentation.pause_label(data), "interval", true], [ICONS.stat(4), "%d %%" % roundi(values.crit * 100), "Krit-Chance", "crit", false], [ICONS.RANGE, "%d" % roundi(values.range), "Reichweite", "range", false]]:
		var row := _stat_cell(entry[0], entry[1], entry[2], entry[4])
		if not data.rolls.is_empty():
			var quality := WeaponRolls.attribute_quality(data, entry[3])
			var number := row.get_child(1) as Label
			DentiUIStyle.style_quality_value(number, quality)
			row.tooltip_text += "\nWertequalität: " + WeaponRolls.NAMES[quality - 1]

	_sync_catalog_slots()


## Effects in ink, costs below in coral: one line each, nothing cut.
func _show_lines(lines: Array[Dictionary]) -> void:
	effect_label.text = "\n".join(EffectLines.texts(lines, EffectLines.NORMAL))
	drawback_label.text = "\n".join(EffectLines.texts(lines, EffectLines.COST))
	drawback_label.visible = not drawback_label.text.is_empty()


func _stat_cell(texture: Texture2D, value: String, meaning: String, primary: bool) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.set_meta("primary", primary)
	row.add_theme_constant_override("separation", 3)
	row.tooltip_text = meaning + " · " + value
	summary_row.add_child(row)
	var image := TextureRect.new()
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	image.texture = texture
	image.custom_minimum_size = Vector2(22, 22)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(image)
	var number := DentiUIComponents.label(row, value, stat_font_size if primary else secondary_font_size)
	number.autowrap_mode = TextServer.AUTOWRAP_OFF
	number.clip_text = true
	number.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return row


func _make_custom_tooltip(for_text: String) -> Object:
	var label := Label.new()
	label.text = for_text
	label.custom_minimum_size.x = minf(400, get_viewport_rect().size.x - 40)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", DentiUIStyle.INK)
	return label
