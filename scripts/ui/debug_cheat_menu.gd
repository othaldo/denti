class_name DebugCheatMenu
extends CanvasLayer

const STAT_FIELDS := [
	["root_capacity", "Wurzeln", 1.0, 64.0, 1.0],
	["health", "Leben", 1.0, 100000.0, 1.0],
	[DentiAttributes.KEYS[DentiAttributes.Type.MAX_HEALTH], "", 1.0, 100000.0, 1.0],
	[DentiAttributes.KEYS[DentiAttributes.Type.DAMAGE], "", -1000.0, 10000.0, 1.0],
	[DentiAttributes.KEYS[DentiAttributes.Type.MELEE_DAMAGE], "", -1000.0, 10000.0, 1.0],
	[DentiAttributes.KEYS[DentiAttributes.Type.RANGED_DAMAGE], "", -1000.0, 10000.0, 1.0],
	[DentiAttributes.KEYS[DentiAttributes.Type.ARMOR], "", -1000.0, 10000.0, 1.0],
	[DentiAttributes.KEYS[DentiAttributes.Type.ATTACK_SPEED], "", -1000.0, 10000.0, 1.0],
	[DentiAttributes.KEYS[DentiAttributes.Type.MOVEMENT], "", -100.0, 1000.0, 1.0],
	[DentiAttributes.KEYS[DentiAttributes.Type.REGEN], "", -100.0, 1000.0, 1.0],
	[DentiAttributes.KEYS[DentiAttributes.Type.CRIT_CHANCE], "", 0.0, 65.0, 1.0],
	[DentiAttributes.KEYS[DentiAttributes.Type.LUCK], "", 0.0, 10000.0, 1.0],
	[DentiAttributes.KEYS[DentiAttributes.Type.DODGE], "", -100.0, 200.0, 1.0],
	[DentiAttributes.KEYS[DentiAttributes.Type.HARVEST], "", -1000.0, 10000.0, 1.0],
	["shield_charges", "Schild", 0.0, 5.0, 1.0],
	["dash_recovery_bonus", "Zusätzliche Wurzelkraft", 0.0, 400.0, 10.0],
]

var controls: DebugRunControls
var was_paused := false
var root_control: Control
var panel: PanelContainer
var weapon_select: OptionButton
var tier_select: SpinBox
var equipped_rows: VBoxContainer
var add_weapon_button: Button
var item_select: OptionButton
var item_copies: SpinBox
var item_detail: Label
var item_list: Array[ShopOfferData] = []
var owned_rows: VBoxContainer
## Relic id -> toggle button in the Relikte tab.
var relic_buttons: Dictionary = {}
var coin_amount: SpinBox
var wave_number: SpinBox
var difficulty_select: OptionButton
var class_select: OptionButton
var necrodent_unlock_button: Button
var unlock_all_button: Button
var wave_button: Button
var status: Label
var stats: Dictionary = {}
var talent_rows: VBoxContainer
## Enchantment chosen per equipped weapon row, kept across refreshes.
var enchant_choice: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100
	visible = false
	if not DebugRunControls.allowed():
		set_process_input(false)
		return
	controls = DebugRunControls.new(get_parent() as Node2D)
	get_viewport().size_changed.connect(_fit_panel)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F4:
		get_viewport().set_input_as_handled()
		if visible:
			close_menu()
		else:
			open_menu()
	elif visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_menu()


func open_menu() -> void:
	if not DebugRunControls.allowed() or visible:
		return
	# The hidden developer catalogue must not resize every item icon on run
	# startup. Build it once, only when F4 actually opens the menu.
	if root_control == null:
		_build_ui()
		_fit_panel()
	was_paused = get_tree().paused
	get_tree().paused = true
	visible = true
	status.text = ""
	refresh()


func close_menu() -> void:
	if not visible:
		return
	visible = false
	weapon_select.get_popup().hide()
	item_select.get_popup().hide()
	difficulty_select.get_popup().hide()
	get_tree().paused = was_paused


