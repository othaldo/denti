class_name RunTelemetry
extends RefCounted

const WINDOW := 10.0

var elapsed: float = 0.0
var total_damage: float = 0.0
var damage_taken: float = 0.0
var healing: float = 0.0
var overheal: float = 0.0
var wave_healing: float = 0.0
var wave_overheal: float = 0.0
var wave_build: Dictionary = {}
var dodges: int = 0
var wave_dodges: int = 0
var dashes: int = 0
var dash_contacts: int = 0
var dash_damage: float = 0.0
var wave_dashes: int = 0
var wave_dash_contacts: int = 0
var wave_dash_damage: float = 0.0
var status_damage: Dictionary = {}
var status_applications: Dictionary = {}
var wave_status_damage: Dictionary = {}
var wave_status_applications: Dictionary = {}
var kills: int = 0
var bosses_defeated: int = 0
var coins_collected: int = 0
var goblin_stats: Dictionary = {}
var wave_goblin_stats: Dictionary = {}
var xp_collected: int = 0
var chests_found: int = 0
var chests_kept: int = 0
var chests_scrapped: int = 0
var weapon_damage: Dictionary = {}
var proc_damage: Dictionary = {}
var wave_weapon_damage: Dictionary = {}
var wave_proc_damage: Dictionary = {}
var enchantment_support: Dictionary = {}
var wave_enchantment_support: Dictionary = {}
var other_damage: float = 0.0
var peak_dps: float = 0.0
var current_wave: int = 0
var current_profile_id: StringName = &""
var wave_started_at: float = 0.0
var wave_history: Array[Dictionary] = []
var wave_spawns: int = 0
var wave_spawns_blocked: int = 0
## Enemies that removed themselves (a popped fizz bubble), not kills.
var wave_self_destructs: int = 0
var wave_kills: int = 0
var wave_elites_spawned: int = 0
var wave_elites_killed: int = 0
var wave_coins: int = 0
var wave_xp: int = 0
var wave_gold_sources: Dictionary = {}
var wave_shop_spending: Dictionary = {}
var wave_chests_found: int = 0
var wave_chests_kept: int = 0
var wave_chests_scrapped: int = 0
var wave_damage: float = 0.0
var wave_taken: float = 0.0
var wave_peak_dps: float = 0.0
var wave_boss_ttk: float = 0.0
var wave_peak_enemies: int = 0
var wave_enemy_seconds: float = 0.0
var wave_peak_enemy_projectiles: int = 0
## Lowest health share this wave/run (1 = never hit) and hits that left Denti below 25 %.
var wave_min_health: float = 1.0
var min_health: float = 1.0
var wave_close_calls: int = 0
var close_calls: int = 0
const CLOSE_CALL := 0.25
## Behaviour sampling: Denti counts as moving above this distance per second,
## as "at the edge" inside this share of the arena border and as "crowded"
## when an enemy is closer than CROWDED_DISTANCE.
const MOVING_SPEED := 40.0
const EDGE_SHARE := 0.12
const CROWDED_DISTANCE := 140.0
## Per source: [hits that reached Denti's defenses, health lost].
var hits_by_source: Dictionary = {}
var wave_hits_by_source: Dictionary = {}
var wave_behaviour: Dictionary = {}
var behaviour_position: Vector2 = Vector2.INF
var boss_started_at: float = -1.0
var last_boss_ttk: float = 0.0
var damage_events: Array[Dictionary] = []
var kill_events: Array[float] = []
var taken_events: Array[Dictionary] = []
var recent_damage: float = 0.0
var recent_taken: float = 0.0
var damage_head: int = 0
var kill_head: int = 0
var taken_head: int = 0


