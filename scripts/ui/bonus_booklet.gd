class_name BonusBooklet
extends HBoxContainer

## The left page holds one stamp per wave (20 per page), the right page its report.

const PAPER := Color("fbf1dc")
const PAPER_SHADE := Color("efe0c2")
const INK := Color("2b202b")
const RULE := Color(0.36, 0.5, 0.78, 0.22)
const MARGIN_LINE := Color(0.85, 0.35, 0.35, 0.35)
## Ballpoint ink for the handwritten values.
const PEN := Color("2b4c9c")
const PEN_GREEN := Color("1d6e57")
const PEN_RED := Color("b23a32")
const STAMP_COLORS := {
	&"normal": Color("2f8f74"),
	&"clean": Color("c98a12"),
	&"boss": Color("c8453b"),
	&"final": Color("92223e"),
	&"endless": Color("844394"),
}
const STAMP_CELLS := {&"normal": 0, &"clean": 1, &"boss": 2, &"final": 3, &"endless": 4}
const EMPTY_CELL := 5
const FIRST_SPLAT := 6
const PAGE_FOLD := 919
## One ruled line of the right page (entries, tubes and empty lines share it).
const ROW := 32.0
const ROW_COMPACT := 22.0
## Painted border of bonusheft_pages.png (texture pixels): right, top and bottom
## edge of the paper. The right page keeps its entries inside them at any scale.
const PAPER_BORDER_RIGHT := 36.0
const PAPER_BORDER_TOP := 28.0
const PAPER_BORDER_BOTTOM := 40.0
const PAGE_GAP := 6.0
var paper_halves: Array[NinePatchRect] = []

var stamp_page: StampPage
var right: VBoxContainer
var tubes: DamageTubes
var ruled_fill: RuledFill
var compact := false
var page_margin: MarginContainer


func _init() -> void:
	add_theme_constant_override("separation", 0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pages := art("pages")
	if pages:
		# A Node2D keeps the painted backdrop out of the HBox's layout and focus.
		var background := Node2D.new()
		add_child(background)
		for side in 2:
			var half := NinePatchRect.new()
			half.texture = pages
			half.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			var start := 0 if side == 0 else PAGE_FOLD
			var end := PAGE_FOLD if side == 0 else pages.get_width()
			half.region_rect = Rect2(start, 0, end - start, pages.get_height())
			half.patch_margin_left = 68 if side == 0 else 96
			half.patch_margin_right = 36 if side == 0 else 68
			half.patch_margin_top = 54
			half.patch_margin_bottom = 54
			half.mouse_filter = Control.MOUSE_FILTER_IGNORE
			background.add_child(half)
			paper_halves.append(half)
	stamp_page = StampPage.new()
	add_child(stamp_page)
	var spine := Control.new()
	spine.custom_minimum_size.x = 18
	spine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(spine)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14 if side != "left" else 24)
	add_child(margin)
	page_margin = margin
	right = VBoxContainer.new()
	# No gaps: every entry is exactly one ruled line high, so the lines keep one pitch.
	right.add_theme_constant_override("separation", 0)
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(right)
	tubes = DamageTubes.new()
	ruled_fill = RuledFill.new()
	if pages:
		resized.connect(_fit_paper)
		stamp_page.resized.connect(_fit_paper)


static func art(part: String) -> Texture2D:
	var path := "res://assets/ui/bonusheft_%s.png" % part
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


static func stamp_region(index: int) -> Rect2:
	@warning_ignore("integer_division")
	return Rect2(index % 3 * 256, index / 3 * 256, 256, 256)


func _fit_paper() -> void:
	# Scale the entire height uniformly. Only the paper between the protected
	# edges stretches horizontally, so the staples, margin and corners keep shape.
	var fold := stamp_page.size.x + 9.0
	for side in 2:
		var half := paper_halves[side]
		var paper_scale := (size.y + 12.0) / half.region_rect.size.y
		half.scale = Vector2.ONE * paper_scale
		half.position = Vector2(-8 if side == 0 else fold, -8)
		var width := fold + 8.0 if side == 0 else size.x - fold + 4.0
		half.size = Vector2(width / paper_scale, half.region_rect.size.y)
	_fit_margins((size.y + 12.0) / paper_halves[1].region_rect.size.y)


