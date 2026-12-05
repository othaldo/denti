extends "res://tests/support/test_runtime.gd"

var game: Node2D
var player: Player
var index: EnemySpatialIndex
var centre: Vector2


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_enemy_roles.json"
	session.clear_run()
	game = load("res://scenes/game/game.tscn").instantiate()
	if not check(game.has_method("_create_enemy"), "game scene did not load its enemy creation script"):
		game.free()
		finish_checks()
		return
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	game.wave.active = false
	game._clear_combat()
	await process_frame
	paused = true
	game.wave.current_wave = 9
	player = game.player
	index = game.get_node("Enemies")
	centre = player.arena.arena_size * 0.5
	_test_nest()
	_test_split_and_crumb()
	_test_guard()
	_test_growth()
	_test_fizz()
	_test_tether()
	_test_rush()
	_reset_arena()
	session.clear_run()
	if failures.is_empty():
		print("Denti enemy roles and snapshot test passed")
	finish_checks()


func _spawn(data: EnemyData, offset: Vector2, base_speed: float = -1.0) -> Enemy:
	game._create_enemy(data, centre + offset, false, base_speed)
	var enemy: Enemy = index.get_child(-1)
	for connection in enemy.spawn_requested.get_connections():
		enemy.spawn_requested.disconnect(connection["callable"])
	for connection in enemy.self_destructed.get_connections():
		enemy.self_destructed.disconnect(connection["callable"])
	return enemy


func _saved(enemy: Enemy) -> Dictionary:
	return JSON.parse_string(JSON.stringify(enemy.save_state()))


func _restore_enemy(saved: Dictionary) -> Enemy:
	var data := EnemyCatalog.by_path(saved["type"])
	var offset := SnapshotValues.read_vector(saved["position"]) - centre
	var enemy := _spawn(data, offset, float(saved["spawn_base_speed"]))
	enemy.restore_state(saved)
	return enemy


func _reset_arena() -> void:
	for enemy in index.get_children():
		enemy.free()
	player.global_position = centre
	player.stats.health = player.stats.max_health
	player.hurt_time = 0.0
	player.dodge_time = 0.0
	player.status_effects.clear()


func _test_nest() -> void:
	_reset_arena()
	var nest := _spawn(EnemyCatalog.CARIES_NEST, Vector2(330, 0))
	var data := nest.data
	var at := nest.global_position
	var children: Array[Enemy] = []
	var receive := func(child_data: EnemyData, child_at: Vector2, source: Enemy) -> void:
		check(child_data == EnemyCatalog.PLAQUE and is_equal_approx(child_at.distance_to(source.global_position), data.spawner_radius), "nest emitted the wrong child or position")
		var child := _spawn(child_data, child_at - centre)
		children.append(child)
		source.register_spawned_child(child)
		source.register_spawned_child(child)
	nest.spawn_requested.connect(receive)
	var charge_elapsed := data.spawner_interval - data.spawner_warning_time / 2.0
	nest._physics_process(charge_elapsed)
	check(children.is_empty() and nest.global_position == at, "nest moved or spawned before its warning finished")
	var saved := _saved(nest)
	nest.free()
	nest = _restore_enemy(saved)
	nest.spawn_requested.connect(receive)
	nest._physics_process(data.spawner_warning_time / 2.0 + 0.01)
	check(children.size() == data.spawner_batch, "restored nest missed its scheduled spawn")
	for cycle in 4:
		nest._physics_process(data.spawner_interval + 0.01)
	check(children.size() == data.spawner_cap, "nest did not stop at its living child cap")
	if children.size() != data.spawner_cap:
		return
	children[0].take_damage(children[0].max_health * 3.0)
	nest._physics_process(data.spawner_interval + 0.01)
	check(children.size() == data.spawner_cap + 1, "dead child did not free exactly one spawn slot")
	children[1].free()
	nest._physics_process(data.spawner_interval + 0.01)
	check(children.size() == data.spawner_cap + 2, "freed child did not free exactly one spawn slot")
	children[2].free()
	player.stats.health = 0.0
	nest._physics_process(data.spawner_interval + 0.01)
	check(children.size() == data.spawner_cap + 2, "nest spawned with a dead target")
	player.stats.health = player.stats.max_health
	nest.take_damage(nest.max_health * 3.0)
	nest._physics_process(data.spawner_interval + 0.01)
	check(children.size() == data.spawner_cap + 2, "nest spawned after dying")


