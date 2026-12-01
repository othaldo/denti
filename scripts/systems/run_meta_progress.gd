class_name RunMetaProgress
extends RefCounted
## Run-side half of the lifetime counters. Kills, bosses, elites and coins
## gather here during a wave and are added to the profile after every wave
## and at the run end, so a crash loses at most one wave. Unflushed counts and
## the weapons this run opened survive save/resume.

var pending: Dictionary = {}
## Weapons this run opened, for the run-end cards.
var unlocks: Array[String] = []
## Opened but not yet announced in the post-wave banner.
var pending_unlocks: Array[String] = []
## Kills per base weapon not yet added to the profile.
var weapon_kills: Dictionary = {}
## All kills per base weapon in this run, for the run-end overview.
var run_weapon_kills: Dictionary = {}
## Achievement stats not yet in the profile: sums and best values.
var stat_sums: Dictionary = {}
var stat_bests: Dictionary = {}
## Achievement stats this run moved; the run end picks its next goals from them.
var touched_stats: Array[String] = []
## Per-run facts for run-end conditions (shop purchases, ...); kept on resume.
var run_counts: Dictionary = {}
## Achievements this run earned, for the run-end cards and the banner.
var achievements: Array[String] = []
var pending_achievements: Array[String] = []
## Kill ranks this run reached ("weapon_id:rank_id"), for the run-end cards.
var rank_ups: Array[String] = []
## Reached but not yet announced in the post-wave banner.
var pending_rank_ups: Array[String] = []


func record_kill(data: EnemyData) -> void:
	_add("kills", 1)
	if data.is_boss: _add("bosses", 1)
	elif data.is_elite: _add("elites", 1)


## Credits a kill to the weapon that dealt the last weapon damage.
func record_weapon_kill(weapon_id: StringName) -> void:
	var id := WeaponKillRanks.canonical_id(weapon_id)
	if id == &"": return
	weapon_kills[str(id)] = int(weapon_kills.get(str(id), 0)) + 1
	run_weapon_kills[str(id)] = int(run_weapon_kills.get(str(id), 0)) + 1


func add_stat(key: StringName, amount: int = 1) -> void:
	if amount <= 0: return
	stat_sums[str(key)] = int(stat_sums.get(str(key), 0)) + amount
	_touch(key)


func best_stat(key: StringName, value: int) -> void:
	if value <= int(stat_bests.get(str(key), 0)): return
	stat_bests[str(key)] = value
	_touch(key)


func _touch(key: StringName) -> void:
	if not touched_stats.has(str(key)): touched_stats.append(str(key))


func record_coins(amount: int) -> void:
	if amount > 0: _add("coins", amount)


## `new_run` is false for a death in endless after the wave-20 victory,
## which already counted the run.
func record_run_end(died: bool, new_run: bool = true) -> void:
	if new_run: _add("runs", 1)
	if died: _add("deaths", 1)


## Adds pending counts (and a first wave-20 victory) to the profile.
func flush(session: Node, eligible: bool, victory_class: StringName = &"", victory_weapons: Array[StringName] = []) -> Array[String]:
	var counts := pending.duplicate()
	var kills := weapon_kills.duplicate()
	var sums := stat_sums.duplicate()
	var bests := stat_bests.duplicate()
	pending.clear()
	weapon_kills.clear()
	stat_sums.clear()
	if not eligible: return []
	if not kills.is_empty() and session.has_method("add_weapon_kills"):
		for key: String in session.add_weapon_kills(kills):
			if not rank_ups.has(key): rank_ups.append(key)
			if not pending_rank_ups.has(key): pending_rank_ups.append(key)
	var peaks := {}
	for attribute in WeaponUnlocks.tracked_attributes():
		var key := WeaponUnlocks.peak_key(attribute)
		if bests.has(key): peaks[key] = bests[key]
	var gained: Array[String] = session.add_meta_progress(counts, victory_class, victory_weapons, peaks)
	# Achievements last: derived ones read the ranks and unlocks just stored.
	if session.has_method("add_achievement_stats"):
		for id: String in session.add_achievement_stats(sums, bests):
			if not achievements.has(id): achievements.append(id)
			if not pending_achievements.has(id): pending_achievements.append(id)
	for id in gained:
		if not unlocks.has(id): unlocks.append(id)
		if not pending_unlocks.has(id): pending_unlocks.append(id)
	return gained


func take_pending_unlocks() -> Array[String]:
	var result := pending_unlocks.duplicate()
	pending_unlocks.clear()
	return result


