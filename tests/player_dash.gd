extends "res://tests/support/test_runtime.gd"

var game: Node2D
var player: Player

func _initialize() -> void:
	call_deferred("_run")

func _reset() -> void:
	for enemy in game.get_node("Enemies").get_children(): enemy.free()
	for shot in game.get_node("EnemyProjectiles").get_children(): shot.free()
	game.get_node("Enemies").set_physics_process(false)
	game.run_flow.enter(RunFlow.Phase.COMBAT)
	game.wave.active = true
	game.wave.set_process(false)
	player.set_physics_process(false)
	player.global_position = Vector2(500, 300)
	player.stats.max_health = 10000
	player.stats.health = 10000
	player.stats.armor = 0
	player.stats.dodge_chance = 0
	player.stats.dash_recovery_bonus = 0
	player.stats.shield_charges = 0
	player.hurt_time = 0
	player.dodge_time = 0
	player.status_effects.clear()
	player.dash.reset_wave()
	player.dash.last_direction = Vector2.DOWN
	paused = false

func _enemy(at: Vector2) -> Enemy:
	game._create_enemy(EnemyCatalog.PLAQUE, at)
	var enemy: Enemy = game.get_node("Enemies").get_child(-1)
	enemy.contact_damage = 10
	enemy.move_speed = 0
	game.get_node("Enemies").set_physics_process(false)
	return enemy

