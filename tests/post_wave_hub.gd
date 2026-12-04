extends "res://tests/support/test_runtime.gd"

## Post-wave hub (docs/POST_WAVE_HUB_IMPLEMENTATION.md): optional level/capsule
## points, one-step "next wave", return paths without rebooking, save/resume.

var session: Node
var game: Node2D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	session = root.get_node("GameSession")
	session.save_path = "user://test_post_wave_hub.json"
	session.report_dir = "user://test_post_wave_hub_reports"
	session.clear_run()
	_queue_rules()
	_wave_report()
	await _hub_flow()
	paused = false
	session.clear_run()
	print("PASS post-wave hub queue, return paths, carry-over and resume" if failures.is_empty() else "FAIL post-wave hub")
	finish_checks()


func _queue_rules() -> void:
	var rewards := PostWaveRewards.new()
	rewards.hub_enabled = true
	rewards.begin_wave(10)
	rewards.earn_level()
	rewards.earn_level()
	rewards.weapon_upgrades.points = 3
	rewards.begin_collection()
	rewards.finish_collection(false)
	check(rewards.step == PostWaveRewards.Step.HUB, "hub run still queued level/capsule screens: %s" % rewards.step)
	check(rewards.choice_progress().y <= 1, "optional points counted as mandatory choices")
	check(rewards.present_hub(25), "first hub visit did not record gains")
	check(rewards.hub_coins_gained == 15 and rewards.hub_new_levels == 2 and rewards.hub_new_points == 3, "hub gains wrong: %d/%d/%d" % [rewards.hub_coins_gained, rewards.hub_new_levels, rewards.hub_new_points])
	check(not rewards.present_hub(40) and rewards.hub_coins_gained == 15, "returning to the hub recounted gains")
	var copy := PostWaveRewards.new()
	copy.restore(rewards.save_data())
	check(copy.step == PostWaveRewards.Step.HUB and copy.hub_enabled and copy.hub_presented and copy.pending_levels == 2 and copy.hub_coins_gained == 15, "hub state lost on save/restore")
	rewards.leave_hub()
	check(rewards.pending_levels == 0 and rewards.carry_levels == 2, "open level points were not carried")
	rewards.begin_wave(40)
	check(rewards.pending_levels == 2 and rewards.weapon_upgrades.points == 3 and not rewards.hub_presented and not rewards.shop_opened, "next wave lost open points or reused hub state")
	rewards.earn_level()
	rewards.begin_collection()
	rewards.finish_collection(false)
	rewards.present_hub(40)
	check(rewards.pending_levels == 3 and rewards.hub_new_levels == 1 and rewards.hub_new_points == 0, "carried points mixed with new ones")
	# Victory still ends the run before any hub.
	rewards.leave_hub()
	rewards.begin_wave(0)
	rewards.begin_collection()
	rewards.finish_collection(true)
	check(rewards.step == PostWaveRewards.Step.END, "final wave skipped the victory screen")
	# Without the hub flag the old mandatory queue stays.
	var legacy := PostWaveRewards.new()
	legacy.begin_wave()
	legacy.earn_level()
	legacy.weapon_upgrades.points = 1
	legacy.begin_collection()
	legacy.finish_collection(false)
	check(legacy.step == PostWaveRewards.Step.LEVELS, "legacy queue lost its level step")
	var old_save := legacy.save_data()
	old_save.erase("hub_enabled")
	old_save["step"] = PostWaveRewards.Step.HUB
	var restored := PostWaveRewards.new()
	restored.restore(old_save)
	check(restored.step != PostWaveRewards.Step.HUB, "a non-hub save restored into the hub")


