class_name CrownCourtEncounter
extends BossFight
## One clock owns guard turns, fixed judgments, portal releases and pulse cadence.
# Append new states; existing save-state numbers keep their meaning.
enum State { POSITION, TURN, EDICT_WARN, EDICT_HIT, PORTAL_WARN, PORTAL_FLIGHT, NERVE_WARN, NERVE_RELEASE, OPEN, RECOVERY, REPOSITION, NEEDLE_TURN }
enum Attack { EDICT, PORTAL, NERVE }
const SAVE_VERSION := 3
var profile: CrownCourtData
var rig: EmperorCourtRig
var shots: BossPaintedVolley
var lances: BossPaintedVolley
var needles: BossPaintedVolley
var retinue: ImperialRetinue
var body_strike: BossBodyStrike
var needle_rays: Array[Vector2] = []
var portal_salvo_index := 0
var portal_salvo_total := 1
var needle_salvo_index := 0
var needle_salvo_total := 1
var needle_aim_angle := 0.0
var transition_needle_burst := false
var portal_wake := {}
var _last_target_velocity := Vector2.ZERO
var _target_turn_speed := 0.0
var _target_turn_step := 0.0
var _target_turn_interval := 0.0
var _since_target_turn := INF
var state := State.POSITION
var attack_kind := Attack.EDICT
var remaining := 0.65
var elapsed := 0.0
var cycle := 0
var step_index := 0
var facing := Vector2.DOWN
var turn_from := 0.0
var turn_to := 0.0
var origin := Vector2.ZERO
var edict_angle := 0.0
var edict_needle_angle := 0.0
var portal_a := Vector2.ZERO
var portal_b := Vector2.ZERO
var verdict_hit := false
var combo := false
# An old verdict warning must not gain an unannounced portal when restored.
var portal_combo := false
var portal_followup := false
var legacy_sequence := false
var guard_remaining := 0.0
var guard_delay := 0.0
var warnings := 0
var verdicts_fired := 0
var portals_fired := 0
var pulses_fired := 0
var movement := 0.0
var floor_damage := 0.0
var active: bool:
	get: return state not in [State.POSITION, State.TURN, State.OPEN, State.RECOVERY]
var exposed: bool:
	get: return retinue != null and retinue.state == ImperialRetinue.State.OPEN or state in [State.NERVE_WARN, State.NERVE_RELEASE, State.NEEDLE_TURN, State.OPEN]

func _ready() -> void:
	add_to_group("crown_court_encounters")
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	z_index = -2
	remaining = profile.position_seconds
	enemy.sprite.texture = null
	rig = EmperorCourtRig.new()
	rig.scale = Vector2.ONE / enemy.sprite_base_scale.x
	rig.position = Vector2(0, 50) / enemy.sprite_base_scale.x
	enemy.sprite.add_child(rig)
	shots = _batch(profile.shots)
	lances = _batch(profile.lance)
	needles = _batch(profile.needles)
	if profile.retinue_profile != null:
		retinue = ImperialRetinue.new()
		retinue.encounter = self
		retinue.profile = profile.retinue_profile
		add_child(retinue)
	if not profile.body_strikes.is_empty():
		body_strike = BossBodyStrike.new()
		body_strike.enemy = enemy
		body_strike.options = profile.body_strikes
		add_child(body_strike)
	sync_visual()

func _batch(data: BossProjectileData) -> BossPaintedVolley:
	var batch := BossPaintedVolley.new()
	batch.enemy = enemy
	batch.profile = data
	batch.texture = EmperorCourtArt.texture(7)
	batch.orient_to_velocity = true
	add_child(batch)
	return batch

func damage_factor(incoming: Vector2, directional: bool = true) -> float:
	if retinue != null and retinue.state == ImperialRetinue.State.OPEN: return retinue.profile.opening_damage_factor / maxf(1 - enemy.damage_reduction, 0.01)
	if exposed: return profile.open_damage_factor
	if not directional: return 1.0
	var toward := -incoming.normalized() if not incoming.is_zero_approx() else enemy.global_position.direction_to(enemy.target.global_position)
	return profile.guard_damage_factor if facing.dot(toward) >= cos(deg_to_rad(profile.guard_half_angle)) else 1.0