func begin_wave(number: int, profile_id: StringName = &"", build: Dictionary = {}) -> void:
	if current_wave > 0:
		wave_history.append(current_wave_summary())
	current_wave = number
	current_profile_id = profile_id
	wave_build = build.duplicate(true)
	wave_healing = 0.0
	wave_overheal = 0.0
	wave_weapon_damage.clear()
	wave_proc_damage.clear()
	wave_started_at = elapsed
	wave_spawns = 0
	wave_spawns_blocked = 0
	wave_self_destructs = 0
	wave_kills = 0
	wave_elites_spawned = 0
	wave_elites_killed = 0
	wave_coins = 0
	wave_goblin_stats.clear()
	wave_xp = 0
	wave_gold_sources.clear()
	wave_shop_spending.clear()
	wave_chests_found = 0
	wave_chests_kept = 0
	wave_chests_scrapped = 0
	wave_damage = 0.0
	wave_taken = 0.0
	wave_dodges = 0
	wave_dashes = 0
	wave_dash_contacts = 0
	wave_dash_damage = 0.0
	wave_status_damage.clear()
	wave_status_applications.clear()
	wave_enchantment_support.clear()
	wave_peak_dps = 0.0
	wave_boss_ttk = 0.0
	wave_peak_enemies = 0
	wave_enemy_seconds = 0.0
	wave_peak_enemy_projectiles = 0
	wave_min_health = 1.0
	wave_close_calls = 0
	wave_hits_by_source.clear()
	wave_behaviour.clear()
	behaviour_position = Vector2.INF
	damage_events.clear()
	kill_events.clear()
	taken_events.clear()
	recent_damage = 0.0
	recent_taken = 0.0
	damage_head = 0
	kill_head = 0
	taken_head = 0


func tick(delta: float, enemies_alive: int = 0, enemy_projectiles: int = 0) -> void:
	elapsed += delta
	wave_peak_enemies = maxi(wave_peak_enemies, enemies_alive)
	wave_enemy_seconds += float(enemies_alive) * delta
	wave_peak_enemy_projectiles = maxi(wave_peak_enemy_projectiles, enemy_projectiles)
	_prune_events()
	var dps := recent_dps()
	peak_dps = maxf(peak_dps, dps)
	wave_peak_dps = maxf(wave_peak_dps, dps)


func record_spawn(is_boss: bool, is_elite: bool = false) -> void:
	wave_spawns += 1
	if is_elite:
		wave_elites_spawned += 1
	if is_boss:
		boss_started_at = elapsed


func record_spawn_blocked(count: int = 1) -> void:
	wave_spawns_blocked += count


func record_self_destruct() -> void:
	wave_self_destructs += 1


func record_damage(amount: float, weapon_id: StringName = &"", proc_id: StringName = &"") -> void:
	if amount <= 0.0:
		return
	total_damage += amount
	wave_damage += amount
	recent_damage += amount
	_append_amount(damage_events, amount)
	if weapon_id != &"":
		var key := str(weapon_id)
		weapon_damage[key] = float(weapon_damage.get(key, 0.0)) + amount
		wave_weapon_damage[key] = float(wave_weapon_damage.get(key, 0.0)) + amount
	elif proc_id != &"":
		var key := str(proc_id)
		proc_damage[key] = float(proc_damage.get(key, 0.0)) + amount
		wave_proc_damage[key] = float(wave_proc_damage.get(key, 0.0)) + amount
	else:
		other_damage += amount
	var dps := recent_dps()
	peak_dps = maxf(peak_dps, dps)
	wave_peak_dps = maxf(wave_peak_dps, dps)


func record_healing(amount: float, excess: float) -> void:
	var actual := maxf(amount, 0.0)
	var wasted := maxf(excess, 0.0)
	healing += actual
	overheal += wasted
	wave_healing += actual
	wave_overheal += wasted


func record_kill(is_boss: bool, is_elite: bool = false) -> void:
	kills += 1
	wave_kills += 1
	if is_elite:
		wave_elites_killed += 1
	kill_events.append(elapsed)
	if is_boss:
		bosses_defeated += 1


func record_boss_death() -> void:
	if boss_started_at >= 0.0:
		last_boss_ttk = elapsed - boss_started_at
		wave_boss_ttk = last_boss_ttk
		boss_started_at = -1.0


func record_dodge() -> void:
	dodges += 1
	wave_dodges += 1


func record_dash() -> void:
	dashes += 1
	wave_dashes += 1

