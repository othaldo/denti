extends "res://tests/support/test_runtime.gd"
## The late bosses fill the gaps between their patterns with announced body
## attacks: locked warnings, real damage, a safe sidestep, alternation with
## the signature patterns and an exact save roundtrip.

var game: Node2D

func _initialize() -> void: call_deferred("_run")

func _reset_player(at: Vector2) -> void:
	game.player.global_position = at
	game.player.velocity = Vector2.ZERO
	game.player.stats.health = 10000
	game.player.hurt_time = 0
	game.player.dash_moved = false
	game.player.get_node("Camera2D").force_update_scroll()

func _boss(data: EnemyData) -> Enemy:
	game._create_enemy(data, Vector2(770, 620))
	var boss: Enemy = game.boss
	boss.set_simulation_enabled(false)
	return boss

## Ends the waiting position so the encounter chooses its next action.
func _finish_position(attack: Node2D, boss: Enemy, player_at: Vector2) -> void:
	attack.cancel()
	attack.body_strike.recharge()
	boss.global_position = Vector2(770, 620)
	boss.boss_phase_timer = 0
	_reset_player(player_at)
	attack.remaining = 0.0001
	attack.advance(0.001)

func _run() -> void:
	root.get_node("SceneTransitions").enabled = false
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://boss_body_strike_test.json"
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
	game.player.stats.max_health = 10000
	game.player.stats.shield_charges = 0
	game.player.stats.dodge_chance = 0
	game.player.stats.armor = 0
	game.get_node("Enemies").set_physics_process(false)
	paused = true
	_king()
	var difficulty: StringName = game.wave.difficulty_id
	game.wave.difficulty_id = &"hell"
	var hell_king := _boss(EnemyCatalog.CAVITY_KING)
	hell_king.acid_king_encounter.pressure.used = true
	_check_fist_wave(hell_king, Vector2(1050, 650))
	hell_king.free()
	game.wave.difficulty_id = difficulty
	_emperor()
	session.clear_run()
	finish_checks()

