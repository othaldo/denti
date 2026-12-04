class_name DebugRunControls
extends RefCounted

var game: Node2D
## Weapons the last class switch removed because the new class cannot wield them.
var removed_weapons: Array[String] = []


static func allowed(debug_build: bool = OS.is_debug_build(), web_build: bool = OS.has_feature("web"), platform: String = OS.get_name()) -> bool:
	return debug_build and not web_build and platform in ["Windows", "Linux", "macOS"]


func _init(run: Node2D) -> void:
	game = run


func add_weapon(id: StringName, tier: int) -> bool:
	var data := WeaponCatalog.by_id(id)
	if not allowed() or data == null or game.player.loadout.used_slots() + data.hands > game.player.loadout.capacity:
		return false
	if not game.player.loadout.acquire(data, clampi(tier, 1, WeaponLoadout.MAX_TIER), 0):
		return false
	changed()
	return true


func remove_weapon(index: int) -> void:
	if not allowed():
		return
	game.player.loadout.sell(index)
	changed()


func set_weapon_tier(index: int, tier: int) -> void:
	if not allowed():
		return
	var weapons: Array[WeaponInstance] = game.player.loadout.equipped()
	if index >= 0 and index < weapons.size():
		weapons[index].tier = clampi(tier, 1, WeaponLoadout.MAX_TIER)
		weapons[index].refresh_affix_stats()
		changed()


func add_item(id: StringName, copies: int) -> int:
	var item := ItemCatalog.by_id(id)
	if not allowed() or item == null or item.weapon_data != null:
		return 0
	var added := 0
	var limit := item.max_stacks if item.max_stacks > 0 else 99
	for _copy in clampi(copies, 0, maxi(limit - game.items.count(id), 0)):
		if not game.items.acquire(item):
			break
		added += 1
	changed()
	return added


## Grants or removes a relic.
## Returns whether the relic is owned afterwards.
func toggle_relic(id: StringName) -> bool:
	if not allowed() or RelicCatalog.by_id(id) == null:
		return false
	if game.relics.has_relic(id):
		game.relics.owned.erase(str(id))
	else:
		game.relics.acquire(id)
	changed()
	return game.relics.has_relic(id)


## Switches the class mid-run. Earned stats, weapons and items stay; class
## starting offsets, roots, dash, skill state and talent ranks follow the new
## class. Ranks of the old tree are dropped because they are invalid in the
## new tree; their points stay spent. Weapons the new class cannot wield are
## removed without refund (listed in removed_weapons), since such a run could
## not be resumed. Returns "" or the reason it is blocked.
func set_class(id: StringName) -> String:
	var profile := ClassCatalog.by_id(id)
	if not allowed() or profile == null:
		return "Unbekannte Klasse"
	if profile == game.player.stats.class_data:
		return "Bereits aktiv"
	if game.starter_pending:
		return "Erst Startwaffe wählen"
	if game.rewards.step == PostWaveRewards.Step.LEVELS:
		return "Erst Aufstieg abschließen"
	var player: Player = game.player
	if not player.stats.switch_class(profile):
		return "Klasse ungültig"
	removed_weapons.clear()
	var equipped: Array[WeaponInstance] = player.loadout.equipped()
	for index in range(equipped.size() - 1, -1, -1):
		if not player.loadout.weapon_allowed(equipped[index].data):
			removed_weapons.append(WeaponPresentation.weapon_name(equipped[index]))
			player.loadout.sell(index)
	if profile.exclusive_weapon_id != &"" and player.loadout.equipped().is_empty():
		player.loadout.acquire(WeaponCatalog.by_id(profile.exclusive_weapon_id), 1, 0)
	player.dash.config = profile.dash_config()
	player.dash.charge = minf(player.dash.charge, player.dash.capacity)
	game.talents.enabled = profile.talent_tree != null
	game.talents.ranks.clear()
	game.talents.bound.clear()
	game.talents.actions.clear()
	game.talents.tiers.clear()
	game.talents.cursor.clear()
	player.reset_skill_modules()
	player.class_combat.reset_wave()
	game._sync_talents()
	changed()
	return ""


## Raises or lowers one enchantment of an equipped weapon by `steps` ranks,
## like the enchanting screen but free. Returns "" or why it is blocked.
func enchant_weapon(index: int, id: StringName, steps: int = 1) -> String:
	var weapon := _weapon(index)
	if weapon == null: return "Keine Waffe"
	if steps < 0:
		var at := WeaponAffixes.find(weapon.affixes, id)
		if at < 0: return "Nicht verzaubert"
		var remaining := WeaponUpgrades.level(weapon.affixes[at]) + steps
		var values: Array[Dictionary] = weapon.affixes.duplicate(true)
		values.remove_at(at)
		for _rank in maxi(remaining, 0): values = WeaponUpgrades.advance(values, id, weapon.data, weapon.tier)
		_set_affixes(weapon, values)
		return ""
	var values: Array[Dictionary] = weapon.affixes
	var reason := ""
	for _rank in steps:
		reason = WeaponUpgrades.blocked_reason(values, id, weapon.tier, weapon.data)
		if not reason.is_empty(): break
		values = WeaponUpgrades.advance(values, id, weapon.data, weapon.tier)
	_set_affixes(weapon, values)
	return reason


func clear_enchantments(index: int) -> void:
	var weapon := _weapon(index)
	if weapon != null: _set_affixes(weapon, [])


