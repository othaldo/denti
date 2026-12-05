extends "res://tests/support/test_runtime.gd"
## Wave themes: catalog sanity, rhythm, theme-independent spawn budget,
## formations with announced spawns, theme rules and save/resume.


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check_catalog()
	_check_rhythm()
	_check_budget()
	await _check_formations()
	finish_checks()


func _check_catalog() -> void:
	var ids: Dictionary = {}
	for profile in WaveProfileCatalog.PROFILES:
		check(not ids.has(profile.id), "duplicate theme id %s" % profile.id)
		ids[profile.id] = true
		check(profile.display_name != "" and profile.first_wave <= profile.last_wave, "theme %s lacks a name or wave range" % profile.id)
		check(not profile.events.is_empty(), "theme %s has no events" % profile.id)
		for event in profile.events:
			check(event != null and not event.roster(1).is_empty(), "theme %s has an empty event" % profile.id)
			if event != null:
				check(event.start.x >= 0.0 and event.start.y <= WaveController.EVENT_LAST_FRACTION and event.start.x <= event.start.y, "event %s starts outside the wave" % event.id)
		for index in profile.extra_stream.size():
			check(profile.extra_stream[index] != null and index < profile.extra_stream_weights.size(), "theme %s has an unweighted stream extra" % profile.id)
	for wave_number in range(1, 21):
		if WaveController.is_boss_wave(wave_number):
			continue
		var pool := WaveProfileCatalog.available(wave_number)
		check(not pool.is_empty(), "wave %d has no theme" % wave_number)
		if wave_number >= 3:
			check(pool.size() >= 3, "wave %d offers too little variety: %d themes" % [wave_number, pool.size()])
	check(WaveProfileCatalog.available(30).size() >= 8, "endless waves lost the late themes")
	# Every new role appears in some theme by its intended stage.
	var role_waves := {"caries_nest": 3, "sugar_cube": 6, "sugar_crumb": 3, "tartar_guard": 6, "caries_worm": 6, "fizz_bubble": 4, "floss_spool": 9}
	for role: String in role_waves:
		var path := "res://data/enemies/%s.tres" % role
		var found := false
		for profile in WaveProfileCatalog.available(role_waves[role]):
			for event in profile.events:
				for member in event.roster(1):
					found = found or member.resource_path == path
		check(found, "%s has no theme by wave %d" % [role, role_waves[role]])


func _check_rhythm() -> void:
	var total := 0.0
	var steps := 1000
	for step in steps:
		total += WaveRhythm.factor((float(step) + 0.5) / float(steps))
	check(absf(total / float(steps) - 1.0) < 0.01, "rhythm changes the wave's total stream: mean %.3f" % (total / float(steps)))
	check(WaveRhythm.factor(0.52) < 0.5 and WaveRhythm.in_breather(0.52), "rhythm has no breather after the middle")
	check(WaveRhythm.factor(0.95) > 1.3 and WaveRhythm.in_finale(0.95), "rhythm has no final rush")


