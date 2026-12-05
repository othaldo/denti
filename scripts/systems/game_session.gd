extends Node

signal fps_display_changed(enabled: bool)
signal graphics_changed

const SAVE_VERSION := RunStore.VERSION
const ADAPTIVE_GRAPHICS: Script = preload("res://scripts/systems/adaptive_graphics.gd")
const BOSS_PROJECTILE_WARMUP: Script = preload("res://scripts/enemies/boss_projectile_warmup.gd")
enum GraphicsMode { AUTOMATIC, ECONOMY, FULL }

var settings_data := SessionSettings.new()
var progression_data := ProgressionStore.new()

var save_path: String = "user://run_save.json"
var report_dir: String = "user://run_reports"
var settings_path: String = "user://settings.cfg"
var progression_path: String = "user://progression.cfg"
var resume_requested: bool = false
var pending_start_weapon_id: StringName = &""
var pending_start_class_id: StringName = &"good_old_molar"
var pending_talent_run := false
## New talent runs from the menu end each wave in the optional post-wave hub
## (docs/POST_WAVE_HUB_IMPLEMENTATION.md). Direct scene starts keep the old queue.
var pending_post_wave_hub := false
var setup_requested := false
var selected_difficulty_id: StringName = &"normal"
var selected_story_mode: bool = false
## Weapon meta unlocks apply to the shipped game. Scripted main loops (tests,
## bots, benchmarks) keep the full catalog unless a test enables them.
var weapon_locks_enabled := true
var hell_unlocked: bool:
	get: return progression_data.hell_unlocked
	set(value): progression_data.hell_unlocked = value
var discovered_fusions: Array[String]:
	get: return progression_data.discovered_fusions
	set(value): progression_data.discovered_fusions = value
var master_volume_percent: int:
	get: return settings_data.master_volume_percent
	set(value): settings_data.master_volume_percent = value
var music_volume_percent: int:
	get: return settings_data.music_volume_percent
	set(value): settings_data.music_volume_percent = value
var sfx_volume_percent: int:
	get: return settings_data.sfx_volume_percent
	set(value): settings_data.sfx_volume_percent = value
var show_fps: bool:
	get: return settings_data.show_fps
	set(value): settings_data.show_fps = value
var ui_sounds: bool:
	get: return settings_data.ui_sounds
	set(value): settings_data.ui_sounds = value
var reduced_ui_motion: bool:
	get: return settings_data.reduced_ui_motion
	set(value): settings_data.reduced_ui_motion = value
var graphics_mode: GraphicsMode:
	get: return settings_data.graphics_mode as GraphicsMode
	set(value): settings_data.graphics_mode = value
var controller_symbols: int:
	get: return settings_data.controller_symbols
	set(value): settings_data.controller_symbols = clampi(value, 0, SessionSettings.ControllerMode.DISABLED)
var window_mode: int:
	get: return settings_data.window_mode
var window_size: Vector2i:
	get: return settings_data.window_size
var monitor: int:
	get: return settings_data.monitor
var vsync: bool:
	get: return settings_data.vsync
var fps_limit: int:
	get: return settings_data.fps_limit
var screen_shake: bool:
	get: return settings_data.screen_shake
var enemy_warnings: bool:
	get: return settings_data.enemy_warnings
var damage_numbers: int:
	get: return settings_data.damage_numbers
var report_upload: bool:
	get: return settings_data.report_upload
var report_uploader: ReportUploader
## Scripted main loops (tests, bots) skip the first-start playtest question.
var consent_prompt_enabled := true
## Leer = aus der Plattform abgeleitet; Tests und Vorschauen setzen &"desktop",
## &"web" oder &"mobile", um die jeweilige Einstellungsseite zu prüfen.
var display_profile_override: StringName = &""
var adaptive_graphics: AdaptiveGraphics = ADAPTIVE_GRAPHICS.new()
## Web: steps the canvas resolution down before economy mode takes over.
var render_scale := DynamicRenderScale.new()
## Native canvas height in device pixels; 0 outside the browser. Tests set it.
var native_render_height: float = 0.0
var graphics_sample_us: int = -1
var application_focused: bool = true
var ui_voice: AudioStreamPlayer
var last_ui_cue_ms: int = -1000
var code_entry_unlocked: bool:
	get: return settings_data.code_entry_unlocked
	set(value): settings_data.code_entry_unlocked = value
