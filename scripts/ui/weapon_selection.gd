class_name WeaponSelection
extends Control

signal selection_changed
signal details_requested(title: String, description: String)

const LOCKED_TINT := Color(0.6, 0.53, 0.64, 0.36)

var options: Array[WeaponData] = []
var selected_id: StringName = &""
## Locked weapon id -> unlock requirement. Locked weapons can be inspected, not chosen.
var locked: Dictionary = {}
## Weapon in the preview; may be locked while `selected_id` stays empty.
var shown: WeaponData
var icon_buttons: Array[Button] = []
var catalog_scroll: ScrollContainer
var grid: GridContainer
var preview: Control
var art: TextureRect
var weapon_name: Label
var roots_label: Label
## The weapon's own traits, one per line, below the three base values.
var effect_label: Label
var effect_source := ""
## Costs and drawbacks, in coral under the traits.
var drawback_label: Label
var drawback_source := ""
## Roots and scaling on two lines; one line in the portrait strip.
var roots_source := ""
## Class whose quirks the traits show (empty: every variant).
var viewer_class: StringName = &""
## Weapon under the mouse; previewed without being chosen.
var hovered: WeaponData
var stat_buttons: Array[RunSetupValue] = []
var keyboard_focus := false
## Shown while no weapon is selected: the chosen class.
var idle_art: Texture2D = preload("res://assets/denti/denti_unarmed.png")

func _ready() -> void:
	catalog_scroll = ScrollContainer.new()
	catalog_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	catalog_scroll.follow_focus = true
	add_child(catalog_scroll)
	grid = GridContainer.new()
	catalog_scroll.add_child(grid)
	preview = Control.new()
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(preview)
	art = TextureRect.new()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.add_child(art)
	weapon_name = _label(28)
	weapon_name.autowrap_mode = TextServer.AUTOWRAP_OFF
	weapon_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	roots_label = _label(17)
	roots_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	roots_label.add_theme_color_override("font_color", DentiUIStyle.MUTED)
	effect_label = _label(16)
	effect_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	drawback_label = _label(16)
	drawback_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	drawback_label.add_theme_color_override("font_color", DentiUIStyle.CORAL)
	for index in 3:
		var button := RunSetupValue.new()
		RunSetupStyle.quiet(button)
		preview.add_child(button)
		button.set_presentation([DentiUIIcons.stat(0), preload("res://assets/ui/reload_light.svg"), preload("res://assets/ui/range.svg")][index], 18, 24)
		stat_buttons.append(button)
		button.pressed.connect(_stat_details.bind(index))
		button.set_meta("controller_info_only", true)
		button.set_meta("controller_details", func() -> void: _stat_details(index))
	resized.connect(_layout)

func _label(font_size: int) -> Label:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.add_child(label)
	return label

func show_options(weapons: Array[WeaponData], selected: StringName = &"", locked_requirements: Dictionary = {}) -> void:
	options = weapons.duplicate()
	locked = locked_requirements.duplicate()
	selected_id = &""
	shown = null
	hovered = null
	for button in icon_buttons:
		grid.remove_child(button)
		button.queue_free()
	icon_buttons.clear()
	for index in options.size():
		var button := RunSetupChoice.new()
		var requirement: String = locked.get(options[index].id, "")
		button.tooltip_text = options[index].display_name + " · " + (requirement if requirement != "" else options[index].roots_text())
		button.pressed.connect(select_weapon.bind(index))
		button.mouse_entered.connect(_hover.bind(index))
		button.mouse_exited.connect(_hover.bind(-1))
		button.set_meta("controller_details", func() -> void: details_requested.emit(options[index].display_name, requirement if requirement != "" else RunSetupPresentation.details(options[index], viewer_class)))
		grid.add_child(button)
		button.show_artwork(RunSetupPresentation.weapon_icon(options[index]))
		if requirement != "": _mark_locked(button)
		elif UnlockBadge.fresh("weapon:" + str(options[index].id)): UnlockBadge.attach(button)
		icon_buttons.append(button)
	_present(null)
	catalog_scroll.scroll_vertical = 0
	for index in options.size():
		if options[index].id == selected:
			select_weapon(index, false)
			break
	_layout()

