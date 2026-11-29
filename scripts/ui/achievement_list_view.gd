class_name AchievementListView
extends Control
## Account achievements as cards with painted badge, goal and progress.

const CARD_HEIGHT := 104.0
const GAP := 10.0

var store: ProgressionStore
var heading: Label
var total_label: Label
var meter: ProgressBar
var category: OptionButton
var status: OptionButton
var grid: GridContainer
var empty_label: Label
var cards: Array[Button] = []
var available := Vector2.ZERO


func _ready() -> void:
	# The tab already names the page; the row shows only the earned count.
	heading = Label.new()
	heading.add_theme_color_override("font_color", DentiUIStyle.MUTED)
	add_child(heading)
	total_label = Label.new()
	total_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	total_label.add_theme_color_override("font_color", DentiUIStyle.MINT)
	add_child(total_label)
	meter = ProgressBar.new()
	meter.show_percentage = false
	meter.max_value = AchievementCatalog.ALL.size()
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meter.add_theme_stylebox_override("background", MenuStyle.box(DentiUIStyle.LINE, Color.TRANSPARENT, 2, 0))
	meter.add_theme_stylebox_override("fill", MenuStyle.box(DentiUIStyle.GOLD, Color.TRANSPARENT, 2, 0))
	add_child(meter)
	category = OptionButton.new()
	category.add_item("Alle Kategorien")
	for id in AchievementCatalog.CATEGORIES: category.add_item(Achievements.CATEGORY_NAMES.get(id, str(id)))
	status = OptionButton.new()
	for title in ["Alle", "Offen", "Erreicht"]: status.add_item(title)
	for option in [category, status]:
		option.fit_to_longest_item = false
		option.add_theme_font_size_override("font_size", 14)
		option.item_selected.connect(func(_index: int) -> void: _rebuild())
		add_child(option)
	grid = GridContainer.new()
	grid.add_theme_constant_override("h_separation", int(GAP))
	grid.add_theme_constant_override("v_separation", int(GAP))
	add_child(grid)
	empty_label = Label.new()
	empty_label.text = "Keine passenden Erfolge"
	empty_label.add_theme_color_override("font_color", DentiUIStyle.MUTED)
	add_child(empty_label)
	resized.connect(func() -> void: layout_in(size))


func configure(progress: ProgressionStore) -> void:
	store = progress
	var earned := AchievementCatalog.ALL.filter(func(definition: AchievementData) -> bool: return _earned(definition)).size()
	total_label.text = "%d/%d" % [earned, AchievementCatalog.ALL.size()]
	heading.text = "%d %%" % roundi(100.0 * earned / maxf(AchievementCatalog.ALL.size(), 1))
	meter.value = earned
	_rebuild()


func _earned(definition: AchievementData) -> bool:
	return store != null and str(definition.id) in store.achievements


func _rebuild() -> void:
	for card in cards:
		grid.remove_child(card)
		card.queue_free()
	cards.clear()
	var wanted: StringName = AchievementCatalog.CATEGORIES[category.selected - 1] if category.selected > 0 else &""
	for definition in AchievementCatalog.ALL:
		var earned := _earned(definition)
		if wanted != &"" and definition.category != wanted: continue
		if status.selected == 1 and earned: continue
		if status.selected == 2 and not earned: continue
		var card := _card(definition, earned)
		grid.add_child(card)
		cards.append(card)
	empty_label.visible = cards.is_empty()
	layout_in(size if size.x > 0 else available)


