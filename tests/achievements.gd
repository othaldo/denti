extends "res://tests/support/test_runtime.gd"
## Account achievements: Steam-safe catalog, profile stats, derived goals,
## tracker events, run flush/resume, banner, run-end cards and the menu tab.

## Stats a run can actually produce (RunAchievementTracker + MetaCounters).
const PRODUCED := ["burn_kills", "chill_kills", "poison_kills", "bleed_kills", "wet_kills", "holy_kills", "zaps", "shatters",
	"reaction_steam", "reaction_toxic_flare", "reaction_frost", "fire_spreads", "leech_healing", "crits", "dodges",
	"shield_blocks", "dashes", "healing", "damage_taken", "run_kills", "rerolls", "chests_found", "chests_scrapped",
	"goblins_caught", "level_ups", "fusions", "evolutions", "relics", "coins_held", "wins", "wins_normal", "wins_hard",
	"wins_hell", "endless_wave", "story_wins", "flawless_waves", "solo_wins", "close_wins", "full_root_wins",
	"thrifty_wins", "flawless_boss_waves", "goblins_escaped", "max_weapon_tier"]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_catalog()
	_rules()
	await _game_flow()
	await _menu()
	if failures.is_empty(): print("achievements ok")
	finish_checks()


func _catalog() -> void:
	var ids := {}
	var families := {}
	var steam := RegEx.create_from_string("^[A-Z][A-Z0-9_]{2,47}$")
	for definition in AchievementCatalog.ALL:
		var id := str(definition.id)
		check(not ids.has(id), "duplicate id " + id)
		ids[id] = true
		check(steam.search(id) != null, "id is not Steam-safe: " + id)
		check(definition.goal > 0 and not definition.title.is_empty() and not definition.description.is_empty(), "incomplete " + id)
		check(definition.category in AchievementCatalog.CATEGORIES, "unknown category " + id)
		check(definition.icon_page in [0, 1, 2] and definition.icon_index >= 0 and definition.icon_index < 16, "icon out of range " + id)
		check(not definition.description.contains("px"), "pixel values in player text " + id)
		if definition.mode != AchievementData.Mode.DERIVED:
			var stat := str(definition.stat)
			check(stat in PRODUCED or stat in MetaCounters.KEYS or stat.begins_with("class_win_"), "no event produces stat %s (%s)" % [stat, id])
		if definition.art != &"":
			check(AchievementIcons.icon(definition) != null, "art missing " + id)
		var family := str(definition.stat) + ":" + str(definition.mode)
		if definition.mode != AchievementData.Mode.DERIVED and id.ends_with("_%d" % definition.tier):
			var previous: int = families.get(family, 0)
			check(definition.goal > previous, "tiers must rise: " + id)
			families[family] = definition.goal
	check(AchievementCatalog.ALL.size() >= 100, "expected a broad catalog")
	for category in AchievementCatalog.CATEGORIES:
		check(AchievementCatalog.ALL.any(func(definition: AchievementData) -> bool: return definition.category == category), "empty category " + str(category))
	check(AchievementIcons.icon(Achievements.by_id(&"BURN_KILLS_1")) != null, "icon missing")


