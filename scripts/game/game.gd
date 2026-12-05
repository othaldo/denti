extends Node2D

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/enemy.tscn")
const LOOT_SCENE: PackedScene = preload("res://scenes/game/loot.tscn")
const DAMAGE_NUMBER_SCENE: PackedScene = preload("res://scenes/ui/damage_number.tscn")
const BLOCK_FEEDBACK_GAP_MS := 400
const RUN_SNAPSHOT: Script = preload("res://scripts/systems/run_snapshot.gd")
const SPAWN_PADDING := 32.0
const NEAR_SPAWN_LAST_WAVE := 4
const MAX_ACTIVE_ENEMIES := 110
## Loot chance of enemies a nest spawned (see _on_enemy_spawn_requested).
const SUMMON_REWARD_FACTOR := 0.3
const MAX_DAMAGE_NUMBERS := 120
const MAX_ECONOMY_DAMAGE_NUMBERS := 40
const MAX_FEW_DAMAGE_NUMBERS := 16
const UPGRADES: Array[UpgradeData] = [
	preload("res://data/upgrades/bisskraft.tres"),
	preload("res://data/upgrades/nahschaden.tres"),
	preload("res://data/upgrades/fernschaden.tres"),
	preload("res://data/upgrades/haerte.tres"),
	preload("res://data/upgrades/schmelz.tres"),
	preload("res://data/upgrades/putzeifer.tres"),
	preload("res://data/upgrades/bewegung.tres"),
	preload("res://data/upgrades/speichel.tres"),
	preload("res://data/upgrades/glanz.tres"),
	preload("res://data/upgrades/zahnglueck.tres"),
	preload("res://data/upgrades/zahnflutsch.tres"),
	preload("res://data/upgrades/wurzelkraft.tres"),
	preload("res://data/upgrades/honorar.tres"),
]

@onready var player: Player = $Player
@onready var arena: DentiArena = $Arena
@onready var element_impacts: ElementImpactBatch = $ElementImpacts
var death_pops: EnemyDeathPops
@onready var wave: WaveController = $WaveController
@onready var shop: ShopController = $ShopController
@onready var items: ItemInventory = $Items
@onready var relics: RelicInventory = $Relics
@onready var music: MusicController = $Music
@onready var sound: SoundController = $Sound
@onready var hud: GameHUD = $HUD
@onready var mobile_controls: MobileControls = $MobileControls/Root
@onready var choice_panel: ChoicePanel = $ChoicePanel
@onready var shop_panel: ShopPanel = $ShopPanel
@onready var game_menu: GameMenu = $GameMenu
@onready var session: Node = get_node("/root/GameSession")

var run_flow := RunFlow.new()
var talents := TalentProgression.new()
var talent_panel: TalentPanel

var xp: int = 0
var xp_goal: int = 5
var level: int = 1
var coins: int = 0
# Compatibility accessor: the phase is the only stored source of truth.
var ended: bool:
	get: return run_flow.phase == RunFlow.Phase.ENDED
	set(value): run_flow.set_phase_flag(RunFlow.Phase.ENDED, value)
var base_victory: bool = false
var weapon_mastery := RunWeaponMastery.new()
var meta_progress := RunMetaProgress.new()
var achievement_tracker := RunAchievementTracker.new(meta_progress)
## Synergy item systems (docs/ITEM_SYNERGY_EXPANSION.md).
var synergies: SynergyItems
var new_fusion_discoveries: Array[String] = []
var mastery_notice: WeaponMasteryNotice
# Compatibility accessor: the phase is the only stored source of truth.
var in_shop: bool:
	get: return run_flow.phase == RunFlow.Phase.SHOP
	set(value): run_flow.set_phase_flag(RunFlow.Phase.SHOP, value)
# Compatibility accessor: the phase is the only stored source of truth.
var starter_pending: bool:
	get: return run_flow.phase == RunFlow.Phase.STARTER
	set(value): run_flow.set_phase_flag(RunFlow.Phase.STARTER, value)
var boss: Enemy
# Compatibility accessor: the phase is the only stored source of truth.
var boss_pending: bool:
	get: return run_flow.phase == RunFlow.Phase.BOSS_OVERTIME
	set(value): run_flow.set_phase_flag(RunFlow.Phase.BOSS_OVERTIME, value)
# Compatibility accessor: the phase is the only stored source of truth.
var collecting_wave_loot: bool:
	get: return run_flow.phase == RunFlow.Phase.COLLECTING
	set(value): run_flow.set_phase_flag(RunFlow.Phase.COLLECTING, value)
var wave_loot_remaining: int = 0
var autosave_timer: float = 0.0
var behaviour_sample_timer: float = 0.0
const BEHAVIOUR_SAMPLE_SECONDS := 0.25
var camera_shake_time: float = 0.0
var hud_refresh_time: float = 0.0
## Last "Block" message, so dense hordes do not stack the word.
var block_feedback_ms: int = -1000
var telemetry := RunTelemetry.new()
var journal := RunJournal.new()
var rewards := PostWaveRewards.new()
var weapon_chest_panel: WeaponChestPanel
var weapon_enchantment_panel: WeaponEnchantmentPanel
var weapon_fusion_panel: WeaponFusionPanel
var story := StoryProgress.new()
var story_controller := StoryRunController.new()
var story_dialogue: StoryDialogue
var story_travel: StoryTravel
var hub: PostWaveHub
var wave_spawner: WaveSpawner


func _enter_tree() -> void:
	var run: Node = get_node("/root/GameSession")
	if not run.resume_requested:
		talents.enabled = run.pending_talent_run
		rewards.hub_enabled = talents.enabled and run.pending_post_wave_hub
		var profile := ClassCatalog.by_id(run.pending_start_class_id)
		if profile != null and profile != ClassCatalog.DEFAULT and run.class_unlocked(profile.id):
			get_node("Player/Stats").begin_class(profile)
	run.pending_start_class_id = ClassCatalog.DEFAULT.id
	run.pending_talent_run = false
	run.pending_post_wave_hub = false
	if run.test_scenario_id != &"":
		var preset := TestArenaCatalog.by_id(run.test_scenario_id)
		if preset != null and preset.class_id != &"" and ClassCatalog.by_id(preset.class_id) != null:
			get_node("Player/Stats").begin_class(ClassCatalog.by_id(preset.class_id))
		if preset != null and preset.diagnostic != TestArenaData.Diagnostic.NONE:
			CombatDiagnostics.configure(self, preset)


func _ready() -> void:
	var pause_key := PauseKey.new(self)
	add_child(pause_key)
	move_child(pause_key, 0)
	element_impacts.attach_burst_layer($EnemyProjectiles)
	death_pops = EnemyDeathPops.new()
	death_pops.name = "DeathPops"
	death_pops.economy = session.economy_graphics()
	SkillPuffs.economy = death_pops.economy
	add_child(death_pops)
	# Same z as enemy bodies; sibling order draws the pops above them.
	move_child(death_pops, $Enemies.get_index() + 1)
	session.graphics_changed.connect(_on_graphics_changed)
	hud.bind_mobile_controls(mobile_controls)
	randomize()
	session.begin_graphics_run()
	get_node("/root/GameInput").controller_disconnected.connect(_on_controller_disconnected)
	story_dialogue = StoryDialogue.new()
	add_child(story_dialogue)
	story_dialogue.advance_requested.connect(_on_story_advance)
	story_travel = StoryTravel.new()
	add_child(story_travel)
	story_travel.arrived.connect(_on_story_arrived)
	story_travel.finished.connect(_on_story_travel_finished)
	story_travel.reveal_finished.connect(_save_run)
	story_controller.configure(story, story_dialogue, story_travel, arena, player)
	story_controller.presenting.connect(_present_story)
	story_controller.finished.connect(_finish_story)
	story_controller.save_requested.connect(_save_run)
	wave.difficulty_id = session.selected_difficulty_id
	wave.enemy_requested.connect(_spawn_enemy)
	wave.boss_requested.connect(_spawn_enemy)
	wave.horde_requested.connect(_spawn_horde)
	wave_spawner = WaveSpawner.new()
	wave_spawner.name = "WaveSpawner"
	wave_spawner.game = self
	add_child(wave_spawner)
	move_child(wave_spawner, $Enemies.get_index())
	wave.event_requested.connect(wave_spawner.spawn_event)
	wave.pack_requested.connect(_spawn_pack)
	wave.elite_requested.connect(_spawn_elite)
	wave.loot_goblin_requested.connect(_spawn_loot_goblin)
	wave.wave_finished.connect(_on_wave_finished)
	player.stats.died.connect(_on_player_died)
	player.stats.root_capacity_changed.connect(_on_root_capacity_changed)
	player.stats.damage_taken.connect(_record_player_damage)
	player.dash.started.connect(telemetry.record_dash)
	player.dash.contacted.connect(telemetry.record_dash_contact)
	achievement_tracker.bind_player(player, items)
	talent_panel = TalentPanel.new()
	add_child(talent_panel)
	talent_panel.talent_requested.connect(_on_talent_requested)
	talent_panel.undo_requested.connect(_on_talent_undo)
	talent_panel.completed.connect(_on_talents_completed)
	talent_panel.cursor_changed.connect(_save_run)
	hub = PostWaveHub.new()
	hub.name = "PostWaveHub"
	add_child(hub)
	hub.next_requested.connect(_on_hub_next)
	hub.shop_requested.connect(_on_hub_shop)
	hub.talents_requested.connect(_on_hub_talents)
	hub.enchant_requested.connect(_on_hub_enchant)
	player.stats.shield_blocked.connect(items.on_shield_blocked)
	player.stats.shield_blocked.connect(relics.on_shield_blocked)
	player.dash.started.connect(relics.on_dash_started)
	synergies = SynergyItems.new()
	synergies.name = "Synergies"
	add_child(synergies)
	player.dash.started.connect(synergies.on_dash_started)
	player.dash_finished.connect(synergies.on_dash_ended)
	player.stats.healed.connect(items.on_healed)
	player.stats.healed.connect(telemetry.record_healing)
	player.stats.dodged.connect(items.on_player_dodged)
	player.stats.dodged.connect(telemetry.record_dodge)
	player.hit_attempted.connect(telemetry.record_hit_attempt)
	player.stats.status_damage_taken.connect(_on_status_damage_taken)
	player.status_effects.applied.connect(_on_status_applied)
	player.attack_performed.connect(sound.play_attack)
	player.damaged.connect(_on_player_damaged)
	player.damaged.connect(items.on_player_hurt)
	player.hit_blocked.connect(_on_player_blocked)
	player.growth_gained.connect(_on_weapon_growth)
	player.bonus_loot.connect(func(at: Vector2, kind: StringName, amount: int) -> void: _spawn_loot(at, kind, items.coin_drop_value(amount) if kind == &"coin" else amount))
	var guardian := player.skill_module(&"guardian") as GuardianSkills
	if guardian != null: guardian.guard_broken.connect(_on_guard_broken)
	items.feedback.connect(_show_item_feedback)
	items.enchantment_support.connect(telemetry.record_enchantment_support)
	relics.feedback.connect(_show_item_feedback)
	choice_panel.upgrade_chosen.connect(_on_upgrade_chosen)
	choice_panel.level_reroll_requested.connect(_on_level_reroll)
	choice_panel.relic_reroll_requested.connect(_on_relic_reroll)
	choice_panel.chest_resolved.connect(_on_chest_resolved)
	weapon_chest_panel = WeaponChestPanel.new()
	weapon_chest_panel.name = "WeaponChestPanel"
	add_child(weapon_chest_panel)
	weapon_chest_panel.chosen.connect(_on_affix_chosen)
	weapon_chest_panel.scrapped.connect(_on_affix_scrapped)
	weapon_chest_panel.selection_changed.connect(_save_run)
	weapon_enchantment_panel = WeaponEnchantmentPanel.new()
	add_child(weapon_enchantment_panel)
	weapon_enchantment_panel.upgrade_requested.connect(_on_weapon_upgrade_requested)
	weapon_enchantment_panel.ascension_requested.connect(_on_weapon_ascension_requested)
	weapon_enchantment_panel.undo_requested.connect(_on_weapon_upgrade_undo)
	weapon_enchantment_panel.completed.connect(_on_weapon_upgrades_completed)
	weapon_enchantment_panel.cancelled.connect(_on_weapon_upgrades_cancelled)
	weapon_fusion_panel = WeaponFusionPanel.new()
	add_child(weapon_fusion_panel)
	weapon_fusion_panel.confirmed.connect(_on_fusion_confirmed)
	weapon_enchantment_panel.selection_changed.connect(_save_run)
	choice_panel.relic_chosen.connect(_on_relic_chosen)
	choice_panel.starter_chosen.connect(_on_starter_chosen)
	choice_panel.starter_preview_changed.connect(_save_run)
	choice_panel.restart_requested.connect(_restart)
	choice_panel.main_menu_requested.connect(_on_end_main_menu)
	choice_panel.endless_requested.connect(_on_endless_requested)
	shop_panel.buy_requested.connect(_on_shop_buy)
	shop_panel.sell_requested.connect(_on_shop_sell)
	shop_panel.merge_requested.connect(_on_shop_merge)
	shop_panel.evolution_requested.connect(_on_shop_evolve)
	shop_panel.enchant_requested.connect(_on_shop_enchant)
	shop_panel.reroll_requested.connect(_on_shop_reroll)
	shop_panel.reservation_requested.connect(_on_shop_reserve)
	shop_panel.continue_requested.connect(_on_shop_continue)
	shop_panel.pause_requested.connect(game_menu.open_pause)
	mobile_controls.pause_requested.connect(game_menu.open_pause)
	if DebugRunControls.allowed() and session.test_scenario_id == &"":
		var cheat_menu := DebugCheatMenu.new()
		cheat_menu.name = "DebugCheatMenu"
		add_child(cheat_menu)
	if session.test_scenario_id != &"":
		player.global_position = arena.arena_size / 2.0
		var test_arena := TestArena.new()
		test_arena.game = self
		test_arena.data = TestArenaCatalog.by_id(session.test_scenario_id)
		test_arena.name = "TestArena"
		add_child(test_arena)
		return
	mastery_notice = WeaponMasteryNotice.new()
	add_child(mastery_notice)
	shop.weapon_available = func(id: StringName) -> bool: return session.weapon_unlocked(id, player.stats.class_data.id)
	arena.bind_camera(player.get_node("Camera2D"))
	items.item_available = session.item_unlocked
	var prepared_weapon := WeaponCatalog.by_id(session.pending_start_weapon_id)
	session.pending_start_weapon_id = &""
	if session.resume_requested:
		session.resume_requested = false
		var saved: Dictionary = session.load_run()
		if not saved.is_empty():
			_restore_run(saved)
			if starter_pending and WeaponCatalog.is_starter(prepared_weapon):
				_on_starter_chosen(prepared_weapon)
			return
	arena.layout_seed = randi()
	if not session.selected_story_mode:
		arena.set_free_run_wave(1)
	player.global_position = arena.arena_size / 2.0
	var exclusive_id := player.stats.class_data.exclusive_weapon_id
	if exclusive_id != &"":
		prepared_weapon = WeaponCatalog.by_id(exclusive_id)
	if WeaponCatalog.is_starter(prepared_weapon) and session.weapon_unlocked(prepared_weapon.id, player.stats.class_data.id) and player.loadout.acquire(prepared_weapon):
		weapon_mastery.begin(prepared_weapon.id, session.test_scenario_id == &"")
		if session.selected_story_mode:
			story.start()
			story.followup = &"wave"
			arena.set_story_chapter(StoryCatalog.chapter(0))
			_show_story_line()
		else:
			_start_combat_wave()
		return
	if session.selected_story_mode:
		story.start()
		arena.set_story_chapter(StoryCatalog.chapter(0))
		_show_story_line()
		return
	_show_starters()