func _test_split_and_crumb() -> void:
	_reset_arena()
	var cube := _spawn(EnemyCatalog.SUGAR_CUBE, Vector2(320, 0))
	cube.take_damage(5.0)
	var saved := _saved(cube)
	cube.free()
	cube = _restore_enemy(saved)
	check(is_equal_approx(cube.health, float(saved["health"])), "splitter lost health state")
	var emitted: Array[Vector2] = []
	var on_split := func(data: EnemyData, at: Vector2, source: Enemy) -> void:
		check(data == EnemyCatalog.SUGAR_CRUMB and source.data == EnemyCatalog.SUGAR_CUBE, "split emitted the wrong data or source")
		check(at.distance_to(source.global_position) >= 40.0 and at.distance_to(source.global_position) <= 60.0, "split child was outside the scatter range")
		emitted.append(at)
	cube.spawn_requested.connect(on_split)
	cube.take_damage(cube.max_health * 3.0)
	cube.take_damage(cube.max_health * 3.0)
	check(emitted.size() == 4, "splitter did not emit exactly four spawn requests on death")
	var cleared := _spawn(EnemyCatalog.SUGAR_CUBE, Vector2(320, 0))
	cleared.spawn_requested.connect(on_split)
	cleared.queue_free()
	cleared.take_damage(cleared.max_health * 3.0)
	cleared.free()
	check(emitted.size() == 4, "splitter spawned during cleanup")
	var crumb := _spawn(EnemyCatalog.SUGAR_CRUMB, Vector2(300, 0))
	saved = _saved(crumb)
	crumb.free()
	crumb = _restore_enemy(saved)
	var before := crumb.global_position
	index.motion.step(index, 0.1)
	check(crumb.role == null and crumb.global_position.is_equal_approx(before + Vector2.LEFT * crumb.move_speed * 0.1), "restored crumb did not use ordinary pursuit")
	check(crumb.data.coin_drop_chance < 0.3 and not crumb.data.allow_random_status_trait, "crumb economy or status tuning regressed")


func _test_guard() -> void:
	_reset_arena()
	var guard := _spawn(EnemyCatalog.TARTAR_GUARD, Vector2(250, 0))
	var near := _spawn(EnemyCatalog.PLAQUE, Vector2(320, 0))
	var far := _spawn(EnemyCatalog.PLAQUE, Vector2(-300, 0))
	var elite := _spawn(EnemyCatalog.HUNT_GERM, Vector2(250, 80))
	guard._physics_process(0.01)
	check(near.guard_aura_time > 0.0 and far.guard_aura_time == 0.0 and elite.guard_aura_time == 0.0 and guard.guard_aura_time == 0.0, "guard shield targeted the wrong enemies")
	var guard_saved := _saved(guard)
	var near_saved := _saved(near)
	guard.free()
	near.free()
	guard = _restore_enemy(guard_saved)
	near = _restore_enemy(near_saved)
	check(is_equal_approx((guard.role as EnemyGuard).pulse_timer, guard.data.guard_aura_interval), "guard lost its pulse clock")
	var hit := 20.0
	var protected := near.take_damage(hit)
	var exposed := far.take_damage(hit)
	check(is_equal_approx(exposed - protected, hit * guard.data.guard_aura_reduction), "restored guard bonus did not reduce damage additively")
	near.damage_reduction = 0.6
	check(is_equal_approx(near.take_damage(hit), hit * 0.25), "guarded reduction exceeded the 75 percent cap")
	near.damage_reduction = far.damage_reduction
	guard.take_damage(guard.max_health * 3.0)
	index.motion.step(index, guard.data.guard_aura_duration + 0.01)
	check(near.guard_aura_time == 0.0 and is_equal_approx(near.take_damage(hit), exposed), "guarded plaque retained protection after fast-path expiry")


