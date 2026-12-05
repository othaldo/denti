class_name EnemyVisuals
extends RefCounted


static func draw(enemy: Enemy) -> void:
	# Registered enemies get their status markers from the spatial index batch.
	var own_markers := not enemy.markers_batched
	if own_markers and enemy.data != null and enemy.health > 0.0:
		for index in enemy.inflicted_statuses.size():
			var kind := int(enemy.inflicted_statuses[index]["kind"])
			var at := Vector2((index - (enemy.inflicted_statuses.size() - 1) * 0.5) * 15.0, -enemy.hit_radius() - 7.0)
			enemy.draw_circle(at, 5.0, DentiStatus.COLORS[kind])
			if kind == DentiStatus.Type.BLEED:
				enemy.draw_line(at + Vector2(-2, 2), at + Vector2(2, -2), Color.WHITE, 2.0)
			else:
				enemy.draw_circle(at, 2.0, Color(0.13, 0.35, 0.13))
	if enemy.data == null:
		return
	if enemy.treasure_carrier and enemy.health > 0.0:
		enemy.draw_arc(Vector2.ZERO, enemy.data.radius + 6.0, 0, TAU, 24, Color(1, 0.8, 0.25, 0.75), 2.0)
		for index in 4:
			var point := Vector2.RIGHT.rotated(enemy.animation_time * 0.4 + index * TAU / 4.0) * (enemy.data.radius + 11.0)
			var shine := 3.0 + sin(enemy.animation_time + index) * 1.5
			enemy.draw_line(point - Vector2(shine, 0), point + Vector2(shine, 0), Color(1, 0.95, 0.6), 2.0)
			enemy.draw_line(point - Vector2(0, shine), point + Vector2(0, shine), Color(1, 0.95, 0.6), 2.0)
	if enemy.dying:
		var progress := clampf(enemy.death_elapsed / Enemy.BOSS_DEATH_DURATION, 0.0, 1.0)
		var fade := 1.0 - progress
		enemy.draw_circle(Vector2.ZERO, enemy.data.radius * (1.0 + progress * 3.0), Color(0.56, 0.15, 0.42, 0.18 * fade))
		CombatDrawCache.arc(enemy, Vector2.ZERO, enemy.data.radius * (0.8 + progress * 3.4), 0.0, TAU, 48, Color(1.0, 0.78, 0.38, 0.95 * fade), 11.0 * fade + 2.0)
		for index in 12:
			var ray := Vector2.RIGHT.rotated(TAU * float(index) / 12.0 + 0.2)
			var shard_at := ray * (enemy.data.radius * 0.7 + progress * 180.0)
			enemy.draw_line(shard_at, shard_at + ray * (16.0 + 26.0 * fade), Color(1.0, 0.76, 0.35, fade), 6.0 * fade + 1.0)
		return
	if enemy.data.is_boss and enemy.data.boss_guard_recharge_seconds > 0.0:
		if enemy.boss_phase_timer > 0.0 or enemy.boss_radial_volleys_remaining > 0:
			CombatDrawCache.arc(enemy, Vector2.ZERO, enemy.data.radius + 19.0, 0.0, TAU, 48, Color(0.95, 0.32, 0.63, 0.9), 7.0)
			if not enemy.boss_phase_burst_fired or enemy.boss_radial_volleys_remaining > 0:
				var first_preview_index := enemy.boss_radial_volley_index if enemy.boss_phase_burst_fired else 0
				var current_angle := deg_to_rad(enemy.data.boss_radial_angle_step_degrees * float(first_preview_index))
				for ray in EnemyProjectilePatterns.circle_directions(maxi(enemy.data.boss_radial_count + enemy.boss_phase * 2 + enemy.difficulty.boss_volley_bonus * 2, 4), current_angle):
					WarningEffects.aim(enemy, ray * enemy.data.radius, ray * 290.0, Color(0.95, 0.25, 0.42, 0.6), 0.5)
				if enemy.boss_phase >= 2:
					var phase_aim := Vector2.RIGHT.rotated(enemy.boss_phase_gap_angle)
					match enemy.data.boss_signature:
						EnemyData.BossSignature.AIMED_FAN:
							for ray in EnemyProjectilePatterns.fan_directions(phase_aim, enemy.data.boss_fan_count):
								WarningEffects.aim(enemy, ray * enemy.data.radius, ray * 320.0, Color(1.0, 0.65, 0.3, 0.7), 0.5)
						EnemyData.BossSignature.TRAIL_FAN:
							for ray in EnemyProjectilePatterns.fan_directions(-phase_aim, enemy.data.boss_fan_count):
								WarningEffects.aim(enemy, ray * enemy.data.radius, ray * 320.0, Color(1.0, 0.65, 0.3, 0.7), 0.5)
						EnemyData.BossSignature.LANE:
							var lane_half_width := enemy.data.boss_signature_projectile_spacing * float(enemy.data.boss_signature_projectile_count - 1) * 0.5 + 21.0
							var lane_end := phase_aim * 520.0
							AttackEffects.lane(enemy, Vector2.ZERO, lane_end, lane_half_width, Color(1.0, 0.35, 0.48, 0.8), 0.5)
						EnemyData.BossSignature.SPACE_ORB:
							var orb_end := phase_aim * 520.0
							AttackEffects.lane(enemy, Vector2.ZERO, orb_end, enemy.data.boss_signature_orb_radius * 0.7, Color(1.0, 0.43, 0.25, 0.65), 0.5)
		elif enemy.boss_damage_budget <= enemy.max_health * 0.01:
			CombatDrawCache.arc(enemy, Vector2.ZERO, enemy.data.radius + 19.0, 0.0, TAU, 48, Color(0.43, 0.84, 0.94, 0.8), 5.0)
	if enemy.data.is_elite and enemy.data.elite_guard_fraction > 0.0:
		var guard_ratio := clampf(enemy.elite_damage_budget / (enemy.max_health * enemy.data.elite_guard_fraction), 0.0, 1.0)
		CombatDrawCache.arc(enemy, Vector2.ZERO, enemy.data.radius + 18.0, 0.0, TAU, 40, Color(0.43, 0.84, 0.94, 0.22), 4.0)
		if guard_ratio > 0.0:
			CombatDrawCache.arc(enemy, Vector2.ZERO, enemy.data.radius + 18.0, -PI / 2.0, -PI / 2.0 + TAU * guard_ratio, 40, Color(0.43, 0.84, 0.94, 0.85), 4.0)
	if enemy.spatial_index == null:
		enemy.draw_attack_visuals(enemy)
	if enemy.role != null and enemy.health > 0.0:
		enemy.role.draw_overlay(enemy)
	if enemy.pulse_flash_time > 0.0 and enemy.active_special_attack != EnemyData.SpecialAttack.DASH:
		WarningEffects.circle(enemy, Vector2.ZERO, enemy.data.attack_radius, 1, Color(1.0, 0.72, 0.27, enemy.pulse_flash_time / Enemy.PULSE_FLASH_DURATION), Transform2D.IDENTITY, WarningEffects.BATCH.Phase.ACTIVE)
	if own_markers: _draw_status_rings(enemy)
	if enemy.data.is_elite:
		CombatDrawCache.arc(enemy, Vector2.ZERO, enemy.data.radius + 12.0, 0.0, TAU, 40, Color(1.0, 0.73, 0.24, 0.95), 4.0)
	if enemy.data.aura_radius > 0.0:
		CombatDrawCache.arc(enemy, Vector2.ZERO, enemy.data.aura_radius, 0.0, TAU, 48, Color(1.0, 0.46, 0.73, 0.45), 2.0)
	if enemy.is_enraged and not enemy.overtime_active:
		CombatDrawCache.arc(enemy, Vector2.ZERO, enemy.data.radius + 12.0, 0.0, TAU, 40, Color(1.0, 0.26, 0.23, 0.85), 4.0)
	if enemy.spatial_index == null:
		enemy.draw_circle(Vector2(0.0, enemy.data.radius * 0.7), enemy.data.radius * 0.7, Color(0.17, 0.13, 0.17, 0.17))
	if enemy.data.is_boss:
		enemy.draw_rect(Rect2(Vector2(-enemy.data.radius, enemy.data.radius + 11.0), Vector2(enemy.data.radius * 2.0, 8.0)), Color(0.18, 0.13, 0.2))
		enemy.draw_rect(Rect2(Vector2(-enemy.data.radius + 1.0, enemy.data.radius + 12.0), Vector2((enemy.data.radius * 2.0 - 2.0) * enemy.health / enemy.max_health, 6.0)), Color(0.92, 0.49, 0.25))


