class_name DentiArena
extends Node2D
## Arena geometry plus its layered look (docs/ARENA_THEMES.md). Every static
## layer is drawn once per theme, size or seed change; combat redraws nothing
## except a scrolling void. Missing theme images fall back to the legacy look.

const SIZE := Vector2(1600.0, 1080.0)
const VIEWPORT_PADDING := Vector2(320.0, 360.0)
const WALL_WIDTH := 36.0
const PLAYER_MARGIN := 48.0
## Extra space between an enemy's body and the wall when positions are confined.
const ENEMY_WALL_GAP := 6.0
## New enemies appear at least this far from the outer arena edge.
const SPAWN_MARGIN := WALL_WIDTH + 8.0
const FLOOR: Texture2D = preload("res://assets/environment/dental_arena_floor.png")
const VOID_COLOR := Color("30313c")
const WALL_COLOR := Color("484450")
const WALL_EDGE_COLOR := Color("827d83")
const WALL_TRIM_COLOR := Color("c9b58f")
## Floor images are painted at twice their world size.
const FLOOR_PIXELS_PER_UNIT := 2.0
## Landmarks keep this distance from the spawn point in the arena centre.
const LANDMARK_CENTER_CLEARANCE := 280.0
const INNER_SHADOW := 44.0
const VARIATION_CELL := 48.0
const BOSS_MOOD_SECONDS := 1.2
const SWAY_SHADER: Shader = preload("res://scripts/game/arena_sway.gdshader")
const MASS_LIFE_SHADER := preload("res://scripts/game/arena_mass_life.gdshader")
const FLOOR_SHADER := preload("res://scripts/game/arena_floor.gdshader")
## World size of one texel of the baked floor overlay (variation and light).
const OVERLAY_CELL := 16.0
## Radius of the light in floor UV, from its centre to the vignette.
const LIGHT_REACH := 0.62
## How far a deep boundary clump grows past the regular line, in object heights.
const BOUNDARY_PUSH := 0.42
## Along-wall noise frequency: roughly one deep clump every few hundred units.
const BOUNDARY_NOISE_FREQUENCY := 0.0024
## Share of floor details that gather in a band along the walls.
const DETAIL_EDGE_SHARE := 0.45
const DETAIL_EDGE_BAND := 230.0
const SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.34)
## Share of an edge strip's depth that fades into the mass on its outer side.
const EDGE_FADE := 0.35
## Corner pieces cover this multiple of the edge depth.
const EDGE_CORNER_SCALE := 1.5
## Share of a boundary object's height that stays rigid.
const SWAY_KNEE := 0.5
## Boundary cells are painted 512 px high (docs/tasks/CODEX_ARENA_BOUNDARY.md).
const BOUNDARY_CELL_HEIGHT := 512.0
## How far the camera may look past the arena edge: enough for the boundary
## dressing, never so far that the arena reads as a framed picture.
const CAMERA_OVERSCAN := 56.0
## Extra room above the top wall so the wave timer never covers the playable floor.
const CAMERA_TOP_RESERVE := 110.0

var arena_size: Vector2 = SIZE
## Living accents on the mass (massive style only).
var ambient: ArenaAmbient
var floor_texture: Texture2D = FLOOR
var wall_color: Color = WALL_COLOR
var void_color: Color = VOID_COLOR
var trim_color: Color = WALL_TRIM_COLOR
var theme: ArenaTheme = ArenaThemeCatalog.by_id(ArenaThemeCatalog.DEFAULT_ID)
## Places decals, landmarks and props; saved with the run so resume matches.
var layout_seed: int = 1:
	set(value):
		layout_seed = value
		_rebuild()

var decals: Array[Dictionary] = []
var landmarks: Array[Dictionary] = []
var props: Array[Dictionary] = []
var details: Array[Dictionary] = []
## Boundary objects along the walls: foot position, angle, size, cell, row.
var boundary: Array[Dictionary] = []
var boss_mood := false
## Variation and light over the floor, premultiplied (FLOOR_SHADER).
var _overlay: Texture2D
var _light_gradient: Gradient
## Mean colour per atlas cell (_cell_means), keyed by atlas texture.
var _cell_mean_cache: Dictionary = {}
var _void_layer: VoidLayer
var _floor_layer: FloorLayer
var _floor_material: ShaderMaterial
## Shadow pass of the edges, without the mass life shader it does not need.
var _edge_shadow_layer: EdgeLayer
## Broken mass edges, the only arena part that carries the mass life shader.
var _edge_layer: EdgeLayer
var _particles: CPUParticles2D
var _mood_tween: Tween
var _camera: Camera2D
var _boundary_layer: Node2D
var _sway_materials: Dictionary = {}
var _shadow: Texture2D


## The broken mass edges in front of the floor. A layer of its own so the
## mass life shader runs only where the mass is painted, never over the floor.
class EdgeLayer extends Node2D:
	var arena: DentiArena
	var shadow := false

	func _draw() -> void:
		if not arena.is_massive():
			return
		if shadow:
			arena._draw_mass_edge_shadow(self)
		else:
			arena._draw_mass_edge_pass(self, Color.WHITE, 0.0)


## The floor with variation and light baked into one shaded pass, behind the
## arena's own drawing.
class FloorLayer extends Node2D:
	var arena: DentiArena

	func _draw() -> void:
		arena._draw_floor(self)