func _king() -> void:
	var boss := _boss(EnemyCatalog.CAVITY_KING)
	var attack := boss.acid_king_encounter
	attack.pressure.used = true
	var strike := attack.body_strike
	check(strike != null, "King has no body strike between patterns")
	var near := Vector2(1050, 650)
	boss.global_position = Vector2(770, 620)
	_reset_player(near)
	attack.advance(0.08)
	var waypoint := attack.roam_goal
	var first_position := boss.global_position
	check(waypoint.is_finite() and attack._visible_bounds().has_point(waypoint) and waypoint.distance_to(near) <= attack.profile.preferred_distance + 0.01, "King did not choose a visible waypoint near Denti")
	EnemySnapshot.restore(boss, EnemySnapshot.capture(boss))
	attack.advance(0.08)
	check(attack.roam_goal == waypoint and boss.global_position.distance_to(waypoint) < first_position.distance_to(waypoint), "King lost the waypoint on reload or stopped following it")
	_reset_player(waypoint + Vector2(380, 0))
	attack.advance(0.02)
	check(attack.roam_goal != waypoint, "King kept following a waypoint after Denti left it behind")
	_finish_position(attack, boss, near)
	check(strike.busy() and strike.shape().kind == BossBodyStrikeData.Kind.LUNGE and not attack.active, "King did not start a shove when Denti was close")
	check(strike.chain_total == 4 and strike.finisher_start == 2, "King did not queue two charges and two punches in the opening phase")
	var end := strike.end
	var start := boss.global_position
	game.player.global_position += Vector2(0, 160)
	strike.advance(strike.shape().warning_seconds - 0.001)
	check(boss.global_position == start and strike.end == end and game.player.stats.health == 10000, "shove moved early, retargeted or hit during its warning")
	# Save mid-warning; the restored warning keeps its locked lane and timing.
	var saved := EnemySnapshot.capture(boss)
	check(not RunSaveData.normalize({"wave": 15, "player": {}, "enemies": [saved]}).is_empty(), "valid body-strike save was rejected")
	var before := strike.save_data()
	EnemySnapshot.restore(boss, saved)
	check(strike.save_data() == before, "body-strike roundtrip changed the warning")
	var old_save := saved.duplicate(true)
	old_save.acid_king.spit_projectiles = [
		{"position": [800, 620], "velocity": [0, 370], "life": 0.5, "damage": 12, "source": "king_shove_splash"},
		{"position": [800, 620], "velocity": [370, 0], "life": 0.5, "damage": 12, "source": "king_spit"},
	]
	EnemySnapshot.restore(boss, old_save)
	var restored_spit := attack.spit.save_data()
	check(restored_spit.size() == 1 and restored_spit[0].source == "king_spit", "loading a save kept removed shove drops or lost ordinary spit")
	var bad := saved.duplicate(true)
	bad.acid_king.body_strike = {"version": 1, "choice": "lunge"}
	check(RunSaveData.normalize({"wave": 15, "player": {}, "enemies": [bad]}).is_empty(), "invalid body-strike save entered runtime")
	# Stationary Denti on the warned lane is hit.
	_finish_position(attack, boss, near)
	attack.advance(strike.shape().warning_seconds + strike.shape().strike_seconds + 0.01)
	check(game.player.stats.health < 10000 and strike.hit, "shove missed stationary Denti")
	check(boss.global_position.distance_to(near) < boss.data.radius + 120, "shove did not carry the King into Denti")
	check(attack.spit.entries.is_empty(), "ordinary shove still fired side shots")
	# A sidestep out of the warned lane is safe.
	_finish_position(attack, boss, near)
	var side := strike.direction.orthogonal() * (strike.hit_radius() + HazardGeometry.PLAYER_RADIUS + 30)
	game.player.global_position += side
	var timing := strike.shape()
	attack.advance(strike.warning + timing.strike_seconds - strike.elapsed + 0.01)
	check(game.player.stats.health == 10000 and strike.chain_index == 0, "sidestep out of the shove lane was hit")
	# Outrunning the follow-up ends the chain but still leaves the full break.
	var shove_count := strike.strikes
	_reset_player(Vector2(1540, 1100))
	attack.advance(timing.chain_recovery_seconds)
	check(strike.busy() and strike.chain_total == 1 and strike.strikes == shove_count, "out-of-range follow-up skipped the final break or started another shove")
	attack.advance(strike.duration() - strike.elapsed - 0.01)
	check(strike.busy() and not attack.active, "a broken chain started the next pattern early")
	attack.advance(0.011)
	check(not strike.busy(), "a broken chain failed to recover")
	_reset_player(near)
	# The next action after a strike is the signature pattern, not another strike.
	attack.remaining = 0.0001
	attack.advance(0.001)
	check(attack.active and not strike.busy(), "King chained body strikes instead of returning to his patterns")
	# Later phases chain re-aimed shoves with a shorter warning.
	boss.boss_phase = 2
	_finish_position(attack, boss, near)
	check(strike.chain_total == 4 and strike.finisher_start == 2, "late King phase did not queue the full combo")
	var first_followup := strike.warning + timing.strike_seconds + timing.chain_recovery_seconds
	attack.advance(first_followup - strike.elapsed - 0.001)
	check(strike.chain_index == 0, "follow-up warning began before the short recovery ended")
	attack.advance(0.002)
	check(strike.busy() and strike.chain_index == 1 and is_equal_approx(strike.warning, timing.followup_warning_seconds), "chained shove missed its short recovery or cut its warning")
	var chained := EnemySnapshot.capture(boss)
	var chain_state := strike.save_data()
	EnemySnapshot.restore(boss, chained)
	check(strike.save_data() == chain_state, "chained shove changed across a save roundtrip")
	var legacy := chained.duplicate(true)
	legacy.acid_king.body_strike.erase("finisher_start")
	legacy.acid_king.body_strike.chain_total = 3
	legacy.acid_king.body_strike.chain_index = 2
	EnemySnapshot.restore(boss, legacy)
	check(strike.shape().kind == BossBodyStrikeData.Kind.LUNGE and strike.chain_index == 2, "a legacy save replaced its third shove with a punch")
	EnemySnapshot.restore(boss, chained)
	attack.advance(strike.duration() - strike.elapsed + 0.001)
	check(strike.chain_index == 2 and strike.shape().kind == BossBodyStrikeData.Kind.SLAM, "second shove did not lead into the first punch")
	var fist := strike.shape()
	var warned_spot := strike.end
	var resting_boss := boss.global_position
	_reset_player(warned_spot + Vector2(0, 120))
	attack.advance(strike.warning - strike.elapsed - 0.01)
	check(strike.end == warned_spot and game.player.stats.health == 10000 and boss.global_position == resting_boss, "first punch tracked, moved the boss or hit during its windup")
	var fist_warning := strike.save_data()
	EnemySnapshot.restore(boss, EnemySnapshot.capture(boss))
	check(strike.save_data() == fist_warning and strike.end == warned_spot, "a saved punch moved its locked target")
	attack.advance(0.03)
	check(game.player.stats.health == 10000 and not strike.hit, "first punch hit outside the warned area")
	attack.advance(strike.duration() - strike.elapsed + 0.001)
	check(strike.chain_index == 3 and strike.shape() == fist and strike.end.is_equal_approx(game.player.global_position), "second punch failed to re-aim after the first")
	attack.advance(strike.warning - strike.elapsed + 0.02)
	check(strike.hit and game.player.stats.health < 10000 and boss.global_position == resting_boss, "second punch missed stationary Denti or moved the boss")
	var hit_health: float = game.player.stats.health
	EnemySnapshot.restore(boss, EnemySnapshot.capture(boss))
	game.player.hurt_time = 0
	attack.advance(0.03)
	check(game.player.stats.health == hit_health, "loading a landed punch dealt its damage twice")
	attack.advance(strike.warning + fist.strike_seconds - strike.elapsed + fist.recovery_seconds * 0.5)
	var resting := strike.save_data()
	var rest_position := boss.global_position
	EnemySnapshot.restore(boss, EnemySnapshot.capture(boss))
	attack.advance(strike.duration() - strike.elapsed - 0.01)
	check(resting.chain_index == 3 and resting.elapsed > strike.warning + fist.strike_seconds and strike.busy() and not attack.active and boss.global_position == rest_position, "last punch did not keep its stationary break across save and resume")
	attack.advance(0.011)
	check(not strike.busy() and attack.active, "the next signature warning did not start as the shove recovery ended")
	boss.boss_phase = 0
	attack.cancel()
	strike.recharge()
	_reset_player(near)
	boss.global_position = Vector2(770, 620)
	attack.state = AcidKingEncounter.State.RECOVERY
	attack.remaining = 0.05
	attack.advance(0.05)
	check(strike.busy(), "signature recovery still queued an additional positioning wait before the shove")
	attack.cancel()
	strike.recharge()
	var bounds := attack._visible_bounds()
	boss.global_position = Vector2(near.x, bounds.end.y)
	attack._try_next_attack(0)
	check(strike.busy(), "a King on the visible movement boundary got stuck waiting to attack")
	# Out of reach, the King keeps his previous pattern rules.
	attack.cancel()
	strike.recharge()
	_finish_position(attack, boss, Vector2(770 + strike.options[0].trigger_distance + 40, 620))
	check(not strike.busy(), "King started a shove from beyond its trigger distance")
	_check_fist_wave(boss, near)
	boss.free()