## Status rings drawn by an enemy itself (not registered in a spatial index).
static func _draw_status_rings(enemy: Enemy) -> void:
	enemy.affix_effects.draw_markers(enemy)
	var radius := enemy.hit_radius()
	if enemy.bleed_stacks > 0:
		CombatDrawCache.arc(enemy, Vector2.ZERO, radius + 4.0, 0.0, TAU, 24, Color(0.78, 0.25, 0.48, 0.85), 2.5 + enemy.bleed_stacks)
	if enemy.wet_time > 0.0:
		CombatDrawCache.arc(enemy, Vector2.ZERO, radius + 8.0, 0.0, TAU, 24, Color(0.36, 0.86, 1.0, 0.88), 3.0)
	if enemy.exposure_time > 0.0:
		CombatDrawCache.arc(enemy, Vector2.ZERO, radius + 6.0, 0.0, TAU, 24, Color(0.65, 1.0, 0.70, 0.8), 2.0)
	if enemy.guard_aura_time > 0.0:
		CombatDrawCache.arc(enemy, Vector2.ZERO, radius + 3.0, 0.0, TAU, 24, EnemyGuard.SHIELD_COLOR, 3.0)
	if enemy.stun_time > 0.0 or enemy.stagger_time > 0.0:
		# Shield bash: three dizzy dots above a stunned enemy; a gold ring marks a boss's Blöße.
		if enemy.stun_time > 0.0:
			var crown := Vector2(0.0, -radius - 10.0)
			for dot in 3:
				CombatDrawCache.arc(enemy, crown + Vector2(10.0 * float(dot - 1), 0.0), 3.0, 0.0, TAU, 8, Color(1.0, 0.85, 0.35, 0.95), 3.0)
		else:
			CombatDrawCache.arc(enemy, Vector2.ZERO, radius + 10.0, 0.0, TAU, 40, Color(1.0, 0.8, 0.3, 0.9), 3.0)
	if enemy.haste_time > 0.0:
		CombatDrawCache.arc(enemy, Vector2.ZERO, radius + 8.0, 0.0, TAU, 24, Color(1.0, 0.46, 0.73, 0.9), 3.0)


