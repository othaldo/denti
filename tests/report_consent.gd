extends "res://tests/support/test_runtime.gd"
## Fresh installs are asked once whether to share run reports; the answer is
## stored, Escape declines, and scripted runs never see the question.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var session: Node = root.get_node("GameSession")
	var configured_url: Variant = ProjectSettings.get_setting(ReportUploader.URL_SETTING, "")
	ProjectSettings.set_setting(ReportUploader.URL_SETTING, "https://reports.example.invalid")
	session.settings_path = "user://test_report_consent.cfg"
	session.settings_data = SessionSettings.new()
	if session.should_ask_report_consent():
		_fail("scripted runs were asked for report consent", configured_url)
		return
	session.consent_prompt_enabled = true
	var menu := await _open_menu()
	if menu.page != &"report_consent" or not menu.actions.has(&"consent_yes"):
		_fail("fresh install did not ask for report consent", configured_url)
		return
	(menu.actions[&"consent_yes"] as Button).pressed.emit()
	if menu.page != &"home" or not session.report_upload or session.should_ask_report_consent():
		_fail("accepting did not enable uploads and return home", configured_url)
		return
	var stored := SessionSettings.new()
	stored.load_from(session.settings_path)
	if not stored.report_upload or not stored.report_consent_asked:
		_fail("consent answer was not saved", configured_url)
		return
	menu.queue_free()
	await process_frame
	menu = await _open_menu()
	if menu.page != &"home":
		_fail("answered consent was asked again", configured_url)
		return
	menu.queue_free()
	await process_frame
	session.settings_data = SessionSettings.new()
	session.set_report_upload(false)
	session.settings_data.report_consent_asked = false
	menu = await _open_menu()
	menu._return_home()
	if menu.page != &"home" or session.report_upload or not session.settings_data.report_consent_asked:
		_fail("Escape did not decline report consent", configured_url)
		return
	menu.queue_free()
	await process_frame
	session.consent_prompt_enabled = false
	ProjectSettings.set_setting(ReportUploader.URL_SETTING, configured_url)
	print("Denti report consent test passed")
	finish(0)


func _open_menu() -> GameMenu:
	var menu: GameMenu = load("res://scenes/ui/game_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	await process_frame
	await process_frame
	return menu


func _fail(message: String, configured_url: Variant) -> void:
	ProjectSettings.set_setting(ReportUploader.URL_SETTING, configured_url)
	root.get_node("GameSession").consent_prompt_enabled = false
	push_error(message)
	finish(1)
