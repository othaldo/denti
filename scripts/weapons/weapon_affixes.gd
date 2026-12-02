class_name WeaponAffixes
extends RefCounted

const MAX_SLOTS := 4
const SLOT_CHANCE := 0.20
const MAX_RANK := 3
const LEGENDARY_BONUS := 2.0
const MK_CHANCE := 0.025
const CHEST_ID := &"weapon_affix"
const ALL: Array[WeaponAffixData] = [
	preload("res://data/affixes/fire.tres"), preload("res://data/affixes/ice.tres"),
	preload("res://data/affixes/poison.tres"), preload("res://data/affixes/bleed.tres"),
	preload("res://data/affixes/electric.tres"),
	preload("res://data/affixes/range.tres"), preload("res://data/affixes/tempo.tres"),
	preload("res://data/affixes/wet.tres"), preload("res://data/affixes/holy.tres"), preload("res://data/affixes/leech.tres"),
	preload("res://data/affixes/crit.tres"), preload("res://data/affixes/crit_damage.tres"), preload("res://data/affixes/knockback.tres"),
]


static var _by_id: Dictionary[StringName, WeaponAffixData] = {}


static func by_id(id: StringName) -> WeaponAffixData:
	if _by_id.is_empty():
		for affix in ALL:
			_by_id[affix.id] = affix
	return _by_id.get(id)


static func element(values: Array[Dictionary]) -> StringName:
	# Old mixed-element saves retain all their investments. Their strongest
	# element supplies the identity; new choices cannot add another element.
	var strongest: Dictionary = {}
	for entry in values:
		var definition := by_id(StringName(entry.id))
		if definition == null or not definition.elemental: continue
		if strongest.is_empty() or nominal(entry) > nominal(strongest): strongest = entry
	return StringName(strongest.id) if not strongest.is_empty() else &""