func record_dash_contact() -> void:
	dash_contacts += 1
	wave_dash_contacts += 1

func record_dash_damage(amount: float) -> void:
	dash_damage += amount
	wave_dash_damage += amount


func record_status_applied(kind: DentiStatus.Type) -> void:
	var key: String = DentiStatus.KEYS[kind]
	status_applications[key] = int(status_applications.get(key, 0)) + 1
	wave_status_applications[key] = int(wave_status_applications.get(key, 0)) + 1


func record_status_damage(kind: DentiStatus.Type, amount: float) -> void:
	var key: String = DentiStatus.KEYS[kind]
	status_damage[key] = float(status_damage.get(key, 0.0)) + amount
	wave_status_damage[key] = float(wave_status_damage.get(key, 0.0)) + amount


func record_taken(amount: float) -> void:
	if amount <= 0.0:
		return
	damage_taken += amount
	wave_taken += amount
	recent_taken += amount
	_append_amount(taken_events, amount)


func record_health(ratio: float) -> void:
	if not is_finite(ratio): return
	ratio = clampf(ratio, 0.0, 1.0)
	if ratio < CLOSE_CALL and wave_min_health >= CLOSE_CALL:
		wave_close_calls += 1
		close_calls += 1
	wave_min_health = minf(wave_min_health, ratio)
	min_health = minf(min_health, ratio)


func record_hit_attempt(source: StringName) -> void:
	for target: Dictionary in [hits_by_source, wave_hits_by_source]:
		var entry: Array = target.get(str(source), [0, 0.0])
		target[str(source)] = [int(entry[0]) + 1, float(entry[1])]


func record_hit_damage(source: StringName, amount: float) -> void:
	if amount <= 0.0: return
	for target: Dictionary in [hits_by_source, wave_hits_by_source]:
		var entry: Array = target.get(str(source), [0, 0.0])
		target[str(source)] = [int(entry[0]), float(entry[1]) + amount]


## Called a few times per second during combat; accumulates seconds, so the
## shares stay correct for any sampling rate.
func sample_behaviour(seconds: float, at: Vector2, arena_size: Vector2, nearest_enemy: float) -> void:
	if seconds <= 0.0: return
	var b := wave_behaviour
	var moved := 0.0 if behaviour_position == Vector2.INF else at.distance_to(behaviour_position)
	behaviour_position = at
	b["seconds"] = float(b.get("seconds", 0.0)) + seconds
	b["distance"] = float(b.get("distance", 0.0)) + moved
	if moved / seconds >= MOVING_SPEED: b["moving"] = float(b.get("moving", 0.0)) + seconds
	var margin := arena_size * EDGE_SHARE
	if at.x < margin.x or at.y < margin.y or at.x > arena_size.x - margin.x or at.y > arena_size.y - margin.y:
		b["edge"] = float(b.get("edge", 0.0)) + seconds
	if is_finite(nearest_enemy):
		b["enemy_distance"] = float(b.get("enemy_distance", 0.0)) + nearest_enemy * seconds
		b["enemy_seconds"] = float(b.get("enemy_seconds", 0.0)) + seconds
		if nearest_enemy < CROWDED_DISTANCE: b["crowded"] = float(b.get("crowded", 0.0)) + seconds


func behaviour_summary() -> Dictionary:
	var b := wave_behaviour
	var total := maxf(float(b.get("seconds", 0.0)), 0.001)
	var enemy_seconds := float(b.get("enemy_seconds", 0.0))
	return {"distance": roundi(float(b.get("distance", 0.0))),
		"moving_share": snappedf(float(b.get("moving", 0.0)) / total, 0.01),
		"edge_share": snappedf(float(b.get("edge", 0.0)) / total, 0.01),
		"crowded_share": snappedf(float(b.get("crowded", 0.0)) / total, 0.01),
		"avg_enemy_distance": roundi(float(b.get("enemy_distance", 0.0)) / enemy_seconds) if enemy_seconds > 0.0 else -1}