var settings_visit_streak: int = 0
var test_scenario_id: StringName = &""
var test_save_path: String = "user://test_arena_run.json"
var protected_run_context: Dictionary = {}


func _ready() -> void:
	weapon_locks_enabled = get_tree().get_script() == null
	consent_prompt_enabled = weapon_locks_enabled
	if DisplayServer.is_touchscreen_available():
		_update_mobile_scale()
		get_tree().root.size_changed.connect(_update_mobile_scale)
	load_progression()
	settings_data.load_from(settings_path)
	apply_display()
	apply_volume()
	apply_graphics()
	if OS.has_feature("web") and not get_tree().root.size_changed.is_connected(apply_render_scale):
		get_tree().root.size_changed.connect(apply_render_scale)
	if DisplayServer.get_name() != "headless":
		add_child(BOSS_PROJECTILE_WARMUP.new())
	fps_display_changed.emit(show_fps)
	report_uploader = ReportUploader.new()
	report_uploader.enabled = report_upload
	add_child(report_uploader)
	if ui_voice == null:
		ui_voice = AudioStreamPlayer.new()
		ui_voice.process_mode = Node.PROCESS_MODE_ALWAYS
		ui_voice.bus = &"SFX"
		ui_voice.stream = preload("res://assets/audio/sfx/pickup.wav")
		ui_voice.volume_db = -22.0
		add_child(ui_voice)


func _update_mobile_scale() -> void:
	var target := mobile_base_size(DisplayServer.window_get_size())
	if get_tree().root.content_scale_size != target:
		get_tree().root.content_scale_size = target


static func mobile_base_size(screen_size: Vector2i) -> Vector2i:
	return Vector2i(720, 1280) if screen_size.y > screen_size.x else Vector2i(1040, 600)


func economy_graphics() -> bool:
	return use_economy_graphics(graphics_mode, adaptive_graphics.economy)


static func use_economy_graphics(mode: int, automatic_economy: bool) -> bool:
	return mode == GraphicsMode.ECONOMY or mode == GraphicsMode.AUTOMATIC and automatic_economy


func begin_graphics_run() -> void:
	adaptive_graphics.reset()
	render_scale.suspend()
	graphics_sample_us = -1
	apply_graphics()


func suspend_graphics_sampling() -> void:
	graphics_sample_us = -1
	adaptive_graphics.suspend()
	render_scale.suspend()


## The browser steps its resolution down first; desktop drops straight to economy.
func uses_render_steps() -> bool:
	return display_profile() == &"web" and graphics_mode == GraphicsMode.AUTOMATIC


## Rendered height in device pixels while steps apply; 0 = native or unknown.
func render_height() -> int:
	if not uses_render_steps() or native_render_height <= 0.0:
		return 0
	var height := DynamicRenderScale.render_height(native_render_height, settings_data.web_render_height)
	return height if height < roundi(native_render_height) else 0


func apply_render_scale() -> void:
	var scale := 1.0
	if uses_render_steps() and not economy_graphics() and native_render_height > 0.0:
		scale = DynamicRenderScale.scale_for(native_render_height, settings_data.web_render_height)
	var measured := DynamicRenderScale.apply(scale)
	if measured > 0.0 and not is_equal_approx(measured, native_render_height):
		native_render_height = measured
		# The first call only learns the window; apply the stored cap now.
		if uses_render_steps() and settings_data.web_render_height > 0:
			DynamicRenderScale.apply(DynamicRenderScale.scale_for(native_render_height, settings_data.web_render_height))


## One step down; at the floor the economy fallback takes over.
func step_render_down() -> void:
	var current := DynamicRenderScale.render_height(native_render_height, settings_data.web_render_height)
	var next := DynamicRenderScale.next_cap(current)
	if next <= 0:
		adaptive_graphics.economy = true
		apply_graphics()
		return
	settings_data.web_render_height = next
	_save_settings()
	apply_render_scale()


func update_graphics_performance(combat_active: bool) -> void:
	if graphics_mode != GraphicsMode.AUTOMATIC or not combat_active or get_tree().paused or not application_focused:
		suspend_graphics_sampling()
		return
	var now := Time.get_ticks_usec()
	var previous := graphics_sample_us
	graphics_sample_us = now
	if previous < 0:
		return
	var frame_seconds := float(now - previous) / 1000000.0
	if uses_render_steps() and native_render_height > 0.0:
		if not adaptive_graphics.economy and render_scale.observe_frame(frame_seconds):
			step_render_down()
	elif adaptive_graphics.observe_frame(frame_seconds):
		apply_graphics()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_PREDELETE]:
		RunStore.finish_pending()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		application_focused = false
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		application_focused = true
	if what in [NOTIFICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_IN]:
		suspend_graphics_sampling()


