class_name RunSnapshot
extends RefCounted


static func capture(game) -> Dictionary:
	var enemies_data: Array[Dictionary] = []
	var enemy_indices: Dictionary = {}
	for enemy: Enemy in game.get_node("Enemies").get_children():
		if enemy.is_queued_for_deletion() or enemy.death_resolved and not enemy.data.is_boss:
			continue
		enemy_indices[enemy.get_instance_id()] = enemies_data.size()
		var state := enemy.save_state()
		if enemy.has_meta(&"summoned"):
			state["summoned"] = true
		enemies_data.append(state)
	for enemy: Enemy in game.get_node("Enemies").get_children():
		if enemy_indices.has(enemy.get_instance_id()) and enemy.data.is_boss_objective:
			enemies_data[enemy_indices[enemy.get_instance_id()]]["boss_objective_owner"] = enemy_indices.get(enemy.boss_objective_owner.get_instance_id(), -1) if is_instance_valid(enemy.boss_objective_owner) else -1
			enemies_data[enemy_indices[enemy.get_instance_id()]]["boss_objective_slot"] = enemy.boss_objective_slot
	var weapon_runtime: Array[Dictionary] = []
	var player_projectiles: Array[Dictionary] = []
	for projectile in game.get_node("Projectiles").get_children():
		if projectile is WeaponProjectile and not projectile.is_queued_for_deletion():
			player_projectiles.append(projectile.save_state(enemy_indices))
	for weapon: WeaponInstance in game.player.loadout.equipped():
		weapon_runtime.append({"cooldown": weapon.cooldown, "focus_hits": weapon.focus_hits,
			"crit_cycle_progress": weapon.crit_cycle_progress,
			"focus_time": weapon.focus_time, "focus_target": enemy_indices.get(weapon.focus_target_id, -1),
			"motion": weapon.save_motion(enemy_indices)})
	var loot_data: Array[Dictionary] = []
	for drop: Loot in game.get_node("Loot").get_children():
		if drop.is_queued_for_deletion():
			continue
		loot_data.append({"position": SnapshotValues.vector_data(drop.position), "kind": str(drop.kind), "amount": drop.amount, "reward_id": str(drop.reward_id), "reward_data": drop.reward_data.duplicate(true)})
	var acid_data: Array[Dictionary] = []
	for projectile: AcidProjectile in game.get_node("EnemyProjectiles").get_children():
		if projectile.is_queued_for_deletion():
			continue
		acid_data.append({"position": SnapshotValues.vector_data(projectile.position), "direction": SnapshotValues.vector_data(projectile.direction), "speed": projectile.speed, "damage": projectile.damage, "lifetime": projectile.lifetime, "color": projectile.projectile_color.to_html(), "hit_radius": projectile.hit_radius, "visual_radius": projectile.visual_radius, "inflicted_statuses": projectile.inflicted_statuses.duplicate(true)})
	var presentation: Dictionary = game.player.expressions.save_data()
	presentation["facing"] = game.player.locomotion.facing
	var result := {
		"base_victory": game.base_victory,
		"weapon_mastery": game.weapon_mastery.save_data(),
		"meta_progress": game.meta_progress.save_data(),
		"new_fusion_discoveries": game.new_fusion_discoveries.duplicate(),
		"player": {"position": SnapshotValues.vector_data(game.player.position), "stats": game.player.stats.to_save_data(), "class_state": game.player.stats.class_save_data(), "hurt_time": game.player.hurt_time, "dodge_time": game.player.dodge_time, "presentation": presentation, "status_effects": game.player.status_effects.save_data()},
		"xp": game.xp, "xp_goal": game.xp_goal, "level": game.level, "coins": game.coins,
		"weapons": game.player.loadout.save_data(), "starter_pending": game.starter_pending,
		"starter_preview": str(game.choice_panel.starter_selection.selected_id) if game.starter_pending else "",
		"weapon_runtime": weapon_runtime,
		"player_projectiles": player_projectiles,
		"items": game.items.save_data(),
		"talents": game.talents.save_data(),
		"class_combat": game.player.class_combat.save_data(enemy_indices).merged({"trails": game.player.dash_cut.save_data(enemy_indices), "molar": game.player.molar_skills.save_data(), "assassin": game.player.assassin_skills.save_data(), "modules": game.player.save_skill_modules(enemy_indices)}),
		"poison_build": game.items.effect_context.poison_build.save_data(enemy_indices),
		"relics": game.relics.save_data(),
		"telemetry": game.telemetry.save_data(),
		"journal": game.journal.save_data(),
		"rewards": game.rewards.save_data(),
		"story": game.story.save_data(),
		"arena_seed": game.arena.layout_seed,
		"enemies": enemies_data, "loot": loot_data, "acid": acid_data,
		"wave_spawner": game.wave_spawner.save_data(),
		"shop": game.in_shop,
		"collecting_wave_loot": game.collecting_wave_loot,
		"upgrades": game.save_reward_choices(), "boss_pending": game.boss_pending,
	}
	result.merge(game.wave.save_state())
	result.player["dash"] = game.player.dash.save_data()
	result.merge(game.shop.save_state())
	return result



