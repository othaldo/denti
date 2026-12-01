class_name AcidKingEncounter
extends BossFight
## The encounter clock owns warnings, field transitions, staggered stomps and recovery.

# Append states so existing save-state numbers retain their meaning.
enum State { POSITION, WARN_CHANNEL, FLOW, WARN_SHIFT, WARN_STOMP, STOMP, RECALL, OPEN, RECOVERY, PURSUE, WARN_SPIT, CHASE_STOMP }
enum Attack { CHANNELS, STOMP, TIDE }
const SAVE_VERSION := 4
const MAX_FIELDS := 2
var profile: AcidKingData
var rig: KingAcidRig
var volley: BossPaintedVolley
var spit: BossPaintedVolley
var pressure: KingPressureTrial
var acid_wake: KingAcidWake
var companion: BossCompanion
var body_strike: BossBodyStrike
var fist_wave := {}
var spit_origin := Vector2.ZERO
var spit_rays: Array[Vector2] = []
var stomp_index := 0
var stomp_total := 1
var state := State.POSITION
var remaining := 0.65
var elapsed := 0.0
var cycle := 0
var attack_kind := Attack.CHANNELS
var shift_index := 0
var axis := 0
var anchor := Vector2.ZERO
var aim := Vector2.RIGHT
var pending: Array[Dictionary] = []
var fields: Array[Dictionary] = []
var rows: Array[Dictionary] = []
var channels_created := 0
var rows_fired := 0
var damage_by_source := {"acid": 0.0, "stomp": 0.0}
var movement := 0.0
var roam_goal := Vector2.INF
var active: bool:
	get: return state not in [State.POSITION, State.OPEN, State.RECOVERY]

func _ready() -> void:
	add_to_group("acid_king_encounters")
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	texture_repeat = CanvasItem.TEXTURE_REPEAT_MIRROR
	z_index = -2
	remaining = profile.approach_seconds
	rig = KingAcidRig.new()
	enemy.sprite.texture = null
	rig.scale = Vector2.ONE / enemy.sprite_base_scale.x
	rig.position = Vector2(0, 55) / enemy.sprite_base_scale.x
	enemy.sprite.add_child(rig)
	volley = BossPaintedVolley.new()
	volley.enemy = enemy
	volley.profile = profile.shards
	volley.texture = KingAcidArt.texture(7)
	add_child(volley)
	spit = BossPaintedVolley.new()
	spit.enemy = enemy
	spit.profile = profile.spit
	spit.texture = KingAcidArt.texture(8)
	add_child(spit)
	if profile.pressure_profile != null:
		pressure = KingPressureTrial.new()
		pressure.name = &"PressureTrial"
		pressure.encounter = self
		pressure.profile = profile.pressure_profile
		add_child(pressure)
		acid_wake = KingAcidWake.new()
		acid_wake.encounter = self
		add_child(acid_wake)
	if profile.collector != null:
		companion = BossCompanion.new()
		companion.setup(enemy, profile.collector, &"acid_collector", _visible_bounds, companion_suspended)
		add_child(companion)
	if not profile.body_strikes.is_empty():
		body_strike = BossBodyStrike.new()
		body_strike.enemy = enemy
		body_strike.options = profile.body_strikes
		body_strike.strike_announced.connect(_plan_fist_wave)
		add_child(body_strike)
	sync_visual()

func companion_suspended() -> bool:
	return enemy.health <= 0 or enemy.dying

func damage_factor() -> float:
	if pressure != null and pressure.state == KingPressureTrial.State.EXPOSED: return pressure.profile.exposure_damage_factor / maxf(1 - enemy.damage_reduction, 0.01)
	return profile.open_damage_factor if state == State.OPEN else profile.closed_damage_factor

func blocks_contact() -> bool:
	return pressure != null and pressure.busy()

func blocks_damage() -> bool:
	return pressure != null and pressure.blocks_damage()

func opening_open() -> bool:
	return pressure != null and pressure.state == KingPressureTrial.State.EXPOSED