static func sanitize(values: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for value in values:
		if not value is Dictionary or by_id(StringName(str(value.get("id", "")))) == null:
			continue
		var damage := float(value.get("damage", 0.0))
		if not is_finite(damage) or damage <= 0.0:
			continue
		var entry := {"id": str(value.id), "damage": damage, "rarity": clampi(int(value.get("rarity", 1)), 1, 4), "stacks": maxi(int(value.get("stacks", 1)), 1), "rank": clampi(int(value.get("rank", 1)), 1, MAX_RANK), "bonus": maxf(float(value.get("bonus", 0)), 0), "progress": clampf(float(value.get("progress", 0)), 0, 0.999999)}
		if value.has("level"):
			entry["level"] = clampi(int(value.level), 1, WeaponUpgrades.LEVEL_LIMIT)
			var floor_value := float(value.get("legacy_floor", 0))
			entry["legacy_floor"] = maxf(floor_value, 0) if is_finite(floor_value) else 0.0
		var index := find(result, StringName(entry.id))
		if index >= 0:
			result[index] = merge_entries(result[index], entry)
		elif result.size() < MAX_SLOTS:
			result.append(entry)
	return result


static func find(values: Array[Dictionary], id: StringName) -> int:
	for index in values.size():
		if StringName(values[index].id) == id:
			return index
	return -1


static func rank_damage(id: StringName, rarity: int, rank: int = 1) -> float:
	return by_id(id).damage_steps[(clampi(rarity, 1, 4) - 1) * MAX_RANK + clampi(rank, 1, MAX_RANK) - 1]


static func progress_weight(current: Dictionary, option: Dictionary) -> float:
	return pow(0.5, maxi(int(current.rarity) - int(option.rarity), 0))


static func nominal(value: Dictionary) -> float:
	if value.has("level"):
		return WeaponUpgrades.step(by_id(StringName(value.id)), WeaponUpgrades.level(value))
	var rarity := int(value.get("rarity", 1))
	var rank := int(value.get("rank", 1))
	var base := rank_damage(StringName(value.id), rarity, rank) + float(value.get("bonus", 0))
	var next := rank_damage(StringName(value.id), rarity, rank + 1) if rank < MAX_RANK else (rank_damage(StringName(value.id), rarity + 1) if rarity < 4 else base + LEGENDARY_BONUS)
	return lerpf(base, next, float(value.get("progress", 0)))


static func upgraded(current: Dictionary, option: Dictionary) -> Dictionary:
	var result := current.duplicate(true)
	var before := nominal(current)
	if int(option.rarity) > int(current.rarity):
		result.rarity = int(option.rarity)
		result["rank"] = 1
		result["progress"] = 0.0
	else:
		result["progress"] = float(result.get("progress", 0)) + progress_weight(current, option) * float(option.get("weight", 1))
		while float(result.progress) >= 1.0:
			result.progress -= 1.0
			if int(result.get("rank", 1)) < MAX_RANK:
				result["rank"] = int(result.get("rank", 1)) + 1
			elif int(result.rarity) < 4:
				result.rarity += 1
				result["rank"] = 1
			else:
				result["bonus"] = float(result.get("bonus", 0)) + LEGENDARY_BONUS
	result.stacks = int(result.get("stacks", 1)) + 1
	result.damage = float(current.damage) + maxf(nominal(result) - before, 0.0)
	return result


static func merge_entries(first: Dictionary, second: Dictionary) -> Dictionary:
	if first.has("level") or second.has("level"):
		return {"id": str(first.id), "level": mini(WeaponUpgrades.level(first) + WeaponUpgrades.level(second), WeaponUpgrades.LEVEL_LIMIT),
			"damage": maxf(float(first.damage), float(second.damage)), "rarity": 1, "rank": 1, "progress": 0.0, "bonus": 0.0,
			"stacks": int(first.get("stacks", 1)) + int(second.get("stacks", 1)),
			"legacy_floor": maxf(float(first.get("legacy_floor", 0)) if first.has("level") else float(first.damage), float(second.get("legacy_floor", 0)) if second.has("level") else float(second.damage))}
	var primary := first if int(first.rarity) >= int(second.rarity) else second
	var other := second if primary == first else first
	var result := primary.duplicate(true)
	for contribution in int(other.get("rank", 1)):
		result = upgraded(result, other)
	if float(other.get("progress", 0)) > 0:
		var partial := other.duplicate(true)
		partial["weight"] = float(other.progress)
		result = upgraded(result, partial)
	result["bonus"] = float(result.get("bonus", 0)) + float(other.get("bonus", 0))
	result.damage += float(other.get("bonus", 0))
	result.damage = maxf(float(result.damage), maxf(float(first.damage), float(second.damage)))
	result.stacks = int(first.get("stacks", 1)) + int(second.get("stacks", 1))
	return result


static func roll_chest(wave: int, luck: float, loadout: WeaponLoadout, golden: bool = false, rng: RandomNumberGenerator = null) -> Dictionary:
	var random := rng if rng != null else RandomNumberGenerator.new()
	if rng == null:
		random.randomize()
	var pool: Array[StringName] = []
	for affix in ALL:
		pool.append(affix.id)
	var options: Array[Dictionary] = []
	# Reserve one useful matching effect before choosing the other two types.
	var matches: Array[Dictionary] = []
	for weapon in loadout.equipped():
		for affix in weapon.affixes:
			matches.append(affix)
	var matching: Dictionary = matches[random.randi_range(0, matches.size() - 1)] if not matches.is_empty() else {}
	for index in 3:
		var tier := maxi(DentiRarity.roll(wave + (4 if golden else 0), luck, random), 2 if golden else 1)
		var kind := StringName(matching.id) if index == 0 and not matching.is_empty() else pool[random.randi_range(0, pool.size() - 1)]
		if index == 0 and not matching.is_empty():
			tier = maxi(tier, int(matching.rarity))
		pool.erase(kind)
		options.append({"id": str(kind), "rarity": tier, "damage": rank_damage(kind, tier)})
	var can_upgrade := false
	for weapon in loadout.equipped():
		can_upgrade = can_upgrade or weapon.tier >= 4
	var can_unlock := false
	for weapon in loadout.equipped():
		can_unlock = can_unlock or weapon.affix_slots < MAX_SLOTS
	if can_unlock and wave >= 2 and random.randf() < SLOT_CHANCE:
		options[2] = {"id": "slot", "rarity": 3, "damage": 0.0}
	if wave >= 8 and can_upgrade and random.randf() < MK_CHANCE * (1.0 + minf(maxf(luck, 0) / 100.0, 0.6)):
		options[2] = {"id": "mk", "rarity": 4, "damage": 0.0}
	return {"kind": "affix", "options": options, "golden": golden, "scrap_coins": 5 + wave / 2 + (5 if golden else 0)}


static func sanitize_chest(value: Dictionary) -> Dictionary:
	if value.get("kind", "") == WeaponUpgrades.KIND:
		return {"kind": WeaponUpgrades.KIND, "points": WeaponUpgrades.POINTS_PER_CAPSULE, "golden": bool(value.get("golden", false)), "scrap_coins": maxi(int(value.get("scrap_coins", 1)), 1)}
	if value.get("kind", "") != "affix":
		return {}
	var options: Array[Dictionary] = []
	var seen: Array[String] = []
	for option in value.get("options", []):
		if not option is Dictionary:
			continue
		var id := str(option.get("id", ""))
		var damage := float(option.get("damage", 0.0))
		if id in seen or (id not in ["slot", "mk"] and (by_id(StringName(id)) == null or not is_finite(damage) or damage <= 0.0)):
			continue
		seen.append(id)
		options.append({"id": id, "rarity": clampi(int(option.get("rarity", 1)), 1, 4), "damage": 0.0 if id in ["slot", "mk"] else damage})
	if options.size() != 3:
		return {}
	return {"kind": "affix", "options": options, "golden": bool(value.get("golden", false)), "scrap_coins": maxi(int(value.get("scrap_coins", 1)), 1),
		"target_uid": str(value.get("target_uid", "")), "replace": int(value.get("replace", -1))}


static func can_apply(weapon: WeaponInstance, option: Dictionary, replace: int = -1) -> bool:
	if option.get("id", "") == "slot":
		return weapon.affix_slots < MAX_SLOTS
	if option.get("id", "") == "mk":
		return weapon.tier >= 4
	if by_id(StringName(str(option.get("id", "")))) == null or float(option.get("damage", 0.0)) <= 0.0:
		return false
	var index := find(weapon.affixes, StringName(option.id))
	if index >= 0:
		return true
	return weapon.affixes.size() < weapon.affix_slots or replace >= 0 and replace < weapon.affixes.size()


static func apply(weapon: WeaponInstance, option: Dictionary, replace: int = -1) -> bool:
	if not can_apply(weapon, option, replace):
		return false
	if option.id == "slot":
		weapon.affix_slots += 1
		return true
	if option.id == "mk":
		var upgrades := weapon.data.chest_upgrades.duplicate(true)
		if upgrades.has("mk_points"):
			upgrades["mk_legacy"] = int(upgrades.get("mk_legacy", 0)) + 1
		upgrades["mk"] = int(upgrades.get("mk", 0)) + 1
		weapon.data = WeaponRolls.resolve(weapon.data, weapon.data.rolls, upgrades)
		weapon.refresh_affix_stats()
		return true
	var index := find(weapon.affixes, StringName(option.id))
	if index >= 0:
		weapon.affixes[index] = upgraded(weapon.affixes[index], option)
	else:
		var entry := {"id": str(option.id), "damage": rank_damage(StringName(option.id), int(option.rarity)), "rarity": int(option.rarity), "rank": 1, "bonus": 0.0, "stacks": 1}
		if weapon.affixes.size() < weapon.affix_slots:
			weapon.affixes.append(entry)
		else:
			weapon.affixes[replace] = entry
	weapon.refresh_affix_stats()
	if weapon.get_parent() is WeaponLoadout:
		weapon.get_parent().prepare_projectile_visuals()
	return true


static func damage_for(value: float, data: WeaponData, stats: PlayerStats = null) -> float:
	# Slow heavy weapons receive larger additions; Mk and crit do not multiply affixes.
	var template := WeaponCatalog.by_id(data.id)
	var interval := template.interval if template != null else data.interval
	var raw := value * pow(interval / PlayerStats.BASE_ATTACK_INTERVAL, 0.65)
	return stats.scale_damage(raw) if stats != null else raw


static func packets(values: Array[Dictionary], data: WeaponData, stats: PlayerStats, factor: float = 1.0) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for affix in values:
		var definition := by_id(StringName(affix.id))
		if definition.stat_key != &"" or definition.effect_kind != "damage":
			continue
		var scaled := damage_for(float(affix.damage), data, stats)
		result.append({"id": str(affix.id), "damage": scaled * definition.damage_factor * factor})
	return result


static func effect_damage(value: float, kind: StringName, data: WeaponData, stats: PlayerStats = null) -> float:
	return damage_for(value, data, stats) * by_id(kind).damage_factor


static func utility_value(affix: Dictionary, roots: int = 1) -> float:
	var data := by_id(StringName(affix.id))
	var weight := maxi(roots, 1) if data.effect_kind == "leech" else 1
	var value := data.utility_base + float(affix.damage) * data.utility_scale
	if data.utility_soft_threshold > 0 and value > data.utility_soft_threshold:
		value = data.utility_soft_threshold + (value - data.utility_soft_threshold) * data.utility_soft_factor
	return minf(value, data.utility_cap) * weight