## Drawn behind the arena; redraws every frame only while its texture scrolls.
class VoidLayer extends Node2D:
	var arena: DentiArena
	var offset := Vector2.ZERO

	func _process(delta: float) -> void:
		if arena.theme == null or arena.theme.void_scroll == Vector2.ZERO or arena.theme.texture("void") == null or arena.theme.is_massive():
			return
		offset = (offset + arena.theme.void_scroll * delta).posmodv(arena.theme.texture("void").get_size())
		queue_redraw()

	func _draw() -> void:
		var viewport_size := get_viewport_rect().size
		var area := Rect2(-viewport_size, arena.arena_size + viewport_size * 2.0)
		var floor_rect := Rect2(Vector2.ZERO, arena.arena_size)
		if arena.theme != null and arena.theme.is_massive():
			# The surrounding terrain is one painted mass, scaled to its world size.
			var mass := arena.theme.tiled("mass")
			var factor := mass.get_width() / arena.theme.mass_world_size
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE / factor)
			var tile := Vector2.ONE * arena.theme.mass_world_size
			var origin := area.position.snapped(tile) - tile + offset
			# The opaque floor hides everything inside the arena, so the mass is
			# only drawn in the four bands around it; on weak GPUs every shaded
			# pixel counts. Each band starts on the tile grid to keep the pattern.
			# The mass is opaque too, so no void colour goes underneath.
			for band in _bands_around(area, floor_rect):
				var start := origin + ((band.position - origin) / tile).floor() * tile
				draw_texture_rect(mass, Rect2(start * factor, (band.end - start) * factor), true)
			draw_set_transform(Vector2.ZERO)
			_draw_falloff(area, 0.0, arena.theme.mass_far_shade, arena.theme.mass_falloff)
			return
		for band in _bands_around(area, floor_rect):
			draw_rect(band, arena.void_color)
		var texture := arena.theme.tiled("void") if arena.theme != null else null
		if texture == null: return
		var size := texture.get_size()
		var start := area.position.snapped(size) - size + offset
		draw_texture_rect(texture, Rect2(start, area.end - start + size), true)
		_draw_falloff(area, arena.theme.void_near_shade, arena.theme.void_far_shade, arena.theme.void_falloff)

	## Top, bottom, left and right parts of `area` outside `hole`.
	static func _bands_around(area: Rect2, hole: Rect2) -> Array[Rect2]:
		var bands: Array[Rect2] = []
		var inner := area.intersection(hole)
		if inner.size.x <= 0.0 or inner.size.y <= 0.0:
			bands.append(area)
			return bands
		for band in [
			Rect2(area.position, Vector2(area.size.x, inner.position.y - area.position.y)),
			Rect2(Vector2(area.position.x, inner.end.y), Vector2(area.size.x, area.end.y - inner.end.y)),
			Rect2(Vector2(area.position.x, inner.position.y), Vector2(inner.position.x - area.position.x, inner.size.y)),
			Rect2(Vector2(inner.end.x, inner.position.y), Vector2(area.end.x - inner.end.x, inner.size.y)),
		]:
			if band.size.x > 0.0 and band.size.y > 0.0:
				bands.append(band)
		return bands

	## The surroundings sink into darkness away from the walls, so the arena reads
	## as a raised clearing and the mass gains depth.
	func _draw_falloff(area: Rect2, near_shade: float, far_shade: float, reach: float) -> void:
		var near := Color(0, 0, 0, near_shade)
		var far := Color(0, 0, 0, far_shade)
		var inner := Rect2(Vector2.ZERO, arena.arena_size)
		var outer := inner.grow(reach)
		var corners := [inner.position, Vector2(inner.end.x, inner.position.y), inner.end, Vector2(inner.position.x, inner.end.y)]
		var far_corners := [outer.position, Vector2(outer.end.x, outer.position.y), outer.end, Vector2(outer.position.x, outer.end.y)]
		for index in 4:
			var next := (index + 1) % 4
			draw_polygon(PackedVector2Array([corners[index], corners[next], far_corners[next], far_corners[index]]), PackedColorArray([near, near, far, far]))
		# Beyond the falloff band everything stays at the far shade.
		draw_rect(Rect2(area.position, Vector2(area.size.x, outer.position.y - area.position.y)), far)
		draw_rect(Rect2(Vector2(area.position.x, outer.end.y), Vector2(area.size.x, area.end.y - outer.end.y)), far)
		draw_rect(Rect2(Vector2(area.position.x, outer.position.y), Vector2(outer.position.x - area.position.x, outer.size.y)), far)
		draw_rect(Rect2(Vector2(outer.end.x, outer.position.y), Vector2(area.end.x - outer.end.x, outer.size.y)), far)


func set_story_chapter(chapter: StoryChapter) -> void:
	floor_texture = chapter.floor_texture if chapter != null else FLOOR
	wall_color = chapter.wall_color if chapter != null else WALL_COLOR
	void_color = chapter.void_color if chapter != null else VOID_COLOR
	trim_color = chapter.trim_color if chapter != null else WALL_TRIM_COLOR
	set_theme(ArenaThemeCatalog.for_chapter(chapter))


## Free run: the area changes every few waves. Same area keeps its layout.
func set_free_run_wave(wave_number: int) -> void:
	var next := ArenaThemeCatalog.for_wave(wave_number)
	if next != theme:
		set_theme(next)


func set_theme(value: ArenaTheme) -> void:
	theme = value
	_apply_camera_limits()
	_rebuild()
	_configure_particles()
	set_boss_mood(boss_mood, true)


## Bosswellen tönen den Boden leicht ein; Figuren bleiben unverändert.
func set_boss_mood(active: bool, instant: bool = false) -> void:
	boss_mood = active
	var target := theme.boss_tint if active and theme != null else Color.WHITE
	if _mood_tween != null: _mood_tween.kill()
	if instant or not is_inside_tree():
		modulate = target
		return
	_mood_tween = create_tween()
	_mood_tween.tween_property(self, "modulate", target, BOSS_MOOD_SECONDS)


## Keeps `camera` inside the arena like a closed room (updated on resize).
func bind_camera(camera: Camera2D) -> void:
	_camera = camera
	_apply_camera_limits()


func _apply_camera_limits() -> void:
	if not is_instance_valid(_camera): return
	var overscan := theme.camera_overscan if is_massive() else CAMERA_OVERSCAN
	_camera.limit_left = int(-overscan)
	_camera.limit_top = int(-overscan - CAMERA_TOP_RESERVE)
	_camera.limit_right = int(arena_size.x + overscan)
	_camera.limit_bottom = int(arena_size.y + overscan)


## Floor area that stays `margin` away from the outer arena edge.
func inner_rect(margin: float) -> Rect2:
	return Rect2(Vector2.ONE * margin, arena_size - Vector2.ONE * margin * 2.0 - Vector2(0.0, bottom_inset()))


func clamp_inside(at: Vector2, margin: float) -> Vector2:
	return at.clamp(Vector2.ONE * margin, arena_size - Vector2.ONE * margin - Vector2(0.0, bottom_inset()))


## The bottom edge of the painted mass stands in front of the floor, so bodies
## stop at its broken line instead of walking onto it. Top and side edges lie
## behind the action and may be overlapped.
func bottom_inset() -> float:
	return theme.edge_block if is_massive() else 0.0


## Keeps an enemy body of `radius` clear of the walls.
func clamp_enemy(at: Vector2, radius: float) -> Vector2:
	return clamp_inside(at, enemy_margin(radius))


func clamp_player(at: Vector2) -> Vector2:
	return clamp_inside(at, PLAYER_MARGIN)


static func enemy_margin(radius: float) -> float:
	return WALL_WIDTH + radius + ENEMY_WALL_GAP


