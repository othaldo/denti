class_name PostWaveRewards
extends RefCounted

# Keep old numeric values stable because saved runs store this enum as an integer.
enum Step { COMBAT, COLLECTING, LEVELS, CHESTS, SHOP, END, RELICS, STORY, WEAPONS, HUB }

var step: Step = Step.COMBAT
## Post-wave hub (docs/POST_WAVE_HUB_IMPLEMENTATION.md): level and capsule points
## stay optional and open; the queue ends in HUB instead of SHOP.
var hub_enabled := false
var wave_start_levels := 0
var wave_start_points := 0
var wave_start_coins := 0
# Snapshotted once when the hub first opens; returning or resuming never recounts.
var hub_presented := false
var hub_coins_gained := 0
var hub_new_levels := 0
var hub_new_points := 0
## The shop rolls on its first visit per hub; later visits keep its offers.
var shop_opened := false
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


func begin_wave(coins: int = 0) -> void:
	upgrade_income.begin_wave()
	step = Step.COMBAT
	pending_levels = carry_levels
	carry_levels = 0
	wave_start_levels = pending_levels
	wave_start_points = weapon_upgrades.points
	wave_start_coins = coins
	hub_presented = false
	hub_coins_gained = 0
	hub_new_levels = 0
	hub_new_points = 0
	shop_opened = false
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


## Records this wave's gains on the first hub visit. Returns true only then, so
## the coin count-up plays once and never after returning or resuming.
func present_hub(coins: int) -> bool:
	if step != Step.HUB or hub_presented:
		return false
	hub_presented = true
	hub_coins_gained = maxi(coins - wave_start_coins, 0)
	hub_new_levels = clampi(pending_levels - wave_start_levels, 0, pending_levels)
	hub_new_points = clampi(weapon_upgrades.points - wave_start_points, 0, weapon_upgrades.points)
	return true


## Level points spent from the hub (partial talent commits).
func spend_levels(count: int) -> void:
	if step == Step.HUB:
		pending_levels = maxi(pending_levels - maxi(count, 0), 0)


## Refunds restored into carry_levels while the hub is open become visible now.
func absorb_carry() -> void:
	if step != Step.HUB:
		return
	pending_levels += carry_levels
	carry_levels = 0


## Unspent level points travel into the next wave; begin_wave() restores them.
func leave_hub() -> void:
	if step != Step.HUB:
		return
	carry_levels += pending_levels
	pending_levels = 0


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
	if hub_enabled:
		# Level and capsule points are optional hub entries, not queued choices.
		return pending_chests.size() + (0 if pending_relics.is_empty() else 1)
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
		"weapon_upgrades": weapon_upgrades.save_data(), "weapons_resolved": weapons_resolved, "upgrade_income": upgrade_income.save_data(),
		"hub_enabled": hub_enabled, "wave_start_levels": wave_start_levels, "wave_start_points": wave_start_points, "wave_start_coins": wave_start_coins,
		"hub_presented": hub_presented, "hub_coins_gained": hub_coins_gained, "hub_new_levels": hub_new_levels, "hub_new_points": hub_new_points, "shop_opened": shop_opened}


func restore(saved: Dictionary) -> void:
	upgrade_income.restore(saved.get("upgrade_income", {}))
	hub_enabled = bool(saved.get("hub_enabled", false))
	wave_start_levels = maxi(int(saved.get("wave_start_levels", 0)), 0)
	wave_start_points = maxi(int(saved.get("wave_start_points", 0)), 0)
	wave_start_coins = maxi(int(saved.get("wave_start_coins", 0)), 0)
	hub_presented = bool(saved.get("hub_presented", false))
	hub_coins_gained = maxi(int(saved.get("hub_coins_gained", 0)), 0)
	hub_new_levels = maxi(int(saved.get("hub_new_levels", 0)), 0)
	hub_new_points = maxi(int(saved.get("hub_new_points", 0)), 0)
	shop_opened = bool(saved.get("shop_opened", false))
	step = clampi(int(saved.get("step", Step.COMBAT)), Step.COMBAT, Step.HUB) as Step
	if step == Step.HUB and not hub_enabled:
		step = Step.SHOP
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
	elif hub_enabled and step in [Step.LEVELS, Step.WEAPONS, Step.SHOP]:
		# These are optional hub entries; a hub run never waits in them.
		_advance()


func _advance() -> void:
	if pending_levels > 0 and not hub_enabled:
		step = Step.LEVELS
	elif not pending_chests.is_empty():
		step = Step.CHESTS
	elif not hub_enabled and not weapons_resolved and weapon_upgrades.points > 0:
		step = Step.WEAPONS
	elif not pending_relics.is_empty():
		step = Step.RELICS
	elif pending_story != &"":
		step = Step.STORY
	elif final_wave:
		step = Step.END
	else:
		step = Step.HUB if hub_enabled else Step.SHOP
