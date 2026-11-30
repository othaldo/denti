extends "res://tests/support/test_runtime.gd"

## Schilde als Waffenart: the bash strikes only in Denti's shown walk direction,
## stuns normal enemies, gives bosses a Blöße, scales with Schmelz, and the
## stun survives a snapshot round trip.

const SHIELDS: Array[StringName] = [&"enamel_shield", &"tartar_spike_shield"]

var game: Node2D
var player: Player

func _initialize() -> void:
	call_deferred("_run")

func _enemy(offset: Vector2) -> Enemy:
	game._create_enemy(WaveController.PLAQUE, player.global_position + offset)
	var enemy: Enemy = game.get_node("Enemies").get_child(-1)
	enemy.set_simulation_enabled(false)
	enemy.health = 10000
	enemy.max_health = 10000
	enemy.damage_reduction = 0
	return enemy

func _clear_enemies() -> void:
	for enemy in game.get_node("Enemies").get_children(): enemy.queue_free()
	await process_frame

func _equip(id: StringName) -> WeaponInstance:
	player.loadout.restore([{"id": str(id), "tier": 1}], false)
	var weapon: WeaponInstance = player.loadout.equipped()[0]
	weapon.set_physics_process(false)
	weapon.cooldown = 0.0
	weapon.attack_time = 0.0
	weapon.engagement_pending = false
	return weapon

func _face(heading: DentiLocomotion.Heading) -> void:
	player.locomotion.facing = heading

func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://shield_bash_test.json"
	session.clear_run()
	session.pending_start_class_id = &"good_old_molar"
	session.pending_start_weapon_id = &"turbo_drill"
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	for frame in 4: await process_frame
	game.wave.set_process(false)
	player = game.player
	_catalog()
	await _direction()
	await _stun()
	await _boss_exposure()
	_scaling()
	await _snapshot()
	session.clear_run()
	print("PASS shield_bash: walk-direction bash, stun, Blöße, Schmelz scaling and snapshot" if failures.is_empty() else "FAIL shield_bash")
	finish_checks()

func _catalog() -> void:
	for id in SHIELDS:
		var data := WeaponCatalog.by_id(id)
		check(data != null and data in WeaponCatalog.ALL, "%s missing from the weapon catalog" % id)
		if data == null: continue
		check(data.attack_mode == &"bash" and &"shield" in data.class_roles, "%s is not a shield" % id)
		check(data.health_scaling > 0.0, "%s does not scale with Schmelz" % id)
		check(WeaponEligibility.allowed(data, ClassCatalog.by_id(&"guardian")), "the Hüter cannot carry %s" % id)
		check(WeaponEligibility.allowed(data, ClassCatalog.DEFAULT), "other classes cannot carry %s" % id)

## Only the front cone in the shown heading is struck, never behind.
func _direction() -> void:
	var weapon := _equip(&"enamel_shield")
	_face(DentiLocomotion.Heading.EAST)
	var ahead := _enemy(Vector2(70, 0))
	var behind := _enemy(Vector2(-70, 0))
	var targets := weapon.bash_targets()
	check(targets.size() == 1 and targets[0] == ahead, "the bash does not pick only the enemy ahead")
	weapon._bash_when_ready()
	check(ahead.health < 10000 and is_equal_approx(behind.health, 10000), "the bash struck behind Denti")
	_face(DentiLocomotion.Heading.WEST)
	weapon.cooldown = 0.0
	weapon.attack_time = 0.0
	weapon._bash_when_ready()
	check(behind.health < 10000, "turning around does not turn the bash")
	await _clear_enemies()

func _stun() -> void:
	var weapon := _equip(&"enamel_shield")
	weapon.data = weapon.data.duplicate()
	weapon.data.stun_chance = 1.0
	weapon.data.stun_seconds = 1.0
	_face(DentiLocomotion.Heading.EAST)
	var target := _enemy(Vector2(70, 0))
	weapon._bash_when_ready()
	check(target.is_stunned(), "a certain stun did not stun")
	# A stunned enemy stands still and does not bite.
	target.set_simulation_enabled(true)
	var at := target.global_position
	for frame in 20: target._physics_process(1.0 / 60.0)
	check(target.global_position == at, "a stunned enemy kept moving")
	for frame in 50: target._physics_process(1.0 / 60.0)
	check(not target.is_stunned(), "the stun never ended")
	# Elites recover in half the time.
	var elite := _enemy(Vector2(0, 90))
	elite.data = elite.data.duplicate()
	elite.data.is_elite = true
	elite.apply_stun(1.0)
	check(is_equal_approx(elite.stun_time, Enemy.ELITE_STUN_FACTOR), "an elite is stunned as long as trash")
	await _clear_enemies()

## Bosses are never stunned; a Blöße raises weapon damage taken instead.
func _boss_exposure() -> void:
	var boss := _enemy(Vector2(0, 120))
	boss.data = boss.data.duplicate()
	boss.data.is_boss = true
	boss.apply_stun(1.0)
	check(not boss.is_stunned() and boss.stagger_time > 0.0, "a boss was stunned instead of exposed")
	var dummy := _enemy(Vector2(0, -120))
	var weapon := WeaponCatalog.by_id(&"enamel_shield")
	var plain := dummy.take_damage(50.0, weapon)
	dummy.stagger_time = 1.0
	var exposed := dummy.take_damage(50.0, weapon)
	check(is_equal_approx(exposed, plain * (1.0 + Enemy.STAGGER_BONUS)), "a Blöße does not raise weapon damage")
	await _clear_enemies()

func _scaling() -> void:
	var data := WeaponCatalog.by_id(&"enamel_shield")
	var low := data.raw_damage_with_stats(1, player.stats)
	player.stats.max_health += 50.0
	var high := data.raw_damage_with_stats(1, player.stats)
	player.stats.max_health -= 50.0
	check(is_equal_approx(high - low, 50.0 * data.health_scaling), "the bash does not grow with Schmelz")

func _snapshot() -> void:
	var enemy := _enemy(Vector2(0, 150))
	enemy.stun_time = 0.7
	enemy.stagger_time = 0.4
	var saved := enemy.save_state()
	enemy.stun_time = 0.0
	enemy.stagger_time = 0.0
	enemy.restore_state(saved)
	check(is_equal_approx(enemy.stun_time, 0.7) and is_equal_approx(enemy.stagger_time, 0.4), "stun or Blöße lost on resume")
	await _clear_enemies()
