class_name RunAchievementTracker
extends RefCounted
## Turns combat and intermission events into achievement stats on
## RunMetaProgress. Only counts; it never changes gameplay. Eligibility is
## applied when RunMetaProgress flushes into the profile.

## Proc ids that count as a specific achievement stat.
const PROC_STATS := {&"affix_electric_chain": &"zaps", &"affix_ice_shatter": &"shatters"}
## enchantment_support kinds that count as stats.
const SUPPORT_STATS := {&"reaction_steam": &"reaction_steam", &"reaction_toxic_flare": &"reaction_toxic_flare",
	&"reaction_frost": &"reaction_frost", &"fire_spreads": &"fire_spreads", &"leech_healing": &"leech_healing",
	&"class_frost_shatters": &"shatters", &"class_wall_shatters": &"shatters"}

var meta: RunMetaProgress
var enabled := true
## Fractional amounts (healing, damage) until they add up to whole points.
var remainders: Dictionary = {}


func _init(progress: RunMetaProgress) -> void:
	meta = progress


func bind_player(player: Player, items: ItemInventory) -> void:
	player.stats.dodged.connect(func() -> void: _add(&"dodges"))
	player.stats.shield_blocked.connect(func() -> void: _add(&"shield_blocks"))
	player.stats.healed.connect(func(amount: float, _overheal: float) -> void: _add_amount(&"healing", amount))
	player.stats.damage_taken.connect(func(amount: float) -> void: _add_amount(&"damage_taken", amount))
	player.dash.started.connect(func() -> void: _add(&"dashes"))
	items.enchantment_support.connect(on_support)


func watch_enemy(enemy: Enemy) -> void:
	enemy.weapon_hit.connect(func(_target: Enemy, _amount: float, _weapon: WeaponData, critical: bool) -> void:
		if critical: _add(&"crits"))
	enemy.damage_recorded.connect(func(amount: float, _weapon_id: StringName, proc_id: StringName) -> void:
		if amount > 0 and PROC_STATS.has(proc_id): _add(PROC_STATS[proc_id]))
	enemy.died.connect(func(target: Enemy, _amount: float) -> void: on_enemy_died(target))


func on_support(kind: StringName, amount: float) -> void:
	if not SUPPORT_STATS.has(kind): return
	if kind == &"leech_healing": _add_amount(SUPPORT_STATS[kind], amount)
	else: _add(SUPPORT_STATS[kind], maxi(roundi(amount), 1))


## Statuses still on the enemy when it dies.
func on_enemy_died(enemy: Enemy) -> void:
	if enemy.data.is_boss_objective: return
	var effects := enemy.affix_effects
	if effects.fire_budget > 0 and (effects.fire_time > 0 or effects.pending.has("fire")): _add(&"burn_kills")
	if enemy.chill_time > 0: _add(&"chill_kills")
	if effects.poison_stacks > 0 or effects.budget(&"poison") > 0 or effects.depot.active(): _add(&"poison_kills")
	if enemy.bleed_time > 0 or effects.pending.has("bleed"): _add(&"bleed_kills")
	if enemy.wet_time > 0: _add(&"wet_kills")
	if effects.holy_marks > 0: _add(&"holy_kills")


func add(key: StringName, amount: int = 1) -> void:
	_add(key, amount)


func best(key: StringName, value: int) -> void:
	if enabled: meta.best_stat(key, value)


## End of a cleared wave: flawless waves, coins held, run kills, endless depth.
func wave_cleared(wave_number: int, wave_damage: float, coins: int, run_kills: int, endless: bool) -> void:
	if wave_damage <= 0.0:
		_add(&"flawless_waves")
		if WaveController.is_boss_wave(wave_number): _add(&"flawless_boss_waves")
	best(&"coins_held", coins)
	best(&"run_kills", run_kills)
	if endless: best(&"endless_wave", wave_number)


## Attribute values at a wave end, for unlocks that wait for a value.
func attribute_peaks(stats: PlayerStats) -> void:
	for attribute in WeaponUnlocks.tracked_attributes():
		best(StringName(WeaponUnlocks.peak_key(attribute)), floori(float(stats.get(attribute))))


## Wave-20 victory with the run's final state.
func victory(difficulty: StringName, weapons: int, roots_full: bool, health_share: float, story: bool, class_id: StringName = &"") -> void:
	_add(&"wins")
	var rank := WeaponMasteries.difficulty_rank(difficulty)
	# A higher win includes the lower ones, like the weapon mastery seals.
	for tier in [&"normal", &"hard", &"hell"]:
		if class_id != &"" and rank >= WeaponMasteries.difficulty_rank(tier): _add(StringName("class_win_%s_%s" % [class_id, tier]))
	if int(meta.run_counts.get("purchases", 0)) == 0: _add(&"thrifty_wins")
	if rank >= WeaponMasteries.difficulty_rank(&"normal"): _add(&"wins_normal")
	if rank >= WeaponMasteries.difficulty_rank(&"hard"): _add(&"wins_hard")
	if rank >= WeaponMasteries.difficulty_rank(&"hell"): _add(&"wins_hell")
	if weapons == 1: _add(&"solo_wins")
	if roots_full: _add(&"full_root_wins")
	if health_share <= 0.1: _add(&"close_wins")
	if story: _add(&"story_wins")


## Run-local fact (not a lifetime stat), e.g. shop purchases this run.
func count_run(key: StringName, amount: int = 1) -> void:
	meta.run_counts[str(key)] = int(meta.run_counts.get(str(key), 0)) + amount


func _add(key: StringName, amount: int = 1) -> void:
	if enabled: meta.add_stat(key, amount)


func _add_amount(key: StringName, amount: float) -> void:
	if not enabled or amount <= 0: return
	var total := float(remainders.get(key, 0.0)) + amount
	var whole := floori(total)
	remainders[key] = total - whole
	if whole > 0: meta.add_stat(key, whole)