## The status markers of one enemy, collected into the spatial index's shared
## batch (same shapes and colors as draw(); tinted like the enemy's sprite).
static func collect_markers(enemy: Enemy, batch: CanvasShapeBatch) -> void:
	if enemy.data == null: return
	var at := enemy.position
	var tint := enemy.modulate * enemy.self_modulate
	var radius := enemy.hit_radius()
	if enemy.health > 0.0:
		for index in enemy.inflicted_statuses.size():
			var kind := int(enemy.inflicted_statuses[index]["kind"])
			var dot := at + Vector2((index - (enemy.inflicted_statuses.size() - 1) * 0.5) * 15.0, -radius - 7.0)
			batch.disc(dot, 5.0, DentiStatus.COLORS[kind] * tint)
			if kind == DentiStatus.Type.BLEED:
				batch.line(dot + Vector2(-2, 2), dot + Vector2(2, -2), Color.WHITE * tint, 2.0)
			else:
				batch.disc(dot, 2.0, Color(0.13, 0.35, 0.13) * tint)
	if enemy.dying: return
	enemy.affix_effects.collect_markers(batch, enemy, at, tint)
	if enemy.bleed_stacks > 0:
		batch.ring(at, radius + 4.0, 23, Color(0.78, 0.25, 0.48, 0.85) * tint, 2.5 + enemy.bleed_stacks)
	if enemy.wet_time > 0.0:
		batch.ring(at, radius + 8.0, 23, Color(0.36, 0.86, 1.0, 0.88) * tint, 3.0)
	if enemy.exposure_time > 0.0:
		batch.ring(at, radius + 6.0, 23, Color(0.65, 1.0, 0.70, 0.8) * tint, 2.0)
	if enemy.stun_time > 0.0:
		var crown := at + Vector2(0.0, -radius - 10.0)
		for dot in 3:
			batch.ring(crown + Vector2(10.0 * float(dot - 1), 0.0), 3.0, 7, Color(1.0, 0.85, 0.35, 0.95) * tint, 3.0)
	elif enemy.stagger_time > 0.0:
		batch.ring(at, radius + 10.0, 39, Color(1.0, 0.8, 0.3, 0.9) * tint, 3.0)
	if enemy.haste_time > 0.0:
		batch.ring(at, radius + 8.0, 23, Color(1.0, 0.46, 0.73, 0.9) * tint, 3.0)
	if enemy.guard_aura_time > 0.0 and enemy.health > 0.0:
		batch.ring(at, radius + 3.0, 23, EnemyGuard.SHIELD_COLOR * tint, 3.0)
	if enemy.role is EnemyTether and enemy.health > 0.0:
		(enemy.role as EnemyTether).collect_thread(enemy, batch)


