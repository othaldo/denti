extends SceneTree
## GPU cost of a crowded late wave, group by group. The game runs inside one
## very large SubViewport (about 18 4K frames per frame), so fill cost
## dominates even on a fast GPU, as it does on integrated GPUs at 4K. Each
## group is hidden in turn. The crowded moment is frozen after it builds up,
## so every measurement draws the same frame.
##
## Needs VSync off (an override.cfg with display/window/vsync/vsync_mode=0):
##   godot --path . --rendering-driver opengl3 --script res://tools/benchmark_combat_gpu.gd

const RENDER_SIZE := Vector2i(16384, 9216)
const LOGICAL_SIZE := Vector2i(1280, 720)
const WARMUP_FRAMES := 20
const FRAMES := 90
const GROUPS := ["Arena", "Enemies", "EnemyProjectiles", "Projectiles", "ElementImpacts", "DamageNumbers", "Loot", "Player", "Items", "Relics", "HUD"]

var viewport: SubViewport
var game: Node2D
var lines: PackedStringArray = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var session: Node = root.get_node("GameSession")
	session.save_path = "user://combat_gpu_probe.json"
	session.resume_requested = false
	session.clear_run()
	Engine.max_fps = 0
	AudioServer.set_bus_mute(0, true)
	viewport = SubViewport.new()
	viewport.size = RENDER_SIZE
	viewport.size_2d_override = LOGICAL_SIZE
	viewport.size_2d_override_stretch = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	RenderingServer.viewport_set_measure_render_time(viewport.get_viewport_rid(), true)
	game = load("res://scenes/game/game.tscn").instantiate()
	viewport.add_child(game)
	current_scene = game
	seed(20261130)
	game.choice_panel.buttons[0].pressed.emit()
	if game.choice_panel.mode == &"starter": game.choice_panel.starter_selection.confirm_selection()
	game.player.stats.max_health = 1e9
	game.player.stats.health = 1e9
	game.wave.difficulty_id = &"hard"
	game.wave.current_wave = 18
	var loadout: Array[Dictionary] = [{"id": "trinity_brush", "tier": 4}, {"id": "water_jet", "tier": 4}, {"id": "water_jet", "tier": 4}, {"id": "magic_toothbrush", "tier": 4}]
	game.player.loadout.restore(loadout)
	for item in ShopController.CATALOG:
		if item.weapon_data == null and item.rarity_tier <= 2 and item.effect_kind in [&"chain", &"water_puddle", &"conductive_wet", &"splash", &"crit_beam", &"crit_burst"]:
			game.items.acquire(item)
	game.player.stats.damage_bonus = 40
	game.player.stats.attack_speed = 80
	game.player.stats.crit_chance = 0.35
	game._start_combat_wave()
	game.wave.remaining = 1e6
	var center: Vector2 = game.player.global_position
	for number in 140:
		var data: EnemyData = [WaveController.ACID_SPITTER, WaveController.PLAQUE, WaveController.BACTERIA][number % 3]
		game._create_enemy(data, center + Vector2.RIGHT.rotated(number * TAU / 140.0) * (240 + number % 6 * 60))
		var enemy: Enemy = game.get_node("Enemies").get_child(-1)
		enemy.health = 1e7
		enemy.max_health = 1e7
	for number in 400:
		game._spawn_loot(center + Vector2(-600 + number % 40 * 30, -330 + number / 40 * 66), &"xp" if number % 2 == 0 else &"coin", 1)
	# Let attacks, projectiles and effects build up.
	for frame in 120:
		await process_frame
	# Freeze the crowded moment: every measurement draws the same frame.
	game.process_mode = Node.PROCESS_MODE_DISABLED
	lines.append("late wave, %d enemies, %d enemy shots, %d player shots" % [game.get_node("Enemies").get_child_count(), game.get_node("EnemyProjectiles").get_child_count(), game.get_node("Projectiles").get_child_count()])
	var full_before := await _measure()
	lines.append("  %-18s %7.2f ms   draw calls %d" % ["everything", full_before, _draw_calls()])
	for group in GROUPS:
		var node := game.get_node_or_null(group)
		if node == null or not ("visible" in node):
			continue
		node.visible = false
		var without := await _measure()
		node.visible = true
		var full_after := await _measure()
		var full := (full_before + full_after) / 2.0
		lines.append("  - %-16s %7.2f ms  (%4.1f %%)" % [group, full - without, (full - without) / full * 100.0])
		full_before = full_after
	await _enemy_breakdown(full_before)
	print("\n".join(lines))
	session.clear_run()
	quit()