func modify_damage(applied: float, _incoming: Vector2, proc_id: StringName, _opening: bool) -> float:
	applied *= damage_factor()
	if pressure != null: applied = minf(applied, pressure.damage_limit(proc_id == &"king_backfire"))
	return applied

func spend_opening(counted: float, proc_id: StringName) -> void:
	if proc_id != &"king_backfire": pressure.spend_opening_damage(counted)

func live_minions() -> Array[Enemy]:
	return companion.live_minions() if companion != null else ([] as Array[Enemy])

func cancel() -> void:
	if acid_wake != null: acid_wake.clear()
	if companion != null:
		if enemy.health <= 0 or enemy.dying: companion.clear()
	if pressure != null: pressure.cancel()
	if body_strike != null: body_strike.cancel()
	fist_wave.clear()
	state = State.POSITION
	remaining = profile.approach_seconds
	roam_goal = Vector2.INF
	pending.clear()
	fields.clear()
	rows.clear()
	spit_rays.clear()
	stomp_index = 0
	stomp_total = 1
	if volley != null: volley.clear()
	if spit != null: spit.clear()
	sync_visual()
	queue_redraw()

func begin_health_phase() -> void:
	cancel()
	# Start each health phase with rivers. A fast build must still meet the
	# phase's combined river/stomp, rather than killing during a lone stomp.
	cycle = ceili(float(cycle) / 3.0) * 3

func begin(forced: int = -1, seconds: float = -1) -> void:
	attack_kind = clampi(forced, 0, 2) as Attack if forced >= 0 else posmod(cycle, 3) as Attack
	cycle += 1
	if body_strike != null: body_strike.recharge()
	shift_index = 0
	axis = cycle % 2
	anchor = HazardGeometry.player_at(enemy.target, seconds) if seconds >= 0 else enemy.target.global_position
	if attack_kind == Attack.STOMP: _warn_stomp(seconds)
	else:
		_plan_channels(false)
		state = State.WARN_CHANNEL
		remaining = profile.warning_seconds
		enemy.attack_performed.emit(&"boss_warning")

func advance(delta: float) -> void:
	if enemy.dying or enemy.health <= 0 or enemy.target == null: return
	if companion != null: companion.advance(delta)
	if pressure != null and pressure.advance(delta):
		elapsed += delta
		sync_visual()
		queue_redraw()
		return
	if enemy.boss_phase_timer > 0:
		sync_visual()
		return
	var left := maxf(delta, 0)
	var spent := 0.0
	while left > 0.000001:
		var rate := minf(enemy.overtime_attack_factor(), 1.4) if state in [State.POSITION, State.RECOVERY] else 1.0
		var step := minf(left, maxf(remaining, 0) / rate)
		var striking := body_strike != null and body_strike.busy()
		if striking:
			# Hazards keep ageing while the pattern clock waits for the body strike.
			var strike_left := body_strike.duration() - body_strike.elapsed
			step = minf(left, maxf(strike_left, 0))
		elif state == State.STOMP:
			_fire_due_rows()
			for row in rows:
				if not row.fired and row.delay > 0.000001: step = minf(step, row.delay)
		if not fist_wave.is_empty():
			var wave_age: float = fist_wave.age
			var until_wave := profile.fist_wave_warning_seconds - wave_age
			if wave_age < -0.000001: step = minf(step, -wave_age)
			elif until_wave > 0.000001: step = minf(step, until_wave)
		_tick_fields(step, spent)
		_advance_fist_wave(step, spent)
		if acid_wake != null: acid_wake.advance(step, spent)
		volley.advance(step, spent)
		spit.advance(step, spent)
		if striking:
			body_strike.advance(step, spent)
			elapsed += step
			spent += step
			left -= step
			if enemy.dying or enemy.boss_phase_timer > 0: break
			# The combo recovery already paid for this break.
			if not body_strike.busy(): _try_next_attack(spent)
			continue
		if state == State.STOMP: _tick_rows(step, spent)
		if state == State.POSITION: _move(step)
		elif state == State.FLOW: _move(step, profile.flow_movement_factor)
		elif state == State.PURSUE: _move(step, profile.pursuit_move_factor, profile.pursuit_distance)
		elif state == State.CHASE_STOMP: _move(step, profile.pursuit_move_factor, profile.pursuit_distance)
		elif state == State.OPEN:
			var before := profile.open_seconds - remaining
			var walking := maxf(before + step - maxf(before, profile.recovery_settle_seconds), 0)
			_move(walking, profile.recovery_move_factor)
		elif state == State.RECOVERY: _move(step)
		remaining = maxf(remaining - step * rate, 0)
		elapsed += step
		spent += step
		left -= step
		if remaining <= 0.000001: _next(spent)
	sync_visual()
	queue_redraw()

