class_name WeaponCatalog
extends RefCounted

const ALL: Array[WeaponData] = [
	preload("res://data/weapons/magic_toothbrush.tres"),
	preload("res://data/weapons/turbo_drill.tres"),
	preload("res://data/weapons/floss_whip.tres"),
	preload("res://data/weapons/water_jet.tres"),
	preload("res://data/weapons/crown_launcher.tres"),
	preload("res://data/weapons/enamel_mirror.tres"),
	preload("res://data/weapons/plaque_scaler.tres"),
	preload("res://data/weapons/mouthwash_mortar.tres"),
	preload("res://data/weapons/toothpick_spear.tres"),
	preload("res://data/weapons/cavity_grinder.tres"),
	preload("res://data/weapons/interdental_brush.tres"),
	preload("res://data/weapons/fluoride_sprayer.tres"),
	preload("res://data/weapons/water_turbine.tres"),
	preload("res://data/weapons/uv_lamp.tres"),
	preload("res://data/weapons/amalgam_slingshot.tres"),
	preload("res://data/weapons/floss_garrote.tres"),
	preload("res://data/weapons/prophylaxis_polisher.tres"),
	preload("res://data/weapons/fluoride_rocket.tres"),
	preload("res://data/weapons/enamel_shield.tres"),
	preload("res://data/weapons/tartar_spike_shield.tres"),
	preload("res://data/weapons/mouth_mirror_shield.tres"),
	preload("res://data/weapons/cotton_roll_shield.tres"),
	preload("res://data/weapons/crown_shield.tres"),
	preload("res://data/weapons/rubber_dam_shield.tres"),
	preload("res://data/weapons/mouthguard_shield.tres"),
	preload("res://data/weapons/teething_knuckle.tres"),
	preload("res://data/weapons/sonic_toothbrush.tres"),
	preload("res://data/weapons/gold_tooth_dispenser.tres"),
	preload("res://data/weapons/pulp_tester.tres"),
	preload("res://data/weapons/ion_brush.tres"),
	preload("res://data/weapons/electrotome.tres"),
	preload("res://data/weapons/apex_locator.tres"),
	preload("res://data/weapons/iontophoresis.tres"),
	preload("res://data/weapons/ball_lightning.tres"),
	preload("res://data/weapons/gold_electrode.tres"),
	preload("res://data/weapons/fizz_battery.tres"),
]

# Compatibility alias: starters always follow the regular catalog, never evolutions.
const STARTERS: Array[WeaponData] = ALL
const EXTRACTION_STAFF: WeaponData = preload("res://data/weapons/extraction_staff.tres")
const PLANTING_STAFF: WeaponData = preload("res://data/weapons/planting_staff.tres")
## Exclusive class weapons outside the regular catalog.
const CLASS_WEAPONS: Array[WeaponData] = [EXTRACTION_STAFF, PLANTING_STAFF]


static func is_starter(weapon: WeaponData) -> bool:
	return weapon in ALL or weapon in CLASS_WEAPONS


static func starters_for(profile: PlayerClassData) -> Array[WeaponData]:
	return by_family(ALL) if profile == null or profile.exclusive_weapon_id == &"" else [by_id(profile.exclusive_weapon_id)]


## Family order for pickers: close contact, reach, ranged, shields, conductors.
const FAMILY_ORDER: Array[StringName] = [&"contact", &"reach", &"ranged", &"shield", &"conductor"]


static func family_rank(weapon: WeaponData) -> int:
	if weapon.guard_arc_degrees > 0.0: return FAMILY_ORDER.find(&"shield")
	for index in FAMILY_ORDER.size():
		if FAMILY_ORDER[index] in weapon.class_roles: return index
	return FAMILY_ORDER.size()


## Weapons grouped by family; inside a family 1-Wurzel weapons first, then by
## price, so simple, cheap weapons lead each group.
static func by_family(weapons: Array[WeaponData]) -> Array[WeaponData]:
	var result := weapons.duplicate()
	result.sort_custom(func(a: WeaponData, b: WeaponData) -> bool:
		var keys_a := [family_rank(a), a.hands, a.price, a.display_name]
		var keys_b := [family_rank(b), b.hands, b.price, b.display_name]
		for index in keys_a.size():
			if keys_a[index] != keys_b[index]: return keys_a[index] < keys_b[index]
		return false)
	return result


static var _by_id: Dictionary[StringName, WeaponData] = {}


static func by_id(id: StringName) -> WeaponData:
	if _by_id.is_empty():
		for weapon in ALL:
			_by_id[weapon.id] = weapon
		for weapon in CLASS_WEAPONS:
			_by_id[weapon.id] = weapon
	if _by_id.has(id): return _by_id[id]
	return WeaponEvolutions.weapon_by_id(id)