func _build_ui() -> void:
	root_control = Control.new()
	root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_control.theme = DentiUIStyle.make_theme()
	root_control.theme.set_stylebox("panel", "TabContainer", DentiUIStyle._box(DentiUIStyle.PANEL, DentiUIStyle.LINE, 8, 1))
	root_control.theme.set_stylebox("tab_selected", "TabContainer", DentiUIStyle._box(DentiUIStyle.GOLD, DentiUIStyle.GOLD, 8, 1))
	root_control.theme.set_stylebox("tab_unselected", "TabContainer", DentiUIStyle._box(DentiUIStyle.RAISED, DentiUIStyle.LINE, 8, 1))
	root_control.theme.set_color("font_selected_color", "TabContainer", DentiUIStyle.GOLD_INK)
	root_control.theme.set_color("font_unselected_color", "TabContainer", DentiUIStyle.MUTED)
	var input_style := DentiUIStyle._box(DentiUIStyle.RAISED, DentiUIStyle.LINE, 8, 1)
	input_style.content_margin_top = 4
	input_style.content_margin_bottom = 4
	root_control.theme.set_stylebox("normal", "LineEdit", input_style)
	root_control.theme.set_color("font_color", "LineEdit", DentiUIStyle.INK)
	root_control.theme.set_color("caret_color", "LineEdit", DentiUIStyle.INK)
	add_child(root_control)
	var shade := ColorRect.new()
	shade.color = Color(0.10, 0.06, 0.12, 0.80)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_control.add_child(shade)
	panel = PanelContainer.new()
	DentiUIStyle.style_dialog(panel)
	root_control.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var header := HBoxContainer.new()
	box.add_child(header)
	var title := _label("Testmenü · F4")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_button(header, "Schließen", close_menu)
	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(tabs)
	var weapons := _tab(tabs, "Waffen")
	var row := HBoxContainer.new()
	weapons.add_child(row)
	weapon_select = OptionButton.new()
	weapon_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	weapon_select.clip_text = true
	weapon_select.fit_to_longest_item = false
	DentiUIStyle.style_button(weapon_select, false, true)
	weapon_select.add_theme_constant_override("icon_max_width", 32)
	row.add_child(weapon_select)
	for weapon in WeaponCatalog.ALL:
		weapon_select.add_icon_item(_small_icon(weapon.sprite), weapon.display_name)
	tier_select = _spin(row, 1, 4, 1, 1)
	tier_select.prefix = "Stufe "
	add_weapon_button = _button(row, "+", _add_weapon)
	weapon_select.item_selected.connect(func(_index: int) -> void: _refresh_weapon_button())
	equipped_rows = VBoxContainer.new()
	weapons.add_child(equipped_rows)
	var items := _tab(tabs, "Items")
	row = HBoxContainer.new()
	items.add_child(row)
	item_select = OptionButton.new()
	item_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item_select.clip_text = true
	item_select.fit_to_longest_item = false
	DentiUIStyle.style_button(item_select, false, true)
	item_select.add_theme_constant_override("icon_max_width", 32)
	row.add_child(item_select)
	for item in ItemCatalog.ALL:
		if item.weapon_data == null:
			item_list.append(item)
			item_select.add_icon_item(_small_icon(item.icon_texture if item.icon_texture != null else DentiUIIcons.item(item.icon_index)), item.display_name)
	item_copies = _spin(row, 1, 99, 1, 1)
	_button(row, "+", _add_item)
	item_detail = _label("")
	item_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	items.add_child(item_detail)
	item_select.item_selected.connect(func(_index: int) -> void: _refresh_item_detail())
	owned_rows = VBoxContainer.new()
	items.add_child(owned_rows)
	var stat_tab := _tab(tabs, "Stats")
	var grid := GridContainer.new()
	grid.columns = 2
	stat_tab.add_child(grid)
	for field in STAT_FIELDS:
		var type := DentiAttributes.from_key(StringName(field[0]))
		var label := _label(DentiAttributes.name_for(type) + (" · %" if DentiAttributes.is_percent(type) else "") if type >= 0 else str(field[1]))
		if type >= 0:
			label.tooltip_text = DentiAttributes.meaning_for(type)
		grid.add_child(label)
		stats[field[0]] = _spin(grid, field[2], field[3], field[4], 0)
	_button(stat_tab, "Übernehmen", _apply_stats)
	var talent_tab := _tab(tabs, "Talente")
	row = HBoxContainer.new()
	talent_tab.add_child(row)
	_button(row, "Alle max", func() -> void: _talent_result(controls.max_talents(), "Alle Talente ausgebaut"))
	_button(row, "Zurücksetzen", func() -> void: _talent_result(controls.reset_talents(), "Talente zurückgesetzt"))
	talent_rows = VBoxContainer.new()
	talent_tab.add_child(talent_rows)
	var relic_tab := _tab(tabs, "Relikte")
	for relic in RelicCatalog.CATALOG:
		row = HBoxContainer.new()
		relic_tab.add_child(row)
		var icon := TextureRect.new()
		icon.texture = _small_icon(DentiUIIcons.relic_icon(relic))
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(icon)
		var name_label := _label(relic.display_name)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.tooltip_text = DentiAttributes.resolve_text(relic.description)
		name_label.mouse_filter = Control.MOUSE_FILTER_STOP
		row.add_child(name_label)
		var id := relic.id
		relic_buttons[id] = _button(row, "+", func() -> void: _toggle_relic(id))
	var run := _tab(tabs, "Run")
	row = HBoxContainer.new()
	run.add_child(row)
	row.add_child(_label("Klasse"))
	class_select = OptionButton.new()
	class_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	class_select.fit_to_longest_item = false
	DentiUIStyle.style_button(class_select, false, true)
	class_select.add_theme_constant_override("icon_max_width", 32)
	for profile in ClassCatalog.profiles:
		class_select.add_icon_item(_small_icon(profile.portrait), profile.display_name)
	row.add_child(class_select)
	_button(row, "Setzen", _set_class)
	necrodent_unlock_button = _button(run, "Nekrodent freischalten", _unlock_necrodent)
	necrodent_unlock_button.tooltip_text = "Schaltet die Klasse im lokalen Profil für neue Runs frei."
	unlock_all_button = _button(run, "Alles freischalten", _unlock_all)
	unlock_all_button.tooltip_text = "Öffnet alle Klassen und Waffen im lokalen Profil für neue Runs."
	row = HBoxContainer.new()
	run.add_child(row)
	row.add_child(_label("Münzen"))
	coin_amount = _spin(row, 0, 10000000, 1, 0)
	_button(row, "Setzen", func() -> void: controls.set_coins(int(coin_amount.value)); refresh())
	row = HBoxContainer.new()
	run.add_child(row)
	row.add_child(_label("Schwierigkeit"))
	difficulty_select = OptionButton.new()
	difficulty_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	difficulty_select.fit_to_longest_item = false
	DentiUIStyle.style_button(difficulty_select, false, true)
	for difficulty in DifficultyCatalog.ALL: difficulty_select.add_item(difficulty.display_name)
	row.add_child(difficulty_select)
	row = HBoxContainer.new()
	run.add_child(row)
	row.add_child(_label("Welle"))
	wave_number = _spin(row, 1, WaveController.MAX_WAVES, 1, 1)
	wave_button = _button(row, "Starten", _start_wave, true)
	_button(run, "Voll heilen", func() -> void: controls.set_stats({"health": controls.game.player.stats.max_health}); refresh())
	status = _label("")
	box.add_child(status)


