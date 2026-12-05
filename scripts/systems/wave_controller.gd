class_name WaveController
extends Node

signal enemy_requested(data: EnemyData)
signal boss_requested(data: EnemyData)
signal horde_requested(data: EnemyData, count: int)
## A small group of stream enemies arriving together from one side.
signal pack_requested(data: EnemyData, count: int)
signal elite_requested(data: EnemyData)
## A scripted theme event: the roster arrives together in the event's formation.
signal event_requested(event: WaveEventData, roster: Array[EnemyData])
signal wave_finished(wave_number: int)
signal loot_goblin_requested

const DURATION := 45.0
const MAX_WAVES := 20
const MINI_BOSS_INTERVAL := 5
const HORDE_TIME_FRACTION := 0.40
const ELITE_TIME_START_FRACTION := 0.40
const ELITE_TIME_END_FRACTION := 0.56
const ELITE_SECOND_START_FRACTION := 0.62
const ELITE_SECOND_END_FRACTION := 0.69
const ELITE_THIRD_START_FRACTION := 0.78
const ELITE_THIRD_END_FRACTION := 0.84
const MOB_SPAWN_INTERVAL_FACTOR := 0.84
# Theme events fire no later than this wave fraction.
const EVENT_LAST_FRACTION := 0.93
const VANGUARD_WINDOW := Vector2(0.12, 0.18)
# Bounds of the per-wave filler scale, so authored group sizes stay recognizable.
const EVENT_SCALE_RANGE := Vector2(0.4, 2.5)
# Normal-wave density per wave 1-20: livelier openings, fewer trailing hordes late.
# Boss waves keep 1.0. Loot chances divide by it, so gold/XP per wave stay put.
# Opening waves are short; the stream is compressed so they keep their enemy count.
const EARLY_WAVE_SECONDS: Array[float] = [22.0, 26.0, 30.0, 34.0]
# Stream enemies on normal waves arrive in packs of this size.
const STREAM_PACK_SIZE := Vector2i(3, 5)
const WAVE_DENSITY: Array[float] = [1.0, 1.0, 1.05, 1.1, 1.0, 1.2, 1.1, 1.0, 0.95, 1.0, 0.85, 0.8, 0.78, 0.78, 1.0, 0.75, 0.75, 0.75, 0.75, 1.0]
const BOSS_SPAWN_INTERVAL_FACTOR := 0.92
const MOB_BURST_SIZE_FACTOR := 1.15
const SPAWN_INTERVAL_START := 1.25
const SPAWN_INTERVAL_WAVE_STEP := 0.06
const SPAWN_INTERVAL_ACCELERATION := 0.012
const SPAWN_INTERVAL_MIN := 0.24
const BOSS_WAVE_SPAWN_INTERVAL_MIN := 0.30
const MOB_HEALTH_WAVE_STEP := 0.17
const MOB_HEALTH_LATE_ACCELERATION := 0.018
const MOB_OPENING_HEALTH_FACTOR := 0.40
const MOB_OPENING_END_WAVE := 10
const BOSS_HEALTH_WAVE_STEP := 0.27
const MOB_DEFENSE_WAVE_STEP := 0.01
const MOB_DEFENSE_LATE_STEP := 0.004
const BOSS_DEFENSE_WAVE_STEP := 0.006
const MAX_DAMAGE_REDUCTION := 0.42
const ENEMY_DAMAGE_WAVE_STEP := 0.06
const MOB_DAMAGE_LATE_STEP := 0.03
const ENEMY_SPEED_WAVE_STEP := 0.025
const MOB_SPEED_LATE_STEP := 0.018
const MOB_LATE_START_WAVE := 6
const LOOT_CHANCE_WAVE_STEP := 0.04
const LOOT_CHANCE_MIN := 0.38
const BOSS_WAVE_LOOT_CHANCE_STEP := 0.035
const BOSS_WAVE_LOOT_CHANCE_MIN := 0.45
# Boss waves keep a light stream of ordinary enemies, so boss attacks land in a
# crowded arena. It runs at a rising share of the previous wave's stream.
const BOSS_STREAM_SHARE := Vector2(0.22, 0.38)
const BOSS_STREAM_RAMP_SECONDS := 60.0
const BOSS_STREAM_FIRST_SECONDS := 4.0
const BOSS_STREAM_PACK := Vector2i(2, 3)
# The whole enemy mix is available from the start of the boss fight.
const BOSS_STREAM_MIX_SECONDS := 30.0
# Stream enemies in boss waves drop less, so the crowd adds pressure, not income.
const BOSS_STREAM_REWARD_FACTOR := 0.4
const ACID_VOLLEY_WAVE_3 := 7
const ACID_VOLLEY_WAVE_5 := 14
const RANGED_INTERVAL_WAVE_STEP := 0.025
const RANGED_INTERVAL_MIN := 0.65
const PLAQUE: EnemyData = EnemyCatalog.PLAQUE
const BACTERIA: EnemyData = EnemyCatalog.BACTERIA
const SUGAR: EnemyData = EnemyCatalog.SUGAR
const ACID_SPITTER: EnemyData = EnemyCatalog.ACID_SPITTER
const POISON_GERM: EnemyData = EnemyCatalog.POISON_GERM
const GUM_BITER: EnemyData = EnemyCatalog.GUM_BITER
const ACID_CROWN: EnemyData = EnemyCatalog.ACID_CROWN
const HUNT_GERM: EnemyData = EnemyCatalog.HUNT_GERM
const CAVITY_COUNT: EnemyData = EnemyCatalog.CAVITY_COUNT
const CAVITY_PRINCE: EnemyData = EnemyCatalog.CAVITY_PRINCE
const CAVITY_KING: EnemyData = EnemyCatalog.CAVITY_KING
const CAVITY_EMPEROR: EnemyData = EnemyCatalog.CAVITY_EMPEROR
# Compatibility aliases for older tests/tools that refer to the first and final boss.
const BOSS: EnemyData = CAVITY_COUNT
const FINAL_BOSS: EnemyData = CAVITY_EMPEROR

