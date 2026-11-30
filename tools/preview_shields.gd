extends SceneTree
## Renders the Hüter with two shields at rest, mid-bash and with one broken
## section, to .godot/shield_preview/*.png. One enemy is stunned to show its marker.

const OUTPUT := "res://.godot/shield_preview/"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	var session: Node = root.get_node("GameSession")
	session.save_path = OUTPUT + "run.json"
	session.progression_path = OUTPUT + "progression.cfg"
	session.reduced_ui_motion = true
	session.resume_requested = false
	session.clear_run()
	session.pending_start_class_id = &"guardian"
	session.pending_start_weapon_id = &"enamel_shield"
	AudioServer.set_bus_mute(0, true)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	root.size = Vector2i(1280, 720)
	var game: Node2D = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	for frame in 5: await process_frame
	game.wave.set_process(false)
	game.wave.active = true
	var player: Player = game.player
	player.loadout.restore([{"id": "enamel_shield", "tier": 1}, {"id": "tartar_spike_shield", "tier": 1}], false)
	var origin: Vector2 = player.global_position
	for index in 3:
		game._create_enemy(WaveController.PLAQUE, origin + Vector2(95, -45 + index * 45))
	for enemy in game.get_node("Enemies").get_children():
		enemy.set_simulation_enabled(false)
		enemy.health = 10000
		enemy.max_health = 10000
	player.locomotion.facing = DentiLocomotion.Heading.EAST
	player.locomotion._refresh_heading()
	for weapon in player.loadout.equipped(): weapon.set_physics_process(false)
	for frame in 3: await process_frame
	await _shot("rest")
	var first: Enemy = game.get_node("Enemies").get_child(0)
	first.apply_stun(5.0)
	for weapon in player.loadout.equipped():
		weapon.cooldown = 0.0
		weapon.engagement_pending = false
		weapon._bash_when_ready()
		weapon.attack_time = weapon.attack_duration * 0.5
		weapon.update_visual()
		weapon.queue_redraw()
	await _shot("bash")
	# Hüter sections: one shield broken leaves a grey gap on its side.
	var guard: GuardianSkills = player.skill_module(&"guardian")
	if guard != null:
		guard.advance(1.0 / 60.0)
		guard.sections[0].load = float(guard.sections[0].strength) * 0.9
		guard.sections[1].broken = 2.0
		guard.sections[1].length = 3.0
		guard.advance(0.0)
		for weapon in player.loadout.equipped():
			weapon.attack_time = 0.0
			weapon.update_visual()
		guard.queue_redraw()
		await _shot("gap")
	quit()


func _shot(name: String) -> void:
	for frame in 2: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUTPUT + name + ".png"))