func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://player_dash_test.json"
	session.clear_run()
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	player = game.player
	player.loadout.restore([])
	game.set_process(false)
	_reset()
	for phase in [RunFlow.Phase.STARTER, RunFlow.Phase.COLLECTING, RunFlow.Phase.REWARDS, RunFlow.Phase.SHOP, RunFlow.Phase.STORY, RunFlow.Phase.ENDED]:
		game.run_flow.enter(phase)
		check(not player.try_dash() and player.dash.charge == 100, "dash started outside active combat")
	game.run_flow.enter(RunFlow.Phase.BOSS_OVERTIME)
	game.wave.active = false
	game.boss_pending = true
	check(player.try_dash(), "boss overtime rejected dash")
	game.boss_pending = false
	for direction in [Vector2.RIGHT, Vector2(1, 1), Vector2.DOWN]:
		_reset()
		player.stats.speed_bonus = 500
		check(player.dash.request(direction, true), "full dash was rejected")
		player._physics_process(0.16)
		check(player.global_position.distance_to(Vector2(500, 300) + direction.normalized() * 150) < 0.02, "dash distance depends on diagonal or move speed")
		check(not player.dash.active and player.dash.charge == 0 and player.hurt_time == 0 and player.dodge_time == 0, "dash gives protection or skips its recovery")
	player.stats.speed_bonus = 0
	# Growing the maximum does not accelerate recovery from an empty pool.
	for sample in [[0.0, 4.51], [100.0, 4.51], [400.0, 4.51]]:
		_reset()
		player.stats.dash_recovery_bonus = sample[0]
		player.dash.request(Vector2.RIGHT, true)
		player._physics_process(sample[1] - 0.01)
		check(not player.dash.ready_to_dash(), "dash became ready before cost and cooldown were available")
		player._physics_process(0.01001)
		check(player.dash.ready_to_dash(), "dash did not recharge at its expected time")
	# A larger pool stores multiple dashes; regeneration stays fixed at 25/s.
	_reset()
	player.stats.apply_upgrade(&"dash_recovery_bonus", 100)
	check(player.dash.capacity == 200 and player.dash.charge == 100, "capacity upgrade granted free charge or failed to expand the pool")
	player.dash.reset_wave()
	check(player.dash.request(Vector2.RIGHT, true) and player.dash.charge == 100, "dash did not spend exactly 100 from a 200-point pool")
	check(not player.try_dash() and player.dash.charge == 100, "stored second dash bypassed cooldown")
	player._physics_process(0.5)
	check(player.dash.charge < 200 and player.try_dash(), "second dash required a full pool instead of 100 points")
	player._physics_process(0.51)
	player.dash.charge = 0
	player._physics_process(8.0)
	check(is_equal_approx(player.dash.charge, 200), "200 stamina did not refill in eight seconds at the fixed rate")
	player.dash.charge = 0
	player._physics_process(1.0)
	check(is_equal_approx(player.dash.charge, 25), "capacity changed the fixed 25/s regeneration")
	game.hud.dash_indicator.refresh()
	check(game.hud.dash_indicator.vessel.label.text == "25" and game.hud.dash_indicator.caption.text == "/ 200", "HUD does not use the current stamina capacity")
	check(is_equal_approx(game.hud.dash_indicator.vessel.displayed_ratio, 0.125), "stamina fill still uses the old fixed maximum")
	check(game.hud.dash_indicator.tooltip_text.contains("8.0 s") and game.hud.dash_indicator.tooltip_text.contains("0.5 s Cooldown"), "dash tooltip misstates recharge or cooldown")
	player.stats.apply_upgrade(&"dash_recovery_bonus", -100)
	player.dash.charge = 100
	player.stats.apply_upgrade(&"dash_recovery_bonus", 100)
	player.dash.charge = 200
	player.stats.apply_upgrade(&"dash_recovery_bonus", -100)
	check(player.dash.charge == 100, "capacity loss left the pool overfilled")
	_reset()
	player.stats.dash_recovery_bonus = 400
	player.dash.reset_wave()
	player.dash.request(Vector2.RIGHT, true)
	player._physics_process(0.49)
	check(player.dash.charge > 99.99 and player.dash.cooldown > 0 and not player.try_dash(), "full charge bypassed cooldown")
	# The reported 300-stamina case: spend the entire bank in three quick dashes.
	_reset()
	player.stats.dash_recovery_bonus = 200
	player.dash.reset_wave()
	for index in 3:
		check(player.dash.request(Vector2.RIGHT, true), "300 stamina could not fund three consecutive dashes")
		check(is_equal_approx(player.dash.charge, 200 - index * 100), "regeneration replenished the bank between rapid dashes")
		player._physics_process(0.5)
	check(not player.try_dash() and player.dash.charge == 0, "empty bank permitted a fourth consecutive dash")
	player._physics_process(0.01)
	player._physics_process(3.99)
	check(not player.dash.ready_to_dash() and is_equal_approx(player.dash.charge, 99.75), "spent stamina regenerated faster with a 300-point maximum")
	player._physics_process(0.01001)
	check(player.dash.ready_to_dash() and player.dash.charge < 101, "one fixed-cost dash did not return after four seconds of regeneration")
	_reset()
	player.dash.charge = 99
	check(not player.try_dash() and player.dash.charge == 99, "partial charge is usable or invalid input spends it")
	player.dash.reset_wave()
	check(player.try_dash() and player.dash.direction == Vector2.DOWN, "first stationary dash does not point down")
	_reset()
	Input.action_press("move_left")
	check(player.try_dash() and player.dash.direction == Vector2.LEFT, "current movement direction was ignored")
	Input.action_release("move_left")
	player._physics_process(5)
	check(player.try_dash() and player.dash.direction == Vector2.LEFT, "stationary dash forgot last movement")
	_reset()
	# Shift stays free: pressed often it opens Windows' Sticky Keys prompt.
	var shift := InputEventKey.new()
	shift.physical_keycode = KEY_SHIFT
	shift.keycode = KEY_SHIFT
	shift.pressed = true
	root.push_input(shift, true)
	check(not player.dash.active, "Shift still triggers dash")
	shift.pressed = false
	root.push_input(shift, true)
	var press := InputEventKey.new()
	press.physical_keycode = KEY_SPACE
	press.keycode = KEY_SPACE
	press.pressed = true
	root.push_input(press, true)
	check(player.dash.active, "physical Space did not trigger dash")
	player._physics_process(5)
	press.echo = true
	root.push_input(press, true)
	check(not player.dash.active, "held Space repeated dash")
	press.echo = false
	press.pressed = false
	root.push_input(press, true)
	press.pressed = true
	root.push_input(press, true)
	check(player.dash.active, "released Space could not dash again")
	press.pressed = false
	root.push_input(press, true)
	for protection in ["none", "shield", "dodge", "roll", "hurt"]:
		_reset()
		var obstacle := _enemy(player.global_position + Vector2(75, 0))
		if protection == "shield": player.stats.shield_charges = 2
		if protection == "hurt": player.hurt_time = 0.4
		if protection == "dodge": player.dodge_time = 0.15
		if protection == "roll":
			player.stats.dodge_chance = 0.6
			player.stats.shield_charges = 1
			for seed_value in 100:
				player.stats.dodge_rng.seed = seed_value
				if player.stats.dodge_rng.randf() < 0.6:
					player.stats.dodge_rng.seed = seed_value
					break
		var before := player.stats.health
		player.dash.request(Vector2.RIGHT, true)
		player._physics_process(0.16)
		check(player.global_position.distance_to(Vector2(650, 300)) < 0.02 and not player.dash.active and player.dash.charge < 1, "enemy contact shortened dash: " + protection)
		obstacle.try_contact_hit()
		check(player.stats.health == before - (15 if protection == "none" else 0), "dash contact bonus was duplicated, blocked incorrectly or missing")
		if protection == "shield": check(player.stats.shield_charges == 1, "same contact consumed two shields")
		if protection == "roll": check(player.stats.shield_charges == 1, "passive dodge consumed a shield during dash")
	_reset()
	_enemy(player.global_position)
	player.dash.request(Vector2.RIGHT, true)
	player._physics_process(1.0)
	check(player.global_position.distance_to(Vector2(650, 300)) < 0.02 and player.stats.health == 9985, "starting inside an enemy blocked dash or skipped enhanced damage")
	_reset()
	var middle := _enemy(player.global_position + Vector2(75, 0))
	var contacts_before: int = game.telemetry.dash_contacts
	player.dash.request(Vector2.RIGHT, true)
	player._physics_process(0.08)
	check(player.dash.active and player.dash.remaining > 0 and player.stats.health == 9985, "mid-dash contact cancelled remaining motion or skipped bonus damage")
	player._physics_process(0.08)
	check(player.global_position.distance_to(Vector2(650, 300)) < 0.02 and player.stats.health == 9985, "a continued dash lost distance or double-hit the same enemy")
	check(game.telemetry.dash_contacts == contacts_before + 1, "dash contact telemetry counts duplicate body hits")
	_reset()
	var far := _enemy(player.global_position + Vector2(120, 0))
	far.contact_damage = 40
	_enemy(player.global_position + Vector2(60, 0))
	player.dash.request(Vector2.RIGHT, true)
	player._physics_process(0.16)
	check(player.global_position.distance_to(Vector2(650, 300)) < 0.02 and player.stats.health == 9985, "horde contacts were not resolved in travel order with normal i-frames")
	_reset()
	middle = _enemy(player.global_position)
	middle.try_contact_hit()
	check(player.stats.health == 9990, "ordinary enemy contact inherited dash penalty")
	_reset()
	middle = _enemy(player.global_position)
	player.dash.request(Vector2.RIGHT, true)
	middle.try_contact_hit()
	check(player.stats.health == 9985 and player.dash.active, "enemy-initiated contact during dash missed its bonus or stopped motion")
	player._physics_process(0.16)
	check(player.global_position.distance_to(Vector2(650, 300)) < 0.02 and player.stats.health == 9985, "enemy and dash sweeps charged the same body contact twice")
	_reset()
	player.dash.request(Vector2.RIGHT, true)
	player._physics_process(0.04)
	player.take_hit(20)
	check(player.dash.active and player.stats.health == 9980, "dash penalty leaked into non-contact damage")
	_reset()
	player.stats.armor = 15 # Half damage, applied after the contact multiplier.
	_enemy(player.global_position + Vector2(75, 0))
	player.dash.request(Vector2.RIGHT, true)
	player._physics_process(0.16)
	check(is_equal_approx(player.stats.health, 9992.5), "dash contact bypassed armor or multiplied damage twice")
	_reset()
	var charger := _enemy(player.global_position + Vector2(75, 100))
	charger.data = charger.data.duplicate()
	charger.data.attack_speed = 1000
	charger.attack_damage = 10
	charger.active_special_attack = EnemyData.SpecialAttack.DASH
	charger.special_phase = Enemy.SpecialPhase.ACTIVE
	charger.special_direction = Vector2.UP
	player.dash.request(Vector2.RIGHT, true)
	player._physics_process(0.16)
	check(not player.dash.active and player.global_position.distance_to(Vector2(650, 300)) < 0.02 and player.stats.health == 9985, "crossing charge blocked dash or missed its enhanced contact")
	_reset()
	player.global_position.x = player.arena.arena_size.x - DentiArena.PLAYER_MARGIN - 10
	player.dash.request(Vector2.RIGHT, true)
	player._physics_process(0.16)
	check(player.global_position.x <= player.arena.arena_size.x - DentiArena.PLAYER_MARGIN and not player.dash.active and player.dash.charge < 1, "arena boundary did not stop/spend dash")
	_reset()
	var wall := StaticBody2D.new()
	wall.position = Vector2(580, 300)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20, 100)
	collision.shape = shape
	wall.add_child(collision)
	game.add_child(wall)
	await physics_frame
	await physics_frame
	_enemy(Vector2(700, 300))
	contacts_before = game.telemetry.dash_contacts
	player.dash.request(Vector2.RIGHT, true)
	player._physics_process(0.16)
	check(player.global_position.x < 570 and not player.dash.active and player.stats.health == 10000, "dash crossed a wall or hit an enemy beyond the stopped path")
	check(game.telemetry.dash_contacts == contacts_before, "wall collision was counted as enemy contact")
	wall.free()
	for long_frame in [0.16, 1.0]:
		_reset()
		var shot := EnemyProjectilePatterns.acquire(game.get_node("EnemyProjectiles"))
		shot.launch(player.global_position + Vector2(75, -100), Vector2.DOWN, 1250, 20, player, Color.GREEN, 5)
		player.dash.request(Vector2.RIGHT, true)
		player._physics_process(long_frame)
		shot._physics_process(long_frame)
		check(player.stats.health == 9980 and not shot.is_inside_tree(), "dash tunneled through a moving projectile on a long frame")
	_reset()
	var pulse := _enemy(player.global_position + Vector2(75, 40))
	pulse.data = pulse.data.duplicate()
	pulse.data.radius = 5
	pulse.data.attack_radius = 50
	pulse.attack_damage = 20
	pulse.active_special_attack = EnemyData.SpecialAttack.PULSE
	pulse.special_phase = Enemy.SpecialPhase.WARNING
	pulse.special_timer = 0.08
	player.dash.request(Vector2.RIGHT, true)
	player._physics_process(0.16)
	pulse._process_special(0.16, Vector2.ZERO)
	check(player.stats.health == 9980, "dash tunneled through an activating damage area")
	player.hurt_time = 0
	player.stats.health = 10000
	pulse.special_phase = Enemy.SpecialPhase.WARNING
	pulse.special_timer = 0.16
	pulse._process_special(0.16, Vector2.ZERO)
	check(player.stats.health == 10000, "a warning dealt damage retroactively after dash escaped it")
	_reset()
	player.stats.dash_recovery_bonus = 150
	player.dash.reset_wave()
	player.dash.request(Vector2.RIGHT, true)
	player._physics_process(0.06)
	var saved: Dictionary = game.RUN_SNAPSHOT.capture(game)
	var remainder := player.dash.remaining
	var cooldown := player.dash.cooldown
	paused = true
	for frame in 3: await process_frame
	check(player.dash.remaining == remainder and player.dash.cooldown == cooldown and not player.try_dash(), "pause advanced or refilled dash")
	check(session.save_run(saved) == OK, "dash save failed")
	game.free()
	session.resume_requested = true
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	player = game.player
	check(is_equal_approx(player.dash.remaining, remainder) and is_equal_approx(player.dash.cooldown, cooldown) and player.dash.charge == 150 and player.dash.capacity == 250, "resume refilled or lost active dash and stored stamina")
	paused = false
	game.wave.set_process(false)
	player.set_physics_process(false)
	_enemy(player.global_position + Vector2(50, 0))
	player._physics_process(remainder)
	check(not player.dash.active and player.global_position.distance_to(Vector2(650, 300)) < 0.02 and player.stats.health == 9985, "resumed dash did not cross a newly encountered enemy with bonus damage")
	saved.player.erase("dash")
	saved.player.stats.erase("dash_recovery_bonus")
	check(not RunSaveData.normalize(saved).is_empty(), "legacy dash-less save was rejected")
	player.dash.restore({})
	player.stats.load_save_data(saved.player.stats)
	check(player.dash.ready_to_dash() and player.stats.dash_recovery_bonus == 0, "old save lacks full base charge")
	var corrupt: Dictionary = saved.duplicate(true)
	corrupt.player.dash = {"direction": ["bad", 1]}
	check(RunSaveData.normalize(corrupt).is_empty(), "malformed dash vector was accepted")
	check(game.telemetry.dashes > 0, "dash telemetry did not survive restore")
	player.stats.dash_recovery_bonus = 400
	game._show_level_choice()
	for choice: UpgradeData in game.choice_panel.current_upgrades:
		check(choice.stat != &"dash_recovery_bonus", "capped recovery was offered again")
	check(DentiAttributes.Type.DODGE == 10 and DentiAttributes.Type.DASH_RECOVERY == 11, "dash changed existing attribute IDs")
	player.stats.dash_recovery_bonus = 390
	var upgrade: UpgradeData = load("res://data/upgrades/wurzelkraft.tres").with_tier(4).with_stat_context(player.stats)
	check(upgrade.amount == 10 and upgrade.effect_text() == "+10 Wurzelkraft", "upgrade cap or stamina unit is wrong")
	player.dash.charge = 241
	player.dash.remaining = 0
	player.dash.cooldown = 0.5
	player.dash.recovery = 0.1
	var restored := PlayerDash.new()
	restored.stats = player.stats
	restored.restore(JSON.parse_string(JSON.stringify(player.dash.save_data())))
	check(restored.charge == 241 and restored.cooldown == 0.5 and restored.recovery == 0.1 and not restored.active, "partly recharging cooldown save changed phase or truncated stored stamina")
	player.stats.dash_recovery_bonus = 0
	game.items.acquire(ItemCatalog.by_id(&"mint_essence"))
	game.items.acquire(ItemCatalog.by_id(&"sugar_2"))
	check(player.stats.dash_recovery_bonus == 25, "shop items do not modify authoritative dash recovery")
	_check_contact_grace()
	session.clear_run()
	game.free()
	paused = false
	if failures.is_empty(): print("Dash movement, gates, collision, hazards, input, pause and save compatibility passed")
	finish_checks()


