class_name WeaponMasteryNotice
extends CanvasLayer
## A brief, noninteractive intermission celebration; never opens a reward choice.

var panel: Panel
var heading: Label
var weapon_label: Label
var icon: TextureRect
var remaining := 0.0
var source_title := ""
var source_weapon := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 40
	panel = Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.theme = DentiUIStyle.make_theme()
	panel.add_theme_stylebox_override("panel", MenuStyle.box(DentiUIStyle.PANEL, DentiUIStyle.GOLD, 16, 2))
	add_child(panel)
	icon = TextureRect.new()
	icon.custom_minimum_size = Vector2(44, 44)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(icon)
	heading = Label.new()
	heading.add_theme_font_size_override("font_size", 17)
	heading.autowrap_mode = TextServer.AUTOWRAP_OFF
	heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(heading)
	weapon_label = Label.new()
	weapon_label.add_theme_font_size_override("font_size", 14)
	weapon_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	weapon_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(weapon_label)
	get_viewport().size_changed.connect(_layout)
	visible = false


## Seals of the starter weapon, weapon kill ranks ("weapon_id:rank_id")
## and/or weapons the lifetime counters just opened.
func present(id: StringName, awards: Array[String], unlocks: Array[String] = [], rank_ups: Array[String] = [], achievements: Array[String] = []) -> void:
	var earned: Array[AchievementData] = []
	for achievement_id in achievements:
		var achievement := Achievements.by_id(StringName(achievement_id))
		if achievement != null: earned.append(achievement)
	var ranks: Array = []
	for key in rank_ups:
		var parsed := RunMetaProgress.parse_rank_up(key)
		if not parsed.is_empty(): ranks.append(parsed)
	var unlocked: PackedStringArray = []
	var first_unlock: WeaponData = null
	var items: Array[ShopOfferData] = []
	for weapon_id in unlocks:
		if weapon_id.begins_with("item:"):
			var item := ItemCatalog.by_id(StringName(weapon_id.trim_prefix("item:")))
			if item != null: items.append(item)
			continue
		var weapon := WeaponCatalog.by_id(StringName(weapon_id))
		if weapon == null: continue
		unlocked.append(weapon.display_name)
		if first_unlock == null: first_unlock = weapon
	var definition: WeaponMasteryData = WeaponMasteries.by_id(StringName(awards[-1])) if not awards.is_empty() and WeaponMasteries.valid_weapon(id) else null
	if definition != null:
		icon.texture = WeaponMasteryIcons.icon(definition.icon_index)
		source_title = "Zahnprüfung bestanden" if definition.id == &"exam" else definition.display_name + " erreicht"
		source_weapon = WeaponCatalog.by_id(id).display_name
		if not unlocked.is_empty(): source_weapon += "\nNeu: " + ", ".join(unlocked)
	elif not ranks.is_empty():
		var weapon: WeaponData = ranks[-1][0]
		var rank: WeaponKillRankData = ranks[-1][1]
		icon.texture = WeaponKillRankIcons.icon(rank.icon_index)
		source_title = rank.display_name + " · " + weapon.display_name
		source_weapon = "Finish " + rank.finish_name
		if ranks.size() > 1: source_weapon += " · +%d" % (ranks.size() - 1)
		if not unlocked.is_empty(): source_weapon += "\nNeu: " + ", ".join(unlocked)
	elif not earned.is_empty():
		icon.texture = AchievementIcons.icon(earned[-1])
		source_title = earned[-1].title
		source_weapon = "Erfolg freigeschaltet"
		if earned.size() > 1: source_weapon += " · +%d" % (earned.size() - 1)
		if not unlocked.is_empty(): source_weapon += "\nNeu: " + ", ".join(unlocked)
	elif first_unlock != null:
		icon.texture = RunSetupPresentation.weapon_icon(first_unlock)
		source_title = "Waffe freigeschaltet" if unlocked.size() == 1 else "Waffen freigeschaltet"
		source_weapon = ", ".join(unlocked)
	elif not items.is_empty():
		icon.texture = items[0].icon_texture if items[0].icon_texture != null else DentiUIIcons.item(items[0].icon_index)
		source_title = "Item freigeschaltet" if items.size() == 1 else "Items freigeschaltet"
		source_weapon = ", ".join(items.map(func(item: ShopOfferData) -> String: return item.display_name))
	else:
		return
	remaining = 4.0
	visible = true
	_layout()
	DentiUIMotion.reveal(panel)


func _process(delta: float) -> void:
	if not visible: return
	remaining -= delta
	if remaining <= 0: visible = false


func _layout() -> void:
	if panel == null: return
	var factor := MenuLayout.ui_scale(get_viewport())
	var safe := HUDLayout.safe_rect(get_viewport().get_visible_rect().size)
	panel.scale = Vector2.ONE * factor
	var width := minf(360, safe.size.x / factor - 24)
	var text_width := width - 86
	var title_height := DentiUIComponents.wrap_text(heading, source_title, text_width, 17)
	var weapon_height := DentiUIComponents.wrap_text(weapon_label, source_weapon, text_width, 14)
	panel.size = Vector2(width, maxf(72, title_height + weapon_height + 28))
	icon.position = Vector2(14, (panel.size.y - 44) / 2)
	icon.size = Vector2(44, 44)
	heading.position = Vector2(72, 10)
	heading.size = Vector2(text_width, title_height)
	weapon_label.position = Vector2(72, 14 + title_height)
	weapon_label.size = Vector2(text_width, weapon_height)
	panel.position = Vector2(safe.position.x + (safe.size.x - panel.size.x * factor) / 2, safe.position.y + 12 * factor)