func _test_growth() -> void:
	_reset_arena()
	var worm := _spawn(EnemyCatalog.CARIES_WORM, Vector2(430, 0))
	var data := worm.data
	var start_speed := worm.move_speed
	var start_damage := worm.contact_damage
	var start_scale := worm.sprite.scale
	worm._physics_process(data.growth_interval * 2.0 + 0.01)
	var growth := worm.role as EnemyGrowth
	check(growth.steps == 2 and is_equal_approx(worm.move_speed, start_speed * (1.0 + 2.0 * data.growth_speed_per_step)), "ignored worm did not gain speed")
	check(is_equal_approx(worm.contact_damage, start_damage * (1.0 + 2.0 * data.growth_contact_per_step)), "worm growth did not increase contact damage")
	check(worm.sprite.scale.is_equal_approx(start_scale * (1.0 + 2.0 * data.growth_size_per_step)), "worm sprite did not grow")
	var edge := worm.global_position + Vector2(0, data.radius + 1.0)
	check(index.in_circle(edge, 0.0).has(worm) and index.along_segment(edge, edge + Vector2.RIGHT, 0.0).has(worm), "worm growth did not enlarge spatial collision")
	worm.take_damage(5.0)
	check(growth.steps == 1 and growth.unhit_time == 0.0, "weapon hit did not shrink and reset the worm")
	worm._physics_process(0.1)
	worm.take_damage(5.0)
	check(growth.steps == 1 and growth.unhit_time == 0.0, "rapid repeat hit bypassed the shrink cooldown or failed to reset growth")
	worm._physics_process(0.1)
	var saved := _saved(worm)
	worm.free()
	worm = _restore_enemy(saved)
	growth = worm.role as EnemyGrowth
	check(growth.steps == 1 and is_equal_approx(growth.unhit_time, 0.1), "worm did not restore steps and unhit timer")
	check(is_equal_approx(growth.shrink_cooldown, data.growth_shrink_cooldown - 0.2) and is_equal_approx(worm.hit_radius(), data.radius * (1.0 + data.growth_size_per_step)), "worm did not restore cooldown and body size")
	worm.global_position = centre + Vector2(430, 0)
	worm._physics_process(data.growth_interval - 0.2)
	check(growth.steps == 1, "worm grew early after a hit")
	worm._physics_process(0.11)
	check(growth.steps == 2, "worm did not resume growth after its reset interval")


func _test_fizz() -> void:
	_reset_arena()
	var fizz := _spawn(EnemyCatalog.FIZZ_BUBBLE, Vector2(80, 0))
	var data := fizz.data
	var start := fizz.global_position
	var initial_health := player.stats.health
	fizz._physics_process(0.01)
	fizz._physics_process(data.fuse_time * 0.5)
	check(player.stats.health == initial_health and fizz.global_position == start, "fizz moved or damaged Denti during its fuse")
	var saved := _saved(fizz)
	fizz.free()
	fizz = _restore_enemy(saved)
	var events := {"explosions": 0, "defeats": 0, "kills": 0}
	var on_explosion := func(enemy: Enemy) -> void:
		check(enemy.data == data, "self_destructed delivered the wrong enemy")
		events.explosions += 1
	var on_defeat := func(_at: Vector2, _data: EnemyData) -> void: events.defeats += 1
	var on_kill := func(_enemy: Enemy, _damage: float) -> void: events.kills += 1
	fizz.self_destructed.connect(on_explosion)
	fizz.defeated.connect(on_defeat)
	fizz.died.connect(on_kill)
	var loot_count := game.get_node("Loot").get_child_count()
	fizz._physics_process(data.fuse_time * 0.5 - 0.05)
	check(events.explosions == 0, "restored fizz discharged before its fuse expired")
	fizz._physics_process(0.06)
	fizz._physics_process(data.fuse_time)
	check(events.explosions == 1 and events.defeats == 0 and events.kills == 0 and fizz.is_queued_for_deletion(), "fizz did not retire exactly once without a normal defeat")
	check(player.stats.health < initial_health and game.get_node("Loot").get_child_count() == loot_count, "explosion failed to deal damage or dropped loot")
	var killed := _spawn(data, Vector2(80, 0))
	killed.self_destructed.connect(on_explosion)
	killed.defeated.connect(on_defeat)
	killed.died.connect(on_kill)
	killed._physics_process(0.01)
	killed.take_damage(killed.max_health * 3.0)
	killed._physics_process(data.fuse_time)
	check(events.defeats == 1 and events.kills == 1 and events.explosions == 1, "killing a lit fizz did not count as a normal defeat")
	var escaped := _spawn(data, Vector2(80, 0))
	escaped.self_destructed.connect(on_explosion)
	escaped._physics_process(0.01)
	player.global_position = centre + Vector2(-180, 0)
	player.hurt_time = 0.0
	initial_health = player.stats.health
	escaped._physics_process(data.fuse_time + 0.01)
	check(events.explosions == 2 and player.stats.health == initial_health, "fizz explosion could not be dodged by leaving the warning")