## World-space rectangle currently shown by the camera of `node`'s viewport.
static func visible_world_rect(node: CanvasItem) -> Rect2:
	return node.get_canvas_transform().affine_inverse() * node.get_viewport_rect()


func _ready() -> void:
	_void_layer = VoidLayer.new()
	_void_layer.name = "Void"
	_void_layer.arena = self
	_void_layer.show_behind_parent = true
	add_child(_void_layer)
	_floor_layer = FloorLayer.new()
	_floor_layer.name = "Floor"
	_floor_layer.arena = self
	_floor_layer.show_behind_parent = true
	_floor_material = ShaderMaterial.new()
	_floor_material.shader = FLOOR_SHADER
	_floor_layer.material = _floor_material
	add_child(_floor_layer)
	_edge_shadow_layer = EdgeLayer.new()
	_edge_shadow_layer.name = "MassEdgeShadow"
	_edge_shadow_layer.arena = self
	_edge_shadow_layer.shadow = true
	add_child(_edge_shadow_layer)
	_edge_layer = EdgeLayer.new()
	_edge_layer.name = "MassEdges"
	_edge_layer.arena = self
	add_child(_edge_layer)
	_boundary_layer = Node2D.new()
	_boundary_layer.name = "Boundary"
	add_child(_boundary_layer)
	ambient = ArenaAmbient.new()
	ambient.name = "EdgeLife"
	ambient.arena = self
	add_child(ambient)
	_particles = CPUParticles2D.new()
	_particles.name = "Ambient"
	add_child(_particles)
	_resize()
	get_viewport().size_changed.connect(_resize)
	var session := get_node_or_null("/root/GameSession")
	if session != null and session.has_signal("graphics_changed"):
		session.graphics_changed.connect(func() -> void:
			_configure_particles()
			_sync_boundary()
			_apply_mass_life()
			ambient.set_animate(_ambient_motion_allowed()))
	_configure_particles()


func _resize() -> void:
	var viewport_size := get_viewport_rect().size
	var grown := arena_size.max(Vector2(maxf(SIZE.x, viewport_size.x + VIEWPORT_PADDING.x), maxf(SIZE.y, viewport_size.y + VIEWPORT_PADDING.y)))
	if grown != arena_size or decals.is_empty():
		arena_size = grown
		_apply_camera_limits()
		_rebuild()
		_configure_particles()
	else:
		_redraw()


func _redraw() -> void:
	queue_redraw()
	for layer: CanvasItem in [_void_layer, _floor_layer, _edge_shadow_layer, _edge_layer]:
		if layer != null: layer.queue_redraw()


## Deterministic layout for the current theme, size and seed.
func _rebuild() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([layout_seed, theme.id if theme != null else &"", arena_size])
	decals.clear()
	landmarks.clear()
	props.clear()
	details.clear()
	boundary.clear()
	if theme != null:
		_place_landmarks(rng)
		_place_decals(rng)
		_place_props(rng)
		_place_details(rng)
		_place_boundary(rng)
	_overlay = ImageTexture.create_from_image(_overlay_image(rng.randi()))
	_sync_boundary()
	if ambient != null: ambient.rebuild(_ambient_motion_allowed())
	_apply_mass_life()
	_redraw()


## The surrounding mass animates where it is painted (glow, glint, sparkle,
## rustling leaves). The floor stays still: its grey never matches a key.
func _apply_mass_life() -> void:
	var shader_material: ShaderMaterial = null
	if is_massive() and theme.has_mass_life() and _ambient_motion_allowed():
		shader_material = ShaderMaterial.new()
		shader_material.shader = MASS_LIFE_SHADER
		shader_material.set_shader_parameter("pulse_key", theme.life_pulse_key)
		shader_material.set_shader_parameter("pulse", theme.life_pulse)
		shader_material.set_shader_parameter("wobble", theme.life_wobble)
		shader_material.set_shader_parameter("shine_key", theme.life_shine_key)
		shader_material.set_shader_parameter("shine", theme.life_shine)
		shader_material.set_shader_parameter("sparkle_key", theme.life_sparkle_key)
		shader_material.set_shader_parameter("sparkle", theme.life_sparkle)
		shader_material.set_shader_parameter("sway_key", theme.life_sway_key)
		shader_material.set_shader_parameter("sway", theme.life_sway)
	# Only the mass gets the shader: running it over the floor and its overlays
	# halved the frame rate on integrated GPUs.
	if _edge_layer != null: _edge_layer.material = shader_material
	if _void_layer != null: _void_layer.material = shader_material


func has_boundary() -> bool:
	return theme != null and not theme.is_massive() and theme.texture("boundary") != null


func is_massive() -> bool:
	return theme != null and theme.is_massive()


func _place_details(rng: RandomNumberGenerator) -> void:
	var cells := ArenaTheme.DETAIL_GRID.x * ArenaTheme.DETAIL_GRID.y
	var area := inner_rect(WALL_WIDTH)
	for index in theme.detail_count:
		var at := Vector2(rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y))
		if rng.randf() < DETAIL_EDGE_SHARE:
			# Pull the detail into the band along its nearest wall, thinning out inwards.
			var into := pow(rng.randf(), 1.6) * DETAIL_EDGE_BAND
			var gaps := [at.x - area.position.x, area.end.x - at.x, at.y - area.position.y, area.end.y - at.y]
			match gaps.find(gaps.min()):
				0: at.x = area.position.x + into
				1: at.x = area.end.x - into
				2: at.y = area.position.y + into
				_: at.y = area.end.y - into
		details.append({"cell": rng.randi_range(0, cells - 1), "alpha": theme.detail_alpha,
			"at": at,
			"size": rng.randf_range(theme.detail_scale.x, theme.detail_scale.y), "angle": rng.randf_range(-0.5, 0.5)})


