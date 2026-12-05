extends "res://tests/support/test_runtime.gd"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_weapon_rework.json"
	session.clear_run()
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	game.wave.active = false
	var brush := WeaponCatalog.by_id(&"magic_toothbrush")
	var drill := WeaponCatalog.by_id(&"turbo_drill")
	var whip := WeaponCatalog.by_id(&"floss_whip")
	var water := WeaponCatalog.by_id(&"water_jet")
	var crown := WeaponCatalog.by_id(&"crown_launcher")
	var mirror := WeaponCatalog.by_id(&"enamel_mirror")
	var scaler := WeaponCatalog.by_id(&"plaque_scaler")
	var mortar := WeaponCatalog.by_id(&"mouthwash_mortar")
	if not whip.combat_text().contains("Blutung: 1,8 Schaden/s") or not scaler.combat_text().contains("Blutung") or not water.combat_text().contains("Macht 2,5 s nass"):
		_fail("weapon status effects are missing from combat information")
		return
	if brush.projectile_count_at_tier(1) != 1 or brush.projectile_count_at_tier(3) != 2 or brush.projectile_count_at_tier(4) != 3:
		_fail("brush projectile tiers were not loaded")
		return
	if not brush.stats_text(4).contains("3 Geschosse") or _base_dps(brush, 4) <= brush.damage_at_tier(4) / brush.interval_at_tier(4):
		_fail("brush tier traits were missing from shop information")
		return
	if whip.range_at_tier(4) != 210.0 or crown.pierce_at_tier(1) != 1 or crown.pierce_at_tier(4) != 3 or mortar.splash_at_tier(4) != 115.0:
		_fail("crowd-clear weapon tiers were not loaded")
		return
	if water.base_damage != 11.0 or water.knockback_at_tier(4) != 30.0 or scaler.base_damage != 16.0 or mirror.base_damage != 26.0:
		_fail("single-target balance values were not loaded")
		return
	if not is_equal_approx(brush.damage_at_tier(4), 39.6) or not is_equal_approx(mortar.damage_at_tier(4), 97.2):
		_fail("weapon-specific damage tiers were not applied")
		return
	var boss: Enemy = load("res://scenes/enemies/enemy.tscn").instantiate()
	boss.configure(WaveController.BOSS, game.player)
	if not is_equal_approx(drill.damage_against(boss, 100.0, 4), 140.0):
		_fail("drill boss bonus did not scale with tier")
		return
	boss.free()
	game._create_enemy(WaveController.PLAQUE, game.player.global_position + Vector2(180.0, 0.0))
	var enemy: Enemy = game.get_node("Enemies").get_child(-1)
	enemy.health = 1000.0
	enemy.max_health = 1000.0
	enemy.set_physics_process(false)
	enemy.take_damage(5.0, whip)
	if enemy.bleed_stacks != 1 or not is_equal_approx(enemy.bleed_dps, 1.8):
		_fail("floss whip did not cause its own bleed")
		return
	var before_bleed: float = enemy.health
	enemy._physics_process(1.01)
	if enemy.health >= before_bleed:
		_fail("weapon bleed did not deal damage over time")
		return
	enemy.take_damage(5.0, scaler)
	if enemy.bleed_stacks != 2:
		_fail("plaque scaler did not build bleed")
		return
	enemy.take_damage(5.0, water)
	if enemy.wet_time < 2.5:
		_fail("water jet did not wet without an item")
		return
	game.items.acquire(ShopController.by_id(&"floss_reel"))
	enemy.take_damage(5.0, whip)
	if enemy.bleed_stacks != 3 or enemy.bleed_dps < 4.79:
		_fail("floss reel did not strengthen one bleed stack per hit")
		return
	game.items.acquire(ShopController.by_id(&"conductive_varnish"))
	enemy.wet_time = 0.0
	enemy.take_damage(5.0, water)
	if enemy.wet_time < 3.0:
		_fail("conductive varnish did not extend weapon wet")
		return
	game.player.loadout.restore([{"id": "magic_toothbrush", "tier": 3}])
	game.player.loadout.equipped()[0]._physics_process(0.016)
	if game.get_node("Projectiles").get_child_count() != 2:
		_fail("tier III brush did not fire two projectiles")
		return
	for projectile in game.get_node("Projectiles").get_children():
		projectile.free()
	game.player.loadout.restore([{"id": "magic_toothbrush", "tier": 4}])
	game.player.loadout.equipped()[0]._physics_process(0.016)
	if game.get_node("Projectiles").get_child_count() != 3:
		_fail("tier IV brush did not fire three projectiles")
		return
	session.clear_run()
	print("Denti weapon rework test passed")
	finish(0)


func _fail(message: String) -> void:
	root.get_node("GameSession").clear_run()
	push_error(message)
	finish(1)


func _base_dps(weapon: WeaponData, tier: int) -> float:
	var stats := new_stats()
	stats.crit_chance = 0.0
	var result := weapon.estimated_dps(tier, stats)
	stats.free()
	return result
