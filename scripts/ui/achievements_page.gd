class_name AchievementsPage
extends Control
## Achievements screen: tabs for account achievements and weapon masteries.

const TAB_HEIGHT := 46.0
const TAB_GAP := 14.0

var list_view: AchievementListView
var weapons_view: AchievementsMenu
var tabs: Dictionary = {}
var active: StringName = &"general"
var available := Vector2.ZERO


func setup(general: AchievementListView, weapons: AchievementsMenu) -> AchievementsPage:
	list_view = general
	weapons_view = weapons
	return self


func _ready() -> void:
	for id in [&"general", &"weapons"]:
		var button := Button.new()
		button.text = "Erfolge" if id == &"general" else "Waffen"
		MenuStyle.action(button, false, true)
		button.toggle_mode = true
		button.pressed.connect(show_tab.bind(id))
		ControllerFocus.tag(button, "achievement_tab:%s" % id)
		add_child(button)
		tabs[id] = button
	add_child(list_view)
	add_child(weapons_view)
	show_tab(active)
	resized.connect(func() -> void: layout_in(size))


func show_tab(id: StringName) -> void:
	active = id
	for key in tabs: tabs[key].button_pressed = key == id
	list_view.visible = id == &"general"
	weapons_view.visible = id == &"weapons"
	layout_in(size if size.x > 0 else available)


func current() -> Control:
	return (list_view as Control) if active == &"general" else weapons_view


func layout_in(extent: Vector2) -> void:
	available = extent
	if tabs.is_empty() or extent.x < 1: return
	var width := minf(extent.x, 360.0)
	var half := (width - 8) / 2
	tabs[&"general"].position = Vector2.ZERO
	tabs[&"general"].size = Vector2(half, TAB_HEIGHT)
	tabs[&"weapons"].position = Vector2(half + 8, 0)
	tabs[&"weapons"].size = Vector2(half, TAB_HEIGHT)
	var view := current()
	var top := TAB_HEIGHT + TAB_GAP
	view.position = Vector2(0, top)
	view.size = Vector2(extent.x, maxf(extent.y - top, 0))
	view.call("layout_in", Vector2(extent.x, maxf(extent.y - top, 0)))
	custom_minimum_size.y = top + view.custom_minimum_size.y