## Objects stand upright along all four walls, as in a slightly tilted top-down
## view: at the top they stand behind the edge, at the bottom they rise into
## the room from the front, at the sides they line up along the wall. Bodies are
## drawn back to front by their foot, so nearer objects overlap farther ones.
## A slow noise along each wall pushes clumps deep into the room in some places
## and lets them recede in others, which breaks the straight line a uniform row
## would draw. Floor details gather along the walls (see _place_details) instead
## of loose objects: those read as obstacles or loot.
func _place_boundary(rng: RandomNumberGenerator) -> void:
	var reach := theme.boundary_reach
	var noise := FastNoiseLite.new()
	noise.seed = rng.randi()
	noise.frequency = BOUNDARY_NOISE_FREQUENCY
	var runs := {}
	for row in theme.boundary_rows:
		var back := row == 1
		# Top and bottom walls.
		for bottom: bool in [false, true]:
			var count := ceili(arena_size.x / theme.boundary_spacing) + 2
			for index in count:
				var x := (float(index) - 0.5 + (0.5 if back else 0.0) + rng.randf_range(-0.3, 0.3)) * theme.boundary_spacing
				var depth := _boundary_depth(noise, x, 0.0 if not bottom else 1.0)
				var item_size := rng.randf_range(theme.boundary_size.x, theme.boundary_size.y) * lerpf(0.8, 1.25, depth) * (1.1 if back else 1.0)
				var push := item_size * depth * BOUNDARY_PUSH * (0.4 if back else 1.0)
				# Top: the foot rests inside the edge, the body rises out of the room.
				# Bottom: the foot sits outside so `reach` of the height rises into the room.
				var y := item_size * (0.06 - (0.22 if back else 0.0)) + push if not bottom else arena_size.y + item_size * (1.0 - reach + (0.2 if back else 0.0)) - push
				_add_boundary_item(rng, _run_cell(rng, runs, "h%d%d" % [int(bottom), row]), Vector2(x, y), item_size, row)
		# Side walls: the object's centre sits just outside, so part of its width enters the room.
		for right: bool in [false, true]:
			var count := ceili(arena_size.y / (theme.boundary_spacing * 0.7)) + 1
			for index in count:
				var y := (float(index) + (0.5 if back else 0.0) + rng.randf_range(-0.25, 0.25)) * theme.boundary_spacing * 0.7 + theme.boundary_size.y * 0.5
				var depth := _boundary_depth(noise, y, 2.0 if not right else 3.0)
				var item_size := rng.randf_range(theme.boundary_size.x, theme.boundary_size.y) * lerpf(0.8, 1.25, depth) * (1.1 if back else 1.0)
				var inset := item_size * (0.4 - reach + (0.25 if back else 0.0)) - item_size * depth * BOUNDARY_PUSH * (0.4 if back else 1.0)
				var foot := Vector2(arena_size.x + inset if right else -inset, y)
				_add_boundary_item(rng, _run_cell(rng, runs, "v%d%d" % [int(right), row]), foot, item_size, row)
	# Corner groups grow up and sideways from their foot; right corners are mirrored.
	var size := theme.boundary_corner_size
	for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var mirrored := corner.x > 0.5
		var x := arena_size.x + size * 0.22 if mirrored else -size * 0.22
		var y := size * 0.32 if corner.y < 0.5 else arena_size.y + size * (1.0 - reach * 1.1)
		boundary.append({"cell": rng.randi_range(0, 1), "at": Vector2(x, y), "size": size, "row": 2, "corner": true,
			"angle": 0.0, "flip": mirrored, "phase": rng.randf(),
			"period": rng.randf_range(theme.boundary_period.x, theme.boundary_period.y) * 1.4})


## 0 = the wall recedes here, 1 = a clump grows deep into the room.
func _boundary_depth(noise: FastNoiseLite, along: float, wall: float) -> float:
	return clampf(noise.get_noise_2d(along, wall * 9000.0) * 0.9 + 0.5, 0.0, 1.0)


## Motif for the next object along a wall: the current run continues until it is
## used up, then a new motif is drawn by `boundary_weights`.
func _run_cell(rng: RandomNumberGenerator, runs: Dictionary, wall: String) -> int:
	var run: Array = runs.get(wall, [0, 0])
	if int(run[1]) <= 0:
		var cells := ArenaTheme.BOUNDARY_GRID.x * ArenaTheme.BOUNDARY_GRID.y
		var weights := theme.boundary_weights if theme.boundary_weights.size() == cells else PackedFloat32Array()
		var next := rng.rand_weighted(weights) if not weights.is_empty() else rng.randi_range(0, cells - 1)
		run = [next, rng.randi_range(theme.boundary_run.x, theme.boundary_run.y)]
	run[1] = int(run[1]) - 1
	runs[wall] = run
	return int(run[0])


func _add_boundary_item(rng: RandomNumberGenerator, cell: int, foot: Vector2, size: float, row: int) -> void:
	boundary.append({"cell": cell, "at": foot, "size": size, "row": row,
		"angle": rng.randf_range(-0.06, 0.06), "flip": rng.randf() < 0.5,
		"period": rng.randf_range(theme.boundary_period.x, theme.boundary_period.y), "phase": rng.randf()})


## One body per boundary object, pivoted at its foot. Sway is an engine tween
## per sprite, so combat runs no script for it. Drawn back to front by foot.
func _sync_boundary() -> void:
	if _boundary_layer == null: return
	for child in _boundary_layer.get_children():
		_boundary_layer.remove_child(child)
		child.queue_free()
	_sway_materials.clear()
	if not has_boundary(): return
	var atlas := theme.texture("boundary")
	var corner_atlas := theme.texture("boundary_corner")
	var animate := _ambient_motion_allowed()
	var ordered := boundary.duplicate()
	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Vector2(a.at).y < Vector2(b.at).y)
	for item in ordered:
		var is_corner := bool(item.get("corner", false))
		if is_corner and corner_atlas == null: continue
		var source := corner_atlas if is_corner else atlas
		var grid := ArenaTheme.BOUNDARY_CORNER_GRID if is_corner else ArenaTheme.BOUNDARY_GRID
		var region := ArenaTheme.cell(source, grid, int(item.cell))
		var body := _boundary_body(source, region, is_corner, bool(item.flip))
		body.scale = Vector2.ONE * float(item.size) / region.size.y
		body.position = item.at
		body.rotation = float(item.angle)
		if int(item.row) == 1: body.modulate = Color(0.72, 0.72, 0.78)
		_boundary_layer.add_child(body)
		body.material = _sway_material(_flex(item, is_corner) if animate else 0.0)


## Soft contact shadows under every boundary object; together they replace the
## straight inner shadow, which drew exactly the line the objects should hide.
func _draw_boundary_shadows() -> void:
	if _shadow == null:
		var gradient := Gradient.new()
		gradient.set_color(0, SHADOW_COLOR)
		gradient.set_color(1, Color(SHADOW_COLOR, 0.0))
		var texture := GradientTexture2D.new()
		texture.gradient = gradient
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(0.5, 0.5)
		texture.fill_to = Vector2(1.0, 0.5)
		texture.width = 64
		texture.height = 64
		_shadow = texture
	for item in boundary:
		var size := float(item.size)
		var extent := Vector2(size * 0.95, size * 0.42) if not item.get("corner", false) else Vector2(size, size * 0.6)
		draw_texture_rect(_shadow, Rect2(Vector2(item.at) - Vector2(extent.x / 2.0, extent.y * 0.55), extent), false)


