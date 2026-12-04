class_name RunSaveData
extends RefCounted

const DICTIONARIES := ["player", "items", "relics", "telemetry", "rewards", "story", "weapon_mastery", "meta_progress", "boss_stage_rewards", "poison_build", "talents", "class_combat"]
const ARRAYS := ["weapons", "owned_weapons", "enemies", "loot", "acid", "offers", "weapon_runtime", "player_projectiles", "upgrades", "horde_waves", "burst_times", "elite_times", "elite_counts", "new_fusion_discoveries"]
const RECORD_ARRAYS := ["weapons", "enemies", "loot", "acid", "weapon_runtime", "player_projectiles"]


static func normalize(value: Variant) -> Dictionary:
	if not value is Dictionary or not value.has("wave") or not value.get("player") is Dictionary or not _valid_values(value):
		return {}
	for key in DICTIONARIES:
		if value.has(key) and not value[key] is Dictionary:
			return {}
	for key in ARRAYS:
		if value.has(key) and not value[key] is Array:
			return {}
	for key in RECORD_ARRAYS:
		for entry in value.get(key, []):
			if not entry is Dictionary:
				return {}
	var result: Dictionary = value.duplicate(true)
	TalentProgression.migrate(result)
	if not _valid_structure(result):
		return {}
	for section in ["stats", "presentation", "status_effects", "dash"]:
		if result.player.has(section) and not result.player[section] is Dictionary:
			return {}
	for key in ["offers", "upgrades"]:
		for entry in result.get(key, []):
			if not entry is Dictionary and not entry is String:
				return {}
	for offer in result.get("offers", []):
		if offer is Dictionary and offer.has("id"):
			offer.id = weapon_id(str(offer.id))
	for upgrade in result.get("upgrades", []):
		if upgrade is Dictionary and upgrade.has("stat"):
			upgrade.stat = {"move_speed": "speed_bonus", "attack_interval": "attack_speed", "damage": "damage_bonus"}.get(str(upgrade.stat), str(upgrade.stat))
	return result


static func weapon_id(id: String) -> String:
	return {"floss": "floss_whip", "drill": "turbo_drill"}.get(id, id)


static func _valid_values(value: Variant) -> bool:
	if value is float:
		return is_finite(value)
	if value is Dictionary:
		for child in value.values():
			if not _valid_values(child):
				return false
	elif value is Array:
		for child in value:
			if not _valid_values(child):
				return false
	return true


static func _numeric_values(value: Dictionary) -> bool:
	for entry in value.values():
		if not entry is int and not entry is float:
			return false
	return true


static func _containers(value: Dictionary, dictionaries: Array, arrays: Array) -> bool:
	for key in dictionaries:
		if value.has(key) and not value[key] is Dictionary:
			return false
	for key in arrays:
		if value.has(key) and not value[key] is Array:
			return false
	return true


