extends "res://tests/support/test_runtime.gd"

## Galvanist and Leiter weapons: lightning without water, every conductor form,
## charge from walking, dash discharge, short circuit, talents and snapshot.

var game: Node2D
var player: Player
var galv: GalvanistSkills
var field: LightningField

func _initialize() -> void:
	call_deferred("_run")

func _enemy(offset: Vector2, health: float = 10000.0) -> Enemy:
	game._create_enemy(WaveController.PLAQUE, player.global_position + offset)
	var enemy: Enemy = game.get_node("Enemies").get_child(-1)
	enemy.set_simulation_enabled(false)
	enemy.health = health
	enemy.max_health = health
	enemy.damage_reduction = 0
	return enemy

func _clear() -> void:
	for enemy in game.get_node("Enemies").get_children(): enemy.queue_free()
	await process_frame
	field.clear()

func _weapon(id: StringName, tier: int = 1) -> WeaponInstance:
	player.loadout.restore([{"id": str(id), "tier": tier}], false)
	var weapon: WeaponInstance = player.loadout.equipped()[0]
	weapon.set_physics_process(false)
	return weapon

func _as_class(id: StringName, powers: Dictionary = {}) -> void:
	var profile := ClassCatalog.by_id(id)
	player.stats.class_data = profile
	player.class_combat.profile = profile
	player.class_combat.powers = powers
	player.global_position = player.arena.arena_size * 0.5
	galv.reset_wave()
	player.stats.health = player.stats.max_health
	player.stats.shield_charges = 0
	player.stats.dodge_chance = 0.0
	player.hurt_time = 0.0

func _damaged(enemies: Array) -> int:
	var count := 0
	for enemy: Enemy in enemies:
		if is_instance_valid(enemy) and enemy.health < enemy.max_health: count += 1
	return count

func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://galvanist_test.json"
	session.clear_run()
	var profile := ClassCatalog.by_id(&"galvanist")
	check(profile != null and profile.valid(), "Galvanist missing from the class catalog")
	check(ClassUnlocks.rule(&"galvanist") != null and &"electric" in ClassUnlocks.rule(&"galvanist").elements, "Galvanist has no electric unlock rule")
	session.pending_start_class_id = &"good_old_molar"
	session.pending_start_weapon_id = &"turbo_drill"
	session.pending_talent_run = true
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	for frame in 4: await process_frame
	game.wave.set_process(false)
	player = game.player
	galv = player.skill_module(&"galvanist")
	field = LightningField.for_player(player)
	check(galv != null and field != null, "Galvanist module or lightning field missing")
	_rules(profile)
	await _chain()
	await _sparks()
	await _arc_and_strike()
	await _field_and_orb()
	await _extras()
	await _charge()
	await _discharge()
	await _talents()
	_snapshot()
	session.clear_run()
	print("PASS galvanist: lightning without water, conductor forms, charge, discharge, talents and snapshot" if failures.is_empty() else "FAIL galvanist")
	finish_checks()

## Leiter only; other classes need a Galvanist victory with that very weapon.
func _rules(profile: PlayerClassData) -> void:
	check(profile.root_capacity == 4, "Galvanist does not carry four Leiter")
	for weapon in WeaponCatalog.ALL:
		if weapon.conductor == null: continue
		check(weapon.attack_mode == &"bolt" and weapon.damage_type == "Elektro", "Leiter is no electric bolt weapon: " + str(weapon.id))
		check(WeaponEligibility.allowed(weapon, profile), "Galvanist cannot carry " + str(weapon.id))
		check(WeaponUnlocks.unlocked(weapon.id, ProgressionStore.new(), &"galvanist"), "Galvanist lacks his own Leiter: " + str(weapon.id))
		check(not WeaponUnlocks.unlocked(weapon.id, ProgressionStore.new(), &"good_old_molar"), "Leiter open for others before a Galvanist victory: " + str(weapon.id))
		check(ShopController.by_id(weapon.id) != null, "Leiter missing from the shop: " + str(weapon.id))
	check(not WeaponEligibility.allowed(WeaponCatalog.by_id(&"water_jet"), profile), "Galvanist may carry ordinary ranged weapons")
	check(TalentProgression.class_allows(&"ranged_damage", profile), "Galvanist is not offered ranged damage")

## Pulpentester: three jumps for the Galvanist, one for others, no water needed.
func _chain() -> void:
	await _clear()
	_as_class(&"galvanist")
	var weapon := _weapon(&"pulp_tester")
	var line: Array[Enemy] = []
	for index in 5: line.append(_enemy(Vector2(120 + index * 100, 0)))
	field.fire(weapon, [line[0]], 20.0, false)
	check(_damaged(line) == 4, "Galvanist chain did not hit four enemies without water: %d" % _damaged(line))
	check(line[1].max_health - line[1].health < line[0].max_health - line[0].health, "chain jumps do not lose damage")
	await _clear()
	_as_class(&"good_old_molar")
	weapon = _weapon(&"pulp_tester")
	line.clear()
	for index in 4: line.append(_enemy(Vector2(120 + index * 100, 0)))
	field.fire(weapon, [line[0]], 20.0, false)
	check(_damaged(line) == 2, "other classes should jump once: %d" % _damaged(line))