var duration: float = DURATION
var remaining: float = DURATION
var spawn_cooldown: float = 0.0
var active: bool = false
var current_wave: int = 0
var horde_waves: Array[int] = []
var horde_spawned: bool = false
## Fire times of the theme's scheduled events (repeats flattened, sorted).
var burst_times: Array[float] = []
## Index into the theme's events for every entry of burst_times.
var burst_events: Array[int] = []
var burst_index: int = 0
## Filler multiplier of this wave's theme events (see _event_scale).
var event_scale: float = 1.0
var elite_times: Array[float] = []
var elite_counts: Array[int] = []
var elite_index: int = 0
var current_profile_id: StringName = &""
var next_profile_id: StringName = &""
var difficulty_id: StringName = &"normal"
var endless_enabled: bool = false
var goblin_profile: LootGoblinData = preload("res://data/encounters/loot_goblin.tres")
var goblin_checked: bool = false
var boss_stream_elapsed := 0.0
var boss_rewards := BossStageRewards.new()


func upcoming_boss_waves(last_wave: int) -> Array[int]:
	var result: Array[int] = []
	var limit := last_wave if endless_enabled else mini(last_wave, MAX_WAVES)
	for number in range(current_wave + 1, limit + 1):
		if is_boss_wave(number):
			result.append(number)
	return result


func plan_hordes() -> void:
	horde_waves = [4, randi_range(7, 8), randi_range(11, 13), randi_range(16, 18)]


static func is_boss_wave(wave_number: int) -> bool:
	return wave_number > 0 and wave_number % MINI_BOSS_INTERVAL == 0


static func duration_for_wave(wave_number: int) -> float:
	if wave_number >= EndlessRules.FIRST_WAVE:
		return EndlessRules.WAVE_DURATION
	if wave_number <= 0 or is_boss_wave(wave_number):
		return DURATION
	if wave_number <= EARLY_WAVE_SECONDS.size():
		return EARLY_WAVE_SECONDS[wave_number - 1]
	if wave_number <= 9:
		return 42.0
	if wave_number <= 14:
		return 46.0
	return 50.0


static func boss_for_wave(wave_number: int) -> EnemyData:
	if wave_number >= MAX_WAVES:
		return CAVITY_EMPEROR
	if wave_number >= 15:
		return CAVITY_KING
	if wave_number >= 10:
		return CAVITY_PRINCE
	return CAVITY_COUNT