func blocks_contact() -> bool:
	return retinue != null and retinue.busy()

func blocks_damage() -> bool:
	return retinue != null and retinue.blocks_damage()

func opening_open() -> bool:
	return retinue != null and retinue.state == ImperialRetinue.State.OPEN

func modify_damage(applied: float, incoming: Vector2, proc_id: StringName, _opening: bool) -> float:
	applied *= damage_factor(incoming, proc_id.is_empty())
	if retinue != null: applied = minf(applied, retinue.damage_limit())
	return applied

func spend_opening(counted: float, _proc_id: StringName) -> void:
	retinue.opening_left = maxf(retinue.opening_left - counted, 0)

func live_minions() -> Array[Enemy]:
	return retinue.live_minions() if retinue != null else ([] as Array[Enemy])

func cancel(clear_retinue: bool = true, keep_needle_burst: bool = false) -> void:
	if retinue != null and clear_retinue: retinue.cancel()
	if body_strike != null: body_strike.cancel()
	transition_needle_burst = keep_needle_burst
	if not keep_needle_burst:
		state = State.POSITION
		remaining = profile.position_seconds
		needle_salvo_index = 0
		needle_salvo_total = 1
		needle_aim_angle = 0.0
		_clear_target_turn()
		_last_target_velocity = Vector2.ZERO
		if needles != null: needles.clear()
		needle_rays.clear()
	combo = false
	portal_combo = false
	portal_followup = false
	portal_salvo_index = 0
	portal_salvo_total = 1
	portal_wake.clear()
	legacy_sequence = false
	guard_remaining = 0.0
	guard_delay = 0.0
	verdict_hit = false
	if shots != null: shots.clear()
	if lances != null: lances.clear()
	sync_visual()
	queue_redraw()

func aiming_needles() -> bool:
	return state == State.NEEDLE_TURN or state == State.NERVE_WARN and not needle_rays.is_empty() or state == State.NERVE_RELEASE and (needle_salvo_total > 1 or transition_needle_burst)

func prepare_transition() -> bool:
	if profile.retinue_needle_salvos <= 0:
		cancel()
		return false
	var airborne := needles.entries.filter(func(entry: Dictionary) -> bool: return entry.source == &"imperial_needle")
	var keep_needle_burst := aiming_needles()
	var last_aim := needle_aim_angle
	cancel(true, keep_needle_burst)
	needles.entries.assign(airborne)
	if not airborne.is_empty(): needle_aim_angle = last_aim
	return keep_needle_burst

func begin_health_phase() -> void:
	prepare_transition()
	# Keep the court's judgment sequence reachable even when damage ends a phase quickly.
	cycle = ceili(float(cycle) / 3.0) * 3
	if body_strike != null: body_strike.charged = false

func begin(forced: int = -1, seconds: float = -1) -> void:
	legacy_sequence = false
	portal_followup = false
	attack_kind = clampi(forced, 0, 2) as Attack if forced >= 0 else posmod(cycle, 3) as Attack
	cycle += 1
	if body_strike != null: body_strike.recharge()
	step_index = 0
	origin = enemy.global_position
	combo = false
	portal_combo = false
	if attack_kind == Attack.EDICT: _edict(seconds)
	elif attack_kind == Attack.PORTAL: _portal(seconds)
	else: _nerve(seconds)

func _warn() -> void:
	warnings += 1
	enemy.attack_performed.emit(&"boss_warning")

func _edict(seconds: float = -1) -> void:
	if not _court_in_range(seconds):
		_reposition(Attack.EDICT)
		return
	state = State.EDICT_WARN
	portal_combo = legacy_sequence and enemy.boss_phase >= profile.combo_phase and step_index >= profile.verdicts(enemy.boss_phase) - 1
	remaining = edict_warning_duration()
	_lock_verdict(seconds)
	if portal_combo: _lock_portal(seconds)
	_warn()

