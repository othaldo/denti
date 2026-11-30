extends SceneTree
## Diagnostic: how much load a Hüter shield takes from a steady stream of
## plaque biters from the front. Prints blocks, breaks and peak load per
## variant: with or without the shield's own strikes, standing or dashing.
## Usage: Godot --headless --path . --script res://tools/probe_guardian_load.gd

const SECONDS := 30.0
const SPAWN_EVERY := 0.4

var game: Node2D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://probe_guardian.json"
	session.progression_path = "user://probe_guardian.cfg"
	session.clear_run()
	session.pending_start_class_id = &"guardian"
	session.pending_start_weapon_id = &"enamel_shield"
	AudioServer.set_bus_mute(0, true)
	game = load("res://scenes/game/game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	for frame in 5: await process_frame
	game.wave.set_process(false)
	game.wave.active = true
	for variant in [["strikes on", true, 0.0], ["strikes off", false, 0.0], ["strikes on, dash every 3 s", true, 3.0]]:
		await _measure(variant[0], variant[1], variant[2])
	quit()


func _measure(label: String, strikes: bool, dash_every: float) -> void:
	for enemy in game.get_node("Enemies").get_children(): enemy.free()
	var player: Player = game.player
	player.loadout.restore([{"id": "enamel_shield", "tier": 1}], false)
	player.stats.health = player.stats.max_health
	player.locomotion.facing = DentiLocomotion.Heading.EAST
	var guard: GuardianSkills = player.skill_module(&"guardian")
	guard.reset_wave()
	for weapon in player.loadout.equipped(): weapon.set_physics_process(strikes)
	var origin := player.global_position
	var peak := 0.0
	var spawn := 0.0
	var dash := dash_every
	var elapsed := 0.0
	var start_health := player.stats.health
	var damage_taken := 0.0
	while elapsed < SECONDS:
		await physics_frame
		var delta := 1.0 / float(Engine.physics_ticks_per_second)
		elapsed += delta
		player.global_position = origin
		player.locomotion.facing = DentiLocomotion.Heading.EAST
		player.stats.health = maxf(player.stats.health, 1.0)
		spawn -= delta
		if spawn <= 0.0:
			spawn = SPAWN_EVERY
			game._create_enemy(WaveController.PLAQUE, origin + Vector2.RIGHT.rotated(randf_range(-0.6, 0.6)) * 320.0)
		if dash_every > 0.0:
			dash -= delta
			if dash <= 0.0:
				dash = dash_every
				guard.on_dash_ended(origin, origin)
		for section in guard.sections:
			peak = maxf(peak, float(section.load) / maxf(float(section.strength), 0.001))
		if player.stats.health < start_health:
			damage_taken += start_health - player.stats.health
			player.stats.health = start_health
	print("%-28s blocks %3d  breaks %2d  peak load %3d %%  damage taken %5.1f  strength %d" % [label, guard.blocked_hits, guard.breaks, roundi(peak * 100.0), damage_taken, roundi(guard.strength())])