func set_graphics_mode(mode: int) -> void:
	graphics_mode = clampi(mode, 0, 2) as GraphicsMode
	# Choosing a mode starts the resolution search over at native size.
	settings_data.web_render_height = 0
	begin_graphics_run()
	_save_settings()


func set_controller_symbols(mode: int) -> void:
	controller_symbols = mode
	_save_settings()
	get_node("/root/GameInput").apply_preferences()


func apply_graphics() -> void:
	# Viewport stretching caps 2D pixel work; logical UI/input dimensions stay intact.
	# Im Viewport-Modus rendert Godot genau in der logischen Layoutgröße; eine
	# freie Vollbild-Auflösung ließe sich daher nicht ohne Layoutänderung bauen.
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT if economy_graphics() else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	apply_render_scale()
	graphics_changed.emit()


func has_run() -> bool:
	return load_run() != {}


func visit_settings_for_code_entry() -> void:
	if code_entry_unlocked:
		return
	settings_visit_streak += 1
	if settings_visit_streak >= 7:
		code_entry_unlocked = true
		_save_settings()


func begin_test_run(id: StringName) -> bool:
	if not code_entry_unlocked or TestArenaCatalog.by_id(id) == null:
		return false
	end_test_run()
	protected_run_context = {"save_path": save_path, "difficulty": selected_difficulty_id, "story": selected_story_mode}
	test_scenario_id = id
	save_path = test_save_path
	clear_run()
	selected_difficulty_id = &"normal"
	selected_story_mode = false
	resume_requested = false
	return true


func end_test_run() -> void:
	if test_scenario_id == &"":
		return
	clear_run()
	save_path = protected_run_context["save_path"]
	selected_difficulty_id = protected_run_context["difficulty"]
	selected_story_mode = protected_run_context["story"]
	test_scenario_id = &""
	protected_run_context.clear()
	resume_requested = false


func load_run() -> Dictionary:
	return RunStore.load_run(save_path)


func save_run(data: Dictionary, background: bool = false) -> Error:
	data["version"] = SAVE_VERSION
	var error := RunStore.save_run_background(save_path, data) if background else RunStore.save_run(save_path, data)
	if error != OK:
		push_warning("Spielstand konnte nicht gespeichert werden: %s" % save_path)
	return error


func clear_run() -> void:
	RunStore.clear(save_path)

func load_progression() -> void:
	progression_data.load_from(progression_path)

func discover_fusion(id: StringName) -> bool:
	if test_scenario_id != &"" or WeaponEvolutions.by_id(id) == null or discovered_fusions.has(str(id)):
		return false
	discovered_fusions.append(str(id))
	if _save_progression() != OK:
		discovered_fusions.pop_back()
		return false
	return true


func _save_progression() -> Error:
	return progression_data.save_to(progression_path)

## Good Old Molar is always open; every other class follows ClassUnlocks.
## Scripted runs (tests, bots) keep the regular classes open like weapons; the
## Nekrodent stays locked there unless a test unlocks it explicitly.
func class_unlocked(id: StringName) -> bool:
	if ClassCatalog.by_id(id) == null: return false
	if ClassUnlocks.rule(id) == null or str(id) in progression_data.unlocked_classes: return true
	if id == ClassCatalog.NECRODENT_ID: return progression_data.necrodent_debug_unlocked
	return not weapon_locks_enabled or test_scenario_id != &""