## A textured strip pivoted at its foot, with a knee at SWAY_KNEE of its
## height: the lower part stays put (pots, cushions), only the top bends.
func _boundary_body(atlas: Texture2D, region: Rect2, is_corner: bool, flip: bool) -> Polygon2D:
	var size := region.size
	var left := -size.x / 2.0
	if is_corner: left = -size.x if flip else 0.0
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	for height: float in [0.0, SWAY_KNEE, 1.0]:
		for side: float in [0.0, 1.0]:
			points.append(Vector2(left + side * size.x, -height * size.y))
			var u: float = (1.0 - side) if flip else side
			uvs.append(region.position + Vector2(u * size.x, (1.0 - height) * size.y))
	var body := Polygon2D.new()
	body.texture = atlas
	body.polygon = points
	body.uv = uvs
	body.polygons = [PackedInt32Array([0, 1, 3, 2]), PackedInt32Array([2, 3, 5, 4])]
	return body


## Rigid objects (stones, candles) stay still; flexible ones bend at the top.
func _flex(item: Dictionary, is_corner: bool) -> float:
	var values := theme.boundary_corner_flex if is_corner else theme.boundary_flex
	var cell := int(item.cell)
	return clampf(values[cell], 0.0, 1.0) if cell < values.size() else 1.0


## One shared material per flexibility step, so bodies stay batched. Rigid
## objects get one too: it carries the muted scenery colour.
func _sway_material(flex: float) -> ShaderMaterial:
	var step := roundi(flex * 4.0)
	if not _sway_materials.has(step):
		var shader_material := ShaderMaterial.new()
		shader_material.shader = SWAY_SHADER
		shader_material.set_shader_parameter("amount", theme.boundary_sway * step / 4.0)
		shader_material.set_shader_parameter("knee", SWAY_KNEE)
		shader_material.set_shader_parameter("desaturate", theme.boundary_desaturate)
		shader_material.set_shader_parameter("tint", theme.boundary_tint)
		shader_material.set_shader_parameter("height", BOUNDARY_CELL_HEIGHT)
		shader_material.set_shader_parameter("speed", TAU / ((theme.boundary_period.x + theme.boundary_period.y) * 0.5))
		_sway_materials[step] = shader_material
	return _sway_materials[step]


func _ambient_motion_allowed() -> bool:
	var session := get_node_or_null("/root/GameSession")
	if session == null: return true
	var economy: bool = session.has_method("economy_graphics") and session.economy_graphics()
	return not economy and not bool(session.get("reduced_ui_motion"))


func _place_decals(rng: RandomNumberGenerator) -> void:
	var cells := ArenaTheme.DECAL_GRID.x * ArenaTheme.DECAL_GRID.y
	var weights := theme.decal_weights if theme.decal_weights.size() == cells else PackedFloat32Array()
	var area := inner_rect(WALL_WIDTH + 12.0)
	var center := arena_size / 2.0
	for index in theme.decal_count:
		var at := Vector2(rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y))
		var reach := ((at - center).abs() / (center - Vector2.ONE * WALL_WIDTH)).length() / sqrt(2.0)
		decals.append({"cell": rng.rand_weighted(weights) if not weights.is_empty() else rng.randi_range(0, cells - 1),
			"at": at, "size": rng.randf_range(theme.decal_scale.x, theme.decal_scale.y),
			"angle": rng.randf_range(-PI, PI), "alpha": lerpf(theme.decal_center_alpha, 1.0, clampf(reach, 0.0, 1.0))})


func _place_landmarks(rng: RandomNumberGenerator) -> void:
	var cells := ArenaTheme.LANDMARK_GRID.x * ArenaTheme.LANDMARK_GRID.y
	var order := range(cells)
	_shuffle(order, rng)
	var area := inner_rect(WALL_WIDTH + theme.landmark_scale.y * 0.5)
	var center := arena_size / 2.0
	for index in mini(theme.landmark_count, cells):
		var size := rng.randf_range(theme.landmark_scale.x, theme.landmark_scale.y)
		# Rejection sampling keeps landmarks apart and out of the spawn point.
		for attempt in 24:
			var at := Vector2(rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y))
			var clear := at.distance_to(center) >= LANDMARK_CENTER_CLEARANCE
			for other in landmarks:
				clear = clear and at.distance_to(other.at) >= (size + float(other.size)) * 0.6
			if clear:
				landmarks.append({"cell": order[index], "at": at, "size": size, "angle": rng.randf_range(-0.35, 0.35)})
				break


## Props stand outside the walls, spread along the whole perimeter.
func _place_props(rng: RandomNumberGenerator) -> void:
	var cells := ArenaTheme.PROP_GRID.x * ArenaTheme.PROP_GRID.y
	var perimeter := (arena_size.x + arena_size.y) * 2.0
	for index in theme.prop_count:
		var size := rng.randf_range(theme.prop_scale.x, theme.prop_scale.y)
		var along := (float(index) + rng.randf_range(0.15, 0.85)) / float(theme.prop_count) * perimeter
		var out := WALL_WIDTH - theme.border_depth * 0.35 - size * rng.randf_range(0.30, 0.55)
		var at: Vector2
		if along < arena_size.x: at = Vector2(along, out)
		elif along < arena_size.x + arena_size.y: at = Vector2(arena_size.x - out, along - arena_size.x)
		elif along < arena_size.x * 2.0 + arena_size.y: at = Vector2(arena_size.x * 2.0 + arena_size.y - along, arena_size.y - out)
		else: at = Vector2(out, perimeter - along)
		props.append({"cell": index % cells if index < cells else rng.randi_range(0, cells - 1), "at": at, "size": size, "angle": rng.randf_range(-0.4, 0.4)})


static func _shuffle(values: Array, rng: RandomNumberGenerator) -> void:
	for index in range(values.size() - 1, 0, -1):
		var swap := rng.randi_range(0, index)
		var held: Variant = values[index]
		values[index] = values[swap]
		values[swap] = held


