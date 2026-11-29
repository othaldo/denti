extends "res://tests/boss_stages.gd"
## Exercise the complete trial plan, not just a debug jump into the finisher.

func _run() -> void:
	root.get_node("SceneTransitions").enabled = false
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_caramel_trials.json"
	session.resume_requested = false
	session.selected_story_mode = false
	session.clear_run()
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	paused = true
	var counts: Array[int] = []
	for difficulty in [&"easy", &"normal", &"hard", &"hell"]:
		game.wave.difficulty_id = difficulty
		await _fresh(10)
		var difficulty_boss: Enemy = game.boss
		var difficulty_attack := difficulty_boss.caramel_encounter
		var difficulty_ritual := difficulty_attack.overload
		var count := 0
		for index in difficulty_ritual.profile.trials.size():
			var definition := difficulty_ritual.profile.trials[index]
			if not definition.enabled_for_rank(difficulty_ritual.profile.rank): continue
			difficulty_boss.health = difficulty_boss.max_health * definition.health_fraction
			difficulty_boss.boss_phase = 2 if definition.health_fraction < 0.34 else 1
			difficulty_boss.boss_phase_timer = 0
			difficulty_attack.advance(0.01)
			check(difficulty_ritual.state == CaramelOverload.State.WARNING and difficulty_ritual.trial_index == index and difficulty_ritual.live_pylons().size() == definition.objectives, "wrong trial/order/count on " + str(difficulty))
			difficulty_attack.advance(difficulty_ritual.profile.warning_seconds + 0.01)
			if definition.kind == CaramelTrialData.Kind.COURIERS:
				var at := difficulty_ritual.live_pylons()[0].position
				difficulty_attack.advance(0.05)
				check(difficulty_ritual.live_pylons()[0].position != at, "courier remained a stationary pylon")
			for pylon in difficulty_ritual.live_pylons():
				game.player.global_position = pylon.global_position + Vector2(55, 0)
				pylon.take_damage(10000)
			difficulty_attack.advance(0.01)
			check(difficulty_ritual.state == CaramelOverload.State.RECOVERY and difficulty_ritual.completed_mask & (1 << index), "successful trial did not mark only its checkpoint complete")
			var opening_before := difficulty_ritual.opening_left
			var counterattack := difficulty_boss.take_damage(10)
			check(counterattack > 0 and is_equal_approx(difficulty_ritual.opening_left, opening_before - counterattack), "counterattack did not spend the bounded opening")
			if index < difficulty_ritual.profile.trials.size() - 1:
				# Strong burst damage can reach the next check, but cannot skip it
				# through the reward window or kill the boss across phase floors.
				difficulty_boss.boss_damage_budget = difficulty_boss.max_health
				var burst := difficulty_boss.take_damage(1e9)
				check(burst + counterattack <= difficulty_boss.max_health * difficulty_ritual.profile.opening_damage_fraction + 0.01, "opening exceeded its damage budget")
				check(not difficulty_boss.dying and difficulty_boss.health > 0, "vulnerability burst skipped a later mandatory trial")
			var checkpoint := EnemySnapshot.capture(difficulty_boss)
			var expected := difficulty_ritual.save_data()
			EnemySnapshot.restore(difficulty_boss, checkpoint)
			check(difficulty_ritual.save_data() == expected, "trial progress or per-heart clocks changed on snapshot restore")
			difficulty_attack.advance(difficulty_ritual.profile.recovery_seconds + difficulty_boss.boss_phase_timer + 0.1)
			check(difficulty_boss.boss_damage_budget == 0 and not difficulty_ritual.blocks_damage(), "opening failed to resume targetable normal combat with a reset guard")
			# Manually sampled tests may already have entered the next warning
			# after the forced burst. Keep that checkpoint and inspect it next.
			if difficulty_ritual.busy():
				difficulty_attack.cancel()
			count += 1
		counts.append(count)
		check(difficulty_ritual.used and count == (1 if difficulty in [&"easy", &"normal"] else 2), "difficulty trial plan did not finish exactly once")
	check(counts == [1, 1, 2, 2], "reduced examination plan lost the hard-tier courier challenge")
	# A surviving heart owns its volley: breaking another opens a clean route.
	game.wave.difficulty_id = &"normal"
	await _fresh(10)
	var boss: Enemy = game.boss
	var attack := boss.caramel_encounter
	var ritual := attack.overload
	boss.boss_phase = 2
	boss.health = boss.max_health / 3
	boss.boss_phase_timer = 0
	attack.advance(0.01)
	attack.advance(ritual.profile.warning_seconds + 1.8)
	check(not attack.hearts.entries.is_empty(), "active ritual hearts never attacked")
	var pylon: Enemy = ritual.live_pylons()[0]
	var broken_source := ritual.pressure.source(pylon.boss_objective_slot)
	game.player.global_position = pylon.global_position + Vector2(50, 0)
	pylon.take_damage(10000)
	ritual.pressure.advance(0)
	var other_shots := 0
	for shot in attack.hearts.entries:
		check(shot.source != broken_source, "breaking a heart left its dangerous projectiles behind")
		other_shots += 1
	check(other_shots > 0, "breaking one heart silently removed every other heart's pressure")
	# Real save/reload after one death must preserve stable owner/slot indices.
	game._save_run()
	var expected_pressure := ritual.pressure.save_data()
	session.resume_requested = true
	paused = false
	change_scene_to_file("res://scenes/game/game.tscn")
	await process_frame
	await process_frame
	game = current_scene
	paused = true
	game.get_node("Enemies").set_physics_process(false)
	game.player.set_physics_process(false)
	ritual = game.boss.caramel_encounter.overload
	check(ritual.live_pylons().size() == 3, "reload resurrected a destroyed trial heart")
	for entry in ritual.pressure.entries:
		check(ritual.pressure.pylon_for(entry.slot) != null, "reload changed a surviving heart's source/slot identity")
	check(ritual.pressure.entries.size() == expected_pressure.shots.size(), "reload duplicated/lost independent heart clocks")
	# Missing couriers resolve into an announced attack; no permanent immunity.
	game.wave.difficulty_id = &"hard"
	await _fresh(10)
	boss = game.boss
	attack = boss.caramel_encounter
	ritual = attack.overload
	boss.boss_phase = 1
	boss.health = boss.max_health * 2 / 3
	boss.boss_phase_timer = 0
	attack.advance(0.01)
	attack.advance(ritual.profile.warning_seconds + ritual.duration + 2)
	check(ritual.escaped > 0 and ritual.missed > 0 and not ritual.blocks_damage() and not ritual.used, "courier leakage stalled the campaign or skipped remaining trials")
	# An old saved middle opening finishes safely; its stable definition/index
	# remains loadable even though new fights no longer schedule that lesson.
	await _fresh(10)
	boss = game.boss
	attack = boss.caramel_encounter
	ritual = attack.overload
	boss.boss_phase = 1
	boss.boss_phase_timer = 0
	boss.health = boss.max_health * 0.5
	ritual.restore({"version": 2, "state": CaramelOverload.State.RECOVERY, "trial_index": 1, "completed_mask": 3, "remaining": 1.0})
	check(ritual.trial().objectives == 2 and ritual.opening_left > 0 and not ritual.trial().enabled, "old middle-trial save lost its definition or usable opening")
	attack.advance(1.1)
	check(not ritual.busy() and not ritual.blocks_damage() and not ritual.used, "old opening replayed a removed trial or lost the final examination")
	for bad in [{"pressure": {"shots": "bad"}}, {"pressure": {"shots": [{"position": [1]}]}}, {"completed_mask": "bad"}, {"opening_left": NAN}, {"opening_left": "bad"}]:
		check(not CaramelOverload.valid(bad), "malformed trial-pressure snapshot was accepted")
	session.clear_run()
	if failures.is_empty(): print("PASS caramel_trials: 1/1/2/2 trials, bounded openings and reset guard, independent heart pressure, courier movement/leaks, current and legacy save persistence")
	finish_checks()
