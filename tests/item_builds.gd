extends "res://tests/support/test_runtime.gd"
## Build-defining items (docs/ITEM_BUILD_EXPANSION.md) and item meta unlocks.

func _initialize() -> void:
	call_deferred("_run")


func _item(id: StringName) -> ShopOfferData:
	return ShopController.by_id(id)


func _check_build_icons() -> void:
	var ids: Array[StringName] = [
		&"dental_chair", &"fairy_glitter", &"slow_drill", &"anesthetic", &"gap_tooth", &"full_set", &"veneer",
		&"dice_cup", &"trophy_tooth", &"root_canal", &"plaster", &"tally_tooth", &"boss_slayer",
	]
	for cell in ids.size():
		var item := _item(ids[cell])
		check(item != null, "build item missing from catalog: %s" % ids[cell])
		if item == null:
			continue
		check(item.icon_index == 141 + cell, "wrong icon index for %s" % item.id)
		var icon := item.icon_texture if item.icon_texture != null else DentiUIIcons.item(item.icon_index)
		var texture := icon as AtlasTexture
		var expected_region := Rect2((cell % 7) * 256, floori(float(cell) / 7.0) * 256, 256, 256)
		check(texture != null and texture.atlas.resource_path == "res://assets/items/item_icons_builds.png"
			and texture.region == expected_region, "wrong build atlas cell for %s" % item.id)


