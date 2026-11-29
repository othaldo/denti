extends "res://tests/support/test_runtime.gd"
## The decision journal records shop/reward choices, survives resume and is
## written into the end-of-run report together with low-health telemetry.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var telemetry := RunTelemetry.new()
	telemetry.begin_wave(1)
	telemetry.record_health(0.6)
	telemetry.record_health(0.2)
	telemetry.record_health(0.1)
	telemetry.record_health(0.9)
	telemetry.record_health(0.15)
	var restored := RunTelemetry.new()
	restored.restore(telemetry.save_data(), 1)
	if not is_equal_approx(restored.wave_min_health, 0.1) or restored.wave_close_calls != 1 or restored.current_wave_summary().close_calls != 1:
		_fail("low-health telemetry did not count one close call or survive restore")
		return
	telemetry.record_hit_attempt(&"contact")
	telemetry.record_hit_damage(&"contact", 12.0)
	telemetry.record_hit_damage(&"status", 3.0)
	telemetry.sample_behaviour(1.0, Vector2(500, 500), Vector2(1000, 1000), 100.0)
	telemetry.sample_behaviour(1.0, Vector2(600, 500), Vector2(1000, 1000), 300.0)
	telemetry.sample_behaviour(1.0, Vector2(50, 500), Vector2(1000, 1000), INF)
	var behaviour := telemetry.behaviour_summary()
	if telemetry.wave_hits_by_source.contact != [1, 12.0] or telemetry.hits_by_source.status[1] != 3.0:
		_fail("hit sources were not counted")
		return
	if behaviour.distance != 650 or behaviour.moving_share != 0.67 or behaviour.edge_share != 0.33 or behaviour.crowded_share != 0.33 or behaviour.avg_enemy_distance != 200:
		_fail("behaviour summary is wrong: %s" % behaviour)
		return
	restored = RunTelemetry.new()
	restored.restore(telemetry.save_data(), 1)
	if restored.current_wave_summary().hits_by_source.contact[0] != 1 or restored.behaviour_summary().distance != 650:
		_fail("hit sources or behaviour did not survive restore")
		return
	var broken := RunJournal.new()
	broken.restore("garbage")
	broken.restore({"version": RunJournal.VERSION, "events": "garbage"})
	if not broken.events.is_empty():
		_fail("a damaged journal was not ignored")
		return

	var session: Node = root.get_node("GameSession")
	session.save_path = "user://test_run_journal.json"
	session.report_dir = "user://test_run_journal_reports"
	session.resume_requested = false
	session.clear_run()
	change_scene_to_file("res://scenes/game/game.tscn")
	await process_frame
	await process_frame
	var game: Node2D = current_scene
	choose_panel(game.choice_panel, 0)
	var start: Array[Dictionary] = game.journal.of_kind(&"run_start")
	if start.size() != 1 or start[0].starter == "" or start[0].difficulty == "" or game.journal.of_kind(&"wave_start").size() != 1:
		_fail("run start or first wave was not journaled")
		return
	game.wave.active = false
	game._clear_arena(false)
	await process_frame
	game.coins = 999
	game._open_shop()
	var bought_id := ""
	for index in game.shop.offers.size():
		var offer: ShopOfferData = game.shop.offers[index]
		if offer != null and offer.weapon_data == null and game.items.can_acquire(offer):
			bought_id = str(offer.id)
			game._on_shop_buy(index)
			break
	game._on_shop_reroll()
	var buys: Array[Dictionary] = game.journal.of_kind(&"buy")
	var rerolls: Array[Dictionary] = game.journal.of_kind(&"reroll")
	if bought_id == "" or buys.size() != 1 or buys[0].id != bought_id or rerolls.size() != 1 or rerolls[0].rejected.is_empty():
		_fail("shop purchase or reroll was not journaled with its offers")
		return
	game._save_run()
	session.resume_requested = true
	paused = false
	change_scene_to_file("res://scenes/game/game.tscn")
	await process_frame
	await process_frame
	game = current_scene
	if game.journal.of_kind(&"buy").size() != 1 or game.journal.of_kind(&"reroll").size() != 1:
		_fail("resume lost the journal")
		return
	game._on_shop_continue()
	if game.journal.of_kind(&"shop_leave").size() != 1 or game.journal.of_kind(&"wave_start").size() != 2:
		_fail("leaving the shop or the next wave was not journaled")
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(session.report_dir))
	var existing := DirAccess.get_files_at(session.report_dir)
	game._on_player_died()
	var fresh: Array[String] = []
	for file in DirAccess.get_files_at(session.report_dir):
		if not existing.has(file): fresh.append(file)
	if fresh.size() != 1:
		_fail("death did not write one report")
		return
	var report: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(session.report_dir + "/" + fresh[0]))
	var kinds: Array = report.journal.events.map(func(event: Dictionary) -> String: return event.k)
	if int(report.schema) != RunReport.SCHEMA or report.game_version == "" or not kinds.has("buy") or kinds[-1] != "death" or not report.waves[-1].has("min_health") or not report.waves[-1].has("behaviour") or report.journal.events[-1].killer == "":
		_fail("report lacks schema, journal or low-health summary")
		return
	if RunReport.load_all(session.report_dir).size() < 1 or not JSON.parse_string(RunReport.bundle(session.report_dir)).reports is Array:
		_fail("report bundle could not be read back")
		return
	var uploader := ReportUploader.new()
	uploader.outbox_dir = "user://test_run_journal_outbox"
	uploader.enabled = true
	var configured_url: Variant = ProjectSettings.get_setting(ReportUploader.URL_SETTING, "")
	ProjectSettings.set_setting(ReportUploader.URL_SETTING, "")
	uploader.enqueue(report)
	if not uploader._pending().is_empty():
		_fail("uploader queued a report without a configured server")
		uploader.free()
		return
	ProjectSettings.set_setting(ReportUploader.URL_SETTING, "https://reports.example.invalid/")
	uploader.enqueue(report)
	var queued := uploader._pending()
	var packed := FileAccess.get_file_as_bytes(uploader.outbox_dir.path_join(queued[0])) if queued.size() == 1 else PackedByteArray()
	var unpacked: Variant = JSON.parse_string(packed.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP).get_string_from_utf8()) if not packed.is_empty() else null
	uploader.clear()
	ProjectSettings.set_setting(ReportUploader.URL_SETTING, configured_url)
	uploader.free()
	if not unpacked is Dictionary or unpacked.run_id != report.run_id:
		_fail("uploader did not queue a gzip copy of the report")
		return
	if session.player_id().length() != 32 or session.player_id() != session.player_id():
		_fail("anonymous player id is not stable")
		return
	paused = false
	session.clear_run()
	print("Denti run journal test passed")
	finish(0)


func _fail(message: String) -> void:
	paused = false
	root.get_node("GameSession").clear_run()
	push_error(message)
	finish(1)
