class_name WeaponKillRanks
extends RefCounted
## Lifetime kills per weapon and the ranks they reach. Every weapon in the
## loadout collects its own kills; Mk tiers and evolutions count for their base
## weapon, so fusing never resets the progress.

const ALL: Array[WeaponKillRankData] = [
	preload("res://data/kill_ranks/intern.tres"), preload("res://data/kill_ranks/assistant.tres"),
	preload("res://data/kill_ranks/senior.tres"), preload("res://data/kill_ranks/chief.tres"),
]


## Every weapon with its own kill record: the regular catalog and class staffs.
static func weapons() -> Array[WeaponData]:
	var result: Array[WeaponData] = []
	result.append_array(WeaponCatalog.ALL)
	result.append_array(WeaponCatalog.CLASS_WEAPONS)
	return result


static func valid_weapon(id: StringName) -> bool:
	var data := WeaponCatalog.by_id(id)
	return data != null and (data in WeaponCatalog.ALL or data in WeaponCatalog.CLASS_WEAPONS)


## The weapon a kill counts for; evolutions map to their base weapon.
## Returns &"" for kills without a tracked weapon (dash trails, items).
static func canonical_id(id: StringName) -> StringName:
	if id == &"": return &""
	if valid_weapon(id): return id
	for recipe in WeaponEvolutions.ALL:
		if recipe.result != null and recipe.result.id == id and valid_weapon(recipe.base_weapon):
			return recipe.base_weapon
	return &""


static func by_id(id: StringName) -> WeaponKillRankData:
	for rank in ALL:
		if rank.id == id: return rank
	return null


## Number of ranks reached with `kills` (0..ALL.size()).
static func level(kills: int) -> int:
	var result := 0
	for rank in ALL:
		if kills >= rank.kills: result += 1
	return result


static func rank_at(kills: int) -> WeaponKillRankData:
	var reached := level(kills)
	return ALL[reached - 1] if reached > 0 else null


## The next rank still open, or null once the last rank is reached.
static func next_rank(kills: int) -> WeaponKillRankData:
	var reached := level(kills)
	return ALL[reached] if reached < ALL.size() else null


## Ranks crossed between two totals, in order.
static func crossed(before: int, after: int) -> Array[WeaponKillRankData]:
	var result: Array[WeaponKillRankData] = []
	for rank in ALL:
		if before < rank.kills and after >= rank.kills: result.append(rank)
	return result


## "Oberarzt · 12.345 Kills" or the progress toward the first rank.
static func summary(kills: int) -> String:
	var next := next_rank(kills)
	if next == null: return "%s · %s Kills" % [ALL[-1].display_name, MetaCounters.number(kills)]
	return "%s / %s Kills" % [MetaCounters.number(kills), MetaCounters.number(next.kills)]


static func details(kills: int) -> String:
	var lines: PackedStringArray = []
	for rank in ALL:
		var state := "Erreicht" if kills >= rank.kills else "Offen"
		lines.append("%s · %s\n%s Kills · Finish %s" % [rank.display_name, state, MetaCounters.number(rank.kills), rank.finish_name])
	return "\n\n".join(lines)