func _run() -> void:
	_check_build_icons()
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_item_builds.json"
	session.resume_requested = false
	session.clear_run()
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	paused = true
	game.wave.active = false
	var items: ItemInventory = game.items
	var player: Player = game.player
	var stats: PlayerStats = player.stats
	player.is_moving = false

	# Behandlungsstuhl: missing movement becomes regeneration.
	check(items.acquire(_item(&"dental_chair")) and is_equal_approx(stats.speed_bonus, -15.0), "dental chair did not slow Denti")
	check(is_equal_approx(items.situational_regen(), 3.75), "dental chair regen: %s" % items.situational_regen())

	# Betäubungsspritze: standing still guards, moving exposes.
	items.acquire(_item(&"anesthetic"))
	check(is_equal_approx(items.situational_dodge(), 0.15) and is_equal_approx(items.situational_regen(), 5.75), "anesthetic does not reward standing still")
	player.is_moving = true
	check(is_equal_approx(items.situational_dodge(), -0.05) and is_equal_approx(items.situational_regen(), 3.75), "anesthetic does not punish moving")
	stats.situational_dodge = -0.05
	check(stats.effective_dodge_chance() == 0.0, "negative situational dodge goes below zero")
	stats.situational_dodge = 0.0
	player.is_moving = false

	# Zahnfee-Glitzer: luck converts to weapon crit with a cap.
	items.acquire(_item(&"fairy_glitter"))
	stats.luck = 50.0
	check(is_equal_approx(items.bonus_crit(), 0.05), "fairy glitter crit at 50 luck: %s" % items.bonus_crit())
	stats.luck = 1000.0
	check(is_equal_approx(items.bonus_crit(), ItemInventory.LUCK_CRIT_CAP), "fairy glitter crit is not capped")
	stats.luck = 0.0

	# Lückenzahn: free roots give damage and tempo.
	var weapon: WeaponInstance = player.loadout.equipped()[0]
	var free := stats.root_capacity - player.loadout.used_slots()
	var factor_before: float = items.attack_interval_factor()
	items.acquire(_item(&"gap_tooth"))
	check(free > 0 and items.free_roots() == free, "gap tooth miscounts free roots")
	check(items.attack_interval_factor() < factor_before, "gap tooth does not speed up attacks")

	# Komplettgebiss: only further weapons of the same damage type count.
	items.acquire(_item(&"full_set"))
	check(items.same_type_bonus(weapon.data) == 0.0, "full set rewards a single weapon")
	player.loadout.acquire(weapon.data)
	check(is_equal_approx(items.same_type_bonus(weapon.data), 5.0), "full set ignores a matching weapon: %s" % items.same_type_bonus(weapon.data))

	# Langsamer Bohrer: a minimum weapon cooldown.
	items.acquire(_item(&"slow_drill"))
	check(weapon.attack_interval() >= 0.8 - 0.0001, "slow drill leaves fast cooldowns: %s" % weapon.attack_interval())
	check(items.minimum_interval(WeaponCatalog.by_id(&"planting_staff")) == 0.0, "slow drill restricts plant staffs")

	# Wurzelbehandlung: attack tempo below half health.
	items.acquire(_item(&"root_canal"))
	stats.health = stats.max_health
	var healthy: float = items.attack_interval_factor()
	stats.health = stats.max_health * 0.3
	check(items.attack_interval_factor() < healthy, "root canal does not speed up attacks at low health")
	stats.health = stats.max_health

	# Trophäenzahn: elites and bosses pay extra.
	items.acquire(_item(&"trophy_tooth"))
	check(items.on_kill(Vector2.ZERO, false, true) == 3 and items.on_kill(Vector2.ZERO, false, false) == 0, "trophy tooth pays for the wrong kills")

	# Pflaster: only the first real hit of a wave is softened.
	items.acquire(_item(&"plaster"))
	items.on_wave_start()
	check(is_equal_approx(items.first_hit_factor(), 0.5), "plaster does not soften the first hit")
	items.consume_first_hit()
	check(items.first_hit_factor() == 1.0, "plaster softens more than one hit")
	items.on_wave_start()
	check(is_equal_approx(items.first_hit_factor(), 0.5), "plaster does not reset per wave")

	# Kerbholzzahn: kills stack damage until the wave ends.
	items.acquire(_item(&"tally_tooth"))
	for index in 50:
		items.on_kill(Vector2.ZERO, false)
	check(is_equal_approx(items.tally_bonus(), 2.0), "tally tooth bonus after 50 kills: %s" % items.tally_bonus())
	var saved := items.save_data()
	items.on_wave_start()
	check(items.tally_bonus() == 0.0, "tally tooth keeps its bonus into the next wave")
	items.restore(saved)
	check(is_equal_approx(items.tally_bonus(), 2.0) and items.first_hit_guarded == false, "tally or plaster state did not survive continue")

	# Bossbezwinger: the bonus is limited to elites and bosses.
	items.acquire(_item(&"boss_slayer"))
	check(is_equal_approx(items.power(&"elite_bonus"), 0.15), "boss slayer bonus missing")

	# Würfelbecher: the first reroll of a shop is free and does not raise the price.
	items.acquire(_item(&"dice_cup"))
	game.shop.open_shop(3, 0.0, player.loadout, items)
	var cost: int = game.shop.reroll_cost
	check(game.shop.reroll_price() == 0 and cost > 0, "dice cup does not offer a free reroll")
	game.shop.reroll(3, 0.0, player.loadout, items)
	check(game.shop.reroll_price() == cost and game.shop.reroll_cost == cost, "free reroll changed the paid price")

	# Meta unlocks: locked items stay out of offers until their counter is reached.
	var progression := ProgressionStore.new()
	check(not ItemUnlocks.unlocked(&"plaster", progression) and ItemUnlocks.unlocked(&"veneer", progression), "item unlock rules are wrong")
	var before := progression.meta_snapshot()
	progression.counters["deaths"] = 3
	var opened := ItemUnlocks.newly_unlocked(before, progression)
	check(opened.size() == 1 and opened[0] == &"plaster", "plaster did not open after three deaths")
	check(ItemUnlocks.requirement(&"tally_tooth", progression).contains("Kills"), "tally tooth requirement text")
	var fresh := ItemInventory.new()
	items.add_sibling(fresh)
	fresh.item_available = func(id: StringName) -> bool: return id != &"boss_slayer"
	check(not fresh.can_offer(_item(&"boss_slayer")) and fresh.can_offer(_item(&"veneer")), "locked item reached the shop pool")
	fresh.queue_free()

	paused = false
	session.clear_run()
	finish_checks()
