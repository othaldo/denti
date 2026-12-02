extends SceneTree

## CPU cost of a fixed block of Galvanist weapon hits, without rendering:
## 44 hits per frame (one spark burst into a crowd: 22 sparks plus their jumps)
## with Eis, Lebensraub and Teslaspule. Median and p95 over 400 blocks.
##   Godot --headless --path . --script res://tools/galvanist_hit_benchmark.gd

const HITS := 44
const BLOCKS := 400
const POWERS := {"galv_ground": 1, "galv_afterglow": 1, "galv_split": 1, "galv_storm_floor": 1,
	"galv_hunter": 1, "galv_restless": 2, "galv_spark_flight": 2, "skill_spark_swarm": 1, "galv_collector": 1,
	"galv_reach": 1, "galv_high_voltage": 1}


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://galvanist_hit_benchmark.json"
	session.resume_requested = false
	session.clear_run()
	AudioServer.set_bus_mute(0, true)
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	seed(20261202)
	game.choice_panel.buttons[0].pressed.emit()
	if game.choice_panel.mode == &"starter": game.choice_panel.starter_selection.confirm_selection()
	var player: Player = game.player
	player.stats.switch_class(ClassCatalog.by_id(&"galvanist"))
	player.class_combat.profile = player.stats.class_data
	player.class_combat.powers = POWERS.duplicate()
	game.items.effect_context.extra_powers = POWERS.duplicate()
	player.stats.max_health = 1e9
	player.stats.health = 5e8
	var loadout: Array[Dictionary] = []
	for id in ["ion_brush", "ion_brush", "electrotome", "pulp_tester"]:
		loadout.append({"id": id, "tier": 4})
	player.loadout.restore(loadout)
	game._start_combat_wave()
	game.wave.set_process(false)
	game.wave.remaining = 1000
	var center := player.global_position
	for number in 160:
		game._create_enemy(WaveController.PLAQUE, center + Vector2(-760 + number % 20 * 80, -420 + number / 20 * 105))
		var enemy: Enemy = game.get_node("Enemies").get_child(-1)
		enemy.health = 1e9
		enemy.max_health = 1e9
	player.enemy_index.set_physics_process(false)
	var field := LightningField.for_player(player)
	var weapon: WeaponInstance = player.loadout.equipped()[0]
	var affixes: Array[Dictionary] = [{"id": "ice", "damage": 8.0}, {"id": "leech", "damage": 2.0}]
	weapon.affixes = WeaponAffixes.sanitize(affixes)
	weapon.refresh_affix_stats()
	game.relics.acquire(&"tesla_coil")
	var enemies: Array[Node] = game.get_node("Enemies").get_children()
	var samples: Array[int] = []
	var damage := 0.0
	for block in BLOCKS + 20:
		var started := Time.get_ticks_usec()
		for index in HITS:
			var target: Enemy = enemies[(block * HITS + index) % enemies.size()]
			damage += field._hit(target, weapon, 12.0, index % 2 == 1, Vector2.RIGHT)
		if block >= 20: samples.append(Time.get_ticks_usec() - started)
		# Let timers, cooldowns and effect lists age like real frames.
		game.items._process(1.0 / 60.0)
		game.get_node("ElementImpacts")._physics_process(1.0 / 60.0)
		game.relics._process(1.0 / 60.0)
		game.telemetry.tick(1.0 / 60.0)
	samples.sort()
	print("HIT_BENCH %d hits: median_us=%d p95_us=%d damage=%.1f" % [HITS, samples[samples.size() / 2], samples[int(samples.size() * 0.95)], damage])
	session.clear_run()
	quit()
