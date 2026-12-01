extends "res://tests/support/test_runtime.gd"

## Wachstum: only the final blow of the very instance counts; every N final
## blows give Denti the weapon's attribute; each instance counts on its own,
## steps are capped per Mk tier, fusion keeps both counters, a snapshot keeps
## them, and Goldzahn's coin chance drops extra loot.

var game: Node2D
var player: Player

func _initialize() -> void:
	call_deferred("_run")

func _growth_weapon() -> WeaponData:
	var data: WeaponData = WeaponCatalog.by_id(&"turbo_drill").duplicate()
	data.growth_stat = &"armor"
	data.growth_amount = 1.0
	data.growth_kills = PackedInt32Array([3, 2, 2, 1])
	return data

func _enemy(health: float) -> Enemy:
	game._create_enemy(WaveController.PLAQUE, player.global_position + Vector2(400, 0))
	var enemy: Enemy = game.get_node("Enemies").get_child(-1)
	enemy.set_simulation_enabled(false)
	enemy.health = health
	enemy.max_health = health
	enemy.damage_reduction = 0
	return enemy

func _strike(weapon: WeaponInstance, health: float, damage: float) -> void:
	WeaponAttackShapes.hit(_enemy(health), weapon.data, weapon.tier, damage, false, player.items, Vector2.RIGHT, [], 1.0, false, weapon.instance_uid)

func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://weapon_growth_test.json"
	session.clear_run()
	session.pending_start_class_id = &"good_old_molar"
	session.pending_start_weapon_id = &"turbo_drill"
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	for frame in 4: await process_frame
	game.wave.set_process(false)
	player = game.player
	player.loadout.restore([{"id": "turbo_drill", "tier": 1}, {"id": "turbo_drill", "tier": 1}], false)
	var first: WeaponInstance = player.loadout.equipped()[0]
	var second: WeaponInstance = player.loadout.equipped()[1]
	for weapon in [first, second]:
		weapon.set_physics_process(false)
		weapon.data = _growth_weapon()
	var armor := player.stats.armor
	# A hit that does not kill counts nothing.
	_strike(first, 1000.0, 10.0)
	check(first.growth_kills == 0, "a hit without a kill was counted")
	# Final blows count only for the instance that dealt them.
	_strike(first, 5.0, 50.0)
	_strike(second, 5.0, 50.0)
	check(first.growth_kills == 1 and second.growth_kills == 1, "instances do not count their own final blows")
	_strike(first, 5.0, 50.0)
	_strike(first, 5.0, 50.0)
	check(first.growth_steps == 1 and first.growth_kills == 0, "three final blows did not give a step")
	check(is_equal_approx(player.stats.armor, armor + 1.0), "a growth step did not raise the attribute")
	# Steps stop at the cap of the tier.
	for kill in 3 * WeaponData.GROWTH_STEPS_PER_TIER + 6: _strike(first, 5.0, 50.0)
	check(first.growth_steps == first.data.growth_cap(1), "growth passed its cap")
	check(is_equal_approx(player.stats.armor, armor + float(first.data.growth_cap(1))), "capped growth still raised the attribute")
	# A snapshot keeps both numbers.
	var cap := first.data.growth_cap(1)
	var saved := player.loadout.save_data()
	player.loadout.restore(saved, false)
	var restored: WeaponInstance = player.loadout.equipped()[0]
	check(restored.growth_steps == cap and player.loadout.equipped()[1].growth_kills == 1, "growth lost on resume")
	# Goldzahn's chance drops extra loot on a final blow.
	var gold := player.loadout.equipped()[1]
	gold.data = _growth_weapon()
	gold.data.growth_coin_chance = 1.0
	var drops := [0]
	player.bonus_loot.connect(func(_at: Vector2, kind: StringName, _amount: int) -> void: drops[0] += 1 if kind == &"coin" else 0)
	_strike(gold, 5.0, 50.0)
	check(drops[0] == 1, "Goldzahn dropped no extra coin")
	# The weapon text names the growth.
	check(_growth_weapon().combat_text().contains("Wachstum"), "the weapon card does not show its growth")
	restored.data = _growth_weapon()
	var line := BuildPresentation.growth_line(restored)
	check(line.contains("Härte") and line.contains("voll"), "the equipped weapon does not show its progress: " + line)
	session.clear_run()
	print("PASS weapon_growth: final blows per instance, steps, cap, snapshot and coins" if failures.is_empty() else "FAIL weapon_growth")
	finish_checks()
