class_name AcidCollector
extends BossMinion
## Schlacko lobs fixed, warned acid globules. Its owner advances every hazard.

enum State { ARRIVAL, FOLLOW, WARNING, FLIGHT, RECOVERY }
var profile: AcidCollectorData
var state := State.ARRIVAL
var remaining := 1.2
var origin := Vector2.ZERO
var destination := Vector2.ZERO
var throw_index := 0
var warning_duration := 0.0
var flight_duration := 0.0
var pools: Array[Dictionary] = []

func _ready() -> void:
	remaining = profile.arrival_seconds
	warning_duration = profile.warning_seconds
	flight_duration = profile.flight_seconds
	budget = enemy.max_health * profile.burst_fraction
	z_index = 1
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	enemy.died.connect(func(_enemy: Enemy, _amount: float) -> void: pools.clear(); queue_redraw())

func suspended() -> bool:
	var boss_owner := enemy.boss_objective_owner
	return not is_instance_valid(boss_owner) or boss_owner.health <= 0 or boss_owner.acid_king_encounter.companion_suspended()

func targetable() -> bool:
	return not suspended()

func pause_attack() -> void:
	state = State.FOLLOW
	remaining = profile.resume_seconds
	throw_index = 0
	pools.clear()
	queue_redraw()

func _bounded(at: Vector2) -> Vector2:
	return bounded_to(at, enemy.boss_objective_owner.acid_king_encounter._visible_bounds())

func advance(delta: float) -> void:
	if enemy.health <= 0 or enemy.is_queued_for_deletion(): return
	if suspended(): return
	budget = minf(budget + enemy.max_health * delta / profile.minimum_lifetime, enemy.max_health * profile.burst_fraction)
	var left := maxf(delta, 0)
	var spent := 0.0
	while left > 0.000001 and enemy.health > 0:
		var step := minf(left, maxf(remaining, 0))
		_tick_pools(step, spent)
		if state == State.FOLLOW:
			var away := enemy.target.global_position.direction_to(enemy.global_position)
			if away.is_zero_approx(): away = Vector2.RIGHT
			enemy.global_position = enemy.global_position.move_toward(_bounded(enemy.target.global_position + away * profile.preferred_distance), enemy._movement_speed() * step)
		remaining = maxf(remaining - step, 0)
		left -= step
		spent += step
		if remaining <= 0.000001: _next(spent)
	queue_redraw()

func _next(seconds: float) -> void:
	match state:
		State.ARRIVAL, State.RECOVERY:
			state = State.FOLLOW
			remaining = profile.follow_seconds
		State.FOLLOW:
			if _stomp_blocks_corner(): remaining = profile.followup_pause_seconds
			else: _warn_throw(seconds)
		State.WARNING:
			state = State.FLIGHT
			remaining = flight_duration
		State.FLIGHT:
			if HazardGeometry.swept_capsule(enemy.target, destination, destination, profile.impact_radius, seconds, seconds): enemy.target.take_hit(enemy.attack_damage * profile.impact_damage_factor, [], &"elite_acid_collector")
			while pools.size() >= profile.max_pools: pools.pop_front()
			pools.append({"at": destination, "life": profile.pool_seconds, "cooldown": profile.pool_tick_seconds})
			enemy.attack_performed.emit(&"boss_pulse")
			if throw_index + 1 < profile.throws_per_burst and not _near_corner(destination):
				throw_index += 1
				state = State.FOLLOW
				remaining = profile.followup_pause_seconds
			else:
				throw_index = 0
				state = State.RECOVERY
				remaining = profile.recovery_seconds

func _stomp_blocks_corner() -> bool:
	var king := enemy.boss_objective_owner.acid_king_encounter
	return king.state in [AcidKingEncounter.State.WARN_STOMP, AcidKingEncounter.State.STOMP, AcidKingEncounter.State.CHASE_STOMP] and _near_corner(enemy.target.global_position)

func _near_corner(at: Vector2) -> bool:
	var bounds := enemy.target.arena.inner_rect(DentiArena.PLAYER_MARGIN)
	var margins := (at - bounds.position).min(bounds.end - at)
	return maxf(margins.x, margins.y) < profile.corner_clearance

func _warn_throw(seconds: float) -> void:
	var player := enemy.target
	var at := HazardGeometry.player_at(player, seconds)
	var corner := _near_corner(at)
	var base_warning := profile.followup_warning_seconds if throw_index > 0 else profile.warning_seconds
	if corner: base_warning = maxf(base_warning, profile.corner_warning_seconds)
	var escape_distance := profile.impact_radius + HazardGeometry.PLAYER_RADIUS + 12.0
	# Preserve time to leave the full circle even for a slow build that stands in its center.
	flight_duration = profile.flight_seconds
	warning_duration = maxf(base_warning, escape_distance / player.stats.move_speed - flight_duration)
	var lead_limit := minf(profile.lead_distance, profile.impact_radius) if corner else profile.lead_distance
	var lead := (player.velocity * (warning_duration + flight_duration)).limit_length(lead_limit)
	var view := DentiArena.visible_world_rect(enemy).grow(-22.0)
	destination = player.arena.clamp_player((at + lead).clamp(view.position, view.end))
	origin = enemy.global_position
	state = State.WARNING
	remaining = warning_duration
	enemy.attack_performed.emit(&"boss_warning")