func record_goblin(event: StringName, amount: int = 1) -> void:
	goblin_stats[str(event)] = int(goblin_stats.get(str(event), 0)) + maxi(amount, 0)
	wave_goblin_stats[str(event)] = int(wave_goblin_stats.get(str(event), 0)) + maxi(amount, 0)


func record_loot(kind: StringName, amount: int, source: StringName = &"drop") -> void:
	if kind == &"coin":
		coins_collected += amount
		wave_coins += amount
		if amount > 0:
			wave_gold_sources[str(source)] = int(wave_gold_sources.get(str(source), 0)) + amount
	elif kind == &"xp":
		xp_collected += amount
		wave_xp += amount


func record_shop_spending(kind: StringName, amount: int) -> void:
	if amount > 0:
		wave_shop_spending[str(kind)] = int(wave_shop_spending.get(str(kind), 0)) + amount


func record_chest_found() -> void:
	chests_found += 1
	wave_chests_found += 1


func record_chest_kept() -> void:
	chests_kept += 1
	wave_chests_kept += 1


func record_chest_scrapped() -> void:
	chests_scrapped += 1
	wave_chests_scrapped += 1


func recent_dps() -> float:
	return recent_damage / maxf(minf(elapsed - wave_started_at, WINDOW), 1.0)


func recent_kps() -> float:
	return float(kill_events.size() - kill_head) / maxf(minf(elapsed - wave_started_at, WINDOW), 1.0)


func spawns_per_minute() -> float:
	return float(wave_spawns) * 60.0 / maxf(elapsed - wave_started_at, 1.0)


func taken_per_minute() -> float:
	return recent_taken * 60.0 / maxf(minf(elapsed - wave_started_at, WINDOW), 1.0)


func current_wave_summary() -> Dictionary:
	var duration := maxf(elapsed - wave_started_at, 0.0)
	return {
		"wave": current_wave, "profile_id": str(current_profile_id), "combat_seconds": duration,
		"endless_factor": EndlessRules.factor(current_wave),
		"spawns": wave_spawns, "spawns_blocked": wave_spawns_blocked, "self_destructs": wave_self_destructs, "kills": wave_kills,
		"elites_spawned": wave_elites_spawned, "elites_killed": wave_elites_killed,
		"peak_enemies_alive": wave_peak_enemies, "average_enemies_alive": wave_enemy_seconds / maxf(duration, 1.0),
		"peak_enemy_projectiles": wave_peak_enemy_projectiles,
		"damage_dealt": wave_damage, "average_dps": wave_damage / maxf(duration, 1.0),
		"peak_dps": wave_peak_dps, "damage_taken": wave_taken,
		"healing": wave_healing, "overheal": wave_overheal, "build": wave_build.duplicate(true),
		"weapon_damage": wave_weapon_damage.duplicate(), "proc_damage": wave_proc_damage.duplicate(),
		"dodges": wave_dodges,
		"dashes": wave_dashes, "dash_contacts": wave_dash_contacts, "dash_damage": wave_dash_damage,
		"status_damage": wave_status_damage.duplicate(), "status_applications": wave_status_applications.duplicate(),
		"enchantment_support": wave_enchantment_support.duplicate(),
		"coins_collected": wave_coins, "xp_collected": wave_xp,
		"gold_sources": wave_gold_sources.duplicate(), "shop_spending": wave_shop_spending.duplicate(),
		"goblin": wave_goblin_stats.duplicate(),
		"chests_found": wave_chests_found, "chests_kept": wave_chests_kept, "chests_scrapped": wave_chests_scrapped,
		"boss_ttk": wave_boss_ttk,
		"min_health": wave_min_health, "close_calls": wave_close_calls,
		"hits_by_source": wave_hits_by_source.duplicate(true), "behaviour": behaviour_summary(),
	}


func wave_summaries() -> Array[Dictionary]:
	var result := wave_history.duplicate(true)
	if current_wave > 0:
		result.append(current_wave_summary())
	return result


