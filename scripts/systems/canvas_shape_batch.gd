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

func clear() -> void:
	rects.clear()
	tints.clear()
	lines.clear()

func is_empty() -> bool:
	return rects.is_empty() and lines.is_empty()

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
	var points: PackedVector2Array = layer[0]
	var colors: PackedColorArray = layer[1]
	var previous := center + Vector2(cos(start) * size.x, sin(start) * size.y)
	for step in range(1, segments + 1):
		var angle := lerpf(start, end, float(step) / segments)
		var next := center + Vector2(cos(angle) * size.x, sin(angle) * size.y)
		points.append(previous)
		points.append(next)
		colors.append(color)
		previous = next

## Closed outline (full circle or ellipse).
func ring(center: Vector2, radius: Variant, segments: int, color: Color, width: float) -> void:
	arc(center, radius, 0.0, TAU, segments, color, width)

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

## Discs first, then outlines from thin to wide.
func draw(canvas: CanvasItem) -> void:
	draw_discs(canvas)
	draw_lines(canvas)

func _layer(width: float) -> Array:
	if not lines.has(width):
		lines[width] = [PackedVector2Array(), PackedColorArray()]
	return lines[width]
