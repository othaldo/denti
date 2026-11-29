extends "res://tests/support/test_runtime.gd"
## Lifetime kills per weapon: rank rules, evolution mapping, killing-blow
## attribution, run flush/resume, banner, run-end cards, cosmetic finishes
## and the Achievements cards.


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_rules()
	await _game_flow()
	await _achievements()
	if failures.is_empty(): print("weapon kill ranks ok")
	finish_checks()


func _rules() -> void:
	check(WeaponKillRanks.ALL.size() == 4, "four kill ranks expected")
	var previous := 0
	for rank in WeaponKillRanks.ALL:
		check(rank.kills > previous, "ranks must rise: " + str(rank.id))
		check(WeaponFinishes.known(rank.finish) and WeaponFinishes.material(rank.finish) != null, "rank without finish: " + str(rank.id))
		previous = rank.kills
	check(WeaponKillRanks.weapons().size() == WeaponCatalog.ALL.size() + WeaponCatalog.CLASS_WEAPONS.size(), "every weapon needs a kill record")
	check(WeaponKillRanks.level(499) == 0 and WeaponKillRanks.level(500) == 1 and WeaponKillRanks.level(50000) == 4, "rank levels")
	check(WeaponKillRanks.next_rank(50000) == null and WeaponKillRanks.next_rank(0).id == &"intern", "next rank")
	check(WeaponKillRanks.crossed(400, 2600).map(func(rank: WeaponKillRankData) -> StringName: return rank.id) == [&"intern", &"assistant"], "crossed ranks")
	check(WeaponKillRanks.summary(1234) == "1.234 / 2.500 Kills", "summary: " + WeaponKillRanks.summary(1234))
	for recipe in WeaponEvolutions.ALL:
		check(WeaponKillRanks.canonical_id(recipe.result.id) == recipe.base_weapon, "evolution must count for its base: " + str(recipe.id))
	check(WeaponKillRanks.canonical_id(&"") == &"" and WeaponKillRanks.canonical_id(&"nonsense") == &"", "unknown ids count for nothing")
	check(WeaponKillRanks.canonical_id(&"extraction_staff") == &"extraction_staff", "class staff keeps its own record")
	check(WeaponFinishes.choices(499) == [WeaponFinishes.NONE] and WeaponFinishes.choices(10000) == [WeaponFinishes.NONE, &"polish", &"pearl", &"gold"], "finish choices")
	# Profile file: unknown ids and invalid values are dropped.
	var path := "user://weapon_kill_ranks_store.cfg"
	var config := ConfigFile.new()
	config.set_value("weapon_kills", "counts", {"turbo_drill": 700, "nonsense": 5, "water_jet": -3})
	config.set_value("weapon_kills", "finishes", {"turbo_drill": "polish", "water_jet": "glitter"})
	config.save(path)
	var store := ProgressionStore.new()
	store.load_from(path)
	check(store.weapon_kills == {"turbo_drill": 700} and store.weapon_finishes == {"turbo_drill": "polish"}, "store did not sanitize: %s %s" % [store.weapon_kills, store.weapon_finishes])
	check(store.save_to(path) == OK, "store save failed")
	var reloaded := ProgressionStore.new()
	reloaded.load_from(path)
	check(reloaded.weapon_kills == {"turbo_drill": 700}, "kills not round-tripped")
	DirAccess.remove_absolute(path)


func _attribution(game: Node2D) -> void:
	var enemy: Enemy = load("res://scenes/enemies/enemy.tscn").instantiate()
	enemy.configure(WaveController.PLAQUE, game.player, 1)
	game.get_node("Enemies").add_child(enemy)
	enemy.set_simulation_enabled(false)
	await process_frame
	enemy.health = 100.0
	enemy.take_damage(1.0, WeaponCatalog.by_id(&"turbo_drill"))
	check(enemy.last_weapon_id == &"turbo_drill", "weapon hit not remembered")
	enemy.take_damage(1.0, null, false, &"affix_fire")
	check(enemy.last_weapon_id == &"turbo_drill", "proc damage replaced the weapon")
	enemy.queue_free()
	await process_frame