func _rules() -> void:
	var store := ProgressionStore.new()
	store.stats["burn_kills"] = 99
	check(Achievements.newly_reached(store).is_empty(), "achievement before its goal")
	store.stats["burn_kills"] = 1000
	store.counters["kills"] = 1000
	var gained := Achievements.newly_reached(store)
	check(gained.has("BURN_KILLS_1") and gained.has("BURN_KILLS_2") and gained.has("KILLS_1") and not gained.has("BURN_KILLS_3"), "tiers: " + str(gained))
	check(Achievements.newly_reached(store).is_empty(), "achievements awarded twice")
	store.weapon_kills["turbo_drill"] = 10000
	store.class_victories.append("ember")
	gained = Achievements.newly_reached(store)
	check(gained.has("RANK_SENIOR") and gained.has("WIN_EMBER") and not gained.has("RANK_CHIEF"), "derived: " + str(gained))
	check(Achievements.progress_text(Achievements.by_id(&"BURN_KILLS_3"), store) == "1.000 / 10.000", "progress text")
	# The meta achievement needs every other one.
	for definition in AchievementCatalog.ALL:
		if definition.id != &"DENTI_DIVINE" and not store.achievements.has(str(definition.id)): store.achievements.append(str(definition.id))
	# Seals and evolutions become weapon and secret achievements.
	var fresh := ProgressionStore.new()
	fresh.weapon_masteries["uv_lamp"] = WeaponMasteries.by_id(&"bronze").flag | WeaponMasteries.by_id(&"silver").flag
	fresh.discovered_fusions.append("halo")
	gained = Achievements.newly_reached(fresh)
	check(gained.has("WEAPON_UV_LAMP_NORMAL") and gained.has("WEAPON_UV_LAMP_HARD") and not gained.has("WEAPON_UV_LAMP_HELL") and gained.has("EVOLUTION_HALO"), "seal/evolution: " + str(gained))
	check(Achievements.by_id(&"EVOLUTION_HALO").hidden and Achievements.by_id(&"EVOLUTION_HALO").category == &"secrets", "evolutions are secrets")
	check(Achievements.newly_reached(store) == ["DENTI_DIVINE"], "meta achievement")
	# Profile file: unknown ids and invalid stats are dropped.
	var path := "user://achievements_store.cfg"
	var config := ConfigFile.new()
	config.set_value("achievements", "stats", {"zaps": 12, "bad": -1, "text": "x"})
	config.set_value("achievements", "earned", ["ZAPS_1", "NOPE"])
	config.save(path)
	var loaded := ProgressionStore.new()
	loaded.load_from(path)
	check(loaded.stats == {"zaps": 12} and loaded.achievements == ["ZAPS_1"], "store sanitizing: %s %s" % [loaded.stats, loaded.achievements])
	DirAccess.remove_absolute(path)