func _check_fist_wave(boss: Enemy, near: Vector2) -> void:
	var attack := boss.acid_king_encounter
	var strike := attack.body_strike
	var profile := attack.profile
	_finish_position(attack, boss, near)
	for index in 2: attack.advance(strike.duration() - strike.elapsed)
	check(strike.shape().kind == BossBodyStrikeData.Kind.SLAM and attack.fist_wave.is_empty(), "the first fist unexpectedly planned a wave")
	_reset_player(boss.global_position + Vector2(120, 26))
	game.player.velocity = Vector2.DOWN * 348.0
	var at: Vector2 = game.player.global_position
	attack.advance(strike.duration() - strike.elapsed)
	var fist := strike.shape()
	var expected := at + Vector2.DOWN * minf(348.0 * fist.slam_followup_lead_seconds, fist.slam_followup_lead_distance)
	check(strike.end.is_equal_approx(expected) and not attack.fist_wave.is_empty() and attack.fist_wave.from == strike.end, "second fist did not lead running Denti or attach its wave to the impact")
	var wave: Dictionary = attack.fist_wave.duplicate()
	var middle: Vector2 = wave.from.lerp(wave.to, 0.57)
	var armed := EnemySnapshot.capture(boss)
	check(not RunSaveData.normalize({"wave": 15, "player": {}, "enemies": [armed]}).is_empty(), "valid fist wave was rejected by the run save")
	EnemySnapshot.restore(boss, armed)
	check(attack.fist_wave == wave, "restoring the last fist changed the pending wave's position or timing")
	_reset_player(middle)
	attack.advance(strike.warning - strike.elapsed + profile.fist_wave_warning_seconds - 0.01)
	check(game.player.stats.health == 10000 and attack.fist_wave.to == wave.to, "acid wave hit during its warning or moved with Denti")
	attack.advance(0.03)
	check(game.player.stats.health < 10000 and attack.fist_wave.hit, "acid wave missed Denti on the far half of the strip")
	var health_after_wave: float = game.player.stats.health
	EnemySnapshot.restore(boss, EnemySnapshot.capture(boss))
	game.player.hurt_time = 0
	attack.advance(profile.fist_wave_active_seconds)
	check(game.player.stats.health == health_after_wave and attack.fist_wave.is_empty(), "loaded acid wave damaged twice or failed to expire")
	EnemySnapshot.restore(boss, armed)
	_reset_player(middle)
	attack.advance(strike.warning - strike.elapsed)
	var outside := Vector2(wave.from).direction_to(wave.to).orthogonal()
	var step := 1.0 / 60.0
	for tick in ceili((profile.fist_wave_warning_seconds + profile.fist_wave_active_seconds) / step) + 1:
		game.player.global_position += outside * 290.0 * 0.72 * step
		attack.advance(step)
	check(game.player.stats.health == 10000, "Denti at 72% speed could not sidestep the warned acid strip")
	var legacy := armed.duplicate(true)
	legacy.acid_king.erase("fist_wave")
	EnemySnapshot.restore(boss, legacy)
	check(attack.fist_wave.is_empty(), "older runs gained an unannounced acid wave")