func _lock_verdict(seconds: float = -1) -> void:
	origin = enemy.global_position
	var at := HazardGeometry.player_at(enemy.target, seconds) if seconds >= 0 else enemy.target.global_position
	var floor_target := at
	if not legacy_sequence:
		floor_target += (enemy.target.velocity * profile.verdict_lead_seconds).limit_length(profile.verdict_lead_distance)
	var direction := origin.direction_to(floor_target)
	# Both directions are fixed at warning time, with separate lead for floor and darts.
	edict_angle = (facing if direction.is_zero_approx() else direction).angle()
	edict_needle_angle = edict_angle
	if state == State.EDICT_WARN and not legacy_sequence:
		edict_needle_angle = _dart_direction(at, edict_warning_duration()).angle()
	verdict_hit = false

func _portal(seconds: float = -1, followup: bool = false) -> void:
	portal_followup = followup
	portal_salvo_index = 0
	portal_salvo_total = 1 if legacy_sequence else profile.projectile_salvos(cycle, enemy.boss_phase, 1 if followup else 0)
	_warn_portal(seconds)

func _warn_portal(seconds: float) -> void:
	state = State.PORTAL_WARN
	remaining = portal_warning_duration()
	_lock_portal(seconds)
	_warn()

func portal_warning_duration() -> float:
	return profile.projectile_followup_warning_seconds if portal_salvo_index > 0 else profile.portal_warning_seconds

func _lock_portal(seconds: float = -1) -> void:
	CrownPortalPattern.plan(self, seconds)

func _nerve(seconds: float = -1) -> void:
	if _needs_court(Attack.NERVE, step_index) and not _court_in_range(seconds):
		_reposition(Attack.NERVE)
		return
	state = State.NERVE_WARN
	origin = enemy.global_position
	remaining = profile.nerve_warning_seconds
	# New fights combine the ring with dodgeable flying needles. The old
	# immediate floor sector plus a dense ring could seal slow corner exits.
	combo = legacy_sequence and enemy.boss_phase >= 2 and step_index == 0
	needle_rays.clear()
	needle_salvo_index = 0
	needle_salvo_total = 1
	if not legacy_sequence and not combo and step_index % 2 == 0:
		_lock_needles(seconds, profile.needle_warning_seconds)
		if step_index == 0: needle_salvo_total = profile.needle_salvos(cycle, enemy.boss_phase)
	if enemy.boss_phase >= 2 and step_index == 0:
		_lock_verdict(seconds)
	remaining = nerve_warning_duration()
	_warn()

func _lock_needles(seconds: float, warning_seconds: float) -> void:
	origin = enemy.global_position
	var at := HazardGeometry.player_at(enemy.target, seconds) if seconds >= 0 else enemy.target.global_position
	var direction := _dart_direction(at, warning_seconds)
	needle_aim_angle = direction.angle()
	needle_rays = EnemyProjectilePatterns.fan_directions(direction, profile.needle_count(), profile.needle_spacing)

func _turn_for_needles(delta: float, seconds: float) -> void:
	var at := HazardGeometry.player_at(enemy.target, seconds)
	var flight := enemy.global_position.distance_to(at) / profile.needles.speed
	var target := project_target(at, profile.needle_followup_warning_seconds + flight, profile.needle_lead_distance)
	var direction := enemy.global_position.direction_to(target)
	if not direction.is_zero_approx():
		needle_aim_angle = rotate_toward(needle_aim_angle, direction.angle(), TAU * delta / profile.needle_turn_seconds)

func _dart_direction(at: Vector2, warning_seconds: float) -> Vector2:
	var earliest := 0.0
	var latest := profile.needles.lifetime
	# Find the first flight time at which a dart can reach the projected path.
	for iteration in 9:
		var flight := (earliest + latest) * 0.5
		var point := project_target(at, warning_seconds + flight, profile.needle_lead_distance)
		if origin.distance_to(point) > profile.needles.speed * flight: earliest = flight
		else: latest = flight
	var direction := origin.direction_to(project_target(at, warning_seconds + latest, profile.needle_lead_distance))
	return facing if direction.is_zero_approx() else direction

func _clear_target_turn() -> void:
	_target_turn_speed = 0.0
	_target_turn_step = 0.0
	_target_turn_interval = 0.0
	_since_target_turn = INF