func _game_flow() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://achievements_test_run.json"
	session.progression_path = "user://achievements_test_progression.cfg"
	session.report_dir = "user://achievements_test_reports"
	DirAccess.remove_absolute(session.progression_path)
	session.load_progression()
	session.resume_requested = false
	session.selected_story_mode = false
	session.clear_run()
	check(session.add_achievement_stats({"zaps": 249, "unknown": 5}).is_empty(), "zaps below goal")
	check(session.add_achievement_stats({"zaps": 1}) == ["ZAPS_1"], "session award")
	check(not session.progression_data.stats.has("unknown"), "untracked stat stored")
	session.add_achievement_stats({}, {"endless_wave": 31})
	session.add_achievement_stats({}, {"endless_wave": 12})
	check(session.progression_data.stats.endless_wave == 31 and session.progression_data.achievements.has("ENDLESS_1"), "best stats")
	session.load_progression()
	check(session.progression_data.achievements.has("ZAPS_1") and int(session.progression_data.stats.zaps) == 250, "achievements not stored")

	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	for frame in 4: await process_frame
	choose_panel(game.choice_panel, 0)
	game.wave.set_process(false)
	check(game.weapon_mastery.eligible, "ranked run expected")
	# Statuses still on a dying enemy count; procs and supports count by id.
	var enemy: Enemy = load("res://scenes/enemies/enemy.tscn").instantiate()
	enemy.configure(WaveController.PLAQUE, game.player, 1)
	game.get_node("Enemies").add_child(enemy)
	enemy.set_simulation_enabled(false)
	await process_frame
	enemy.chill_time = 2.0
	enemy.wet_time = 2.0
	enemy.affix_effects.remember_fire(5.0, false)
	game.achievement_tracker.on_enemy_died(enemy)
	enemy.queue_free()
	var tracker: RunAchievementTracker = game.achievement_tracker
	tracker.on_support(&"reaction_steam", 1.0)
	tracker.on_support(&"leech_healing", 0.6)
	tracker.on_support(&"leech_healing", 0.6)
	tracker.on_support(&"wet_hits", 1.0)
	game.player.stats.dodged.emit()
	var sums: Dictionary = game.meta_progress.stat_sums
	check(sums.get("burn_kills") == 1 and sums.get("chill_kills") == 1 and sums.get("wet_kills") == 1 and not sums.has("poison_kills"), "status kills: " + str(sums))
	check(sums.get("reaction_steam") == 1 and sums.get("leech_healing") == 1 and not sums.has("wet_hits") and sums.get("dodges") == 1, "events: " + str(sums))
	tracker.wave_cleared(25, 0.0, 1200, 3100, true)
	check(sums.get("flawless_waves") == 1 and game.meta_progress.stat_bests == {"coins_held": 1200, "run_kills": 3100, "endless_wave": 25}, "wave end: " + str(game.meta_progress.stat_bests))
	# Save/resume keeps unflushed stats; malformed stats are rejected.
	var snapshot: Dictionary = JSON.parse_string(JSON.stringify(RunSnapshot.capture(game)))
	check(not RunSaveData.normalize(snapshot).is_empty(), "save with achievement stats rejected")
	var broken := snapshot.duplicate(true)
	broken.meta_progress.stat_sums = "lots"
	check(RunSaveData.normalize(broken).is_empty(), "malformed stats accepted")
	var restored := RunMetaProgress.new()
	restored.restore(snapshot.meta_progress)
	check(restored.stat_sums.get("burn_kills") == 1 and restored.stat_bests.get("coins_held") == 1200, "stats lost on resume")
	# Class wins include every lower difficulty; a run without purchases is thrifty.
	tracker.victory(&"hard", 2, false, 0.5, false, &"ember")
	check(sums.get("class_win_ember_normal") == 1 and sums.get("class_win_ember_hard") == 1 and not sums.has("class_win_ember_hell") and sums.get("thrifty_wins") == 1, "class difficulty wins: " + str(sums))
	tracker.count_run(&"purchases")
	tracker.victory(&"easy", 2, false, 0.5, false, &"ember")
	check(sums.get("thrifty_wins") == 1 and sums.get("wins") == 2, "purchases must block the thrifty win")
	game.meta_progress.flush(session, true)
	var earned: Array[String] = game.meta_progress.achievements
	check(earned.has("COIN_HOARD") and earned.has("RUN_KILLS_1") and earned.has("FLAWLESS_1") and earned.has("WIN_EMBER_HARD") and earned.has("THRIFTY_WIN"), "flush awards: " + str(earned))
	var empty: Array[String] = []
	game.mastery_notice.present(&"magic_toothbrush", empty, empty, empty, game.meta_progress.take_pending_achievements())
	check(game.mastery_notice.visible and game.mastery_notice.source_weapon.begins_with("Erfolg freigeschaltet"), "banner: " + game.mastery_notice.source_weapon)
	# Ineligible runs add nothing.
	tracker.add(&"zaps", 5000)
	game.meta_progress.flush(session, false)
	check(int(session.progression_data.stats.zaps) == 250, "ineligible run wrote stats")
	# Death: run-end cards list the earned achievements.
	game.shop_panel.visible = false
	game.wave.current_wave = 4
	game.player.stats.health = 0.0
	game._on_player_died()
	check(game.choice_panel.end_notices.count(&"achievement") >= 3, "run end lacks achievements")
	check(game.choice_panel.end_notices.count(&"achievement_goal") >= 1 and game.choice_panel.end_notices.count(&"achievement_goal") <= 2, "run end lacks the next achievement goals")
	var goals: Array[Dictionary] = session.near_achievements(["burn_kills", "zaps", "solo_wins"])
	check(goals.size() == 2 and goals[0].id == "ZAPS_2" and goals[1].id == "BURN_KILLS_1", "next goals: " + str(goals))
	check(session.near_achievements([]).is_empty(), "untouched stats must not appear as goals")
	check(session.progression_data.achievements.has("DEATHS_1"), "first death consolation missing")
	check(AchievementCatalog.ALL.filter(func(definition: AchievementData) -> bool: return definition.stat == &"deaths").size() == 1, "only the first death may be an achievement")
	game.queue_free()
	paused = false
	await process_frame
	session.clear_run()


func _menu() -> void:
	var session: Node = root.get_node("GameSession")
	var view := AchievementListView.new()
	root.add_child(view)
	view.size = Vector2(1100, 700)
	view.configure(session.progression_data)
	await process_frame
	check(view.cards.size() == AchievementCatalog.ALL.size(), "every achievement needs a card")
	var hidden: Button = view.cards.filter(func(card: Button) -> bool: return card.get_meta("achievement_id") == &"SOLO_WIN")[0]
	check((hidden.get_node("Title") as Label).text == "???", "hidden achievement revealed")
	view.status.select(2)
	view._rebuild()
	check(view.cards.size() == session.progression_data.achievements.size(), "earned filter")
	view.status.select(0)
	view.category.select(1)
	view._rebuild()
	check(view.cards.all(func(card: Button) -> bool: return Achievements.by_id(card.get_meta("achievement_id")).category == &"elements"), "category filter")
	view.queue_free()
	DirAccess.remove_absolute(session.progression_path)
	await process_frame
