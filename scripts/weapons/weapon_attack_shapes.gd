class_name WeaponAttackShapes
extends RefCounted


static func contains(weapon: WeaponData, tier: int, origin: Vector2, direction: Vector2, target: Vector2, radius: float) -> bool:
	var offset := target - origin
	var reach := weapon.range_at_tier(tier)
	if offset.length_squared() > (reach + radius) * (reach + radius):
		return false
	match weapon.attack_mode:
		&"thrust", &"beam_line":
			var closest := Geometry2D.get_closest_point_to_segment(target, origin, origin + direction * reach)
			var hit_radius := weapon.attack_width * 0.5 + radius
			return closest.distance_squared_to(target) <= hit_radius * hit_radius
		&"cone", &"sweep", &"bash":
			# Include enemy circles touching a cone edge; large bosses stay hittable.
			var distance := offset.length()
			if distance <= radius:
				return true
			var allowance := asin(clampf(radius / distance, 0.0, 1.0))
			return absf(direction.angle_to(offset)) <= deg_to_rad(weapon.arc_degrees * 0.5) + allowance
	return true


static func hit(enemy: Enemy, weapon: WeaponData, tier: int, damage: float, critical: bool, items: ItemInventory, direction: Vector2, affixes: Array[Dictionary] = [], affix_factor: float = 1.0, show_impact: bool = true, source_uid: String = "", procs: bool = true) -> float:
	if enemy.health <= 0.0:
		return 0.0
	var hit_at := enemy.global_position
	var value := items.modify_damage(enemy, weapon, damage) if items != null else damage
	var was_chilled := enemy.chill_time > 0
	var additions: Array[Dictionary] = []
	if procs and items != null and not affixes.is_empty():
		additions = WeaponEnchantmentEffects.packets(items.effect_context, enemy, weapon, affixes, affix_factor)
	var dealt := enemy.take_damage(weapon.damage_against(enemy, value, tier), weapon, critical, &"", additions, direction, procs)
	# Wachstum: only the hit that kills counts, credited to the exact instance.
	if dealt > 0.0 and enemy.health <= 0.0 and weapon.growth_stat != &"" and items != null and not source_uid.is_empty():
		var source := items.player.loadout.by_uid(source_uid)
		if source != null: source.credit_final_blow(hit_at)
	if show_impact and dealt > 0:
		ElementImpactBatch.emit_from(enemy, WeaponElementVisuals.element(weapon, affixes), hit_at, direction, clampf(enemy.data.radius * 1.15, 27, 52))
	# procs = false (proc coefficient 0): damage, impact and kill credit only,
	# no enchantment packets, class or item/relic on-hit effects.
	if procs and items != null:
		items.player.class_combat.after_hit(items.effect_context, enemy, weapon, tier, dealt)
		items.player.notify_weapon_hit(enemy, weapon, dealt)
		WeaponEnchantmentEffects.after_hit(items.effect_context, enemy, weapon, affixes, critical, dealt, affix_factor, was_chilled, source_uid, tier)
	if enemy.health > 0.0:
		# Weapons without knockback (Leiter) skip the move and arena clamp.
		var push := weapon.knockback_at_tier(tier)
		if push != 0.0: enemy.apply_push(direction * push)
	return dealt