func _plan_fist_wave() -> void:
	if profile.fist_wave_half_width <= 0.0: return
	if body_strike.shape().kind != BossBodyStrikeData.Kind.SLAM or body_strike.chain_index + 1 != body_strike.chain_total: return
	var direction := enemy.target.velocity.normalized()
	if direction.is_zero_approx(): direction = body_strike.direction
	var start := body_strike.end
	var finish := enemy.target.arena.clamp_player(start + direction * profile.fist_wave_length)
	if start.distance_to(finish) <= profile.fist_wave_half_width * 2.0: return
	fist_wave = {"from": start, "to": finish, "age": -body_strike.warning, "hit": false}

func _advance_fist_wave(delta: float, first: float) -> void:
	if fist_wave.is_empty() or delta <= 0.0: return
	var before: float = fist_wave.age
	var strike_at := profile.fist_wave_warning_seconds
	var limit := strike_at + profile.fist_wave_active_seconds
	fist_wave.age = before + delta
	if before < strike_at and fist_wave.age >= strike_at:
		enemy.attack_performed.emit(&"boss_pulse")
	var begin := maxf(strike_at - before, 0.0)
	var end := minf(limit - before, delta)
	var player := enemy.target
	if not fist_wave.hit and begin < end and player.hurt_time <= 0.0 and player.dodge_time <= 0.0:
		if HazardGeometry.swept_capsule(player, fist_wave.from, fist_wave.to, profile.fist_wave_half_width, first + begin, first + end):
			fist_wave.hit = true
			player.take_hit(enemy.attack_damage * profile.fist_wave_damage_factor, enemy.inflicted_statuses, &"boss_king_fist_wave")
	if not fist_wave.is_empty() and fist_wave.age >= limit: fist_wave.clear()

func _next(seconds: float) -> void:
	match state:
		State.POSITION: _try_next_attack(seconds)
		State.WARN_CHANNEL, State.WARN_SHIFT:
			var duration := profile.shift_flow_seconds if attack_kind == Attack.TIDE else profile.flow_seconds
			var combo := profile.stomp_sequences * (_stomp_duration() + stomp_warning_duration()) + (profile.stomp_sequences - 1) * profile.stomp_chase_seconds if _combined_stomp() else 0.0
			_activate_fields(duration + profile.recall_seconds + combo)
			_warn_spit(seconds)
		State.WARN_SPIT:
			spit.fire(spit_origin, spit_rays, &"king_spit")
			enemy.attack_performed.emit(&"boss_pulse")
			spit_rays.clear()
			state = State.FLOW
			remaining = maxf((profile.shift_flow_seconds if attack_kind == Attack.TIDE else profile.flow_seconds) - profile.spit_warning_seconds, 0)
		State.FLOW:
			if attack_kind == Attack.TIDE and shift_index < profile.shifts:
				shift_index += 1
				for field in fields: field.life = minf(field.life, profile.old_channel_fade)
				state = State.PURSUE
				remaining = profile.pursuit_seconds
			elif _combined_stomp(): _warn_stomp(seconds)
			else: _recall()
		State.PURSUE:
			_plan_channels(true, seconds)
			state = State.WARN_SHIFT
			remaining = profile.shift_warning_seconds
			enemy.attack_performed.emit(&"boss_warning")
		State.WARN_STOMP:
			state = State.STOMP
			remaining = _stomp_duration()
			_fire_due_rows()
		State.STOMP:
			stomp_index += 1
			if stomp_index < stomp_total:
				# Open one bank before retargeting, keeping a single river as
				# pressure without sealing Denti inside the narrow double lane.
				for index in range(1, fields.size()): fields[index].life = minf(fields[index].life, profile.old_channel_fade)
				rows.clear()
				state = State.CHASE_STOMP
				remaining = profile.stomp_chase_seconds
			else: _recall()
		State.CHASE_STOMP: _warn_stomp(seconds, true)
		State.RECALL:
			fields.clear()
			state = State.OPEN
			remaining = profile.open_seconds
		State.OPEN:
			state = State.RECOVERY
			remaining = profile.recovery_seconds
		State.RECOVERY:
			state = State.POSITION
			_try_next_attack(seconds)