func _tick_pools(delta: float, first: float) -> void:
	for pool in pools:
		var left := minf(delta, pool.life)
		var spent := first
		while left > 0.000001:
			var step := minf(left, pool.cooldown if pool.cooldown > 0.000001 else profile.pool_tick_seconds)
			if pool.cooldown <= 0.000001 and HazardGeometry.swept_capsule(enemy.target, pool.at, pool.at, profile.impact_radius, spent, spent + step):
				enemy.target.take_hit(enemy.attack_damage * profile.pool_damage_factor, [], &"elite_acid_collector")
				pool.cooldown = profile.pool_tick_seconds
			pool.cooldown = maxf(pool.cooldown - step, 0)
			pool.life = maxf(pool.life - step, 0)
			left -= step
			spent += step
	pools = pools.filter(func(pool: Dictionary) -> bool: return pool.life > 0.000001)

func save_data() -> Dictionary:
	var saved_pools: Array = []
	for pool in pools: saved_pools.append({"position": SnapshotValues.vector_data(pool.at), "life": pool.life, "cooldown": pool.cooldown})
	return {"state": int(state), "remaining": remaining, "budget": budget, "origin": SnapshotValues.vector_data(origin), "destination": SnapshotValues.vector_data(destination), "pools": saved_pools, "throw_index": throw_index, "warning_duration": warning_duration, "flight_duration": flight_duration}

func restore(saved: Dictionary) -> void:
	state = clampi(int(saved.get("state", 0)), 0, State.RECOVERY) as State
	remaining = clampf(float(saved.get("remaining", profile.arrival_seconds)), 0, 4)
	throw_index = clampi(int(saved.get("throw_index", 0)), 0, profile.throws_per_burst - 1)
	# Loaded legacy throws still land at the old announced time and position.
	var legacy_warning := 0.9 if profile.throws_per_burst > 1 else 1.0
	warning_duration = clampf(float(saved.get("warning_duration", legacy_warning)), 0.01, 4.0)
	flight_duration = clampf(float(saved.get("flight_duration", 0.6)), 0.01, 4.0)
	budget = clampf(float(saved.get("budget", 0)), 0, enemy.max_health * profile.burst_fraction)
	origin = SnapshotValues.read_vector(saved.get("origin", [0, 0]))
	destination = SnapshotValues.read_vector(saved.get("destination", [0, 0]))
	pools.clear()
	for raw: Dictionary in saved.get("pools", []):
		if pools.size() >= profile.max_pools: break
		pools.append({"at": SnapshotValues.read_vector(raw.position), "life": clampf(float(raw.life), 0, profile.pool_seconds), "cooldown": clampf(float(raw.cooldown), 0, profile.pool_tick_seconds)})
	queue_redraw()

static func valid(saved: Variant) -> bool:
	if not saved is Dictionary or not saved.get("pools", []) is Array: return false
	for key in ["state", "remaining", "budget", "throw_index", "warning_duration", "flight_duration"]:
		if saved.has(key) and not SnapshotValues.is_number(saved[key]): return false
	for key in ["origin", "destination"]:
		if saved.has(key) and not SnapshotValues.is_vector(saved[key]): return false
	for pool in saved.get("pools", []):
		if not pool is Dictionary or not SnapshotValues.is_vector(pool.get("position")): return false
		for key in ["life", "cooldown"]:
			if not SnapshotValues.is_number(pool.get(key)): return false
	return true

func _draw() -> void:
	if enemy.health <= 0: return
	var base := global_transform.affine_inverse()
	if suspended():
		return
	for pool in pools:
		WarningEffects.circle(self, pool.at, profile.impact_radius, 1, Color(0.65, 0.9, 0.16, clampf(pool.life / 0.6, 0, 1)), base, WarningEffects.BATCH.Phase.ACTIVE)
		AcidKingVisuals._art(self, 8, pool.at, profile.impact_radius * 1.5, Color(1, 1, 1, 0.5 * clampf(pool.life / 0.6, 0, 1)), base)
	if state in [State.WARNING, State.FLIGHT]:
		var progress: float = 1 - (remaining + (flight_duration if state == State.WARNING else 0.0)) / (warning_duration + flight_duration)
		WarningEffects.circle(self, destination, profile.impact_radius, progress, Color("efba48"), base)
		if state == State.FLIGHT:
			var t := 1 - remaining / flight_duration
			AcidKingVisuals._art(self, 8, origin.lerp(destination, t) - Vector2(0, sin(t * PI) * 70), 48, Color.WHITE, base)
	elif state == State.ARRIVAL:
		WarningEffects.circle(self, enemy.global_position, 58, 1 - remaining / profile.arrival_seconds, Color("b7ed38"), base)
