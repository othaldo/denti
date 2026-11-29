extends "res://tests/support/test_runtime.gd"
## Native preview: Achievements cards with kill ranks, the finish choice and
## all four finishes on held weapons.

const OUTPUT := "res://docs/screenshots/weapon_kill_ranks/"
var menu: GameMenu


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var session := root.get_node("GameSession")
	session.save_path = "user://kill_rank_preview_run.json"
	session.progression_path = "user://kill_rank_preview_progression.cfg"
	DirAccess.remove_absolute(session.progression_path)
	session.load_progression()
	session.clear_run()
	RunStore.clear(session.save_path + ".setup.json")
	session.add_weapon_kills({"magic_toothbrush": 820, "turbo_drill": 12400, "floss_whip": 3100, "water_jet": 52000, "crown_launcher": 140})
	session.record_weapon_mastery(&"turbo_drill", 7)
	session.reduced_ui_motion = true
	AudioServer.set_bus_mute(0, true)
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	await _finishes()
	menu = load("res://scenes/ui/game_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	for extent in [Vector2i(1280, 720), Vector2i(360, 640)]:
		root.content_scale_size = extent
		root.size = extent
		DisplayServer.window_set_size(extent)
		menu._show_home()
		menu.actions[&"achievements"].pressed.emit()
		menu.achievements_page.show_tab(&"weapons")
		await _capture("overview_%dx%d.png" % [extent.x, extent.y])
		menu.achievements_view.cards[1].pressed.emit()
		await _capture("details_%dx%d.png" % [extent.x, extent.y])
		menu.achievement_details.dismiss()
	session.clear_run()
	DirAccess.remove_absolute(session.progression_path)
	print("PASS kill rank preview")
	finish()


func _finishes() -> void:
	root.content_scale_size = Vector2i(900, 300)
	root.size = Vector2i(900, 300)
	DisplayServer.window_set_size(root.size)
	var stage := Node2D.new()
	root.add_child(stage)
	var background := ColorRect.new()
	background.color = Color(0.2, 0.13, 0.22)
	background.size = Vector2(900, 300)
	stage.add_child(background)
	var weapons := [&"turbo_drill", &"magic_toothbrush", &"crown_launcher"]
	var finishes: Array[StringName] = [&"", &"polish", &"pearl", &"gold", &"halo"]
	for row in weapons.size():
		var data := WeaponCatalog.by_id(weapons[row])
		for column in finishes.size():
			var sprite := Sprite2D.new()
			sprite.texture = data.held_texture()
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			var scale := 80.0 / maxf(sprite.texture.get_width(), sprite.texture.get_height())
			sprite.scale = Vector2.ONE * scale
			sprite.position = Vector2(90 + column * 180, 55 + row * 95)
			sprite.material = WeaponFinishes.material(finishes[column])
			stage.add_child(sprite)
	for index in 3:
		await _capture("finishes_%d.png" % index, 35)
	stage.queue_free()


func _capture(filename: String, frames: int = 12) -> void:
	for frame in frames: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUTPUT + filename)
