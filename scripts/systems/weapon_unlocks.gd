class_name WeaponUnlocks
extends RefCounted
## Meta progression for standard weapons. A locked weapon opens through a
## lifetime counter (kills, bosses, elites, coins, first death), an attribute
## value reached at a wave end, or the first wave-20 victory with a class. No rule depends on another locked weapon.
## Weapons without a rule are available from the first run.

const ALL: Array[WeaponUnlockData] = [
	preload("res://data/unlocks/interdental_brush.tres"),
	preload("res://data/unlocks/cavity_grinder.tres"),
	preload("res://data/unlocks/crown_launcher.tres"),
	preload("res://data/unlocks/floss_garrote.tres"),
	preload("res://data/unlocks/enamel_mirror.tres"),
	preload("res://data/unlocks/prophylaxis_polisher.tres"),
	preload("res://data/unlocks/mouthwash_mortar.tres"),
	preload("res://data/unlocks/water_turbine.tres"),
	preload("res://data/unlocks/uv_lamp.tres"),
	preload("res://data/unlocks/fluoride_rocket.tres"),
	preload("res://data/unlocks/enamel_shield.tres"),
	preload("res://data/unlocks/tartar_spike_shield.tres"),
	preload("res://data/unlocks/mouth_mirror_shield.tres"),
	preload("res://data/unlocks/cotton_roll_shield.tres"),
	preload("res://data/unlocks/crown_shield.tres"),
	preload("res://data/unlocks/rubber_dam_shield.tres"),
	preload("res://data/unlocks/mouthguard_shield.tres"),
	preload("res://data/unlocks/teething_knuckle.tres"),
	preload("res://data/unlocks/sonic_toothbrush.tres"),
	preload("res://data/unlocks/gold_tooth_dispenser.tres"),
	preload("res://data/unlocks/pulp_tester.tres"),
	preload("res://data/unlocks/ion_brush.tres"),
	preload("res://data/unlocks/electrotome.tres"),
	preload("res://data/unlocks/apex_locator.tres"),
	preload("res://data/unlocks/iontophoresis.tres"),
	preload("res://data/unlocks/ball_lightning.tres"),
	preload("res://data/unlocks/gold_electrode.tres"),
	preload("res://data/unlocks/fizz_battery.tres"),
]


static func rule(id: StringName) -> WeaponUnlockData:
	for entry in ALL:
		if entry.weapon_id == id: return entry
	return null


## With `class_id`, a weapon that class always carries counts as open.
static func unlocked(id: StringName, progression: ProgressionStore, class_id: StringName = &"") -> bool:
	var entry := rule(id)
	if entry == null: return true
	if entry.open_for_class != &"":
		# The owning class always has it; everyone else only once that class
		# won wave 20 while carrying exactly this weapon.
		return class_id == entry.open_for_class or str(id) in progression.victory_weapons
	if entry.class_victory != &"": return str(entry.class_victory) in progression.class_victories
	return _current(entry, progression) >= entry.amount


## Best value of the rule's counter or attribute so far.
static func _current(entry: WeaponUnlockData, progression: ProgressionStore) -> int:
	if entry.attribute != &"": return int(progression.stats.get(peak_key(entry.attribute), 0))
	return int(progression.counters.get(str(entry.counter), 0))


## Profile stat holding the best wave-end value of an attribute.
static func peak_key(attribute: StringName) -> String:
	return "peak_" + str(attribute)


## Attributes some unlock rule waits for.
static func tracked_attributes() -> Array[StringName]:
	var result: Array[StringName] = []
	for entry in ALL:
		if entry.attribute != &"" and not result.has(entry.attribute): result.append(entry.attribute)
	return result


## Current and goal value of a counter rule; (0, 0) for class victories.
static func progress(id: StringName, progression: ProgressionStore) -> Vector2i:
	var entry := rule(id)
	if entry == null or entry.counter == &"" and entry.attribute == &"": return Vector2i.ZERO
	return Vector2i(mini(_current(entry, progression), entry.amount), entry.amount)


## Weapons open now that were locked in `before` (a progression snapshot).
static func newly_unlocked(before: ProgressionStore, after: ProgressionStore) -> Array[StringName]:
	var result: Array[StringName] = []
	for entry in ALL:
		if not unlocked(entry.weapon_id, before) and unlocked(entry.weapon_id, after):
			result.append(entry.weapon_id)
	return result


## Short requirement; with `progression` counter rules show their progress.
static func requirement(id: StringName, progression: ProgressionStore = null) -> String:
	var entry := rule(id)
	if entry == null: return ""
	if entry.class_victory != &"":
		var profile := ClassCatalog.by_id(entry.class_victory)
		var name := profile.display_name if profile != null else str(entry.class_victory)
		if entry.open_for_class != &"": return "Welle 20 gewinnen mit %s und diesem Schild" % name
		return "Welle 20 gewinnen mit %s" % name
	if entry.attribute != &"":
		var type := DentiAttributes.from_key(entry.attribute)
		var name := DentiAttributes.name_for(type as DentiAttributes.Type) if type >= 0 else str(entry.attribute)
		var unit := " %" if type >= 0 and DentiAttributes.is_percent(type as DentiAttributes.Type) else ""
		if progression == null: return "%d%s %s in einem Run" % [entry.amount, unit, name]
		return "%s in einem Run: %d / %d%s" % [name, progress(id, progression).x, entry.amount, unit]
	if entry.counter == &"deaths" and entry.amount == 1:
		return "Einmal ausfallen"
	if progression == null:
		return "%s %s" % [MetaCounters.number(entry.amount), MetaCounters.label(entry.counter)]
	var current := progress(id, progression)
	return "%s / %s %s" % [MetaCounters.number(current.x), MetaCounters.number(current.y), MetaCounters.label(entry.counter)]
