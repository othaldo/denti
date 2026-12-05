extends "res://tests/support/test_runtime.gd"
## Honorar, Rabattmarken, Altgold-Ankauf and Glanzprämie in the real game flow.

const IDS: Array[StringName] = [&"harvest_1", &"harvest_2", &"harvest_3", &"harvest_plan",
	&"discount_stamps", &"old_gold", &"crit_bounty"]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_economy_harvest_run.json"
	session.clear_run()
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	paused = true
	game.wave.active = false
	for index in IDS.size():
		var item := ItemCatalog.by_id(IDS[index])
		var icon := DentiUIIcons.item(item.icon_index) as AtlasTexture if item != null else null
		check(item != null and item.icon_index == DentiUIIcons.HARVEST_ICON_START + index and icon != null and icon.atlas.resource_path.ends_with("item_icons_harvest.png"), "economy item missing or on the wrong atlas cell: " + str(IDS[index]))
	var items: ItemInventory = game.items

	# Honorar is a stat: paid at wave end, then grows by 5 % (rounded up) plus Vorsorgeplan.
	var stats: PlayerStats = game.player.stats
	check(items.harvest() == 0 and items.collect_harvest(3) == 0 and is_zero_approx(stats.harvest), "harvest without items paid or grew")
	items.acquire(ItemCatalog.by_id(&"harvest_1"))
	items.acquire(ItemCatalog.by_id(&"harvest_2"))
	check(items.harvest() == 17 and is_equal_approx(stats.harvest, 17.0), "harvest items do not add to the Honorar stat")
	check(items.collect_harvest(3) == 17 and items.harvest() == 18, "harvest did not pay once and grow by 5 % rounded up")
	items.acquire(ItemCatalog.by_id(&"harvest_plan"))
	check(items.collect_harvest(4) == 18 and items.harvest() == 18 + 1 + 6, "Vorsorgeplan did not add its growth")
	var grown: int = items.harvest()
	items.collect_harvest(WaveController.MAX_WAVES)
	check(items.harvest() == grown, "harvest kept growing after the final regular wave")
	check(DentiAttributes.Type.HARVEST in DentiAttributes.ACTIVE and DentiAttributes.value_text(stats, DentiAttributes.Type.HARVEST) == str(grown), "Honorar is not an always-visible attribute")

	# Save/resume keeps the stat; class states from before the stat still load.
	var restored := PlayerStats.new()
	check(restored.load_save_data(stats.to_save_data(), stats.class_save_data()) and roundi(restored.harvest) == grown, "Honorar did not survive save/resume")
	restored.free()
	var legacy := stats.class_save_data()
	legacy.raw_stats.erase("harvest")
	restored = PlayerStats.new()
	check(ClassCatalog.valid_state(legacy) and restored.load_save_data(stats.to_save_data(), legacy) and roundi(restored.harvest) == grown, "a class state without Honorar was rejected or lost it")
	restored.free()
	var broken := stats.class_save_data()
	broken.raw_stats.erase("luck")
	check(not ClassCatalog.valid_state(broken), "a class state missing an older stat was accepted")

	# Level-ups and free talent nodes offer Honorar like any attribute.
	var honorar: UpgradeData = load("res://data/upgrades/honorar.tres")
	check(honorar in game.UPGRADES and honorar.with_tier(4).amount == 16.0 and honorar.attribute_icon() == 12 and DentiUIIcons.stat(12) != null, "Honorar upgrade missing from the attribute pool")
	var talent_stats := PlayerStats.new()
	talent_stats.begin_class(ClassCatalog.by_id(&"assassin"))
	var tree := TalentProgression.new()
	tree.enabled = true
	tree.prepare(5, 2, 0)
	for id in [&"care_a_health", &"care_a_armor", &"care_a_regen"]: tree.plan_talent(id, talent_stats, game.UPGRADES, 5)
	check(tree.free_choices(talent_stats, game.UPGRADES).has(&"harvest"), "free node does not offer Honorar")
	check(tree.plan_talent(&"care_free_1", talent_stats, game.UPGRADES, 5, &"harvest") and tree.commit(talent_stats, game.UPGRADES, 5, true) and talent_stats.harvest >= 5.0, "free node could not grant Honorar")
	talent_stats.free()

	# The real wave end pays interest-free harvest into the wallet before the shop.
	game.coins = 0
	game.rewards.begin_wave()
	game.rewards.begin_collection()
	game.collecting_wave_loot = true
	game.wave_loot_remaining = 0
	var expected: int = items.harvest()
	game._finish_loot_collection()
	check(game.coins == expected and expected > 0, "wave end did not pay the harvest (%d of %d)" % [game.coins, expected])
	check(int(PostWaveHub.wave_report(game.telemetry, false).get("fee", 0)) == expected, "the Bonusheft report does not show the paid Honorar")

	# Rabattmarken: new offers are cheaper, open offers are repriced, reservations keep their price.
	game.wave.current_wave = 10
	game.coins = 1000
	game._open_shop()
	var plain_prices: Array[int] = []
	for offer in game.shop.offers: plain_prices.append(offer.price)
	var stamps: ShopOfferData = ItemCatalog.by_id(&"discount_stamps").duplicate()
	stamps.price = 1
	game.shop.offers[0] = stamps
	game.shop.reserved[1] = true
	var reserved_price: int = game.shop.offers[1].price
	game._on_shop_buy(0)
	check(items.count(&"discount_stamps") == 1 and is_equal_approx(items.shop_price_factor(), 0.95), "Rabattmarken were not bought")
	check(game.shop.offers[1].price == reserved_price, "a reserved offer changed its locked price")
	for index in [2, 3]:
		check(game.shop.offers[index].price == maxi(roundi(plain_prices[index] * 0.95), 1), "an open offer was not repriced after Rabattmarken")
	game._on_shop_reroll()
	for index in [0, 2, 3]:
		var offer: ShopOfferData = game.shop.offers[index]
		var template := ShopController.by_id(offer.id)
		var base: int = ShopController.weapon_offer(template, offer.weapon_tier).price if offer.weapon_data != null else template.price
		check(offer.price == maxi(roundi(EconomyRules.shop_price(base, 10) * 0.95), 1), "a new offer ignored Rabattmarken")

	# Altgold-Ankauf: weapon sales and scrapping pay 35 % more.
	var weapon: WeaponInstance = game.player.loadout.equipped()[0]
	weapon.invested_coins = 40
	check(game.player.loadout.refund_for(0) == 20 and items.scrap_value(10) == 10, "baseline resale values changed")
	items.acquire(ItemCatalog.by_id(&"old_gold"))
	check(game.player.loadout.refund_for(0) == 27 and items.scrap_value(10) == 14, "Altgold-Ankauf did not raise sale and scrap values")

	# Glanzprämie: a critical killing blow on a normal enemy may drop a coin.
	game._on_shop_continue()
	game.wave.active = true
	var drops: Array[int] = []
	game.player.bonus_loot.connect(func(_at: Vector2, kind: StringName, amount: int) -> void:
		if kind == &"coin": drops.append(amount))
	game._create_enemy(WaveController.PLAQUE, game.player.position + Vector2(200.0, 0.0))
	var enemy: Enemy = game.get_node("Enemies").get_child(-1)
	enemy.set_simulation_enabled(false)
	enemy.health = 0.0
	items.on_weapon_hit(enemy, 1.0, weapon.data, true)
	check(drops.is_empty(), "Glanzprämie paid without the item")
	for copy in 3: items.acquire(ItemCatalog.by_id(&"crit_bounty"))
	items.acquire(ItemCatalog.by_id(&"crit_bounty"))
	check(items.count(&"crit_bounty") == 3, "Glanzprämie ignored its stack limit")
	seed(4242)
	for attempt in 200: items.on_weapon_hit(enemy, 1.0, weapon.data, true)
	var crit_coins := drops.size()
	for attempt in 200: items.on_weapon_hit(enemy, 1.0, weapon.data, false)
	enemy.health = 10.0
	for attempt in 200: items.on_weapon_hit(enemy, 1.0, weapon.data, true)
	check(crit_coins > 80 and crit_coins < 160 and drops.size() == crit_coins, "Glanzprämie paid %d coins in 200 crit kills, or paid for non-crits/survivors" % crit_coins)

	paused = false
	session.clear_run()
	print("Denti harvest and shop-economy items test passed" if failures.is_empty() else str(failures))
	finish_checks()