func _on_root_capacity_changed() -> void:
	if in_shop:
		_update_shop_panel()
	if hub != null and hub.visible:
		hub.present(_hub_model())
	if game_menu.visible and game_menu.page == &"stats":
		game_menu._show_stats()
	if starter_pending:
		_show_starters()


func _show_starters(selected_id: StringName = &"") -> void:
	get_node("/root/SceneTransitions").present(&"starter")
	starter_pending = true
	var starters: Array[WeaponData] = []
	for weapon in WeaponCatalog.starters_for(player.stats.class_data):
		if player.loadout.can_acquire(weapon) and session.weapon_unlocked(weapon.id, player.stats.class_data.id):
			starters.append(weapon)
	choice_panel.starter_selection.class_profile = player.stats.class_data
	choice_panel.show_starters(starters, selected_id)
	get_tree().paused = true
	_sync_music()
	_save_run()


func _present_story(screen: StringName) -> void:
	get_node("/root/SceneTransitions").present(screen)
	if not ended: run_flow.enter(RunFlow.Phase.STORY)
	choice_panel.visible = false
	shop_panel.visible = false
	hud.visible = false
	get_tree().paused = true
	_sync_music()


func _show_story_line() -> void:
	story_controller.show_line()


func _on_story_advance() -> void:
	story_controller.advance()


func _finish_story(next: StringName) -> void:
	hud.visible = true
	if next == &"starter":
		_show_starters()
	elif next == &"wave":
		story.greeted_boss_wave = wave.current_wave + 1
		_start_combat_wave()
	elif next == &"restart":
		_restart()
	elif next == &"main_menu":
		_on_end_main_menu()
	else:
		rewards.resolve_story()
		_advance_post_wave_rewards()


func _show_story_travel() -> void:
	story_controller.show_travel()


func _on_story_arrived(index: int) -> void:
	story_controller.arrive(index)


func _on_story_travel_finished() -> void:
	story_controller.finish_travel()


func _on_starter_chosen(weapon: WeaponData) -> void:
	if not starter_pending:
		return
	if not WeaponCatalog.is_starter(weapon) or not session.weapon_unlocked(weapon.id, player.stats.class_data.id) or not player.loadout.acquire(weapon):
		_show_starters()
		return
	starter_pending = false
	weapon_mastery.begin(weapon.id, session.test_scenario_id == &"")
	_journal(&"run_start", {"class": str(player.stats.class_data.id), "difficulty": str(wave.difficulty_id),
		"story": story.enabled, "starter": str(weapon.id), "talents": talents.enabled})
	_start_combat_wave()


func _start_combat_wave() -> void:
	if mastery_notice != null: mastery_notice.hide()
	if hub != null: hub.hide()
	get_node("/root/SceneTransitions").present(&"combat", false)
	run_flow.enter(RunFlow.Phase.COMBAT)
	rewards.begin_wave(coins)
	player.dash.reset_wave()
	player.class_combat.reset_wave()
	player.dash_cut.reset_wave()
	player.molar_skills.reset_wave()
	player.assassin_skills.reset_wave()
	player.reset_skill_modules()
	var profile_id := wave.prepare_next_wave_profile()
	telemetry.begin_wave(wave.current_wave + 1, profile_id, _combat_build_snapshot())
	journal.add(&"wave_start", wave.current_wave + 1, telemetry.elapsed, {"profile": str(profile_id), "coins": coins, "level": level,
		"hp": roundi(player.stats.health), "max_hp": roundi(player.stats.max_health)})
	wave.start_next_wave()
	hud.announce_wave_theme(wave.current_profile())
	if not story.enabled:
		arena.set_free_run_wave(wave.current_wave)
	arena.set_boss_mood(WaveController.is_boss_wave(wave.current_wave))
	items.on_wave_start()
	relics.on_wave_start()
	synergies.reset_wave()
	_sync_music()
	get_tree().paused = false
	_refresh_hud()
	_save_run()


func _process(delta: float) -> void:
	var combat_active := run_flow.is_combat() and not get_tree().paused and (wave.active or boss_pending)
	if combat_active and WaveController.is_boss_wave(wave.current_wave) and BossEncounter.remaining($Enemies).is_empty():
		_resolve_boss_wave()
		combat_active = false
	mobile_controls.set_combat_active(combat_active)
	session.update_graphics_performance(combat_active)
	if not ended and (wave.active or boss_pending):
		telemetry.tick(delta, $Enemies.get_child_count(), _enemy_projectile_count())
		behaviour_sample_timer += delta
		if behaviour_sample_timer >= BEHAVIOUR_SAMPLE_SECONDS:
			telemetry.sample_behaviour(behaviour_sample_timer, player.global_position, arena.arena_size, _nearest_enemy_distance())
			behaviour_sample_timer = 0.0
	hud_refresh_time -= delta
	if hud_refresh_time <= 0.0:
		hud_refresh_time = 0.1
		_refresh_hud()
	var camera: Camera2D = player.get_node("Camera2D")
	if camera_shake_time > 0.0 and not session.screen_shake:
		camera_shake_time = 0.0
	if camera_shake_time > 0.0:
		camera_shake_time = maxf(camera_shake_time - delta, 0.0)
		var strength := 13.0 * camera_shake_time / 0.45
		camera.offset = Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
	else:
		camera.offset = Vector2.ZERO
	if not ended and (wave.active or boss_pending):
		autosave_timer += delta
		if autosave_timer >= 8.0:
			autosave_timer = 0.0
			# Periodic combat autosave: snapshot here, JSON and file write off-thread.
			_save_run(true)


func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		hud.toggle_telemetry()
		get_viewport().set_input_as_handled()
		return


## Game is paused with the tree on every post-wave screen, where its own input
## stops; this child keeps Esc opening the pause menu there. As the first child
## it hears the key only after every panel that uses Esc for Back.
class PauseKey extends Node:
	var game: Node

	func _init(owner_game: Node) -> void:
		game = owner_game
		name = "PauseKey"
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _unhandled_input(event: InputEvent) -> void:
		game._on_pause_key(event)