static func warning_rays(enemy: Enemy, mode: int, count: int) -> Array[Vector2]:
	if mode != enemy.warning_ray_mode or count != enemy.warning_ray_count or enemy.special_direction != enemy.warning_ray_direction:
		enemy.warning_rays = EnemyProjectilePatterns.fan_directions(enemy.special_direction, count) if mode == EnemyData.SpecialAttack.SHOOT else EnemyProjectilePatterns.radial_directions(count, enemy.special_direction.angle() + PI)
		enemy.warning_ray_mode = mode
		enemy.warning_ray_count = count
		enemy.warning_ray_direction = enemy.special_direction
	return enemy.warning_rays


static func warning_lane_start(enemy: Enemy) -> Vector2:
	return enemy.special_direction * enemy.data.radius * 0.5 if enemy.active_special_attack == EnemyData.SpecialAttack.BOSS and enemy.boss_move == Enemy.BossMove.CHARGE else Vector2.ZERO


static func warning_lane_end(enemy: Enemy) -> Vector2:
	match enemy.active_special_attack:
		EnemyData.SpecialAttack.DASH:
			if enemy.target == null:
				return Vector2.ZERO
			return enemy.target.arena.clamp_enemy(enemy.global_position + enemy.special_direction * enemy.data.attack_speed * enemy.overtime_speed_factor() * enemy.data.attack_duration, enemy.data.radius) - enemy.global_position
		EnemyData.SpecialAttack.BOSS:
			return enemy.boss_dash_end - enemy.global_position
		EnemyData.SpecialAttack.LANE, EnemyData.SpecialAttack.SPACE_ORB:
			return enemy.special_direction.normalized() * 550.0
	return Vector2.ZERO


static func warning_lane_half_width(enemy: Enemy) -> float:
	match enemy.active_special_attack:
		EnemyData.SpecialAttack.DASH:
			return enemy.data.radius
		EnemyData.SpecialAttack.BOSS:
			return enemy.data.radius + 19.0 if enemy.boss_move == Enemy.BossMove.CHARGE else 0.0
		EnemyData.SpecialAttack.LANE:
			return enemy.data.lane_projectile_spacing * float(enemy.data.lane_projectile_count - 1) * 0.5 + 21.0
		EnemyData.SpecialAttack.SPACE_ORB:
			return enemy.data.space_orb_radius * 0.7
	return 0.0


static func draw_warning_fill(enemy: Enemy, canvas: CanvasItem, base: Transform2D = Transform2D.IDENTITY, fill_scales: PackedFloat32Array = PackedFloat32Array()) -> void:
	if enemy.special_phase != Enemy.SpecialPhase.WARNING or enemy.warning_lane_half_width() <= 0.0:
		return
	var tint := Color(1.0, 0.28, 0.18, 0.95)
	match enemy.active_special_attack:
		EnemyData.SpecialAttack.BOSS:
			tint = Color(1.0, 0.3, 0.32, 0.95)
		EnemyData.SpecialAttack.LANE:
			tint = Color(0.50, 0.88, 0.14, 0.9)
		EnemyData.SpecialAttack.SPACE_ORB:
			tint = Color(1.0, 0.43, 0.25, 0.65)
	if canvas != enemy:
		tint *= enemy.modulate * enemy.self_modulate
	var progress := 1.0 - clampf(enemy.special_timer / maxf(enemy.data.warning_time, 0.01), 0.0, 1.0)
	if enemy.active_special_attack == EnemyData.SpecialAttack.DASH or enemy.active_special_attack == EnemyData.SpecialAttack.BOSS and enemy.boss_move == Enemy.BossMove.CHARGE:
		WarningEffects.charge(canvas, enemy.warning_lane_start(), enemy.warning_lane_end(), enemy.warning_lane_half_width(), enemy.charge_aim_distance, tint, progress, base, fill_scales)
	else:
		AttackEffects.lane(canvas, enemy.warning_lane_start(), enemy.warning_lane_end(), enemy.warning_lane_half_width(), tint, progress, base, fill_scales)


