class_name BossBodyStrike
extends Node2D
## A telegraphed body attack between a boss's signature patterns. The owning
## encounter pauses its own clock while a strike is busy, and recharges it with
## each signature attack, so body strikes and patterns alternate.

signal strike_announced

const SAVE_VERSION := 1
var enemy: Enemy
var options: Array[BossBodyStrikeData] = []
var choice := -1
var elapsed := 0.0
var origin := Vector2.ZERO
var direction := Vector2.DOWN
var end := Vector2.ZERO
var hit := false
var charged := true
var strikes := 0
## Current warning length; chain follow-ups use a shorter one.
var warning := 0.0
var chain_index := 0
var chain_total := 1
var finisher_start := -1
var sweep_half_angle_degrees := 0.0

func busy() -> bool:
	return choice >= 0

func shape() -> BossBodyStrikeData:
	return _strike_at(chain_index)

func _primary() -> BossBodyStrikeData:
	return options[choice] if choice >= 0 and choice < options.size() else null

func _strike_at(index: int) -> BossBodyStrikeData:
	var primary := _primary()
	if primary != null and finisher_start >= 0 and index >= finisher_start:
		return primary.finisher
	return primary

func duration() -> float:
	var data := shape()
	return data.total_seconds(warning, chain_index + 1 < chain_total) if data != null else 0.0

func recharge() -> void:
	charged = true

func cancel() -> void:
	choice = -1
	elapsed = 0.0
	hit = false
	chain_index = 0
	chain_total = 1
	finisher_start = -1
	sweep_half_angle_degrees = 0.0
	queue_redraw()

## Starts the first in-range option, optionally restricted to one kind.
func try_start(seconds_in_frame: float = -1, kind: int = -1) -> bool:
	if not charged or busy() or enemy == null or enemy.target == null: return false
	var at := HazardGeometry.player_at(enemy.target, seconds_in_frame) if seconds_in_frame >= 0 else enemy.target.global_position
	var distance := enemy.global_position.distance_to(at)
	for index in options.size():
		var option := options[index]
		if kind >= 0 and option.kind != kind: continue
		if distance <= option.trigger_distance:
			_start(index, at)
			return true
	return false

func _start(index: int, at: Vector2) -> void:
	choice = index
	charged = false
	chain_index = 0
	var primary := _primary()
	chain_total = primary.chain_count(enemy.boss_phase)
	finisher_start = -1
	if primary.finisher != null:
		finisher_start = chain_total
		chain_total += primary.finisher.chain_count(enemy.boss_phase)
	_aim(at, primary.warning_seconds)

func _aim(at: Vector2, warning_seconds: float) -> void:
	elapsed = 0.0
	hit = false
	warning = warning_seconds
	strikes += 1
	origin = enemy.global_position
	direction = origin.direction_to(at)
	if direction.is_zero_approx(): direction = Vector2.DOWN
	end = origin
	var data := shape()
	sweep_half_angle_degrees = 0.0
	if data.kind == BossBodyStrikeData.Kind.LUNGE:
		# The warned endpoint is locked; the lunge never tracks afterward.
		var length := minf(data.reach, origin.distance_to(at) + data.overshoot)
		end = enemy.target.arena.clamp_enemy(origin + direction * length, enemy.data.radius)
		if not origin.is_equal_approx(end): direction = origin.direction_to(end)
	elif data.kind == BossBodyStrikeData.Kind.SLAM:
		if chain_index > maxi(finisher_start, 0):
			at += (enemy.target.velocity * data.slam_followup_lead_seconds).limit_length(data.slam_followup_lead_distance)
		end = enemy.target.arena.clamp_player(origin.move_toward(at, data.reach))
	else:
		sweep_half_angle_degrees = data.half_angle_degrees
		if data.edge_half_angle_degrees > 0 and data.edge_margin > 0:
			sweep_half_angle_degrees = lerpf(data.edge_half_angle_degrees, data.half_angle_degrees, smoothstep(0.0, data.edge_margin, _wall_distance(at)))
	strike_announced.emit()
	enemy.attack_performed.emit(&"boss_warning")
	queue_redraw()