static func restore(game, saved: Dictionary) -> void:
	saved = RunSaveData.normalize(saved)
	if saved.is_empty():
		return
	game.element_impacts.clear()
	if game.death_pops != null: game.death_pops.clear()
	# An unconfirmed fusion is only a preview; resume uses the saved ingredients.
	game.weapon_fusion_panel.hide()
	game.weapon_fusion_panel.plan = null
	game.weapon_enchantment_panel.hide()
	game.talent_panel.hide()
	game.run_flow.enter(RunFlow.Phase.COMBAT)
	var wave: WaveController = game.wave
	var player: Player = game.player
	var shop: ShopController = game.shop
	game.story.restore(saved.get("story", {}))
	game.session.selected_story_mode = game.story.enabled
	game.arena.layout_seed = int(saved.get("arena_seed", 1))
	game.arena.set_story_chapter(StoryCatalog.chapter(game.story.chapter_index) if game.story.enabled else null)
	wave.restore_state(saved, game.story.enabled)
	if not game.story.enabled:
		game.arena.set_free_run_wave(wave.current_wave)
	game.base_victory = bool(saved.get("base_victory", wave.endless_enabled))
	game.weapon_mastery.restore(saved.get("weapon_mastery", {}))
	var meta: Variant = saved.get("meta_progress", {})
	game.meta_progress.restore(meta if meta is Dictionary else {})
	game.new_fusion_discoveries.assign(saved.get("new_fusion_discoveries", []))
	if game.mastery_notice != null: game.mastery_notice.hide()
	var player_data: Dictionary = saved.get("player", {})
	player.position = SnapshotValues.read_vector(player_data.get("position", [640.0, 360.0]))
	player.stats.load_save_data(player_data.get("stats", {}), player_data.get("class_state", {}))
	player.dash.config = player.stats.class_data.dash_config()
	player.hurt_time = maxf(float(player_data.get("hurt_time", 0.0)), 0.0)
	player.dodge_time = clampf(float(player_data.get("dodge_time", 0.0)), 0.0, Player.DODGE_IFRAMES)
	var presentation: Dictionary = player_data.get("presentation", {})
	player.expressions.restore(presentation)
	player.locomotion.restore_facing(presentation.get("facing"))
	player.status_effects.restore(player_data.get("status_effects", {}))
	player.dash.restore(player_data.get("dash", {}))
	game.xp = maxi(int(saved.get("xp", 0)), 0)
	game.xp_goal = maxi(int(saved.get("xp_goal", 5)), 1)
	game.level = maxi(int(saved.get("level", 1)), 1)
	game.coins = maxi(int(saved.get("coins", 0)), 0)
	if saved.has("weapons"):
		# A lowered class/challenge limit never silently deletes owned equipment.
		player.loadout.restore(saved.get("weapons", []), false)
		# Existing saves with a successfully fused weapon also earn its encyclopedia entry.
		for weapon in player.loadout.equipped():
			for recipe in WeaponEvolutions.ALL:
				if weapon.data.id == recipe.result.id:
					game.get_node("/root/GameSession").discover_fusion(recipe.id)
	else:
		player.loadout.acquire(WeaponCatalog.by_id(&"magic_toothbrush"))
		for id_value in saved.get("owned_weapons", []):
			var old_id := StringName(str(id_value))
			var mapped_id := &"floss_whip" if old_id == &"floss" else (&"turbo_drill" if old_id == &"drill" else old_id)
			var old_weapon := WeaponCatalog.by_id(mapped_id)
			if old_weapon != null:
				player.loadout.acquire(old_weapon)
	game.items.restore(saved.get("items", {}))
	game.talents.restore(saved.get("talents", {}))
	game._sync_talents()
	game.relics.restore(saved.get("relics", {}))
	game.rewards.restore(saved.get("rewards", {}))
	game.rewards.weapon_upgrades.validate(player.loadout, game.coins, wave.current_wave)
	for entry in saved.get("enemies", []):
		var enemy_data := _enemy_from_path(str(entry.get("type", "")))
		if enemy_data == null:
			continue
		var saved_base_speed := float(entry.get("spawn_base_speed", enemy_data.move_speed))
		game._create_enemy(enemy_data, SnapshotValues.read_vector(entry.get("position", [0.0, 0.0])), bool(entry.get("treasure_carrier", false)), saved_base_speed, bool(entry.get("summoned", false)))
		var enemy: Enemy = game.get_node("Enemies").get_child(-1)
		enemy.restore_state(entry, bool(saved.get("boss_pending", false)))
	var loaded_enemies: Array[Node] = game.get_node("Enemies").get_children()
	var saved_enemies: Array = saved.get("enemies", [])
	for index in mini(loaded_enemies.size(), saved_enemies.size()):
		var enemy: Enemy = loaded_enemies[index]
		if not enemy.data.is_boss_objective: continue
		var owner_index := int(saved_enemies[index].get("boss_objective_owner", -1))
		if owner_index >= 0 and owner_index < loaded_enemies.size():
			var owner: Enemy = loaded_enemies[owner_index]
			if owner.acid_king_encounter != null and owner.acid_king_encounter.companion != null and enemy.acid_collector != null:
				owner.acid_king_encounter.companion.bind(enemy)
				continue
			if owner.caramel_encounter != null and owner.caramel_encounter.bodyguard != null and enemy.caramel_enforcer != null:
				owner.caramel_encounter.bodyguard.bind(enemy)
				continue
			if owner.caramel_encounter != null and owner.caramel_encounter.overload != null:
				enemy.boss_objective_slot = int(saved_enemies[index].get("boss_objective_slot", -1))
				owner.caramel_encounter.overload.bind_pylon(enemy)
				continue
			if owner.crown_court_encounter != null and owner.crown_court_encounter.retinue != null and enemy.imperial_vassal != null:
				enemy.boss_objective_slot = int(saved_enemies[index].get("boss_objective_slot", -1))
				owner.crown_court_encounter.retinue.bind(enemy)
				continue
		enemy.queue_free()
	EnemyTether.relink(game.get_node("Enemies").get_children())
	game.wave_spawner.restore(saved.get("wave_spawner", {}))
	var runtime: Array = saved.get("weapon_runtime", [])
	var weapons := player.loadout.equipped()
	var restored_enemies: Array[Node] = game.get_node("Enemies").get_children()
	player.class_combat.restore(saved.get("class_combat", {}), restored_enemies)
	player.dash_cut.restore(saved.get("class_combat", {}).get("trails", []), restored_enemies)
	player.molar_skills.restore(saved.get("class_combat", {}).get("molar", {}))
	player.assassin_skills.restore(saved.get("class_combat", {}).get("assassin", {}))
	player.restore_skill_modules(saved.get("class_combat", {}).get("modules", {}), restored_enemies)
	game.items.effect_context.poison_build.restore(saved.get("poison_build", {}), restored_enemies)
	var projectiles := game.get_node("Projectiles") as PlayerProjectilePool
	for entry in saved.get("player_projectiles", []):
		if not entry is Dictionary:
			continue
		var data := WeaponCatalog.by_id(StringName(entry.get("id", "")))
		if data != null:
			data = WeaponRolls.resolve(data, entry.get("rolls", {}), entry.get("upgrades", {}))
			var projectile := projectiles.acquire(data, clampi(entry.get("tier", 1), 1, 4))
			projectile.restore_state(entry, game.items, restored_enemies, data)
	# Historic in-flight combinations can differ from the current equipment.
	# Restore those first, then keep the equipped styles ready before unpausing.
	projectiles.prepare_skins(weapons)
	for index in mini(runtime.size(), weapons.size()):
		if not runtime[index] is Dictionary:
			continue
		var entry: Dictionary = runtime[index]
		var weapon := weapons[index]
		weapon.cooldown = clampf(float(entry.get("cooldown", 0.0)), 0.0, 30.0)
		weapon.crit_cycle_progress = clampi(int(entry.get("crit_cycle_progress", 0)), 0, maxi(weapon.data.crit_cycle - 1, 0))
		weapon.restore_motion(entry.get("motion", {}), restored_enemies)
		var target_index := int(entry.get("focus_target", -1))
		if target_index >= 0 and target_index < restored_enemies.size():
			weapon.focus_target_id = restored_enemies[target_index].get_instance_id()
			weapon.focus_hits = clampi(int(entry.get("focus_hits", 0)), 0, 1000)
			weapon.focus_time = clampf(float(entry.get("focus_time", 0.0)), 0.0, 30.0)
	for entry in saved.get("loot", []):
		var kind := StringName(str(entry.get("kind", "xp")))
		if kind == &"xp" or kind == &"coin" or kind == &"mint" or kind == &"chest" and (ShopController.by_id(StringName(str(entry.get("reward_id", "")))) != null or not WeaponAffixes.sanitize_chest(entry.get("reward_data", {})).is_empty()):
			game._spawn_loot(SnapshotValues.read_vector(entry.get("position", [0.0, 0.0])), kind, maxi(int(entry.get("amount", 1)), 1), StringName(str(entry.get("reward_id", ""))), entry.get("reward_data", {}))
	for entry in saved.get("acid", []):
		var projectile := EnemyProjectilePatterns.acquire(game.get_node("EnemyProjectiles"))
		projectile.launch(SnapshotValues.read_vector(entry.get("position", [0.0, 0.0])), SnapshotValues.read_vector(entry.get("direction", [1.0, 0.0])), float(entry.get("speed", 290.0)), float(entry.get("damage", 8.0)), player, Color(str(entry.get("color", "87e021"))), float(entry.get("hit_radius", 21.0)), float(entry.get("visual_radius", 9.0)), DentiStatus.sanitize_attacks(entry.get("inflicted_statuses", [])))
		projectile.lifetime = float(entry.get("lifetime", 2.2))
	shop.restore_state(saved, wave.current_wave)
	game.in_shop = bool(saved.get("shop", false))
	game.boss_pending = bool(saved.get("boss_pending", false))
	game.starter_pending = bool(saved.get("starter_pending", false))
	game.telemetry.restore(saved.get("telemetry", {}), wave.current_wave)
	game.journal.restore(saved.get("journal", {}))
	if game.telemetry.current_profile_id == &"":
		game.telemetry.current_profile_id = wave.current_profile_id
	game.restore_intermission(saved)


static func _enemy_from_path(path: String) -> EnemyData:
	return EnemyCatalog.by_path(path)