func save_data() -> Dictionary:
	return {
		"elapsed": elapsed, "total_damage": total_damage, "damage_taken": damage_taken,
		"healing": healing, "overheal": overheal,
		"wave_healing": wave_healing, "wave_overheal": wave_overheal, "wave_build": wave_build.duplicate(true),
		"wave_weapon_damage": wave_weapon_damage.duplicate(), "wave_proc_damage": wave_proc_damage.duplicate(),
		"dodges": dodges, "wave_dodges": wave_dodges,
		"dashes": dashes, "dash_contacts": dash_contacts, "dash_damage": dash_damage,
		"wave_dashes": wave_dashes, "wave_dash_contacts": wave_dash_contacts, "wave_dash_damage": wave_dash_damage,
		"status_damage": status_damage.duplicate(), "status_applications": status_applications.duplicate(),
		"wave_status_damage": wave_status_damage.duplicate(), "wave_status_applications": wave_status_applications.duplicate(),
		"kills": kills, "bosses_defeated": bosses_defeated,
		"coins_collected": coins_collected, "xp_collected": xp_collected,
		"goblin_stats": goblin_stats.duplicate(), "wave_goblin_stats": wave_goblin_stats.duplicate(),
		"chests_found": chests_found, "chests_kept": chests_kept, "chests_scrapped": chests_scrapped,
		"weapon_damage": weapon_damage.duplicate(), "proc_damage": proc_damage.duplicate(),
		"enchantment_support": enchantment_support.duplicate(), "wave_enchantment_support": wave_enchantment_support.duplicate(),
		"other_damage": other_damage, "peak_dps": peak_dps,
		"current_wave": current_wave, "current_profile_id": str(current_profile_id), "wave_started_at": wave_started_at,
		"wave_history": wave_history.duplicate(true),
		"wave_spawns": wave_spawns, "wave_spawns_blocked": wave_spawns_blocked, "wave_self_destructs": wave_self_destructs,
		"wave_kills": wave_kills, "wave_elites_spawned": wave_elites_spawned,
		"wave_elites_killed": wave_elites_killed,
		"wave_coins": wave_coins, "wave_xp": wave_xp,
		"wave_gold_sources": wave_gold_sources.duplicate(), "wave_shop_spending": wave_shop_spending.duplicate(),
		"wave_chests_found": wave_chests_found, "wave_chests_kept": wave_chests_kept,
		"wave_chests_scrapped": wave_chests_scrapped,
		"wave_damage": wave_damage, "wave_taken": wave_taken,
		"wave_peak_dps": wave_peak_dps, "wave_boss_ttk": wave_boss_ttk,
		"wave_peak_enemies": wave_peak_enemies, "wave_enemy_seconds": wave_enemy_seconds,
		"wave_peak_enemy_projectiles": wave_peak_enemy_projectiles,
		"wave_min_health": wave_min_health, "min_health": min_health,
		"wave_close_calls": wave_close_calls, "close_calls": close_calls,
		"hits_by_source": hits_by_source.duplicate(true), "wave_hits_by_source": wave_hits_by_source.duplicate(true),
		"wave_behaviour": wave_behaviour.duplicate(),
		"boss_started_at": boss_started_at, "last_boss_ttk": last_boss_ttk,
		"damage_events": damage_events.slice(damage_head).duplicate(true), "kill_events": kill_events.slice(kill_head),
		"taken_events": taken_events.slice(taken_head).duplicate(true),
	}