func _emperor() -> void:
	game.wave.current_wave = 20
	var boss := _boss(EnemyCatalog.CAVITY_EMPEROR)
	var attack := boss.crown_court_encounter
	if attack.retinue != null: attack.retinue.used = true
	var strike := attack.body_strike
	check(strike != null, "Emperor has no body strike between patterns")
	var previous_recovery := INF
	var authored := EnemyCatalog.CAVITY_EMPEROR.crown_court_profile.body_strikes
	for difficulty: DifficultyData in DifficultyCatalog.ALL:
		var options := EnemyCatalog.CAVITY_EMPEROR.crown_court_profile.for_difficulty(difficulty).body_strikes
		check(options[0].recovery_seconds < previous_recovery and is_equal_approx(options[0].recovery_seconds, options[1].finisher.recovery_seconds), "Emperor's combo pause did not scale across tiers")
		check(options[0] != authored[0] and options[1].finisher != authored[0] and options[0].warning_seconds == authored[0].warning_seconds and options[0].followup_warning_seconds == authored[0].followup_warning_seconds and options[1].warning_seconds == authored[1].warning_seconds, "difficulty shortened a weapon warning or mutated its resource")
		previous_recovery = options[0].recovery_seconds
	_reset_player(Vector2(1050, 650))
	boss.global_position = Vector2(455, 650)
	for tick in 240:
		attack.advance(1.0 / 60.0)
		if strike.busy() or attack.cycle > 0: break
	check(strike.busy() and strike.shape().kind == BossBodyStrikeData.Kind.SWEEP and attack.cycle == 0, "a distant wave spawn skipped the sceptre opener")
	_finish_position(attack, boss, Vector2(950, 620))
	check(strike.busy() and strike.shape().kind == BossBodyStrikeData.Kind.SWEEP and strike.chain_total == 2, "Emperor did not start two sceptre swings at close range")
	strike.advance(strike.shape().warning_seconds - 0.001)
	check(game.player.stats.health == 10000, "sceptre hit during its warning")
	strike.advance(strike.shape().strike_seconds)
	check(game.player.stats.health < 10000 and strike.hit, "sceptre missed stationary Denti")
	# Stepping behind the swing during the warning is safe.
	strike.cancel()
	strike.recharge()
	_finish_position(attack, boss, Vector2(950, 620))
	game.player.global_position = Vector2(770, 620) - strike.direction * 150
	var first_direction := strike.direction
	attack.advance(strike.duration() - strike.elapsed + 0.001)
	check(game.player.stats.health == 10000, "sceptre reached behind the Emperor")
	check(strike.chain_index == 1 and strike.direction.dot(first_direction) < -0.99, "second sceptre swing did not aim anew")
	strike.recharge()
	_finish_position(attack, boss, Vector2(1170, 620))
	check(strike.busy() and strike.shape().kind == BossBodyStrikeData.Kind.LUNGE and strike.finisher_start == 1 and strike.chain_total == 3, "Emperor did not queue a lance and two swings at medium range")
	attack.advance(strike.shape().warning_seconds + strike.shape().strike_seconds + 0.01)
	check(game.player.stats.health < 10000 and strike.hit, "lance lunge missed stationary Denti")
	_reset_player(boss.global_position + Vector2(160, 30))
	attack.advance(strike.duration() - strike.elapsed + 0.001)
	check(strike.chain_index == 1 and strike.shape().kind == BossBodyStrikeData.Kind.SWEEP, "lance did not lead into the sceptre")
	var saved := EnemySnapshot.capture(boss)
	var weapon_state := strike.save_data()
	EnemySnapshot.restore(boss, saved)
	check(strike.save_data() == weapon_state and strike.shape().kind == BossBodyStrikeData.Kind.SWEEP, "resuming after the lance changed the locked sceptre warning")
	attack.advance(strike.duration() - strike.elapsed + 0.001)
	check(strike.chain_index == 2 and strike.shape().kind == BossBodyStrikeData.Kind.SWEEP, "lance combo omitted the second swing")
	var last := strike.shape()
	attack.advance(strike.warning + last.strike_seconds - strike.elapsed + last.recovery_seconds - 0.01)
	check(strike.busy() and not attack.active, "the next court pattern began during the combo's recovery")
	attack.advance(0.011)
	check(not strike.busy() and attack.active, "the Emperor added a positioning wait after the combo's recovery")
	attack.cancel()
	strike.recharge()
	_reset_player(Vector2(65, 65))
	boss.global_position = game.player.global_position + Vector2.ONE.normalized() * 400.0
	attack.remaining = 0.0
	attack.advance(0.001)
	game.player.global_position = Vector2(52, 57)
	attack.advance(strike.duration() - strike.elapsed + 0.001)
	check(strike.busy() and strike.chain_total == 1 and strike.shape().kind == BossBodyStrikeData.Kind.LUNGE, "the Emperor followed a lance with a sweep into a body-sealed corner")
	_finish_position(attack, boss, Vector2(770 + strike.options[1].trigger_distance + 60, 620))
	check(not strike.busy(), "Emperor struck from beyond his reach")
	boss.free()