func _record_target_turn(delta: float) -> void:
	var velocity := enemy.target.velocity
	var turned := _last_target_velocity.angle_to(velocity)
	if delta <= 0.0 or delta > 0.1 or velocity.length_squared() < 3600.0 or _last_target_velocity.length_squared() < 3600.0 or absf(turned) > 1.2:
		_clear_target_turn()
	else:
		_since_target_turn += delta
		if absf(turned) >= 0.35:
			# Consecutive keyboard direction changes give both a turn and its cadence.
			var repeated := absf(turned - _target_turn_step) < 0.16 and _since_target_turn >= 0.16 and _since_target_turn <= 1.1
			_target_turn_interval = _since_target_turn if repeated else 0.0
			_target_turn_step = turned
			_since_target_turn = 0.0
			_target_turn_speed = 0.0
		else:
			if absf(turned) > 0.004:
				_target_turn_step = 0.0
				_target_turn_interval = 0.0
				_since_target_turn = INF
			var weight := 1.0 - exp(-delta / 0.17)
			_target_turn_speed = clampf(lerpf(_target_turn_speed, turned / delta, weight), -2.6, 2.6)
	_last_target_velocity = velocity

func _has_stepped_turn() -> bool:
	return _target_turn_interval > 0.0 and _since_target_turn <= _target_turn_interval + 0.10

func target_turn_speed() -> float:
	var velocity := enemy.target.velocity
	if velocity.length_squared() < 3600.0 or absf(_last_target_velocity.angle_to(velocity)) > 0.3: return 0.0
	if _has_stepped_turn(): return _target_turn_step / _target_turn_interval
	return _target_turn_speed if absf(_target_turn_speed) >= 0.2 else 0.0

func project_target(at: Vector2, seconds: float, max_lead: float) -> Vector2:
	var velocity := enemy.target.velocity
	var turn := target_turn_speed()
	var offset := velocity * seconds
	if turn != 0.0:
		if _has_stepped_turn():
			offset = _project_stepped_turn(velocity, seconds)
		else:
			var angle := clampf(turn * seconds, -PI * 1.25, PI * 1.25)
			offset = (velocity * sin(angle) + velocity.rotated(PI * 0.5) * (1.0 - cos(angle))) / turn
	return enemy.target.arena.clamp_player(at + offset.limit_length(max_lead))

func _project_stepped_turn(velocity: Vector2, seconds: float) -> Vector2:
	var offset := Vector2.ZERO
	var remaining := seconds
	var time_to_turn := maxf(_target_turn_interval - _since_target_turn, 0.0)
	for segment in 6:
		var step := minf(remaining, time_to_turn)
		offset += velocity * step
		remaining -= step
		if remaining <= 0.0: break
		velocity = velocity.rotated(_target_turn_step)
		time_to_turn = _target_turn_interval
	return offset

func advance(delta: float) -> void:
	if enemy.dying or enemy.health <= 0 or enemy.target == null: return
	_record_target_turn(delta)
	if retinue != null and retinue.advance(delta):
		elapsed += delta
		sync_visual()
		queue_redraw()
		return
	if enemy.boss_phase_timer > 0 or transition_needle_burst:
		advance_transition_needles(delta, 0.0)
		if profile.retinue_needle_salvos > 0:
			elapsed += delta
			sync_visual()
			queue_redraw()
		return
	var left := maxf(delta, 0)
	var spent := 0.0
	while left > 0.000001:
		var striking := body_strike != null and body_strike.busy()
		var time_left := body_strike.duration() - body_strike.elapsed if striking else remaining
		var step := minf(left, maxf(time_left, 0))
		_tick_guard(step)
		shots.advance(step, spent)
		_advance_portal(step, spent)
		needles.advance(step, spent)
		if striking:
			# Keep projectiles alive and switch attacks at each actual combo boundary.
			body_strike.advance(step, spent)
			elapsed += step
			spent += step
			left -= step
			if enemy.dying or enemy.boss_phase_timer > 0: break
			if not body_strike.busy(): _try_next_attack(spent)
			continue
		if state == State.EDICT_HIT or state == State.NERVE_RELEASE and combo: _hit_verdict(step, spent)
		if state == State.POSITION: _move(step)
		elif state == State.PORTAL_FLIGHT: _move(step, profile.portal_drift_factor)
		elif state == State.REPOSITION: _move(step, profile.reposition_move_factor)
		elif state == State.NEEDLE_TURN: _turn_for_needles(step, spent + step)
		elif state == State.OPEN:
			var before := profile.open_seconds - remaining
			var walking := maxf(before + step - maxf(before, profile.recovery_settle_seconds), 0)
			_move(walking, profile.recovery_move_factor)
		elif state == State.RECOVERY: _move(step, profile.recovery_move_factor)
		remaining = maxf(remaining - step, 0)
		elapsed += step
		left -= step
		spent += step
		if state == State.TURN:
			facing = Vector2.from_angle(lerp_angle(turn_from, turn_to, smoothstep(0, 1, 1 - remaining / profile.turn_seconds)))
		if remaining <= 0.000001: _next(spent)
	sync_visual()
	queue_redraw()

