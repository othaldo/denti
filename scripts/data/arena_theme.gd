class_name ArenaTheme
extends Resource
## Look of one arena (docs/ARENA_THEMES.md). Images live by convention in
## `assets/environment/themes/<id>/`; a missing image keeps the legacy layer,
## so painted assets take effect as soon as they are imported.

const ROOT := "res://assets/environment/themes/%s/%s.png"
const PARTICLES := "res://assets/environment/themes/particles.png"
const DECAL_GRID := Vector2i(4, 4)
const LANDMARK_GRID := Vector2i(2, 2)
const PROP_GRID := Vector2i(3, 2)
const BOUNDARY_GRID := Vector2i(4, 2)
const BOUNDARY_CORNER_GRID := Vector2i(2, 1)
const DETAIL_GRID := Vector2i(4, 4)
const AMBIENT_GRID := Vector2i(4, 2)
const PARTICLE_CELLS := 5

@export var id: StringName
## World units covered by one floor tile (the image is 2048 px).
@export var floor_world_size := 1024.0
## Massive style (docs/ARENA_STYLE_GUIDE.md): `mass.png` fills everything
## outside the arena and `edge_h.png` / `edge_v.png` form its broken edge.
## World units covered by one mass tile (the image is 1024 px).
@export var mass_world_size := 768.0
## World size of the edge strips across the wall (the images are 384 px deep).
@export var edge_depth := 288.0
## Share of `edge_depth` that reaches past the wall line into the room.
@export_range(0.0, 0.8) var edge_reach := 0.35
## Extra floor the bottom edge takes away, so feet stop in front of its broken
## line instead of standing on the mass.
@export var edge_block := 76.0
## How far the camera may look past the arena edge. The massive style wants a
## broad visible band of the surrounding terrain.
@export var camera_overscan := 56.0
## Depth of the mass: it darkens from the edge (0) towards the far shade.
@export_range(0.0, 1.0) var mass_far_shade := 0.5
@export var mass_falloff := 520.0
## Drop shadow the broken edge casts onto the floor.
@export_range(0.0, 1.0) var edge_shadow := 0.42
@export var edge_shadow_offset := 18.0
## Multiplied onto floor details, so they read as small objects instead of smudges.
@export var detail_tint := Color(1, 1, 1, 1)
## The painted mass comes alive by colour (scripts/game/arena_mass_life.gdshader).
## Keys: hue from, hue to (degrees; from < 0 wraps past red), min saturation,
## min value. A strength of 0 switches the effect off.
@export_group("Mass life")
@export var life_pulse_key := Vector4.ZERO
@export var life_pulse := 0.0
## Texture pixels the pulsing pools ripple.
@export var life_wobble := 0.0
@export var life_shine_key := Vector4.ZERO
@export var life_shine := 0.0
@export var life_sparkle_key := Vector4.ZERO
@export var life_sparkle := 0.0
@export var life_sway_key := Vector4.ZERO
## Texture pixels the leaves move.
@export var life_sway := 0.0
@export_group("")
## Rare moments over the mass (`ambient.png`, docs/tasks/CODEX_ARENA_AMBIENT.md).
@export var ambient_moments: Array[ArenaMoment] = []
## Seconds between two moments (feather, steam puff), picked at random.
@export var ambient_moment_interval := Vector2(2.5, 6.0)
## Void movement in world units per second (acid, chocolate).
@export var void_scroll := Vector2.ZERO
## Darkening of the void: right behind the border, and far away from it.
@export_range(0.0, 1.0) var void_near_shade := 0.35
@export_range(0.0, 1.0) var void_far_shade := 0.78
## World units over which the void fades from near to far shade.
@export var void_falloff := 420.0
@export var decal_count := 56
@export var decal_scale := Vector2(48.0, 128.0)
## Decal opacity in the arena centre; it rises to 1 towards the walls.
@export_range(0.0, 1.0) var decal_center_alpha := 0.55
## Relative frequency per decal cell; empty = equal.
@export var decal_weights: PackedFloat32Array = []
## Hundreds of tone-on-tone floor details (`details.png`), like grass tufts.
@export var detail_count := 260
@export var detail_scale := Vector2(22.0, 54.0)
@export_range(0.0, 1.0) var detail_alpha := 0.75
## Boundary objects (`boundary.png`) replace the straight border when present.
## Distance between neighbouring objects along a wall, in world units.
@export var boundary_spacing := 96.0
@export var boundary_size := Vector2(150.0, 220.0)
## Share of an object's height that reaches past the arena edge into the room.
@export_range(0.1, 0.9) var boundary_reach := 0.3
@export var boundary_corner_size := 340.0
## Wind: sideways shift of a fully flexible object's top edge in texture
## pixels, and the wind period range in seconds.
@export var boundary_sway := 16.0
@export var boundary_period := Vector2(2.6, 4.4)
## Flexibility per boundary cell (0 = rigid stone, 1 = feather); empty = 1.
@export var boundary_flex: PackedFloat32Array = []
## Relative frequency per boundary cell; quiet filler cells should dominate and
## loud motifs stay accents. Empty = equal.
@export var boundary_weights: PackedFloat32Array = []
## Neighbouring objects share a motif in runs of this length range, so walls
## read as coherent groups instead of a random mix.
@export var boundary_run := Vector2i(2, 4)
## Rows of boundary objects; the second row sits farther out and darker.
@export_range(1, 2) var boundary_rows := 1
## The boundary is scenery: it is desaturated and tinted towards the theme so it
## never competes with combat.
@export_range(0.0, 1.0) var boundary_desaturate := 0.3
@export var boundary_tint := Color(0.84, 0.84, 0.88)
@export var boundary_corner_flex: PackedFloat32Array = []
@export var landmark_count := 3
@export var landmark_scale := Vector2(220.0, 340.0)
@export var prop_count := 12
@export var prop_scale := Vector2(170.0, 300.0)
## Painted border thickness in world units, measured outward from the wall line.
@export var border_depth := 128.0
## Tint of the light pool; alpha is its strength.
@export var light_color := Color(1.0, 0.96, 0.88, 0.10)
## Light pool centre as a fraction of the arena size.
@export var light_center := Vector2(0.5, 0.45)
## Darkening towards the arena walls (0 = none). Only the floor, never sprites.
@export_range(0.0, 1.0) var vignette := 0.30
## Large-scale light/dark variation of the floor against visible tiling.
@export_range(0.0, 0.3) var variation := 0.10
@export var boss_tint := Color(1.0, 0.88, 0.86)
## Cell in the shared particle atlas, -1 = no ambient particles.
@export_range(-1, 4) var particle_cell := -1
@export var particle_color := Color(1.0, 1.0, 1.0, 0.7)
@export var particle_amount := 0

