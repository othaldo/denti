class_name PostWaveRewards
extends RefCounted

# Keep old numeric values stable because saved runs store this enum as an integer.
enum Step { COMBAT, COLLECTING, LEVELS, CHESTS, SHOP, END, RELICS, STORY, WEAPONS }

var step: Step = Step.COMBAT
var pending_levels: int = 0
## Level points refunded while the post-wave level step was already over
## (e.g. a save in the shop). They join the next wave's pending levels.
var carry_levels: int = 0
var level_rerolls: int = 0
## Rerolls of the current relic offer (EconomyRules.relic_reroll_cost).
var relic_rerolls: int = 0
var pending_chests: Array[Dictionary] = []
var pending_relics: Array[String] = []
var chest_spawned: bool = false
var random_chests_spawned: int = 0
var treasure_spawned: bool = false
var final_wave: bool = false
var pending_story: StringName = &""
var choices_resolved: int = 0
var choices_total: int = 0
var weapon_upgrades := WeaponUpgradeState.new()
var weapons_resolved := false
var upgrade_income := WeaponUpgradeIncome.new()


func begin_wave() -> void:
	upgrade_income.begin_wave()
	step = Step.COMBAT
	pending_levels = carry_levels
	carry_levels = 0
	level_rerolls = 0
	pending_chests.clear()
	pending_relics.clear()
	chest_spawned = false
	random_chests_spawned = 0
	treasure_spawned = false
	final_wave = false
	pending_story = &""
	choices_resolved = 0
	choices_total = 0
	weapons_resolved = false
	weapon_upgrades.actions.clear()
	weapon_upgrades.cursor.clear()


func earn_level() -> void:
	pending_levels += 1


func can_drop_chest() -> bool:
	# Old debug tools/tests use the legacy flag to suppress random loot.
	return random_chests_spawned < ChestRewards.MAX_RANDOM_CHESTS_PER_WAVE and not (chest_spawned and random_chests_spawned == 0)


func mark_chest_spawned() -> void:
	chest_spawned = true
	random_chests_spawned += 1


func queue_chest(item_id: StringName, scrap_coins: int) -> void:
	var item := ItemCatalog.by_id(item_id)
	if item == null or item.weapon_data != null:
		return
	pending_chests.append({"item_id": str(item_id), "scrap_coins": maxi(scrap_coins, 1)})


func queue_affix_chest(value: Dictionary, items: ItemInventory = null) -> void:
	var chest := WeaponAffixes.sanitize_chest(value)
	if not chest.is_empty():
		if chest.kind == WeaponUpgrades.KIND:
			weapon_upgrades.points += WeaponUpgrades.POINTS_PER_CAPSULE + upgrade_income.collect(items)
		else:
			pending_chests.append(chest)


func resolve_weapons(loadout: WeaponLoadout, coins: int = 0, wave: int = 1) -> bool:
	if step != Step.WEAPONS or not weapon_upgrades.commit(loadout, coins, wave): return false
	_update_choice_total()
	choices_resolved += 1
	weapons_resolved = true
	_advance()
	return true


func queue_relics(options: Array[String], reroll: bool = false) -> void:
	if not reroll: relic_rerolls = 0
	pending_relics.clear()
	for id in options:
		if RelicCatalog.by_id(StringName(id)) != null and not pending_relics.has(id):
			pending_relics.append(id)


func begin_collection() -> void:
	step = Step.COLLECTING


func finish_collection(is_final: bool) -> void:
	final_wave = is_final
	_update_choice_total()
	if final_wave:
		step = Step.END
		return
	_advance()


func continue_endless() -> void:
	final_wave = false
	_advance()


func resolve_level() -> void:
	if step != Step.LEVELS or pending_levels <= 0:
		return
	_update_choice_total()
	choices_resolved += 1
	pending_levels -= 1
	level_rerolls = 0
	_advance()


func resolve_chest() -> void:
	if step != Step.CHESTS or pending_chests.is_empty():
		return
	_update_choice_total()
	choices_resolved += 1
	pending_chests.pop_front()
	_advance()


func resolve_relic() -> void:
	if step != Step.RELICS or pending_relics.is_empty():
		return
	_update_choice_total()
	choices_resolved += 1
	pending_relics.clear()
	relic_rerolls = 0
	_advance()


func current_chest() -> Dictionary:
	return pending_chests[0] if not pending_chests.is_empty() else {}