func _wave_report() -> void:
	var telemetry := RunTelemetry.new()
	telemetry.begin_wave(3)
	check(PostWaveHub.wave_report(telemetry, false) == {"kills": 0, "taken": 0}, "empty wave invented a weapon or boss value")
	telemetry.record_kill(false)
	telemetry.record_kill(false)
	telemetry.record_damage(60.0, &"turbo_drill")
	telemetry.record_damage(30.0, &"magic_toothbrush")
	telemetry.record_damage(10.0, &"", &"bleed")
	telemetry.record_taken(12.4)
	telemetry.wave_boss_ttk = 41.6
	var report := PostWaveHub.wave_report(telemetry, false)
	check(report.kills == 2 and report.taken == 12 and report.top_weapon == WeaponCatalog.by_id(&"turbo_drill").display_name and is_equal_approx(report.top_share, 0.6) and not report.has("boss_seconds"), "wave report values wrong: %s" % report)
	check(PostWaveHub.wave_report(telemetry, true).get("boss_seconds", 0.0) == 41.6, "boss wave lost its boss time")
	check(" · ".join(PostWaveHub.report_parts(report)) == "2 besiegt · 12 Schaden erlitten · %s 60 %%" % report.top_weapon, "report text wrong")
	# Tubes: every source of this wave, shares add up to the whole wave damage.
	var shares: Array = report.damage_parts.map(func(part: Dictionary) -> float: return part.share)
	check(report.damage_parts.size() == 3 and report.damage_parts[2].name == "Effekte" and is_equal_approx(shares.reduce(func(a: float, b: float) -> float: return a + b, 0.0), 1.0), "damage parts wrong: %s" % [report.damage_parts])
	# Health paid for the Brausebatterie is not an enemy hit: the wave stays clean.
	var paid := PostWaveHub.summary_report({"wave": 3, "damage_taken": 90.0, "healing": 40.0, "hits_by_source": {"self_cost": [9, 90.0]}}, false)
	check(paid.enemy_taken == 0 and paid.self_paid == 90 and paid.healed == 40 and PostWaveHub.stamp_kind(3, paid.enemy_taken) == &"clean", "self-paid health spoiled the wave: %s" % paid)
	check(PostWaveHub.stamp_kind(5, 30.0) == &"boss" and PostWaveHub.stamp_kind(3, 0.0) == &"clean" and PostWaveHub.stamp_kind(3, 1.0) == &"normal", "stamp kinds wrong")
	for taken in [0.0, 30.0]:
		check(PostWaveHub.stamp_kind(15, taken) == &"boss" and PostWaveHub.stamp_kind(20, taken) == &"final", "boss stamp lost its milestone")
		check(PostWaveHub.stamp_kind(21, taken) == &"endless" and PostWaveHub.stamp_kind(30, taken) == &"endless", "endless stamp lost precedence")
	# A new wave starts a fresh report; run totals never leak in.
	telemetry.begin_wave(4)
	check(PostWaveHub.wave_report(telemetry, true) == {"kills": 0, "taken": 0} and telemetry.kills == 2, "previous wave leaked into the report")


func _partial_talent_commit(upgrades: Array[UpgradeData]) -> void:
	var stats := new_stats()
	stats.begin_class(ClassCatalog.DEFAULT)
	var talents := TalentProgression.new()
	talents.enabled = true
	talents.prepare(3, 2, 0.0)
	var tiers: Array[int] = talents.tiers.duplicate()
	var picked := false
	for node in stats.class_data.talent_tree.nodes:
		if node.cost != 1 or node.free_attribute: continue
		if talents.plan_talent(node.id, stats, upgrades, 3):
			picked = true
			break
	check(picked, "no single-point talent available for the partial commit check")
	check(not talents.commit(stats, upgrades, 3), "full commit accepted a partial draft")
	check(talents.commit(stats, upgrades, 3, true), "partial commit rejected")
	check(talents.spent == 1 and talents.actions.is_empty() and talents.tiers == tiers.slice(1), "partial commit lost or rerolled remaining grades")
	stats.free()


func _check_boss_preview() -> void:
	var original: int = game.wave.current_wave
	var boss := WaveController.MINI_BOSS_INTERVAL
	var page: BonusBooklet.StampPage = game.hub.booklet.stamp_page
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	for wave_number: int in [boss - 1, boss]:
		game.wave.current_wave = wave_number
		var model: Dictionary = game._hub_model()
		model.history = [{"wave": wave_number, "kind": PostWaveHub.stamp_kind(wave_number, 1.0)}]
		game.hub.present(model)
		click.position = page._center(boss - page.first)
		page._gui_input(click)
		check(game.hub.selected_wave == wave_number, "boss preview changed report")
		if wave_number < boss:
			check(boss in page.boss_preview and not page.entries.has(boss), "future boss already stamped or missing")
		else:
			check(boss not in page.boss_preview and page.entries.get(boss) == &"boss", "earned boss stamp missing")
	game.wave.current_wave = original
	game.hub.hide()