func _mark_locked(button: RunSetupChoice) -> void:
	button.set_meta("locked", true)
	button.artwork.modulate = LOCKED_TINT
	var lock := TextureRect.new()
	lock.name = "Lock"
	lock.texture = preload("res://assets/ui/setup_lock.svg")
	lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(lock)
	lock.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	lock.offset_left = -24
	lock.offset_top = -24
	lock.offset_right = -6
	lock.offset_bottom = -6

func selected_weapon() -> WeaponData:
	for weapon in options:
		if weapon.id == selected_id: return weapon
	return null

func select_weapon(index: int, notify: bool = true) -> void:
	if index < 0 or index >= options.size(): return
	var weapon := options[index]
	var requirement: String = locked.get(weapon.id, "")
	shown = weapon
	selected_id = weapon.id if requirement == "" else &""
	_present(weapon)
	refresh()
	_layout()
	if notify:
		DentiUIMotion.reveal(preview)
		selection_changed.emit()

## Fills the preview with this weapon (chosen or hovered), or the idle art.
func _present(weapon: WeaponData) -> void:
	if weapon == null:
		art.texture = idle_art
		art.modulate = Color.WHITE
		weapon_name.text = ""
		roots_label.text = ""
		roots_source = ""
		effect_source = ""
		effect_label.text = ""
		drawback_source = ""
		drawback_label.text = ""
		for button in stat_buttons: button.visible = false
		return
	var requirement: String = locked.get(weapon.id, "")
	art.texture = RunSetupPresentation.weapon_icon(weapon)
	art.modulate = LOCKED_TINT if requirement != "" else Color.WHITE
	weapon_name.text = weapon.display_name
	roots_source = requirement if requirement != "" else weapon.roots_text() + "\n" + weapon.scaling_label()
	roots_label.text = roots_source
	var values := RunSetupPresentation.values(weapon)
	for stat in 3:
		stat_buttons[stat].value = values[stat]
		stat_buttons[stat].tooltip_text = [weapon.scaling_description(), WeaponPresentation.pause_label(weapon),"Befehlsreichweite" if weapon.attack_mode == &"command" else "Reichweite"][stat]
		stat_buttons[stat].visible = requirement == "" and (weapon.attack_mode != &"command" or stat == 2)
	var traits: Array[Dictionary] = []
	if requirement == "": traits = RunSetupPresentation.traits(weapon, viewer_class)
	effect_source = "\n".join(EffectLines.texts(traits, EffectLines.NORMAL))
	effect_label.text = effect_source
	drawback_source = "\n".join(EffectLines.texts(traits, EffectLines.COST))
	drawback_label.text = drawback_source


## Traits follow the chosen class: a Galvanist sees his own lightning.
func set_viewer_class(id: StringName) -> void:
	if viewer_class == id: return
	viewer_class = id
	_present(previewed())
	_layout()


func _hover(index: int) -> void:
	hovered = options[index] if index >= 0 and index < options.size() else null
	_present(hovered if hovered != null else shown)
	_layout()


func previewed() -> WeaponData:
	return hovered if hovered != null else shown


func refresh() -> void:
	for index in icon_buttons.size():
		var button: RunSetupChoice = icon_buttons[index]
		button.selected = shown != null and options[index].id == shown.id
		button.keyboard_focus = keyboard_focus
		button.refresh()
	for button in stat_buttons: RunSetupStyle.focus(button, keyboard_focus)

func focus_selection() -> void:
	if icon_buttons.is_empty() or not is_visible_in_tree(): return
	var index := 0
	for current in options.size():
		if shown != null and options[current].id == shown.id: index = current
	icon_buttons[index].grab_focus()
	catalog_scroll.ensure_control_visible(icon_buttons[index])