static func elite_for_wave(wave_number: int) -> EnemyData:
	return HUNT_GERM if wave_number >= 12 and wave_number % 2 == 0 else ACID_CROWN


static func elite_groups_for_wave(wave_number: int, selected_difficulty_id: StringName = &"normal") -> Array[int]:
	if is_boss_wave(wave_number): return []
	var difficulty := DifficultyCatalog.by_id(selected_difficulty_id)
	if wave_number >= EndlessRules.FIRST_WAVE:
		var extra := EndlessRules.extra_elites(wave_number) + difficulty.elite_group_bonus
		if is_boss_wave(wave_number):
			return [clampi(extra, 1, EndlessRules.MAX_ELITE_GROUP)]
		return [clampi(2 + extra, 1, EndlessRules.MAX_ELITE_GROUP), clampi(1 + extra, 1, EndlessRules.MAX_ELITE_GROUP), 1]
	var stage_wave := wave_number + difficulty.elite_wave_offset
	if stage_wave < 8 or is_boss_wave(wave_number):
		return []
	var groups: Array[int]
	if stage_wave < 11:
		groups = [1]
	elif stage_wave < 14:
		groups = [1, 1]
	elif stage_wave < 17:
		groups = [2, 1]
	else:
		groups = [3, 2, 1]
	for index in groups.size():
		groups[index] += difficulty.elite_group_bonus
	return groups


static func elite_for_event(wave_number: int, event_index: int, member: int) -> EnemyData:
	return elite_for_wave(wave_number + ((event_index + member) % 2 if wave_number >= 12 else 0))


func elite_reserved_slots() -> int:
	var slots := 0
	for event_index in elite_counts.size():
		for member in elite_counts[event_index]:
			slots += 1 + elite_for_event(current_wave, event_index, member).escort_count
	return slots


static func health_multiplier(data: EnemyData, wave_number: int) -> float:
	if wave_number >= EndlessRules.FIRST_WAVE:
		return health_multiplier(data, EndlessRules.baseline_wave(wave_number)) * EndlessRules.health_factor(wave_number)
	if not data.is_boss and data.health_per_wave > 0.0:
		var late_waves := maxi(wave_number - MOB_LATE_START_WAVE, 0)
		var wave_health_multiplier := 1.0 + (maxi(wave_number - 1, 0) * data.health_per_wave + late_waves * late_waves * data.late_health_acceleration) / maxf(data.max_health, 1.0)
		return wave_health_multiplier * opening_health_factor(data, wave_number)
	var step := BOSS_HEALTH_WAVE_STEP if data.is_boss else MOB_HEALTH_WAVE_STEP
	var multiplier := 1.0 + maxi(wave_number - 1, 0) * step
	if not data.is_boss:
		var late_waves := maxi(wave_number - MOB_LATE_START_WAVE, 0)
		multiplier += late_waves * late_waves * MOB_HEALTH_LATE_ACCELERATION
	return multiplier * opening_health_factor(data, wave_number)


static func opening_health_factor(data: EnemyData, wave_number: int) -> float:
	if data.is_boss or data.is_elite or wave_number >= MOB_OPENING_END_WAVE:
		return 1.0
	# Smoothly rejoin the existing curve without a jump at the end of the opening.
	var progress := clampf(float(wave_number - 1) / float(MOB_OPENING_END_WAVE - 1), 0.0, 1.0)
	return lerpf(MOB_OPENING_HEALTH_FACTOR, 1.0, smoothstep(0.0, 1.0, progress))


static func damage_reduction(data: EnemyData, wave_number: int) -> float:
	wave_number = EndlessRules.baseline_wave(wave_number)
	var step := BOSS_DEFENSE_WAVE_STEP if data.is_boss else MOB_DEFENSE_WAVE_STEP
	var reduction := data.damage_reduction + maxi(wave_number - 1, 0) * step
	if not data.is_boss:
		reduction += maxi(wave_number - MOB_LATE_START_WAVE, 0) * MOB_DEFENSE_LATE_STEP
	return clampf(reduction, 0.0, MAX_DAMAGE_REDUCTION)