func _try_next_attack(seconds: float) -> void:
	if _reserved() or not _visible_bounds().grow(0.01).has_point(enemy.global_position): remaining = 0.15
	elif body_strike != null and body_strike.try_start(seconds): remaining = profile.approach_seconds
	elif enemy.global_position.distance_to(enemy.target.global_position) > profile.attack_distance: remaining = 0.15
	else: begin(-1, seconds)

func _visible_bounds() -> Rect2:
	var rect := DentiArena.visible_world_rect(enemy)
	var inset := Vector2(minf(115, rect.size.x * 0.28), minf(125, rect.size.y * 0.28))
	return Rect2(rect.position + inset, rect.size - inset * 2)

func _reserved() -> bool:
	for other: AcidKingEncounter in get_tree().get_nodes_in_group("acid_king_encounters"):
		if other != self and other.enemy.target == enemy.target and other.enemy.health > 0 and (other.active or not other.fields.is_empty() or not other.volley.entries.is_empty() or not other.spit.entries.is_empty() or not other.fist_wave.is_empty()): return true
	return false

func _combined_stomp() -> bool:
	# Short channel combos stay visible when health phases interrupt long tides.
	return attack_kind != Attack.STOMP and enemy.boss_phase >= profile.combined_phase

func _move(delta: float, speed_factor: float = 1.0, preferred_distance: float = -1.0) -> void:
	if delta <= 0: return
	var target := enemy.target.global_position
	var current := enemy.global_position
	var wanted := profile.preferred_distance if preferred_distance < 0 else preferred_distance
	var clearance := minf(current.distance_to(target), enemy.data.radius + HazardGeometry.PLAYER_RADIUS + 5)
	var bounds := _visible_bounds()
	var goal: Vector2
	if state in [State.FLOW, State.PURSUE, State.CHASE_STOMP]:
		# Keep the approach within an ongoing pattern predictable for escaping Denti.
		var away := target.direction_to(current)
		if away.is_zero_approx(): away = Vector2.LEFT
		var distance := clampf(current.distance_to(target), enemy.data.radius + 45, wanted)
		goal = _bounded_goal(target + away.rotated(0.25 + 0.12 * profile.action_bonus) * distance, bounds)
	elif state in [State.POSITION, State.RECOVERY] and current.distance_to(target) > profile.attack_distance:
		# Close the gap before choosing a point to walk to around Denti.
		roam_goal = Vector2.INF
		goal = _bounded_goal(target + target.direction_to(current) * wanted, bounds)
	else:
		if (not roam_goal.is_finite() or not bounds.grow(0.01).has_point(roam_goal)
				or current.distance_squared_to(roam_goal) < 1.0
				or roam_goal.distance_to(target) > wanted + profile.roam_retarget_distance
				or not _path_clear(current, roam_goal, target, clearance)):
			roam_goal = _pick_roam_goal(current, target, wanted, bounds, clearance)
		goal = roam_goal
	var next := current.move_toward(goal, enemy._movement_speed() * profile.move_factor * speed_factor * delta)
	if _path_clear(current, next, target, clearance):
		movement += next.distance_to(current)
		enemy.global_position = next

