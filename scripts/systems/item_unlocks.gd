class_name ItemUnlocks
extends RefCounted
## Meta progression for shop items. Unlocked items have no downside but only
## help a matching playstyle, so lifetime progress widens choice instead of
## adding permanent power. Items without a rule are available from the start.

const ALL: Array[ItemUnlockData] = [
	preload("res://data/unlocks/items/plaster.tres"),
	preload("res://data/unlocks/items/tally_tooth.tres"),
	preload("res://data/unlocks/items/boss_slayer.tres"),
]


static func rule(id: StringName) -> ItemUnlockData:
	for entry in ALL:
		if entry.item_id == id: return entry
	return null


static func unlocked(id: StringName, progression: ProgressionStore) -> bool:
	var entry := rule(id)
	return entry == null or int(progression.counters.get(str(entry.counter), 0)) >= entry.amount


static func progress(id: StringName, progression: ProgressionStore) -> Vector2i:
	var entry := rule(id)
	if entry == null: return Vector2i.ZERO
	return Vector2i(mini(int(progression.counters.get(str(entry.counter), 0)), entry.amount), entry.amount)


## Items open now that were locked in `before` (a progression snapshot).
static func newly_unlocked(before: ProgressionStore, after: ProgressionStore) -> Array[StringName]:
	var result: Array[StringName] = []
	for entry in ALL:
		if not unlocked(entry.item_id, before) and unlocked(entry.item_id, after):
			result.append(entry.item_id)
	return result


static func requirement(id: StringName, progression: ProgressionStore = null) -> String:
	var entry := rule(id)
	if entry == null: return ""
	if progression == null:
		return "%s %s" % [MetaCounters.number(entry.amount), MetaCounters.label(entry.counter)]
	var current := progress(id, progression)
	return "%s / %s %s" % [MetaCounters.number(current.x), MetaCounters.number(current.y), MetaCounters.label(entry.counter)]
