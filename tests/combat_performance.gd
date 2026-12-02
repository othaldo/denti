extends "res://tests/support/test_runtime.gd"

var game: Node2D

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_combat_performance.json"
	session.clear_run()
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	game.player.loadout.restore([])
	game.wave.active = false
	paused = true
	seed(61192)
	var index: EnemySpatialIndex = game.get_node("Enemies")
	for number in 240:
		var data: EnemyData = WaveController.PLAQUE.duplicate()
		data.radius = randf_range(5, 85)
		game._create_enemy(data, Vector2(randf_range(-500, 2000), randf_range(-400, 1400)))
	for query in 140:
		var at := Vector2(randf_range(-500, 2000), randf_range(-400, 1400))
		var radius := randf_range(0, 400)
		_compare_circle(index, at, radius, query % 2 == 0)
		var origin := at + Vector2(28, -17)
		var excluded: Enemy = index.get_child(query % index.get_child_count())
		var include_radius := query % 2 == 0
		var nearest: Enemy
		var best := INF
		for enemy: Enemy in index.get_children():
			var reach := radius + (enemy.data.radius if include_radius else 0.0)
			var distance := origin.distance_squared_to(enemy.global_position)
			if enemy != excluded and at.distance_squared_to(enemy.global_position) <= reach * reach and distance < best:
				best = distance
				nearest = enemy
		check(index.closest(at, radius, include_radius, excluded, origin) == nearest, "nearest query changed collider reach, excluded target or hand-origin ordering")
		check(EnemySpatialIndex.nearest(self, null, at, radius, include_radius, excluded, origin) == nearest, "nearest fallback differs from the indexed query")
		var end := at + Vector2(randf_range(-900, 900), randf_range(-900, 900))
		var actual := index.along_segment(at, end, 10)
		var expected: Array[Enemy] = []
		for enemy: Enemy in index.get_children():
			var closest := Geometry2D.get_closest_point_to_segment(enemy.global_position, at, end)
			if closest.distance_squared_to(enemy.global_position) <= pow(enemy.data.radius + 10, 2):
				expected.append(enemy)
		check(actual == expected, "segment query omitted a collider or changed spawn order")
		check(EnemySpatialIndex.segment(self, null, at, end, 10) == expected, "segment fallback returned broad-phase false positives")
		var excluded_ids: Array[int] = [excluded.get_instance_id()]
		expected.erase(excluded)
		var unordered := index.along_segment(at, end, 10, false, excluded_ids)
		check(unordered.size() == expected.size(), "unordered segment lost a collider or ignored an already-hit enemy")
		for enemy in expected:
			check(unordered.has(enemy), "unordered segment changed precise collision geometry")
	var moved: Enemy = index.get_child(0)
	moved.global_position = Vector2(-129, 128)
	_compare_circle(index, moved.global_position, 0, true)
	check(index.in_circle(moved.global_position, 0).has(moved), "same-frame teleport left a stale cell")
	WeaponAttackShapes.hit(moved, WeaponCatalog.by_id(&"water_jet"), 4, 1, false, game.items, Vector2.RIGHT)
	_compare_circle(index, moved.global_position, 0, true)
	game.position = Vector2(130, -260)
	_compare_circle(index, moved.global_position, 0, true)
	game.rotation = 0.2
	game.scale = Vector2(1.2, 0.8)
	_compare_circle(index, moved.global_position, 110, true)
	game.rotation = 0
	game.scale = Vector2.ONE
	game.position = Vector2.ZERO
	moved.take_damage(1e9)
	check(not index.in_circle(moved.global_position, 500).has(moved), "dead enemy remained targetable before deferred deletion")
	moved.free()
	check(index.membership.size() == 239, "freed enemy leaked its index entry")
	for enemy in index.get_children():
		enemy.free()
	check(index.cells.is_empty() and index.membership.is_empty() and index.bosses.is_empty(), "combat cleanup leaked spatial references")
	_check_projectile_order()
	_check_telemetry()
	_check_visual_sharing()
	_check_damage_budget(session)
	session.clear_run()
	paused = false
	game.free()
	if failures.is_empty():
		print("Denti combat performance regression test passed")
	finish_checks()

func _compare_circle(index: EnemySpatialIndex, at: Vector2, radius: float, include_radius: bool) -> void:
	var expected: Array[Enemy] = []
	for enemy: Enemy in index.get_children():
		var reach := radius + (enemy.data.radius if include_radius else 0.0)
		if enemy.health > 0 and not enemy.is_queued_for_deletion() and at.distance_squared_to(enemy.global_position) <= reach * reach:
			expected.append(enemy)
	check(index.in_circle(at, radius, include_radius) == expected, "circle query differs from brute-force range/collider test")
	check(EnemySpatialIndex.circle(self, null, at, radius, include_radius) == expected, "circle fallback returned broad-phase false positives")