## Entries stay inside the painted border, which grows with the page height.
## The paper reaches 4 px past the right and bottom edge and starts 8 px above.
func _fit_margins(paper_scale: float) -> void:
	var wanted := {
		"right": maxi(ceili(PAPER_BORDER_RIGHT * paper_scale - 4.0 + PAGE_GAP), 14),
		"top": maxi(ceili(PAPER_BORDER_TOP * paper_scale - 8.0 + PAGE_GAP), 14),
		"bottom": maxi(ceili(PAPER_BORDER_BOTTOM * paper_scale - 4.0 + PAGE_GAP), 14),
	}
	for side in wanted:
		if page_margin.get_theme_constant("margin_" + side) != wanted[side]:
			page_margin.add_theme_constant_override("margin_" + side, wanted[side])


## Vertical page margins around the entries (top + bottom).
func vertical_margin() -> float:
	return page_margin.get_theme_constant("margin_top") + page_margin.get_theme_constant("margin_bottom")


func set_compact(value: bool, narrow: bool = false) -> void:
	compact = value
	stamp_page.cell = 24.0 if compact else (42.0 if narrow else 58.0)
	stamp_page.update_minimum_size()
	stamp_page.queue_redraw()
	tubes.row_height = ROW_COMPACT if compact else ROW
	tubes.update_minimum_size()
	ruled_fill.row_height = tubes.row_height
	ruled_fill.queue_redraw()
	queue_redraw()


## `stamps`: [{wave, kind}] for the waves played so far, current one included.
func setup(stamps: Array, current_wave: int, boss_preview: Array = []) -> void:
	stamp_page.boss_preview.assign(boss_preview)
	stamp_page.current = current_wave
	stamp_page.first = int((current_wave - 1) / StampPage.COUNT) * StampPage.COUNT + 1
	stamp_page.entries.clear()
	for entry in stamps:
		stamp_page.entries[int(entry.wave)] = StringName(str(entry.kind))
	stamp_page.landing = 1.0


func _draw() -> void:
	if not paper_halves.is_empty(): return
	var left_width := stamp_page.size.x + 9.0
	var height := size.y
	# Two pages with a soft fold shadow and staples on the spine.
	draw_rect(Rect2(Vector2(4, 5), size), Color(0, 0, 0, 0.28))
	draw_rect(Rect2(Vector2.ZERO, Vector2(left_width, height)), PAPER_SHADE)
	draw_rect(Rect2(Vector2(left_width, 0), Vector2(size.x - left_width, height)), PAPER)
	# Notebook margin line; the entries draw their own ruled lines.
	draw_line(Vector2(left_width + 16, 0), Vector2(left_width + 16, height), MARGIN_LINE, 1.5)
	draw_rect(Rect2(Vector2(left_width - 6, 0), Vector2(12, height)), Color(0, 0, 0, 0.07))
	draw_line(Vector2(left_width, 0), Vector2(left_width, height), Color(INK, 0.25), 1.5)
	for fraction in [0.25, 0.75]:
		draw_rect(Rect2(Vector2(left_width - 2, height * fraction - 9), Vector2(4, 18)), Color("9a9aa6"))


