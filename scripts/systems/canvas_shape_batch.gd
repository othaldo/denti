class_name CanvasShapeBatch
extends RefCounted
## Collects small circles and outlines so a whole layer draws in a few batched
## commands: one textured-disc pass and one draw_multiline_colors per width.
## Drawing such shapes per object, mixed with sprites, transforms or textures,
## breaks canvas batching and costs a draw call per switch (expensive in WebGL).

var rects: Array[Rect2] = []
var tints: Array[Color] = []
## Width -> [PackedVector2Array segments, PackedColorArray colors].
var lines: Dictionary = {}
## Pre-rendered ring texture -> [Array[Rect2], Array[Color]] (large static rings).
var sprites: Dictionary = {}
static var _rings: Dictionary = {}
static var _arcs: Dictionary = {}

func clear() -> void:
	rects.clear()
	tints.clear()
	lines.clear()
	sprites.clear()

func is_empty() -> bool:
	return rects.is_empty() and lines.is_empty() and sprites.is_empty()

## Filled circle, or an axis-aligned ellipse when `radius` is a Vector2.
func disc(center: Vector2, radius: Variant, color: Color) -> void:
	var size: Vector2 = radius if radius is Vector2 else Vector2.ONE * float(radius)
	rects.append(Rect2(center - size, size * 2.0))
	tints.append(color)

func line(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	var layer := _layer(width)
	layer[0].append(from)
	layer[0].append(to)
	layer[1].append(color)

## Arc from `start` to `end` (radians) as `segments` straight pieces; `radius`
## as Vector2 draws an ellipse.
func arc(center: Vector2, radius: Variant, start: float, end: float, segments: int, color: Color, width: float) -> void:
	var size: Vector2 = radius if radius is Vector2 else Vector2.ONE * float(radius)
	var layer := _layer(width)
	# Same points as stepping the angle per segment, but the unit arc is built
	# once per shape and placed with one native transform of the whole array.
	var unit := _unit_arc(start, end, segments)
	layer[0].append_array(Transform2D(Vector2(size.x, 0.0), Vector2(0.0, size.y), center) * unit)
	var colors: PackedColorArray = layer[1]
	var from := colors.size()
	colors.resize(from + segments)
	for index in range(from, from + segments): colors[index] = color

## Segment end points (pairs) of an arc on the unit circle, cached per shape.
static func _unit_arc(start: float, end: float, segments: int) -> PackedVector2Array:
	var key := Vector3(start, end, segments)
	var cached: Variant = _arcs.get(key)
	if cached != null: return cached
	var points := PackedVector2Array()
	var previous := Vector2(cos(start), sin(start))
	for step in range(1, segments + 1):
		var angle := lerpf(start, end, float(step) / segments)
		var next := Vector2(cos(angle), sin(angle))
		points.append(previous)
		points.append(next)
		previous = next
	_arcs[key] = points
	return points

## Closed outline (full circle or ellipse).
func ring(center: Vector2, radius: Variant, segments: int, color: Color, width: float) -> void:
	arc(center, radius, 0.0, TAU, segments, color, width)

## Large circle outline as one textured rect from a cached ring texture: no
## per-frame segment math, and every ring of the same size shares one batch.
func ring_sprite(center: Vector2, radius: float, color: Color, width: float) -> void:
	var texture := ring_texture(radius, width)
	if not sprites.has(texture): sprites[texture] = [[], []]
	var half := Vector2(texture.get_size()) * 0.5
	sprites[texture][0].append(Rect2(center - half, half * 2.0))
	sprites[texture][1].append(color)

## White anti-aliased ring of `radius` and stroke `width`, built once per size.
## Only the pixels of the stroke band are written, so building stays cheap.
static func ring_texture(radius: float, width: float) -> Texture2D:
	var key := Vector2(radius, width)
	if _rings.has(key): return _rings[key]
	var outer := radius + width * 0.5 + 1.0
	var size := int(ceil(outer)) * 2 + 2
	var center := Vector2(size, size) * 0.5
	var image := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var inner := maxf(radius - width * 0.5 - 1.0, 0.0)
	for y in size:
		var dy := y + 0.5 - center.y
		if absf(dy) > outer: continue
		var reach := sqrt(maxf(outer * outer - dy * dy, 0.0))
		var hole := sqrt(maxf(inner * inner - dy * dy, 0.0)) if absf(dy) < inner else 0.0
		# Left and right part of the stroke band in this row.
		for span in [Vector2(center.x - reach, center.x - hole), Vector2(center.x + hole, center.x + reach)]:
			for x in range(clampi(int(floor(span.x)), 0, size - 1), clampi(int(ceil(span.y)), 0, size - 1) + 1):
				var distance := Vector2(x + 0.5, y + 0.5).distance_to(center)
				var alpha := clampf(width * 0.5 + 0.5 - absf(distance - radius), 0.0, 1.0)
				if alpha > 0.0: image.set_pixel(x, y, Color(1, 1, 1, alpha))
	var texture := ImageTexture.create_from_image(image)
	_rings[key] = texture
	return texture

func draw_discs(canvas: CanvasItem) -> void:
	var texture := LightningField._disc_texture()
	for index in rects.size():
		canvas.draw_texture_rect(texture, rects[index], false, tints[index])

func draw_lines(canvas: CanvasItem) -> void:
	var widths := lines.keys()
	widths.sort()
	for width in widths:
		var layer: Array = lines[width]
		canvas.draw_multiline_colors(layer[0], layer[1], width)

func draw_sprites(canvas: CanvasItem) -> void:
	for texture: Texture2D in sprites:
		var entry: Array = sprites[texture]
		for index in entry[0].size():
			canvas.draw_texture_rect(texture, entry[0][index], false, entry[1][index])

## Discs first, then ring sprites, then outlines from thin to wide.
func draw(canvas: CanvasItem) -> void:
	draw_discs(canvas)
	draw_sprites(canvas)
	draw_lines(canvas)

func _layer(width: float) -> Array:
	if not lines.has(width):
		lines[width] = [PackedVector2Array(), PackedColorArray()]
	return lines[width]
