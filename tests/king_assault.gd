extends "res://tests/support/test_runtime.gd"
const STEP := 1.0 / 60
var game: Node2D
func _initialize() -> void: call_deferred("_run")
func _place(boss: Enemy) -> void:
	boss.acid_king_encounter.cancel()
	boss.boss_phase_timer = 0
	boss.global_position = Vector2(770, 620)
	game.player.global_position = Vector2(1050, 650)
	game.player.velocity = Vector2(220, 0)
	game.player.stats.health = 100000
	game.player.hurt_time = 0
	game.player.get_node("Camera2D").force_update_scroll()
func _run() -> void:
	root.get_node("SceneTransitions").enabled = false
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://king_assault_test.json"
	session.resume_requested = false
	session.clear_run()
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	game.wave.active = false
	game.wave.current_wave = 15
	game.wave.set_process(false)
	game.player.set_physics_process(false)
	game.player.loadout.restore([])
	game.player.stats.max_health = 100000
	game.player.stats.shield_charges = 0
	game.player.stats.dodge_chance = 0
	game.player.dash_moved = false
	game.get_node("Enemies").set_physics_process(false)
	paused = true
	for difficulty: DifficultyData in DifficultyCatalog.ALL:
		var difficulty_boss: Enemy = load("res://scenes/enemies/enemy.tscn").instantiate()
		difficulty_boss.configure(EnemyCatalog.CAVITY_KING, game.player, 15, difficulty.id)
		game.get_node("Enemies").add_child(difficulty_boss)
		difficulty_boss.set_simulation_enabled(false)
		difficulty_boss.boss_phase = 2
		var difficulty_attack := difficulty_boss.acid_king_encounter
		difficulty_attack.pressure.used = true # Ordinary attack fixture; shield progression has its own suite.
		var p := difficulty_attack.profile
		check(p.spit != EnemyCatalog.CAVITY_KING.acid_king_profile.spit and EnemyCatalog.CAVITY_KING.acid_king_profile.spit.speed == 370, "difficulty mutated the shared spit resource")
		check(p.spit_count() == 5 + difficulty.boss_volley_bonus * 2 and is_equal_approx(p.spit.speed, 370 * difficulty.boss_projectile_speed_multiplier), "spit count/speed ignores difficulty")
		check(p.stomp_sequences == (2 if difficulty.boss_volley_bonus >= 1 else 1) and p.spit_warning_seconds == 0.75, "stomp pressure or warning scales incorrectly")
		# The close blind spot was larger than a melee weapon's whole reach.
		# Circling at the same close range must be punished; moving out must
		# remain possible at 72% baseline speed, without dash.
		for distance in [100.0, 135.0]:
			_place(difficulty_boss)
			game.player.global_position = difficulty_boss.global_position + Vector2(distance, 0)
			difficulty_attack.begin(difficulty_attack.Attack.STOMP)
			var plan := difficulty_attack.rows.duplicate(true)
			var first := EnemySnapshot.capture(difficulty_boss)
			difficulty_attack.advance(difficulty_attack.stomp_warning_duration() - 0.001)
			check(game.player.stats.health == 100000, "near stone wave hit before its warning")
			difficulty_attack.advance(0.002 + difficulty_attack._stomp_duration())
			check(game.player.stats.health < 100000, "standing in melee range ignored the entire stone wave")
			EnemySnapshot.restore(difficulty_boss, first)
			game.player.stats.health = 100000
			game.player.hurt_time = 0
			for tick in ceili((difficulty_attack.stomp_warning_duration() + 0.02) / STEP):
				game.player.global_position = difficulty_boss.global_position + Vector2.from_angle(tick * STEP * PlayerStats.BASE_MOVE_SPEED / distance) * distance
				difficulty_attack.advance(STEP)
			check(game.player.stats.health < 100000, "circling in melee still ignored the near stomp")
			var escaped := false
			for direction in 32:
				EnemySnapshot.restore(difficulty_boss, first)
				game.player.global_position = difficulty_boss.global_position + Vector2(distance, 0)
				game.player.stats.health = 100000
				game.player.hurt_time = 0
				var goal: Vector2 = game.player.global_position + Vector2.from_angle(direction * TAU / 32) * 260
				var clear := true
				for tick in ceili((difficulty_attack.stomp_warning_duration() + difficulty_attack._stomp_duration()) / STEP):
					game.player.global_position = game.player.global_position.move_toward(goal, PlayerStats.BASE_MOVE_SPEED * 0.72 * STEP)
					if game.player.global_position.distance_to(difficulty_boss.global_position) < difficulty_boss.data.radius + HazardGeometry.PLAYER_RADIUS - 0.01:
						clear = false
						break
					difficulty_attack.advance(STEP)
					if game.player.stats.health < 100000: break
				if clear and game.player.stats.health == 100000:
					escaped = true
					break
			check(escaped, "%s near stomp at %.0f had no slowed escape without dash" % [difficulty.id, distance])
			check(difficulty_attack.rows.is_empty() or difficulty_attack.rows[0].at == plan[0].at, "near stomp moved after showing its warning")
		_place(difficulty_boss)
		difficulty_attack.begin(difficulty_attack.Attack.CHANNELS)
		difficulty_attack.advance(p.warning_seconds)
		check(difficulty_attack.state == difficulty_attack.State.WARN_SPIT and difficulty_attack.spit.entries.is_empty() and difficulty_attack.spit_rays.size() == p.spit_count(), "river failed to announce its aimed fan")
		var origin := difficulty_attack.spit_origin
		var rays := difficulty_attack.spit_rays.duplicate()
		var lead: Vector2 = game.player.global_position + (game.player.velocity * p.spit_lead_seconds).limit_length(p.spit_lead_distance)
		check(rays[rays.size() / 2].is_equal_approx(origin.direction_to(lead)), "fan retained an obsolete target")
		var warning := difficulty_attack.save_data()
		difficulty_attack.restore(warning)
		check(difficulty_attack.save_data() == warning and AcidKingSnapshot.valid(warning), "new fan warning failed snapshot roundtrip")
		game.player.global_position += Vector2(400, 200)
		difficulty_attack.advance(p.spit_warning_seconds - 0.001)
		check(difficulty_attack.spit.entries.is_empty() and difficulty_attack.spit_rays == rays and difficulty_boss.global_position == origin, "fan tracked the player, moved origin or fired early")
		difficulty_attack.advance(0.201)
		check(difficulty_attack.spit.entries.size() == p.spit_count(), "long frame lost fan rays")
		for entry in difficulty_attack.spit.entries:
			check(is_equal_approx(entry.life, p.spit.lifetime - 0.2) and is_equal_approx(entry.at.distance_to(origin), p.spit.speed * 0.2), "fan projectile advanced before its birth")
		var flying := difficulty_attack.save_data()
		difficulty_attack.restore(flying)
		check(difficulty_attack.save_data() == flying, "flying acid fan changed on restore")
		# Phase changes cancel both warning geometry and actual projectile batches.
		BossAttackController.start_boss_phase(difficulty_boss)
		check(difficulty_attack.spit.entries.is_empty() and difficulty_attack.spit_rays.is_empty() and difficulty_attack.fields.is_empty(), "phase interruption retained fan/river hazards")
		_place(difficulty_boss)
		difficulty_attack.begin(difficulty_attack.Attack.STOMP)
		difficulty_attack.advance(difficulty_attack.stomp_warning_duration() + difficulty_attack._stomp_duration())
		if p.stomp_sequences == 2:
			check(difficulty_attack.state == difficulty_attack.State.CHASE_STOMP and difficulty_attack.stomp_index == 1, "Hard/Hell omitted the second stomp")
			var chase := difficulty_attack.save_data()
			difficulty_attack.restore(chase)
			check(difficulty_attack.save_data() == chase, "follow-up chase failed snapshot roundtrip")
			game.player.global_position += Vector2(90, 130)
			var distance := difficulty_boss.global_position.distance_to(game.player.global_position)
			difficulty_attack.advance(p.stomp_chase_seconds)
			check(difficulty_attack.state == difficulty_attack.State.WARN_STOMP and is_equal_approx(difficulty_attack.remaining, difficulty_attack.stomp_warning_duration()) and difficulty_boss.global_position.distance_to(game.player.global_position) < distance, "second stomp omitted pursuit/full new warning")
			var fixed := difficulty_attack.rows.duplicate(true)
			var retargeted := difficulty_boss.global_position.direction_to(game.player.global_position)
			check(difficulty_attack.aim.is_equal_approx(retargeted), "second stomp did not reacquire Denti")
			game.player.global_position += Vector2(150, -90)
			difficulty_attack.advance(difficulty_attack.remaining - 0.001)
			check(difficulty_attack.rows == fixed, "follow-up stomp tracked Denti during its warning")
			difficulty_attack.advance(0.001 + difficulty_attack._stomp_duration())
		check(difficulty_attack.state == difficulty_attack.State.RECALL and difficulty_attack.stomp_index == p.stomp_sequences, "stomp chain failed to finish")
		# v1 serial saves complete the announced single sequence as before.
		_place(difficulty_boss)
		difficulty_attack.begin(difficulty_attack.Attack.STOMP)
		var old := difficulty_attack.save_data()
		old.version = 1
		for key in ["stomp_total", "stomp_index", "spit_origin", "spit_rays", "spit_projectiles"]: old.erase(key)
		difficulty_attack.restore(old)
		difficulty_attack.advance(difficulty_attack.remaining + difficulty_attack._stomp_duration())
		check(difficulty_attack.state == difficulty_attack.State.RECALL and difficulty_attack.spit.entries.is_empty(), "old save gained an unannounced extra attack")
		_place(difficulty_boss)
		difficulty_boss.global_position = game.player.global_position + Vector2(-600, 0)
		difficulty_attack.advance(p.approach_seconds + 0.001)
		check(difficulty_attack.state == difficulty_attack.State.POSITION, "distant King started an ineffective fan before approaching")
		difficulty_boss.free()
	# Real save/scene reload with an active aimed warning.
	game.wave.difficulty_id = &"hell"
	game._create_enemy(EnemyCatalog.CAVITY_KING, Vector2(770, 620))
	game.boss.acid_king_encounter.pressure.used = true
	var boss: Enemy = game.boss
	boss.set_simulation_enabled(false)
	_place(boss)
	var a := boss.acid_king_encounter
	a.begin(a.Attack.CHANNELS)
	a.advance(a.profile.warning_seconds + 0.2)
	var before := a.save_data()
	game._save_run()
	session.resume_requested = true
	paused = false
	change_scene_to_file("res://scenes/game/game.tscn")
	await process_frame
	await process_frame
	game = current_scene
	game.player.set_physics_process(false)
	game.get_node("Enemies").set_physics_process(false)
	boss = game.boss
	boss.set_simulation_enabled(false)
	a = boss.acid_king_encounter
	paused = true
	var loaded := a.save_data()
	var advanced: float = loaded.elapsed - before.elapsed
	check(loaded.state == a.State.WARN_SPIT and loaded.spit_origin == before.spit_origin and loaded.spit_rays == before.spit_rays and absf(loaded.remaining - before.remaining + advanced) < 0.00001 and advanced >= 0 and advanced <= STEP * 2 + 0.000001, "real reload lost fixed fan warning/timing")
	for bad in [{"spit_rays": [[0]]}, {"spit_projectiles": [{}]}, {"stomp_total": "bad"}, {"spit_origin": [INF, 0]}]:
		check(not AcidKingSnapshot.valid(bad), "invalid assault snapshot entered runtime")
	a.advance(a.remaining + 0.1)
	boss.health = 1
	boss.boss_damage_budget = boss.max_health
	boss.boss_phase = 2
	boss.take_damage(1000000)
	check(boss.dying and a.spit.entries.is_empty() and a.spit_rays.is_empty() and a.fields.is_empty(), "death retained new hazards")
	boss.free()
	game.free()
	paused = false
	session.clear_run()
	if failures.is_empty(): print("PASS king_assault: four-tier attacks, fixed full warnings, chase/reaim, projectile birth times, save/real reload, v1 migration, phase/death cleanup")
	finish_checks()