## Variation and light over the floor as one premultiplied image. Two blended
## layers collapse into one, so the floor shader draws them in its own pass.
func _overlay_image(noise_seed: int) -> Image:
	var size := Vector2i((arena_size / OVERLAY_CELL).ceil()).max(Vector2i.ONE)
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var variation := _variation_image(noise_seed)
	if variation != null:
		variation.resize(size.x, size.y, Image.INTERPOLATE_BILINEAR)
	_light_gradient = _make_light_gradient()
	for y in size.y:
		for x in size.x:
			var under := variation.get_pixel(x, y) if variation != null else Color(0, 0, 0, 0)
			var light := _light_at((Vector2(x, y) + Vector2.ONE * 0.5) / Vector2(size))
			var alpha := 1.0 - (1.0 - under.a) * (1.0 - light.a)
			var color := Color(under.r, under.g, under.b) * under.a * (1.0 - light.a) + Color(light.r, light.g, light.b) * light.a
			image.set_pixel(x, y, Color(color.r, color.g, color.b, alpha))
	return image


## Large-scale light/dark variation against visible tiling, one texel per cell.
func _variation_image(noise_seed: int) -> Image:
	var strength := theme.variation if theme != null else 0.0
	if strength <= 0.0: return null
	var noise := FastNoiseLite.new()
	noise.seed = noise_seed
	noise.frequency = 0.09
	var cells := Vector2i((arena_size / VARIATION_CELL).ceil())
	var image := Image.create(cells.x, cells.y, false, Image.FORMAT_RGBA8)
	for y in cells.y:
		for x in cells.x:
			var value := noise.get_noise_2d(x, y)
			image.set_pixel(x, y, Color(1, 1, 1, value * strength) if value > 0.0 else Color(0, 0, 0, -value * strength * 1.2))
	return image


## Warm light in the room, darkening towards the walls.
func _make_light_gradient() -> Gradient:
	if theme == null: return null
	var gradient := Gradient.new()
	gradient.set_color(0, theme.light_color)
	gradient.set_color(1, Color(0, 0, 0, theme.vignette))
	gradient.add_point(0.45, Color(theme.light_color, theme.light_color.a * 0.4))
	return gradient


## Light colour (straight alpha) at `uv` across the floor (0..1 per axis).
func _light_at(uv: Vector2) -> Color:
	if _light_gradient == null: return Color(0, 0, 0, 0)
	return _light_gradient.sample(clampf(uv.distance_to(theme.light_center) / LIGHT_REACH, 0.0, 1.0))


## The light as a multiplier for a piece drawn over it (details, landmarks).
## The light blends towards its colour, which a multiplier can only match for
## one colour: the piece's mean colour, so its pixels land where they did when
## the light was a layer on top.
func _light_tint(at: Vector2, mean: Color) -> Color:
	var light := _light_at(at / arena_size)
	var tint := Color(1, 1, 1)
	for channel in 3:
		tint[channel] = 1.0 - light.a + light[channel] * light.a / maxf(mean[channel], 0.05)
	return tint


## Alpha-weighted mean colour of each cell of `atlas`, computed once per atlas.
func _cell_means(atlas: Texture2D, grid: Vector2i) -> Array[Color]:
	if _cell_mean_cache.has(atlas):
		return _cell_mean_cache[atlas]
	var means: Array[Color] = []
	var image := atlas.get_image()
	if image != null and image.is_compressed():
		image.decompress()
	for cell in grid.x * grid.y:
		var mean := Color(1, 1, 1)
		if image != null:
			var piece := image.get_region(Rect2i(ArenaTheme.cell(atlas, grid, cell)))
			piece.resize(16, 16, Image.INTERPOLATE_BILINEAR)
			var sum := Color(0, 0, 0, 0)
			for y in 16:
				for x in 16:
					var pixel := piece.get_pixel(x, y)
					sum += Color(pixel.r * pixel.a, pixel.g * pixel.a, pixel.b * pixel.a, pixel.a)
			if sum.a > 0.0:
				mean = Color(sum.r / sum.a, sum.g / sum.a, sum.b / sum.a)
		means.append(mean)
	_cell_mean_cache[atlas] = means
	return means


func _configure_particles() -> void:
	if _particles == null: return
	var texture := theme.particle_texture() if theme != null else null
	_particles.emitting = false
	if texture == null or theme.particle_amount <= 0 or not _ambient_motion_allowed():
		_particles.visible = false
		return
	_particles.visible = true
	_particles.texture = texture
	_particles.amount = theme.particle_amount
	_particles.lifetime = 9.0
	_particles.preprocess = 9.0
	_particles.position = arena_size / 2.0
	_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_particles.emission_rect_extents = arena_size / 2.0 - Vector2.ONE * WALL_WIDTH
	_particles.direction = Vector2(0.3, -1.0)
	_particles.spread = 50.0
	_particles.gravity = Vector2.ZERO
	_particles.initial_velocity_min = 4.0
	_particles.initial_velocity_max = 14.0
	_particles.scale_amount_min = 0.12
	_particles.scale_amount_max = 0.3
	var ramp := Gradient.new()
	ramp.set_color(0, Color(theme.particle_color, 0.0))
	ramp.set_color(1, Color(theme.particle_color, 0.0))
	ramp.add_point(0.3, theme.particle_color)
	ramp.add_point(0.7, theme.particle_color)
	_particles.color_ramp = ramp
	_particles.emitting = true


func _draw() -> void:
	# The floor with variation and light is its own layer (FloorLayer). Pieces
	# on it carry the light as a tint instead of a full-screen layer on top.
	_draw_atlas_items(theme.texture("details") if theme != null else null, ArenaTheme.DETAIL_GRID, details, theme.detail_tint if theme != null else Color.WHITE, true)
	if is_massive():
		# One painted terrain: no landmarks, decals or loose objects.
		# The edges follow in their own layers (EdgeLayer).
		return
	_draw_atlas_items(theme.texture("landmarks") if theme != null else null, ArenaTheme.LANDMARK_GRID, landmarks, Color.WHITE, true)
	_draw_atlas_items(theme.texture("decals") if theme != null else null, ArenaTheme.DECAL_GRID, decals, Color.WHITE, true)
	if has_boundary():
		_draw_boundary_shadows()
		return
	if not _draw_border():
		_draw_legacy_walls()
	_draw_atlas_items(theme.texture("props") if theme != null else null, ArenaTheme.PROP_GRID, props)


## The broken edge of the surrounding mass. Strips tile along each wall; the
## bottom and right walls use mirrored copies. The opaque part covers the wall
## band, the irregular line with its dark rim reaches `edge_reach` into the room.
func _draw_mass_edge_shadow(canvas: CanvasItem) -> void:
	if theme.edge_shadow > 0.0:
		_draw_mass_edge_pass(canvas, Color(0, 0, 0, theme.edge_shadow), theme.edge_shadow_offset)