static func enemy_damage_multiplier(data: EnemyData, wave_number: int) -> float:
	if wave_number >= EndlessRules.FIRST_WAVE:
		return enemy_damage_multiplier(data, EndlessRules.baseline_wave(wave_number)) * EndlessRules.damage_factor(wave_number)
	var multiplier := 1.0 + maxi(wave_number - 1, 0) * ENEMY_DAMAGE_WAVE_STEP
	if not data.is_boss:
		multiplier += maxi(wave_number - MOB_LATE_START_WAVE, 0) * MOB_DAMAGE_LATE_STEP
	return multiplier


static func enemy_speed_multiplier(data: EnemyData, wave_number: int) -> float:
	if wave_number >= EndlessRules.FIRST_WAVE:
		return enemy_speed_multiplier(data, EndlessRules.baseline_wave(wave_number)) * EndlessRules.speed_factor(wave_number)
	var multiplier := 1.0 + maxi(wave_number - 1, 0) * data.speed_growth.x
	if not data.is_boss:
		multiplier += maxi(wave_number - MOB_LATE_START_WAVE, 0) * data.speed_growth.y
	return multiplier


## How much faster the stream runs because an opening wave was shortened.
static func stream_pace(wave_number: int) -> float:
	if wave_number < 1 or wave_number > EARLY_WAVE_SECONDS.size():
		return 1.0
	return (32.0 + wave_number * 3.0) / EARLY_WAVE_SECONDS[wave_number - 1]


static func wave_density(wave_number: int) -> float:
	var index := clampi(EndlessRules.baseline_wave(wave_number), 1, WAVE_DENSITY.size()) - 1
	return WAVE_DENSITY[index]


static func loot_chance(wave_number: int) -> float:
	if is_boss_wave(wave_number):
		return maxf(1.0 - maxi(wave_number - 1, 0) * BOSS_WAVE_LOOT_CHANCE_STEP, BOSS_WAVE_LOOT_CHANCE_MIN)
	return maxf(1.0 - maxi(wave_number - 1, 0) * LOOT_CHANCE_WAVE_STEP, LOOT_CHANCE_MIN)


static func acid_volley_count(wave_number: int) -> int:
	return 5 if wave_number >= ACID_VOLLEY_WAVE_5 else (3 if wave_number >= ACID_VOLLEY_WAVE_3 else 1)


static func ranged_interval_multiplier(wave_number: int) -> float:
	return maxf(1.0 - maxi(wave_number - 1, 0) * RANGED_INTERVAL_WAVE_STEP, RANGED_INTERVAL_MIN)


func prepare_next_wave_profile() -> StringName:
	if next_profile_id == &"" and (current_wave + 1 <= MAX_WAVES or endless_enabled) and not is_boss_wave(current_wave + 1):
		next_profile_id = _roll_profile(current_wave + 1, current_profile_id)
	return next_profile_id


func start_next_wave() -> void:
	if current_wave >= MAX_WAVES and not endless_enabled:
		return
	if horde_waves.is_empty():
		plan_hordes()
	current_wave += 1
	# The prepared theme belongs to this wave; without one, roll for this wave.
	current_profile_id = &"" if is_boss_wave(current_wave) else (_roll_profile(current_wave, current_profile_id) if next_profile_id == &"" else next_profile_id)
	next_profile_id = _roll_profile(current_wave + 1, current_profile_id)
	duration = duration_for_wave(current_wave)
	remaining = duration
	spawn_cooldown = BOSS_STREAM_FIRST_SECONDS if is_boss_wave(current_wave) else 0.0
	boss_stream_elapsed = 0.0
	horde_spawned = false
	goblin_checked = false
	plan_bursts()
	plan_elites()
	active = true
	boss_rewards = BossStageRewards.new()
	if is_boss_wave(current_wave):
		boss_requested.emit(boss_for_wave(current_wave))
		if current_wave > MAX_WAVES and current_wave % 10 == 0:
			boss_requested.emit(CAVITY_KING if current_wave % 20 == 10 else CAVITY_PRINCE)