func restore(saved: Dictionary, wave_number: int) -> void:
	elapsed = maxf(float(saved.get("elapsed", 0.0)), 0.0)
	total_damage = maxf(float(saved.get("total_damage", 0.0)), 0.0)
	damage_taken = maxf(float(saved.get("damage_taken", 0.0)), 0.0)
	healing = maxf(float(saved.get("healing", 0.0)), 0.0)
	overheal = maxf(float(saved.get("overheal", 0.0)), 0.0)
	wave_healing = maxf(float(saved.get("wave_healing", 0.0)), 0.0)
	wave_overheal = maxf(float(saved.get("wave_overheal", 0.0)), 0.0)
	wave_build = saved.get("wave_build", {}).duplicate(true)
	wave_weapon_damage = saved.get("wave_weapon_damage", {}).duplicate()
	wave_proc_damage = saved.get("wave_proc_damage", {}).duplicate()
	dodges = maxi(int(saved.get("dodges", 0)), 0)
	wave_dodges = maxi(int(saved.get("wave_dodges", 0)), 0)
	dashes = maxi(int(saved.get("dashes", 0)), 0)
	dash_contacts = maxi(int(saved.get("dash_contacts", 0)), 0)
	dash_damage = maxf(float(saved.get("dash_damage", 0)), 0)
	wave_dashes = maxi(int(saved.get("wave_dashes", 0)), 0)
	wave_dash_contacts = maxi(int(saved.get("wave_dash_contacts", 0)), 0)
	wave_dash_damage = maxf(float(saved.get("wave_dash_damage", 0)), 0)
	status_damage = saved.get("status_damage", {}).duplicate()
	status_applications = saved.get("status_applications", {}).duplicate()
	wave_status_damage = saved.get("wave_status_damage", {}).duplicate()
	wave_status_applications = saved.get("wave_status_applications", {}).duplicate()
	kills = maxi(int(saved.get("kills", 0)), 0)
	bosses_defeated = maxi(int(saved.get("bosses_defeated", 0)), 0)
	coins_collected = maxi(int(saved.get("coins_collected", 0)), 0)
	goblin_stats = saved.get("goblin_stats", {}).duplicate()
	wave_goblin_stats = saved.get("wave_goblin_stats", {}).duplicate()
	xp_collected = maxi(int(saved.get("xp_collected", 0)), 0)
	chests_found = maxi(int(saved.get("chests_found", 0)), 0)
	chests_kept = maxi(int(saved.get("chests_kept", 0)), 0)
	chests_scrapped = maxi(int(saved.get("chests_scrapped", 0)), 0)
	weapon_damage = saved.get("weapon_damage", {}).duplicate()
	proc_damage = saved.get("proc_damage", {}).duplicate()
	enchantment_support = saved.get("enchantment_support", {}).duplicate()
	wave_enchantment_support = saved.get("wave_enchantment_support", {}).duplicate()
	other_damage = maxf(float(saved.get("other_damage", 0.0)), 0.0)
	peak_dps = maxf(float(saved.get("peak_dps", 0.0)), 0.0)
	current_wave = maxi(int(saved.get("current_wave", wave_number)), 0)
	current_profile_id = StringName(str(saved.get("current_profile_id", "")))
	wave_started_at = clampf(float(saved.get("wave_started_at", elapsed)), 0.0, elapsed)
	wave_history.assign(saved.get("wave_history", []))
	wave_spawns = maxi(int(saved.get("wave_spawns", 0)), 0)
	wave_spawns_blocked = maxi(int(saved.get("wave_spawns_blocked", 0)), 0)
	wave_self_destructs = maxi(int(saved.get("wave_self_destructs", 0)), 0)
	wave_kills = maxi(int(saved.get("wave_kills", 0)), 0)
	wave_elites_spawned = maxi(int(saved.get("wave_elites_spawned", 0)), 0)
	wave_elites_killed = maxi(int(saved.get("wave_elites_killed", 0)), 0)
	wave_coins = maxi(int(saved.get("wave_coins", 0)), 0)
	wave_xp = maxi(int(saved.get("wave_xp", 0)), 0)
	wave_gold_sources = saved.get("wave_gold_sources", {}).duplicate()
	wave_shop_spending = saved.get("wave_shop_spending", {}).duplicate()
	wave_chests_found = maxi(int(saved.get("wave_chests_found", 0)), 0)
	wave_chests_kept = maxi(int(saved.get("wave_chests_kept", 0)), 0)
	wave_chests_scrapped = maxi(int(saved.get("wave_chests_scrapped", 0)), 0)
	wave_damage = maxf(float(saved.get("wave_damage", 0.0)), 0.0)
	wave_taken = maxf(float(saved.get("wave_taken", 0.0)), 0.0)
	wave_peak_dps = maxf(float(saved.get("wave_peak_dps", 0.0)), 0.0)
	wave_boss_ttk = maxf(float(saved.get("wave_boss_ttk", 0.0)), 0.0)
	wave_peak_enemies = maxi(int(saved.get("wave_peak_enemies", 0)), 0)
	wave_enemy_seconds = maxf(float(saved.get("wave_enemy_seconds", 0.0)), 0.0)
	wave_peak_enemy_projectiles = maxi(int(saved.get("wave_peak_enemy_projectiles", 0)), 0)
	wave_min_health = clampf(float(saved.get("wave_min_health", 1.0)), 0.0, 1.0)
	min_health = clampf(float(saved.get("min_health", 1.0)), 0.0, 1.0)
	wave_close_calls = maxi(int(saved.get("wave_close_calls", 0)), 0)
	close_calls = maxi(int(saved.get("close_calls", 0)), 0)
	hits_by_source = _hit_map(saved.get("hits_by_source", {}))
	wave_hits_by_source = _hit_map(saved.get("wave_hits_by_source", {}))
	wave_behaviour.clear()
	var behaviour: Variant = saved.get("wave_behaviour", {})
	if behaviour is Dictionary:
		for key in behaviour:
			if behaviour[key] is float or behaviour[key] is int: wave_behaviour[str(key)] = float(behaviour[key])
	behaviour_position = Vector2.INF
	boss_started_at = float(saved.get("boss_started_at", -1.0))
	last_boss_ttk = maxf(float(saved.get("last_boss_ttk", 0.0)), 0.0)
	damage_events.assign(saved.get("damage_events", []))
	kill_events.assign(saved.get("kill_events", []))
	taken_events.assign(saved.get("taken_events", []))
	damage_head = 0
	kill_head = 0
	taken_head = 0
	recent_damage = 0.0
	recent_taken = 0.0
	for event in damage_events:
		recent_damage += float(event["amount"])
	for event in taken_events:
		recent_taken += float(event["amount"])
	_prune_events()