## Adds run counters and an optional class victory to the lifetime progress.
## Returns weapons that opened through it; they are marked as fresh.
## `victory_weapons` are the base ids carried at the victory; weapons owned by
## the winning class (open_for_class) open for every class through it.
## `peaks`: best wave-end attribute values of the run ("peak_<key>").
func add_meta_progress(counts: Dictionary, victory_class: StringName = &"", victory_weapons: Array[StringName] = [], peaks: Dictionary = {}) -> Array[String]:
	var gained: Array[String] = []
	if test_scenario_id != &"": return gained
	var before := progression_data.meta_snapshot()
	for key in MetaCounters.KEYS:
		var amount := int(counts.get(key, 0))
		if amount > 0: progression_data.counters[key] = int(progression_data.counters.get(key, 0)) + amount
	for attribute in WeaponUnlocks.tracked_attributes():
		var key := WeaponUnlocks.peak_key(attribute)
		var value := int(peaks.get(key, 0))
		if value > int(progression_data.stats.get(key, 0)): progression_data.stats[key] = value
	if victory_class != &"" and ClassCatalog.by_id(victory_class) != null and str(victory_class) not in progression_data.class_victories:
		progression_data.class_victories.append(str(victory_class))
	if victory_class != &"":
		for id in victory_weapons:
			var entry := WeaponUnlocks.rule(id)
			if entry != null and entry.open_for_class == victory_class and str(id) not in progression_data.victory_weapons:
				progression_data.victory_weapons.append(str(id))
	for id in WeaponUnlocks.newly_unlocked(before, progression_data):
		gained.append(str(id))
		_mark_fresh("weapon:" + str(id))
	# Item unlocks share the list; the prefix keeps them apart from weapon ids.
	for id in ItemUnlocks.newly_unlocked(before, progression_data):
		gained.append("item:" + str(id))
	_save_progression()
	return gained


## Locked weapons and classes closest to opening by counters, for the run end.
func near_unlocks(limit: int = 3) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in WeaponUnlocks.ALL:
		if entry.counter == &"" and entry.attribute == &"" or WeaponUnlocks.unlocked(entry.weapon_id, progression_data): continue
		var progress := WeaponUnlocks.progress(entry.weapon_id, progression_data)
		if progress.y <= 0 or progress.x <= 0: continue
		result.append({"id": str(entry.weapon_id), "current": progress.x, "goal": progress.y,
			"fraction": float(progress.x) / float(progress.y), "text": WeaponUnlocks.requirement(entry.weapon_id, progression_data)})
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.fraction > b.fraction)
	return result.slice(0, limit)


func is_fresh(key: String) -> bool:
	return key in progression_data.fresh_unlocks


## A fresh unlock was tried: drop its "Neu" badge.
func mark_seen(key: String) -> void:
	if progression_data.fresh_unlocks.has(key):
		progression_data.fresh_unlocks.erase(key)
		_save_progression()


func _mark_fresh(key: String) -> void:
	if not progression_data.fresh_unlocks.has(key): progression_data.fresh_unlocks.append(key)


## Testmenü: open every class and weapon in the local profile.
func debug_unlock_all() -> Error:
	if not DebugRunControls.allowed() or test_scenario_id != &"": return ERR_UNAVAILABLE
	return _unlock_everything()


## Code eingeben: the same unlock, for builds without the Testmenü (web).
func code_unlock_all() -> Error:
	if not code_entry_unlocked or test_scenario_id != &"": return ERR_UNAVAILABLE
	return _unlock_everything()


func _unlock_everything() -> Error:
	for entry in WeaponUnlocks.ALL:
		if entry.counter != &"":
			progression_data.counters[str(entry.counter)] = maxi(int(progression_data.counters.get(str(entry.counter), 0)), entry.amount)
		elif entry.attribute != &"":
			var key := WeaponUnlocks.peak_key(entry.attribute)
			progression_data.stats[key] = maxi(int(progression_data.stats.get(key, 0)), entry.amount)
		elif str(entry.class_victory) not in progression_data.class_victories:
			progression_data.class_victories.append(str(entry.class_victory))
		if entry.open_for_class != &"" and str(entry.weapon_id) not in progression_data.victory_weapons:
			progression_data.victory_weapons.append(str(entry.weapon_id))
	for entry in ItemUnlocks.ALL:
		progression_data.counters[str(entry.counter)] = maxi(int(progression_data.counters.get(str(entry.counter), 0)), entry.amount)
	for entry in ClassUnlocks.ALL:
		if str(entry.class_id) not in progression_data.unlocked_classes: progression_data.unlocked_classes.append(str(entry.class_id))
	return _save_progression()


## Stores every class a finished run qualifies for; returns the new ones.
func record_class_unlocks(weapons: Array[WeaponInstance], wave: int, victory: bool, difficulty: StringName, eligible: bool) -> Array[String]:
	var gained: Array[String] = []
	if not eligible or test_scenario_id != &"": return gained
	for id in ClassUnlocks.earned(progression_data.unlocked_classes, weapons, wave, victory, difficulty):
		var was_open := class_unlocked(StringName(id))
		progression_data.unlocked_classes.append(id)
		if not was_open:
			gained.append(id)
			_mark_fresh("class:" + id)
	if not gained.is_empty() and _save_progression() != OK:
		for id in gained: progression_data.unlocked_classes.erase(id)
		gained.clear()
	return gained