## Aufsteigen: one Mk level above IV, free. Needs Mk IV.
func ascend_weapon(index: int) -> String:
	var weapon := _weapon(index)
	if weapon == null: return "Keine Waffe"
	if weapon.tier < WeaponLoadout.MAX_TIER: return "Erst Mk IV"
	weapon.data = WeaponAscension.advance(weapon.data)
	weapon.refresh_affix_stats()
	game.player.loadout.prepare_projectile_visuals()
	changed()
	return ""


func _weapon(index: int) -> WeaponInstance:
	if not allowed(): return null
	var weapons: Array[WeaponInstance] = game.player.loadout.equipped()
	return weapons[index] if index >= 0 and index < weapons.size() else null


func _set_affixes(weapon: WeaponInstance, values: Array[Dictionary]) -> void:
	weapon.affixes.assign(values)
	weapon.affix_slots = maxi(WeaponUpgrades.slots(weapon.tier), weapon.affixes.size())
	weapon.refresh_affix_stats()
	game.player.loadout.prepare_projectile_visuals()
	changed()


## Sets a class talent (not a free attribute root) to `rank`, ignoring row
## gates and points. Parents are raised and exclusive siblings dropped so the
## tree stays valid for saving; the level rises with the spent points.
func set_talent_rank(id: StringName, rank: int) -> String:
	var tree := talent_tree()
	var node := tree.by_id(id) if tree != null else null
	if not allowed() or node == null: return "Kein Talent"
	if node.is_attribute(): return "Attributwurzel"
	if game.rewards.step == PostWaveRewards.Step.LEVELS: return "Erst Aufstieg abschließen"
	game.talents.enabled = true
	_rank(tree, node, clampi(rank, 0, node.max_ranks))
	var points := 0
	for key in game.talents.ranks: points += tree.by_id(StringName(str(key))).cost * int(game.talents.ranks[key])
	game.talents.spent = maxi(game.talents.spent, points)
	var needed: int = game.talents.spent + game.rewards.pending_levels + game.rewards.carry_levels + 1
	if game.level < needed:
		game.level = needed
		game.xp_goal = game.xp_goal_for_level(game.level)
	game._sync_talents()
	changed()
	return ""


## Every class talent at its maximum; of exclusive keystones the first one.
func max_talents() -> String:
	var tree := talent_tree()
	if tree == null: return "Klasse ohne Talente"
	var reason := ""
	for node in tree.nodes:
		if node.is_attribute(): continue
		if node.exclusive_group != &"" and _group_taken(tree, node): continue
		reason = set_talent_rank(node.id, node.max_ranks)
		if not reason.is_empty(): return reason
	return ""


func reset_talents() -> String:
	var tree := talent_tree()
	if tree == null: return "Klasse ohne Talente"
	for node in tree.nodes:
		if not node.is_attribute() and int(game.talents.ranks.get(str(node.id), 0)) > 0:
			var reason := set_talent_rank(node.id, 0)
			if not reason.is_empty(): return reason
	return ""


func talent_tree() -> TalentTreeData:
	return game.player.stats.class_data.talent_tree if game.player.stats.class_data != null else null


func _group_taken(tree: TalentTreeData, node: TalentNodeData) -> bool:
	for other in tree.nodes:
		if other.id != node.id and other.exclusive_group == node.exclusive_group and int(game.talents.ranks.get(str(other.id), 0)) > 0: return true
	return false


func _rank(tree: TalentTreeData, node: TalentNodeData, rank: int) -> void:
	var ranks: Dictionary = game.talents.ranks
	var key := str(node.id)
	var before := int(ranks.get(key, 0))
	if rank == before: return
	if rank > 0:
		if node.parent != &"":
			var parent := tree.by_id(node.parent)
			if parent != null and not parent.is_attribute() and int(ranks.get(str(parent.id), 0)) < node.parent_rank: _rank(tree, parent, node.parent_rank)
		if node.exclusive_group != &"":
			for other in tree.nodes:
				if other.id != node.id and other.exclusive_group == node.exclusive_group: _rank(tree, other, 0)
		ranks[key] = rank
	else:
		ranks.erase(key)
	# Dependants whose arrow is no longer satisfied go too.
	for child in tree.nodes:
		if child.parent == node.id and rank < child.parent_rank: _rank(tree, child, 0)
	for stat in node.stat_changes: game.player.stats.apply_upgrade(StringName(stat), float(node.stat_changes[stat]) * (rank - before))


func set_coins(value: int) -> void:
	if allowed():
		game.coins = maxi(value, 0)
		changed()


func set_stats(values: Dictionary) -> void:
	if allowed():
		var saved: Dictionary = game.player.stats.to_save_data()
		for key in values:
			if saved.has(key):
				saved[key] = values[key]
		game.player.stats.load_save_data(saved)
		changed()


func start_wave(number: int, difficulty: StringName = &"") -> bool:
	if not allowed() or game.player.loadout.equipped().is_empty():
		return false
	if difficulty != &"":
		game.wave.difficulty_id = DifficultyCatalog.by_id(difficulty).id
		game.session.selected_difficulty_id = game.wave.difficulty_id
	game.debug_start_wave(clampi(number, 1, WaveController.MAX_WAVES))
	return true


func changed() -> void:
	game.weapon_mastery.eligible = false
	if game.weapon_enchantment_panel.visible:
		game.rewards.weapon_upgrades.validate(game.player.loadout)
		game.weapon_enchantment_panel.refresh()
	if game.in_shop:
		game._update_shop_panel()
	if game.hub != null and game.hub.visible:
		game.hub.present(game._hub_model())
	game._refresh_hud()
	game._save_run()