func hit_radius() -> float:
	var data := shape()
	return enemy.data.radius * (data.body_scale if data != null else 1.0)

func lunge_position(at_elapsed: float) -> Vector2:
	var data := shape()
	if data == null or data.kind != BossBodyStrikeData.Kind.LUNGE: return enemy.global_position
	return origin.lerp(end, clampf((at_elapsed - warning) / maxf(data.strike_seconds, 0.000001), 0, 1))

func advance(delta: float, first: float = 0.0) -> void:
	var data := shape()
	if data == null: return
	var before := elapsed
	var limit := duration()
	elapsed = minf(elapsed + maxf(delta, 0), limit)
	var start := warning
	var stop := start + data.strike_seconds
	if before < start and elapsed >= start:
		enemy.attack_performed.emit(&"boss_pulse" if data.kind == BossBodyStrikeData.Kind.SLAM else &"boss_charge")
	var a := maxf(before, start)
	var b := minf(elapsed, stop)
	if a < b:
		var t0 := first + a - before
		var t1 := first + b - before
		if data.kind == BossBodyStrikeData.Kind.LUNGE:
			var from := lunge_position(a)
			var to := lunge_position(b)
			enemy.global_position = to
			if not hit and HazardGeometry.moving_circle(enemy.target, from, to, hit_radius(), t0, t1): _hit(data)
		elif data.kind == BossBodyStrikeData.Kind.SLAM:
			if not hit and HazardGeometry.swept_capsule(enemy.target, end, end, hit_radius(), t0, t1): _hit(data)
		elif not hit and HazardGeometry.swept_sector(enemy.target, origin, direction, data.reach, deg_to_rad(sweep_half_angle_degrees), t0, t1):
			_hit(data)
	if busy() and elapsed >= limit - 0.000001: _chain_or_end(first + elapsed - before)
	queue_redraw()

func _chain_or_end(seconds_in_frame: float) -> void:
	if chain_index + 1 < chain_total:
		var at := HazardGeometry.player_at(enemy.target, seconds_in_frame)
		var next := _strike_at(chain_index + 1)
		if _can_follow(next, at):
			chain_index += 1
			var windup := next.warning_seconds if chain_index == finisher_start else next.followup_warning_seconds
			_aim(at, windup)
			return
		# If Denti escapes the follow-up, this strike still gets the final recovery.
		chain_total = chain_index + 1
		if elapsed < duration() - 0.000001: return
	choice = -1
	chain_index = 0
	chain_total = 1
	finisher_start = -1

func _can_follow(data: BossBodyStrikeData, at: Vector2) -> bool:
	var distance := enemy.global_position.distance_to(at)
	return distance <= data.trigger_distance and (distance >= data.edge_min_followup_distance or _wall_distance(at) >= data.edge_margin)

func _wall_distance(at: Vector2) -> float:
	var bounds := enemy.target.arena.inner_rect(DentiArena.PLAYER_MARGIN)
	var margins := (at - bounds.position).min(bounds.end - at)
	return minf(margins.x, margins.y)

func _hit(data: BossBodyStrikeData) -> void:
	hit = true
	enemy.target.take_hit(enemy.attack_damage * data.damage_factor, enemy.inflicted_statuses, data.source)