func debug_unlock_necrodent() -> Error:
	if not DebugRunControls.allowed() or test_scenario_id != &"":
		return ERR_UNAVAILABLE
	if class_unlocked(ClassCatalog.NECRODENT_ID):
		return OK
	progression_data.necrodent_debug_unlocked = true
	var result := _save_progression()
	if result != OK:
		progression_data.necrodent_debug_unlocked = false
	return result


func record_class_victory(id: StringName, difficulty: StringName, eligible: bool) -> bool:
	if not eligible or test_scenario_id != &"" or id not in ClassCatalog.MASTERY_CLASSES:
		return false
	if WeaponMasteries.difficulty_rank(difficulty) < WeaponMasteries.difficulty_rank(&"hard"):
		return false
	var key := str(id)
	if key in progression_data.class_wins:
		return false
	var was_unlocked := class_unlocked(ClassCatalog.NECRODENT_ID)
	progression_data.class_wins.append(key)
	if _save_progression() != OK:
		progression_data.class_wins.erase(key)
		return false
	return not was_unlocked and class_unlocked(ClassCatalog.NECRODENT_ID)


func record_weapon_mastery(id: StringName, flags: int) -> Array[String]:
	if test_scenario_id != &"" or not WeaponMasteries.valid_weapon(id): return []
	var before := mastery_flags(id)
	var gained := (flags & WeaponMasteries.all_flags()) & ~before
	if gained == 0: return []
	progression_data.weapon_masteries[str(id)] = before | gained
	if _save_progression() != OK:
		if before > 0: progression_data.weapon_masteries[str(id)] = before
		else: progression_data.weapon_masteries.erase(str(id))
		return []
	return WeaponMasteries.ids_for(gained)


## Adds run kills per weapon to the profile. Returns the reached ranks as
## "weapon_id:rank_id"; nothing is awarded when saving fails.
func add_weapon_kills(counts: Dictionary) -> Array[String]:
	var gained: Array[String] = []
	if test_scenario_id != &"": return gained
	var before := progression_data.weapon_kills.duplicate()
	for id in counts:
		var key := str(WeaponKillRanks.canonical_id(StringName(str(id))))
		var amount := int(counts[id])
		if key == "" or amount <= 0: continue
		var old := int(progression_data.weapon_kills.get(key, 0))
		progression_data.weapon_kills[key] = old + amount
		for rank in WeaponKillRanks.crossed(old, old + amount): gained.append("%s:%s" % [key, rank.id])
	if _save_progression() != OK:
		progression_data.weapon_kills = before
		gained.clear()
	return gained


## The closest open kill rank of the weapons used in this run.
func near_kill_ranks(weapon_ids: Array, limit: int = 1) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id in weapon_ids:
		var kills := weapon_kills(StringName(str(id)))
		var next := WeaponKillRanks.next_rank(kills)
		if next == null or not WeaponKillRanks.valid_weapon(StringName(str(id))): continue
		result.append({"id": str(id), "rank": str(next.id), "current": kills, "goal": next.kills, "fraction": float(kills) / float(next.kills)})
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.fraction > b.fraction)
	return result.slice(0, limit)


func weapon_kills(id: StringName) -> int:
	return int(progression_data.weapon_kills.get(str(id), 0))


## Cosmetic finish shown on this weapon (WeaponFinishes), &"" for none.
func weapon_finish(id: StringName) -> StringName:
	var base := WeaponKillRanks.canonical_id(id)
	if base == &"": return &""
	var kills := weapon_kills(base)
	var chosen := StringName(str(progression_data.weapon_finishes.get(str(base), "")))
	if chosen == WeaponFinishes.NONE: return &""
	if chosen != &"" and WeaponFinishes.unlocked(chosen, kills): return chosen
	var rank := WeaponKillRanks.rank_at(kills)
	return rank.finish if rank != null else &""