## Assassin-style pass-through dash: contact stays harmless briefly after the dash.
func _check_contact_grace() -> void:
	check(PlayerDash.DEFAULT.contact_grace == 0.0, "the shared dash gained a contact grace")
	var assassin: PlayerClassData = load("res://data/classes/assassin.tres")
	check(assassin.valid() and assassin.dash_override.contact_grace > 0.0, "assassin lacks its contact grace")
	var default_config := player.dash.config
	player.dash.config = assassin.dash_override
	var grace := player.dash.config.contact_grace
	_reset()
	player.dash.request(Vector2.RIGHT, true)
	player._physics_process(player.dash.config.duration)
	check(not player.dash.active and player.dash.in_contact_grace(), "dash end did not start the contact grace")
	var waiting := _enemy(player.global_position + Vector2(10, 0))
	waiting.try_contact_hit()
	check(player.stats.health == 10000, "enemy contact right after the dash dealt damage")
	player.take_hit(20)
	check(player.stats.health == 9980, "contact grace blocked non-contact damage")
	var restored := PlayerDash.new()
	restored.stats = player.stats
	restored.config = player.dash.config
	restored.restore(JSON.parse_string(JSON.stringify(player.dash.save_data())))
	check(is_equal_approx(restored.grace, player.dash.grace), "save lost the contact grace")
	player.hurt_time = 0
	player._physics_process(grace + 0.01)
	check(not player.dash.in_contact_grace(), "contact grace did not expire")
	_enemy(player.global_position + Vector2(10, 0)).try_contact_hit()
	check(player.stats.health == 9970, "contact after the grace dealt no damage")
	# Stopping early at a wall also grants the grace; a new wave clears it.
	_reset()
	player.global_position.x = player.arena.arena_size.x - DentiArena.PLAYER_MARGIN - 10
	player.dash.request(Vector2.RIGHT, true)
	player._physics_process(player.dash.config.duration)
	check(player.dash.in_contact_grace(), "wall-stopped dash skipped the contact grace")
	player.dash.reset_wave()
	check(not player.dash.in_contact_grace(), "contact grace survived a new wave")
	player.dash.config = default_config