## Splits the enemy group: sprites, their own drawing and child effects, the
## shared shadows and telegraphs, and enemy shots that sit in the group.
func _enemy_breakdown(full: float) -> void:
	var enemies := game.get_node("Enemies") as CanvasItem
	var sprites: Array[CanvasItem] = []
	var bodies: Array[CanvasItem] = []
	var shots: Array[CanvasItem] = []
	for child in enemies.get_children():
		if child is Enemy:
			bodies.append(child)
			sprites.append(child.sprite)
		elif child is CanvasItem:
			shots.append(child)
	lines.append("  enemies: %d bodies, %d shots in the group" % [bodies.size(), shots.size()])
	for case in ["sprites", "bodies", "shots"]:
		var items: Array[CanvasItem] = {"sprites": sprites, "bodies": bodies, "shots": shots}[case]
		for item in items: item.visible = false
		var without := await _measure()
		for item in items: item.visible = true
		lines.append("  - enemy %-10s %7.2f ms  (%4.1f %%)" % [case, full - without, (full - without) / full * 100.0])
	# Shadows and telegraphs are drawn by the group node itself.
	var index := enemies as EnemySpatialIndex
	var shadow_count := index.shadow_batch.multimesh.visible_instance_count
	index.shadow_batch.multimesh.visible_instance_count = 0
	var without_shadows := await _measure()
	index.shadow_batch.multimesh.visible_instance_count = shadow_count
	lines.append("  - %-16s %7.2f ms  (%4.1f %%)  %d shadows" % ["enemy shadows", full - without_shadows, (full - without_shadows) / full * 100.0, shadow_count])
	var attackers := index.shadow_batch.attack_enemies.duplicate()
	index.shadow_batch.attack_enemies.clear()
	index.queue_redraw()
	var without_warnings := await _measure()
	index.shadow_batch.attack_enemies.assign(attackers)
	index.queue_redraw()
	lines.append("  - %-16s %7.2f ms  (%4.1f %%)  %d attackers" % ["enemy warnings", full - without_warnings, (full - without_warnings) / full * 100.0, attackers.size()])
	# Which telegraphs these are, and how much screen their quads cover.
	var kinds := {}
	for enemy: Enemy in attackers:
		var key := "%s/%s" % [EnemyData.SpecialAttack.keys()[enemy.active_special_attack], Enemy.SpecialPhase.keys()[enemy.special_phase]]
		kinds[key] = int(kinds.get(key, 0)) + 1
	lines.append("  attackers by attack/phase: %s" % kinds)
	if index.has_meta(WarningEffects.BATCH.META):
		var batch = index.get_meta(WarningEffects.BATCH.META)
		var area := 0.0
		var shapes := {}
		for slot in batch.count:
			var placement: Transform2D = batch.transforms[slot]
			area += placement.x.length() * placement.y.length() * 4.0
			var shape: int = int(batch.parameters[slot].r) % 8
			shapes[WarningEffects.BATCH.Shape.keys()[shape]] = int(shapes.get(WarningEffects.BATCH.Shape.keys()[shape], 0)) + 1
		lines.append("  telegraph quads: %d %s, %.1f screens of area per pass" % [batch.count, shapes, area / float(LOGICAL_SIZE.x * LOGICAL_SIZE.y)])
	var shadow_texture := index.shadow_batch.texture
	lines.append("  shadow texture %s" % (str(shadow_texture.get_size()) if shadow_texture != null else "none"))
	var sizes := {}
	for body in bodies:
		var texture: Texture2D = (body as Enemy).sprite.texture
		sizes[texture.resource_path.get_file()] = "%dx%d drawn %.0f px" % [texture.get_width(), texture.get_height(), texture.get_width() * (body as Enemy).sprite.scale.x]
	lines.append("  sprite sources: %s" % sizes)


func _measure() -> float:
	for frame in WARMUP_FRAMES:
		await process_frame
	var gpu := 0.0
	for frame in FRAMES:
		await process_frame
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(viewport.get_viewport_rid())
	return gpu / FRAMES


func _draw_calls() -> int:
	return int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
