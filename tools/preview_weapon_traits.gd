extends SceneTree

## Weapon picker: traits under the base values and the hover preview.
const OUTPUT := "res://docs/screenshots/weapon_traits/"
var menu: GameMenu

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://weapon_traits_preview.json"
	session.progression_path = "user://weapon_traits_preview_progression.cfg"
	session.load_progression()
	session.resume_requested = false
	session.selected_story_mode = false
	session.clear_run()
	RunStore.clear(session.save_path + ".setup.json")
	AudioServer.set_bus_mute(0, true)
	menu = load("res://scenes/ui/game_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	menu._new_game()
	menu._advance_setup()
	menu._advance_setup()
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	var picker: WeaponSelection = menu.setup_selector.weapon_selection if "weapon_selection" in menu.setup_selector else null
	if picker == null:
		for node in menu.find_children("*", "WeaponSelection", true, false): picker = node
	for extent in [Vector2i(1280, 720), Vector2i(1040, 600), Vector2i(1920, 1080), Vector2i(720, 1280)]:
		root.content_scale_size = extent
		root.size = extent
		DisplayServer.window_set_size(extent)
		for id in [&"teething_knuckle", &"floss_whip", &"gold_tooth_dispenser"]:
			for index in picker.options.size():
				if picker.options[index].id == id: picker.select_weapon(index, false)
			await _capture("%s_%dx%d.png" % [id, extent.x, extent.y])
	root.content_scale_size = Vector2i(1280, 720)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(root.size)
	picker.select_weapon(0, false)
	picker._hover(3)
	await _capture("hover.png")
	check_overflow(picker)
	session.clear_run()
	RunStore.clear(session.save_path + ".setup.json")
	quit()

func check_overflow(picker: WeaponSelection) -> void:
	for weapon_index in picker.options.size():
		picker._hover(weapon_index)
		var bottom := picker.effect_label.position.y + picker.effect_label.size.y
		if picker.effect_label.visible and bottom > picker.preview.size.y + 1.0:
			print("OVERFLOW ", picker.options[weapon_index].id, " ", bottom, " > ", picker.preview.size.y)
	picker._hover(-1)
	print("overflow check done")

func _capture(file: String) -> void:
	for frame in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUTPUT + file)