func choice_progress() -> Vector2i:
	var remaining := _remaining_choices()
	var total := maxi(choices_total, choices_resolved + remaining)
	return Vector2i(choices_resolved + 1 if remaining > 0 else total, total)


func _remaining_choices() -> int:
	return pending_levels + pending_chests.size() + (0 if pending_relics.is_empty() else 1) + (1 if not weapons_resolved and weapon_upgrades.points > 0 else 0)


func _update_choice_total() -> void:
	choices_total = maxi(choices_total, choices_resolved + _remaining_choices())


func queue_story(id: StringName) -> void:
	if not StoryCatalog.dialogue(id).is_empty():
		pending_story = id


func resolve_story() -> void:
	if step != Step.STORY:
		return
	pending_story = &""
	_advance()


func save_data() -> Dictionary:
	return {"step": step, "pending_levels": pending_levels, "carry_levels": carry_levels, "level_rerolls": level_rerolls, "relic_rerolls": relic_rerolls, "pending_chests": pending_chests.duplicate(true),
		"pending_relics": pending_relics.duplicate(), "chest_spawned": chest_spawned, "random_chests_spawned": random_chests_spawned, "treasure_spawned": treasure_spawned, "final_wave": final_wave, "pending_story": str(pending_story),
		"choices_resolved": choices_resolved, "choices_total": choices_total,
		"weapon_upgrades": weapon_upgrades.save_data(), "weapons_resolved": weapons_resolved, "upgrade_income": upgrade_income.save_data()}


func restore(saved: Dictionary) -> void:
	upgrade_income.restore(saved.get("upgrade_income", {}))
	step = clampi(int(saved.get("step", Step.COMBAT)), Step.COMBAT, Step.WEAPONS) as Step
	weapon_upgrades.restore(saved.get("weapon_upgrades", {}))
	weapons_resolved = bool(saved.get("weapons_resolved", false))
	pending_story = StringName(str(saved.get("pending_story", "")))
	if StoryCatalog.dialogue(pending_story).is_empty():
		pending_story = &""
	pending_levels = maxi(int(saved.get("pending_levels", 0)), 0)
	carry_levels = maxi(int(saved.get("carry_levels", 0)), 0)
	level_rerolls = maxi(int(saved.get("level_rerolls", 0)), 0) if step == Step.LEVELS and pending_levels > 0 else 0
	pending_chests.clear()
	for entry in saved.get("pending_chests", []):
		if not entry is Dictionary:
			continue
		if entry.get("kind", "") == "affix":
			queue_affix_chest(entry)
			continue
		var item := ItemCatalog.by_id(StringName(str(entry.get("item_id", ""))))
		if item != null and item.weapon_data == null:
			pending_chests.append({"item_id": str(item.id), "scrap_coins": maxi(int(entry.get("scrap_coins", 1)), 1)})
	pending_relics.clear()
	for value in saved.get("pending_relics", []):
		var id := str(value)
		if RelicCatalog.by_id(StringName(id)) != null and not pending_relics.has(id):
			pending_relics.append(id)
	relic_rerolls = clampi(int(saved.get("relic_rerolls", 0)), 0, 16) if not pending_relics.is_empty() else 0
	chest_spawned = bool(saved.get("chest_spawned", false))
	random_chests_spawned = clampi(int(saved.get("random_chests_spawned", ChestRewards.MAX_RANDOM_CHESTS_PER_WAVE if chest_spawned else 0)), 0, ChestRewards.MAX_RANDOM_CHESTS_PER_WAVE)
	treasure_spawned = bool(saved.get("treasure_spawned", false))
	final_wave = bool(saved.get("final_wave", false))
	choices_resolved = maxi(int(saved.get("choices_resolved", 0)), 0)
	choices_total = maxi(int(saved.get("choices_total", 0)), 0)
	_update_choice_total()
	if step == Step.LEVELS and pending_levels == 0 or step == Step.CHESTS and pending_chests.is_empty() or step == Step.RELICS and pending_relics.is_empty() or step == Step.STORY and pending_story == &"" or step == Step.WEAPONS and (weapons_resolved or weapon_upgrades.points == 0):
		_advance()


func _advance() -> void:
	if pending_levels > 0:
		step = Step.LEVELS
	elif not pending_chests.is_empty():
		step = Step.CHESTS
	elif not weapons_resolved and weapon_upgrades.points > 0:
		step = Step.WEAPONS
	elif not pending_relics.is_empty():
		step = Step.RELICS
	elif pending_story != &"":
		step = Step.STORY
	else:
		step = Step.END if final_wave else Step.SHOP
