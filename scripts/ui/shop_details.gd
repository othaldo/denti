class_name ShopDetails
extends VBoxContainer

var heading: Label
var subtitle: Label
var icon: TextureRect
var values_grid: GridContainer
var effect: Label
## Costs and drawbacks, in coral under the effects.
var costs: Label
var synergy: Label
var compare: OptionButton
var compare_text: Label
var action_hint: Label
var sell_button: Button
var enchant_button: Button
var merge_button: Button
var confirm_button: Button
var cancel_button: Button
var close_button: Button
var terms_row: HFlowContainer
var affix_rows: VBoxContainer
var evolution_options: VBoxContainer
signal evolution_requested(recipe_id: StringName)


func _ready() -> void:
	add_theme_constant_override("separation", 5)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	add_child(header)
	icon = TextureRect.new()
	icon.custom_minimum_size = Vector2(56, 56)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(icon)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(titles)
	heading = DentiUIComponents.label(titles, "", 21)
	subtitle = DentiUIComponents.label(titles, "", 15)
	close_button = Button.new()
	close_button.text = "×"
	close_button.custom_minimum_size = Vector2(36, 36)
	close_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	close_button.tooltip_text = "Details schließen"
	close_button.visible = false
	DentiUIStyle.style_button(close_button)
	header.add_child(close_button)
	values_grid = GridContainer.new()
	values_grid.columns = 2
	values_grid.add_theme_constant_override("h_separation", 14)
	values_grid.add_theme_constant_override("v_separation", 2)
	add_child(values_grid)
	effect = DentiUIComponents.label(self, "", 15)
	costs = DentiUIComponents.label(self, "", 15)
	costs.add_theme_color_override("font_color", DentiUIStyle.CORAL)
	synergy = DentiUIComponents.label(self, "", 14)
	synergy.add_theme_color_override("font_color", DentiUIStyle.MINT)
	affix_rows = VBoxContainer.new()
	affix_rows.add_theme_constant_override("separation", 3)
	add_child(affix_rows)
	evolution_options = VBoxContainer.new()
	evolution_options.add_theme_constant_override("separation", 5)
	add_child(evolution_options)
	terms_row = HFlowContainer.new()
	terms_row.add_theme_constant_override("h_separation", 5)
	add_child(terms_row)
	compare = OptionButton.new()
	compare.custom_minimum_size.y = 44
	compare.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	compare.clip_text = true
	compare.fit_to_longest_item = false
	add_child(compare)
	compare_text = DentiUIComponents.label(self, "", 15)
	action_hint = DentiUIComponents.label(self, "", 16)
	merge_button = _button("Fusionieren", true)
	enchant_button = _button("Verzaubern")
	sell_button = _button("Verkaufen")
	confirm_button = _button("Verkauf bestätigen")
	cancel_button = _button("Abbrechen")
	clear_actions()


