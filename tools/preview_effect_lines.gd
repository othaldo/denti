extends SceneTree

## Effect lines on shop cards and in the weapon picker, costs in coral.
## godot --path . -s res://tools/preview_effect_lines.gd -- <output dir>
var output := "user://effect_lines_preview/"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty(): output = args[0].trim_suffix("/") + "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://effect_lines_preview.json"
	session.resume_requested = false
	session.clear_run()
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Master"), true)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	await _picker(session)
	await _shop()
	session.clear_run()
	quit()

func _picker(session: Node) -> void:
	session.progression_path = "user://effect_lines_preview_progression.cfg"
	session.load_progression()
	session.selected_story_mode = false
	RunStore.clear(session.save_path + ".setup.json")
	var menu: GameMenu = load("res://scenes/ui/game_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	menu._new_game()
	menu._advance_setup()
	menu._advance_setup()
	var picker: WeaponSelection
	for node in menu.find_children("*", "WeaponSelection", true, false): picker = node
	for extent in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(720, 1280)]:
		_resize(extent)
		for id in [&"fizz_battery", &"iontophoresis", &"gold_electrode"]:
			for index in picker.options.size():
				if picker.options[index].id == id: picker.select_weapon(index, false)
			await _capture("picker_%s_%dx%d.png" % [id, extent.x, extent.y])
	for index in picker.options.size():
		picker._hover(index)
		await process_frame
		var bottom := picker.drawback_label.position.y + picker.drawback_label.size.y if picker.drawback_label.visible else picker.effect_label.position.y + picker.effect_label.size.y
		if picker.drawback_source != "" and not picker.drawback_label.visible:
			print("HIDDEN COST ", picker.options[index].id)
		if (picker.effect_label.visible or picker.drawback_label.visible) and bottom > picker.preview.size.y + 1.0:
			print("OVERFLOW ", picker.options[index].id, " ", bottom, " > ", picker.preview.size.y)
	menu.free()
	RunStore.clear(session.save_path + ".setup.json")

func _shop() -> void:
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.choice_panel.buttons[0].pressed.emit()
	if game.choice_panel.mode == &"starter": game.choice_panel.starter_selection.confirm_selection()
	game.wave.active = false
	game.coins = 150
	game._open_shop()
	game.shop.offers.assign([ShopController.weapon_offer(preload("res://data/weapons/shop_fizz_battery.tres"), 1), ShopController.by_id(&"anesthetic"), ShopController.by_id(&"chain_1"), ShopController.by_id(&"bleed_4")])
	game._update_shop_panel()
	for extent in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(720, 1280), Vector2i(1040, 600)]:
		_resize(extent)
		for frame in 8: await process_frame
		game.shop_panel.main_scroll.scroll_vertical = 0
		await _capture("shop_%dx%d.png" % [extent.x, extent.y])
		game.shop_panel._select("offer", 0)
		await _capture("shop_details_%dx%d.png" % [extent.x, extent.y])
	game.free()

func _resize(extent: Vector2i) -> void:
	root.content_scale_size = extent
	DisplayServer.window_set_size(extent)
	root.size = extent

func _capture(filename: String) -> void:
	var pointer := InputEventMouseMotion.new()
	pointer.position = Vector2(2, 2)
	root.push_input(pointer, true)
	for frame in 8: await process_frame
	await RenderingServer.frame_post_draw
	var path := ProjectSettings.globalize_path(output + filename)
	root.get_texture().get_image().save_png(path)
	print(path)