func set_weapon_finish(id: StringName, finish: StringName) -> bool:
	var base := WeaponKillRanks.canonical_id(id)
	if base == &"" or not (finish == WeaponFinishes.NONE or WeaponFinishes.unlocked(finish, weapon_kills(base))): return false
	var before: Variant = progression_data.weapon_finishes.get(str(base), null)
	progression_data.weapon_finishes[str(base)] = str(finish)
	if _save_progression() != OK:
		if before == null: progression_data.weapon_finishes.erase(str(base))
		else: progression_data.weapon_finishes[str(base)] = before
		return false
	return true


## Adds run achievement stats (sums) and bests, then awards every achievement
## the profile now reaches, including ones from ranks, seals and unlocks.
func add_achievement_stats(sums: Dictionary, bests: Dictionary = {}) -> Array[String]:
	if test_scenario_id != &"": return []
	var before_stats := progression_data.stats.duplicate()
	var before_earned := progression_data.achievements.duplicate()
	for key in sums:
		var amount := int(sums[key])
		if amount > 0 and Achievements.tracked(StringName(str(key)), AchievementData.Mode.TOTAL):
			progression_data.stats[str(key)] = int(progression_data.stats.get(str(key), 0)) + amount
	for key in bests:
		if Achievements.tracked(StringName(str(key)), AchievementData.Mode.BEST):
			progression_data.stats[str(key)] = maxi(int(progression_data.stats.get(str(key), 0)), int(bests[key]))
	var gained := Achievements.newly_reached(progression_data)
	if progression_data.stats == before_stats and gained.is_empty(): return gained
	if _save_progression() != OK:
		progression_data.stats = before_stats
		progression_data.achievements.assign(before_earned)
		gained.clear()
	return gained


## Closest open achievements whose stat this run moved, for the run end.
## Hidden and one-off goals are skipped; each stat offers only its next tier.
func near_achievements(touched: Array, limit: int = 2) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var seen := {}
	for definition in AchievementCatalog.ALL:
		var stat := str(definition.stat)
		if definition.hidden or definition.goal <= 1 or definition.mode == AchievementData.Mode.DERIVED: continue
		if not touched.has(stat) or seen.has(stat) or str(definition.id) in progression_data.achievements: continue
		seen[stat] = true
		var current := Achievements.value(definition, progression_data)
		if current <= 0: continue
		result.append({"id": str(definition.id), "current": current, "goal": definition.goal, "fraction": float(current) / float(definition.goal)})
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.fraction > b.fraction)
	return result.slice(0, limit)


func item_unlocked(id: StringName) -> bool:
	if not weapon_locks_enabled or test_scenario_id != &"": return true
	return ItemUnlocks.unlocked(id, progression_data)


func weapon_unlocked(id: StringName, class_id: StringName = &"") -> bool:
	if not weapon_locks_enabled or test_scenario_id != &"": return true
	return WeaponUnlocks.unlocked(id, progression_data, class_id)


func mastery_flags(id: StringName) -> int:
	return int(progression_data.weapon_masteries.get(str(id), 0))


func can_select_difficulty(id: StringName) -> bool:
	return DifficultyCatalog.by_id(id).id == id and (id != &"hell" or hell_unlocked)


func select_difficulty(id: StringName) -> bool:
	if not can_select_difficulty(id):
		return false
	selected_difficulty_id = id
	return true


func unlock_hell() -> bool:
	if test_scenario_id != &"" or hell_unlocked:
		return false
	hell_unlocked = true
	if _save_progression() != OK:
		hell_unlocked = false
		return false
	return true


func save_run_report(report: Dictionary) -> String:
	if test_scenario_id != &"":
		return ""
	var directory := ProjectSettings.globalize_path(report_dir)
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		push_warning("Run-Bericht konnte nicht gespeichert werden: %s" % directory)
		return ""
	var path := "%s/run_%d_%d.json" % [report_dir, int(Time.get_unix_time_from_system()), Time.get_ticks_usec()]
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_warning("Run-Bericht konnte nicht gespeichert werden: %s" % path)
		return ""
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	if report_uploader != null and report_upload:
		report_uploader.enqueue(report.merged({"player_id": player_id()}))
	return path


## Anonymous random id, created on first use and kept in the settings file.
func player_id() -> String:
	if settings_data.player_id == "":
		settings_data.player_id = Crypto.new().generate_random_bytes(16).hex_encode()
		_save_settings()
	return settings_data.player_id


## True once on a fresh install while a report server is configured.
func should_ask_report_consent() -> bool:
	return consent_prompt_enabled and ReportUploader.configured() and not settings_data.report_consent_asked and test_scenario_id == &""