func show_weapon(data: WeaponData, tier: int, player: Player, equipped: bool, equipment: Array[Dictionary]) -> void:
	clear_actions()
	heading.text = data.display_name + " · " + WeaponPresentation.tier_text(data, tier)
	icon.texture = data.sprite
	icon.material = WeaponSkins.staff_material(data)
	subtitle.text = "%s · %s · %s" % ["Ausgerüstet" if equipped else "Angebot", data.roots_text(), data.damage_type_label()]
	subtitle.add_theme_color_override("font_color", WeaponPresentation.EVOLUTION_COLOR if data.evolution_kind != &"" else DentiUIStyle.INK)
	if data.evolution_kind != &"":
		subtitle.text = "Evolution · %s · %s · %s" % [WeaponPresentation.tier_text(data, tier), data.roots_text(), data.damage_type_label()]
	if data.attack_mode != &"command": subtitle.text += "\n" + data.scaling_label()
	subtitle.tooltip_text = data.scaling_description()
	var current := WeaponPresentation.values(data, tier, player)
	_clear_values()
	if data.attack_mode == &"command":
		if equipped:
			for row in WeaponPresentation.retinue_rows(data, player):
				_value(row.label, row.value)
		_rolled_value("Befehlsreichweite", "%d" % roundi(current.range), data, "range")
	else:
		_rolled_value("Salbeischuss" if data.attack_mode == &"plant" else "Treffer", "%.1f" % current.damage, data, "damage")
		_rolled_value(WeaponPresentation.pause_label(data), "%.2f s" % current.pause, data, "interval")
		_rolled_value("Reichweite", "%d" % roundi(current.range), data, "range")
		_rolled_value(DentiAttributes.name_for(DentiAttributes.Type.CRIT_CHANCE), "%d %% · ×%.1f" % [roundi(current.crit * 100.0), current.multiplier], data, "crit")
	if data.knockback_at_tier(tier) > 0:
		_value("Rückstoß", "%d" % roundi(data.knockback_at_tier(tier)))
	if data.splash_at_tier(tier) > 0:
		_value("Explosionsradius", "%d" % roundi(data.splash_at_tier(tier)))
	# The value grid shows crit chance and multiplier.
	var lines := EffectLines.without_kind(data.effect_lines(tier, WeaponPresentation.viewer_class(player)), [&"crit"])
	effect.text = "\n".join(EffectLines.full_texts(lines.filter(func(entry: Dictionary) -> bool: return entry.tone == EffectLines.NORMAL)))
	costs.text = "\n".join(EffectLines.full_texts(lines.filter(func(entry: Dictionary) -> bool: return entry.tone == EffectLines.COST)))
	if data.evolution_kind != &"":
		effect.text = data.description + ("\n" + effect.text if not effect.text.is_empty() else "")
	if equipped and data.attack_mode == &"command":
		effect.text = WeaponPresentation.retinue_health_text() + "\n" + WeaponPresentation.BITE_CONTEXT
		costs.text = ""
	effect.visible = not effect.text.is_empty()
	costs.visible = not costs.text.is_empty()
	synergy.text = WeaponPresentation.synergy(data, equipment, player)
	synergy.visible = not synergy.text.is_empty()
	compare.visible = not equipped and not equipment.is_empty()
	compare_text.visible = compare.visible
	_terms(effect.text + " " + costs.text + " " + synergy.text + " Wurzeln Resistenzen " + DentiAttributes.name_for(DentiAttributes.Type.CRIT_CHANCE))


func show_affixes(weapon: WeaponInstance, stats: PlayerStats, items: ItemInventory = null) -> void:
	heading.text = WeaponPresentation.weapon_name(weapon) + " · " + WeaponPresentation.tier_text(weapon.data, weapon.tier)
	DentiUIComponents.label(affix_rows, "Verzauberungen · %d/%d Plätze" % [weapon.affixes.size(), maxi(WeaponUpgrades.slots(weapon.tier), weapon.affixes.size())], 14)
	for affix in weapon.affixes:
		var data := WeaponAffixes.by_id(StringName(affix.id))
		var label := DentiUIComponents.label(affix_rows, "%s +%s %s" % [data.display_name, AffixPresentation.value_text(float(affix.damage), data.id, weapon.data, stats, items), AffixPresentation.damage_unit(data.id, items, weapon.data)], 14)
		label.tooltip_text = (AffixPresentation.effect_description(data.id, weapon.data) + "\n" + AffixPresentation.mechanics_text(data.id, weapon.data)).strip_edges()
		label.add_theme_color_override("font_color", data.color)
		var rarity := DentiUIComponents.label(affix_rows, AffixPresentation.progress_text(affix, weapon.data), 12)
		if affix.has("level"):
			rarity.add_theme_color_override("font_color", DentiUIStyle.MUTED)
		else:
			DentiUIStyle.style_affix_rarity_label(rarity, affix.rarity)


func show_item(entry: Dictionary, owned: bool) -> void:
	clear_actions()
	heading.text = str(entry.get("name", "Item"))
	icon.texture = entry.get("icon")
	icon.material = null
	subtitle.text = "×%d" % int(entry.get("count", 1)) if owned else "Item"
	subtitle.tooltip_text = ""
	subtitle.add_theme_color_override("font_color", DentiUIStyle.INK)
	_clear_values()
	var lines := EffectLines.from_description(DentiAttributes.resolve_text(str(entry.get("description", ""))))
	effect.text = "\n".join(EffectLines.texts(lines, EffectLines.NORMAL))
	costs.text = "\n".join(EffectLines.texts(lines, EffectLines.COST))
	effect.visible = not effect.text.is_empty()
	costs.visible = not costs.text.is_empty()
	synergy.visible = false
	compare.visible = false
	compare_text.visible = false
	_terms(effect.text + " " + costs.text)