func _card(definition: AchievementData, earned: bool) -> Button:
	var card := Button.new()
	MenuStyle.action(card)
	card.add_theme_stylebox_override("normal", MenuStyle.box(DentiUIStyle.PANEL, Achievements.tier_color(definition.tier) if earned else DentiUIStyle.LINE, 16, 1))
	card.set_meta("achievement_id", definition.id)
	card.set_meta("controller_info_only", true)
	ControllerFocus.tag(card, "achievement:%s" % definition.id)
	var secret := definition.hidden and not earned
	var badge := AchievementBadge.new().setup(definition, earned)
	badge.name = "Badge"
	card.add_child(badge)
	var title := _label(card, "???" if secret else definition.title, 16, DentiUIStyle.INK if earned else DentiUIStyle.MUTED)
	title.name = "Title"
	var detail := _label(card, "Geheimer Erfolg" if secret else definition.description, 13, DentiUIStyle.MUTED)
	detail.name = "Detail"
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var progress := _label(card, Achievements.progress_text(definition, store) + " · " + Achievements.TIER_NAMES[definition.tier - 1], 12, Achievements.tier_color(definition.tier) if earned else DentiUIStyle.MUTED)
	progress.name = "Progress"
	var bar := ProgressBar.new()
	bar.name = "Bar"
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.max_value = maxi(definition.goal, 1)
	bar.value = definition.goal if earned else mini(Achievements.value(definition, store), definition.goal)
	bar.visible = definition.goal > 1 and not earned and not secret
	bar.add_theme_stylebox_override("background", MenuStyle.box(DentiUIStyle.LINE, Color.TRANSPARENT, 2, 0))
	bar.add_theme_stylebox_override("fill", MenuStyle.box(DentiUIStyle.GOLD, Color.TRANSPARENT, 2, 0))
	card.add_child(bar)
	card.tooltip_text = ("???" if secret else definition.title + "\n" + definition.description)
	card.resized.connect(_layout_card.bind(card))
	return card


func _label(parent: Control, text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _layout_card(card: Button) -> void:
	var text_x := 84.0
	var width := maxf(card.size.x - text_x - 12, 40)
	var badge: Control = card.get_node("Badge")
	badge.position = Vector2(12, (CARD_HEIGHT - 60) / 2)
	badge.size = Vector2(60, 60)
	var title: Label = card.get_node("Title")
	title.position = Vector2(text_x, 8)
	title.size = Vector2(width, 22)
	var detail: Label = card.get_node("Detail")
	detail.position = Vector2(text_x, 30)
	detail.size = Vector2(width, 36)
	var progress: Label = card.get_node("Progress")
	progress.position = Vector2(text_x, CARD_HEIGHT - 28)
	progress.size = Vector2(width * 0.5, 18)
	var bar: ProgressBar = card.get_node("Bar")
	bar.position = Vector2(text_x + width * 0.5 + 6, CARD_HEIGHT - 20)
	bar.size = Vector2(width * 0.5 - 6, 4)


func layout_in(extent: Vector2) -> void:
	available = extent
	if heading == null or extent.x < 1: return
	var width := extent.x
	heading.add_theme_font_size_override("font_size", 17 if width < 420 else 22)
	total_label.add_theme_font_size_override("font_size", 18 if width < 420 else 22)
	heading.position = Vector2.ZERO
	heading.size = Vector2(width - 90, 34)
	total_label.position = Vector2(width - 106, 0)
	total_label.size = Vector2(90, 34)
	meter.position = Vector2(0, 40)
	meter.size = Vector2(width, 4)
	var half := (width - 8) / 2
	category.position = Vector2(0, 58)
	category.size = Vector2(half, 48)
	status.position = Vector2(half + 8, 58)
	status.size = Vector2(half, 48)
	grid.columns = clampi(floori((width + GAP) / 330), 1, 3)
	var cell := (width - (grid.columns - 1) * GAP) / grid.columns
	for card in cards: card.custom_minimum_size = Vector2(cell, CARD_HEIGHT)
	grid.position = Vector2(0, 122)
	grid.size.x = width
	empty_label.position = Vector2(0, 132)
	empty_label.size = Vector2(width, 32)
	custom_minimum_size.y = 122 + maxf(48, ceili(float(cards.size()) / grid.columns) * (CARD_HEIGHT + GAP) - GAP)