func _process(delta: float) -> void:
	if not active:
		return
	# Boss encounters end through the last boss, never through a wave clock.
	if is_boss_wave(current_wave):
		_advance_boss_stream(delta)
		return
	remaining = maxf(remaining - delta, 0.0)
	if remaining <= 0.0:
		active = false
		wave_finished.emit(current_wave)
		return
	if not goblin_checked and remaining <= goblin_profile.arrival_remaining:
		goblin_checked = true
		if current_wave >= goblin_profile.first_wave and not is_boss_wave(current_wave) and randf() < goblin_profile.spawn_chance:
			loot_goblin_requested.emit()
	if not horde_spawned and horde_waves.has(current_wave) and remaining <= duration * (1.0 - HORDE_TIME_FRACTION):
		horde_spawned = true
		horde_requested.emit(_horde_data(current_wave), maxi(roundi(float(5 + current_wave) * MOB_BURST_SIZE_FACTOR * wave_density(current_wave) * DifficultyCatalog.by_id(difficulty_id).horde_size_multiplier), 1))
	var elapsed := duration - remaining
	while elite_index < elite_times.size() and elapsed >= elite_times[elite_index]:
		for member in elite_counts[elite_index]:
			elite_requested.emit(elite_for_event(current_wave, elite_index, member))
		elite_index += 1
	while burst_index < burst_times.size() and elapsed >= burst_times[burst_index]:
		var index := burst_index
		burst_index += 1
		var event := scheduled_event(index)
		if event != null:
			event_requested.emit(event, event_roster(event))
	spawn_cooldown -= delta
	if spawn_cooldown <= 0.0:
		var pack_size := 1 if is_boss_wave(current_wave) else randi_range(STREAM_PACK_SIZE.x, STREAM_PACK_SIZE.y)
		if pack_size > 1:
			pack_requested.emit(_choose_enemy(), pack_size)
		else:
			enemy_requested.emit(_choose_enemy())
		var pace := stream_pace(current_wave)
		var spawn_floor := BOSS_WAVE_SPAWN_INTERVAL_MIN if is_boss_wave(current_wave) else SPAWN_INTERVAL_MIN
		var density_factor := BOSS_SPAWN_INTERVAL_FACTOR if is_boss_wave(current_wave) else MOB_SPAWN_INTERVAL_FACTOR
		spawn_cooldown = pack_size / pace * density_factor * maxf(SPAWN_INTERVAL_START - elapsed * pace * SPAWN_INTERVAL_ACCELERATION - (current_wave - 1) * SPAWN_INTERVAL_WAVE_STEP, spawn_floor) * DifficultyCatalog.by_id(difficulty_id).spawn_interval_multiplier / (EndlessRules.density_factor(current_wave) * wave_density(current_wave) * stream_rhythm(elapsed / maxf(duration, 1.0)))


func plan_bursts() -> void:
	burst_times.clear()
	burst_events.clear()
	burst_index = 0
	event_scale = 1.0
	if is_boss_wave(current_wave): return
	var profile := current_profile()
	if profile == null: return
	var schedule: Array[Vector2] = []
	var vanguard := -1
	for event_index in profile.events.size():
		var event := profile.events[event_index]
		if event == null or not event.applies_to(current_wave) or randf() >= event.chance:
			continue
		if vanguard < 0 and event.filler != null:
			vanguard = event_index
		var first := randf_range(event.start.x, event.start.y) * duration
		for offset in event.repeat_offsets():
			# Nothing new arrives in the last moments; the finale rush owns them.
			if first + offset <= duration * EVENT_LAST_FRACTION:
				schedule.append(Vector2(first + offset, event_index))
	# Harder grades send the theme's first group once more as an early vanguard.
	if difficulty_extra_events(current_wave, difficulty_id) > 0 and vanguard >= 0:
		schedule.append(Vector2(randf_range(VANGUARD_WINDOW.x, VANGUARD_WINDOW.y) * duration, vanguard))
	schedule.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	for entry in schedule:
		burst_times.append(entry.x)
		burst_events.append(int(entry.y))
	event_scale = _event_scale(profile)


## Extra theme events a difficulty adds to a wave (the vanguard).
static func difficulty_extra_events(wave_number: int, selected_difficulty_id: StringName) -> int:
	var difficulty := DifficultyCatalog.by_id(selected_difficulty_id)
	return 1 if difficulty.extra_burst_first_wave > 0 and wave_number >= difficulty.extra_burst_first_wave and not is_boss_wave(wave_number) else 0