func clear_actions() -> void:
	if affix_rows != null:
		for child in affix_rows.get_children():
			child.free()
	if evolution_options != null:
		for child in evolution_options.get_children():
			child.free()
	for button in [sell_button, merge_button, enchant_button, confirm_button, cancel_button]:
		button.visible = false
	action_hint.text = ""
	action_hint.visible = false


func show_evolutions(recipes: Array[WeaponEvolutionRecipe]) -> void:
	for recipe in recipes:
		DentiUIComponents.label(evolution_options, recipe.result.description, 14)
		var consumed := WeaponCatalog.by_id(recipe.base_weapon).display_name
		if recipe.partner_weapon != &"":
			consumed += " + " + WeaponCatalog.by_id(recipe.partner_weapon).display_name
		DentiUIComponents.label(evolution_options, "Ersetzt %s · %s\nItems bleiben erhalten" % [consumed, recipe.result.roots_text()], 13)
		var button := Button.new()
		button.text = "Fusionieren · " + recipe.result.display_name
		button.icon = recipe.result.sprite
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 32)
		button.custom_minimum_size.y = 44
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		DentiUIStyle.style_button(button, true)
		DentiUIMotion.bind_action(button)
		evolution_options.add_child(button)
		button.pressed.connect(func() -> void: evolution_requested.emit(recipe.id))


func _rolled_value(key: String, value: String, data: WeaponData, attribute: String) -> void:
	var label := _value(key, value)
	if not data.rolls.is_empty():
		var quality := WeaponRolls.attribute_quality(data, attribute)
		DentiUIStyle.style_quality_value(label, quality)
		label.tooltip_text += "\nWertequalität: " + WeaponRolls.NAMES[quality - 1]


func _value(key: String, value: String) -> Label:
	var type := DentiAttributes.NAMES.find(key)
	var texture: Texture2D
	if key in ["Treffer", "Salbeischuss"]:
		texture = DentiUIIcons.stat(0)
	elif key in ["Angriffspause", "Pflanztakt"]:
		texture = DentiUIIcons.hud(5)
	elif key == "Reichweite":
		texture = DentiUIIcons.RANGE
	elif type >= 0:
		texture = DentiUIIcons.stat(DentiAttributes.ICONS[type])
	if texture != null:
		var image := TextureRect.new()
		image.texture = texture
		image.tooltip_text = key
		image.custom_minimum_size = Vector2(26, 26)
		image.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		values_grid.add_child(image)
	else:
		var label := DentiUIComponents.label(values_grid, key, 15)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.add_theme_color_override("font_color", DentiUIStyle.MUTED)
	var number := DentiUIComponents.label(values_grid, value, 15)
	number.autowrap_mode = TextServer.AUTOWRAP_OFF
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	number.tooltip_text = key + " · " + value
	return number


func _terms(text: String) -> void:
	for child in terms_row.get_children():
		terms_row.remove_child(child)
		child.queue_free()
	for term in DentiDentikon.terms_in(text):
		var link := Button.new()
		link.text = term
		link.tooltip_text = "Im Dentikon erklären"
		DentiUIStyle.style_button(link)
		link.add_theme_font_size_override("font_size", 13)
		terms_row.add_child(link)
		link.pressed.connect(func() -> void: DentiDentikon.open_term(link, term))
		link.set_meta("controller_info_only", true)
		link.set_meta("controller_details", func() -> void: link.pressed.emit())


func _clear_values() -> void:
	for child in values_grid.get_children():
		values_grid.remove_child(child)
		child.queue_free()


func _button(text: String, primary: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 52
	DentiUIStyle.style_button(button, primary)
	add_child(button)
	return button