## One pass over all edge strips and corners. The shadow pass is dark and
## pushed into the room, so only the part beyond the silhouette stays visible.
func _draw_mass_edge_pass(canvas: CanvasItem, tint: Color, shift: float) -> void:
	var depth := theme.edge_depth
	var inner_line := WALL_WIDTH + depth * theme.edge_reach + shift
	var pad := depth
	var vertical := theme.texture("edge_v")
	var horizontal := theme.texture("edge_h")
	# Own art for the bottom and right walls when present; otherwise mirrored copies.
	var bottom := theme.texture("edge_b")
	var right := theme.texture("edge_r")
	# Side strips start and end inside the opaque part of the horizontal strips,
	# so their ends never show as a seam.
	var side_start := inner_line - depth * 0.5
	var length_y := arena_size.y - side_start * 2.0
	var length_x := arena_size.x + pad * 2.0
	# Side strips end under the horizontal ones, which are drawn on top.
	_draw_strip(canvas, vertical, Vector2(inner_line - depth, side_start), Vector2.ONE, length_y, true, false, tint)
	if right != null:
		_draw_strip(canvas, right, Vector2(arena_size.x - inner_line, side_start), Vector2.ONE, length_y, true, true, tint)
	else:
		_draw_strip(canvas, vertical, Vector2(arena_size.x - inner_line + depth, side_start), Vector2(-1.0, 1.0), length_y, true, false, tint)
	_draw_strip(canvas, horizontal, Vector2(-pad, inner_line - depth), Vector2.ONE, length_x, false, false, tint)
	if bottom != null:
		_draw_strip(canvas, bottom, Vector2(-pad, arena_size.y - inner_line), Vector2.ONE, length_x, false, true, tint)
	else:
		_draw_strip(canvas, horizontal, Vector2(-pad, arena_size.y - inner_line + depth), Vector2(1.0, -1.0), length_x, false, false, tint)
	_draw_mass_corners(canvas, inner_line, depth, tint)
	canvas.draw_set_transform(Vector2.ZERO)


## Inner corners of the floor, painted as one piece: the mass in the upper left,
## the broken edge curving around the corner. Bottom corners use their own art
## when present so nothing hangs upside down.
func _draw_mass_corners(canvas: CanvasItem, inner_line: float, depth: float, tint: Color) -> void:
	var top := theme.texture("edge_corner")
	if top == null: return
	var bottom := theme.texture("edge_corner_b")
	var size := Vector2.ONE * depth * EDGE_CORNER_SCALE
	var near := inner_line - size.x
	var far_x := arena_size.x - inner_line + size.x
	var far_y := arena_size.y - inner_line + size.y
	for corner in [[Vector2(near, near), Vector2.ONE, top], [Vector2(far_x, near), Vector2(-1, 1), top]]:
		canvas.draw_set_transform(corner[0], 0.0, corner[1])
		_draw_faded_piece(canvas, corner[2], size, false, tint)
	if bottom != null:
		# Painted as the lower-left corner: floor up and to the right, mass below left.
		for corner in [[Vector2(near, arena_size.y - inner_line), Vector2.ONE], [Vector2(far_x, arena_size.y - inner_line), Vector2(-1, 1)]]:
			canvas.draw_set_transform(corner[0], 0.0, corner[1])
			_draw_faded_piece(canvas, bottom, size, true, tint)
	else:
		for corner in [[Vector2(near, far_y), Vector2(1, -1)], [Vector2(far_x, far_y), Vector2(-1, -1)]]:
			canvas.draw_set_transform(corner[0], 0.0, corner[1])
			_draw_faded_piece(canvas, top, size, false, tint)


## A corner piece whose two outer sides fade into the mass behind it. For the
## top-left piece these are the top and left sides; `bottom_piece` means the
## lower-left piece, whose outer sides are the bottom and left ones.
func _draw_faded_piece(canvas: CanvasItem, texture: Texture2D, size: Vector2, bottom_piece: bool, tint: Color = Color.WHITE) -> void:
	var stops := [0.0, EDGE_FADE / EDGE_CORNER_SCALE, 1.0]
	for row in 2:
		for column in 2:
			var points := PackedVector2Array()
			var uvs := PackedVector2Array()
			var colors := PackedColorArray()
			for corner: Vector2i in [Vector2i(column, row), Vector2i(column + 1, row), Vector2i(column + 1, row + 1), Vector2i(column, row + 1)]:
				var u: float = stops[corner.x]
				var v: float = stops[corner.y] if not bottom_piece else 1.0 - float(stops[2 - corner.y])
				points.append(Vector2(u, v) * size)
				uvs.append(Vector2(u, v))
				var outer := corner.x == 0 or (corner.y == 0 if not bottom_piece else corner.y == 2)
				colors.append(Color(tint, 0.0) if outer else tint)
			canvas.draw_polygon(points, colors, uvs, texture)


## Repeats an edge strip along the wall only. Repeating it across the wall too
## would bleed its opaque side into the transparent end as a thin line. The
## outer side fades out, so the strip melts into the mass behind it instead of
## showing a seam. `reversed`: the mass side is at the far end of the image
## (dedicated bottom and right strips).
func _draw_strip(canvas: CanvasItem, texture: Texture2D, origin: Vector2, mirror: Vector2, length: float, vertical: bool, reversed: bool = false, tint: Color = Color.WHITE) -> void:
	var depth := theme.edge_depth
	var image_depth := float(texture.get_width() if vertical else texture.get_height())
	var segment := float(texture.get_height() if vertical else texture.get_width()) * depth / image_depth
	var solid := tint
	var clear := Color(tint, 0.0)
	# Cross-axis stops: outer edge (transparent), end of the fade, inner end.
	var stops := [0.0, EDGE_FADE, 1.0]
	var alphas := [clear, solid, solid]
	if reversed:
		stops = [0.0, 1.0 - EDGE_FADE, 1.0]
		alphas = [solid, solid, clear]
	canvas.draw_set_transform(origin, 0.0, mirror)
	var at := 0.0
	while at < length:
		for band in 2:
			var a: float = stops[band]
			var b: float = stops[band + 1]
			var points := PackedVector2Array()
			var uvs := PackedVector2Array()
			for corner: Vector2 in [Vector2(0, a), Vector2(1, a), Vector2(1, b), Vector2(0, b)]:
				var along := at + corner.x * segment
				var across := corner.y * depth
				points.append(Vector2(across, along) if vertical else Vector2(along, across))
				uvs.append(Vector2(corner.y, corner.x) if vertical else Vector2(corner.x, corner.y))
			canvas.draw_polygon(points, PackedColorArray([alphas[band], alphas[band], alphas[band + 1], alphas[band + 1]]), uvs, texture)
		at += segment