## Unscaled enemy budget of all theme events in a wave. It equals the former
## fixed bursts (two packs, ranged packs from wave 6 and 12, a difficulty
## vanguard), so every theme spends the same amount and loot stays put.
static func event_budget(wave_number: int, selected_difficulty_id: StringName = &"normal") -> float:
	var baseline := EndlessRules.baseline_wave(wave_number)
	var opening := 2.0 if baseline == 1 else 0.0
	var budget := float(4 + baseline / 2) - opening + float(5 + baseline) - opening
	var ranged_slots := (1 if baseline >= 6 else 0) + (1 if baseline >= 12 else 0) + difficulty_extra_events(wave_number, selected_difficulty_id)
	return budget + ranged_slots * float(3 + baseline / 3)


## Filler multiplier that makes this wave's scheduled events meet the budget.
## Fixed members (nests, guards, ...) count with their XP worth and never scale.
func _event_scale(profile: WaveProfileData) -> float:
	var fixed_worth := 0.0
	var filler_total := 0.0
	for event_index in burst_events:
		var event := profile.events[event_index]
		for member in event.roster(0):
			fixed_worth += maxf(float(member.xp_drop), 1.0)
		filler_total += event.base_filler(current_wave)
	if filler_total <= 0.0:
		return 1.0
	var budget := event_budget(current_wave, difficulty_id) * profile.event_budget
	return clampf((budget - fixed_worth) / filler_total, EVENT_SCALE_RANGE.x, EVENT_SCALE_RANGE.y)


func plan_elites() -> void:
	elite_times.clear()
	elite_counts = elite_groups_for_wave(current_wave, difficulty_id)
	elite_index = 0
	if elite_counts.is_empty():
		return
	elite_times.append(randf_range(duration * ELITE_TIME_START_FRACTION, duration * ELITE_TIME_END_FRACTION))
	if elite_counts.size() >= 2:
		elite_times.append(randf_range(duration * ELITE_SECOND_START_FRACTION, duration * ELITE_SECOND_END_FRACTION))
	if elite_counts.size() >= 3:
		elite_times.append(randf_range(duration * ELITE_THIRD_START_FRACTION, duration * ELITE_THIRD_END_FRACTION))


func current_profile() -> WaveProfileData:
	if is_boss_wave(current_wave): return null
	var profile := WaveProfileCatalog.by_id(current_profile_id)
	return profile if profile != null else WaveProfileCatalog.fallback()


func scheduled_event(index: int) -> WaveEventData:
	var profile := current_profile()
	if profile == null or index < 0 or index >= burst_events.size():
		return null
	var event_index := burst_events[index]
	return profile.events[event_index] if event_index >= 0 and event_index < profile.events.size() else null


## Number of enemies the scheduled event at `index` sends.
func _burst_count(index: int) -> int:
	var event := scheduled_event(index)
	return event_roster(event).size() if event != null else 0


func event_filler_count(event: WaveEventData) -> int:
	var base := event.base_filler(current_wave) * event_scale
	if base <= 0.0:
		return 0
	var scaled := base * MOB_BURST_SIZE_FACTOR * wave_density(current_wave) * DifficultyCatalog.by_id(difficulty_id).horde_size_multiplier
	return clampi(roundi(scaled), 1, event.count_max)


func event_roster(event: WaveEventData) -> Array[EnemyData]:
	return event.roster(event_filler_count(event))


## Stream rate of the wave rhythm times the theme's density.
func stream_rhythm(progress: float) -> float:
	var profile := current_profile()
	return WaveRhythm.factor(progress) * (profile.stream_density if profile != null else 1.0)


func _advance_boss_stream(delta: float) -> void:
	boss_stream_elapsed += delta
	spawn_cooldown -= delta
	if spawn_cooldown > 0.0:
		return
	var pack_size := randi_range(BOSS_STREAM_PACK.x, BOSS_STREAM_PACK.y)
	pack_requested.emit(_choose_enemy(), pack_size)
	spawn_cooldown = pack_size * boss_stream_interval(current_wave, boss_stream_elapsed, difficulty_id)


