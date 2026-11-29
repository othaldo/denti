class_name WeaponMasteryCard
extends Button

const HEIGHT := 200.0

var data: WeaponData
var flags := 0
var kills := 0
## Class staffs have kill ranks but no mastery seals.
var has_seals := true
var artwork: TextureRect
var heading: Label
var progress: Label
var badges: Array[TextureRect] = []
var captions: Array[Label] = []
var rank_icon: TextureRect
var rank_label: Label
var rank_bar: ProgressBar


func _ready() -> void:
	MenuStyle.action(self)
	custom_minimum_size.y = HEIGHT
	var complete := flags == WeaponMasteries.all_flags() if has_seals else WeaponKillRanks.next_rank(kills) == null
	add_theme_stylebox_override("normal", MenuStyle.box(DentiUIStyle.PANEL, DentiUIStyle.GOLD if complete else DentiUIStyle.LINE, 16, 1))
	artwork = _art(RunSetupPresentation.weapon_icon(data))
	heading = _label(18)
	progress = _label(14)
	progress.text = "%d/4" % (WeaponMasteries.ids_for(flags).size() if has_seals else WeaponKillRanks.level(kills))
	progress.add_theme_color_override("font_color", DentiUIStyle.GOLD if complete else DentiUIStyle.MUTED)
	var reached := WeaponKillRanks.rank_at(kills)
	var next := WeaponKillRanks.next_rank(kills)
	rank_icon = _art(WeaponKillRankIcons.icon((reached if reached != null else next).icon_index))
	if reached == null: rank_icon.modulate = Color(0.42, 0.38, 0.46, 0.5)
	rank_label = _label(13)
	rank_label.text = WeaponKillRanks.summary(kills) if reached == null else reached.display_name + " · " + WeaponKillRanks.summary(kills).trim_prefix(reached.display_name + " · ")
	rank_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	rank_label.add_theme_color_override("font_color", DentiUIStyle.GOLD if reached != null else DentiUIStyle.MUTED)
	rank_bar = ProgressBar.new()
	rank_bar.show_percentage = false
	rank_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var floor_kills := reached.kills if reached != null else 0
	rank_bar.min_value = floor_kills
	rank_bar.max_value = next.kills if next != null else maxi(kills, 1)
	rank_bar.value = kills
	rank_bar.add_theme_stylebox_override("background", MenuStyle.box(DentiUIStyle.LINE, Color.TRANSPARENT, 2, 0))
	rank_bar.add_theme_stylebox_override("fill", MenuStyle.box(DentiUIStyle.GOLD, Color.TRANSPARENT, 2, 0))
	add_child(rank_bar)
	for definition in (WeaponMasteries.ALL if has_seals else []):
		var art := _art(WeaponMasteryIcons.icon(definition.icon_index))
		art.modulate = Color.WHITE if flags & definition.flag else Color(0.42, 0.38, 0.46, 0.5)
		badges.append(art)
		var caption := _label(12)
		caption.text = "Prüfung" if definition.id == &"exam" else definition.display_name
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.add_theme_color_override("font_color", DentiUIStyle.INK if flags & definition.flag else DentiUIStyle.MUTED)
		captions.append(caption)
	tooltip_text = data.display_name + " · " + progress.text + "\nAnforderungen ansehen"
	resized.connect(_layout)
	_layout()


func _art(texture: Texture2D) -> TextureRect:
	var art := TextureRect.new()
	art.texture = texture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	return art


func _label(font_size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label


func _layout() -> void:
	if artwork == null: return
	artwork.position = Vector2(14, 10)
	artwork.size = Vector2(60, 72)
	DentiUIComponents.wrap_text(heading, data.display_name, maxf(size.x - 100, 40), 18)
	heading.position = Vector2(88, 14)
	heading.size = Vector2(maxf(size.x - 102, 40), 48)
	progress.position = Vector2(88, 65)
	progress.size = Vector2(size.x - 102, 22)
	rank_icon.position = Vector2(12, 92)
	rank_icon.size = Vector2(28, 28)
	rank_label.position = Vector2(46, 92)
	rank_label.size = Vector2(maxf(size.x - 58, 40), 20)
	rank_bar.position = Vector2(46, 114)
	rank_bar.size = Vector2(maxf(size.x - 58, 40), 4)
	var cell := (size.x - 24) / 4
	for index in badges.size():
		badges[index].position = Vector2(12 + index * cell + (cell - 32) / 2, 132)
		badges[index].size = Vector2(32, 32)
		captions[index].position = Vector2(12 + index * cell, 168)
		captions[index].size = Vector2(cell, 20)