func answer_report_consent(enabled: bool) -> void:
	set_report_upload(enabled)


## Any explicit choice, in the prompt or the settings, answers the question.
func set_report_upload(enabled: bool) -> void:
	settings_data.report_upload = enabled
	settings_data.report_consent_asked = true
	if report_uploader != null:
		report_uploader.enabled = enabled
		if enabled: report_uploader.flush()
		else: report_uploader.clear()
	_save_settings()


func set_master_volume(value: int) -> void:
	master_volume_percent = clampi(value, 0, 100)
	apply_volume()
	_save_settings()


func set_music_volume(value: int) -> void:
	music_volume_percent = clampi(value, 0, 100)
	apply_volume()
	_save_settings()


func set_sfx_volume(value: int) -> void:
	sfx_volume_percent = clampi(value, 0, 100)
	apply_volume()
	_save_settings()


func apply_volume() -> void:
	for bus_name in [&"Master", &"Music", &"SFX"]:
		var bus_index := AudioServer.get_bus_index(bus_name)
		if bus_index < 0:
			continue
		var percent := master_volume_percent if bus_name == &"Master" else music_volume_percent if bus_name == &"Music" else sfx_volume_percent
		AudioServer.set_bus_volume_linear(bus_index, float(percent) / 100.0)


## Desktop zeigt Fenster-, Monitor- und Bildratenoptionen; der Browser nur
## Vollbild; Mobilgeräte laufen ohnehin im Vollbild und behalten das Limit.
func display_profile() -> StringName:
	if display_profile_override != &"":
		return display_profile_override
	if OS.has_feature("web"):
		return &"web"
	if OS.has_feature("mobile"):
		return &"mobile"
	return &"desktop"


func apply_display() -> void:
	var profile := display_profile()
	Engine.max_fps = 0 if profile == &"web" else settings_data.fps_limit
	if DisplayServer.get_name() == "headless":
		return
	if profile == &"desktop":
		var screens := DisplayServer.get_screen_count()
		if settings_data.monitor >= 0 and settings_data.monitor < screens and DisplayServer.window_get_current_screen() != settings_data.monitor:
			# Fensterwechsel zwischen Monitoren gelingt nur im Fenstermodus zuverlässig.
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_current_screen(settings_data.monitor)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if settings_data.vsync else DisplayServer.VSYNC_DISABLED)
	var target := _engine_window_mode(settings_data.window_mode) if profile != &"mobile" else DisplayServer.window_get_mode()
	if DisplayServer.window_get_mode() != target:
		DisplayServer.window_set_mode(target)
	if profile == &"desktop" and settings_data.window_mode == SessionSettings.WindowMode.WINDOWED and settings_data.window_size != Vector2i.ZERO:
		_place_window(settings_data.window_size)


static func _engine_window_mode(mode: int) -> DisplayServer.WindowMode:
	match mode:
		SessionSettings.WindowMode.BORDERLESS: return DisplayServer.WINDOW_MODE_FULLSCREEN
		SessionSettings.WindowMode.EXCLUSIVE: return DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	return DisplayServer.WINDOW_MODE_WINDOWED


func _place_window(target: Vector2i) -> void:
	var screen := DisplayServer.window_get_current_screen()
	var usable := DisplayServer.screen_get_usable_rect(screen)
	var fitted := target
	if usable.size.x > 0 and usable.size.y > 0:
		fitted = Vector2i(mini(target.x, usable.size.x), mini(target.y, usable.size.y))
	DisplayServer.window_set_size(fitted)
	if usable.size.x > 0:
		DisplayServer.window_set_position(usable.position + (usable.size - fitted) / 2)


## Fenstergrößen, die auf den aktuellen Monitor passen, plus die aktuelle Größe.
func window_size_choices() -> Array[Vector2i]:
	var usable := Vector2i.ZERO
	if DisplayServer.get_name() != "headless":
		usable = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen()).size
	var choices: Array[Vector2i] = []
	for size in SessionSettings.WINDOW_SIZES:
		if usable == Vector2i.ZERO or size.x <= usable.x and size.y <= usable.y:
			choices.append(size)
	if choices.is_empty():
		choices.append(SessionSettings.WINDOW_SIZES[0])
	var current := current_window_size()
	if not current in choices:
		choices.append(current)
		choices.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x * a.y < b.x * b.y)
	return choices


func monitor_size() -> Vector2i:
	if DisplayServer.get_name() == "headless":
		return Vector2i.ZERO
	return DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())


