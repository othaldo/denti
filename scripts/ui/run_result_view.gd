class_name RunResultView
extends VBoxContainer

## The visual run summary on the end screen: four headline tiles, the strongest
## weapons as share bars and one quiet line with the remaining numbers.

const COUNT_DURATION := 0.8
const WEAPON_ROWS := 3

var tiles: GridContainer
var weapons: VBoxContainer
var extras: Label
var tile_values: Dictionary = {}
var compact := false
var extra_parts := PackedStringArray()
var extra_minor := PackedStringArray()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 14)
	tiles = GridContainer.new()
	tiles.columns = 4
	tiles.add_theme_constant_override("h_separation", 10)
	tiles.add_theme_constant_override("v_separation", 10)
	add_child(tiles)
	_add_tile(&"wave", DentiUIIcons.hud(4), "Welle")
	_add_tile(&"time", DentiUIIcons.hud(5), "Zeit")
	_add_tile(&"kills", DentiUIIcons.stat(8), "Kills")
	_add_tile(&"damage", DentiUIIcons.stat(0), "Schaden")
	weapons = VBoxContainer.new()
	weapons.add_theme_constant_override("separation", 6)
	add_child(weapons)
	extras = Label.new()
	extras.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	extras.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	extras.add_theme_color_override("font_color", DentiUIStyle.MUTED)
	add_child(extras)


## Returns false when the run carried no telemetry, so the caller keeps its text fallback.
func present(recap: Dictionary, coins: int, weapon_names: Callable, proc_names: Callable) -> bool:
	var run: Dictionary = recap.get("telemetry", {})
	visible = not run.is_empty()
	if not visible: return false
	var elapsed := maxi(roundi(float(run.get("elapsed", 0.0))), 0)
	_set_tile(&"wave", int(recap.get("wave_reached", 0)), _plain)
	_set_tile(&"time", elapsed, _clock)
	_set_tile(&"kills", int(run.get("kills", 0)), _short)
	_set_tile(&"damage", roundi(float(run.get("total_damage", 0.0))), _short)
	_present_weapons(run.get("weapon_damage", {}), weapon_names)
	var parts := PackedStringArray()
	var minor := PackedStringArray()
	var bosses := int(run.get("bosses_defeated", 0))
	if bosses > 0: parts.append("%d %s" % [bosses, "Boss" if bosses == 1 else "Bosse"])
	parts.append("%s erlitten" % _short(roundi(float(run.get("damage_taken", 0.0)))))
	parts.append("%s Münzen · %s übrig" % [_short(int(run.get("coins_collected", 0))), _short(coins)])
	var chests := int(run.get("chests_found", 0))
	if chests > 0:
		minor.append("%d %s · %d behalten" % [chests, "Kapsel" if chests == 1 else "Kapseln", int(run.get("chests_kept", 0))])
	var proc_damage: Dictionary = run.get("proc_damage", {})
	var procs: Array = proc_damage.keys()
	procs.sort_custom(func(a: Variant, b: Variant) -> bool: return float(proc_damage[a]) > float(proc_damage[b]))
	if not procs.is_empty():
		minor.append("%s %s" % [proc_names.call(StringName(str(procs[0]))), _short(roundi(float(proc_damage[procs[0]])))])
	extra_parts = parts
	extra_minor = minor
	_refresh_extras()
	return true


func _refresh_extras() -> void:
	extras.text = " · ".join(extra_parts if compact else extra_parts + extra_minor)


## Four tiles need roughly 480 px side by side; narrower panels stack them 2 x 2.
func layout(width: float, short_view: bool, show_weapons := true) -> void:
	var narrow := width < 576
	var tiny := width < 340
	compact = narrow or short_view
	tiles.columns = 4 if width >= 480 else 2
	add_theme_constant_override("separation", 8 if compact else 14)
	for tile: PanelContainer in tiles.get_children():
		tile.custom_minimum_size.y = 50 if short_view else (64 if compact else 84)
		var value: Label = tile.get_meta("value")
		value.add_theme_font_size_override("font_size", 18 if short_view else (22 if compact else 30))
		var caption: Label = tile.get_meta("caption")
		caption.add_theme_font_size_override("font_size", 11 if compact else 13)
		var icon: TextureRect = tile.get_meta("icon")
		icon.custom_minimum_size = Vector2.ONE * (24 if short_view else (32 if compact else 44))
		icon.visible = not tiny
	weapons.visible = show_weapons and not short_view and weapons.get_child_count() > 0
	for row: Control in weapons.get_children():
		row.get_meta("icon").custom_minimum_size = Vector2.ONE * (28 if compact else 36)
	extras.add_theme_font_size_override("font_size", 12 if compact else 14)
	_refresh_extras()