static func _valid_structure(value: Dictionary) -> bool:
	var poison_build: Dictionary = value.get("poison_build", {})
	if not _containers(poison_build, [], ["depots"]): return false
	for index in poison_build.get("depots", []):
		if not (index is int or index is float): return false
	for key in ["previous", "window"]:
		if poison_build.has(key) and not (poison_build[key] is int or poison_build[key] is float): return false
	var boss_rewards: Dictionary = value.get("boss_stage_rewards", {})
	for key in ["version", "phase_mask", "xp_released", "xp_budget"]:
		if boss_rewards.has(key) and not (boss_rewards[key] is int or boss_rewards[key] is float): return false
	if boss_rewards.has("paid") and not boss_rewards.paid is bool: return false
	if boss_rewards.has("legacy_credit") and not boss_rewards.legacy_credit is bool: return false
	# Check container contracts before passing JSON values to typed subsystem APIs.
	var mastery: Dictionary = value.get("weapon_mastery", {})
	if not _containers(mastery, [], ["earned", "pending", "unlocks", "pending_unlocks"]): return false
	if not _containers(value.get("meta_progress", {}), ["pending", "weapon_kills", "run_weapon_kills", "stat_sums", "stat_bests", "run_counts"], ["unlocks", "pending_unlocks", "rank_ups", "pending_rank_ups", "achievements", "pending_achievements", "touched_stats"]): return false
	if mastery.has("eligible") and not mastery.eligible is bool: return false
	if mastery.has("starter_id") and not mastery.starter_id is String: return false
	for id in value.get("new_fusion_discoveries", []):
		if not id is String: return false
	var player: Dictionary = value.player
	if not _containers(player, ["class_state"], []) or not ClassCatalog.valid_state(player.get("class_state", {})): return false
	var profile := ClassCatalog.by_id(StringName(str(player.get("class_state", {}).get("id", "good_old_molar"))))
	if not TalentProgression.valid(value.get("talents", {}), profile): return false
	var talent_state: Dictionary = value.get("talents", {})
	if talent_state.get("enabled", false):
		var pending_value: Variant = value.get("rewards", {}).get("pending_levels", 0)
		var level_value: Variant = value.get("level", 1)
		if not (pending_value is int or pending_value is float) or not (level_value is int or level_value is float): return false
		var carry_value: Variant = value.get("rewards", {}).get("carry_levels", 0)
		if not (carry_value is int or carry_value is float) or float(carry_value) < 0: return false
		var pending := int(pending_value)
		if int(talent_state.spent) + pending + int(carry_value) > int(value.get("level", 1)) - 1: return false
		var hub_value: Variant = value.get("rewards", {}).get("hub_enabled", false)
		if hub_value is bool and hub_value:
			# Hub runs keep rolled grades for open points across waves; new levels
			# are rolled only when the talent tree opens again.
			if talent_state.tiers.size() > pending + int(carry_value): return false
		elif not talent_state.tiers.is_empty() and talent_state.tiers.size() != pending: return false
	if not ClassCombatEffects.valid(value.get("class_combat", {})): return false
	for entry in value.get("weapons", []):
		var weapon := WeaponCatalog.by_id(StringName(weapon_id(str(entry.get("id", "")))))
		if weapon != null and not WeaponEligibility.allowed(weapon, profile): return false
	if not _containers(player, ["dash"], []): return false
	var dash: Dictionary = player.get("dash", {})
	if not _containers(dash, [], ["direction", "last_direction"]): return false
	for key in ["direction", "last_direction"]:
		if dash.has(key):
			if dash[key].size() != 2: return false
			for coordinate in dash[key]:
				if not (coordinate is float or coordinate is int): return false
	for key in ["charge", "cooldown", "recovery", "remaining"]:
		if dash.has(key) and not (dash[key] is float or dash[key] is int): return false
	if not _containers(player, ["stats", "presentation", "status_effects"], ["position"]) or not _numeric_values(player.get("stats", {})):
		return false
	for state in player.get("status_effects", {}).values():
		if not state is Dictionary or not _numeric_values(state):
			return false
	var items: Dictionary = value.get("items", {})
	if not _containers(items, ["owned", "cooldowns"], ["puddles"]) or not _numeric_values(items.get("owned", {})) or not _numeric_values(items.get("cooldowns", {})):
		return false
	for puddle in items.get("puddles", []):
		if not puddle is Dictionary or not _numeric_values(puddle):
			return false
	var rewards: Dictionary = value.get("rewards", {})
	if not _containers(rewards, ["weapon_upgrades", "upgrade_income"], ["pending_chests", "pending_relics"]) or not _containers(value.get("relics", {}), [], ["owned"]):
		return false
	var income: Dictionary = rewards.get("upgrade_income", {}).duplicate()
	if income.has("resolved") and not income.resolved is bool: return false
	income.erase("resolved")
	if not _numeric_values(income): return false
	var weapon_upgrades: Dictionary = rewards.get("weapon_upgrades", {})
	if not _containers(weapon_upgrades, ["cursor"], ["actions"]): return false
	if _invalid_upgrade_metadata(weapon_upgrades): return false
	if weapon_upgrades.has("points") and not (weapon_upgrades.points is int or weapon_upgrades.points is float): return false
	for action in weapon_upgrades.get("actions", []):
		if not action is Dictionary: return false
	for chest in rewards.get("pending_chests", []):
		if not chest is Dictionary or not _containers(chest, [], ["choices"]):
			return false
	var telemetry: Dictionary = value.get("telemetry", {})
	var metric_maps := ["status_damage", "status_applications", "wave_status_damage", "wave_status_applications", "weapon_damage", "proc_damage", "wave_weapon_damage", "wave_proc_damage", "enchantment_support", "wave_enchantment_support", "wave_gold_sources", "wave_shop_spending", "goblin_stats", "wave_goblin_stats"]
	if not _containers(telemetry, metric_maps + ["wave_build"], ["wave_history", "damage_events", "kill_events", "taken_events"]):
		return false
	for key in metric_maps:
		if not _numeric_values(telemetry.get(key, {})):
			return false
	for key in ["weapons", "offers", "player_projectiles"]:
		for entry in value.get(key, []):
			if entry is Dictionary and not _containers(entry, ["rolls", "upgrades"], ["affixes", "hits", "orbit_hits"]):
				return false
	for entry in value.get("player_projectiles", []):
		for key in ["id", "x", "y", "dx", "dy", "damage"]:
			if not entry.has(key):
				return false
	for entry in value.get("weapon_runtime", []):
		if not _containers(entry, ["motion"], []):
			return false
		var motion: Dictionary = entry.get("motion", {})
		for key in ["contact_hits", "contact_limit"]:
			if motion.has(key) and not (motion[key] is float or motion[key] is int): return false
		if motion.has("primary_contact"):
			if not motion.primary_contact is Array or motion.primary_contact.size() != 2: return false
			for coordinate in motion.primary_contact:
				if not (coordinate is float or coordinate is int): return false
	for entry in value.get("enemies", []):
		if entry.has("boss_objective_owner") and not (entry.boss_objective_owner is int or entry.boss_objective_owner is float): return false
		if entry.has("boss_objective_slot") and not (entry.boss_objective_slot is int or entry.boss_objective_slot is float): return false
		if not _containers(entry, ["loot_goblin"], []): return false
		var goblin: Dictionary = entry.get("loot_goblin", {})
		if not _containers(goblin, ["capsule"], ["destination"]): return false
		var capsule: Dictionary = goblin.get("capsule", {})
		if not _containers(capsule, [], ["options"]): return false
		for option in capsule.get("options", []):
			if not option is Dictionary: return false
			for key in ["rarity", "damage"]:
				if option.has(key) and not (option[key] is float or option[key] is int): return false
		if goblin.has("destination"):
			if goblin.destination.size() != 2: return false
			for coordinate in goblin.destination:
				if not (coordinate is float or coordinate is int): return false
		for key in ["carried", "state", "state_time", "sprint_time", "plan_time", "motion_time", "facing", "grab_time", "grab_animation_time"]:
			if goblin.has(key) and not (goblin[key] is float or goblin[key] is int): return false
		if not _containers(entry, ["caramel"], []): return false
		if not _containers(entry, ["acid_king"], []): return false
		if not AcidKingSnapshot.valid(entry.get("acid_king", {})): return false
		if not _containers(entry, ["crown_court"], []): return false
		if not CrownCourtSnapshot.valid(entry.get("crown_court", {})): return false
		if not ImperialVassal.valid(entry.get("imperial_vassal", {})): return false
		if not CaramelEnforcer.valid(entry.get("caramel_enforcer", {})): return false
		if not AcidCollector.valid(entry.get("acid_collector", {})): return false
		var caramel: Dictionary = entry.get("caramel", {})
		if not CaramelBodyguard.valid(caramel.get("bodyguard", {})): return false
		if not CaramelOverload.valid(caramel.get("overload", {})): return false
		if not CaramelBombVolley.valid(caramel.get("bombs", [])): return false
		if not _containers(caramel, [], ["origin", "destination", "splash_at", "pools", "aim", "rush_origin", "rush_end", "rays", "hearts"]): return false
		for key in ["origin", "destination", "splash_at", "aim", "rush_origin", "rush_end"]:
			if caramel.has(key):
				if caramel[key].size() != 2: return false
				for coordinate in caramel[key]:
					if not (coordinate is float or coordinate is int): return false
		for key in ["version", "state", "remaining", "elapsed", "throw_index", "count", "cycle", "splash_remaining", "attack_kind", "salvo_index", "salvo_count"]:
			if caramel.has(key) and not (caramel[key] is float or caramel[key] is int): return false
		if caramel.has("rush_hit") and not caramel.rush_hit is bool: return false
		for ray in caramel.get("rays", []):
			if not ray is Array or ray.size() != 2: return false
			for coordinate in ray:
				if not (coordinate is float or coordinate is int): return false
		for heart in caramel.get("hearts", []):
			if not heart is Dictionary or not _containers(heart, [], ["position", "velocity"]): return false
			for key in ["position", "velocity"]:
				if not heart.get(key) is Array or heart[key].size() != 2: return false
				for coordinate in heart[key]:
					if not (coordinate is float or coordinate is int): return false
			for key in ["life", "damage"]:
				if not (heart.get(key) is float or heart.get(key) is int): return false
			if heart.has("source") and not heart.source is String: return false
		for pool in caramel.get("pools", []):
			if not pool is Dictionary or not _containers(pool, [], ["position"]): return false
			if not pool.get("position") is Array or pool.position.size() != 2: return false
			for coordinate in pool.position:
				if not (coordinate is float or coordinate is int): return false
			if not (pool.get("life") is float or pool.get("life") is int): return false
		if not _containers(entry, ["cloak"], []): return false
		var cloak: Dictionary = entry.get("cloak", {})
		if not _containers(cloak, [], ["origin", "direction"]): return false
		for key in ["origin", "direction"]:
			if cloak.has(key):
				if cloak[key].size() != 2: return false
				for coordinate in cloak[key]:
					if not (coordinate is float or coordinate is int): return false
		for key in ["version", "state", "remaining", "elapsed", "strike_index", "count", "hit_mask", "cycle", "variant", "half_angle"]:
			if cloak.has(key) and not (cloak[key] is float or cloak[key] is int): return false
		if not _containers(entry, ["pillow"], []): return false
		var pillow: Dictionary = entry.get("pillow", {})
		if not _containers(pillow, [], ["origin", "forward"]): return false
		for key in ["origin", "forward"]:
			if pillow.has(key):
				if pillow[key].size() != 2: return false
				for coordinate in pillow[key]:
					if not (coordinate is float or coordinate is int): return false
		for key in ["elapsed", "cooldown", "second_offset", "count", "cycle", "hit_mask"]:
			if pillow.has(key) and not (pillow[key] is float or pillow[key] is int): return false
		if pillow.has("active") and not pillow.active is bool: return false
		if not _containers(entry, ["affix_effects"], ["position", "direction", "boss_dash_end", "boss_dash_origin", "inflicted_statuses"]):
			return false
		var affix: Dictionary = entry.get("affix_effects", {})
		if not _containers(affix, ["depot"], []): return false
		var depot: Dictionary = affix.get("depot", {})
		if not _containers(depot, [], ["ticks"]): return false
		for amount in depot.get("ticks", []):
			if not (amount is float or amount is int): return false
		for key in ["remaining", "target_lock", "nerve_time", "nerve_lock", "origin_range"]:
			if depot.has(key) and not (depot[key] is float or depot[key] is int): return false
	for entry in value.get("loot", []):
		if not _containers(entry, ["reward_data"], ["position"]):
			return false
	for entry in value.get("acid", []):
		if not _containers(entry, [], ["position", "direction", "inflicted_statuses"]):
			return false
	return _valid_scalars(value)