func _on_pause_key(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not ended and not game_menu.visible:
		get_viewport().set_input_as_handled()
		game_menu.open_pause()


func _on_controller_disconnected() -> void:
	if run_flow.is_combat() and not game_menu.visible and not ended:
		game_menu.open_pause()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and not ended:
		_save_run()


func _refresh_hud() -> void:
	hud.update_dash()
	boss = BossEncounter.primary($Enemies)
	var visible_boss: Enemy = boss if is_instance_valid(boss) else null
	hud.update_status(player.stats, xp, xp_goal, level, coins, wave.current_wave, wave.remaining, in_shop, visible_boss, boss_pending, collecting_wave_loot, rewards.pending_levels, wave.endless_enabled)
	hud.set_reward_focus(rewards.step == PostWaveRewards.Step.LEVELS)
	hud.chests_label.text = str(telemetry.wave_chests_found)
	hud.chests_label.tooltip_text = "In dieser Welle eingesammelt"
	hud.update_ailments(player.status_effects)
	hud.update_bosses(BossEncounter.remaining($Enemies))
	hud.update_telemetry(telemetry, $Enemies.get_child_count(), $Projectiles.get_child_count() + _enemy_projectile_count())
	if session.test_scenario_id != &"":
		hud.timer_label.text = "TEST"
		if visible_boss != null:
			hud.boss_label.text = "%s · Test" % visible_boss.data.display_name


func _enemy_projectile_count() -> int:
	var total := $EnemyProjectiles.get_child_count()
	for batch in get_tree().get_nodes_in_group("boss_projectile_batches"):
		if not batch.is_queued_for_deletion(): total += batch.entries.size()
	return total


func _spawn_enemy(data: EnemyData, at: Vector2 = Vector2.INF) -> void:
	var limit := MAX_ACTIVE_ENEMIES if data.is_elite or data.is_boss else MAX_ACTIVE_ENEMIES - maxi(wave.elite_reserved_slots(), 1) - wave.goblin_reserved_slots()
	if $Enemies.get_child_count() >= limit:
		telemetry.record_spawn_blocked()
		return
	var treasure := wave.active and wave.current_wave >= ChestRewards.TREASURE_FIRST_WAVE and not data.is_boss and not data.is_elite and not rewards.treasure_spawned and randf() < ChestRewards.TREASURE_SPAWN_CHANCE * (1.0 + minf(maxf(player.stats.luck, 0.0) / 100.0, 0.5))
	if treasure:
		rewards.treasure_spawned = true
	_create_enemy(data, _spawn_position(_spawn_edge()) if at == Vector2.INF else at, treasure)


func _spawn_pack(data: EnemyData, count: int) -> void:
	var edge := _spawn_edge()
	var center := _spawn_position(edge)
	for index in count:
		var along := (float(index) - float(count - 1) / 2.0) * data.radius * 3.0
		var outward := randf_range(0.0, data.radius * 2.0)
		var offset := Vector2(along, outward if edge == 2 else -outward) if edge % 2 == 0 else Vector2(outward if edge == 1 else -outward, along)
		_spawn_enemy(data, arena.clamp_inside(center + offset, DentiArena.SPAWN_MARGIN))


func _spawn_loot_goblin() -> void:
	if not wave.active or ended or $Enemies.get_child_count() >= MAX_ACTIVE_ENEMIES:
		return
	for existing: Enemy in $Enemies.get_children():
		if existing.loot_goblin != null: return
	var at := _spawn_position(_spawn_edge())
	_create_enemy(EnemyCatalog.LOOT_GOBLIN, at)
	var enemy: Enemy = $Enemies.get_child(-1)
	enemy.loot_goblin.capsule = WeaponUpgrades.capsule(wave.current_wave, true)
	telemetry.record_goblin(&"spawned")
	sound.play_cue(&"goblin_arrival")


func _spawn_elite(data: EnemyData) -> void:
	if $Enemies.get_child_count() >= MAX_ACTIVE_ENEMIES:
		telemetry.record_spawn_blocked(1 + data.escort_count)
		return
	var at := _spawn_position(_spawn_edge())
	_create_enemy(data, at)
	if data.escort_data == null or data.escort_count <= 0:
		return
	for index in data.escort_count:
		if $Enemies.get_child_count() >= MAX_ACTIVE_ENEMIES:
			telemetry.record_spawn_blocked(data.escort_count - index)
			break
		var offset := Vector2.RIGHT.rotated(TAU * float(index) / float(data.escort_count)) * (data.radius + data.escort_data.radius + 12.0)
		_create_enemy(data.escort_data, arena.clamp_inside(at + offset, DentiArena.SPAWN_MARGIN))


func _spawn_horde(data: EnemyData, count: int) -> void:
	wave_spawner.spawn_horde(data, count, wave.current_wave)


## One member of a horde or theme event, within the slots left for elites and
## the thief. Returns null when the enemy limit blocks it.
func spawn_wave_enemy(data: EnemyData, at: Vector2, summoned: bool = false) -> Enemy:
	var limit := MAX_ACTIVE_ENEMIES if data.is_elite else MAX_ACTIVE_ENEMIES - maxi(wave.elite_reserved_slots(), 1) - wave.goblin_reserved_slots()
	if $Enemies.get_child_count() >= limit:
		telemetry.record_spawn_blocked()
		return null
	return _create_enemy(data, arena.clamp_inside(at, DentiArena.SPAWN_MARGIN), false, -1.0, summoned)


## Nests and splitting enemies add their own spawns; they share the wave limit.
func _on_enemy_spawn_requested(data: EnemyData, at: Vector2, source: Enemy) -> void:
	if ended or not (wave.active or boss_pending):
		return
	# A nest keeps spawning while it lives; its brood pays little, so the
	# answer is to break the nest, not to farm it. Splitter crumbs pay normally.
	var summoned := is_instance_valid(source) and source.data.spawner_data != null
	var child := spawn_wave_enemy(data, at, summoned)
	if child != null and is_instance_valid(source):
		source.register_spawned_child(child)


## Centre of what the camera shows. The camera stops at the arena walls, so
## near a wall the view is no longer centred on Denti.
func _view_center() -> Vector2:
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera == null or not camera.is_inside_tree():
		return player.global_position
	# Wave start teleports Denti to the centre; a stale scroll would place the
	# opening spawns and bosses right next to Denti.
	camera.force_update_scroll()
	return camera.get_screen_center_position()


## View edges with arena room behind them: 0 top, 1 right, 2 bottom, 3 left.
func _open_spawn_edges() -> Array[int]:
	var half_view := get_viewport_rect().size * 0.5
	var lower := DentiArena.SPAWN_MARGIN
	var center := _view_center()
	var edges: Array[int] = []
	if center.y - half_view.y - SPAWN_PADDING >= lower:
		edges.append(0)
	if center.x + half_view.x + SPAWN_PADDING <= arena.arena_size.x - lower:
		edges.append(1)
	if center.y + half_view.y + SPAWN_PADDING <= arena.arena_size.y - lower - arena.bottom_inset():
		edges.append(2)
	if center.x - half_view.x - SPAWN_PADDING >= lower:
		edges.append(3)
	return edges


func _spawn_edge() -> int:
	var edges := _open_spawn_edges()
	if edges.is_empty():
		edges.assign([0, 1, 2, 3])
	var edge: int = edges.pick_random()
	if wave.current_wave >= 1 and wave.current_wave <= NEAR_SPAWN_LAST_WAVE:
		# Prefer a shorter approach while allowing enemies to arrive from any open side.
		var half_view := get_viewport_rect().size * 0.5
		var offset := player.global_position - _view_center()
		var gaps: Array[float] = [half_view.y + offset.y, half_view.x - offset.x, half_view.y - offset.y, half_view.x + offset.x]
		var other: int = edges.pick_random()
		if gaps[other] < gaps[edge]:
			edge = other
	return edge


func _spawn_position(edge: int) -> Vector2:
	var half_view := get_viewport_rect().size * 0.5
	var lower := Vector2.ONE * DentiArena.SPAWN_MARGIN
	var upper := arena.arena_size - lower - Vector2(0.0, arena.bottom_inset())
	var center := _view_center()
	match edge:
		0:
			return Vector2(randf_range(maxf(lower.x, center.x - half_view.x), minf(upper.x, center.x + half_view.x)), center.y - half_view.y - SPAWN_PADDING)
		1:
			return Vector2(center.x + half_view.x + SPAWN_PADDING, randf_range(maxf(lower.y, center.y - half_view.y), minf(upper.y, center.y + half_view.y)))
		2:
			return Vector2(randf_range(maxf(lower.x, center.x - half_view.x), minf(upper.x, center.x + half_view.x)), center.y + half_view.y + SPAWN_PADDING)
		_:
			return Vector2(center.x - half_view.x - SPAWN_PADDING, randf_range(maxf(lower.y, center.y - half_view.y), minf(upper.y, center.y + half_view.y)))


func _create_enemy(data: EnemyData, at: Vector2, treasure: bool = false, saved_base_speed: float = -1.0, summoned: bool = false) -> Enemy:
	var enemy: Enemy = ENEMY_SCENE.instantiate()
	CombatDiagnostics.instrument(enemy, "enemy", self)
	enemy.position = at
	enemy.configure(data, player, wave.current_wave, wave.difficulty_id, saved_base_speed)
	_apply_theme_rules(enemy)
	if treasure:
		enemy.make_treasure_carrier()
	enemy.spawn_requested.connect(_on_enemy_spawn_requested)
	enemy.self_destructed.connect(_on_enemy_self_destructed)
	if summoned:
		enemy.set_meta(&"summoned", true)
	enemy.defeated.connect(_on_enemy_defeated.bind(treasure, summoned))
	enemy.affix_damaged.connect(_on_enemy_affix_damaged)
	enemy.damaged.connect(_on_enemy_damaged)
	enemy.damage_recorded.connect(telemetry.record_damage)
	enemy.weapon_hit.connect(items.on_weapon_hit)
	enemy.weapon_hit.connect(relics.on_weapon_hit)
	enemy.died.connect(items.on_enemy_died)
	enemy.died.connect(relics.on_enemy_died)
	enemy.died.connect(player.assassin_skills.on_enemy_died)
	enemy.died.connect(player.notify_enemy_died)
	enemy.died.connect(_on_enemy_died_for_weapon_kills)
	achievement_tracker.watch_enemy(enemy)
	enemy.attack_performed.connect(sound.play_cue)
	if data.is_boss:
		enemy.death_started.connect(_on_boss_death_started)
		enemy.enraged.connect(_on_boss_enraged.bind(enemy))
		enemy.boss_phase_started.connect(_on_boss_phase_started)
		enemy.boss_guarded.connect(_on_boss_guarded)
		enemy.reinforcements_requested.connect(_on_boss_reinforcements)
	if data.is_elite:
		enemy.elite_guarded.connect(_on_elite_guarded)
	$Enemies.add_child(enemy)
	if enemy.acid_king_encounter != null and enemy.acid_king_encounter.pressure != null:
		enemy.acid_king_encounter.pressure.valve_broken.connect(_on_king_valve_broken)
		enemy.acid_king_encounter.pressure.shield_broken.connect(_on_king_shield_broken)
	if enemy.crown_court_encounter != null and enemy.crown_court_encounter.retinue != null:
		enemy.crown_court_encounter.retinue.court_broken.connect(_on_court_broken)
	if enemy.loot_goblin != null:
		enemy.loot_goblin.stolen.connect(_on_goblin_stole.bind(enemy))
		enemy.loot_goblin.reward_ready.connect(_on_goblin_reward.bind(enemy))
		enemy.loot_goblin.escaped.connect(_on_goblin_escape.bind(enemy))
	telemetry.record_spawn(data.is_boss, data.is_elite)
	if data.is_boss:
		boss = enemy
	return enemy


## A fizz bubble popped on its own: no kill and no loot, only the bang.
func _on_enemy_self_destructed(_enemy: Enemy) -> void:
	sound.play_cue(&"boss_pulse")
	telemetry.record_self_destruct()


## A theme rule such as Zuckerrausch changes the ordinary enemies of its wave.
## Applied on every creation, including resumed enemies, so saves stay exact.
func _apply_theme_rules(enemy: Enemy) -> void:
	var data := enemy.data
	if data.is_boss or data.is_elite or data.is_boss_objective or data.loot_goblin_profile != null:
		return
	var profile := wave.current_profile()
	if profile == null or not profile.has_rules():
		return
	enemy.move_speed *= profile.enemy_speed_factor
	enemy.max_health = maxf(enemy.max_health * profile.enemy_health_factor, 1.0)
	enemy.health = enemy.max_health


## Lifetime kill ranks: the kill counts for the last weapon that hit.
func _on_enemy_died_for_weapon_kills(enemy: Enemy, _amount: float) -> void:
	if not ended and not enemy.data.is_boss_objective: meta_progress.record_weapon_kill(enemy.last_weapon_id)


func _on_enemy_defeated(at: Vector2, data: EnemyData, treasure: bool = false, summoned: bool = false) -> void:
	if data.is_boss and not ended:
		weapon_mastery.record(session, &"boss", wave.difficulty_id, wave.current_wave)
	telemetry.record_kill(data.is_boss, data.is_elite)
	if not ended:
		meta_progress.record_kill(data)
		synergies.on_kill(at, data)
	if not data.is_boss:
		sound.play_cue(&"down")
	var summon_factor := SUMMON_REWARD_FACTOR if summoned else 1.0
	var reward_drop: bool = wave.active and (data.is_elite or randf() < WaveController.loot_chance(wave.current_wave) * DifficultyCatalog.by_id(wave.difficulty_id).reward_chance_multiplier * WaveController.mob_reward_factor(wave.current_wave) * summon_factor)
	var bonus_coins := items.on_kill(at, data.is_boss, data.is_elite)
	coins += bonus_coins
	telemetry.record_loot(&"coin", bonus_coins, &"kill_item")
	if data.loot_goblin_profile != null: return
	if data.is_boss:
		boss = BossEncounter.primary($Enemies)
		call_deferred("_resolve_boss_wave")
		return
	if data.is_boss_objective: return
	if wave.active and (treasure or not summoned and rewards.can_drop_chest() and randf() < ChestRewards.drop_chance(player.stats.luck, data.is_elite) * (1.0 if data.is_elite else WaveController.mob_reward_factor(wave.current_wave))):
		var chest := WeaponUpgrades.capsule(wave.current_wave, treasure)
		if not treasure:
			rewards.mark_chest_spawned()
		_spawn_loot(at, &"chest", int(chest["scrap_coins"]), WeaponAffixes.CHEST_ID, chest)
	if reward_drop:
		_spawn_loot(at + Vector2(-11.0, 0.0), &"xp", data.xp_drop)
	if wave.active and data.coin_drop > 0 and randf() < EconomyRules.coin_chance(data, wave.current_wave, DifficultyCatalog.by_id(wave.difficulty_id).reward_chance_multiplier * WaveController.mob_reward_factor(wave.current_wave) * summon_factor):
		_spawn_loot(at + Vector2(11.0, 0.0), &"coin", items.coin_drop_value(data.coin_drop))


func _on_goblin_stole(amount: int, at: Vector2, enemy: Enemy) -> void:
	telemetry.record_goblin(&"stolen", amount)
	var coin := Sprite2D.new()
	coin.texture = CombatSpriteTextures.loot(&"coin")
	coin.scale = Vector2.ONE * 20.0 / coin.texture.get_width()
	coin.position = at
	coin.z_index = 5
	add_child(coin)
	var tween := coin.create_tween()
	tween.tween_property(coin, "position", enemy.global_position + Vector2(12, -14), 0.22).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(coin, "scale", coin.scale * 0.4, 0.22)
	tween.tween_callback(coin.queue_free)


func _on_goblin_reward(amount: int, capsule: Dictionary, enemy: Enemy) -> void:
	telemetry.record_goblin(&"killed")
	achievement_tracker.add(&"goblins_caught")
	telemetry.record_goblin(&"recovered", amount)
	if amount > 0:
		# Values were rolled on their original drop. Do not multiply them again.
		_spawn_loot(enemy.global_position, &"coin", amount, &"", {"source": "goblin_return"})
	if not capsule.is_empty():
		_spawn_loot(enemy.global_position, &"chest", int(capsule.scrap_coins), WeaponAffixes.CHEST_ID, capsule)
	sound.play_cue(&"goblin_caught")


func _on_goblin_escape(amount: int, enemy: Enemy) -> void:
	telemetry.record_goblin(&"escaped")
	if amount > 0: achievement_tracker.add(&"goblins_escaped")
	telemetry.record_goblin(&"lost", amount)
	LootGoblinRig.departure(self, enemy.global_position, float(amount) / enemy.loot_goblin.profile.capacity, enemy.loot_goblin.facing)
	sound.play_cue(&"goblin_escape")


func _on_boss_death_started(_at: Vector2) -> void:
	if BossEncounter.remaining($Enemies, false).is_empty():
		telemetry.record_boss_death()
	sound.play_cue(&"boss_break")
	camera_shake_time = 0.45


func _on_boss_enraged(at: Vector2, source: Enemy = null) -> void:
	sound.play_cue(&"boss_warning")
	var member := source if is_instance_valid(source) else boss
	var inflamed := is_instance_valid(member) and member.overtime_active
	_show_item_feedback("ENTZÜNDET!" if inflamed else "BOSS WIRD WÜTEND!", at, member.data.inflammation_color if inflamed else Color(1.0, 0.39, 0.27))
	camera_shake_time = 0.25


func _on_boss_phase_started(at: Vector2, _phase: int) -> void:
	wave.boss_rewards.release_phase(self, at, _phase)
	sound.play_cue(&"boss_warning")
	_show_item_feedback("ZAHNSCHILD!", at, Color(0.95, 0.32, 0.63))
	camera_shake_time = 0.18


func _on_boss_guarded(at: Vector2) -> void:
	_show_item_feedback("VERSIEGELT", at, Color(0.43, 0.84, 0.94))


func _on_king_valve_broken(at: Vector2, _remaining: int) -> void:
	sound.play_cue(&"boss_break")
	camera_shake_time = 0.22
	_show_item_feedback("VENTIL GEBORSTEN!", at, Color("d6f68b"))


func _on_king_shield_broken(at: Vector2) -> void:
	sound.play_cue(&"boss_break")
	camera_shake_time = 0.45
	_show_item_feedback("PANZER GEBROCHEN!", at, Color("ffe078"))

func _on_court_broken(at: Vector2) -> void:
	sound.play_cue(&"boss_break")
	camera_shake_time = 0.35
	_show_item_feedback("KRONE GEBROCHEN!", at, Color("ebc3ff"))


func _on_elite_guarded(at: Vector2) -> void:
	_show_item_feedback("SCHMELZSCHILD!", at, Color(0.43, 0.84, 0.94))


func _on_boss_reinforcements(count: int) -> void:
	# Boss-specific objectives/minions belong to their encounter components.
	if WaveController.is_boss_wave(wave.current_wave): return
	_spawn_horde(WaveController.ACID_SPITTER if wave.current_wave >= WaveController.MAX_WAVES else WaveController.BACTERIA, count)


func _spawn_loot(at: Vector2, kind: StringName, amount: int, reward_id: StringName = &"", reward_data: Dictionary = {}) -> void:
	var loot: Loot = LOOT_SCENE.instantiate()
	loot.position = at
	loot.configure(kind, amount, player, reward_id, reward_data)
	loot.collected.connect(_on_loot_collected.bind(loot))
	$Loot.add_child(loot)


func _collect_chest(reward_id: StringName, amount: int, data: Dictionary) -> void:
	if reward_id == WeaponAffixes.CHEST_ID:
		rewards.queue_affix_chest(data, items)
		if data.get("kind", "") == WeaponUpgrades.KIND:
			telemetry.record_chest_kept()
			var bonus := items.capsule_coins()
			coins += bonus
			telemetry.record_loot(&"coin", bonus, &"pickup_item")
	else:
		rewards.queue_chest(reward_id, amount)
	telemetry.record_chest_found()
	achievement_tracker.add(&"chests_found")
	hud.chests_label.text = str(telemetry.wave_chests_found)


func _on_loot_collected(kind: StringName, amount: int, reward_id: StringName = &"", drop: Loot = null) -> void:
	sound.play_cue(&"pickup")
	player.notify_loot(kind, amount, drop)
	relics.on_loot_collected(kind)
	if kind == &"coin": meta_progress.record_coins(amount)
	if kind == &"mint": synergies.on_mint_collected(amount)
	if kind == &"chest":
		_collect_chest(reward_id, amount, drop.reward_data if drop != null else {})
	else:
		var bonus := items.on_pickup(kind, amount)
		telemetry.record_loot(kind, amount, StringName(str(drop.reward_data.get("source", "drop"))) if drop != null else &"drop")
		telemetry.record_loot(kind, bonus, &"pickup_item")
		if kind == &"coin":
			coins += amount + bonus
		else:
			_award_xp(amount + bonus)
	if collecting_wave_loot:
		wave_loot_remaining = maxi(wave_loot_remaining - 1, 0)
		if wave_loot_remaining == 0:
			call_deferred("_finish_loot_collection")


func _on_enemy_damaged(at: Vector2, amount: float, element: StringName) -> void:
	_show_damage_number(at, amount, false, element)
	sound.play_cue(&"hit")


func _on_enemy_affix_damaged(at: Vector2, amount: float, kind: StringName) -> void:
	if $DamageNumbers.get_child_count() >= _damage_number_limit():
		return
	var number: DamageNumber = $DamageNumbers.acquire(DAMAGE_NUMBER_SCENE)
	number.show_affix(at, amount, kind)


func _on_player_damaged(at: Vector2, amount: float) -> void:
	_show_damage_number(at, amount, true)
	sound.play_cue(&"hurt")


## Hüter shield: every intercepted hit clangs; the word shows at a calm rate.
func _on_player_blocked(_source: StringName, _amount: float) -> void:
	sound.play_cue(&"block")
	var now := Time.get_ticks_msec()
	if now - block_feedback_ms < BLOCK_FEEDBACK_GAP_MS: return
	block_feedback_ms = now
	_show_item_feedback("Block", player.global_position + Vector2(0, -58), GuardianSkills.GOLD)


## Wachstum: a short gold note over Denti for each earned attribute step.
func _on_weapon_growth(weapon: WeaponInstance) -> void:
	var type := DentiAttributes.from_key(weapon.data.growth_stat)
	if type < 0: return
	_show_item_feedback(DentiAttributes.bonus_text(type as DentiAttributes.Type, weapon.data.growth_amount), player.global_position + Vector2(0, -72), GuardianSkills.GOLD)


func _on_guard_broken(at: Vector2) -> void:
	sound.play_cue(&"guard_break")
	camera_shake_time = maxf(camera_shake_time, 0.25)
	_show_item_feedback("Bruch", at + Vector2(0, -24), GuardianSkills.STRAIN)


func _on_status_applied(kind: DentiStatus.Type) -> void:
	_show_item_feedback(DentiStatus.NAMES[kind], player.global_position + Vector2(0, -50 - kind * 26), DentiStatus.COLORS[kind])
	telemetry.record_status_applied(kind)


func _on_status_damage_taken(kind: DentiStatus.Type, amount: float) -> void:
	telemetry.record_status_damage(kind, amount)
	_show_item_feedback("-%s" % DentiAttributes.number(amount), player.global_position + Vector2(0, -42 - kind * 20), DentiStatus.COLORS[kind])


func _record_player_damage(amount: float) -> void:
	telemetry.record_taken(amount)
	telemetry.record_hit_damage(player.hit_source, amount)
	telemetry.record_health(player.stats.health / maxf(player.stats.max_health, 1.0))
	if player.dash.active or player.swept_dash_this_frame():
		telemetry.record_dash_damage(amount)


func _show_item_feedback(message: String, at: Vector2, color: Color) -> void:
	var number: DamageNumber = $DamageNumbers.acquire(DAMAGE_NUMBER_SCENE)
	number.show_message(at, message, color)


## `element`: a converted weapon hit shows in its element color.
func _show_damage_number(at: Vector2, amount: float, player_hit: bool = false, element: StringName = &"") -> void:
	# Cosmetic budget only; damage, loot and important feedback are never dropped.
	var numbers: DamageNumberBatch = $DamageNumbers
	if not player_hit and numbers.stack(at, amount, element):
		return
	if not player_hit and numbers.get_child_count() >= _damage_number_limit():
		return
	var number: DamageNumber = numbers.acquire(DAMAGE_NUMBER_SCENE)
	number.show_amount(at, amount, player_hit, element)
	if not player_hit: numbers.open_stack(number, at, amount)


## Spielertreffer und Itemmeldungen bleiben sichtbar; die Einstellung begrenzt
## nur Schadenszahlen an Gegnern.
func _damage_number_limit() -> int:
	var limit := MAX_ECONOMY_DAMAGE_NUMBERS if session.economy_graphics() else MAX_DAMAGE_NUMBERS
	match session.damage_numbers:
		SessionSettings.DamageNumbers.FEW: return mini(limit, MAX_FEW_DAMAGE_NUMBERS)
		SessionSettings.DamageNumbers.OFF: return 0
	return limit


func _award_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_goal:
		xp -= xp_goal
		level += 1
		achievement_tracker.add(&"level_ups")
		xp_goal = xp_goal_for_level(level)
		rewards.earn_level()


## XP needed to finish `for_level` and reach the next one.
static func xp_goal_for_level(for_level: int) -> int:
	return 5 + (maxi(for_level, 1) - 1) * 3


func _present_rewards() -> void:
	get_node("/root/SceneTransitions").present(&"rewards")
	run_flow.enter(RunFlow.Phase.REWARDS)
	_sync_music()


func _show_level_choice() -> void:
	_present_rewards()
	if talents.enabled:
		talents.prepare(rewards.pending_levels, level - rewards.pending_levels + 1, player.stats.luck)
		choice_panel.hide()
		talent_panel.hub_mode = false
		talent_panel.present(talents, player.stats, UPGRADES, rewards.pending_levels)
		get_tree().paused = true
		_save_run()
		return
	var pool: Array[UpgradeData] = []
	var equipped_stats: Array[StringName] = []
	for weapon in player.loadout.equipped():
		equipped_stats.append(StringName(weapon.data.damage_stat + "_damage"))
	for upgrade in UPGRADES:
		if not player.stats.upgrade_has_effect(upgrade.stat, upgrade.with_tier(4).amount): continue
		if upgrade.stat == &"dash_recovery_bonus" and player.stats.stamina_bonus() >= player.dash.config.max_stamina_bonus:
			continue
		if upgrade.stat in [&"melee_damage", &"ranged_damage"] and not equipped_stats.has(upgrade.stat):
			continue
		pool.append(upgrade)
	pool.shuffle()
	var choices: Array[UpgradeData] = []
	# Pending levels include this choice; resolve their earned levels oldest first.
	var earned_level := level - maxi(rewards.pending_levels - 1, 0)
	for upgrade in pool:
		var choice := upgrade.with_tier(DentiRarity.upgrade_tier(earned_level, player.stats.luck)).with_stat_context(player.stats)
		if player.stats.upgrade_has_effect(choice.stat, choice.amount): choices.append(choice)
		if choices.size() == ChoicePanel.UPGRADE_COUNT: break
	if choices.is_empty():
		rewards.resolve_level()
		_advance_post_wave_rewards.call_deferred()
		return
	choice_panel.show_upgrades(choices, player.stats)
	var progress := rewards.choice_progress()
	choice_panel.set_progress(progress.x, progress.y)
	_update_level_reroll()
	get_tree().paused = true
	_save_run()


func _update_level_reroll() -> void:
	var earned_level := level - maxi(rewards.pending_levels - 1, 0)
	choice_panel.update_level_reroll(coins, EconomyRules.level_reroll_cost(earned_level, rewards.level_rerolls), earned_level)

func _talents_open() -> bool:
	return talent_panel.visible and rewards.step in [PostWaveRewards.Step.LEVELS, PostWaveRewards.Step.HUB]

func _on_talent_requested(id: StringName, stat: StringName = &"") -> void:
	if not _talents_open(): return
	if talents.plan_talent(id, player.stats, UPGRADES, rewards.pending_levels, stat):
		talent_panel.refresh()
		_save_run()

func _on_talent_undo() -> void:
	if not _talents_open(): return
	talents.undo()
	talent_panel.refresh()
	_save_run()

func _sync_talents() -> void:
	player.class_combat.profile = player.stats.class_data
	var powers := talents.powers(player.stats.class_data.talent_tree)
	player.class_combat.powers = powers
	player.dash.cost_cut = float(powers.get("dash_cost_cut", 0))
	player.dash.distance_bonus = float(powers.get("dash_distance", 0))
	player.stats.talent_roots = int(powers.get("extra_roots", 0))
	items.effect_context.extra_powers = powers

func _on_talents_completed() -> void:
	if rewards.step == PostWaveRewards.Step.HUB and talent_panel.visible:
		var tree := player.stats.class_data.talent_tree
		var planned_points := talents.used(tree) if tree != null else 0
		if planned_points > 0:
			var picks := talents.actions.duplicate(true)
			if not talents.commit(player.stats, UPGRADES, rewards.pending_levels, true): return
			_journal(&"talents", {"levels": planned_points, "picks": picks, "hub": true})
			_sync_talents()
			rewards.spend_levels(planned_points)
		talent_panel.hide()
		talent_panel.hub_mode = false
		_show_hub()
		return
	if rewards.step != PostWaveRewards.Step.LEVELS or not talent_panel.visible: return
	var count := rewards.pending_levels
	var planned := talents.actions.duplicate(true)
	if not talents.commit(player.stats, UPGRADES, count): return
	_journal(&"talents", {"levels": count, "picks": planned})
	_sync_talents()
	for index in count: rewards.resolve_level()
	talent_panel.hide()
	_advance_post_wave_rewards()


func _on_level_reroll() -> void:
	if ended or starter_pending or wave.active or in_shop or rewards.step != PostWaveRewards.Step.LEVELS or rewards.pending_levels <= 0 or not choice_panel.visible or choice_panel.mode != &"upgrade":
		return
	var earned_level := level - maxi(rewards.pending_levels - 1, 0)
	var cost := EconomyRules.level_reroll_cost(earned_level, rewards.level_rerolls)
	if coins < cost:
		return
	coins -= cost
	rewards.level_rerolls += 1
	telemetry.record_shop_spending(&"level_reroll", cost)
	_journal(&"level_reroll", {"price": cost})
	achievement_tracker.add(&"rerolls")
	_show_level_choice()


## Expensive reroll of the relic offer; new relics where enough are left.
func _on_relic_reroll() -> void:
	if ended or wave.active or in_shop or rewards.step != PostWaveRewards.Step.RELICS or rewards.pending_relics.is_empty() or not choice_panel.visible or choice_panel.mode != &"relic":
		return
	var cost := EconomyRules.relic_reroll_cost(wave.current_wave, rewards.relic_rerolls)
	if coins < cost:
		return
	var excluded: Array[String] = relics.owned.duplicate()
	excluded.append_array(rewards.pending_relics)
	var fresh := RelicCatalog.choices(excluded, items.preferred_tags(player.loadout))
	if fresh.size() < RelicCatalog.OFFER_COUNT:
		fresh = RelicCatalog.choices(relics.owned, items.preferred_tags(player.loadout))
	coins -= cost
	rewards.relic_rerolls += 1
	rewards.queue_relics(fresh, true)
	telemetry.record_shop_spending(&"relic_reroll", cost)
	_journal(&"relic_reroll", {"price": cost})
	_advance_post_wave_rewards()


func _on_upgrade_chosen(upgrade: UpgradeData) -> void:
	if talents.enabled: return
	var offered: Array[String] = []
	for choice in choice_panel.current_upgrades: offered.append(str(choice.stat))
	_journal(&"level_pick", {"stat": str(upgrade.stat), "amount": upgrade.amount, "offered": offered})
	player.stats.apply_upgrade(upgrade.stat, upgrade.amount)
	rewards.resolve_level()
	_advance_post_wave_rewards()


func _on_chest_resolved(keep: bool) -> void:
	var chest := rewards.current_chest()
	if chest.is_empty():
		return
	var item := ShopController.by_id(StringName(str(chest["item_id"])))
	_journal(&"chest", {"item": str(chest["item_id"]), "keep": keep})
	if keep and item != null and items.acquire(item):
		telemetry.record_chest_kept()
	else:
		var scrap_coins := items.scrap_value(int(chest["scrap_coins"]))
		coins += scrap_coins
		telemetry.record_loot(&"coin", scrap_coins, &"chest_scrap")
		telemetry.record_chest_scrapped()
		achievement_tracker.add(&"chests_scrapped")
	rewards.resolve_chest()
	_advance_post_wave_rewards()


## Enchanting opened as an optional menu (shop or post-wave hub), not as a queued step.
func _enchanting_optional() -> bool:
	return weapon_enchantment_panel.visible and (in_shop or rewards.step == PostWaveRewards.Step.HUB)


func _on_weapon_upgrade_requested(uid: String, id: StringName) -> void:
	if rewards.step != PostWaveRewards.Step.WEAPONS and not _enchanting_optional(): return
	if rewards.weapon_upgrades.plan(player.loadout, uid, id):
		weapon_enchantment_panel.refresh()
		_save_run()


func _on_weapon_upgrade_undo() -> void:
	if rewards.step != PostWaveRewards.Step.WEAPONS and not _enchanting_optional(): return
	rewards.weapon_upgrades.undo()
	weapon_enchantment_panel.refresh()
	_save_run()


func _on_weapon_ascension_requested(uid: String) -> void:
	if rewards.step != PostWaveRewards.Step.WEAPONS and not _enchanting_optional(): return
	if rewards.weapon_upgrades.plan_ascension(player.loadout, uid, coins, wave.current_wave):
		weapon_enchantment_panel.refresh()
		_save_run()


func _on_weapon_upgrades_completed() -> void:
	var gold := rewards.weapon_upgrades.gold_spent()
	var planned := _enchantment_actions()
	if in_shop and weapon_enchantment_panel.visible:
		if not rewards.weapon_upgrades.commit(player.loadout, coins, wave.current_wave): return
		_journal_enchantments(planned, gold, true)
		coins -= gold
		telemetry.record_shop_spending(&"mk_upgrade", gold)
		weapon_enchantment_panel.hide()
		_update_shop_panel()
		_save_run()
		return
	if rewards.step == PostWaveRewards.Step.HUB and weapon_enchantment_panel.visible:
		if not rewards.weapon_upgrades.commit(player.loadout, coins, wave.current_wave): return
		if not planned.is_empty():
			_journal_enchantments(planned, gold, false)
			coins -= gold
			telemetry.record_shop_spending(&"mk_upgrade", gold)
		weapon_enchantment_panel.hide()
		_show_hub()
		return
	if not rewards.resolve_weapons(player.loadout, coins, wave.current_wave): return
	_journal_enchantments(planned, gold, false)
	coins -= gold
	telemetry.record_shop_spending(&"mk_upgrade", gold)
	weapon_enchantment_panel.hide()
	_advance_post_wave_rewards()

func _on_weapon_upgrades_cancelled() -> void:
	if not weapon_enchantment_panel.visible or (not in_shop and rewards.step not in [PostWaveRewards.Step.WEAPONS, PostWaveRewards.Step.HUB]): return
	rewards.weapon_upgrades.actions.clear()
	rewards.weapon_upgrades.cursor.clear()
	_on_weapon_upgrades_completed()


func _on_affix_chosen(uid: String, option_index: int, replace: int) -> void:
	var chest := rewards.current_chest()
	if rewards.step != PostWaveRewards.Step.CHESTS or chest.get("kind", "") != "affix" or option_index < 0 or option_index >= 3:
		return
	for weapon in player.loadout.equipped():
		if weapon.instance_uid == uid and WeaponAffixes.apply(weapon, chest.options[option_index], replace):
			_journal(&"affix_chest", {"keep": true, "weapon": str(weapon.data.id), "affix": str(chest.options[option_index].get("id", "")), "replace": replace})
			telemetry.record_chest_kept()
			weapon_chest_panel.hide()
			rewards.resolve_chest()
			_advance_post_wave_rewards()
			return


func _on_affix_scrapped() -> void:
	var chest := rewards.current_chest()
	if rewards.step != PostWaveRewards.Step.CHESTS or chest.get("kind", "") != "affix":
		return
	var amount := items.scrap_value(int(chest.scrap_coins))
	_journal(&"affix_chest", {"keep": false, "coins": amount})
	coins += amount
	telemetry.record_loot(&"coin", amount, &"chest_scrap")
	telemetry.record_chest_scrapped()
	achievement_tracker.add(&"chests_scrapped")
	weapon_chest_panel.hide()
	rewards.resolve_chest()
	_advance_post_wave_rewards()


func _on_relic_chosen(id: StringName) -> void:
	if rewards.step != PostWaveRewards.Step.RELICS or not rewards.pending_relics.has(str(id)):
		return
	if relics.acquire(id):
		_journal(&"relic", {"id": str(id), "offered": rewards.pending_relics.duplicate()})
		achievement_tracker.add(&"relics")
		rewards.resolve_relic()
		_advance_post_wave_rewards()


func _on_wave_finished(wave_number: int) -> void:
	if ended:
		return
	for enemy: Enemy in $Enemies.get_children():
		if enemy.loot_goblin != null: enemy.loot_goblin.escape()
	if WaveController.is_boss_wave(wave_number):
		var remaining_bosses := BossEncounter.remaining($Enemies)
		if not remaining_bosses.is_empty():
			boss_pending = true
			for member in remaining_bosses:
				member.start_overtime()
			_clear_combat(true)
			_sync_music()
			_refresh_hud()
			_save_run()
			return
	_clear_combat()
	_begin_loot_collection()


func _resolve_boss_wave() -> void:
	if ended or not run_flow.is_combat() or not WaveController.is_boss_wave(wave.current_wave) or not BossEncounter.remaining($Enemies).is_empty():
		return
	wave.active = false
	boss_pending = false
	wave.boss_rewards.deliver(self, player.global_position)
	_clear_combat()
	_begin_loot_collection()


func _begin_loot_collection() -> void:
	if collecting_wave_loot or ended:
		return
	collecting_wave_loot = true
	_journal(&"wave_end", {"hp": roundi(player.stats.health), "max_hp": roundi(player.stats.max_health), "coins": coins, "level": level,
		"min_health": snappedf(telemetry.wave_min_health, 0.001), "taken": roundi(telemetry.wave_taken), "kills": telemetry.wave_kills})
	player.status_effects.clear()
	player.expressions.celebrate()
	rewards.begin_collection()
	_sync_music()
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	wave_loot_remaining = 0
	for drop: Loot in $Loot.get_children():
		if drop.is_queued_for_deletion():
			continue
		wave_loot_remaining += 1
		drop.begin_wave_collection()
	_refresh_hud()
	_save_run()
	if wave_loot_remaining == 0:
		_finish_loot_collection()


func _finish_loot_collection() -> void:
	if not collecting_wave_loot or wave_loot_remaining > 0 or ended:
		return
	collecting_wave_loot = false
	player.set_physics_process(true)
	var interest := items.on_wave_end(coins)
	coins += interest
	telemetry.record_loot(&"coin", interest, &"interest")
	var harvest := items.collect_harvest(wave.current_wave)
	coins += harvest
	telemetry.record_loot(&"coin", harvest, &"harvest")
	if (wave.current_wave < WaveController.MAX_WAVES or wave.current_wave > WaveController.MAX_WAVES and wave.current_wave % 10 == 0) and WaveController.is_boss_wave(wave.current_wave) and rewards.pending_relics.is_empty():
		rewards.queue_relics(RelicCatalog.choices(relics.owned, items.preferred_tags(player.loadout)))
	if story.enabled and wave.current_wave > story.completed_boss_wave:
		var dialogue_id := StoryCatalog.after_boss(wave.current_wave)
		if dialogue_id != &"":
			rewards.queue_story(dialogue_id)
			story.completed_boss_wave = wave.current_wave
	achievement_tracker.wave_cleared(wave.current_wave, telemetry.wave_taken, coins, telemetry.kills, wave.current_wave > WaveController.MAX_WAVES)
	achievement_tracker.attribute_peaks(player.stats)
	meta_progress.flush(session, weapon_mastery.eligible)
	rewards.weapon_upgrades.points += rewards.upgrade_income.finish_wave(player.stats.luck, randf())
	rewards.finish_collection(wave.current_wave >= WaveController.MAX_WAVES and not wave.endless_enabled)
	_advance_post_wave_rewards()


func _advance_post_wave_rewards() -> void:
	if mastery_notice != null and rewards.step != PostWaveRewards.Step.END:
		mastery_notice.present(weapon_mastery.starter_id, weapon_mastery.take_pending(), meta_progress.take_pending_unlocks(), meta_progress.take_pending_rank_ups(), meta_progress.take_pending_achievements())
	var progress := rewards.choice_progress()
	if rewards.step in [PostWaveRewards.Step.CHESTS, PostWaveRewards.Step.RELICS, PostWaveRewards.Step.WEAPONS]:
		_present_rewards()
	match rewards.step:
		PostWaveRewards.Step.LEVELS:
			_show_level_choice()
		PostWaveRewards.Step.WEAPONS:
			choice_panel.hide()
			weapon_chest_panel.hide()
			weapon_enchantment_panel.show_upgrades(rewards.weapon_upgrades, player.loadout, player.stats, items, rewards.upgrade_income, coins, wave.current_wave)
			get_tree().paused = true
			_save_run()
		PostWaveRewards.Step.CHESTS:
			var chest := rewards.current_chest()
			if chest.get("kind", "") == "affix":
				choice_panel.hide()
				weapon_chest_panel.show_chest(chest, player.loadout, player.stats, items.scrap_value(int(chest.scrap_coins)), items)
				weapon_chest_panel.set_progress(progress.x, progress.y)
				get_tree().paused = true
				_save_run()
				return
			var item := ShopController.by_id(StringName(str(chest.get("item_id", ""))))
			if item == null:
				rewards.resolve_chest()
				_advance_post_wave_rewards()
				return
			choice_panel.show_chest(item, items.scrap_value(int(chest["scrap_coins"])))
			choice_panel.set_progress(progress.x, progress.y)
			get_tree().paused = true
			_save_run()
		PostWaveRewards.Step.RELICS:
			var options: Array[RelicData] = []
			for id in rewards.pending_relics:
				var relic := RelicCatalog.by_id(StringName(id))
				if relic != null:
					options.append(relic)
			if options.is_empty():
				rewards.resolve_relic()
				_advance_post_wave_rewards()
				return
			choice_panel.show_relics(options)
			choice_panel.set_progress(progress.x, progress.y)
			choice_panel.update_level_reroll(coins, EconomyRules.relic_reroll_cost(wave.current_wave, rewards.relic_rerolls))
			get_tree().paused = true
			_save_run()
		PostWaveRewards.Step.STORY:
			if story.dialogue_id == &"":
				story.begin_dialogue(rewards.pending_story, &"rewards")
			_show_story_line()
		PostWaveRewards.Step.SHOP:
			_open_shop()
		PostWaveRewards.Step.HUB:
			_show_hub()
		PostWaveRewards.Step.END:
			_finish_run()


func _clear_arena(collect_drops: bool, keep_boss: bool = false) -> void:
	for drop in $Loot.get_children():
		if drop.is_queued_for_deletion():
			continue
		if collect_drops:
			if drop.kind == &"chest":
				_collect_chest(drop.reward_id, drop.amount, drop.reward_data)
			else:
				var bonus := items.on_pickup(drop.kind, drop.amount)
				telemetry.record_loot(drop.kind, drop.amount, StringName(str(drop.reward_data.get("source", "drop"))))
				telemetry.record_loot(drop.kind, bonus, &"pickup_item")
				if drop.kind == &"coin":
					coins += drop.amount + bonus
				else:
					_award_xp(drop.amount + bonus)
		drop.queue_free()
	_clear_combat(keep_boss)


func _on_graphics_changed() -> void:
	death_pops.economy = session.economy_graphics()
	SkillPuffs.economy = death_pops.economy


func _clear_combat(keep_boss: bool = false) -> void:
	element_impacts.clear()
	wave_spawner.clear()
	death_pops.clear()
	for enemy in $Enemies.get_children():
		if keep_boss and (enemy.data.is_boss or enemy.data.is_boss_objective):
			continue
		enemy.queue_free()
	if not keep_boss:
		boss = null
	for projectile in $Projectiles.get_children():
		if projectile is WeaponProjectile:
			projectile.retire()
		else:
			projectile.queue_free()
	for projectile in $EnemyProjectiles.get_children():
		projectile.queue_free()


func _finish_run() -> void:
	if ended:
		return
	if mastery_notice != null: mastery_notice.hide()
	get_node("/root/SceneTransitions").present(&"end")
	rewards.step = PostWaveRewards.Step.END
	_journal(&"victory", {"hp": roundi(player.stats.health), "max_hp": roundi(player.stats.max_health), "coins": coins})
	ended = true
	player.status_effects.clear()
	base_victory = true
	weapon_mastery.record(session, &"victory", wave.difficulty_id, wave.current_wave)
	weapon_mastery.take_pending()
	boss_pending = false
	_sync_music()
	_clear_arena(true)
	var recap := _run_recap_data()
	recap["hell_unlocked_now"] = wave.difficulty_id == &"hard" and session.unlock_hell()
	if wave.current_wave == WaveController.MAX_WAVES:
		session.record_class_victory(player.stats.class_data.id, wave.difficulty_id, weapon_mastery.eligible)
	recap["class_unlocks"] = _record_class_unlocks(true)
	meta_progress.record_run_end(false)
	achievement_tracker.best(&"run_kills", telemetry.kills)
	achievement_tracker.victory(wave.difficulty_id, player.loadout.equipped().size(), player.loadout.used_slots() >= player.stats.root_capacity,
		player.stats.health / maxf(player.stats.max_health, 1.0), story.enabled, player.stats.class_data.id)
	var carried: Array[StringName] = []
	for weapon in player.loadout.equipped(): carried.append(weapon.data.id)
	meta_progress.flush(session, weapon_mastery.eligible, player.stats.class_data.id, carried)
	meta_progress.take_pending_unlocks()
	meta_progress.take_pending_rank_ups()
	meta_progress.take_pending_achievements()
	_add_meta_recap(recap)
	choice_panel.show_end(true, coins, recap)
	_save_completed_report(true)
	session.clear_run()
	_refresh_hud()
	get_tree().paused = true


func _on_endless_requested() -> void:
	if not ended or not base_victory or wave.endless_enabled or wave.current_wave != WaveController.MAX_WAVES:
		return
	wave.endless_enabled = true
	_journal(&"endless", {})
	ended = false
	new_fusion_discoveries.clear()
	choice_panel.visible = false
	player.set_physics_process(true)
	rewards.continue_endless()
	_advance_post_wave_rewards()


func _open_shop() -> void:
	get_node("/root/SceneTransitions").present(&"shop")
	# From the hub, the step stays HUB so "Fertig" returns there.
	var hub_visit := rewards.step == PostWaveRewards.Step.HUB
	if not hub_visit:
		rewards.step = PostWaveRewards.Step.SHOP
	in_shop = true
	arena.set_boss_mood(false)
	_sync_music()
	if not hub_visit or not rewards.shop_opened:
		shop.open_shop(wave.current_wave, player.stats.luck, player.loadout, items)
		rewards.shop_opened = true
	elif shop.offers.size() != ShopController.OFFER_COUNT:
		shop.complete_saved_offers(wave.current_wave, player.stats.luck, player.loadout, items)
	_update_shop_panel()
	get_tree().paused = true
	_save_run()


func _hub_model() -> Dictionary:
	return {"wave": wave.current_wave, "coins": coins, "coins_gained": rewards.hub_coins_gained,
		"levels": rewards.pending_levels, "levels_new": rewards.hub_new_levels,
		"points": rewards.weapon_upgrades.remaining(), "points_new": rewards.hub_new_points,
		"talents_available": talents.enabled and player.stats.class_data.talent_tree != null,
		"can_continue": not player.loadout.equipped().is_empty(),
		"origin": player.get_global_transform_with_canvas().origin,
		"boss_preview": wave.upcoming_boss_waves(wave.current_wave + BonusBooklet.StampPage.COUNT),
		"history": PostWaveHub.run_history(telemetry)}.merged(PostWaveHub.wave_report(telemetry, WaveController.is_boss_wave(wave.current_wave)))


func _enchant_available() -> bool:
	# Same rule as the shop's enchant button: open points or an ascendable Mk IV weapon.
	return rewards.weapon_upgrades.points > 0 or player.loadout.equipped().any(func(weapon: WeaponInstance) -> bool: return weapon.tier >= WeaponLoadout.MAX_TIER)


## Post-wave hub (docs/POST_WAVE_HUB_IMPLEMENTATION.md). Every return from shop,
## talent tree or enchanting comes back here; only the first visit counts coins up.
func _show_hub() -> void:
	if hub == null or rewards.step != PostWaveRewards.Step.HUB or ended:
		return
	# Straight from the loot sweep (or a resume) the arena is already on screen:
	# the hub appears over it without a tooth wipe. Full-screen menus still blend back.
	var transitions := get_node("/root/SceneTransitions")
	if run_flow.phase in [RunFlow.Phase.COMBAT, RunFlow.Phase.BOSS_OVERTIME, RunFlow.Phase.COLLECTING]:
		transitions.mark(&"hub")
	else:
		transitions.present(&"hub")
	run_flow.enter(RunFlow.Phase.HUB)
	arena.set_boss_mood(false)
	choice_panel.hide()
	weapon_chest_panel.hide()
	weapon_enchantment_panel.hide()
	talent_panel.hide()
	shop_panel.visible = false
	var count_up := rewards.present_hub(coins)
	hub.present(_hub_model(), count_up)
	_sync_music()
	get_tree().paused = true
	_refresh_hud()
	_save_run()


func _hub_entry_allowed() -> bool:
	return rewards.step == PostWaveRewards.Step.HUB and hub != null and hub.visible and not ended


func _on_hub_shop() -> void:
	if not _hub_entry_allowed(): return
	hub.hide()
	_open_shop()


func _on_hub_talents() -> void:
	if not _hub_entry_allowed() or not talents.enabled or player.stats.class_data.talent_tree == null: return
	hub.hide()
	get_node("/root/SceneTransitions").present(&"talents")
	talents.prepare(rewards.pending_levels, level - rewards.pending_levels + 1, player.stats.luck)
	talent_panel.hub_mode = true
	talent_panel.present(talents, player.stats, UPGRADES, rewards.pending_levels)
	get_tree().paused = true
	_save_run()


func _on_hub_enchant() -> void:
	# Open for a look even without points; nothing is spent without a choice.
	if not _hub_entry_allowed() or player.loadout.equipped().is_empty(): return
	hub.hide()
	get_node("/root/SceneTransitions").present(&"enchant")
	weapon_enchantment_panel.show_upgrades(rewards.weapon_upgrades, player.loadout, player.stats, items, rewards.upgrade_income, coins, wave.current_wave)
	get_tree().paused = true
	_save_run()


func _on_hub_next() -> void:
	if not _hub_entry_allowed() or player.loadout.equipped().is_empty(): return
	hub.hide()
	rewards.leave_hub()
	_launch_next_wave()


## Resume inside the hub: the open sub-screen (shop, talent or enchant draft) returns.
func restore_hub(shop_open: bool) -> void:
	rewards.absorb_carry()
	if shop_open:
		rewards.shop_opened = true
		get_node("/root/SceneTransitions").present(&"shop")
		if shop.offers.size() != ShopController.OFFER_COUNT:
			shop.complete_saved_offers(wave.current_wave, player.stats.luck, player.loadout, items)
		in_shop = true
		arena.set_boss_mood(false)
		_update_shop_panel()
		get_tree().paused = true
		_sync_music()
		if not rewards.weapon_upgrades.actions.is_empty(): _on_shop_enchant()
		return
	_show_hub()
	if not talents.actions.is_empty():
		_on_hub_talents()
	elif not rewards.weapon_upgrades.actions.is_empty():
		_on_hub_enchant()


func _update_shop_panel() -> void:
	shop_panel.story_timeline.show_progress(story, wave.current_wave)
	shop_panel.set_build_context(player)
	var model := BuildPresentation.shop_view(player, shop, items, relics, wave.current_wave, coins)
	model.upgrade_points = rewards.weapon_upgrades.remaining()
	model.back_to_hub = rewards.step == PostWaveRewards.Step.HUB
	shop_panel.present(model)
	_refresh_hud()

func _on_shop_buy(index: int) -> void:
	if not in_shop:
		return
	var offer := shop.offers[index]
	if offer == null or coins < offer.price:
		return
	if offer.weapon_data != null and not player.loadout.can_acquire(offer.weapon_data, offer.weapon_tier):
		return
	if offer.weapon_data == null and not items.can_acquire(offer):
		return
	var price_factor := items.shop_price_factor()
	var acquired := player.loadout.acquire(offer.weapon_data, offer.weapon_tier, offer.price) if offer.weapon_data != null else items.acquire(offer)
	if not acquired:
		return
	coins -= offer.price
	_journal(&"buy", RunJournal.offer(offer).merged({"coins_left": coins}))
	var purchase_source: Rect2 = shop_panel.offer_buttons[index].icon_rect.get_global_rect()
	telemetry.record_shop_spending(&"weapon" if offer.weapon_data != null else &"item", offer.price)
	achievement_tracker.count_run(&"purchases")
	if offer.weapon_data != null: _track_weapon_tier()
	shop.take_offer(index)
	# Rabattmarken: the remaining open offers get the new discount at once.
	if not is_equal_approx(price_factor, items.shop_price_factor()): shop.reprice(price_factor, items.shop_price_factor())
	_update_shop_panel()
	shop_panel.animate_purchase(purchase_source, offer)
	_save_run()


func _on_shop_sell(index: int) -> void:
	if not in_shop:
		return
	var weapons := player.loadout.equipped()
	var sold := RunJournal.weapon(weapons[index]) if index >= 0 and index < weapons.size() else {}
	var refund := player.loadout.sell(index)
	if refund > 0: _journal(&"sell", sold.merged({"refund": refund}))
	coins += refund
	telemetry.record_loot(&"coin", refund, &"weapon_sale")
	_update_shop_panel()
	_save_run()


func _on_shop_merge(index: int) -> void:
	if not in_shop: return
	if player.loadout.merge_affix_conflict(index):
		var plan := player.loadout.fusion_plan(index)
		if plan != null: weapon_fusion_panel.show_plan(plan)
		return
	var merged_id := str(player.loadout.equipped()[index].data.id) if index >= 0 and index < player.loadout.equipped().size() else ""
	if not player.loadout.merge(index): return
	_journal(&"merge", {"weapon": merged_id})
	achievement_tracker.add(&"fusions")
	_track_weapon_tier()
	_update_shop_panel()
	shop_panel.animate_equipment(index)
	_save_run()


func _track_weapon_tier() -> void:
	for weapon in player.loadout.equipped(): achievement_tracker.best(&"max_weapon_tier", weapon.tier)


func _on_shop_evolve(index: int, recipe_id: StringName) -> void:
	if not in_shop: return
	var plan := player.loadout.fusion_plan(index, WeaponEvolutions.by_id(recipe_id), items)
	if plan != null and plan.recipe_id == recipe_id: weapon_fusion_panel.show_plan(plan)


func _on_fusion_confirmed(plan: WeaponFusionPlan) -> void:
	if not in_shop or not weapon_fusion_panel.visible or weapon_fusion_panel.plan != plan: return
	if not player.loadout.commit_fusion(plan, items, rewards.weapon_upgrades):
		weapon_fusion_panel.confirm_button.disabled = true
		weapon_fusion_panel.refund_label.text = "Ausgangswaffen verändert"
		return
	weapon_fusion_panel.hide()
	weapon_fusion_panel.plan = null
	var fused := player.loadout.equipped()
	_journal(&"evolve" if plan.recipe_id != &"" else &"merge", {"recipe": str(plan.recipe_id), "result": RunJournal.weapon(fused[-1]) if not fused.is_empty() else {}})
	achievement_tracker.add(&"evolutions" if plan.recipe_id != &"" else &"fusions")
	_track_weapon_tier()
	if plan.recipe_id != &"" and session.discover_fusion(plan.recipe_id):
		new_fusion_discoveries.append(str(plan.recipe_id))
	shop_panel.close_details()
	_update_shop_panel()
	shop_panel.animate_equipment(player.loadout.equipped().size() - 1)
	_save_run()
	if plan.refund() > 0: _on_shop_enchant()


func _on_shop_enchant(uid: int = 0) -> void:
	if not in_shop or weapon_fusion_panel.visible: return
	if rewards.weapon_upgrades.points <= 0 and not player.loadout.equipped().any(func(weapon: WeaponInstance) -> bool: return weapon.tier >= WeaponLoadout.MAX_TIER): return
	shop_panel.close_details()
	shop_panel.hide()
	if uid != 0:
		for weapon in player.loadout.equipped():
			if weapon.get_instance_id() == uid: rewards.weapon_upgrades.cursor = {"target_uid": weapon.instance_uid}
	weapon_enchantment_panel.show_upgrades(rewards.weapon_upgrades, player.loadout, player.stats, items, rewards.upgrade_income, coins, wave.current_wave)


func _on_shop_reroll() -> void:
	if not in_shop or coins < shop.reroll_price() or not shop.can_reroll():
		return
	var price := shop.reroll_price()
	_journal(&"reroll", {"price": price, "rejected": RunJournal.offers(shop.offers)})
	coins -= price
	telemetry.record_shop_spending(&"reroll", price)
	achievement_tracker.add(&"rerolls")
	shop.reroll(wave.current_wave, player.stats.luck, player.loadout, items)
	_update_shop_panel()
	_save_run()


func _on_shop_reserve(index: int) -> void:
	if not in_shop or not shop.toggle_reservation(index):
		return
	_update_shop_panel()
	_save_run()


func _on_shop_continue() -> void:
	if not in_shop or weapon_fusion_panel.visible or weapon_enchantment_panel.visible:
		return
	if rewards.step == PostWaveRewards.Step.HUB:
		shop_panel.close_details()
		shop_panel.visible = false
		_show_hub()
		return
	if player.loadout.equipped().is_empty():
		return
	shop_panel.visible = false
	in_shop = false
	_launch_next_wave()


## Shared end of the intermission: legacy shop "Welle starten" and hub "Nächste Welle".
func _launch_next_wave() -> void:
	_journal(&"shop_leave", {"coins": coins, "left": RunJournal.offers(shop.offers), "weapons": _journal_weapons(),
		"items": items.owned.duplicate(), "hub": rewards.hub_enabled, "shop_opened": rewards.shop_opened})
	boss_pending = false
	_clear_arena(false)
	player.global_position = arena.arena_size / 2.0
	var next_wave := wave.current_wave + 1
	var boss_dialogue := StoryCatalog.before_boss(next_wave)
	if story.enabled and not wave.endless_enabled and boss_dialogue != &"" and story.greeted_boss_wave < next_wave:
		player.get_node("Camera2D").force_update_scroll()
		story.begin_dialogue(boss_dialogue, &"wave")
		_show_story_line()
		return
	_start_combat_wave()


func _on_player_died() -> void:
	if ended:
		return
	if mastery_notice != null: mastery_notice.hide()
	get_node("/root/SceneTransitions").present(&"end")
	_journal(&"death", {"killer": str(player.hit_source), "wave_time": snappedf(telemetry.elapsed - telemetry.wave_started_at, 0.1), "enemies": $Enemies.get_child_count(),
		"enemy_projectiles": _enemy_projectile_count(), "boss": BossEncounter.primary($Enemies) != null,
		"recent_taken_per_min": roundi(telemetry.taken_per_minute()), "statuses": player.status_effects.save_data()})
	ended = true
	player.status_effects.clear()
	hud.chests_label.text = str(telemetry.wave_chests_found)
	hud.chests_label.tooltip_text = "In dieser Welle eingesammelt"
	hud.update_ailments(player.status_effects)
	_sync_music()
	_clear_arena(false)
	shop_panel.visible = false
	var recap := _run_recap_data()
	recap["class_unlocks"] = _record_class_unlocks(base_victory)
	meta_progress.record_run_end(true, not base_victory)
	achievement_tracker.best(&"run_kills", telemetry.kills)
	if base_victory: achievement_tracker.best(&"endless_wave", wave.current_wave)
	meta_progress.flush(session, weapon_mastery.eligible)
	_add_meta_recap(recap)
	choice_panel.show_end(false, coins, recap)
	_save_completed_report(false)
	session.clear_run()
	get_tree().paused = true


## Classes this finished run opens (ClassUnlocks); endless deaths after a
## wave-20 victory still count as a victory.
func _record_class_unlocks(victory: bool) -> Array[String]:
	return session.record_class_unlocks(player.loadout.equipped(), wave.current_wave, victory, wave.difficulty_id, weapon_mastery.eligible)


## Weapons this run opened and the closest next goals ("Fast geschafft").
func _add_meta_recap(recap: Dictionary) -> void:
	recap["weapon_unlocks"] = meta_progress.unlocks.duplicate()
	recap["near_unlocks"] = session.near_unlocks() if weapon_mastery.eligible else []
	recap["kill_ranks"] = meta_progress.rank_ups.duplicate()
	recap["achievements"] = meta_progress.achievements.duplicate()
	recap["near_achievements"] = session.near_achievements(meta_progress.touched_stats) if weapon_mastery.eligible else []
	recap["near_kill_ranks"] = session.near_kill_ranks(meta_progress.run_weapon_kills.keys()) if weapon_mastery.eligible else []


func _save_completed_report(won: bool) -> void:
	var report := RunReport.wrap(_run_recap_data(), story.enabled)
	report["outcome"] = "victory" if won or base_victory else "death"
	report["ended_by"] = "completion" if won else "death"
	session.save_run_report(report)


func _run_recap_data() -> Dictionary:
	return {
		"player_stats": player.stats.to_save_data(),
		"class_id": str(player.stats.class_data.id),
		"difficulty_id": str(wave.difficulty_id),
		"endless_enabled": wave.endless_enabled,
		"base_victory": base_victory,
		"weapon_mastery": weapon_mastery.save_data(),
		"new_fusion_discoveries": new_fusion_discoveries.duplicate(),
		"wave_reached": wave.current_wave,
		"final_level": level,
		"coins_left": coins,
		"weapons": player.loadout.save_data(),
		"items": items.owned.duplicate(),
		"relics": relics.owned.duplicate(),
		"talents": talents.save_data(),
		"telemetry": telemetry.save_data(),
		"waves": telemetry.wave_summaries(),
		"journal": journal.save_data(),
		"arena_size": [arena.arena_size.x, arena.arena_size.y],
	}


func _nearest_enemy_distance() -> float:
	var best := INF
	var at := player.global_position
	for enemy: Enemy in $Enemies.get_children():
		if enemy.death_resolved or enemy.data.is_boss_objective or enemy.loot_goblin != null: continue
		best = minf(best, at.distance_squared_to(enemy.global_position))
	return sqrt(best) if best < INF else INF


func _journal(kind: StringName, data: Dictionary = {}) -> void:
	journal.add(kind, wave.current_wave, telemetry.elapsed, data)


func _journal_weapons() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for weapon in player.loadout.equipped(): result.append(RunJournal.weapon(weapon))
	return result


func _enchantment_actions() -> Array[Dictionary]:
	var by_uid := {}
	for weapon in player.loadout.equipped(): by_uid[weapon.instance_uid] = str(weapon.data.id)
	var result: Array[Dictionary] = []
	for action in rewards.weapon_upgrades.actions:
		result.append({"weapon": by_uid.get(str(action.uid), ""), "id": str(action.id), "coins": int(action.get("coins", 0))})
	return result


func _journal_enchantments(planned: Array[Dictionary], gold: int, in_shop_panel: bool) -> void:
	if planned.is_empty(): return
	_journal(&"enchant", {"actions": planned, "coins": gold, "shop": in_shop_panel,
		"weapons": _journal_weapons(), "points_left": rewards.weapon_upgrades.points})


func _combat_build_snapshot() -> Dictionary:
	return {"class_id": str(player.stats.class_data.id), "class_version": player.stats.class_data.rules_version, "player_stats": player.stats.to_save_data(), "weapons": player.loadout.save_data(),
		"talents": talents.save_data(),
		"items": items.owned.duplicate(), "relics": relics.owned.duplicate(),
		"upgrade_points": rewards.weapon_upgrades.points}


func debug_start_wave(number: int) -> void:
	if not DebugRunControls.allowed() or player.loadout.equipped().is_empty():
		return
	weapon_mastery.eligible = false
	talent_panel.hide()
	talents.actions.clear()
	talents.tiers.clear()
	if hub != null: hub.hide()
	rewards.leave_hub()
	run_flow.enter(RunFlow.Phase.COMBAT)
	element_impacts.clear()
	death_pops.clear()
	wave.active = false
	# Remove immediately while paused so old loot callbacks and attacks cannot
	# leak into the freshly started wave.
	for container in [$Enemies, $Projectiles, $EnemyProjectiles, $Loot]:
		for child in container.get_children():
			child.free()
	boss = null
	boss_pending = false
	collecting_wave_loot = false
	wave_loot_remaining = 0
	ended = false
	in_shop = false
	starter_pending = false
	choice_panel.visible = false
	weapon_chest_panel.hide()
	weapon_enchantment_panel.hide()
	weapon_fusion_panel.hide()
	weapon_fusion_panel.plan = null
	shop_panel.visible = false
	game_menu.visible = false
	player.set_physics_process(true)
	player.velocity = Vector2.ZERO
	player.global_position = arena.arena_size / 2.0
	player.hurt_time = 0.0
	player.dodge_time = 0.0
	player.status_effects.clear()
	player.sprite.modulate = Color.WHITE
	var configured_stats := player.stats.to_save_data()
	configured_stats["health"] = player.stats.max_health
	configured_stats["shield_charges"] = 0
	configured_stats["regen_progress"] = 0.0
	player.stats.load_save_data(configured_stats, player.stats.class_save_data())
	# A pending strike may still retain a reference to a removed enemy.
	player.loadout.restore(player.loadout.save_data())
	player.dash.reset_wave()
	player.class_combat.reset_wave()
	player.dash_cut.reset_wave()
	player.molar_skills.reset_wave()
	player.assassin_skills.reset_wave()
	player.reset_skill_modules()
	rewards.begin_wave(coins)
	wave.current_wave = clampi(number, 1, WaveController.MAX_WAVES) - 1
	wave.next_profile_id = &""
	var profile_id := wave.prepare_next_wave_profile()
	telemetry.begin_wave(wave.current_wave + 1, profile_id, _combat_build_snapshot())
	journal.add(&"wave_start", wave.current_wave + 1, telemetry.elapsed, {"profile": str(profile_id), "coins": coins, "level": level,
		"hp": roundi(player.stats.health), "max_hp": roundi(player.stats.max_health)})
	wave.start_next_wave()
	hud.announce_wave_theme(wave.current_profile())
	if not story.enabled:
		arena.set_free_run_wave(wave.current_wave)
	arena.set_boss_mood(WaveController.is_boss_wave(wave.current_wave))
	items.on_wave_start()
	relics.on_wave_start()
	synergies.reset_wave()
	_sync_music()
	_refresh_hud()
	_save_run()


func _restart() -> void:
	if _show_end_epilogue(&"restart"): return
	session.clear_run()
	get_tree().paused = false
	if session.test_scenario_id != &"":
		get_node("/root/SceneTransitions").change_scene("res://scenes/game/game.tscn")
	else:
		session.setup_requested = true
		get_node("/root/SceneTransitions").change_scene("res://scenes/ui/game_menu.tscn")


func _on_end_main_menu() -> void:
	if _show_end_epilogue(&"main_menu"): return
	get_tree().paused = false
	get_node("/root/SceneTransitions").change_scene("res://scenes/ui/game_menu.tscn")


func _show_end_epilogue(next: StringName) -> bool:
	if not ended or not base_victory or not story.enabled or rewards.pending_story == &"": return false
	story.begin_dialogue(rewards.pending_story, next)
	rewards.pending_story = &""
	_show_story_line()
	return true


func _save_run(background: bool = false) -> void:
	if ended or not is_node_ready():
		return
	var profiler := get_node_or_null("CombatDiagnostics") as CombatDiagnostics
	var started := Time.get_ticks_usec() if profiler != null else 0
	session.save_run(RUN_SNAPSHOT.capture(self), background)
	if profiler != null:
		profiler.save_ms = float(Time.get_ticks_usec() - started) / 1000.0


func _restore_run(saved: Dictionary) -> void:
	RUN_SNAPSHOT.restore(self, saved)
	if run_flow.is_combat():
		get_node("/root/SceneTransitions").present(&"combat", false)
	session.selected_difficulty_id = wave.difficulty_id
	_sync_music()


func _sync_music() -> void:
	var chapter := StoryCatalog.chapter(story.chapter_index).id if story.enabled else &""
	if run_flow.phase in [RunFlow.Phase.COLLECTING, RunFlow.Phase.REWARDS, RunFlow.Phase.SHOP, RunFlow.Phase.HUB]:
		music.play_intermission()
	elif story.dialogue_id == &"finale" or (ended and base_victory and not wave.endless_enabled):
		music.play_cue(&"victory", story.dialogue_id == &"finale")
	elif ended:
		music.fade_out_and_stop()
	elif story.travel_target >= 0:
		music.play_cue(StoryCatalog.chapter(story.travel_target).id, true)
	elif story.dialogue_id != &"":
		music.play_cue(chapter, true)
	elif starter_pending and story.enabled:
		music.play_cue(chapter)
	elif run_flow.is_combat():
		music.play_wave(wave.current_wave, chapter, boss_pending)
	else:
		music.play_intermission()


func restore_intermission(saved: Dictionary) -> void:
	RunIntermission.restore(self, saved)


func save_reward_choices() -> Array[Dictionary]:
	return RunIntermission.capture_choices(choice_panel)