static func boss_stream_share(elapsed: float) -> float:
	return lerpf(BOSS_STREAM_SHARE.x, BOSS_STREAM_SHARE.y, clampf(elapsed / BOSS_STREAM_RAMP_SECONDS, 0.0, 1.0))


## Seconds per enemy of the boss-wave stream: the previous wave's stream at the
## same elapsed time, divided by the rising boss-wave share.
static func boss_stream_interval(wave_number: int, elapsed: float, selected_difficulty_id: StringName = &"normal") -> float:
	var previous := maxi(wave_number - 1, 1)
	var previous_elapsed := minf(elapsed, duration_for_wave(previous))
	var pace := stream_pace(previous)
	var interval := MOB_SPAWN_INTERVAL_FACTOR / pace * maxf(SPAWN_INTERVAL_START - previous_elapsed * pace * SPAWN_INTERVAL_ACCELERATION - (previous - 1) * SPAWN_INTERVAL_WAVE_STEP, SPAWN_INTERVAL_MIN)
	interval *= DifficultyCatalog.by_id(selected_difficulty_id).spawn_interval_multiplier / (EndlessRules.density_factor(previous) * wave_density(previous))
	return interval / boss_stream_share(elapsed)


## Loot, coin and chest chances of an ordinary kill relative to the base rules.
static func mob_reward_factor(wave_number: int) -> float:
	return BOSS_STREAM_REWARD_FACTOR if is_boss_wave(wave_number) else 1.0 / wave_density(wave_number)


func _choose_enemy() -> EnemyData:
	var elapsed := BOSS_STREAM_MIX_SECONDS if is_boss_wave(current_wave) else duration - remaining
	var choices: Array[EnemyData] = [PLAQUE]
	var late_role_shift := 0 if is_boss_wave(current_wave) else maxi(current_wave - 10, 0)
	var weights: Array[float] = [maxf(5.0 - late_role_shift * 0.3, 2.0)]
	if current_wave >= 2 and elapsed >= 8.0:
		choices.append(BACTERIA)
		weights.append(2.0 + (current_wave - 2) * 0.12)
	if current_wave >= 3 and elapsed >= 12.0:
		choices.append(SUGAR)
		weights.append(1.3 + (current_wave - 3) * 0.08 + late_role_shift * 0.18)
	if current_wave >= 4 and elapsed >= 15.0:
		choices.append(ACID_SPITTER)
		weights.append(1.0 + (current_wave - 4) * 0.12 + late_role_shift * 0.25)
	if elapsed >= 18.0:
		var difficulty := DifficultyCatalog.by_id(difficulty_id)
		for kind in [DentiStatus.Type.POISON, DentiStatus.Type.BLEED]:
			var weight := EnemyStatusRules.specialist_weight(kind, current_wave, difficulty)
			if weight > 0.0:
				choices.append(POISON_GERM if kind == DentiStatus.Type.POISON else GUM_BITER)
				weights.append(weight)
	var profile := WaveProfileCatalog.by_id(current_profile_id)
	if profile != null and not is_boss_wave(current_wave) and elapsed >= profile.extra_stream_delay:
		for index in profile.extra_stream.size():
			if profile.extra_stream[index] != null:
				choices.append(profile.extra_stream[index])
				weights.append(profile.extra_stream_weights[index] if index < profile.extra_stream_weights.size() else 1.0)
	var total_weight := 0.0
	for index in weights.size():
		var adjusted := weights[index] * profile.multiplier_for(choices[index]) if profile != null else weights[index]
		weights[index] = adjusted
		total_weight += adjusted
	var roll := randf() * total_weight
	for index in choices.size():
		roll -= weights[index]
		if roll < 0.0:
			return choices[index]
	return PLAQUE


func _horde_data(wave_number: int) -> EnemyData:
	return PLAQUE if wave_number <= 5 else BACTERIA


func _roll_profile(wave_number: int, avoid_id: StringName = &"") -> StringName:
	if (wave_number > MAX_WAVES and not endless_enabled) or is_boss_wave(wave_number):
		return &""
	return WaveProfileCatalog.roll_for_wave(wave_number, avoid_id)


