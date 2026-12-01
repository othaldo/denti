extends "res://tests/support/test_runtime.gd"
const STEP := 1.0 / 60
var game: Node2D
func _initialize() -> void: call_deferred("_run")
func _place(boss: Enemy) -> void:
	boss.crown_court_encounter.retinue.used = true # Isolate original court attacks.
	boss.crown_court_encounter.cancel()
	boss.boss_phase_timer = 0
	boss.global_position = Vector2(770, 650)
	game.player.global_position = Vector2(1010, 650)
	game.player.velocity = Vector2.ZERO
	game.player.stats.health = 100000
	game.player.hurt_time = 0
	game.player.get_node("Camera2D").force_update_scroll()
func _run() -> void:
	root.get_node("SceneTransitions").enabled = false
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://emperor_final_test.json"
	session.resume_requested = false
	session.clear_run()
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	game.wave.active = false
	game.wave.current_wave = 20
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
		difficulty_boss.configure(EnemyCatalog.CAVITY_EMPEROR, game.player, 20, difficulty.id)
		game.get_node("Enemies").add_child(difficulty_boss)
		difficulty_boss.set_simulation_enabled(false)
		var difficulty_attack := difficulty_boss.crown_court_encounter
		var p := difficulty_attack.profile
		var extra := 1 if difficulty == DifficultyCatalog.HELL else 0
		check(p.max_verdicts == 3 + extra and p.max_portals == 3 + extra and p.max_pulses == 3 + extra, "Hell did not receive its extra repetition")
		var salvo_counts := {}
		for sequence in [0, 3, 6]:
			salvo_counts[p.projectile_salvos(sequence, 2, 0)] = true
		check(salvo_counts.size() == mini(p.portals(2), 3) and salvo_counts.has(1) and not salvo_counts.has(4), "projectile salvos did not vary within the difficulty limit")
		check(p.needles != EnemyCatalog.CAVITY_EMPEROR.crown_court_profile.needles and EnemyCatalog.CAVITY_EMPEROR.crown_court_profile.needles.speed == 560 and is_equal_approx(p.needles.speed, 560 * difficulty.boss_projectile_speed_multiplier), "needle scaling mutated or ignored its resource")
		_place(difficulty_boss)
		difficulty_boss.boss_phase = p.combo_phase
		difficulty_attack.begin(difficulty_attack.Attack.EDICT)
		difficulty_attack.step_index = p.verdicts(difficulty_boss.boss_phase) - 1
		difficulty_attack._edict()
		check(not difficulty_attack.portal_combo and not difficulty_attack.portal_followup and difficulty_attack.remaining >= 0.9, "new verdict retained the obsolete simultaneous portal")
		game.player.global_position += Vector2(0, 120)
		game.player.velocity = Vector2(120, 0)
		game.player.get_node("Camera2D").force_update_scroll()
		difficulty_attack.advance(difficulty_attack.remaining + p.impact_seconds)
		check(difficulty_attack.state == difficulty_attack.State.PORTAL_WARN and difficulty_attack.portal_followup and is_equal_approx(difficulty_attack.remaining, p.portal_warning_seconds), "verdict did not reacquire a fully warned portal")
		var predicted: Vector2 = game.player.global_position + (game.player.velocity * (p.portal_warning_seconds + p.portal_half_length / p.lance.speed)).limit_length(p.portal_lead_distance)
		check(Geometry2D.get_closest_point_to_segment(predicted, difficulty_attack.portal_a, difficulty_attack.portal_b).distance_to(predicted) < 0.01 and difficulty_attack.portal_a.direction_to(difficulty_attack.portal_b).dot(game.player.velocity.normalized()) < -0.99, "portal failed to intercept the newly sampled movement head-on")
		check(DentiArena.visible_world_rect(difficulty_boss).has_point(difficulty_attack.portal_b), "moving portal had no warned endpoint in view")
		var saved := difficulty_attack.save_data()
		difficulty_attack.restore(saved)
		check(difficulty_attack.save_data() == saved, "follow-up ownership or geometry changed on restore")
		var portals := difficulty_attack.portals_fired
		var first := difficulty_attack.portal_a
		var last := difficulty_attack.portal_b
		game.player.global_position += Vector2(-400, 200)
		difficulty_attack.advance(difficulty_attack.remaining - 0.001)
		check(difficulty_attack.portal_a == first and difficulty_attack.portal_b == last and difficulty_attack.portals_fired == portals, "intercept tracked Denti or launched early")
		var salvo_total := difficulty_attack.portal_salvo_total
		difficulty_attack.advance(0.001 + first.distance_to(last) / p.lance.speed)
		for index in range(1, salvo_total):
			check(difficulty_attack.state == difficulty_attack.State.PORTAL_WARN and difficulty_attack.portal_salvo_index == index and difficulty_attack.portal_a != first and is_equal_approx(difficulty_attack.remaining, p.projectile_followup_warning_seconds), "portal salvo did not lock a fresh course with a full warning")
			var length := difficulty_attack.portal_a.distance_to(difficulty_attack.portal_b)
			difficulty_attack.advance(difficulty_attack.remaining + maxf(length / p.lance.speed, 0.01))
		check(difficulty_attack.state == difficulty_attack.State.REPOSITION and difficulty_attack.attack_kind == difficulty_attack.Attack.NERVE and difficulty_attack.portals_fired == portals + salvo_total, "portal salvos replayed or failed to continue the nerve chain")
		_place(difficulty_boss)
		difficulty_boss.boss_phase = 1
		game.player.velocity = Vector2(150, 0)
		difficulty_attack.begin(difficulty_attack.Attack.NERVE)
		var rays := difficulty_attack.needle_rays.duplicate()
		var source := difficulty_attack.origin
		check(not difficulty_attack.combo and rays.size() == p.needle_count(), "nerve warning omitted its fast aimed fan")
		saved = difficulty_attack.save_data()
		difficulty_attack.restore(saved)
		check(difficulty_attack.save_data() == saved, "aimed needle warning failed snapshot roundtrip")
		game.player.global_position += Vector2(500, 200)
		difficulty_attack.advance(difficulty_attack.remaining - 0.001)
		check(difficulty_attack.needle_rays == rays and difficulty_attack.needles.entries.is_empty() and difficulty_boss.global_position == source, "needles retargeted, moved origin or fired early")
		difficulty_attack.advance(0.201)
		check(difficulty_attack.needles.entries.size() == p.needle_count(), "long frame lost fast fan projectiles")
		for entry in difficulty_attack.needles.entries:
			check(is_equal_approx(entry.life, p.needles.lifetime - 0.2) and is_equal_approx(entry.at.distance_to(source), p.needles.speed * 0.2), "fast projectile advanced before its birth")
		saved = difficulty_attack.save_data()
		difficulty_attack.restore(saved)
		check(difficulty_attack.save_data() == saved, "flying needles changed on restore")
		var pulses := difficulty_attack.pulses_fired
		var first_fan := difficulty_attack.needles.fired
		var fan_count := difficulty_attack.needle_salvo_total
		difficulty_attack.advance(difficulty_attack.remaining)
		for index in range(1, fan_count):
			check(difficulty_attack.state == difficulty_attack.State.NEEDLE_TURN and difficulty_attack.needle_salvo_index == index and difficulty_attack.needle_rays.is_empty(), "the Emperor skipped the visible turn between volleys")
			var turning := difficulty_attack.save_data()
			difficulty_attack.restore(turning)
			check(difficulty_attack.save_data() == turning, "resuming a dart turn changed the aim or remaining time")
			difficulty_attack.advance(difficulty_attack.remaining)
			check(difficulty_attack.state == difficulty_attack.State.NERVE_WARN and difficulty_attack.needle_rays != rays and is_equal_approx(difficulty_attack.remaining, p.needle_followup_warning_seconds), "secondary darts did not aim anew with a short readable warning")
			var following := difficulty_attack.save_data()
			difficulty_attack.restore(following)
			check(difficulty_attack.save_data() == following, "resuming a dart salvo changed its place in the chain")
			difficulty_attack.advance(difficulty_attack.remaining + difficulty_attack.needle_release_duration())
		check(difficulty_attack.pulses_fired == pulses and difficulty_attack.needles.fired == first_fan + (fan_count - 1) * p.needle_count(), "extra dart salvos repeated a radial pulse or omitted darts")
		difficulty_attack.advance(p.reposition_seconds)
		check(difficulty_attack.state == difficulty_attack.State.NERVE_WARN and difficulty_attack.step_index == 1 and difficulty_attack.needle_rays.is_empty() and is_equal_approx(difficulty_attack.remaining, p.nerve_warning_seconds), "aimed fans did not alternate with a fully warned plain ring")
		var airborne := difficulty_attack.needles.save_data().filter(func(entry: Dictionary) -> bool: return entry.source == "imperial_needle")
		BossAttackController.start_boss_phase(difficulty_boss)
		var expected_airborne := airborne if difficulty.id == &"hell" else []
		check(difficulty_attack.needles.save_data() == expected_airborne and difficulty_attack.needle_rays.is_empty() and difficulty_attack.guard_remaining == 0 and not difficulty_attack.transition_needle_burst, "phase change kept hazards other than Hell's already-fired darts")
		_place(difficulty_boss)
		difficulty_attack._open()
		var facing := difficulty_attack.facing
		var position := difficulty_boss.global_position
		difficulty_attack.advance(p.recovery_settle_seconds)
		check(difficulty_boss.global_position == position and difficulty_attack.facing == facing, "core opening omitted its initial breath")
		difficulty_attack.advance(p.turn_seconds * 0.5)
		check(difficulty_attack.state == difficulty_attack.State.OPEN and difficulty_attack.facing != facing and difficulty_boss.global_position != position and difficulty_attack.exposed, "guard turn failed to overlap exposed pursuit")
		saved = difficulty_attack.save_data()
		difficulty_attack.restore(saved)
		check(difficulty_attack.save_data() == saved, "moving guard turn did not resume exactly")
		difficulty_attack.advance(difficulty_attack.remaining + p.recovery_seconds)
		check(difficulty_attack.state == difficulty_attack.State.POSITION and difficulty_attack.guard_remaining == 0 and difficulty_attack.facing.is_equal_approx(Vector2.from_angle(difficulty_attack.turn_to)), "new sequence reintroduced the idle turn state")
		_place(difficulty_boss)
		difficulty_attack.begin(difficulty_attack.Attack.NERVE)
		var legacy := difficulty_attack.save_data()
		legacy.version = 1
		for key in ["needle_rays", "needles", "portal_followup", "legacy_sequence", "guard_remaining", "guard_delay"]: legacy.erase(key)
		difficulty_attack.restore(legacy)
		difficulty_attack.advance(difficulty_attack.remaining)
		check(difficulty_attack.legacy_sequence and difficulty_attack.needles.entries.is_empty(), "v1 warning gained an unannounced new fan")
		if difficulty == DifficultyCatalog.NORMAL:
			for kind in [CrownCourtEncounter.Attack.PORTAL, CrownCourtEncounter.Attack.NERVE, CrownCourtEncounter.Attack.EDICT]:
				for stepped in [false, true]:
					check(_curve_hit(difficulty_boss, kind, stepped, false), "a repeated curve still avoided attack %d (keyboard: %s)" % [kind, stepped])
					check(not _curve_hit(difficulty_boss, kind, stepped, true), "attack %d tracked a direction change after its warning (keyboard: %s)" % [kind, stepped])
		difficulty_boss.free()
	# Real continue must preserve an aimed follow-up, not only a direct snapshot.
	game.wave.difficulty_id = &"hell"
	game._create_enemy(EnemyCatalog.CAVITY_EMPEROR, Vector2(770, 650))
	var boss: Enemy = game.boss
	boss.set_simulation_enabled(false)
	_place(boss)
	boss.boss_phase = 1
	var a := boss.crown_court_encounter
	a.begin(a.Attack.EDICT)
	a.step_index = a.profile.verdicts(1) - 1
	a._edict()
	a.advance(a.remaining + a.profile.impact_seconds + 0.2)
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
	a = boss.crown_court_encounter
	paused = true
	var loaded := a.save_data()
	var advanced: float = loaded.elapsed - before.elapsed
	check(loaded.state == a.State.PORTAL_WARN and loaded.portal_followup and loaded.portal_a == before.portal_a and loaded.portal_b == before.portal_b and absf(loaded.remaining - before.remaining + advanced) < 0.00001 and advanced >= 0 and advanced <= STEP * 2 + 0.000001, "real continue lost the newly aimed portal")
	for bad in [{"needle_rays": [[0]]}, {"needles": [{}]}, {"guard_delay": "bad"}, {"portal_followup": []}]:
		check(not CrownCourtSnapshot.valid(bad), "malformed new court data entered runtime")
	_place(boss)
	boss.boss_phase = 1
	a.begin(a.Attack.NERVE)
	a.advance(a.remaining + 0.1)
	boss.health = 1
	boss.boss_damage_budget = boss.max_health
	boss.boss_phase = 2
	boss.take_damage(1000000)
	check(boss.dying and a.needles.entries.is_empty() and a.needle_rays.is_empty() and a.guard_remaining == 0, "death retained new hazards or guard motion")
	boss.free()
	game.free()
	paused = false
	session.clear_run()
	if failures.is_empty(): print("PASS emperor_final: four-tier repetition/speed scaling, reaimed intercept, complete fixed warnings, overlapping guard, projectile birth times, snapshots/real continue, v1 migration and phase/death cleanup")
	finish_checks()


