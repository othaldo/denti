class_name HerbPlanting
extends RefCounted
## Planting animation of the Kräuterzahn, the counterpart of NecrodentSummon:
## the staff jabs into the ground, a glowing seed arcs from its head to the
## spot, the soil bursts open and leaves sparkle while the herb grows.

const CAST_SECONDS := 0.42
## Seed flight from the staff head to the ground, part of the growth time.
const SEED_SECONDS := 0.2
const SOIL := Color("5a3a22")
const SOIL_LIGHT := Color("9a6a3e")
const SEED := Color(0.62, 0.95, 0.45)


## Staff jab strength (0..1) for the remaining cast time.
static func plunge(time_left: float) -> float:
	if time_left <= 0.0: return 0.0
	var elapsed := CAST_SECONDS - time_left
	return smoothstep(0.0, 0.12, elapsed) * (1.0 - smoothstep(0.18, CAST_SECONDS, elapsed))


## Glowing seed with a short trail on its arc from the staff head to the ground.
static func draw_seed(sparks: Batch, tip: Vector2, ground: Vector2, progress: float, color: Color) -> void:
	if progress <= 0.0 or progress >= 1.0: return
	var apex := tip.lerp(ground, 0.5) + Vector2(0, -28.0)
	var seed_color := color if color.a > 0.0 else SEED
	for step in 5:
		var along := maxf(progress - step * 0.06, 0.0)
		var at := _arc(tip, apex, ground, along)
		var fade := 1.0 - step / 5.0
		sparks.disc(at, lerpf(4.5, 1.5, step / 4.0), Color(seed_color, 0.75 * fade))
	sparks.disc(_arc(tip, apex, ground, progress), 3.0, Color(1, 1, 0.9, 0.95))


## Soil burst and leaf sparkles at the planting spot; `rise` runs 0..1. The
## soil goes under the herb, the sparkles above it.
static func draw_sprout(soil: Batch, sparks: Batch, at: Vector2, rise: float, color: Color, sprout_seed: int) -> void:
	if rise <= 0.0 or rise >= 1.0: return
	var open := smoothstep(0.0, 0.35, rise)
	var fade := 1.0 - smoothstep(0.55, 1.0, rise)
	var width := lerpf(8.0, 22.0, open)
	soil.disc(at, Vector2(width, width * 0.4), Color(SOIL, 0.8 * fade))
	soil.ring(at, Vector2(width, width * 0.4), 20, Color(SOIL_LIGHT, 0.9 * fade))
	var leaf := color if color.a > 0.0 else SEED
	for crumb in 7:
		var angle := (crumb + 0.37 * sprout_seed) * TAU / 7.0
		var ray := Vector2(cos(angle), sin(angle) * 0.4)
		var height := sin(PI * minf(rise * 1.3, 1.0)) * (9.0 + (crumb + sprout_seed) % 3 * 5.0)
		var spot := at + ray * width * (0.8 + rise * 0.7) + Vector2.UP * height
		if crumb % 3 == 0:
			sparks.disc(spot, lerpf(2.6, 1.0, rise), Color(leaf, fade))
		else:
			sparks.disc(spot, lerpf(2.2, 0.8, rise), Color(SOIL_LIGHT, fade))


## Circles and outlines of the garden, collected so a whole layer draws in two
## batched commands (one textured disc pass, one multiline) instead of one
## command per shape. Mixing shapes, transforms and textures per herb broke
## batching and cost hundreds of draw calls in a full garden.
class Batch:
	var rects: Array[Rect2] = []
	var tints: Array[Color] = []
	var points := PackedVector2Array()
	var colors := PackedColorArray()

	## Filled circle or axis-aligned ellipse (`radius` as float or Vector2).
	func disc(center: Vector2, radius: Variant, color: Color) -> void:
		var size: Vector2 = radius if radius is Vector2 else Vector2.ONE * float(radius)
		rects.append(Rect2(center - size, size * 2.0))
		tints.append(color)

	## Closed outline as line segments; `radius` as Vector2 for ellipses.
	func ring(center: Vector2, radius: Vector2, segments: int, color: Color) -> void:
		var previous := center + Vector2(radius.x, 0.0)
		for step in range(1, segments + 1):
			var angle := TAU * step / segments
			var next := center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y)
			points.append(previous)
			points.append(next)
			colors.append(color)
			previous = next

	func draw_discs(canvas: CanvasItem) -> void:
		var texture := LightningField._disc_texture()
		for index in rects.size():
			canvas.draw_texture_rect(texture, rects[index], false, tints[index])

	func draw_lines(canvas: CanvasItem, width: float) -> void:
		if not points.is_empty(): canvas.draw_multiline_colors(points, colors, width)


static func _arc(from: Vector2, apex: Vector2, to: Vector2, along: float) -> Vector2:
	return from.lerp(apex, along).lerp(apex.lerp(to, along), along)