## Every theme spends the same event budget, so loot does not depend on the roll.
func _check_budget() -> void:
	for wave_number in [4, 8, 12, 19]:
		var totals: Array[int] = []
		for profile in WaveProfileCatalog.available(wave_number):
			seed(4100 + wave_number)
			var wave := WaveController.new()
			wave.current_wave = wave_number - 1
			wave.next_profile_id = profile.id
			wave.horde_waves.assign([99])
			wave.goblin_checked = true
			var counts := {"total": 0, "events": 0, "worth": 0.0}
			wave.enemy_requested.connect(func(_data: EnemyData) -> void: counts.total += 1)
			wave.pack_requested.connect(func(_data: EnemyData, count: int) -> void: counts.total += count)
			wave.event_requested.connect(func(_event: WaveEventData, roster: Array[EnemyData]) -> void:
				counts.events += 1
				for member in roster:
					counts.total += 1
					counts.worth += maxf(float(member.xp_drop), 1.0))
			wave.start_next_wave()
			check(wave.current_profile_id == profile.id, "wave did not take the prepared theme")
			check(wave.burst_times.size() == wave.burst_events.size() and wave.burst_times.size() >= 2, "theme %s schedules too few events at wave %d" % [profile.id, wave_number])
			for index in wave.burst_times.size():
				check(wave.burst_times[index] <= wave.duration * WaveController.EVENT_LAST_FRACTION + 0.01, "theme event fires in the last moments")
				if index > 0:
					check(wave.burst_times[index] >= wave.burst_times[index - 1], "theme schedule is not sorted")
			for frame in ceili(wave.duration * 60.0):
				wave._process(1.0 / 60.0)
			check(counts.events == wave.burst_times.size(), "theme %s skipped or repeated events" % profile.id)
			var budget := WaveController.event_budget(wave_number) * profile.event_budget * WaveController.MOB_BURST_SIZE_FACTOR * WaveController.wave_density(wave_number)
			# Rounding per group and the scale bounds allow a modest deviation.
			check(float(counts.worth) <= budget * 1.45 + 6.0, "theme %s overspends at wave %d: %.0f / %.0f" % [profile.id, wave_number, counts.worth, budget])
			totals.append(counts.total)
			wave.free()
		totals.sort()
		var median := totals[totals.size() / 2]
		for total in totals:
			check(total >= median * 0.78 and total <= median * 1.3, "wave %d theme totals diverge: %s" % [wave_number, str(totals)])