func goblin_reserved_slots() -> int:
	return 1 if not goblin_checked and current_wave >= goblin_profile.first_wave and not is_boss_wave(current_wave) else 0


func save_state() -> Dictionary:
	return {
		"difficulty_id": str(difficulty_id),
		"endless_enabled": endless_enabled,
		"wave": current_wave, "duration": duration, "remaining": remaining,
		"spawn_cooldown": spawn_cooldown, "active": active,
		"horde_waves": horde_waves, "horde_spawned": horde_spawned,
		"burst_times": burst_times, "burst_events": burst_events, "burst_index": burst_index, "event_scale": event_scale,
		"elite_times": elite_times.duplicate(), "elite_counts": elite_counts.duplicate(), "elite_index": elite_index,
		"current_profile_id": str(current_profile_id), "next_profile_id": str(next_profile_id),
		"goblin_checked": goblin_checked,
		"boss_stream_elapsed": boss_stream_elapsed,
		"boss_stage_rewards": boss_rewards.save_data(),
	}


func restore_state(saved: Dictionary, story_enabled: bool = false) -> void:
	boss_rewards.restore(saved.get("boss_stage_rewards", {}))
	difficulty_id = DifficultyCatalog.by_id(StringName(str(saved.get("difficulty_id", "normal")))).id
	endless_enabled = bool(saved.get("endless_enabled", false))
	current_wave = maxi(int(saved.get("wave", 1)), 1) if endless_enabled else clampi(int(saved.get("wave", 1)), 1, WaveController.MAX_WAVES)
	if (story_enabled or bool(saved.get("starter_pending", false))) and int(saved.get("wave", 1)) == 0:
		current_wave = 0
	duration = clampf(float(saved.get("duration", WaveController.DURATION)), 1.0, 120.0)
	remaining = clampf(float(saved.get("remaining", duration)), 0.0, duration)
	goblin_checked = bool(saved.get("goblin_checked", remaining <= goblin_profile.arrival_remaining))
	spawn_cooldown = maxf(float(saved.get("spawn_cooldown", 0.0)), 0.0)
	boss_stream_elapsed = maxf(float(saved.get("boss_stream_elapsed", 0.0)), 0.0)
	active = bool(saved.get("active", true))
	current_profile_id = StringName(str(saved.get("current_profile_id", "")))
	next_profile_id = StringName(str(saved.get("next_profile_id", "")))
	horde_waves.clear()
	for value in saved.get("horde_waves", []):
		horde_waves.append(int(value))
	if horde_waves.is_empty():
		plan_hordes()
	horde_spawned = bool(saved.get("horde_spawned", false))
	if saved.has("burst_times") and saved.get("burst_events", []).size() == saved.get("burst_times", []).size():
		burst_times.clear()
		burst_events.clear()
		for value in saved.get("burst_times", []):
			burst_times.append(float(value))
		for value in saved.get("burst_events", []):
			burst_events.append(int(value))
		burst_index = clampi(int(saved.get("burst_index", 0)), 0, burst_times.size())
		event_scale = clampf(float(saved.get("event_scale", 1.0)), EVENT_SCALE_RANGE.x, EVENT_SCALE_RANGE.y)
	else:
		plan_bursts()
		while burst_index < burst_times.size() and burst_times[burst_index] <= duration - remaining:
			burst_index += 1
	elite_times.clear()
	elite_counts.clear()
	if saved.has("elite_times"):
		var saved_times: Array = saved.get("elite_times", [])
		var saved_counts: Array = saved.get("elite_counts", [])
		for index in mini(saved_times.size(), saved_counts.size()):
			elite_times.append(clampf(float(saved_times[index]), 0.0, duration))
			elite_counts.append(clampi(int(saved_counts[index]), 1, EndlessRules.MAX_ELITE_GROUP if endless_enabled else 3))
		elite_index = clampi(int(saved.get("elite_index", 0)), 0, elite_times.size())
	else:
		var old_elite_time := float(saved.get("elite_time", -1.0))
		if old_elite_time >= 0.0:
			elite_times.append(clampf(old_elite_time, 0.0, duration))
			elite_counts.append(1)
		elite_index = 1 if bool(saved.get("elite_spawned", false)) and not elite_times.is_empty() else 0