func _pick_roam_goal(current: Vector2, target: Vector2, radius: float, bounds: Rect2, clearance: float) -> Vector2:
	var away := target.direction_to(current)
	if away.is_zero_approx(): away = Vector2.LEFT
	var turn := deg_to_rad(randf_range(profile.roam_turn_degrees.x, profile.roam_turn_degrees.y))
	if randf() < 0.5: turn = -turn
	var distance := randf_range(maxf(minf(clearance, radius), radius - profile.roam_retarget_distance * 0.5), radius)
	for angle: float in [turn, -turn, 0.0]:
		var goal := _bounded_goal(target + away.rotated(angle) * distance, bounds)
		if current.distance_squared_to(goal) >= 1.0 and _path_clear(current, goal, target, clearance):
			return goal
	return current

func _bounded_goal(at: Vector2, bounds: Rect2) -> Vector2:
	return enemy.target.arena.clamp_enemy(at.clamp(bounds.position, bounds.end), enemy.data.radius)

func _path_clear(from: Vector2, to: Vector2, target: Vector2, clearance: float) -> bool:
	var closest := Geometry2D.get_closest_point_to_segment(target, from, to)
	return closest.distance_to(target) >= clearance - 0.01

func _plan_channels(shift: bool, seconds: float = -1.0) -> void:
	pending.clear()
	var view_rect := DentiArena.visible_world_rect(enemy)
	var arena := enemy.target.arena.inner_rect(DentiArena.PLAYER_MARGIN)
	var area := view_rect.grow(80).intersection(arena)
	if shift:
		# Reacquire before the warning, never while its geometry is visible.
		anchor = HazardGeometry.player_at(enemy.target, seconds) if seconds >= 0 else enemy.target.global_position
		anchor += (enemy.target.velocity * profile.shift_lead_seconds).limit_length(profile.shift_lead_distance)
		if profile.alternate_shift_axis: axis = 1 - axis
	var coordinate: float = clampf(anchor[axis], area.position[axis] + profile.channel_half_width, area.end[axis] - profile.channel_half_width)
	var side := 1.0 if cycle % 2 == 0 else -1.0
	if coordinate + profile.channel_spacing * side < area.position[axis] or coordinate + profile.channel_spacing * side > area.end[axis]: side *= -1
	for index in profile.channel_count:
		var at := area.get_center()
		at[axis] = clampf(coordinate + index * profile.channel_spacing * side, area.position[axis] + profile.channel_half_width, area.end[axis] - profile.channel_half_width)
		var half_size := area.size * 0.5
		half_size[axis] = profile.channel_half_width
		pending.append({"at": at, "half_size": half_size})

func _activate_fields(lifetime: float) -> void:
	fields.clear()
	for planned in pending:
		# One shared budget across the coordinated double-boss encounter.
		for other: AcidKingEncounter in get_tree().get_nodes_in_group("acid_king_encounters"):
			if other != self and other.enemy.target == enemy.target: other.fields.clear()
		if fields.size() >= MAX_FIELDS: break
		fields.append({"at": planned.at, "half_size": planned.half_size, "life": lifetime, "duration": lifetime, "age": 0.0, "cooldown": 0.0})
		channels_created += 1
	pending.clear()
	enemy.attack_performed.emit(&"acid")

func _tick_fields(delta: float, first: float) -> void:
	for index in range(fields.size() - 1, -1, -1):
		var field := fields[index]
		var step := minf(delta, field.life)
		var active_after := maxf(field.cooldown, 0)
		field.cooldown = maxf(field.cooldown - delta, 0)
		field.life -= delta
		field.age += step
		var ends := AcidKingVisuals.channel_ends(field)
		if active_after <= step and HazardGeometry.swept_capsule(enemy.target, ends[0], ends[1], profile.channel_half_width, first + active_after, first + step):
			var health := enemy.target.stats.health
			enemy.target.take_hit(enemy.attack_damage * profile.field_damage_factor, enemy.inflicted_statuses, &"boss_acid_king")
			damage_by_source.acid += maxf(health - enemy.target.stats.health, 0)
			field.cooldown = profile.field_tick_seconds
		if field.life <= 0: fields.remove_at(index)