func take_pending_achievements() -> Array[String]:
	var result := pending_achievements.duplicate()
	pending_achievements.clear()
	return result


func take_pending_rank_ups() -> Array[String]:
	var result := pending_rank_ups.duplicate()
	pending_rank_ups.clear()
	return result


func save_data() -> Dictionary:
	return {"pending": pending.duplicate(), "unlocks": unlocks.duplicate(), "pending_unlocks": pending_unlocks.duplicate(),
		"weapon_kills": weapon_kills.duplicate(), "run_weapon_kills": run_weapon_kills.duplicate(), "rank_ups": rank_ups.duplicate(), "pending_rank_ups": pending_rank_ups.duplicate(),
		"stat_sums": stat_sums.duplicate(), "run_counts": run_counts.duplicate(), "touched_stats": touched_stats.duplicate(), "stat_bests": stat_bests.duplicate(), "achievements": achievements.duplicate(), "pending_achievements": pending_achievements.duplicate()}


## "weapon_id:rank_id" split into its parts, or [] when unknown.
static func parse_rank_up(key: String) -> Array:
	var parts := key.split(":")
	if parts.size() != 2 or not WeaponKillRanks.valid_weapon(StringName(parts[0])) or WeaponKillRanks.by_id(StringName(parts[1])) == null: return []
	return [WeaponCatalog.by_id(StringName(parts[0])), WeaponKillRanks.by_id(StringName(parts[1]))]


func restore(saved: Dictionary) -> void:
	pending.clear()
	unlocks.clear()
	pending_unlocks.clear()
	weapon_kills.clear()
	run_weapon_kills.clear()
	stat_sums.clear()
	stat_bests.clear()
	run_counts.clear()
	touched_stats.clear()
	achievements.clear()
	pending_achievements.clear()
	rank_ups.clear()
	pending_rank_ups.clear()
	var counts: Variant = saved.get("pending", {})
	if counts is Dictionary:
		for key in MetaCounters.KEYS:
			var value: Variant = counts.get(key, 0)
			if (value is int or value is float) and is_finite(float(value)) and float(value) > 0: pending[key] = int(value)
	for id in saved.get("unlocks", []):
		var known := ItemUnlocks.rule(StringName(str(id).trim_prefix("item:"))) != null if str(id).begins_with("item:") else WeaponUnlocks.rule(StringName(str(id))) != null
		if known and not unlocks.has(str(id)): unlocks.append(str(id))
	for id in saved.get("pending_unlocks", []):
		if unlocks.has(str(id)) and not pending_unlocks.has(str(id)): pending_unlocks.append(str(id))
	_restore_kills(saved.get("weapon_kills", {}), weapon_kills)
	_restore_kills(saved.get("run_weapon_kills", {}), run_weapon_kills)
	for pair in [["stat_sums", stat_sums], ["stat_bests", stat_bests], ["run_counts", run_counts]]:
		var values: Variant = saved.get(pair[0], {})
		if not values is Dictionary: continue
		for key in values:
			var value: Variant = values[key]
			if key is String and key.length() <= 64 and (value is int or value is float) and is_finite(float(value)) and float(value) > 0:
				pair[1][key] = int(value)
	for key in saved.get("touched_stats", []):
		if key is String and key.length() <= 64 and not touched_stats.has(key): touched_stats.append(key)
	for id in saved.get("achievements", []):
		if Achievements.by_id(StringName(str(id))) != null and not achievements.has(str(id)): achievements.append(str(id))
	for id in saved.get("pending_achievements", []):
		if achievements.has(str(id)) and not pending_achievements.has(str(id)): pending_achievements.append(str(id))
	for key in saved.get("rank_ups", []):
		if not parse_rank_up(str(key)).is_empty() and not rank_ups.has(str(key)): rank_ups.append(str(key))
	for key in saved.get("pending_rank_ups", []):
		if rank_ups.has(str(key)) and not pending_rank_ups.has(str(key)): pending_rank_ups.append(str(key))


func _add(key: String, amount: int) -> void:
	pending[key] = int(pending.get(key, 0)) + amount
	_touch(StringName(key))


static func _restore_kills(saved: Variant, target: Dictionary) -> void:
	if not saved is Dictionary: return
	for id in saved:
		var value: Variant = saved[id]
		if WeaponKillRanks.valid_weapon(StringName(str(id))) and (value is int or value is float) and is_finite(float(value)) and float(value) > 0:
			target[str(id)] = int(value)