func _check_projectile_order() -> void:
	var at: Vector2 = game.player.global_position
	# Spawn farther enemy first: collision order must be distance along the shot.
	game._create_enemy(WaveController.PLAQUE, at + Vector2(200, 0))
	game._create_enemy(WaveController.PLAQUE, at + Vector2(100, 0))
	var far: Enemy = game.get_node("Enemies").get_child(0)
	var near: Enemy = game.get_node("Enemies").get_child(1)
	far.health = 1000
	near.health = 1000
	var shot: WeaponProjectile = WeaponInstance.PROJECTILE_SCENE.instantiate()
	game.get_node("Projectiles").add_child(shot)
	shot.launch(at, Vector2.RIGHT, 5, WeaponCatalog.by_id(&"magic_toothbrush"), game.items)
	shot._physics_process(0.5)
	check(near.health < 1000 and far.health == 1000 and shot.impact_time > 0, "fast non-piercing shot hit the wrong enemy")
	check(not shot.body_sprite.visible, "impact still showed a flying projectile")
	shot.free()
	far.free()
	near.free()

func _check_telemetry() -> void:
	var stats := RunTelemetry.new()
	stats.begin_wave(1)
	stats.tick(1)
	for hit in 2000:
		stats.record_damage(0.5, &"test")
		stats.record_taken(0.25)
	stats.record_kill(false)
	check(stats.damage_events.size() == 1 and stats.taken_events.size() == 1, "same-frame telemetry still allocates one bucket per hit")
	stats.tick(4)
	stats.record_damage(20)
	stats.record_taken(2)
	stats.record_kill(false)
	var legacy := stats.save_data()
	legacy["damage_events"] = [{"at": 1.0, "amount": 600.0}, {"at": 1.0, "amount": 400.0}, {"at": 5.0, "amount": 20.0}]
	var restored := RunTelemetry.new()
	restored.restore(legacy, 1)
	check(is_equal_approx(restored.recent_dps(), 204) and is_equal_approx(restored.taken_per_minute(), 6024), "old per-hit telemetry save changed rolling totals")
	restored.tick(6)
	check(is_equal_approx(restored.recent_dps(), 2) and is_equal_approx(restored.taken_per_minute(), 12) and is_equal_approx(restored.recent_kps(), 0.1), "window boundary expired the wrong bucket")
	var roundtrip := RunTelemetry.new()
	roundtrip.restore(restored.save_data(), 1)
	check(is_equal_approx(roundtrip.recent_dps(), restored.recent_dps()), "expired telemetry reappeared after save/resume")
	roundtrip.tick(4)
	check(roundtrip.recent_dps() == 0 and roundtrip.recent_kps() == 0 and roundtrip.taken_per_minute() == 0, "rolling sums did not fully expire")
	roundtrip.begin_wave(2)
	roundtrip.record_damage(3)
	check(roundtrip.recent_dps() == 3, "next wave reused previous rolling sums")

func _check_visual_sharing() -> void:
	var weapon := WeaponCatalog.by_id(&"water_jet")
	var first := CombatSpriteTextures.projectile(weapon.projectile_color, 7) as AtlasTexture
	var second := CombatSpriteTextures.projectile(WeaponCatalog.by_id(&"magic_toothbrush").projectile_color, 7) as AtlasTexture
	check(first.atlas == second.atlas, "different painted projectile families cannot batch together")
	check(first == CombatSpriteTextures.projectile(weapon.projectile_color, 7), "projectile texture was regenerated")
	var xp := CombatSpriteTextures.loot(&"xp") as AtlasTexture
	var coin := CombatSpriteTextures.loot(&"coin") as AtlasTexture
	var capsule := CombatSpriteTextures.loot(&"chest")
	check(xp != null and coin != null, "common loot lost its atlas textures")
	if xp != null and coin != null:
		check(xp.atlas == coin.atlas, "alternating XP/coins break texture batching")
	# Rare capsules intentionally use their own painted texture, shared with HUD.
	check(capsule == CombatSpriteTextures.UPGRADE_CAPSULE and capsule == CombatSpriteTextures.loot(&"chest"), "upgrade capsule texture was regenerated or lost")

func _check_damage_budget(session: Node) -> void:
	var prior: int = session.graphics_mode
	session.graphics_mode = session.GraphicsMode.ECONOMY
	# Hits on one spot stack into a single number; distinct spots do not.
	var before: int = game.get_node("DamageNumbers").get_child_count()
	for number in 20:
		game._show_damage_number(game.player.global_position, 5)
	check(game.get_node("DamageNumbers").get_child_count() == before + 1, "hits on one spot did not stack into one number")
	for number in 200:
		game._show_damage_number(game.player.global_position + Vector2(number * DamageNumberBatch.STACK_CELL * 2.0, 0), 5)
	check(game.get_node("DamageNumbers").get_child_count() == game.MAX_ECONOMY_DAMAGE_NUMBERS, "cosmetic damage numbers are unbounded")
	game._show_damage_number(game.player.global_position, 5, true)
	game._show_item_feedback("Schild!", game.player.global_position, Color.WHITE)
	check(game.get_node("DamageNumbers").get_child_count() == game.MAX_ECONOMY_DAMAGE_NUMBERS + 2, "cosmetic budget hid player damage or important feedback")
	session.graphics_mode = prior
