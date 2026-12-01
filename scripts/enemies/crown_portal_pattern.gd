class_name CrownPortalPattern
extends RefCounted
## A new portal intercepts movement; an already announced portal never changes.

static func plan(encounter: CrownCourtEncounter, seconds: float) -> void:
	var enemy := encounter.enemy
	var profile := encounter.profile
	var at := HazardGeometry.player_at(enemy.target, seconds) if seconds >= 0 else enemy.target.global_position
	var direction := enemy.global_position.direction_to(at)
	var velocity := enemy.target.velocity
	var visible := DentiArena.visible_world_rect(enemy)
	if not encounter.legacy_sequence and not velocity.is_zero_approx():
		var arena := enemy.target.arena.inner_rect(DentiArena.PLAYER_MARGIN)
		var point := at.clamp(arena.position, arena.end)
		if encounter.target_turn_speed() != 0.0 and _plan_cutoff(encounter, point, arena): return
		var forward := velocity.normalized()
		var lead_time := encounter.portal_warning_duration() + profile.portal_half_length / profile.lance.speed
		var lead := minf(velocity.length() * lead_time, profile.portal_lead_distance)
		var start := minf(lead + profile.portal_half_length, _room(point, forward, arena))
		# Keep part of the warned lane in view even if the entry is beyond the camera.
		var on_screen := _room(point, forward, visible) * 0.5 if visible.has_point(point) else 0.0
		var finish := maxf(minf(start - 2.0 * profile.portal_half_length, on_screen), -_room(point, -forward, arena))
		if start - finish >= profile.lance.radius * 4.0:
			encounter.portal_a = point + forward * start
			encounter.portal_b = point + forward * finish
			return
	var along := direction.rotated(PI * 0.5 + (encounter.step_index % 2) * profile.portal_angle_step_radians)
	if along.is_zero_approx(): along = Vector2.RIGHT
	var inset := Vector2(minf(50, visible.size.x * 0.16), minf(100, visible.size.y * 0.20))
	var bounds := Rect2(visible.position + inset, visible.size - inset * 2).intersection(enemy.target.arena.inner_rect(DentiArena.PLAYER_MARGIN))
	encounter.portal_a = (at - along * profile.portal_half_length).clamp(bounds.position, bounds.end)
	encounter.portal_b = (at + along * profile.portal_half_length).clamp(bounds.position, bounds.end)

static func _plan_cutoff(encounter: CrownCourtEncounter, at: Vector2, bounds: Rect2) -> bool:
	var profile := encounter.profile
	var entry_distance := profile.portal_half_length
	var crossing := at
	var ahead := Vector2.ZERO
	var lead_limit := maxf(profile.portal_lead_distance, profile.portal_half_length * 2.0)
	# If the arena clips the entry, compensate for the shorter flight before locking it.
	for iteration in 3:
		var arrival := encounter.portal_warning_duration() + entry_distance / profile.lance.speed
		crossing = encounter.project_target(at, arrival, lead_limit)
		ahead = at.direction_to(crossing)
		if ahead.is_zero_approx(): return false
		entry_distance = minf(profile.portal_half_length, _room(crossing, ahead, bounds))
	if at.distance_to(crossing) + entry_distance < profile.lance.radius * 4.0: return false
	encounter.portal_a = crossing + ahead * entry_distance
	encounter.portal_b = at
	return true

static func _room(at: Vector2, along: Vector2, bounds: Rect2) -> float:
	var distance := INF
	for axis in 2:
		if absf(along[axis]) <= 0.0001: continue
		var edge := bounds.end[axis] if along[axis] > 0 else bounds.position[axis]
		distance = minf(distance, (edge - at[axis]) / along[axis])
	return maxf(distance, 0.0)
