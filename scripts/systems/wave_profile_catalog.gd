class_name WaveProfileCatalog
extends RefCounted
## Wave themes. Every ordinary wave rolls one; it scripts the wave's spawn
## events, shifts the stream mix and may add a rule (docs/WAVE_THEMES.md).

const SWARM: WaveProfileData = preload("res://data/wave_profiles/swarm.tres")
const PROFILES: Array[WaveProfileData] = [
	SWARM,
	preload("res://data/wave_profiles/crossfire.tres"),
	preload("res://data/wave_profiles/rush.tres"),
	preload("res://data/wave_profiles/sugar_flood.tres"),
	preload("res://data/wave_profiles/caries_nests.tres"),
	preload("res://data/wave_profiles/crumb_storm.tres"),
	preload("res://data/wave_profiles/fizz_storm.tres"),
	preload("res://data/wave_profiles/tartar_guard.tres"),
	preload("res://data/wave_profiles/worm_hunt.tres"),
	preload("res://data/wave_profiles/floss_web.tres"),
	preload("res://data/wave_profiles/siege.tres"),
	preload("res://data/wave_profiles/sugar_rush.tres"),
	preload("res://data/wave_profiles/grand_assault.tres"),
]


static func by_id(id: StringName) -> WaveProfileData:
	for profile in PROFILES:
		if profile.id == id:
			return profile
	return null


## Theme for waves whose saved theme no longer exists.
static func fallback() -> WaveProfileData:
	return SWARM


static func available(wave_number: int, avoid_ids: Array[StringName] = []) -> Array[WaveProfileData]:
	var pool: Array[WaveProfileData] = []
	for profile in PROFILES:
		if profile.covers(wave_number) and not avoid_ids.has(profile.id):
			pool.append(profile)
	return pool


static func roll_for_wave(wave_number: int, avoid_id: StringName = &"") -> StringName:
	if wave_number <= 0:
		return &""
	var avoid: Array[StringName] = [avoid_id]
	var pool := available(wave_number, avoid)
	if pool.is_empty():
		pool = available(wave_number)
	if pool.is_empty():
		return &""
	var total := 0.0
	for profile in pool:
		total += maxf(profile.weight, 0.0)
	var roll := randf() * total
	for profile in pool:
		roll -= maxf(profile.weight, 0.0)
		if roll < 0.0:
			return profile.id
	return pool[-1].id