func _stomp_duration(announced: Array = []) -> float:
	var planned: Array = rows if announced.is_empty() else announced
	var near := not planned.is_empty() and float(planned[0].get("circle_radius", 0)) > 0
	return (profile.rows(enemy.boss_phase) - 1) * profile.stomp_row_interval + profile.stomp_active_seconds + (profile.stomp_near_follow_delay if near else 0.0)

func stomp_warning_duration(announced: Array = []) -> float:
	var seconds := profile.combined_stomp_warning_seconds if _combined_stomp() else profile.stomp_warning_seconds
	var planned: Array = rows if announced.is_empty() else announced
	if not planned.is_empty() and float(planned[0].get("half_span", profile.stomp_half_span)) < profile.stomp_half_span:
		seconds = profile.combined_near_warning_seconds if _combined_stomp() else profile.stomp_near_warning_seconds
	return seconds

func row_half_span(row: Dictionary) -> float:
	return float(row.get("half_span", profile.stomp_half_span))

func _warn_spit(seconds: float) -> void:
	state = State.WARN_SPIT
	remaining = profile.spit_warning_seconds
	spit_origin = enemy.global_position
	var at := HazardGeometry.player_at(enemy.target, seconds) if seconds >= 0 else enemy.target.global_position
	at += (enemy.target.velocity * profile.spit_lead_seconds).limit_length(profile.spit_lead_distance)
	var direction := spit_origin.direction_to(at)
	if direction.is_zero_approx(): direction = Vector2.DOWN
	spit_rays = EnemyProjectilePatterns.fan_directions(direction, profile.spit_count(), profile.spit_ray_spacing)
	enemy.attack_performed.emit(&"boss_warning")

func _warn_stomp(seconds: float, followup: bool = false) -> void:
	if not followup:
		stomp_index = 0
		stomp_total = profile.stomp_sequences
	state = State.WARN_STOMP
	var at := HazardGeometry.player_at(enemy.target, seconds) if seconds >= 0 else enemy.target.global_position
	aim = enemy.global_position.direction_to(at)
	if aim.is_zero_approx(): aim = Vector2.DOWN
	var first := clampf(enemy.global_position.distance_to(at), profile.stomp_near_start, profile.stomp_start)
	if _combined_stomp():
		# A close stomp closes the old underfoot refuge. Open the inner bank
		# before impact so two rivers cannot seal the only route at a wall.
		for index in range(1, fields.size()): fields[index].life = minf(fields[index].life, profile.old_channel_fade)
	rows.clear()
	for index in profile.rows(enemy.boss_phase):
		var half_span := minf(profile.stomp_half_span, profile.stomp_near_half_span + index * profile.stomp_widen_per_row) if first < profile.stomp_start else profile.stomp_half_span
		var close := first < profile.stomp_start
		rows.append({"at": enemy.global_position if close and index == 0 else enemy.global_position + aim * (first + index * profile.stomp_spacing), "circle_radius": profile.stomp_near_radius if close and index == 0 else 0.0, "half_span": half_span, "direction": aim, "delay": index * profile.stomp_row_interval + (profile.stomp_near_follow_delay if close and index > 0 else 0.0), "fired": false, "hit": false})
	remaining = stomp_warning_duration()
	enemy.attack_performed.emit(&"boss_warning")

func _fire_due_rows() -> void:
	for row in rows:
		if not row.fired and row.delay <= 0.000001:
			row.fired = true
			rows_fired += 1
			if float(row.get("circle_radius", 0)) > 0:
				enemy.attack_performed.emit(&"boss_pulse")
				continue
			var count := profile.shard_count(enemy.boss_phase)
			var spacing := deg_to_rad(18)
			# Near-foot waves leave their announced side exit free. Wide Hell
			# fans must not immediately fire sideways into that earned dodge.
			if row_half_span(row) < profile.stomp_half_span:
				spacing = minf(spacing, 2 * deg_to_rad(profile.stomp_near_shard_half_angle_degrees) / maxi(count - 1, 1))
			volley.fire(row.at, EnemyProjectilePatterns.fan_directions(row.direction, count, spacing), &"king_shard")
			enemy.attack_performed.emit(&"boss_pulse")