func _add_tile(id: StringName, texture: Texture2D, caption_text: String) -> void:
	var tile := PanelContainer.new()
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var surface := MenuStyle.box(DentiUIStyle.PANEL, DentiUIStyle.LINE, 16, 1)
	surface.content_margin_left = 10
	surface.content_margin_right = 12
	surface.content_margin_top = 6
	surface.content_margin_bottom = 6
	tile.add_theme_stylebox_override("panel", surface)
	tiles.add_child(tile)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	tile.add_child(row)
	var icon := TextureRect.new()
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)
	var labels := VBoxContainer.new()
	labels.add_theme_constant_override("separation", -4)
	labels.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(labels)
	var value := Label.new()
	value.add_theme_color_override("font_color", DentiUIStyle.INK)
	labels.add_child(value)
	var caption := Label.new()
	caption.text = caption_text.to_upper()
	caption.add_theme_color_override("font_color", DentiUIStyle.MUTED)
	labels.add_child(caption)
	tile.set_meta("value", value)
	tile.set_meta("caption", caption)
	tile.set_meta("icon", icon)
	tile_values[id] = tile


func _set_tile(id: StringName, amount: int, format: Callable) -> void:
	var tile: PanelContainer = tile_values[id]
	var label: Label = tile.get_meta("value")
	label.text = format.call(amount)
	label.tooltip_text = MetaCounters.number(amount)
	if tile.has_meta("count_tween"):
		var previous: Tween = tile.get_meta("count_tween")
		if previous.is_valid(): previous.kill()
	if amount <= 0 or not is_inside_tree() or not DentiUIMotion.enabled(self): return
	# Numbers roll up once; the final text is set up front so layout never jumps.
	label.custom_minimum_size.x = label.get_minimum_size().x
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tile.set_meta("count_tween", tween)
	tween.tween_method(func(value: float) -> void: label.text = format.call(roundi(value)), 0.0, float(amount), COUNT_DURATION) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_delay(0.12 * tiles.get_children().find(tile))


func _present_weapons(damage: Dictionary, weapon_names: Callable) -> void:
	for row in weapons.get_children():
		weapons.remove_child(row)
		row.queue_free()
	var total := 0.0
	for amount in damage.values(): total += float(amount)
	var ids: Array = damage.keys()
	ids.sort_custom(func(a: Variant, b: Variant) -> bool: return float(damage[a]) > float(damage[b]))
	for index in mini(WEAPON_ROWS, ids.size()):
		var id := StringName(str(ids[index]))
		var amount := float(damage[ids[index]])
		var share := amount / maxf(total, 1.0)
		weapons.add_child(_weapon_row(id, weapon_names.call(id), amount, share, index == 0))


func _weapon_row(id: StringName, weapon_name: String, amount: float, share: float, best: bool) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var icon := TextureRect.new()
	var weapon := WeaponCatalog.by_id(id)
	icon.texture = RunSetupPresentation.weapon_icon(weapon) if weapon != null else null
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)
	row.set_meta("icon", icon)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	column.add_theme_constant_override("separation", 3)
	row.add_child(column)
	var line := HBoxContainer.new()
	column.add_child(line)
	var name_label := Label.new()
	name_label.text = weapon_name
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.add_theme_font_size_override("font_size", 15)
	name_label.add_theme_color_override("font_color", DentiUIStyle.INK)
	line.add_child(name_label)
	var value := Label.new()
	value.text = "%s · %d %%" % [_short(roundi(amount)), roundi(share * 100.0)]
	value.add_theme_font_size_override("font_size", 14)
	value.add_theme_color_override("font_color", DentiUIStyle.GOLD if best else DentiUIStyle.MUTED)
	line.add_child(value)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = 8
	bar.max_value = 1.0
	bar.step = 0.0
	bar.value = share
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("background", MenuStyle.box(DentiUIStyle.RAISED, Color.TRANSPARENT, 4, 0))
	bar.add_theme_stylebox_override("fill", MenuStyle.box(DentiUIStyle.GOLD if best else DentiUIStyle.MINT.darkened(0.15), Color.TRANSPARENT, 4, 0))
	column.add_child(bar)
	if is_inside_tree() and DentiUIMotion.enabled(self):
		bar.value = 0.0
		var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(bar, "value", share, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_delay(0.35)
	return row


static func _plain(value: int) -> String:
	return str(value)


static func _clock(seconds: int) -> String:
	return "%d:%02d" % [floori(seconds / 60.0), seconds % 60]


## Large totals stay readable at a glance: 12.345 · 123 Tsd. · 1,2 Mio.
static func _short(value: int) -> String:
	var magnitude := absi(value)
	if magnitude >= 1_000_000_000: return _decimal(value / 1_000_000_000.0) + " Mrd."
	if magnitude >= 1_000_000: return _decimal(value / 1_000_000.0) + " Mio."
	if magnitude >= 100_000: return str(roundi(value / 1000.0)) + " Tsd."
	return MetaCounters.number(value)


static func _decimal(value: float) -> String:
	var rounded := snappedf(value, 0.1 if absf(value) < 100 else 1.0)
	var text := str(rounded) if absf(value) < 100 else str(roundi(rounded))
	if text.ends_with(".0"): text = text.trim_suffix(".0")
	return text.replace(".", ",")