class StampPage extends Control:
	signal wave_picked(wave: int)
	const COLUMNS := 5
	const ROWS := 4
	const COUNT := COLUMNS * ROWS
	const HEADER := 26.0
	const HEADER_LARGE := 42.0
	## Pixel boundary between wood and rubber in the 256 × 408 side view.
	const RUBBER_Y := 372
	var impressions := BonusBooklet.art("stamps")
	var tool_texture := BonusBooklet.art("stamp_tool")
	var entries := {}
	var boss_preview: Array[int] = []
	var first := 1
	var current := 1
	## Wave whose report the right page shows; ringed on the stamp page.
	var selected := 1:
		set(value):
			selected = value
			queue_redraw()
	var cell := 54.0
	## 0 = the current stamp is still in the air, 1 = it has landed.
	var landing := 1.0:
		set(value):
			landing = value
			queue_redraw()
	## Stamp tool above the current field: 1 = lifted high, 0 = pressed down.
	var tool_lift := 1.0:
		set(value):
			tool_lift = value
			queue_redraw()
	var tool_alpha := 0.0:
		set(value):
			tool_alpha = value
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	func _get_minimum_size() -> Vector2:
		return Vector2(COLUMNS * cell + 16.0, ROWS * cell + header() + 32.0)

	func _gui_input(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT: return
		for index in COUNT:
			if _center(index).distance_to(click.position) <= cell * 0.45 and entries.has(first + index):
				accept_event()
				wave_picked.emit(first + index)
				return

	## Heading band above the stamps; larger books get more air under the cover edge.
	func header() -> float:
		return HEADER if cell < 30 else HEADER_LARGE

	func current_center() -> Vector2:
		return _center(current - first)

	func _center(index: int) -> Vector2:
		@warning_ignore("integer_division")
		return Vector2(8.0 + (index % COLUMNS + 0.5) * cell, header() + 4.0 + (index / COLUMNS + 0.5) * cell)

	func _draw() -> void:
		var font := get_theme_default_font()
		var page_number := int((first - 1) / COUNT) + 1
		var heading := "Bonusheft" if page_number == 1 else "Bonusheft · Seite %d" % page_number
		# Centered over the stamp grid with room below the cover edge.
		draw_string(font, Vector2(8, header() - (5.0 if cell < 30 else 10.0)), heading, HORIZONTAL_ALIGNMENT_CENTER, COLUMNS * cell, 13 if cell < 30 else 22, Color(BonusBooklet.INK, 0.85))
		var has_preview := false
		for index in COUNT:
			var wave := first + index
			var center := _center(index)
			var radius := cell * 0.4
			var kind: StringName = entries.get(wave, &"")
			if kind == &"" or (wave == current and landing < 1.0):
				_empty(font, center, radius, wave)
				if wave > current and wave in boss_preview and kind == &"":
					has_preview = true
					draw_set_transform(center - Vector2(0, radius * 0.58))
					var outline := _crown(radius * 0.32)
					outline.append(outline[0])
					draw_polyline(outline, Color(BonusBooklet.INK, 0.58), 1.2, true)
					draw_set_transform(Vector2.ZERO)
			if kind != &"":
				_stamp(font, center, radius, wave, kind, 1.0 if wave != current else landing)
		if has_preview:
			draw_string(font, Vector2(12, header() + ROWS * cell + 15), "Blasse Krone: Boss geplant", HORIZONTAL_ALIGNMENT_LEFT, -1, 10 if cell < 30 else 14, BonusBooklet.INK)
		if selected != current and entries.has(selected) and selected >= first and selected < first + COUNT:
			draw_arc(_center(selected - first), cell * 0.5, 0, TAU, 32, Color(BonusBooklet.PEN, 0.8), 2.0, true)
		if tool_alpha > 0.0 and current >= first and current < first + COUNT:
			_tool(current_center(), entries.get(current, &"normal"))

	## Wooden hand stamp seen from the side; its rubber foot carries the ink colour.
	func _tool(center: Vector2, kind: StringName) -> void:
		var ink: Color = BonusBooklet.STAMP_COLORS.get(kind, BonusBooklet.STAMP_COLORS[&"normal"])
		var a := tool_alpha
		var size_ := cell * 1.4
		var shadow := clampf(1.0 - tool_lift, 0.0, 1.0)
		draw_set_transform(center + Vector2(0, size_ * 0.12), 0, Vector2(1.0, 0.35))
		draw_circle(Vector2.ZERO, size_ * lerpf(0.3, 0.5, shadow), Color(0, 0, 0, 0.12 + 0.18 * shadow * a))
		draw_set_transform(Vector2.ZERO)
		var foot_bottom := center.y + size_ * 0.1 - tool_lift * size_ * 2.4
		if tool_texture:
			var source := tool_texture.get_size()
			var ratio := size_ * 0.92 / source.x
			var origin := Vector2(center.x - source.x * ratio * 0.5, foot_bottom - source.y * ratio)
			var wood_size := Vector2(source.x, RUBBER_Y)
			var rubber_size := Vector2(source.x, source.y - RUBBER_Y)
			draw_texture_rect_region(tool_texture, Rect2(origin, wood_size * ratio),
				Rect2(Vector2.ZERO, wood_size), Color(Color.WHITE, a))
			draw_texture_rect_region(tool_texture, Rect2(origin + Vector2.DOWN * RUBBER_Y * ratio, rubber_size * ratio),
				Rect2(Vector2.DOWN * RUBBER_Y, rubber_size), Color(ink, a))
			return
		var wood := Color("c98b4f")
		var wood_dark := Color("8a5530")
		var foot := Rect2(center.x - size_ * 0.46, foot_bottom - size_ * 0.16, size_ * 0.92, size_ * 0.16)
		draw_rect(foot, Color(ink.darkened(0.25), a))
		var block := Rect2(center.x - size_ * 0.4, foot.position.y - size_ * 0.32, size_ * 0.8, size_ * 0.32)
		draw_rect(block, Color(wood, a))
		draw_rect(block, Color(wood_dark, a), false, 1.5)
		draw_line(block.position + Vector2(3, 4), Vector2(block.end.x - 3, block.position.y + 4), Color(1, 1, 1, 0.35 * a), 1.5)
		var neck := Rect2(center.x - size_ * 0.1, block.position.y - size_ * 0.36, size_ * 0.2, size_ * 0.36)
		draw_rect(neck, Color(wood_dark, a))
		var knob := Vector2(center.x, neck.position.y - size_ * 0.2)
		draw_circle(knob, size_ * 0.27, Color(wood_dark, a))
		draw_circle(knob, size_ * 0.23, Color(wood, a))
		draw_circle(knob + Vector2(-size_ * 0.08, -size_ * 0.08), size_ * 0.07, Color(1, 1, 1, 0.45 * a))

	func _empty(font: Font, center: Vector2, radius: float, wave: int) -> void:
		var boss := WaveController.is_boss_wave(wave)
		var color := Color(BonusBooklet.STAMP_COLORS[&"boss"], 0.45) if boss else Color(BonusBooklet.INK, 0.22)
		if impressions:
			var tint := Color("bd776d") if boss else Color.WHITE
			draw_texture_rect_region(impressions, Rect2(center - Vector2.ONE * radius, Vector2.ONE * radius * 2.0),
				BonusBooklet.stamp_region(BonusBooklet.EMPTY_CELL), Color(tint, 0.66))
		else:
			for segment in 12:
				var start := TAU * segment / 12.0
				draw_arc(center, radius, start, start + TAU / 24.0, 4, color, 1.4, true)
		var font_size := int(cell * 0.32)
		draw_string(font, Vector2(center.x - radius, center.y + font_size * 0.36), str(wave), HORIZONTAL_ALIGNMENT_CENTER, radius * 2.0, font_size, color)

	func _stamp(font: Font, center: Vector2, radius: float, wave: int, kind: StringName, t: float) -> void:
		if t <= 0.0: return
		var color: Color = BonusBooklet.STAMP_COLORS.get(kind, BonusBooklet.STAMP_COLORS[&"normal"])
		var eased := 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 3.0)
		var scale_now := lerpf(1.25, 1.0, eased)
		var alpha := clampf(t * 2.5, 0.0, 1.0) * 0.9
		var tilt := deg_to_rad(float((wave * 37) % 31) - 15.0)
		draw_set_transform(center, tilt, Vector2.ONE * scale_now)
		if impressions:
			var reach := Vector2.ONE * radius * 1.1
			draw_texture_rect_region(impressions, Rect2(-reach, reach * 2.0),
				BonusBooklet.stamp_region(BonusBooklet.STAMP_CELLS.get(kind, 0)), Color(Color.WHITE, alpha))
		else:
			draw_circle(Vector2.ZERO, radius, Color(color, 0.16 * alpha))
			draw_arc(Vector2.ZERO, radius, 0, TAU, 32, Color(color, alpha), maxf(cell * 0.08, 2.0), true)
			draw_arc(Vector2.ZERO, radius * 0.76, 0, TAU, 28, Color(color, alpha * 0.7), 1.0, true)
			match kind:
				&"clean": draw_colored_polygon(_star(radius * 0.55), Color(color, alpha))
				&"boss", &"final": draw_colored_polygon(_crown(radius * 0.55), Color(color, alpha))
		if kind == &"normal" or not BonusBooklet.STAMP_CELLS.has(kind) or (kind == &"endless" and not impressions):
			var font_size := int(cell * 0.36)
			draw_string(font, Vector2(-radius, font_size * 0.36), str(wave), HORIZONTAL_ALIGNMENT_CENTER, radius * 2.0, font_size, Color(color, alpha))
		draw_set_transform(Vector2.ZERO)
		if t >= 1.0:
			# Ink splatter that stays with the stamp.
			for drop in 3:
				var angle := float((wave * 53 + drop * 97) % 360)
				var offset := Vector2.from_angle(deg_to_rad(angle)) * radius * (1.15 + 0.12 * drop)
				var drop_radius := maxf(cell * (0.05 - drop * 0.012), 1.0)
				if impressions:
					var reach := Vector2.ONE * drop_radius
					draw_texture_rect_region(impressions, Rect2(center + offset - reach, reach * 2.0),
						BonusBooklet.stamp_region(BonusBooklet.FIRST_SPLAT + drop), Color(color, 0.55))
				else:
					draw_circle(center + offset, drop_radius, Color(color, 0.55))

	func _star(radius: float) -> PackedVector2Array:
		var points := PackedVector2Array()
		for index in 10:
			var reach := radius if index % 2 == 0 else radius * 0.45
			points.append(Vector2.from_angle(-PI / 2.0 + TAU * index / 10.0) * reach)
		return points

	func _crown(radius: float) -> PackedVector2Array:
		var w := radius
		var h := radius * 0.8
		return PackedVector2Array([Vector2(-w, h * 0.6), Vector2(-w, -h * 0.4), Vector2(-w * 0.5, h * 0.05),
			Vector2(0, -h * 0.75), Vector2(w * 0.5, h * 0.05), Vector2(w, -h * 0.4), Vector2(w, h * 0.6)])