func _stat_details(index: int) -> void:
	var weapon := selected_weapon()
	if weapon == null: return
	if weapon.attack_mode == &"command":
		details_requested.emit("Befehlsreichweite", weapon.stats_text(1) + "\n" + weapon.description)
		return
	var title: String = ["Grundschaden", "Angriffspause", "Reichweite"][index]
	var text: String = ["Grundschaden auf Mk I: %d.\n%s\n%s" % [roundi(weapon.damage_at_tier(1)), weapon.scaling_description(), "Schadensart: " + weapon.damage_type_label()],
		"Zeit zwischen zwei Angriffen auf Mk I: %.2f Sekunden. Putzeifer verkürzt die Angriffspause." % weapon.interval_at_tier(1),
		"Zielreichweite auf Mk I: %d." % roundi(weapon.range_at_tier(1))][index]
	if weapon.attack_mode == &"plant":
		title = ["Salbeischuss", "Pflanztakt", "Reichweite"][index]
		text = ["Schaden eines Salbeischusses auf Mk I: %d.\n%s" % [roundi(weapon.damage_at_tier(1)), weapon.scaling_description()],
			"Der Stab pflanzt auf Mk I alle %.2f Sekunden. Putzeifer verkürzt den Pflanztakt; dadurch stehen mehr Pflanzen gleichzeitig." % weapon.interval_at_tier(1),
			"Salbeitriebe schießen auf Gegner in mittlerer Entfernung. Höhere Mk-Stufen und Reichweite-Verzauberungen vergrößern sie."][index]
	details_requested.emit(title, text)

func _layout() -> void:
	if preview == null: return
	var layout := RunSetupLayout.weapons(size, options.size())
	catalog_scroll.position = layout.gallery.position
	catalog_scroll.size = layout.gallery.size
	grid.columns = layout.columns
	grid.add_theme_constant_override("h_separation", layout.separation)
	grid.add_theme_constant_override("v_separation", layout.separation)
	for button in icon_buttons:
		button.custom_minimum_size = Vector2.ONE * layout.cell
	preview.position = layout.preview.position
	preview.size = layout.preview.size
	var extent := preview.size
	var compact := extent.y < 220
	var font_size := 18 if compact else 30
	if weapon_name.get_theme_font_size("font_size") != font_size:
		weapon_name.add_theme_font_size_override("font_size", font_size)
	var roots_size := 14 if compact else 17
	if roots_label.get_theme_font_size("font_size") != roots_size:
		roots_label.add_theme_font_size_override("font_size", roots_size)
	effect_label.visible = false
	drawback_label.visible = false
	if previewed() == null:
		art.position = Vector2.ZERO
		art.size = extent
		return
	if layout.portrait:
		var art_size := minf(extent.x * 0.26, extent.y)
		art.position = Vector2(0, (extent.y - art_size) * 0.5)
		art.size = Vector2.ONE * art_size
		var left := art_size + 10
		weapon_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_place_name(Rect2(left, 0, extent.x - left, 48), font_size)
		roots_label.text = roots_source.replace("\n", " · ")
		roots_label.position = Vector2(left, 49)
		roots_label.size = Vector2(extent.x - left, 22)
		roots_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_place_stats(Rect2(left, extent.y - 48, extent.x - left, 48), 14)
		_place_traits(Rect2(left, 74, extent.x - left, extent.y - 48 - 74), 13, HORIZONTAL_ALIGNMENT_LEFT)
	else:
		roots_label.text = roots_source
		var name_height := 42.0 if compact else 76.0
		var roots_height := 38.0 if compact else 48.0
		# Traits sit under the base values; the art shrinks to make room.
		var effect_size := 13 if compact else 16
		var effect_height := 0.0
		if not effect_source.is_empty():
			effect_label.add_theme_font_size_override("font_size", effect_size)
			DentiUIComponents.wrap_text(effect_label, effect_source, extent.x, effect_size, true)
			# The label's own line height, not the bare paragraph height.
			effect_height = effect_label.get_minimum_size().y
		var drawback_height := 0.0
		if not drawback_source.is_empty():
			drawback_label.add_theme_font_size_override("font_size", effect_size)
			DentiUIComponents.wrap_text(drawback_label, drawback_source, extent.x, effect_size, true)
			drawback_height = drawback_label.get_minimum_size().y
		var trait_height := effect_height + drawback_height
		var effect_gap := 10.0 if trait_height > 0.0 else 0.0
		var art_size := minf(260, minf(extent.x * 0.8, extent.y * (0.28 if compact else 0.52)))
		art_size = minf(art_size, maxf(0, extent.y - name_height - roots_height - 52 - effect_gap - trait_height))
		var height := art_size + name_height + roots_height + 52 + effect_gap + trait_height
		var top := maxf(0, (extent.y - height) * 0.5)
		art.position = Vector2((extent.x - art_size) * 0.5, top)
		art.size = Vector2.ONE * art_size
		weapon_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_place_name(Rect2(0, top + art_size, extent.x, name_height), font_size)
		roots_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		roots_label.position = Vector2(0, weapon_name.position.y + name_height)
		roots_label.size = Vector2(extent.x, roots_height)
		_place_stats(Rect2(0, roots_label.position.y + roots_height + 4, extent.x, 48), 14 if compact else 18)
		effect_label.visible = effect_height > 0.0
		effect_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		effect_label.position = Vector2(0, roots_label.position.y + roots_height + 52 + effect_gap)
		effect_label.size = Vector2(extent.x, effect_height)
		drawback_label.visible = drawback_height > 0.0
		drawback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		drawback_label.position = Vector2(0, effect_label.position.y + effect_height)
		drawback_label.size = Vector2(extent.x, drawback_height)