func _hub_flow() -> void:
	session.resume_requested = false
	session.selected_story_mode = false
	session.pending_start_class_id = ClassCatalog.DEFAULT.id
	session.pending_start_weapon_id = &"turbo_drill"
	session.pending_talent_run = true
	session.pending_post_wave_hub = true
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	check(game.rewards.hub_enabled and game.talents.enabled and game.wave.active and not session.pending_post_wave_hub, "menu run did not enable the hub")
	_check_boss_preview()
	_partial_talent_commit(game.UPGRADES)
	var coins_before: int = game.coins
	game._award_xp(game.xp_goal)
	game._award_xp(game.xp_goal)
	check(game.rewards.pending_levels == 2 and game.wave.active and not paused and not game.hub.visible, "level-up interrupted combat")
	game._spawn_loot(game.player.global_position + Vector2(40, 0), &"coin", 7)
	game.rewards.weapon_upgrades.points += WeaponUpgrades.POINTS_PER_CAPSULE
	game.wave.active = false
	game.wave.set_process(false)
	game._begin_loot_collection()
	for frame in 180:
		await process_frame
		if game.hub.visible: break
	check(game.hub.visible and paused and game.rewards.step == PostWaveRewards.Step.HUB, "hub did not follow loot collection")
	check(not game.talent_panel.visible and not game.weapon_enchantment_panel.visible and not game.shop_panel.visible and not game.choice_panel.visible, "a mandatory menu opened instead of the hub")
	var coins: int = game.coins
	check(game.rewards.hub_coins_gained == coins - coins_before and game.rewards.hub_coins_gained >= 7, "hub coin gain does not match the collected loot")
	var gained: int = game.rewards.hub_coins_gained
	var points_now: int = game.rewards.weapon_upgrades.points
	check(game.hub.gains_text().contains("+2 Talentpunkte") and game.hub.talent_button.visible and game.hub.entry_text(game.hub.talent_button) == "Talente verteilen · 2", "hub level points not shown as new/available")
	check(game.hub.enchant_button.visible and game.hub.entry_text(game.hub.enchant_button) == "Verzaubern · %d" % points_now and game.rewards.hub_new_points >= WeaponUpgrades.POINTS_PER_CAPSULE and game.hub.gains_text().contains("Verzauberungspunkt"), "hub capsule points wrong")
	check(game.hub.entry_text(game.hub.shop_button) == "Einkaufen · %d" % coins and game.hub.next_button.text == "Welle 2 starten", "hub actions do not name verb and amount")
	check(game.hub.counting() or game.hub.shown_coins == gained, "count-up did not start")
	var model: Dictionary = game._hub_model()
	check(model.get("kills", -1) == game.telemetry.wave_kills and model.get("taken", -1) == roundi(game.telemetry.wave_taken) and game.hub.report_text() == " · ".join(PostWaveHub.report_parts(model)), "wave report does not show this wave's counters")
	check(game.hub.report_text().contains("%d besiegt" % game.telemetry.wave_kills) and not game.hub.report_text().contains("Boss"), "wave report wrong for a normal wave")
	# The count-up must advance while the tree is paused (the hub pauses the run).
	game.hub.present(model, true)
	check(paused and game.hub.counting() and game.hub.shown_coins == 0, "count-up did not restart from zero")
	for frame in 30: await process_frame
	check(game.hub.shown_coins > 0 and game.hub.coin_label.text == "+%d" % game.hub.shown_coins, "count-up does not run in the paused tree")
	check(game.hub.root.get_child_count() > 2, "no coins flew into the counter")
	for frame in 90: await process_frame
	check(not game.hub.counting() and game.hub.shown_coins == gained, "count-up did not finish at the wave gain")
	session.reduced_ui_motion = true
	game.hub.present(model, true)
	check(not game.hub.counting() and game.hub.shown_coins == gained, "reduced motion still counted up")
	session.reduced_ui_motion = false
	# Every entry stays reachable for a look, even without points to spend.
	var empty := model.duplicate()
	empty.points = 0
	empty.points_new = 0
	game.hub.present(empty)
	check(game.hub.enchant_button.visible and game.hub.entry_text(game.hub.enchant_button) == "Verzaubern" and not game.hub.gains_text().contains("Verzauberung"), "enchant entry hidden without points")
	check(game.hub.root.get_child_count() == 2 and game.hub.panel.modulate.a == 1.0, "returning replayed the celebration")
	game.hub.present(model)

	# Talent tree: commit one point, keep the rest.
	game._on_hub_talents()
	check(game.talent_panel.visible and game.talent_panel.hub_mode and not game.hub.visible and game.talents.tiers.size() == 2, "talent tree did not open from the hub")
	check(not game.talent_panel.done_button.disabled and game.talent_panel.done_button.text == "Fertig", "hub talent tree still forces all points")
	game.talent_panel._buy_selected()
	var planned: int = game.talents.used(game.player.stats.class_data.talent_tree)
	check(planned >= 1, "no talent could be planned")
	game._on_talents_completed()
	check(game.hub.visible and not game.talent_panel.visible and game.rewards.pending_levels == 2 - planned and game.talents.tiers.size() == 2 - planned, "partial talent commit did not return with open points")
	check(game.coins == coins and not game.hub.counting() and game.hub.shown_coins == gained, "returning to the hub rebooked or recounted coins")
	game._on_hub_talents()
	game._on_talents_completed()
	check(game.hub.visible and game.rewards.pending_levels == 2 - planned, "plain back from the talent tree changed points")

	# Enchanting: leaving without confirming keeps the points.
	var points: int = game.rewards.weapon_upgrades.points
	game._on_hub_enchant()
	check(game.weapon_enchantment_panel.visible and not game.hub.visible, "enchanting did not open from the hub")
	game._on_weapon_upgrades_cancelled()
	check(game.hub.visible and not game.weapon_enchantment_panel.visible and game.rewards.weapon_upgrades.points == points, "enchant back changed points or skipped the hub")

	# Shop: same offers and prices on every visit of this hub.
	game._on_hub_shop()
	check(game.in_shop and game.shop_panel.visible and game.rewards.step == PostWaveRewards.Step.HUB and game.shop_panel.continue_button.text == "Fertig", "shop did not open as a hub entry")
	var offers := _offers()
	var reroll_cost: int = game.shop.reroll_cost
	game._on_shop_continue()
	check(game.hub.visible and not game.in_shop and not game.shop_panel.visible and game.run_flow.phase == RunFlow.Phase.HUB and game.coins == coins, "shop did not return to the hub")
	check(game.hub._default_focus() == game.hub.next_button, "return from the shop focused a hidden entry")
	game.hub.input_ready_ms = 0
	game.hub.shop_button.pressed.emit()
	check(game.in_shop and game.shop_panel.visible and _offers() == offers and game.shop.reroll_cost == reroll_cost, "re-entering the shop rerolled its offers")
	game._on_shop_continue()
	check(game.hub.visible and game.hub._default_focus() == game.hub.shop_button, "returning from the shop lost the entry focus")
	game._on_hub_shop()

	# Resume inside the shop, then inside the hub.
	game._save_run()
	await _resume()
	check(game.in_shop and game.shop_panel.visible and not game.hub.visible and game.rewards.step == PostWaveRewards.Step.HUB and _offers() == offers and game.coins == coins, "resume lost the hub shop")
	game._on_shop_continue()
	check(game.hub.visible and not game.hub.counting() and game.hub.shown_coins == gained, "hub after resumed shop counted again")
	game._save_run()
	await _resume()
	check(game.hub.visible and paused and not game.hub.counting() and game.coins == coins and game.rewards.pending_levels == 2 - planned and game.rewards.weapon_upgrades.points == points, "resume in the hub lost state or rebooked")

	# One step to the next wave; the input gate swallows carried-over presses.
	game.hub.input_ready_ms = Time.get_ticks_msec() + 10000
	game.hub._request_next()
	check(game.hub.visible and game.rewards.step == PostWaveRewards.Step.HUB, "input gate let a held press start the wave")
	game.hub.input_ready_ms = 0
	check(ControllerFocus.active(game.hub.panel) and game.hub._default_focus() == game.hub.next_button, "hub is not the active focus scope with the wave start preselected")
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_F
		event.physical_keycode = KEY_F
		event.pressed = pressed
		root.push_input(event)
		await process_frame
	check(game.wave.active and game.wave.current_wave == 2 and not game.hub.visible and not paused, "next wave did not start in one step")
	check(game.rewards.pending_levels == 2 - planned and game.rewards.weapon_upgrades.points == points, "open points were lost at the next wave")

	# A queued relic stays mandatory before the hub.
	game.rewards.queue_relics(RelicCatalog.choices(game.relics.owned, game.items.preferred_tags(game.player.loadout)))
	game._award_xp(game.xp_goal)
	game.wave.active = false
	game.wave.set_process(false)
	game._begin_loot_collection()
	for frame in 60:
		await process_frame
		if game.choice_panel.visible or game.hub.visible: break
	check(game.choice_panel.visible and game.choice_panel.mode == &"relic" and not game.hub.visible, "relic choice was skipped by the hub")
	choose_panel(game.choice_panel, 0)
	check(game.hub.visible and game.rewards.pending_levels == 3 - planned and game.hub.gains_text().begins_with("+1 Talentpunkt") and game.hub.entry_text(game.hub.talent_button) == "Talente verteilen · %d" % (3 - planned), "hub after the relic did not show carried and new points")
	paused = false


func _offers() -> Array[String]:
	var ids: Array[String] = []
	for offer in game.shop.offers:
		ids.append("%s:%d" % [offer.id, offer.price] if offer != null else "")
	return ids


func _resume() -> void:
	session.resume_requested = true
	paused = false
	change_scene_to_file("res://scenes/game/game.tscn")
	for frame in 8: await process_frame
	game = current_scene