func _test_tether() -> void:
	_reset_arena()
	var data := EnemyCatalog.FLOSS_SPOOL
	var a := _spawn(data, Vector2(-180, 0))
	var b := _spawn(data, Vector2(180, 0))
	a.link_tether(b)
	player.global_position = centre + Vector2(0, -55)
	var full_health := player.stats.health
	a._physics_process(0.01)
	check(player.stats.health == full_health, "floss hit outside its thread")
	player.global_position = centre
	a._physics_process(0.01)
	var health_after_hit := player.stats.health
	check(health_after_hit < full_health, "crossing the taut floss thread did not damage Denti")
	var a_saved := _saved(a)
	var b_saved := _saved(b)
	a.free()
	b.free()
	a = _restore_enemy(a_saved)
	b = _restore_enemy(b_saved)
	EnemyTether.relink([b, a])
	var tether := a.role as EnemyTether
	check(tether.partner() == b and (b.role as EnemyTether).partner() == a, "restored floss partners did not re-link")
	check(is_equal_approx(tether.hit_cooldown, data.tether_hit_cooldown) and not is_equal_approx(tether.sweep_phase, 0.0), "restored tether lost its cooldown or sweep phase")
	player.hurt_time = 0.0
	a._physics_process(0.01)
	check(player.stats.health == health_after_hit, "restored pair bypassed its shared hit cooldown")
	a.global_position = centre - Vector2(400, 0)
	b.global_position = centre + Vector2(400, 0)
	a._physics_process(data.tether_hit_cooldown)
	a.global_position = centre - Vector2(400, 0)
	a._physics_process(0.01)
	check(player.stats.health == health_after_hit, "slack floss damaged Denti")
	a.global_position = centre - Vector2(180, 0)
	b.global_position = centre + Vector2(180, 0)
	b.take_damage(b.max_health * 3.0)
	a._physics_process(0.01)
	check(tether.partner() == null and player.stats.health == health_after_hit, "floss remained active after its partner died")
	var at := a.global_position
	a._physics_process(0.1)
	check(a.global_position.is_equal_approx(at + Vector2.RIGHT * a.move_speed * 0.1), "surviving spool did not resume ordinary pursuit")
	var orphan := _restore_enemy(b_saved)
	EnemyTether.relink([orphan])
	check((orphan.role as EnemyTether).pair_key.is_empty(), "orphaned snapshot retained a pair key")


func _test_rush() -> void:
	_reset_arena()
	var rusher := _spawn(EnemyCatalog.BACTERIA, Vector2(-230, 160))
	rusher.special_phase = Enemy.SpecialPhase.WARNING
	rusher.begin_rush(Vector2(4, 0), 2.0, 0.8)
	var cooldown := rusher.special_timer
	var at := rusher.global_position
	index.motion.step(index, 0.1)
	check(rusher.global_position.is_equal_approx(at + Vector2.RIGHT * rusher.move_speed * 0.2), "indexed rush chased Denti instead of moving straight")
	check(rusher.special_phase == Enemy.SpecialPhase.COOLDOWN and is_equal_approx(rusher.special_timer, cooldown), "rush advanced a special attack")
	var saved := _saved(rusher)
	rusher.free()
	rusher = _restore_enemy(saved)
	check(is_equal_approx(rusher.rush_time, 0.7) and rusher.rush_direction == Vector2.RIGHT and rusher.rush_speed_factor == 2.0, "rush did not restore its time, factor and normalized direction")
	at = rusher.global_position
	rusher._physics_process(0.1)
	check(rusher.global_position.is_equal_approx(at + Vector2.RIGHT * rusher.move_speed * 0.2), "restored rush did not continue straight")
	var margin := DentiArena.enemy_margin(rusher.hit_radius())
	rusher.global_position = Vector2(player.arena.arena_size.x - margin - 2.0, at.y)
	rusher._physics_process(0.1)
	check(is_equal_approx(rusher.global_position.x, player.arena.arena_size.x - margin) and rusher.rush_time == 0.0, "rush did not clamp and end at the arena edge")
	at = rusher.global_position
	rusher._physics_process(0.1)
	check(rusher.global_position.distance_to(centre) < at.distance_to(centre), "rusher did not resume pursuit after the wall")
	rusher.global_position = centre - Vector2(80, 0)
	player.hurt_time = 0.0
	var initial_health := player.stats.health
	rusher.begin_rush(Vector2.RIGHT, 3.0, 0.24)
	rusher._physics_process(0.25)
	check(rusher.rush_time == 0.0 and player.stats.health < initial_health, "timed rush did not end or swept contact missed Denti")