func _game_flow() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://weapon_kill_ranks_test_run.json"
	session.progression_path = "user://weapon_kill_ranks_test_progression.cfg"
	session.report_dir = "user://weapon_kill_ranks_test_reports"
	DirAccess.remove_absolute(session.progression_path)
	session.load_progression()
	session.resume_requested = false
	session.selected_story_mode = false
	session.clear_run()
	# Session: kills add up per base weapon and report crossed ranks once.
	check(session.add_weapon_kills({"turbo_drill": 499}).is_empty(), "rank before 500 kills")
	check(session.add_weapon_kills({"turbo_drill": 1, "storm_shower": 3}) == ["turbo_drill:intern"], "first rank not reported")
	check(session.weapon_kills(&"water_jet") == 3, "evolution kills not mapped: " + str(session.progression_data.weapon_kills))
	check(session.add_weapon_kills({"turbo_drill": 10}).is_empty(), "rank reported twice")
	check(session.weapon_finish(&"turbo_drill") == &"polish", "highest finish not used by default")
	check(not session.set_weapon_finish(&"turbo_drill", &"gold"), "locked finish accepted")
	check(session.set_weapon_finish(&"turbo_drill", WeaponFinishes.NONE) and session.weapon_finish(&"turbo_drill") == &"", "finish could not be turned off")
	session.load_progression()
	check(session.weapon_kills(&"turbo_drill") == 510 and session.weapon_finish(&"turbo_drill") == &"", "kills/finish not stored")
	session.set_weapon_finish(&"turbo_drill", &"polish")
	# A run: kills stay pending during the wave and reach the profile on flush.
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	for frame in 4: await process_frame
	choose_panel(game.choice_panel, 0)
	game.wave.set_process(false)
	await _attribution(game)
	check(game.weapon_mastery.eligible, "ranked run expected")
	var weapon: WeaponInstance = game.player.loadout.equipped()[0]
	var finish_session: StringName = session.weapon_finish(weapon.data.id)
	check(weapon.sprite.material == WeaponFinishes.material_for(weapon.data, finish_session), "held weapon lacks its finish")
	for kill in 3: game.meta_progress.record_weapon_kill(&"turbo_drill")
	game.meta_progress.record_weapon_kill(&"")
	check(session.weapon_kills(&"turbo_drill") == 510, "kills reached the profile mid-wave")
	var snapshot: Dictionary = JSON.parse_string(JSON.stringify(RunSnapshot.capture(game)))
	check(not RunSaveData.normalize(snapshot).is_empty(), "save with weapon kills rejected")
	var broken := snapshot.duplicate(true)
	broken.meta_progress.weapon_kills = "many"
	check(RunSaveData.normalize(broken).is_empty(), "malformed weapon kills accepted")
	var restored := RunMetaProgress.new()
	restored.restore(snapshot.meta_progress)
	check(restored.weapon_kills == {"turbo_drill": 3} and restored.run_weapon_kills == {"turbo_drill": 3}, "pending weapon kills lost on resume: " + str(restored.weapon_kills))
	game.meta_progress.weapon_kills["turbo_drill"] = 1990
	game.meta_progress.flush(session, true)
	check(session.weapon_kills(&"turbo_drill") == 2500 and game.meta_progress.rank_ups == ["turbo_drill:assistant"], "flush lost kills or rank: " + str(game.meta_progress.rank_ups))
	var empty: Array[String] = []
	game.mastery_notice.present(&"magic_toothbrush", empty, empty, game.meta_progress.take_pending_rank_ups())
	check(game.mastery_notice.visible and game.mastery_notice.source_title == "Assistent · Turbo-Bohrer" and game.mastery_notice.source_weapon.contains("Perlmutt"), "rank banner: " + game.mastery_notice.source_title)
	check(game.meta_progress.pending_rank_ups.is_empty(), "rank announced twice")
	# Ineligible runs never write kills.
	game.meta_progress.record_weapon_kill(&"turbo_drill")
	game.meta_progress.flush(session, false)
	check(session.weapon_kills(&"turbo_drill") == 2500, "ineligible run wrote kills")
	# Run end: reached rank and the next goal of a used weapon.
	game.meta_progress.record_weapon_kill(&"water_jet")
	game.shop_panel.visible = false
	game.wave.current_wave = 4
	game.player.stats.health = 0.0
	game._on_player_died()
	var notices: RunEndNotices = game.choice_panel.end_notices
	check(notices.count(&"kill_rank") == 1, "run end lacks the reached rank")
	check(notices.count(&"kill_goal") == 1, "run end lacks the next kill goal")
	game.queue_free()
	paused = false
	await process_frame
	session.clear_run()
	DirAccess.remove_absolute(session.progression_path)


func _achievements() -> void:
	var menu := AchievementsMenu.new()
	root.add_child(menu)
	menu.size = Vector2(1100, 700)
	menu.configure({}, {"turbo_drill": 12000, "extraction_staff": 60000})
	await process_frame
	check(menu.cards.size() == WeaponKillRanks.weapons().size(), "achievements need every weapon")
	var drill: WeaponMasteryCard = menu.cards.filter(func(card: WeaponMasteryCard) -> bool: return card.data.id == &"turbo_drill")[0]
	check(drill.rank_label.text.begins_with("Oberarzt") and drill.badges.size() == 4, "drill card: " + drill.rank_label.text)
	var staff: WeaponMasteryCard = menu.cards.filter(func(card: WeaponMasteryCard) -> bool: return card.data.id == &"extraction_staff")[0]
	check(staff.badges.is_empty() and staff.rank_label.text.begins_with("Chefarzt"), "staff card should only show kill ranks")
	menu.filter.select(2)
	menu._rebuild()
	check(menu.cards.size() == 1 and menu.cards[0].data.id == &"extraction_staff", "Gemeistert filter must use kill ranks for staffs")
	menu.queue_free()
	await process_frame
