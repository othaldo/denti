extends "res://tests/support/test_runtime.gd"

var game: Node2D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	if DebugRunControls.allowed(false, false, "Windows") or DebugRunControls.allowed(true, true, "Linux") or DebugRunControls.allowed(true, false, "Android"):
		_fail("cheats enabled outside local desktop debug builds")
		return
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_debug_cheat_menu.json"
	session.resume_requested = false
	session.clear_run()
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	var menu: DebugCheatMenu = game.get_node("DebugCheatMenu")
	if menu.root_control != null or not menu.item_list.is_empty():
		_fail("hidden developer catalogue was built during run startup")
		return
	var cheats: DebugRunControls = menu.controls
	if cheats.start_wave(5):
		_fail("started a test wave without a weapon")
		return
	_key(menu, KEY_F4)
	if not menu.visible or not paused:
		_fail("F4 did not open during starter selection")
		return
	var built_root := menu.root_control
	_key(menu, KEY_ESCAPE)
	if menu.visible or not paused:
		_fail("closing cheats dismissed the underlying starter pause")
		return
	cheats.add_weapon(&"water_jet", 4)
	cheats.add_weapon(&"toothpick_spear", 2)
	cheats.set_weapon_tier(1, 3)
	if game.player.loadout.equipped()[0].tier != 4 or game.player.loadout.equipped()[1].tier != 3:
		_fail("weapon selection or tier editing failed")
		return
	cheats.remove_weapon(1)
	if game.player.loadout.equipped().size() != 1 or game.coins != 0:
		_fail("removing a test weapon paid a refund")
		return
	cheats.add_weapon(&"toothpick_spear", 1)
	menu.refresh()
	# Row 0 is the root count; every weapon has its own row plus an enchant row.
	var equipped_row: HBoxContainer = menu.equipped_rows.get_child(3)
	var tier_input: SpinBox = equipped_row.get_child(1)
	tier_input.value = 3
	if game.player.loadout.equipped()[1].tier != 3:
		_fail("tier control changed the wrong equipped weapon")
		return
	var remove_button: Button = equipped_row.get_child(2)
	remove_button.pressed.emit()
	await process_frame
	if game.player.loadout.equipped().size() != 1:
		_fail("remove button did not update the loadout")
		return
	var enchanted: WeaponInstance = game.player.loadout.equipped()[0]
	if not cheats.enchant_weapon(0, &"leech", 3).is_empty() or WeaponUpgrades.level(enchanted.affixes[WeaponAffixes.find(enchanted.affixes, &"leech")]) != 3:
		_fail("enchanting did not add three ranks")
		return
	cheats.enchant_weapon(0, &"leech", -1)
	if WeaponUpgrades.level(enchanted.affixes[WeaponAffixes.find(enchanted.affixes, &"leech")]) != 2 or not cheats.ascend_weapon(0).is_empty() or WeaponAscension.level(enchanted.data) != 1:
		_fail("lowering an enchantment or ascending failed")
		return
	if not cheats.max_talents().is_empty() or game.talents.ranks.is_empty() or game.talents.spent > game.level - 1:
		_fail("maxing talents left an invalid level")
		return
	game._save_run()
	if game.session.load_run().is_empty():
		_fail("a run with cheated talents and enchantments cannot be resumed")
		return
	cheats.clear_enchantments(0)
	if not cheats.reset_talents().is_empty() or not game.talents.ranks.is_empty() or not enchanted.affixes.is_empty():
		_fail("resetting talents or enchantments failed")
		return
	game.player.loadout.restore([{"id": "magic_toothbrush", "tier": 1}, {"id": "magic_toothbrush", "tier": 1}, {"id": "magic_toothbrush", "tier": 1}])
	if cheats.add_weapon(&"magic_toothbrush", 1) or game.player.loadout.equipped()[0].tier != 1:
		_fail("full test loadout silently fused weapons")
		return
	var item := ShopController.by_id(&"fluoride_gel")
	var health_before: float = game.player.stats.max_health
	var added := cheats.add_item(item.id, 99)
	if added != item.max_stacks or game.items.count(item.id) != item.max_stacks or game.player.stats.max_health != health_before + float(item.stat_changes["max_health"]) * added:
		_fail("item stacks or their stat effects differ from real acquisitions")
		return
	cheats.set_stats({"max_health": 500, "health": 999, "damage_bonus": 300, "melee_damage": 4.0, "ranged_damage": 2.0, "crit_chance": 0.5, "attack_speed": 100.0, "speed_bonus": 20.0, "regen": 10.0})
	if game.player.stats.health != 500 or game.player.stats.damage_bonus != 300 or not is_equal_approx(game.player.stats.attack_interval, 0.325) or not is_equal_approx(game.player.stats.move_speed, PlayerStats.BASE_MOVE_SPEED * 1.2) or game.player.stats.regen_per_second() != 1.0:
		_fail("stats did not use the authoritative model and limits")
		return
	cheats.set_coins(1234)
	game._open_shop()
	menu.open_menu()
	if menu.root_control != built_root:
		_fail("reopening the test menu rebuilt its catalogue")
		return
	menu.close_menu()
	if not paused or not game.shop_panel.visible:
		_fail("closing cheats resumed a paused shop")
		return
	game.rewards.earn_level()
	game.rewards.queue_chest(item.id, 5)
	menu.open_menu()
	menu.wave_number.value = 20
	menu._start_wave()
	if paused or menu.visible or game.in_shop or game.starter_pending or not game.wave.active or game.wave.current_wave != 20 or not is_instance_valid(game.boss):
		_fail("wave jump did not leave intermission or create its boss")
		return
	if game.rewards.pending_levels != 0 or not game.rewards.pending_chests.is_empty() or game.coins != 1234 or game.items.count(item.id) != added:
		_fail("wave jump left stale rewards or lost the configured build")
		return
	_key(menu, KEY_F4)
	_key(menu, KEY_ESCAPE)
	if paused or menu.visible:
		_fail("closing cheats failed to resume previously active combat")
		return
	paused = true
	game.boss.start_overtime()
	game.boss_pending = true
	game.collecting_wave_loot = true
	game.wave_loot_remaining = 1
	var drop: Loot = game.LOOT_SCENE.instantiate()
	game.get_node("Loot").add_child(drop)
	cheats.start_wave(7)
	if game.boss != null or game.boss_pending or game.collecting_wave_loot or game.wave_loot_remaining != 0 or game.get_node("Loot").get_child_count() != 0:
		_fail("wave jump retained boss overtime or loot sweep state")
		return
	game.ended = true
	game.player.stats.health = 0
	cheats.start_wave(5)
	if game.ended or game.player.stats.health != 500 or game.wave.current_wave != 5 or game.boss.data != WaveController.CAVITY_COUNT:
		_fail("wave jump could not revive and restart a boss encounter")
		return
	if game.player.stats.attack_speed != 100.0 or game.player.stats.speed_bonus != 20.0 or game.player.stats.regen != 10.0 or game.player.stats.melee_damage != 4.0 or game.player.stats.ranged_damage != 2.0:
		_fail("wave jump reset the configured stat model")
		return
	# Real F4 controls restart the chosen wave with matching boss mechanics.
	menu.open_menu()
	menu.wave_number.value = 15
	menu.difficulty_select.select(3)
	menu.wave_button.pressed.emit()
	if game.wave.difficulty_id != &"hell" or session.selected_difficulty_id != &"hell" or game.boss.difficulty.id != &"hell" or game.boss.acid_king_encounter.pressure.profile.health_thresholds.size() != 3 or paused or menu.visible:
		_fail("F4 difficulty selection did not restart the King with all Hell shields")
		return
	if game.items.count(item.id) != added or game.coins != 1234 or game.player.stats.damage_bonus != 300 or game.weapon_mastery.eligible:
		_fail("difficulty restart lost the configured build or granted normal progression")
		return
	menu.open_menu()
	if menu.difficulty_select.selected != 3 or menu.wave_number.value != 15:
		_fail("F4 reopened with a different difficulty or wave")
		return
	menu.difficulty_select.select(1)
	menu.wave_button.pressed.emit()
	if game.boss.difficulty.id != &"normal" or game.boss.acid_king_encounter.pressure.profile.health_thresholds.size() != 1 or BossEncounter.remaining(game.get_node("Enemies")).size() != 1:
		_fail("switching back to Normal retained Hell mechanics or a stale boss")
		return
	cheats.start_wave(5, &"hard")
	var saved: Dictionary = game.RUN_SNAPSHOT.capture(game)
	game.free()
	await process_frame
	session.save_run(saved)
	session.resume_requested = true
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	if not game.has_node("DebugCheatMenu") or game.coins != 1234 or game.wave.current_wave != 5 or game.items.count(item.id) != added or game.player.stats.damage_bonus != 300:
		_fail("modified build or cheat access was lost on resume: coins=%d wave=%d items=%d damage=%s" % [game.coins, game.wave.current_wave, game.items.count(item.id), game.player.stats.damage_bonus])
		return
	if game.wave.difficulty_id != &"hard" or session.selected_difficulty_id != &"hard" or game.boss.difficulty.id != &"hard":
		_fail("difficulty chosen in F4 was lost on save/resume")
		return
	session.clear_run()
	game.free()
	paused = false
	print("PASS debug_cheat_menu")
	finish()


func _key(_menu: DebugCheatMenu, key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	root.push_input(event, true)


func _fail(message: String) -> void:
	push_error(message)
	finish(1)