func start_late_retinue_needles() -> void:
	var count := profile.retinue_needle_salvos
	if transition_needle_burst:
		# Count the release already underway as the opener. Keep any locked follow-up aim.
		needle_salvo_index = 0 if state == State.NERVE_RELEASE else mini(needle_salvo_index, 1)
		needle_salvo_total = count
	elif not needles.entries.is_empty() and count > 1:
		# A summon just after recoil should still read as the next turn in the series.
		transition_needle_burst = true
		attack_kind = Attack.NERVE
		state = State.NEEDLE_TURN
		needle_salvo_index = 1
		needle_salvo_total = count
		remaining = profile.needle_turn_seconds
	else:
		begin_retinue_needles(-1.0, count)

func begin_retinue_needles(seconds: float, count: int) -> void:
	if count <= 0 or transition_needle_burst: return
	transition_needle_burst = true
	attack_kind = Attack.NERVE
	state = State.NERVE_WARN
	needle_salvo_index = 0
	needle_salvo_total = count
	remaining = profile.needle_warning_seconds
	_lock_needles(seconds, remaining)
	_warn()

func advance_transition_needles(delta: float, first: float) -> void:
	if profile.retinue_needle_salvos <= 0: return
	var left := delta
	while left > 0.000001:
		var step := minf(left, remaining) if transition_needle_burst else left
		needles.advance(step, first)
		if not transition_needle_burst: return
		first += step
		left -= step
		if state == State.NEEDLE_TURN: _turn_for_needles(step, first)
		remaining = maxf(remaining - step, 0.0)
		if remaining <= 0.000001: _next(first)

func recover_after_retinue() -> void:
	if transition_needle_burst: return
	state = State.RECOVERY
	remaining = profile.recovery_seconds