## Ganzzahlige Bildwiederholrate des aktuellen Monitors, 0 wenn unbekannt.
func refresh_rate() -> int:
	if DisplayServer.get_name() == "headless":
		return 0
	return maxi(roundi(DisplayServer.screen_get_refresh_rate(DisplayServer.window_get_current_screen())), 0)


## Mit VSync begrenzt der Monitor; Limits darüber hätten keine Wirkung.
func fps_limit_choices() -> Array[int]:
	return SessionSettings.usable_fps_limits(refresh_rate(), settings_data.vsync or display_profile() == &"mobile")


func current_window_size() -> Vector2i:
	if settings_data.window_size != Vector2i.ZERO:
		return settings_data.window_size
	if DisplayServer.get_name() == "headless":
		return SessionSettings.WINDOW_SIZES[0]
	return DisplayServer.window_get_size()


func monitor_count() -> int:
	return 1 if DisplayServer.get_name() == "headless" else DisplayServer.get_screen_count()


func current_monitor() -> int:
	if settings_data.monitor >= 0 or DisplayServer.get_name() == "headless":
		return maxi(settings_data.monitor, 0)
	return DisplayServer.window_get_current_screen()


func set_window_mode(mode: int) -> void:
	settings_data.window_mode = clampi(mode, 0, SessionSettings.WindowMode.EXCLUSIVE)
	apply_display()
	_save_settings()


func set_window_size(size: Vector2i) -> void:
	settings_data.window_size = size
	apply_display()
	_save_settings()


func set_monitor(index: int) -> void:
	settings_data.monitor = clampi(index, 0, maxi(monitor_count() - 1, 0))
	apply_display()
	_save_settings()


func set_vsync(enabled: bool) -> void:
	settings_data.vsync = enabled
	apply_display()
	_save_settings()


func set_fps_limit(limit: int) -> void:
	settings_data.fps_limit = limit if limit in SessionSettings.FPS_LIMITS else 0
	apply_display()
	_save_settings()


func set_screen_shake(enabled: bool) -> void:
	settings_data.screen_shake = enabled
	_save_settings()


func set_enemy_warnings(enabled: bool) -> void:
	settings_data.enemy_warnings = enabled
	_save_settings()


func set_damage_numbers(mode: int) -> void:
	settings_data.damage_numbers = clampi(mode, 0, SessionSettings.DamageNumbers.OFF)
	_save_settings()


func set_fullscreen(enabled: bool) -> void:
	settings_data.fullscreen = enabled
	apply_display()
	_save_settings()


func is_fullscreen() -> bool:
	if DisplayServer.get_name() == "headless":
		return settings_data.fullscreen
	return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]


## Der Browser oder das Betriebssystem kann das Vollbild selbst beenden.
func sync_window_mode() -> void:
	if DisplayServer.get_name() == "headless" or display_profile() == &"mobile":
		return
	match DisplayServer.window_get_mode():
		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN: settings_data.window_mode = SessionSettings.WindowMode.EXCLUSIVE
		DisplayServer.WINDOW_MODE_FULLSCREEN: settings_data.window_mode = SessionSettings.WindowMode.BORDERLESS
		_: settings_data.window_mode = SessionSettings.WindowMode.WINDOWED


func set_show_fps(enabled: bool) -> void:
	if show_fps == enabled:
		return
	show_fps = enabled
	fps_display_changed.emit(enabled)
	_save_settings()


func _save_settings() -> void:
	sync_window_mode()
	if settings_data.save_to(settings_path) != OK:
		push_warning("Einstellungen konnten nicht gespeichert werden: %s" % settings_path)

func set_ui_sounds(enabled: bool) -> void:
	ui_sounds = enabled
	_save_settings()


func set_reduced_ui_motion(enabled: bool) -> void:
	reduced_ui_motion = enabled
	if enabled:
		for control in get_tree().get_nodes_in_group("denti_ui_motion"):
			DentiUIMotion.reset(control)
	_save_settings()


func play_ui_cue(clicked: bool) -> void:
	if not ui_sounds or ui_voice == null or DisplayServer.get_name() == "headless":
		return
	var now := Time.get_ticks_msec()
	if now - last_ui_cue_ms < 90:
		return
	last_ui_cue_ms = now
	ui_voice.pitch_scale = 1.10 if clicked else 1.55
	ui_voice.play()
