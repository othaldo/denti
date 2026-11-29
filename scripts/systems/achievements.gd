class_name Achievements
extends RefCounted
## Rules for account achievements (AchievementCatalog). Totals and bests live
## in ProgressionStore.stats; DERIVED values read existing profile progress.
## Earned ids are stored explicitly so a later Steam sync can replay them.

const CATEGORY_NAMES := {&"elements": "Elemente", &"combat": "Kampf", &"economy": "Wirtschaft",
	&"progress": "Fortschritt", &"classes": "Klassen", &"weapons": "Waffen", &"challenges": "Herausforderungen",
	&"collection": "Sammlung", &"secrets": "Geheimnisse"}
const TIER_NAMES := ["Bronze", "Silber", "Gold"]


static func by_id(id: StringName) -> AchievementData:
	for definition in AchievementCatalog.ALL:
		if definition.id == id: return definition
	return null


## Stats a run may add to (TOTAL) or raise (BEST); everything else is ignored.
static func tracked(stat: StringName, mode: AchievementData.Mode) -> bool:
	for definition in AchievementCatalog.ALL:
		if definition.stat == stat and definition.mode == mode: return true
	return false


static func value(definition: AchievementData, store: ProgressionStore) -> int:
	match definition.mode:
		AchievementData.Mode.DERIVED:
			return derived(definition.stat, store)
		_:
			if str(definition.stat) in MetaCounters.KEYS: return int(store.counters.get(str(definition.stat), 0))
			return int(store.stats.get(str(definition.stat), 0))


static func derived(stat: StringName, store: ProgressionStore) -> int:
	var key := str(stat)
	if key.begins_with("class_win:"): return 1 if key.trim_prefix("class_win:") in store.class_victories else 0
	if key.begins_with("evolution:"): return 1 if key.trim_prefix("evolution:") in store.discovered_fusions else 0
	if key.begins_with("seal:"):
		# "seal:<weapon_id>:<mastery_id>" reads the weapon mastery flags.
		var parts := key.split(":")
		var seal := WeaponMasteries.by_id(StringName(parts[2])) if parts.size() == 3 else null
		return 1 if seal != null and int(store.weapon_masteries.get(parts[1], 0)) & seal.flag else 0
	match key:
		"class_wins":
			return ClassCatalog.profiles.filter(func(profile: PlayerClassData) -> bool: return str(profile.id) in store.class_victories).size()
		"best_kill_rank":
			var best := 0
			for id in store.weapon_kills: best = maxi(best, WeaponKillRanks.level(int(store.weapon_kills[id])))
			return best
		"weapons_ranked":
			return store.weapon_kills.values().filter(func(kills: Variant) -> bool: return WeaponKillRanks.level(int(kills)) > 0).size()
		"mastery_seals":
			var total := 0
			for id in store.weapon_masteries: total += WeaponMasteries.ids_for(int(store.weapon_masteries[id])).size()
			return total
		"gold_seals":
			var gold := WeaponMasteries.by_id(&"gold").flag
			return store.weapon_masteries.values().filter(func(flags: Variant) -> bool: return int(flags) & gold).size()
		"weapons_unlocked":
			return WeaponCatalog.ALL.filter(func(weapon: WeaponData) -> bool: return WeaponUnlocks.unlocked(weapon.id, store)).size()
		"classes_unlocked":
			return ClassCatalog.profiles.filter(func(profile: PlayerClassData) -> bool: return ClassUnlocks.rule(profile.id) == null or str(profile.id) in store.unlocked_classes).size()
		"evolutions_discovered":
			return store.discovered_fusions.size()
		"achievements":
			return store.achievements.filter(func(id: String) -> bool: return id != "DENTI_DIVINE").size()
	return 0


static func reached(definition: AchievementData, store: ProgressionStore) -> bool:
	return value(definition, store) >= definition.goal


## Newly reached achievements, in catalog order; the meta achievement last.
static func newly_reached(store: ProgressionStore) -> Array[String]:
	var result: Array[String] = []
	for pass_index in 2:
		for definition in AchievementCatalog.ALL:
			var id := str(definition.id)
			if id in store.achievements or (definition.stat == &"achievements") != (pass_index == 1): continue
			if reached(definition, store):
				store.achievements.append(id)
				result.append(id)
	return result


## "312 / 1.000" or "Erreicht".
static func progress_text(definition: AchievementData, store: ProgressionStore) -> String:
	if str(definition.id) in store.achievements: return "Erreicht"
	if definition.goal <= 1: return "Offen"
	return "%s / %s" % [MetaCounters.number(mini(value(definition, store), definition.goal)), MetaCounters.number(definition.goal)]


static func tier_color(tier: int) -> Color:
	match tier:
		3: return DentiUIStyle.GOLD
		2: return Color(0.78, 0.84, 0.92)
	return Color(0.82, 0.52, 0.3)