func _next(seconds: float) -> void:
	match state:
		State.POSITION: _try_next_attack(seconds)
		State.TURN:
			facing = Vector2.from_angle(turn_to)
			state = State.POSITION
			remaining = profile.position_seconds
		State.EDICT_WARN:
			state = State.EDICT_HIT
			remaining = profile.impact_seconds
			verdicts_fired += 1
			if portal_combo: _fire_portal()
			for side in [0, 1]:
				var step_angle := deg_to_rad(profile.court_half_angle * 2 / maxi(profile.fan_count() - 1, 1))
				var angle := edict_angle if legacy_sequence else edict_needle_angle
				var rays := EnemyProjectilePatterns.fan_directions(Vector2.from_angle(angle + side * PI), profile.fan_count(), step_angle)
				if legacy_sequence: shots.fire(origin, rays, &"court_shard")
				else: needles.fire(origin, rays, &"imperial_judgment")
		State.EDICT_HIT:
			step_index += 1
			if not legacy_sequence and enemy.boss_phase >= profile.combo_phase and step_index >= profile.verdicts(enemy.boss_phase): _portal(seconds, true)
			elif step_index < profile.verdicts(enemy.boss_phase): _reposition(Attack.EDICT)
			elif portal_combo:
				step_index = 0
				_reposition(Attack.NERVE)
			elif enemy.boss_phase >= 1:
				step_index = 0
				_portal(seconds)
			else: _open()
		State.PORTAL_WARN:
			var distance := portal_a.distance_to(portal_b)
			_fire_portal()
			state = State.PORTAL_FLIGHT
			remaining = maxf(distance / profile.lance.speed, 0.01)
		State.PORTAL_FLIGHT:
			if portal_salvo_index + 1 < portal_salvo_total:
				portal_salvo_index += 1
				_warn_portal(seconds)
			elif portal_followup:
				portal_followup = false
				if step_index < profile.verdicts(enemy.boss_phase): _reposition(Attack.EDICT)
				else:
					step_index = 0
					_reposition(Attack.NERVE)
			elif legacy_sequence and step_index + 1 < profile.portals(enemy.boss_phase):
				step_index += 1
				_reposition(Attack.PORTAL)
			else: _open()
		State.NERVE_WARN:
			state = State.NERVE_RELEASE
			remaining = needle_release_duration()
			if needle_salvo_index == 0 and not transition_needle_burst:
				pulses_fired += 1
				shots.fire(origin, EnemyProjectilePatterns.circle_directions(profile.rays(enemy.boss_phase), pulse_angle()), &"nerve")
			if not needle_rays.is_empty():
				needles.fire(origin, needle_rays, &"imperial_needle")
				enemy.attack_performed.emit(&"boss_pulse")
			needle_rays.clear()
		State.NERVE_RELEASE:
			if needle_salvo_index + 1 < needle_salvo_total:
				needle_salvo_index += 1
				state = State.NEEDLE_TURN
				remaining = profile.needle_turn_seconds
			elif transition_needle_burst:
				transition_needle_burst = false
				recover_after_retinue()
			else:
				step_index += 1
				if step_index < profile.pulses(enemy.boss_phase): _reposition(Attack.NERVE)
				else: _open()
		State.NEEDLE_TURN:
			state = State.NERVE_WARN
			remaining = profile.needle_followup_warning_seconds
			_lock_needles(seconds, remaining)
			_warn()
		State.REPOSITION:
			if attack_kind == Attack.EDICT: _edict(seconds)
			elif attack_kind == Attack.PORTAL: _portal(seconds)
			else: _nerve(seconds)
		State.OPEN:
			state = State.RECOVERY
			remaining = profile.recovery_seconds
		State.RECOVERY:
			if legacy_sequence:
				state = State.TURN
				remaining = profile.turn_seconds
				_plan_guard()
				_warn()
			else:
				state = State.POSITION
				remaining = 0.0

func _try_next_attack(seconds: float) -> void:
	if _reserved():
		remaining = 0.15
	elif body_strike != null and body_strike.charged and body_strike.strikes == 0 and cycle == 0 and elapsed < profile.sceptre_opening_seconds:
		# Normal spawns start far away. Walk into sceptre range before choosing a ranged pattern.
		remaining = profile.position_seconds if body_strike.try_start(seconds, BossBodyStrikeData.Kind.SWEEP) else 0.10
	elif body_strike != null and body_strike.try_start(seconds):
		remaining = profile.position_seconds
	else:
		begin(-1, seconds)

func edict_warning_duration() -> float:
	if portal_combo: return profile.combo_warning_seconds
	return profile.followup_warning_seconds if not legacy_sequence and step_index > 0 else profile.warning_seconds

func nerve_warning_duration() -> float:
	if needle_salvo_index > 0: return profile.needle_followup_warning_seconds
	return profile.needle_warning_seconds if not needle_rays.is_empty() else profile.nerve_warning_seconds

func needle_release_duration() -> float:
	return profile.needle_recoil_seconds if needle_salvo_index > 0 else profile.impact_seconds

func _reposition(kind: Attack) -> void:
	attack_kind = kind
	state = State.REPOSITION
	remaining = profile.reposition_seconds
	combo = false
	portal_combo = false
	needle_rays.clear()

