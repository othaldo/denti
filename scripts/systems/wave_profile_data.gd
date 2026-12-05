class_name WaveProfileData
extends Resource
## A wave theme: its scripted spawn events, its stream mix and optional rules.
## (Named "profile" for save and report compatibility.)

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export_range(1, 20) var first_wave: int = 1
@export_range(1, 20) var last_wave: int = 20
@export var weight: float = 1.0
## Stream weights by enemy display name; missing names keep 1.0.
@export var enemy_weight_multipliers: Dictionary = {}
@export_group("Events")
@export var events: Array[WaveEventData] = []
## Share of the wave's event budget; 1.0 spends what the former bursts did.
@export var event_budget: float = 1.0
@export_group("Stream")
## Extra enemies joining the ordinary stream mix after `extra_stream_delay` s.
@export var extra_stream: Array[EnemyData] = []
@export var extra_stream_weights: PackedFloat32Array = PackedFloat32Array()
@export var extra_stream_delay: float = 10.0
## Multiplies the ordinary stream's spawn rate.
@export var stream_density: float = 1.0
@export_group("Rules")
## Applied to ordinary (non-boss, non-elite) enemies spawned in this wave.
@export var enemy_speed_factor: float = 1.0
@export var enemy_health_factor: float = 1.0


func multiplier_for(enemy: EnemyData) -> float:
	return maxf(float(enemy_weight_multipliers.get(enemy.display_name, 1.0)), 0.0)


func covers(wave_number: int) -> bool:
	var baseline := EndlessRules.baseline_wave(wave_number)
	return baseline >= first_wave and (baseline <= last_wave or wave_number >= EndlessRules.FIRST_WAVE)


func has_rules() -> bool:
	return not is_equal_approx(enemy_speed_factor, 1.0) or not is_equal_approx(enemy_health_factor, 1.0)