## Traits in a fixed strip: costs claim their lines first, effects take the
## rest. Effects that do not fit stay in Details; costs never drop.
func _place_traits(rect: Rect2, font_size: int, alignment: HorizontalAlignment) -> void:
	var drawback_height := 0.0
	if not drawback_source.is_empty():
		drawback_label.add_theme_font_size_override("font_size", font_size)
		DentiUIComponents.wrap_text(drawback_label, drawback_source, rect.size.x, font_size, true)
		drawback_height = drawback_label.get_minimum_size().y
	var effect_height := 0.0
	if not effect_source.is_empty():
		effect_label.add_theme_font_size_override("font_size", font_size)
		DentiUIComponents.wrap_text(effect_label, effect_source, rect.size.x, font_size, true)
		var wrapped := effect_label.text.split("\n")
		var line_height := effect_label.get_minimum_size().y / float(wrapped.size())
		var kept := wrapped.slice(0, floori(maxf(0.0, rect.size.y - drawback_height) / maxf(line_height, 1.0)))
		effect_label.text = "\n".join(kept)
		effect_height = line_height * kept.size()
	for label: Label in [effect_label, drawback_label]:
		label.horizontal_alignment = alignment
	effect_label.visible = effect_height > 0.0
	effect_label.position = rect.position
	effect_label.size = Vector2(rect.size.x, effect_height)
	drawback_label.visible = drawback_height > 0.0
	drawback_label.position = rect.position + Vector2(0, effect_height)
	drawback_label.size = Vector2(rect.size.x, drawback_height)


func _place_name(rect: Rect2, font_size: int) -> void:
	# Shape at the final width. Label's deferred autowrap minimum can retain
	# a narrow column's height across rotations (also in paused/headless saves).
	DentiUIComponents.wrap_text(weapon_name, previewed().display_name, rect.size.x, font_size, true)
	weapon_name.position = rect.position
	weapon_name.size = rect.size

func _place_stats(rect: Rect2, font_size: int) -> void:
	for index in 3:
		var button := stat_buttons[index]
		button.position = rect.position + Vector2(index * rect.size.x / 3.0, 0)
		button.size = Vector2(rect.size.x / 3.0, rect.size.y)
		button.set_presentation(button.image.texture, font_size, 18 if font_size < 16 else 26)