static func draw_attack_visuals(enemy: Enemy, canvas: CanvasItem, base: Transform2D = Transform2D.IDENTITY, fill_scales: PackedFloat32Array = PackedFloat32Array(), draw_fill: bool = true) -> void:
	var visual_tint := enemy.modulate * enemy.self_modulate if canvas != enemy else Color.WHITE
	if draw_fill:
		enemy.draw_warning_fill(canvas, base, fill_scales)
	if enemy.special_phase == Enemy.SpecialPhase.WARNING:
		# Charge warnings are complete in the lane pass; no endpoint decoration.
		if enemy.active_special_attack == EnemyData.SpecialAttack.DASH or enemy.active_special_attack == EnemyData.SpecialAttack.BOSS and enemy.boss_move == Enemy.BossMove.CHARGE:
			return
		var warning_progress := 1.0 - clampf(enemy.special_timer / maxf(enemy.data.warning_time, 0.01), 0.0, 1.0)
		if enemy.active_special_attack == EnemyData.SpecialAttack.SHOOT:
			var shot_color := Color(DentiStatus.COLORS[int(enemy.inflicted_statuses[0]["kind"])], 0.9) if not enemy.inflicted_statuses.is_empty() else Color(enemy.data.projectile_color, 0.9)
			for ray in enemy._warning_rays(EnemyData.SpecialAttack.SHOOT, enemy._aimed_projectile_count()):
				WarningEffects.aim(canvas, ray * enemy.data.radius, ray * 150.0, shot_color * visual_tint, warning_progress, base)
			AttackEffects.warning_ring(canvas, Vector2.ZERO, enemy.data.radius + 8.0, warning_progress, shot_color * visual_tint, base)
		elif enemy.active_special_attack == EnemyData.SpecialAttack.RADIAL:
			var shot_color := Color(1.0, 0.48, 0.19, 0.9)
			for ray in enemy._warning_rays(EnemyData.SpecialAttack.RADIAL, enemy.data.radial_count):
				WarningEffects.aim(canvas, ray * enemy.data.radius, ray * 235.0, Color(shot_color, 0.3 + warning_progress * 0.35) * visual_tint, warning_progress, base)
			AttackEffects.warning_ring(canvas, Vector2.ZERO, enemy.data.radius + 9.0, warning_progress, shot_color * visual_tint, base)
		elif enemy.active_special_attack == EnemyData.SpecialAttack.LANE:
			var lane_color := Color(0.50, 0.88, 0.14, 0.9)
			AttackEffects.warning_ring(canvas, Vector2.ZERO, enemy.data.radius + 8.0, warning_progress, lane_color * visual_tint, base)
		elif enemy.active_special_attack == EnemyData.SpecialAttack.SPACE_ORB:
			var orb_color := Color(1.0, 0.43, 0.25, 0.88)
			AttackEffects.warning_ring(canvas, Vector2.ZERO, enemy.data.radius + 8.0, warning_progress, orb_color * visual_tint, base)
		else:
			draw_pulse_warning(canvas, enemy.data.attack_radius, warning_progress, visual_tint, base)
	elif enemy.special_phase == Enemy.SpecialPhase.ACTIVE and (enemy.active_special_attack == EnemyData.SpecialAttack.DASH or enemy.active_special_attack == EnemyData.SpecialAttack.BOSS and enemy.boss_move == Enemy.BossMove.CHARGE):
		AttackEffects.strip(canvas, AttackEffects.Shape.TRAIL, enemy.boss_dash_origin - enemy.global_position if enemy.data.is_boss else -enemy.special_direction * enemy.data.radius, Vector2.ZERO, 32.0 if enemy.data.is_boss else 16.0, Color(1.0, 0.72, 0.27, 0.7) * visual_tint, enemy.animation_time, base)


static func draw_pulse_warning(canvas: CanvasItem, radius: float, progress: float, tint: Color, base: Transform2D) -> void:
	AttackEffects.danger(canvas, Vector2.ZERO, radius, Color(1.0, 0.34, 0.29, 0.8 + progress * 0.2) * tint, progress, base)
	AttackEffects.warning_ring(canvas, Vector2.ZERO, radius - 8.0, progress, Color(1.0, 0.72, 0.27) * tint, base)