## Tiled parts imported with mipmaps.
const MIPMAPPED := ["floor", "mass"]

var _textures: Dictionary = {}


func has_mass_life() -> bool:
	return life_pulse > 0.0 or life_shine > 0.0 or life_sparkle > 0.0 or life_sway > 0.0


func is_massive() -> bool:
	return texture("mass") != null and texture("edge_h") != null and texture("edge_v") != null


func texture(part: String) -> Texture2D:
	if not _textures.has(part):
		var path := ROOT % [id, part]
		_textures[part] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _textures[part]


## A repeating version for tiled layers (floor, void, border edge). Only these
## repeat: on the arena node itself repeat would bleed opposite image edges into
## corners, props and atlas cells.
func tiled(part: String) -> Texture2D:
	var key := part + ":tiled"
	if not _textures.has(key):
		var source := texture(part)
		var repeating: CanvasTexture = null
		if source != null:
			repeating = CanvasTexture.new()
			repeating.diffuse_texture = source
			repeating.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
			# Floor and mass are painted larger than they are drawn; mipmaps keep
			# the scaled-down sampling cheap on integrated GPUs (imported with them).
			if part in MIPMAPPED:
				repeating.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_textures[key] = repeating
	return _textures[key]


func particle_texture() -> Texture2D:
	if particle_cell < 0 or not ResourceLoader.exists(PARTICLES): return null
	var atlas := AtlasTexture.new()
	atlas.atlas = load(PARTICLES)
	var cell_width := atlas.atlas.get_width() / float(PARTICLE_CELLS)
	atlas.region = Rect2(cell_width * particle_cell, 0.0, cell_width, atlas.atlas.get_height())
	return atlas


static func cell(atlas: Texture2D, grid: Vector2i, index: int) -> Rect2:
	var size := atlas.get_size() / Vector2(grid)
	return Rect2(Vector2(index % grid.x, index / grid.x) * size, size)
