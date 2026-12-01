extends "res://tests/support/test_runtime.gd"

var game: Node2D
var boss: Enemy
var attack: CrownCourtEncounter

func _initialize() -> void: call_deferred("_run")
func _fresh(kind: int = 0, phase: int = 0) -> void:
	attack.cancel()
	attack.cycle = 0
	boss.boss_phase = phase
	boss.boss_phase_timer = 0
	boss.global_position = Vector2(770, 620)
	game.player.global_position = Vector2(1010, 650)
	game.player.stats.health = 100000
	game.player.hurt_time = 0
	game.player.dash_moved = false
	game.player.get_node("Camera2D").force_update_scroll()
	attack.begin(kind)

func _run() -> void:
	root.get_node("SceneTransitions").enabled = false
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://crown_court_test.json"
	session.resume_requested = false
	session.clear_run()
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	game.wave.current_wave = 20
	game.wave.active = false
	game.wave.set_process(false)
	game.player.set_physics_process(false)
	game.player.loadout.restore([])
	game.player.stats.max_health = 100000
	game.player.stats.health = 100000
	game.player.stats.shield_charges = 0
	game.player.stats.dodge_chance = 0
	game._create_enemy(EnemyCatalog.CAVITY_EMPEROR, Vector2(770, 620))
	boss = game.boss
	attack = boss.crown_court_encounter
	boss.set_simulation_enabled(false)
	game.get_node("Enemies").set_physics_process(false)
	paused = true
	check(attack != null and attack.rig.bones.size() == 8, "Emperor modular court was not connected")
	for bone: Bone2D in attack.rig.bones.values(): check(bone.scale == Vector2.ONE, "Emperor art was stretched")
	# Every new floor attack aims its dangerous sector at Denti, across the
	# whole arena. The combined nerve attack must use the same targeting rule.
	for kind in [CrownCourtEncounter.Attack.EDICT, CrownCourtEncounter.Attack.NERVE]:
		for index in 8:
			_fresh(kind, 2)
			game.player.global_position = boss.global_position + Vector2.from_angle(index * TAU / 8) * 250
			attack.begin(kind)
			var toward := attack.origin.direction_to(game.player.global_position)
			check(absf(Vector2.from_angle(attack.edict_angle).angle_to(toward)) < 0.0001, "new court warning did not aim its damaging sector at Denti")
			var locked := attack.edict_angle
			var fixed_origin := attack.origin
			var saved_warning := attack.save_data()
			game.player.global_position = attack.origin + toward.rotated(PI * 0.5) * 250
			attack.advance(0.3)
			check(attack.edict_angle == locked and attack.origin == fixed_origin, "court warning chased Denti after locking")
			attack.restore(saved_warning)
			check(attack.edict_angle == locked and attack.origin == fixed_origin, "restoring a court warning retargeted it")
	# A warning beginning partway through a dash uses the position at its birth.
	for kind in [CrownCourtEncounter.Attack.EDICT, CrownCourtEncounter.Attack.NERVE]:
		_fresh(kind, 2)
		game.player.motion_start = boss.global_position + Vector2(250, -120)
		game.player.motion_end = boss.global_position + Vector2(250, 120)
		game.player.global_position = game.player.motion_end
		game.player.motion_tick = Engine.get_physics_frames()
		game.player.dash_motion_seconds = 0.4
		game.player.dash_moved = true
		attack.begin(kind, 0.1)
		var expected := attack.origin.direction_to(HazardGeometry.player_at(game.player, 0.1))
		check(absf(Vector2.from_angle(attack.edict_angle).angle_to(expected)) < 0.0001, "court aimed at the end of the frame instead of warning birth")
	_fresh()
	var fixed_angle := attack.edict_angle
	check(HazardGeometry.circle_sector(game.player.global_position, attack.origin, Vector2.from_angle(fixed_angle), attack.profile.court_radius, deg_to_rad(attack.profile.court_half_angle)), "stationary Denti starts outside the targeted verdict")
	attack.advance(attack.profile.warning_seconds - 0.001)
	check(game.player.stats.health == 100000 and attack.shots.entries.is_empty() and attack.needles.entries.is_empty(), "court hit during its warning")
	attack.advance(0.011)
	check(game.player.stats.health < 100000 and attack.verdict_hit, "announced court sector missed stationary Denti")
	check(not attack.needles.entries.is_empty(), "new court failed to release its warned fast fan")
	for entry in attack.needles.entries:
		var angular_distance := minf(absf(Vector2.from_angle(fixed_angle).angle_to(entry.velocity)), absf(Vector2.from_angle(fixed_angle + PI).angle_to(entry.velocity)))
		check(angular_distance <= deg_to_rad(attack.profile.court_half_angle) + 0.0001, "court fan exceeded its announced angular footprint")
	var health: float = game.player.stats.health
	attack.shots.clear()
	attack.needles.clear()
	var save := attack.save_data()
	attack.restore(save)
	game.player.hurt_time = 0
	attack.advance(0.02)
	check(game.player.stats.health == health, "resume replayed a resolved verdict hit")
	_fresh()
	game.player.global_position += Vector2(-280, 180)
	attack.advance(0.5)
	check(attack.edict_angle == fixed_angle, "court retargeted its announced angle after Denti moved")
	attack.advance(attack.remaining + attack.profile.impact_seconds + attack.profile.reposition_seconds)
	var new_target := attack.origin.direction_to(game.player.global_position)
	check(attack.state == CrownCourtEncounter.State.EDICT_WARN and absf(Vector2.from_angle(attack.edict_angle).angle_to(new_target)) < 0.0001, "follow-up verdict did not acquire Denti's new position")
	_fresh(CrownCourtEncounter.Attack.PORTAL)
	var a := attack.portal_a
	var b := attack.portal_b
	attack.advance(attack.profile.portal_warning_seconds - 0.001)
	check(attack.lances.entries.is_empty() and game.player.stats.health == 100000, "portal fired prematurely")
	game.player.global_position += Vector2(0, 400)
	attack.advance(0.121)
	check(attack.portal_a == a and attack.portal_b == b, "portal warning retargeted after Denti moved")
	check(attack.lances.entries[0].at.is_equal_approx(a + a.direction_to(b) * attack.profile.lance.speed * 0.12), "long frame advanced a portal lance before birth")
	var flight_save := attack.save_data()
	attack.restore(flight_save)
	check(attack.save_data() == flight_save, "portal resume changed lance speed, destination or pose")
	_fresh(CrownCourtEncounter.Attack.PORTAL)
	attack.advance(1.0 + 0.35)
	check(game.player.stats.health < 100000, "portal lance did not hit Denti on its announced path")
	_fresh(CrownCourtEncounter.Attack.PORTAL)
	var trail_start := attack.portal_a
	var flight := attack.portal_a.distance_to(attack.portal_b) / attack.profile.lance.speed
	game.player.global_position = Vector2(1300, 1100)
	attack.advance(attack.remaining + flight + 0.01)
	check(attack.lances.entries.is_empty() and not attack.portal_wake.is_empty(), "portal trail vanished with its torpedo")
	var trail_save := attack.save_data()
	attack.restore(trail_save)
	check(attack.save_data() == trail_save, "resuming moved the portal trail or reset its age")
	game.player.global_position = trail_start
	game.player.hurt_time = 0.1
	attack.advance(0.02)
	check(not attack.portal_wake.hit and game.player.stats.health == 100000, "a different hit exhausted the trail")
	game.player.hurt_time = 0.0
	attack.advance(0.02)
	check(game.player.stats.health < 100000, "crossing the active trail after the torpedo was safe")
	health = game.player.stats.health
	var hit_trail := attack.save_data()
	attack.restore(hit_trail)
	game.player.hurt_time = 0
	attack.advance(0.02)
	check(game.player.stats.health == health, "resuming repeated the portal trail hit")
	# A dash crossing a live verdict must not tunnel through both clear endpoints.
	_fresh()
	attack.advance(attack.profile.warning_seconds)
	var center := attack.origin + Vector2.from_angle(attack.edict_angle) * 230
	var cross := Vector2.from_angle(attack.edict_angle).orthogonal() * 230
	game.player.motion_start = center - cross
	game.player.motion_end = center + cross
	game.player.global_position = game.player.motion_end
	game.player.motion_tick = Engine.get_physics_frames()
	game.player.dash_motion_seconds = 0.16
	game.player.dash_moved = true
	attack.advance(0.16)
	check(game.player.stats.health < 100000, "dash tunneled through a court sector")
	_fresh(CrownCourtEncounter.Attack.NERVE)
	var shots_before := attack.shots.fired
	attack.advance(attack.nerve_warning_duration() + 0.01)
	check(attack.shots.fired - shots_before == attack.profile.rays(0), "nerve ring omitted rays or silently capped its volley")
	var pulse_before := attack.pulses_fired
	boss.boss_phase = 2
	boss.health = boss.max_health
	boss.boss_damage_budget = boss.max_health
	for hit in 40: boss.take_damage(1)
	check(attack.pulses_fired == pulse_before, "individual weapon hits manufactured extra nerve pulses")
	_fresh()
	boss.boss_phase = 2
	boss.health = boss.max_health
	boss.boss_damage_budget = boss.max_health
	attack.facing = Vector2.RIGHT
	var front := boss.take_damage(20, null, false, &"", [], Vector2.LEFT)
	var rear := boss.take_damage(20, null, false, &"", [], Vector2.RIGHT)
	attack.state = CrownCourtEncounter.State.OPEN
	var open_hit := boss.take_damage(20, null, false, &"", [], Vector2.LEFT)
	check(rear > front * 1.7 and open_hit > rear, "crown guard ignores real hit direction or core exposure")
	# Each difficulty owns independent data and all three attack clocks survive pause.
	var previous_projectiles := -1
	var measurements: Array[Dictionary] = []
	for difficulty: DifficultyData in DifficultyCatalog.ALL:
		game.wave.difficulty_id = difficulty.id
		boss.configure(EnemyCatalog.CAVITY_EMPEROR, game.player, 20, difficulty.id)
		attack.profile = EnemyCatalog.CAVITY_EMPEROR.crown_court_profile.for_difficulty(difficulty)
		attack.shots.profile = attack.profile.shots
		attack.lances.profile = attack.profile.lance
		check(attack.profile.shots != EnemyCatalog.CAVITY_EMPEROR.crown_court_profile.shots and attack.profile.shots.speed == 225 * difficulty.boss_projectile_speed_multiplier, "Emperor shared projectile data across difficulties")
		check(attack.profile.warning_seconds == 1.05 and attack.profile.portal_warning_seconds == 1 and attack.profile.nerve_warning_seconds == 1.05, "difficulty shortened Emperor reaction windows")
		for kind in [0, 1, 2]:
			_fresh(kind, 2)
			if kind != CrownCourtEncounter.Attack.PORTAL:
				check(absf(Vector2.from_angle(attack.edict_angle).angle_to(attack.origin.direction_to(game.player.global_position))) < 0.0001, "court targeting differs by difficulty")
			for seconds in [0.2, 0.8, 0.3, 0.5, 1.0, 1.2]:
				attack.advance(seconds)
				var before := attack.save_data()
				EnemySnapshot.restore(boss, EnemySnapshot.capture(boss))
				check(before == attack.save_data(), "difficulty-specific court snapshot changed live hazards")
		_fresh(0, 2)
		var fired := attack.shots.fired + attack.needles.fired
		var warned := attack.warnings
		var portaled := attack.portals_fired
		var stepped := attack.movement
		var peak := 0
		var kinds := {}
		for tick in 3600:
			game.player.hurt_time = maxf(game.player.hurt_time - 1.0 / 60, 0)
			attack.advance(1.0 / 60)
			kinds[attack.attack_kind] = true
			peak = maxi(peak, attack.shots.entries.size() + attack.needles.entries.size())
			check(attack.shots.entries.size() <= attack.profile.shots.maximum and attack.needles.entries.size() <= attack.profile.needles.maximum and attack.lances.entries.size() <= attack.profile.lance.maximum, "court exceeded its hazard budgets")
		var total := attack.shots.fired + attack.needles.fired - fired
		check(kinds.size() == 3 and total > previous_projectiles, "actual Emperor repertoire/pressure did not scale between difficulties")
		previous_projectiles = total
		measurements.append({"difficulty": str(difficulty.id), "seconds": 60, "projectiles": total, "portals": attack.portals_fired - portaled, "warnings": attack.warnings - warned, "movement": snappedf(attack.movement - stepped, 0.1), "peak_shots": peak})
	print("EMPEROR PRESSURE: ", JSON.stringify(measurements))
	var frozen := attack.save_data()
	await process_frame
	await process_frame
	check(attack.save_data() == frozen, "pause advanced the court clock")
	for bad in [{"combo": []}, {"state": "bad"}, {"portal_a": [1]}, {"shots": [{"position": [1, 2], "velocity": [0, "bad"], "life": 1, "damage": 1}]}]:
		check(RunSaveData.normalize({"wave": 20, "player": {}, "enemies": [{"crown_court": bad}]}).is_empty(), "invalid Emperor save entered runtime")
	attack.restore({})
	check(attack.state == CrownCourtEncounter.State.POSITION and attack.shots.entries.is_empty(), "legacy Emperor save immediately unleashed new hazards")
	# Two Emperors sharing a player cannot layer independent court sequences.
	_fresh()
	var second: Enemy = preload("res://scenes/enemies/enemy.tscn").instantiate()
	second.configure(EnemyCatalog.CAVITY_EMPEROR, game.player, 20, &"hell")
	game.get_node("Enemies").add_child(second)
	second.set_simulation_enabled(false)
	check(second.crown_court_encounter._reserved(), "double Emperors did not reserve the active court sequence")
	second.crown_court_encounter.advance(0.8)
	check(not second.crown_court_encounter.active, "second Emperor ignored a reserved warning")
	second.free()
	# Actual load during a warning, not just in-memory serialization.
	_fresh(CrownCourtEncounter.Attack.PORTAL)
	attack.profile = EnemyCatalog.CAVITY_EMPEROR.crown_court_profile.for_difficulty(boss.difficulty)
	attack.shots.profile = attack.profile.shots
	attack.lances.profile = attack.profile.lance
	attack.advance(0.35)
	var actual_save := attack.save_data()
	game._save_run()
	session.resume_requested = true
	paused = false
	change_scene_to_file("res://scenes/game/game.tscn")
	await process_frame
	await process_frame
	game = current_scene
	boss = game.boss
	attack = boss.crown_court_encounter
	game.get_node("Enemies").set_physics_process(false)
	game.player.set_physics_process(false)
	paused = true
	check(attack.state == CrownCourtEncounter.State.PORTAL_WARN and attack.portal_a == SnapshotValues.read_vector(actual_save.portal_a), "actual continue lost the portal's locked warning")
	BossAttackController.start_boss_phase(boss)
	check(attack.shots.entries.is_empty() and attack.lances.entries.is_empty() and boss.boss_phase_burst_fired, "phase retained court hazards or added generic salvos")
	_fresh(CrownCourtEncounter.Attack.NERVE, 2)
	attack.advance(attack.profile.nerve_warning_seconds + 0.1)
	boss.health = 1
	attack.retinue.used = true # Death cleanup fixture; retinue has a dedicated suite.
	boss.boss_damage_budget = boss.max_health
	boss.take_damage(1000)
	check(boss.dying and attack.shots.entries.is_empty() and attack.lances.entries.is_empty(), "dead Emperor retained damaging owned projectiles")
	session.clear_run()
	if failures.is_empty(): print("PASS crown_court_encounter: directional guard, fixed judgments, portals, full nerve rings, cadence, all tiers, snapshots, real continue, pause and legacy migration")
	finish_checks()