func _tick_rows(delta: float, first: float) -> void:
	for row in rows:
		var active_end := minf(delta, profile.stomp_active_seconds + row.delay)
		if row.fired and not row.hit and active_end >= 0:
			var tangent: Vector2 = row.direction.orthogonal() * row_half_span(row)
			var circle: float = row.get("circle_radius", 0)
			if HazardGeometry.swept_capsule(enemy.target, row.at if circle > 0 else row.at - tangent, row.at if circle > 0 else row.at + tangent, circle if circle > 0 else profile.stomp_radius, first, first + active_end):
				var health := enemy.target.stats.health
				enemy.target.take_hit(enemy.attack_damage, enemy.inflicted_statuses, &"boss_acid_king")
				damage_by_source.stomp += maxf(health - enemy.target.stats.health, 0)
				row.hit = true
		row.delay -= delta

func _recall() -> void:
	state = State.RECALL
	remaining = profile.recall_seconds
	for field in fields: field.life = minf(field.life, profile.recall_seconds)
	rows.clear()

func sync_visual() -> void:
	if rig == null: return
	if pressure != null and pressure.busy():
		var exposed := pressure.state == KingPressureTrial.State.EXPOSED
		var tracking_prep := 1.0 - pressure.remaining / pressure.profile.tracking_seconds if pressure.state == KingPressureTrial.State.TRACKING else 1.0
		rig.sample(elapsed, clampf(tracking_prep, 0, 1), 0, 2, false, exposed)
		rig.show_acid_level(0.12 if exposed else clampf(0.5 + float(pressure.shots) / (pressure.profile.valves + pressure.profile.extra_attempts) * 0.5, 0, 1))
		if pressure.state == KingPressureTrial.State.FIRING: rig.bones.Body.position -= pressure.aim * 9
		return
	var kind := 1 if state in [State.WARN_STOMP, State.STOMP] else (2 if state in [State.RECALL, State.OPEN] else 0)
	var prep := 0.0
	if state == State.WARN_STOMP: prep = 1 - remaining / stomp_warning_duration()
	elif state == State.WARN_SPIT: prep = 1 - remaining / profile.spit_warning_seconds
	elif state in [State.STOMP, State.FLOW, State.RECALL, State.OPEN]: prep = 1
	elif state in [State.WARN_CHANNEL, State.WARN_SHIFT]: prep = 1 - remaining / (profile.warning_seconds if state == State.WARN_CHANNEL else profile.shift_warning_seconds)
	var walking := state in [State.POSITION, State.FLOW, State.PURSUE, State.CHASE_STOMP, State.RECOVERY] or state == State.OPEN and profile.open_seconds - remaining > profile.recovery_settle_seconds
	if body_strike != null and body_strike.busy(): walking = false
	rig.sample(elapsed, prep, clampf(1 - remaining / _stomp_duration(), 0, 1) if state == State.STOMP else 0.0, kind, walking, state == State.OPEN)
	var strike := body_strike.shape() if body_strike != null else null
	if strike != null and strike.kind == BossBodyStrikeData.Kind.SLAM:
		rig.sample_fist(body_strike.end, body_strike.elapsed, body_strike.warning, strike.strike_seconds)
	var level := 1.0
	if state == State.FLOW: level = 0.25 + 0.75 * remaining / (profile.shift_flow_seconds if attack_kind == Attack.TIDE else profile.flow_seconds)
	elif state == State.WARN_SHIFT: level = 1 - 0.75 * remaining / profile.shift_warning_seconds
	elif state == State.RECALL: level = 1 - 0.75 * remaining / profile.recall_seconds
	rig.show_acid_level(level)

func _draw() -> void:
	if enemy.dying or enemy.health <= 0: return
	AcidKingVisuals.draw(self)

func save_data() -> Dictionary:
	return AcidKingSnapshot.capture(self)

func restore(saved: Dictionary) -> void:
	AcidKingSnapshot.restore(self, saved)