func _curve_hit(boss: Enemy, kind: int, stepped: bool, dodge: bool) -> bool:
	_place(boss)
	boss.boss_phase = 0
	var attack := boss.crown_court_encounter
	var player: Player = game.player
	var center := player.arena.arena_size * 0.5
	var radius := 185.0
	var speed := 345.0
	var turn := speed / radius
	var angle := -turn * STEP * 102.0
	var boss_position := center if kind == CrownCourtEncounter.Attack.EDICT else center + Vector2(-125, 70)
	boss.global_position = boss_position
	attack.remaining = 90.0
	for tick in 102:
		angle += turn * STEP
		_follow_curve(player, center, radius, speed, angle, stepped)
		attack.advance(STEP)
	boss.global_position = boss_position
	player.get_node("Camera2D").force_update_scroll()
	attack.begin(kind)
	if kind == CrownCourtEncounter.Attack.EDICT:
		attack.step_index = attack.profile.verdicts(0) - 1
		var announced := attack.save_data()
		attack.restore(announced)
		check(attack.edict_needle_angle == announced.edict_needle_angle, "saving a court verdict retargeted its dart fan")
	attack.portal_salvo_total = 1
	attack.needle_salvo_total = 1
	var batch := attack.lances if kind == CrownCourtEncounter.Attack.PORTAL else attack.needles
	var damage := batch.damage_dealt
	var start_health := player.stats.health
	var fired := batch.fired
	for tick in 200:
		if dodge and tick > 24:
			if tick == 25: player.velocity = center.direction_to(player.global_position) * speed
			player.global_position = player.arena.clamp_player(player.global_position + player.velocity * STEP)
		else:
			angle += turn * STEP
			_follow_curve(player, center, radius, speed, angle, stepped)
		attack.shots.clear()
		attack.verdict_hit = true # Isolate the dart fan from the floor hit.
		attack.advance(STEP)
		if batch.fired > fired and batch.entries.is_empty() and attack.portal_wake.is_empty(): break
	return player.stats.health < start_health if kind == CrownCourtEncounter.Attack.PORTAL else batch.damage_dealt > damage

func _follow_curve(player: Player, center: Vector2, radius: float, speed: float, angle: float, stepped: bool) -> void:
	var direction := angle + PI * 0.5
	if stepped:
		var step_angle := PI / 4.0
		var edge := floorf(angle / step_angle - 0.5) * step_angle + step_angle * 0.5
		var radial := Vector2.from_angle(edge).lerp(Vector2.from_angle(edge + step_angle), (angle - edge) / step_angle)
		player.global_position = center + radial * radius
		player.velocity = Vector2.from_angle(snappedf(direction, step_angle)) * speed * (sin(PI / 8.0) / (PI / 8.0))
	else:
		player.global_position = center + Vector2.from_angle(angle) * radius
		player.velocity = Vector2.from_angle(direction) * speed
