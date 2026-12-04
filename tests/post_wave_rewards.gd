extends "res://tests/support/test_runtime.gd"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check_run_phases()
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_post_wave_rewards_run.json"
	session.clear_run()
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	game.wave.spawn_cooldown = 100.0
	game._on_loot_collected(&"xp", 25)
	game._on_loot_collected(&"chest", 4, &"metal_crown")
	if paused or game.choice_panel.visible or game.rewards.pending_levels != 3 or game.level != 4 or game.xp != 1 or game.rewards.pending_chests.size() != 1:
		_fail("combat XP or chest pickup interrupted play instead of queuing rewards")
		return
	game._spawn_loot(game.player.global_position + Vector2(500.0, 0.0), &"xp", 5)
	game._spawn_loot(game.player.global_position + Vector2(580.0, 0.0), &"coin", 2)
	game._spawn_loot(game.player.global_position + Vector2(660.0, 0.0), &"chest", 5, &"fluoride_gel")
	game.rewards.mark_chest_spawned()
	game._save_run()
	session.resume_requested = true
	change_scene_to_file("res://scenes/game/game.tscn")
	await process_frame
	await process_frame
	game = current_scene
	if paused or game.rewards.pending_levels != 3 or game.rewards.pending_chests.size() != 1 or not game.rewards.chest_spawned or game.get_node("Loot").get_child_count() != 3:
		_fail("continue lost pending combat rewards or the chest on the ground")
		return
	game.wave._process(game.wave.remaining)
	if not game.collecting_wave_loot or game.choice_panel.visible or game.rewards.step != PostWaveRewards.Step.COLLECTING:
		_fail("reward choices opened before the loot sweep")
		return
	for frame in 180:
		if game.choice_panel.visible:
			break
		await physics_frame
	if not paused or game.get_node("Loot").get_child_count() != 0 or game.coins != 2 or game.xp != 6 or game.rewards.pending_chests.size() != 2 or game.rewards.step != PostWaveRewards.Step.LEVELS or game.choice_panel.mode != &"upgrade":
		_fail("loot sweep did not finish before level-up and chest choices")
		return
	for index in 3:
		if game.rewards.choice_progress() != Vector2i(index + 1, 5):
			_fail("reward progress lost choices collected during the loot sweep")
			return
		if game.choice_panel.stage.progress_label.text != "%d / 5" % (index + 1) or not game.choice_panel.stage.progress_label.is_visible_in_tree():
			_fail("the displayed reward counter does not match the saved queue")
			return
		if game.choice_panel.mode != &"upgrade" or game.rewards.pending_levels != 3 - index or game.shop_panel.visible:
			_fail("pending level-ups were skipped or shop opened early")
			return
		choose_panel(game.choice_panel, 0)
	if game.rewards.step != PostWaveRewards.Step.CHESTS or game.choice_panel.mode != &"chest" or game.choice_panel.chest_item.id != &"metal_crown":
		_fail("chest choices did not follow all level-ups")
		return
	var armor_before: float = game.player.stats.armor
	if game.rewards.choice_progress() != Vector2i(4, 5):
		_fail("capsules restarted the overall reward progress")
		return
	if game.choice_panel.stage.progress_label.text != "4 / 5":
		_fail("the item capsule counter restarted after level choices")
		return
	choose_panel(game.choice_panel, 0)
	if game.items.count(&"metal_crown") != 1 or game.player.stats.armor != armor_before + 3.0 or game.choice_panel.chest_item.id != &"fluoride_gel" or game.rewards.pending_chests.size() != 1:
		_fail("KEEP did not grant the item or advance to the next chest")
		return
	game._save_run()
	session.resume_requested = true
	paused = false
	change_scene_to_file("res://scenes/game/game.tscn")
	await process_frame
	await process_frame
	game = current_scene
	if game.rewards.choice_progress() != Vector2i(5, 5):
		_fail("continue reset completed reward choices")
		return
	if game.choice_panel.stage.progress_label.text != "5 / 5":
		_fail("continue restored the queue but lost the visible reward counter")
		return
	if not paused or game.rewards.step != PostWaveRewards.Step.CHESTS or game.choice_panel.mode != &"chest" or game.choice_panel.chest_item.id != &"fluoride_gel" or game.items.count(&"metal_crown") != 1:
		_fail("continue lost the pending chest decision")
		return
	if game.music.current_cue != &"intermission" or game.music.outgoing.playing:
		_fail("continue did not restore quiet intermission music")
		return
	choose_panel(game.choice_panel, 1)
	if not paused or not game.shop_panel.visible or game.coins != 7 or game.items.count(&"fluoride_gel") != 0 or game.telemetry.chests_found != 2 or game.telemetry.chests_kept != 1 or game.telemetry.chests_scrapped != 1:
		_fail("SCRAP did not grant coins and finish the reward queue before shop")
		return
	if ChestRewards.drop_chance(1000.0) > ChestRewards.BASE_DROP_CHANCE * (1.0 + ChestRewards.LUCK_BONUS_CAP) or ChestRewards.drop_chance(100.0) <= ChestRewards.drop_chance(0.0):
		_fail("luck did not affect chest chance within its cap")
		return
	session.clear_run()
	paused = false
	print("Denti post-wave rewards test passed")
	finish(0)


func _fail(message: String) -> void:
	paused = false
	root.get_node("GameSession").clear_run()
	push_error(message)
	finish(1)


func _check_run_phases() -> void:
	var flow := RunFlow.new()
	for phase: RunFlow.Phase in RunFlow.Phase.values():
		flow.enter(phase)
		assert(flow.is_combat() == (phase in [RunFlow.Phase.COMBAT, RunFlow.Phase.BOSS_OVERTIME]))
		assert(flow.requires_pause() == (phase in [RunFlow.Phase.STARTER, RunFlow.Phase.REWARDS, RunFlow.Phase.SHOP, RunFlow.Phase.STORY, RunFlow.Phase.ENDED, RunFlow.Phase.HUB]))
	flow.set_phase_flag(RunFlow.Phase.SHOP, true)
	flow.set_phase_flag(RunFlow.Phase.COLLECTING, true)
	assert(flow.phase == RunFlow.Phase.COLLECTING)
	flow.set_phase_flag(RunFlow.Phase.SHOP, false)
	assert(flow.phase == RunFlow.Phase.COLLECTING)
	flow.set_phase_flag(RunFlow.Phase.COLLECTING, false)
	assert(flow.phase == RunFlow.Phase.COMBAT)
