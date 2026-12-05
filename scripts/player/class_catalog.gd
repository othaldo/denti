class_name ClassCatalog
extends RefCounted

const DEFAULT: PlayerClassData = preload("res://data/classes/good_old_molar.tres")
const NECRODENT_ID := &"necrodent"
const MASTERY_CLASSES: Array[StringName] = [
	&"good_old_molar", &"assassin", &"tooth_fairy", &"ember", &"rinser", &"frost_warden",
]
static var profiles: Array[PlayerClassData] = [DEFAULT, preload("res://data/classes/assassin.tres"),
	preload("res://data/classes/tooth_fairy.tres"), preload("res://data/classes/ember.tres"),
	preload("res://data/classes/rinser.tres"), preload("res://data/classes/frost_warden.tres"),
	preload("res://data/classes/necrodent.tres"), preload("res://data/classes/herb_druid.tres"),
	preload("res://data/classes/guardian.tres"), preload("res://data/classes/galvanist.tres")]

static func by_id(id: StringName) -> PlayerClassData:
	for profile in profiles:
		if profile.id == id: return profile
	return null

static func valid_state(state: Dictionary) -> bool:
	if state.is_empty(): return true # Saves from before classes.
	if not state.get("id") is String or not state.get("version") is float and not state.get("version") is int: return false
	var profile := by_id(StringName(state.id))
	if profile == null or not profile.valid() or float(state.version) != profile.rules_version: return false
	if not state.get("raw_stats") is Dictionary: return false
	for key in state.raw_stats:
		var value: Variant = state.raw_stats[key]
		if StringName(str(key)) not in PlayerStatKeys.ALL or not (value is int or value is float) or not is_finite(float(value)): return false
	for key in PlayerStatKeys.ALL:
		if not state.raw_stats.has(str(key)) and key not in PlayerStatKeys.ADDED_LATER: return false
	return true