## Damage share of this wave as toothpaste squeezed out of tubes.
## Empty ruled lines below the entries, down to the bottom of the page.
class RuledFill extends Control:
	var row_height := BonusBooklet.ROW

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_vertical = Control.SIZE_EXPAND_FILL

	func _draw() -> void:
		var y := row_height - 1.0
		while y < size.y:
			draw_line(Vector2(0, y), Vector2(size.x, y), BonusBooklet.RULE, 1.0)
			y += row_height


class DamageTubes extends Control:
	const LABEL_WIDTH := 0.36
	var tube_body := BonusBooklet.art("tube_body")
	var tube_nozzle := BonusBooklet.art("tube_nozzle")
	var paste_tip := BonusBooklet.art("paste_tip")
	var parts: Array = []
	var row_height := BonusBooklet.ROW_COMPACT
	var grow := 1.0:
		set(value):
			grow = value
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	func set_parts(value: Array) -> void:
		parts = value
		update_minimum_size()
		queue_redraw()

	func _get_minimum_size() -> Vector2:
		return Vector2(0, parts.size() * row_height)

	func _draw() -> void:
		var font := get_theme_default_font()
		var font_size := int(row_height * 0.42)
		var label_width := size.x * LABEL_WIDTH
		var percent_width := row_height * 2.2
		for index in parts.size():
			var part: Dictionary = parts[index]
			var top := index * row_height
			var middle := top + row_height * 0.5
			draw_line(Vector2(0, top + row_height - 1), Vector2(size.x, top + row_height - 1), BonusBooklet.RULE, 1.0)
			draw_string(font, Vector2(0, middle + font_size * 0.36), str(part.name), HORIZONTAL_ALIGNMENT_LEFT, label_width - 6, font_size, Color(BonusBooklet.INK, 0.85))
			var track := Rect2(label_width, middle - row_height * 0.2, size.x - label_width - percent_width, row_height * 0.4)
			# Tube: crimped end, body, nozzle; the paste strand comes out of the nozzle.
			var body := Rect2(track.position, Vector2(row_height * 1.1, track.size.y))
			if tube_body:
				draw_texture_rect(tube_body, body.grow_side(SIDE_LEFT, 3.0), false, part.color)
			else:
				draw_rect(Rect2(body.position - Vector2(3, 1), Vector2(4, body.size.y + 2)), Color(BonusBooklet.INK, 0.45))
				draw_rect(body, Color(part.color, 0.55))
			var nozzle := Rect2(body.end.x, middle - track.size.y * 0.25, 4, track.size.y * 0.5)
			if tube_nozzle:
				draw_texture_rect(tube_nozzle, nozzle, false, part.color)
			else:
				draw_rect(nozzle, Color(BonusBooklet.INK, 0.45))
			var strand_start := body.end.x + 4.0
			var strand_room := track.end.x - strand_start
			var length := strand_room * clampf(float(part.share), 0.0, 1.0) * grow
			if length > 1.0:
				# As thick as the nozzle opening, so the paste really comes out of it.
				var thickness := nozzle.size.y * 0.8
				draw_rect(Rect2(strand_start, middle - thickness * 0.5, length, thickness), part.color)
				draw_line(Vector2(strand_start, middle - thickness * 0.15), Vector2(strand_start + length, middle - thickness * 0.15), Color(1, 1, 1, 0.45), 1.0)
				if paste_tip:
					var tip_size := Vector2(thickness * 1.6, thickness)
					draw_texture_rect(paste_tip, Rect2(Vector2(strand_start + length, middle) - tip_size * 0.5, tip_size), false, part.color)
				else:
					draw_circle(Vector2(strand_start + length, middle), thickness * 0.5, part.color)
			var percent := "%d %%" % roundi(float(part.share) * 100.0 * grow)
			draw_string(font, Vector2(size.x - percent_width, middle + font_size * 0.36), percent, HORIZONTAL_ALIGNMENT_RIGHT, percent_width, font_size, Color(BonusBooklet.INK, 0.85))