func _fire_portal() -> void:
	var previous := lances.fired
	lances.fire(portal_a, [portal_a.direction_to(portal_b)], &"portal_lance")
	if lances.fired > previous:
		lances.entries[-1].life = minf(portal_a.distance_to(portal_b) / profile.lance.speed, profile.lance.lifetime)
		if not legacy_sequence:
			portal_wake = {"from": portal_a, "to": portal_b, "age": 0.0, "hit": false}
	portals_fired += 1
	enemy.attack_performed.emit(&"boss_charge")

func portal_wake_front() -> Vector2:
	var from: Vector2 = portal_wake.from
	return from.move_toward(portal_wake.to, portal_wake.age * profile.lance.speed)

func _advance_portal(delta: float, first: float) -> void:
	var torpedo_damage := lances.damage_dealt
	lances.advance(delta, first)
	if portal_wake.is_empty() or delta <= 0.0: return
	var from: Vector2 = portal_wake.from
	var to: Vector2 = portal_wake.to
	var limit := from.distance_to(to) / profile.lance.speed + profile.portal_wake_seconds
	var step := minf(delta, maxf(limit - portal_wake.age, 0.0))
	portal_wake.age += step
	if lances.damage_dealt > torpedo_damage: portal_wake.hit = true
	var player := enemy.target
	if not portal_wake.hit and step > 0.0 and player.hurt_time <= 0.0 and player.dodge_time <= 0.0:
		if HazardGeometry.swept_capsule(player, from, portal_wake_front(), profile.portal_wake_half_width, first, first + step):
			portal_wake.hit = true
			player.take_hit(enemy.attack_damage * profile.portal_wake_damage_factor, enemy.inflicted_statuses, &"boss_portal_wake")
	if not portal_wake.is_empty() and portal_wake.age >= limit - 0.000001: portal_wake.clear()

func _open() -> void:
	state = State.OPEN
	remaining = profile.open_seconds
	combo = false
	portal_combo = false
	if not legacy_sequence:
		_plan_guard()
		guard_remaining = profile.turn_seconds
		guard_delay = profile.recovery_settle_seconds
		_warn()

func _plan_guard() -> void:
	turn_from = facing.angle()
	turn_to = turn_from + deg_to_rad(profile.guard_turn_degrees) * (1 if cycle % 2 else -1)

func _tick_guard(delta: float) -> void:
	if guard_remaining <= 0: return
	var active_seconds := maxf(delta - guard_delay, 0)
	guard_delay = maxf(guard_delay - delta, 0)
	if active_seconds <= 0: return
	guard_remaining = maxf(guard_remaining - active_seconds, 0)
	facing = Vector2.from_angle(lerp_angle(turn_from, turn_to, smoothstep(0, 1, 1 - guard_remaining / profile.turn_seconds)))

func pulse_angle() -> float:
	return cycle * profile.nerve_cycle_radians + step_index * profile.nerve_step_radians

func _hit_verdict(delta: float, first: float) -> void:
	if verdict_hit: return
	for side in [0, 1]:
		if HazardGeometry.swept_sector(enemy.target, origin, Vector2.from_angle(edict_angle + side * PI), profile.court_radius, deg_to_rad(profile.court_half_angle), first, first + delta):
			var before := enemy.target.stats.health
			enemy.target.take_hit(enemy.attack_damage * profile.verdict_damage_factor, enemy.inflicted_statuses, &"boss_court")
			floor_damage += maxf(before - enemy.target.stats.health, 0)
			verdict_hit = true
			break

func _reserved() -> bool:
	for other: CrownCourtEncounter in get_tree().get_nodes_in_group("crown_court_encounters"):
		if other == self or other.enemy.target != enemy.target or other.enemy.health <= 0: continue
		if other.body_strike != null and other.body_strike.busy(): return true
		if other.active or not other.shots.entries.is_empty() or not other.lances.entries.is_empty() or not other.needles.entries.is_empty() or not other.portal_wake.is_empty(): return true
	return false

func court_start_distance() -> float:
	return minf(profile.court_approach_distance + profile.court_position_tolerance, profile.court_radius)

func _court_in_range(seconds: float = -1) -> bool:
	var at := HazardGeometry.player_at(enemy.target, seconds) if seconds >= 0 else enemy.target.global_position
	return enemy.global_position.distance_squared_to(at) <= pow(court_start_distance(), 2)