## Draws the floor onto `canvas` (FloorLayer) and points its shader at the part
## of the floor UV the overlay covers.
func _draw_floor(canvas: CanvasItem) -> void:
	var floor_rect := Rect2(Vector2.ZERO, arena_size)
	var tile := theme.tiled("floor") if theme != null else null
	_floor_material.set_shader_parameter("overlay", _overlay)
	if tile == null:
		var texture_size := floor_texture.get_size()
		var cover_scale := maxf(arena_size.x / texture_size.x, arena_size.y / texture_size.y)
		var source := Rect2((texture_size - arena_size / cover_scale) / 2.0, arena_size / cover_scale)
		_floor_material.set_shader_parameter("overlay_origin", source.position / texture_size)
		_floor_material.set_shader_parameter("overlay_span", source.size / texture_size)
		canvas.draw_texture_rect_region(floor_texture, floor_rect, source)
		return
	var factor := tile.get_width() / theme.floor_world_size
	# A tiled rect runs its UV from 0 to (drawn size / texture size).
	_floor_material.set_shader_parameter("overlay_origin", Vector2.ZERO)
	_floor_material.set_shader_parameter("overlay_span", arena_size * factor / tile.get_size())
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE / factor)
	canvas.draw_texture_rect(tile, Rect2(Vector2.ZERO, arena_size * factor), true)
	canvas.draw_set_transform(Vector2.ZERO)


func _draw_atlas_items(atlas: Texture2D, grid: Vector2i, items: Array[Dictionary], tint: Color = Color.WHITE, lit: bool = false) -> void:
	if atlas == null: return
	var means: Array[Color] = []
	if lit:
		means = _cell_means(atlas, grid)
	for item in items:
		var source := ArenaTheme.cell(atlas, grid, int(item.cell))
		var size := float(item.size)
		var color := Color(tint, tint.a * float(item.get("alpha", 1.0)))
		if lit:
			color *= _light_tint(item.at, Color(tint, 1.0) * means[int(item.cell)])
		draw_set_transform(item.at, float(item.angle))
		draw_texture_rect_region(atlas, Rect2(-Vector2.ONE * size / 2.0, Vector2.ONE * size), source, color)
	draw_set_transform(Vector2.ZERO)


## Painted border along all four walls; false when the theme has no border art.
func _draw_border() -> bool:
	var edge := theme.tiled("border_edge") if theme != null else null
	var corner := theme.texture("border_corner") if theme != null else null
	if edge == null or corner == null: return false
	var depth := theme.border_depth
	var inner := inner_rect(WALL_WIDTH)
	_draw_inner_shadow(inner)
	var edge_scale := depth / edge.get_height()
	# (inner corner, rotation, length) per side; the edge image grows outward ("up").
	var sides := [
		[inner.position, 0.0, inner.size.x],
		[Vector2(inner.end.x, inner.position.y), PI / 2.0, inner.size.y],
		[inner.end, PI, inner.size.x],
		[Vector2(inner.position.x, inner.end.y), -PI / 2.0, inner.size.y],
	]
	for side in sides:
		draw_set_transform(side[0], side[1], Vector2.ONE * edge_scale)
		draw_texture_rect(edge, Rect2(0.0, -edge.get_height(), float(side[2]) / edge_scale, edge.get_height()), true)
	var corner_scale := depth / corner.get_height()
	for side in sides:
		draw_set_transform(side[0], side[1], Vector2.ONE * corner_scale)
		draw_texture(corner, -corner.get_size())
	draw_set_transform(Vector2.ZERO)
	return true


## Soft shadow the painted border casts onto the floor, on all four sides.
func _draw_inner_shadow(inner: Rect2) -> void:
	var shade := Color(0, 0, 0, 0.32)
	var clear := Color(0, 0, 0, 0)
	var colors := PackedColorArray([shade, shade, clear, clear])
	var a := inner.position
	var b := Vector2(inner.end.x, inner.position.y)
	var c := inner.end
	var d := Vector2(inner.position.x, inner.end.y)
	var s := INNER_SHADOW
	draw_polygon(PackedVector2Array([a, b, b + Vector2(-s, s), a + Vector2(s, s)]), colors)
	draw_polygon(PackedVector2Array([b, c, c + Vector2(-s, -s), b + Vector2(-s, s)]), colors)
	draw_polygon(PackedVector2Array([c, d, d + Vector2(s, -s), c + Vector2(-s, -s)]), colors)
	draw_polygon(PackedVector2Array([d, a, a + Vector2(s, s), d + Vector2(s, -s)]), colors)


func _draw_legacy_walls() -> void:
	var width := arena_size.x
	var height := arena_size.y
	draw_rect(Rect2(0.0, 0.0, width, WALL_WIDTH), wall_color)
	draw_rect(Rect2(0.0, height - WALL_WIDTH, width, WALL_WIDTH), wall_color)
	draw_rect(Rect2(0.0, WALL_WIDTH, WALL_WIDTH, height - WALL_WIDTH * 2.0), wall_color)
	draw_rect(Rect2(width - WALL_WIDTH, WALL_WIDTH, WALL_WIDTH, height - WALL_WIDTH * 2.0), wall_color)
	draw_rect(Rect2(Vector2.ZERO, arena_size), WALL_EDGE_COLOR, false, 4.0)
	draw_rect(Rect2(Vector2.ONE * WALL_WIDTH, arena_size - Vector2.ONE * WALL_WIDTH * 2.0), trim_color, false, 3.0)
	for x in range(112, int(width), 112):
		draw_line(Vector2(x, 4.0), Vector2(x, WALL_WIDTH - 5.0), WALL_EDGE_COLOR, 2.0)
		draw_line(Vector2(x, height - WALL_WIDTH + 5.0), Vector2(x, height - 4.0), WALL_EDGE_COLOR, 2.0)
	for y in range(112, int(height), 112):
		draw_line(Vector2(4.0, y), Vector2(WALL_WIDTH - 5.0, y), WALL_EDGE_COLOR, 2.0)
		draw_line(Vector2(width - WALL_WIDTH + 5.0, y), Vector2(width - 4.0, y), WALL_EDGE_COLOR, 2.0)