## Ionenbürste: sparks crawl over the floor and strike the first enemy.
func _sparks() -> void:
	await _clear()
	_as_class(&"galvanist")
	var weapon := _weapon(&"ion_brush")
	var target := _enemy(Vector2(90, 0))
	field.fire(weapon, [target], 20.0, false)
	check(field.sparks.size() == 3, "Galvanist Ionenbürste did not release three sparks")
	for step in 60: field._advance_sparks(1.0 / 60.0)
	check(target.health < target.max_health, "no spark reached an enemy right in front")
	for index in 80: field.spawn_sparks(player.global_position, Vector2.RIGHT, 1, 1.0, weapon)
	check(field.sparks.size() <= LightningField.MAX_SPARKS, "spark cap exceeded")
	# Proc coefficient: the follow-up jump deals damage but fires no on-hit signal.
	await _clear()
	weapon = _weapon(&"ion_brush")
	var first := _enemy(Vector2(200, 0))
	var second := _enemy(Vector2(240, 0))
	var procs: Array[Enemy] = []
	for enemy in [first, second]: enemy.weapon_hit.connect(func(hit: Enemy, _amount: float, _data: WeaponData, _critical: bool) -> void: procs.append(hit))
	field.spawn_sparks(first.global_position, Vector2.RIGHT, 1, 1.0, weapon)
	field._spark_hit(field.sparks[-1], first, galv, false)
	check(second.health < second.max_health, "spark did not jump on to the nearest enemy")
	check(procs.size() == 1 and procs[0] == first, "spark jump triggered on-hit effects: %d" % procs.size())

func _arc_and_strike() -> void:
	await _clear()
	_as_class(&"galvanist")
	var weapon := _weapon(&"electrotome")
	var near := _enemy(Vector2(60, 0))
	var fork := _enemy(Vector2(60, 90))
	field.fire(weapon, [near], 20.0, false)
	check(near.health < near.max_health and fork.health < fork.max_health, "Elektrotom did not fork for the Galvanist")
	check(near.has_bleeding(), "Galvanist arc did not cut")
	await _clear()
	weapon = _weapon(&"apex_locator")
	var weak := _enemy(Vector2(80, 0), 500.0)
	var strong := _enemy(Vector2(260, 0), 9000.0)
	var bystander := _enemy(Vector2(380, 0), 9000.0)
	# Search cells in the opposite order from spawn order.
	bystander.global_position = player.global_position - Vector2(220, 0)
	check(field.strongest(player.global_position, 420) == strong, "equal-health targets changed spawn priority")
	bystander.global_position = player.global_position + Vector2(380, 0)
	field.fire(weapon, [weak], 50.0, false)
	check(strong.health == strong.max_health, "strike landed before its warning")
	field._advance_strikes(weapon.data.conductor.strike_warning + 0.01)
	check(strong.health < strong.max_health, "Apex-Lokator missed the enemy with the most health")
	check(bystander.health < bystander.max_health, "Galvanist strike did not chain on")

func _field_and_orb() -> void:
	await _clear()
	_as_class(&"galvanist")
	var weapon := _weapon(&"iontophoresis")
	var close := _enemy(Vector2(70, 0), 1000.0)
	var far := _enemy(Vector2(400, 0), 1000.0)
	field.fire(weapon, [close], 5.0, false)
	check(close.health < 1000.0 - 40.0, "Statikfeld did not take a share of current health")
	check(far.health == 1000.0, "Statikfeld hit beyond its pulse")
	check(galv.incoming_factor(&"contact", Vector2.ZERO) < 1.0, "Galvanist pulse gave no protection")
	await _clear()
	weapon = _weapon(&"ball_lightning")
	var passing := _enemy(Vector2(150, 30))
	field.fire(weapon, [passing], 20.0, false)
	check(field.orbs.size() == 1, "Kugelblitz did not release an orb")
	for step in 30: field._advance_orbs(1.0 / 30.0)
	check(passing.health < passing.max_health, "orb did not zap a nearby enemy")
	var popped := _enemy(Vector2(-200, 0))
	field.pull_orbs(popped.global_position)
	for step in 30: field._advance_orbs(1.0 / 30.0)
	check(field.orbs.is_empty() and popped.health < popped.max_health, "dash pull did not burst the orb at its end")

func _extras() -> void:
	await _clear()
	_as_class(&"galvanist")
	var weapon := _weapon(&"gold_electrode")
	weapon.data.conductor.coin_chance = 1.0
	var coins := [0]
	var on_loot := func(_at: Vector2, kind: StringName, amount: int) -> void: if kind == &"coin": coins[0] += amount
	player.bonus_loot.connect(on_loot)
	var victim := _enemy(Vector2(80, 0), 1.0)
	field.fire(weapon, [victim], 50.0, false)
	player.bonus_loot.disconnect(on_loot)
	weapon.data.conductor.coin_chance = 0.12
	check(coins[0] >= 1, "Goldelektrode kill created no coin")
	weapon = _weapon(&"fizz_battery")
	var target := _enemy(Vector2(80, 0))
	player.is_moving = false
	var before := player.stats.health
	field.fire(weapon, [target], 20.0, false)
	check(player.stats.health < before, "Brausebatterie cost nothing while standing")
	player.is_moving = true
	before = player.stats.health
	field.fire(weapon, [target], 20.0, false)
	check(player.stats.health == before, "Brausebatterie cost the moving Galvanist health")
	player.is_moving = false
	# Kettenitems act on Elektro like on water and light.
	check("Elektro" in ItemInventory.CURRENT_TYPES, "chain items ignore Elektro")