func _check_formations() -> void:
	root.size = Vector2i(1280, 720)
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_wave_themes_run.json"
	session.clear_run()
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	choose_panel(game.choice_panel, 0)
	await process_frame
	game.wave.spawn_cooldown = 1000.0
	game.wave.burst_index = game.wave.burst_times.size()
	game.wave.horde_spawned = true
	game.wave.goblin_checked = true
	game.wave.elite_index = game.wave.elite_times.size()
	game._clear_combat()
	# Cleared enemies leave the tree at the end of the frame.
	await process_frame
	var enemies: Node = game.get_node("Enemies")
	var spawner: WaveSpawner = game.wave_spawner
	var plaque := WaveController.PLAQUE
	var roster: Array[EnemyData] = []
	for _index in 8:
		roster.append(plaque)
	var event := WaveEventData.new()
	# Edge rows arrive at once outside the view.
	event.formation = WaveEventData.Formation.EDGE_LINE
	spawner.spawn_event(event, roster)
	check(enemies.get_child_count() == 8 and spawner.pending.is_empty(), "edge row did not arrive at once")
	var view := spawner.view_rect()
	for enemy: Enemy in enemies.get_children():
		check(not view.grow(-4.0).has_point(enemy.position), "edge row appeared inside the view")
	game._clear_combat()
	await process_frame
	# A ring is announced inside the view, keeps its distance and a gap.
	event.formation = WaveEventData.Formation.RING
	spawner.spawn_event(event, roster)
	check(enemies.get_child_count() == 0 and spawner.pending.size() == 8, "ring did not announce its spawns")
	for entry in spawner.pending:
		check(entry.at.distance_to(game.player.global_position) >= WaveSpawner.MIN_PLAYER_DISTANCE - 1.0, "ring spawn too close to Denti")
	# Save during the announcement: the ring arrives exactly once after resume.
	spawner._process(0.3)
	game._save_run()
	session.resume_requested = true
	paused = false
	change_scene_to_file("res://scenes/game/game.tscn")
	await process_frame
	await process_frame
	game = current_scene
	enemies = game.get_node("Enemies")
	spawner = game.wave_spawner
	check(spawner.pending.size() == 8 and enemies.get_child_count() == 0, "resume lost the announced ring")
	if not spawner.pending.is_empty():
		check(absf(spawner.pending[0].time - (WaveSpawner.SPAWN_WARNING - 0.3)) < 0.05, "resume changed the announcement clock")
	game.wave.spawn_cooldown = 1000.0
	spawner._process(WaveSpawner.SPAWN_WARNING)
	check(enemies.get_child_count() == 8 and spawner.pending.is_empty(), "announced ring did not arrive")
	spawner._process(1.0)
	check(enemies.get_child_count() == 8, "announced ring arrived twice")
	game._clear_combat()
	await process_frame
	# Stampede rows rush straight along their announced lanes.
	event.formation = WaveEventData.Formation.STAMPEDE
	event.rush_speed_factor = 2.0
	var bacteria_roster: Array[EnemyData] = []
	for _index in 6:
		bacteria_roster.append(WaveController.BACTERIA)
	spawner.spawn_event(event, bacteria_roster)
	check(not spawner.lanes.is_empty() and enemies.get_child_count() == 0, "stampede lanes were not announced")
	spawner._process(WaveSpawner.STAMPEDE_WARNING + 0.05)
	check(enemies.get_child_count() == 6, "stampede did not arrive after its lanes")
	for enemy: Enemy in enemies.get_children():
		check(enemy.rush_time > 0.0, "stampede member does not rush")
	game._clear_combat()
	await process_frame
	# Floss spools arrive as tethered partners on opposite sides of Denti.
	var floss: EnemyData = load("res://data/enemies/floss_spool.tres")
	event.formation = WaveEventData.Formation.PAIRS
	spawner.spawn_event(event, [floss, floss] as Array[EnemyData])
	spawner._process(WaveSpawner.SPAWN_WARNING + 0.05)
	check(enemies.get_child_count() == 2, "floss pair did not arrive")
	if enemies.get_child_count() == 2:
		var first: Enemy = enemies.get_child(0)
		var second: Enemy = enemies.get_child(1)
		var first_link := first.role as EnemyTether
		var second_link := second.role as EnemyTether
		check(first_link != null and second_link != null and first_link.partner() == second and second_link.partner() == first, "floss pair is not tethered")
	game._clear_combat()
	await process_frame
	# A nest's spawns go through the game and count as its children.
	var nest: Enemy = game.spawn_wave_enemy(load("res://data/enemies/caries_nest.tres"), game.player.global_position + Vector2(320.0, 0.0))
	var before: int = enemies.get_child_count()
	nest.spawn_requested.emit(plaque, nest.global_position + Vector2(40.0, 0.0), nest)
	check(enemies.get_child_count() == before + 1, "nest spawn request was not served")
	game._clear_combat()
	await process_frame
	# A rule theme changes ordinary enemies, also after resume.
	var rush_profile := WaveProfileCatalog.by_id(&"sugar_rush")
	game.wave.current_wave = 11
	game.wave.current_profile_id = rush_profile.id
	var fast: Enemy = game.spawn_wave_enemy(plaque, game.player.global_position + Vector2(400.0, 0.0))
	var plain := Enemy.new()
	plain.configure(plaque, game.player, 11, game.wave.difficulty_id, fast.spawn_base_speed)
	check(is_equal_approx(fast.move_speed, plain.move_speed * rush_profile.enemy_speed_factor), "Zuckerrausch did not speed up enemies")
	check(is_equal_approx(fast.max_health, plain.max_health * rush_profile.enemy_health_factor), "Zuckerrausch did not make enemies fragile")
	plain.free()
	var rule_speed := fast.move_speed
	game._save_run()
	session.resume_requested = true
	paused = false
	change_scene_to_file("res://scenes/game/game.tscn")
	await process_frame
	await process_frame
	game = current_scene
	var resumed: Enemy = game.get_node("Enemies").get_child(0)
	check(is_equal_approx(resumed.move_speed, rule_speed), "resume lost the theme rule")
	check(HUDThemeBanner.rule_text(rush_profile) != "" and HUDThemeBanner.rule_text(WaveProfileCatalog.SWARM) == "", "rule line shown for the wrong themes")
	session.clear_run()