func _draw() -> void:
	var data := shape()
	if data == null or enemy == null or enemy.dying: return
	var base := global_transform.affine_inverse()
	var warned := elapsed < warning
	var progress := clampf(elapsed / maxf(warning, 0.000001), 0, 1)
	if data.kind == BossBodyStrikeData.Kind.LUNGE:
		if warned:
			var path := end - origin
			WarningEffects.charge(self, Vector2.ZERO, path, hit_radius(), path.length(), data.warning_color, progress, base * Transform2D(0, origin))
		return
	var striking := not warned and elapsed <= warning + data.strike_seconds
	if data.kind == BossBodyStrikeData.Kind.SLAM:
		if warned or striking:
			WarningEffects.circle(self, end, hit_radius(), progress, data.warning_color, base, WarningEffects.BATCH.Phase.ACTIVE if striking else WarningEffects.BATCH.Phase.WARNING)
		if striking:
			var impact_age := elapsed - warning
			var alpha := 1.0 - clampf(impact_age / maxf(data.strike_seconds, 0.001), 0.0, 1.0)
			draw_set_transform_matrix(base)
			AttackEffects.flash(self, end, hit_radius(), Color(1.0, 0.68, 0.34, alpha * 0.65), impact_age)
		return
	if warned or striking:
		WarningEffects.sector(self, origin, direction, data.reach, deg_to_rad(sweep_half_angle_degrees), progress, not warned, striking, base, data.warning_color)

func save_data() -> Dictionary:
	return {"version": SAVE_VERSION, "choice": choice, "elapsed": elapsed, "warning": warning, "chain_index": chain_index, "chain_total": chain_total, "finisher_start": finisher_start, "sweep_half_angle": sweep_half_angle_degrees, "hit": hit, "charged": charged, "strikes": strikes, "origin": SnapshotValues.vector_data(origin), "direction": SnapshotValues.vector_data(direction), "end": SnapshotValues.vector_data(end)}

static func valid(saved: Variant) -> bool:
	if not saved is Dictionary: return false
	for key in ["version", "choice", "elapsed", "strikes", "warning", "chain_index", "chain_total", "finisher_start", "sweep_half_angle"]:
		if saved.has(key) and not SnapshotValues.is_number(saved[key]): return false
	for key in ["hit", "charged"]:
		if saved.has(key) and not saved[key] is bool: return false
	for key in ["origin", "direction", "end"]:
		if saved.has(key) and not SnapshotValues.is_vector(saved[key]): return false
	return true

func restore(saved: Dictionary) -> void:
	cancel()
	charged = true
	if int(saved.get("version", 0)) != SAVE_VERSION: return
	choice = clampi(int(saved.get("choice", -1)), -1, options.size() - 1)
	charged = bool(saved.get("charged", true))
	strikes = maxi(int(saved.get("strikes", 0)), 0)
	hit = bool(saved.get("hit", false))
	sweep_half_angle_degrees = clampf(float(saved.get("sweep_half_angle", 0)), 0.0, 180.0)
	origin = SnapshotValues.read_vector(saved.get("origin", [0, 0]))
	direction = SnapshotValues.read_vector(saved.get("direction", [0, 1]))
	end = SnapshotValues.read_vector(saved.get("end", [0, 0]))
	var primary := _primary()
	if primary == null: return
	var maximum := primary.chain_count(2)
	var saved_finisher := int(saved.get("finisher_start", -1))
	if primary.finisher != null:
		if saved_finisher > 0:
			finisher_start = mini(saved_finisher, maximum)
			maximum = finisher_start + primary.finisher.chain_count(2)
		else:
			# A saved shove-only chain can finish its original third shove.
			maximum = maxi(maximum, 3)
	chain_total = clampi(int(saved.get("chain_total", 1)), 1, maximum)
	chain_index = clampi(int(saved.get("chain_index", 0)), 0, chain_total - 1)
	var data := shape()
	if data.kind == BossBodyStrikeData.Kind.SWEEP and sweep_half_angle_degrees <= 0.0:
		sweep_half_angle_degrees = data.half_angle_degrees
	warning = clampf(float(saved.get("warning", data.warning_seconds)), 0, maxf(data.warning_seconds, data.followup_warning_seconds))
	elapsed = clampf(float(saved.get("elapsed", 0)), 0, duration())
	queue_redraw()