static func _valid_scalars(value: Variant, field: String = "") -> bool:
	# These fields are numeric maps or arrays; other primitive fields may be bools/IDs.
	const NUMBER_ARRAYS := ["position", "direction", "boss_dash_end", "boss_dash_origin", "horde_waves", "burst_times", "elite_times", "elite_counts", "hits", "orbit_hits", "kill_events"]
	const NUMBER_FIELDS := ["wave", "xp", "xp_goal", "level", "coins", "duration", "remaining", "spawn_cooldown", "burst_index", "elite_index", "elite_time", "reroll_cost", "tier", "price", "invested_coins", "affix_slots", "x", "y", "dx", "dy", "damage", "health", "timer", "phase", "boss_move", "cooldown", "focus_target", "focus_hits", "focus_time", "crit_cycle_progress", "pending_levels", "level_rerolls", "shop_rerolls", "step", "scrap_coins", "charge_aim_distance", "contact_timer"]
	if field in NUMBER_ARRAYS:
		if not value is Array:
			return false
		for entry in value:
			if not entry is int and not entry is float:
				return false
		return true
	if field in NUMBER_FIELDS:
		return value is int or value is float
	if value is Dictionary:
		for key in value:
			if not _valid_scalars(value[key], str(key)):
				return false
	elif value is Array:
		for entry in value:
			if not _valid_scalars(entry):
				return false
	return true


static func _invalid_upgrade_metadata(value: Dictionary) -> bool:
	if value.has("economy_version") and not (value.economy_version is int or value.economy_version is float): return true
	for action in value.get("actions", []):
		if action is Dictionary:
			for key in ["cost", "coins", "from_mk"]:
				if action.has(key) and not (action[key] is int or action[key] is float): return true
	return false