func record_enchantment_support(kind: StringName, amount: float) -> void:
	if not is_finite(amount) or amount <= 0:
		return
	var key := str(kind)
	enchantment_support[key] = float(enchantment_support.get(key, 0)) + amount
	wave_enchantment_support[key] = float(wave_enchantment_support.get(key, 0)) + amount


# Hits in one frame share a timestamp and expiration; keep one bucket per frame.
# Old saves with one entry per hit remain valid.
func _append_amount(events: Array[Dictionary], amount: float) -> void:
	if not events.is_empty() and float(events[-1]["at"]) == elapsed:
		events[-1]["amount"] = float(events[-1]["amount"]) + amount
	else:
		events.append({"at": elapsed, "amount": amount})


func _prune_events() -> void:
	while damage_head < damage_events.size() and elapsed - float(damage_events[damage_head]["at"]) >= WINDOW:
		recent_damage -= float(damage_events[damage_head]["amount"])
		damage_head += 1
	while kill_head < kill_events.size() and elapsed - kill_events[kill_head] >= WINDOW:
		kill_head += 1
	while taken_head < taken_events.size() and elapsed - float(taken_events[taken_head]["at"]) >= WINDOW:
		recent_taken -= float(taken_events[taken_head]["amount"])
		taken_head += 1
	# Amortized compaction instead of shifting the whole array per expired hit.
	if damage_head > 0 and damage_head * 2 >= damage_events.size():
		damage_events = damage_events.slice(damage_head)
		damage_head = 0
	if kill_head > 0 and kill_head * 2 >= kill_events.size():
		kill_events = kill_events.slice(kill_head)
		kill_head = 0
	if taken_head > 0 and taken_head * 2 >= taken_events.size():
		taken_events = taken_events.slice(taken_head)
		taken_head = 0
	recent_damage = maxf(recent_damage, 0.0)
	recent_taken = maxf(recent_taken, 0.0)


static func _hit_map(value: Variant) -> Dictionary:
	var result := {}
	if not value is Dictionary: return result
	for key in value:
		var entry: Variant = value[key]
		if entry is Array and entry.size() == 2: result[str(key)] = [int(entry[0]), float(entry[1])]
	return result
