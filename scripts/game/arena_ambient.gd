class_name ArenaAmbient
extends Node2D
## Rare moments on the painted mass around the arena (docs/ARENA_THEMES.md,
## art: docs/tasks/CODEX_ARENA_AMBIENT.md): now and then a feather, leaf,
## steam puff or bubble drifts over the visible mass and fades out. The mass
## itself comes alive in arena_mass_life.gdshader. Moments never reach the
## playable floor.

const FLOOR_MARGIN := 40.0

var arena: DentiArena
var _moments: Array[Dictionary] = []
var _next_moment := 0.0
var _animate := true
var _rng := RandomNumberGenerator.new()


## Opaque mass starts this far from the outer arena edge (60 % of each edge
## strip is solid, see docs/tasks/CODEX_ARENA_MASSIVE_REST.md).
static func solid_line(theme: ArenaTheme) -> float:
	return DentiArena.WALL_WIDTH + theme.edge_depth * (theme.edge_reach - 0.4)


## The area moments must never touch.
func floor_rect() -> Rect2:
	var solid := solid_line(arena.theme)
	return Rect2(Vector2.ONE * solid, arena.arena_size - Vector2.ONE * solid * 2.0)


func rebuild(animate: bool) -> void:
	_animate = animate
	_clear_moments()
	if not active(): return
	_rng.seed = hash([arena.layout_seed, arena.theme.id, arena.arena_size, &"ambient"])
	_next_moment = _rng.randf_range(arena.theme.ambient_moment_interval.x, arena.theme.ambient_moment_interval.y) * 0.5


func active() -> bool:
	var theme := arena.theme
	return theme != null and arena.is_massive() and not theme.ambient_moments.is_empty() and theme.texture("ambient") != null


func set_animate(value: bool) -> void:
	_animate = value
	if not value: _clear_moments()


func _process(delta: float) -> void:
	if not _animate or not active(): return
	_update_moments(delta)


func _update_moments(delta: float) -> void:
	_next_moment -= delta
	if _next_moment <= 0.0:
		var interval := arena.theme.ambient_moment_interval
		_next_moment = _rng.randf_range(interval.x, interval.y)
		spawn_moment(DentiArena.visible_world_rect(self))
	for moment in _moments.duplicate():
		moment.age += delta
		var sprite: Sprite2D = moment.sprite
		var data: ArenaMoment = moment.data
		var progress: float = moment.age / maxf(data.duration, 0.1)
		if progress >= 1.0:
			_drop(sprite)
			_moments.erase(moment)
			continue
		sprite.position = _moment_position(moment, progress)
		sprite.modulate.a = sin(PI * progress)
		if data.motion == ArenaMoment.Motion.DRIFT:
			sprite.rotation = sin(progress * TAU * 1.5) * 0.4
		else:
			sprite.scale = Vector2(moment.base_scale) * (0.7 + 0.5 * progress)


## Starts a moment on a part of the mass inside `view`. Returns false when
## the view shows no mass or the theme has no moments.
func spawn_moment(view: Rect2) -> bool:
	if not active(): return false
	var theme := arena.theme
	var data := theme.ambient_moments[_rng.randi_range(0, theme.ambient_moments.size() - 1)]
	var start := _moment_start(view, data)
	if start == Vector2.INF: return false
	var atlas := theme.texture("ambient")
	var sprite := Sprite2D.new()
	sprite.texture = atlas
	sprite.region_enabled = true
	sprite.region_rect = ArenaTheme.cell(atlas, ArenaTheme.AMBIENT_GRID, data.cell)
	sprite.scale = Vector2.ONE * data.size / sprite.region_rect.size.y
	sprite.flip_h = _rng.randf() < 0.5
	sprite.position = start
	sprite.modulate.a = 0.0
	add_child(sprite)
	_moments.append({"sprite": sprite, "data": data, "start": start, "age": 0.0,
		"base_scale": sprite.scale, "direction": -1.0 if _rng.randf() < 0.5 else 1.0})
	return true


## A spot on the visible mass with room for the whole path, or Vector2.INF.
func _moment_start(view: Rect2, data: ArenaMoment) -> Vector2:
	var keep_out := floor_rect().grow(FLOOR_MARGIN)
	var shown := Rect2(Vector2.ZERO, arena.arena_size).grow(arena.theme.camera_overscan)
	for attempt in 12:
		var at := Vector2(_rng.randf_range(view.position.x, view.end.x), _rng.randf_range(view.position.y, view.end.y))
		var path := Rect2(at, Vector2.ZERO)
		if data.motion == ArenaMoment.Motion.RISE:
			path = path.expand(at + Vector2(0.0, -data.travel))
		else:
			path = path.grow_individual(data.travel, 0.0, data.travel, data.travel * 0.2)
		if not path.intersects(keep_out) and shown.encloses(path):
			return at
	return Vector2.INF


func _moment_position(moment: Dictionary, progress: float) -> Vector2:
	var data: ArenaMoment = moment.data
	var start: Vector2 = moment.start
	if data.motion == ArenaMoment.Motion.RISE:
		return start + Vector2(sin(progress * TAU) * 6.0, -data.travel * progress)
	return start + Vector2(float(moment.direction) * data.travel * progress, sin(progress * TAU * 1.5) * 8.0 + data.travel * 0.2 * progress)


func moment_count() -> int:
	return _moments.size()


func _clear_moments() -> void:
	for moment in _moments: _drop(moment.sprite)
	_moments.clear()


func _drop(sprite: Sprite2D) -> void:
	remove_child(sprite)
	sprite.queue_free()