func _fit_panel() -> void:
	if panel == null:
		return
	var extent := get_viewport().get_visible_rect().size
	panel.size = Vector2(minf(760, extent.x - 32), minf(560, extent.y - 32))
	panel.position = (extent - panel.size) / 2.0


func _tab(tabs: TabContainer, title: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = title
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 8)
	scroll.add_child(rows)
	return rows


func _label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", DentiUIStyle.INK)
	return label


func _small_icon(texture: Texture2D) -> Texture2D:
	var image := texture.get_image()
	var extent := Vector2(image.get_size())
	extent *= 32.0 / maxf(extent.x, extent.y)
	image.resize(maxi(roundi(extent.x), 1), maxi(roundi(extent.y), 1), Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(image)


func _button(parent: Node, text: String, callback: Callable, accent: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	DentiUIStyle.style_button(button, accent)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _spin(parent: Node, minimum: float, maximum: float, step: float, value: float) -> SpinBox:
	var spin := SpinBox.new()
	spin.min_value = minimum
	spin.max_value = maximum
	spin.step = step
	spin.value = value
	spin.custom_minimum_size.x = 125
	parent.add_child(spin)
	return spin


func refresh() -> void:
	var game: Node2D = controls.game
	coin_amount.value = game.coins
	wave_number.value = maxi(game.wave.current_wave, 1)
	for index in DifficultyCatalog.ALL.size():
		if DifficultyCatalog.ALL[index].id == game.wave.difficulty_id: difficulty_select.select(index)
	for index in ClassCatalog.profiles.size():
		if ClassCatalog.profiles[index] == game.player.stats.class_data: class_select.select(index)
	_refresh_necrodent_unlock_button()
	var saved: Dictionary = game.player.stats.to_save_data()
	for key in stats:
		stats[key].value = float(saved[key]) * (100.0 if DentiAttributes.is_fraction(DentiAttributes.from_key(StringName(key))) else 1.0)
	for child in equipped_rows.get_children():
		child.free()
	var equipped: Array[WeaponInstance] = game.player.loadout.equipped()
	equipped_rows.add_child(_label("Wurzeln · %d/%d" % [game.player.loadout.used_slots(), game.player.loadout.capacity]))
	for index in equipped.size():
		var row := HBoxContainer.new()
		equipped_rows.add_child(row)
		var name_label := _label(WeaponPresentation.weapon_name(equipped[index]))
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		var spin := _spin(row, 1, 4, 1, equipped[index].tier)
		spin.value_changed.connect(func(value: float) -> void: controls.set_weapon_tier(index, int(value)); call_deferred("refresh"))
		_button(row, "Entfernen", func() -> void: controls.remove_weapon(index); call_deferred("refresh"))
		_enchant_row(equipped[index], index)
	_refresh_talents()
	for child in owned_rows.get_children():
		child.free()
	for item in BuildPresentation.item_entries(game.items):
		var label := _label("%s ×%d" % [item["name"], item["count"]])
		label.tooltip_text = item["description"]
		owned_rows.add_child(label)
	for id in relic_buttons:
		var owned: bool = game.relics.has_relic(id)
		relic_buttons[id].text = "Entfernen" if owned else "+"
	_refresh_weapon_button()
	_refresh_item_detail()
	wave_button.disabled = equipped.is_empty()
	wave_button.tooltip_text = "Waffe auswählen" if equipped.is_empty() else ""


## Verzaubern and Aufsteigen for one equipped weapon, free and instant.
func _enchant_row(weapon: WeaponInstance, index: int) -> void:
	var row := HBoxContainer.new()
	equipped_rows.add_child(row)
	var current := _label(_enchant_summary(weapon))
	current.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	current.add_theme_color_override("font_color", DentiUIStyle.MUTED)
	current.clip_text = true
	row.add_child(current)
	var choice := OptionButton.new()
	choice.fit_to_longest_item = false
	choice.custom_minimum_size.x = 170
	DentiUIStyle.style_button(choice, false, true)
	var ids: Array[StringName] = []
	for affix in WeaponAffixes.ALL:
		if not affix.selectable and WeaponAffixes.find(weapon.affixes, affix.id) < 0: continue
		ids.append(affix.id)
		choice.add_item(affix.display_name)
	var uid := weapon.instance_uid
	var chosen: StringName = enchant_choice.get(uid, ids[0] if not ids.is_empty() else &"")
	if ids.has(chosen): choice.select(ids.find(chosen))
	choice.item_selected.connect(func(selected: int) -> void: enchant_choice[uid] = ids[selected])
	row.add_child(choice)
	var selected := func() -> StringName: return ids[choice.selected] if choice.selected >= 0 else &""
	_button(row, "−", func() -> void: _enchant_result(controls.enchant_weapon(index, selected.call(), -1), uid, selected.call()))
	_button(row, "+", func() -> void: _enchant_result(controls.enchant_weapon(index, selected.call(), 1), uid, selected.call()))
	_button(row, "Max", func() -> void: _enchant_result(controls.enchant_weapon(index, selected.call(), WeaponUpgrades.LEVEL_LIMIT), uid, selected.call(), true))
	_button(row, "Mk +", func() -> void: _enchant_result(controls.ascend_weapon(index), uid, &""))
	_button(row, "Leeren", func() -> void: controls.clear_enchantments(index); status.text = "Verzauberungen entfernt"; refresh())


func _enchant_summary(weapon: WeaponInstance) -> String:
	var parts: Array[String] = []
	var mk := WeaponAscension.level(weapon.data)
	if mk > 0: parts.append("Mk +%d" % mk)
	for entry in weapon.affixes:
		var definition := WeaponAffixes.by_id(StringName(entry.id))
		if definition != null: parts.append("%s %d/%d" % [definition.display_name, WeaponUpgrades.level(entry), WeaponUpgrades.max_level(weapon.data)])
	return "    " + (" · ".join(parts) if not parts.is_empty() else "keine Verzauberung")


func _enchant_result(reason: String, uid: String, id: StringName, to_max: bool = false) -> void:
	if id != &"": enchant_choice[uid] = id
	# "Max" stops at the cap; that reason is the expected end, not an error.
	status.text = reason if not reason.is_empty() and not (to_max and reason.begins_with("Bereits")) else "Waffe aufgewertet"
	refresh()


func _refresh_talents() -> void:
	for child in talent_rows.get_children():
		child.free()
	var tree := controls.talent_tree()
	if tree == null:
		talent_rows.add_child(_label("Klasse ohne Talente"))
		return
	var ranks: Dictionary = controls.game.talents.ranks
	for branch in tree.branches.size():
		var heading := _label("%s · %d" % [tree.branches[branch], tree.branch_points(ranks, branch)])
		heading.add_theme_color_override("font_color", DentiUIStyle.GOLD)
		talent_rows.add_child(heading)
		for node in tree.nodes:
			if node.branch != branch or node.is_attribute(): continue
			var row := HBoxContainer.new()
			talent_rows.add_child(row)
			var icon := TextureRect.new()
			icon.custom_minimum_size = Vector2(28, 28)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.texture = DentiUIIcons.talent(node.icon_index)
			row.add_child(icon)
			var rank := int(ranks.get(str(node.id), 0))
			var name_label := _label("%s  %d/%d" % [node.display_name, rank, node.max_ranks])
			name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			name_label.tooltip_text = DentiAttributes.resolve_text(node.description)
			name_label.mouse_filter = Control.MOUSE_FILTER_STOP
			if rank == 0: name_label.add_theme_color_override("font_color", DentiUIStyle.MUTED)
			row.add_child(name_label)
			var id := node.id
			var top := node.max_ranks
			_button(row, "−", func() -> void: _talent_result(controls.set_talent_rank(id, rank - 1), ""))
			_button(row, "+", func() -> void: _talent_result(controls.set_talent_rank(id, rank + 1), ""))
			_button(row, "Max", func() -> void: _talent_result(controls.set_talent_rank(id, top), ""))


func _talent_result(reason: String, done: String) -> void:
	status.text = reason if not reason.is_empty() else done
	refresh()


func _refresh_weapon_button() -> void:
	var data: WeaponData = WeaponCatalog.ALL[weapon_select.selected]
	add_weapon_button.disabled = controls.game.player.loadout.used_slots() + data.hands > controls.game.player.loadout.capacity
	add_weapon_button.tooltip_text = "Keine freien Wurzeln" if add_weapon_button.disabled else ""


func _refresh_item_detail() -> void:
	var item := item_list[item_select.selected]
	var count: int = controls.game.items.count(item.id)
	item_detail.text = "%s\n%d%s" % [item.effect_text(), count, "/%d" % item.max_stacks if item.max_stacks > 0 else ""]


func _add_weapon() -> void:
	controls.add_weapon(WeaponCatalog.ALL[weapon_select.selected].id, int(tier_select.value))
	refresh()


func _add_item() -> void:
	var added := controls.add_item(item_list[item_select.selected].id, int(item_copies.value))
	status.text = "+%d Items" % added if added > 0 else "Stack-Limit erreicht"
	refresh()


func _toggle_relic(id: StringName) -> void:
	var owned := controls.toggle_relic(id)
	status.text = ("Relikt: " if owned else "Entfernt: ") + RelicCatalog.by_id(id).display_name
	refresh()


func _apply_stats() -> void:
	var values := {}
	for key in stats:
		values[key] = stats[key].value / (100.0 if DentiAttributes.is_fraction(DentiAttributes.from_key(StringName(key))) else 1.0)
	controls.set_stats(values)
	status.text = "Stats übernommen"
	refresh()


func _set_class() -> void:
	var profile := ClassCatalog.profiles[class_select.selected]
	var blocked := controls.set_class(profile.id)
	status.text = blocked if not blocked.is_empty() else "Klasse: %s" % profile.display_name
	if blocked.is_empty() and not controls.removed_weapons.is_empty():
		status.text += " · entfernt: " + ", ".join(controls.removed_weapons)
	refresh()


func _refresh_necrodent_unlock_button() -> void:
	var unlocked: bool = controls.game.session.class_unlocked(ClassCatalog.NECRODENT_ID)
	necrodent_unlock_button.disabled = unlocked
	necrodent_unlock_button.text = "Nekrodent freigeschaltet" if unlocked else "Nekrodent freischalten"


func _unlock_necrodent() -> void:
	var result: Error = controls.game.session.debug_unlock_necrodent()
	status.text = "Nekrodent im lokalen Profil freigeschaltet" if result == OK else "Freischaltung konnte nicht gespeichert werden"
	_refresh_necrodent_unlock_button()


func _unlock_all() -> void:
	var result: Error = controls.game.session.debug_unlock_all()
	status.text = "Alle Klassen und Waffen im lokalen Profil frei" if result == OK else "Freischaltung konnte nicht gespeichert werden"


func _start_wave() -> void:
	if controls.start_wave(int(wave_number.value), DifficultyCatalog.ALL[difficulty_select.selected].id):
		was_paused = false
		close_menu()