func _charge() -> void:
	_as_class(&"galvanist")
	galv.last_position = player.global_position
	player.global_position += Vector2(PlayerStats.BASE_MOVE_SPEED * 2.5, 0)
	galv.advance(1.0 / 60.0)
	check(galv.charge > 45.0 and galv.charge < 55.0, "half the walking time did not give half the charge: %.1f" % galv.charge)
	galv.advance(1.0)
	check(galv.charge < 45.0, "standing still did not drain the charge")
	galv.charge = GalvanistSkills.BASE_CAP
	var weapon := _weapon(&"pulp_tester")
	check(galv.weapon_interval_factor(weapon) < 1.0, "full charge gave no tempo")
	player.global_position += Vector2(30, 0)
	galv.advance(1.0 / 60.0)
	var health := player.stats.health
	for step in 5: _keep_moving(1.0)
	check(player.stats.health < health and galv.charge < GalvanistSkills.BASE_CAP, "holding full charge caused no short circuit")
	_as_class(&"galvanist", {"galv_rod": 1.0})
	galv.charge = GalvanistSkills.BASE_CAP
	galv.last_position = player.global_position
	health = player.stats.health
	for step in 5: _keep_moving(1.0)
	check(player.stats.health == health and player.stats.shield_charges == 1, "Blitzableiter did not turn the short circuit into a shield: %.1f/%.1f, %d shields, charge %.1f" % [player.stats.health, health, player.stats.shield_charges, galv.charge])

func _keep_moving(delta: float) -> void:
	player.global_position += Vector2(1, 0)
	galv.advance(delta)

func _discharge() -> void:
	await _clear()
	_as_class(&"galvanist")
	var near := _enemy(Vector2(40, 0))
	galv.charge = 80.0
	galv.on_dash_ended(player.global_position - Vector2(100, 0), player.global_position)
	check(galv.charge == 0.0, "dash did not discharge")
	check(field.sparks.size() == 10, "discharge ring has the wrong spark count: %d" % field.sparks.size())
	check(near.health < near.max_health, "discharge did not strike a close enemy")
	await _clear()
	_as_class(&"galvanist", {"skill_discharge": 1.0})
	var on_path := _enemy(Vector2(-150, 0))
	galv.charge = 50.0
	galv.on_dash_ended(player.global_position - Vector2(300, 0), player.global_position)
	check(on_path.health < on_path.max_health, "Entladung missed an enemy on the dash path")

func _talents() -> void:
	var tree := ClassCatalog.by_id(&"galvanist").talent_tree
	var effects := {}
	for node in tree.nodes:
		for key in node.effects: effects[str(key)] = true
		if node.display_name != "": check(DentiUIIcons.talent(node.icon_index) != null, "Galvanist talent lacks its painted icon: " + str(node.id))
	for key in ["galv_restless", "galv_spark_flight", "galv_ground", "skill_spark_swarm", "galv_split", "galv_hunter", "galv_afterglow", "galv_storm_floor",
			"galv_conductor", "galv_low_loss", "galv_ignition", "skill_fork", "galv_reach", "galv_final_blast", "galv_nerve", "galv_backlash",
			"galv_friction", "galv_condenser", "galv_battery", "skill_discharge", "galv_polarity", "galv_rod", "galv_collector", "galv_high_voltage"]:
		check(effects.has(key), "talent effect missing from the tree: " + key)
	await _clear()
	_as_class(&"galvanist", {"galv_conductor": 2.0})
	var weapon := _weapon(&"pulp_tester")
	var line: Array[Enemy] = []
	for index in 7: line.append(_enemy(Vector2(120 + index * 100, 0)))
	field.fire(weapon, [line[0]], 20.0, false)
	check(_damaged(line) == 6, "Ableiter did not add jumps: %d" % _damaged(line))
	_as_class(&"galvanist", {"galv_high_voltage": 1.0})
	galv.add_charge(140.0)
	check(galv.charge > GalvanistSkills.BASE_CAP and galv.damage_bonus(null, weapon.data) > 0.0, "Hochspannung did not charge past 100 or boost Leiter")

func _snapshot() -> void:
	_as_class(&"galvanist")
	galv.charge = 63.0
	galv.conductor_attacks = 7
	var saved := galv.save_data()
	check(ClassSkillModule.valid_state(saved), "Galvanist state failed validation")
	galv.reset_wave()
	galv.restore(saved)
	check(is_equal_approx(galv.charge, 63.0) and galv.conductor_attacks == 7, "resume lost the Galvanist charge")