func _needs_court(kind: int, index: int) -> bool:
	return kind == Attack.EDICT or kind == Attack.NERVE and enemy.boss_phase >= 2 and index == 0

func _move(delta: float, speed_factor: float = 1.0) -> void:
	var target := enemy.target.global_position
	var away := target.direction_to(enemy.global_position)
	if away.is_zero_approx(): away = Vector2.LEFT
	var next_kind := posmod(cycle, 3) if state == State.POSITION else int(attack_kind)
	var next_index := 0 if state == State.POSITION else step_index
	var closing_for_court := state in [State.POSITION, State.REPOSITION] and _needs_court(next_kind, next_index)
	var wanted := minf(profile.court_approach_distance, court_start_distance()) if closing_for_court else profile.preferred_distance
	# Close distant gaps without retreating from a player who stays in melee.
	var distance := clampf(enemy.global_position.distance_to(target), enemy.data.radius + HazardGeometry.PLAYER_RADIUS + 5, wanted)
	var view_rect := DentiArena.visible_world_rect(enemy)
	var inset := Vector2(minf(130, view_rect.size.x * 0.28), minf(140, view_rect.size.y * 0.28))
	var bounds := Rect2(view_rect.position + inset, view_rect.size - inset * 2)
	var desired := (target + (away if closing_for_court else away.rotated(0.22)) * distance).clamp(bounds.position, bounds.end)
	desired = enemy.target.arena.clamp_enemy(desired, enemy.data.radius)
	var next := enemy.global_position.move_toward(desired, enemy._movement_speed() * profile.movement_factor * speed_factor * delta)
	var clearance := minf(enemy.global_position.distance_to(target), enemy.data.radius + HazardGeometry.PLAYER_RADIUS + 5)
	if Geometry2D.get_closest_point_to_segment(target, enemy.global_position, next).distance_to(target) >= clearance - 0.01:
		movement += enemy.global_position.distance_to(next)
		enemy.global_position = next

func sync_visual() -> void:
	if rig == null: return
	if retinue != null and retinue.busy() and not transition_needle_burst:
		rig.sample(elapsed, 1.0, int(Attack.NERVE), facing, retinue.state == ImperialRetinue.State.OPEN)
		return
	var duration := edict_warning_duration()
	if state == State.PORTAL_WARN: duration = portal_warning_duration()
	elif state == State.NERVE_WARN: duration = nerve_warning_duration()
	var progress := clampf(1 - remaining / duration, 0, 1) if state in [State.EDICT_WARN, State.PORTAL_WARN, State.NERVE_WARN] else 0.0
	rig.sample(elapsed, progress, int(attack_kind), facing, exposed)
	if aiming_needles():
		rig.sample_needle_aim(Vector2.from_angle(needle_aim_angle), progress if state == State.NERVE_WARN and needle_salvo_index == 0 else 1.0)
	var strike := body_strike.shape() if body_strike != null else null
	if strike != null:
		var windup := clampf(body_strike.elapsed / maxf(body_strike.warning, 0.001), 0.0, 1.0)
		var released := body_strike.elapsed - body_strike.warning
		var swing := clampf(released / maxf(strike.strike_seconds, 0.001), 0.0, 1.0)
		var retract := smoothstep(strike.strike_seconds, strike.strike_seconds + clampf(strike.chain_recovery_seconds, 0.06, 0.14), released)
		var angle := Vector2.UP.angle_to(body_strike.direction)
		var lunging := strike.kind == BossBodyStrikeData.Kind.LUNGE
		if not lunging: angle += deg_to_rad(body_strike.sweep_half_angle_degrees) * lerpf(-1.0, 1.0, swing)
		rig.sample_weapon_attack(body_strike.direction, angle, smoothstep(0.0, 1.0, windup) * (1.0 - retract), swing, lunging)

func _draw() -> void:
	if enemy.dying or enemy.health <= 0: return
	CrownCourtVisuals.draw(self)

func save_data() -> Dictionary: return CrownCourtSnapshot.capture(self)
func restore(saved: Dictionary) -> void: CrownCourtSnapshot.restore(self, saved)