## One line of the report, written into the booklet: printed label, dotted
## leader, a ballpoint value and the ruled line underneath. `gain` lines are a
## green note with a tick instead.
class LedgerRow extends Control:
	var label := ""
	var value := ""
	var pen := BonusBooklet.PEN
	var gain := false
	var row_height := BonusBooklet.ROW
	var icon: Texture2D

	func _init(text: String = "", written: String = "", ink: Color = BonusBooklet.PEN, is_gain: bool = false, symbol: Texture2D = null) -> void:
		label = text
		value = written
		pen = ink
		gain = is_gain
		icon = symbol
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_horizontal = Control.SIZE_EXPAND_FILL

	func set_compact(compact: bool) -> void:
		row_height = BonusBooklet.ROW_COMPACT if compact else BonusBooklet.ROW
		update_minimum_size()
		queue_redraw()

	func _get_minimum_size() -> Vector2:
		return Vector2(120, row_height)

	func _draw() -> void:
		var font := get_theme_default_font()
		var base := size.y - row_height * 0.24
		draw_line(Vector2(0, size.y - 1), Vector2(size.x, size.y - 1), BonusBooklet.RULE, 1.0)
		var value_size := int(row_height * 0.62)
		var label_size := int(row_height * 0.42)
		var x := 0.0
		if icon != null:
			var extent := row_height * 0.62
			draw_texture_rect(icon, Rect2(Vector2(0, base - extent * 0.82), Vector2.ONE * extent), false)
			x = extent + 6.0
		if gain:
			# Green note with a hand-drawn tick.
			var tick := PackedVector2Array([Vector2(x, base - value_size * 0.35), Vector2(x + value_size * 0.28, base - value_size * 0.05), Vector2(x + value_size * 0.72, base - value_size * 0.78)])
			draw_polyline(tick, pen, 2.5, true)
			_write(font, Vector2(x + value_size * 0.9, base), value, value_size, -1.5)
			return
		draw_string(font, Vector2(x, base), label.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, label_size, Color(BonusBooklet.INK, 0.55))
		var label_end := x + font.get_string_size(label.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, label_size).x + 8.0
		var value_width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, value_size).x
		var value_x := size.x - value_width - 4.0
		var dot := label_end
		while dot < value_x - 10.0:
			draw_circle(Vector2(dot, base - 2), 1.0, Color(BonusBooklet.INK, 0.25))
			dot += 7.0
		_write(font, Vector2(value_x, base), value, value_size, -2.0)

	## Ballpoint handwriting stand-in: the value sits slightly tilted on the line.
	func _write(font: Font, at: Vector2, text: String, font_size: int, degrees: float) -> void:
		draw_set_transform(at, deg_to_rad(degrees), Vector2.ONE)
		draw_string(font, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, pen)
		draw_set_transform(Vector2.ZERO)
