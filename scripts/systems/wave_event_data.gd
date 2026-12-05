class_name WaveEventData
extends Resource
## One scripted spawn group of a wave theme: who arrives, how many, when, how
## often and in which formation. Replaces the old fixed burst slots.

enum Formation {
	EDGE_LINE, ## a row just outside one open view edge
	PINCER,    ## two rows on opposite view edges at once
	RING,      ## a circle around Denti with one escape gap
	STAMPEDE,  ## rows that rush straight across the view along announced lanes
	CLUSTER,   ## a tight group at one announced spot
	SCATTER,   ## single enemies spread over announced spots in the view
	PAIRS,     ## partners on opposite sides of Denti; tether roles get linked
}

@export var id: StringName
@export var formation: Formation = Formation.EDGE_LINE
@export_group("Roster")
## Leaders, supports and other fixed members; their count does not scale.
@export var fixed: Array[EnemyData] = []
@export var fixed_counts: PackedInt32Array = PackedInt32Array()
## Scaled body of the group: base + per_wave * wave, then density/difficulty.
@export var filler: EnemyData
@export var count_base: float = 0.0
@export var count_per_wave: float = 0.0
@export var count_max: int = 40
@export_group("Timing")
## Wave-progress fraction range of the first spawn.
@export var start := Vector2(0.2, 0.3)
@export_range(1, 20) var repeats: int = 1
@export var repeat_interval: float = 5.0
## Seconds removed from the interval after every repeat.
@export var interval_step: float = 0.0
@export var min_interval: float = 1.5
@export_range(0.0, 1.0, 0.01) var chance: float = 1.0
@export var min_wave: int = 1
@export var max_wave: int = 9999
@export_group("Formation")
## Stampede rushers run at move_speed times this factor.
@export var rush_speed_factor: float = 2.2


func applies_to(wave_number: int) -> bool:
	var baseline := EndlessRules.baseline_wave(wave_number)
	return baseline >= min_wave and baseline <= max_wave


## Filler count before density/difficulty scaling.
func base_filler(wave_number: int) -> float:
	if filler == null:
		return 0.0
	return maxf(count_base + count_per_wave * EndlessRules.baseline_wave(wave_number), 0.0)


## The full roster of one spawn of this event.
func roster(filler_count: int) -> Array[EnemyData]:
	var result: Array[EnemyData] = []
	for index in fixed.size():
		var amount := fixed_counts[index] if index < fixed_counts.size() else 1
		for _member in amount:
			result.append(fixed[index])
	if filler != null:
		for _member in clampi(filler_count, 0, count_max):
			result.append(filler)
	return result


## Seconds after the first spawn at which each repeat fires.
func repeat_offsets() -> Array[float]:
	var offsets: Array[float] = [0.0]
	var at := 0.0
	var interval := repeat_interval
	for _index in repeats - 1:
		at += interval
		offsets.append(at)
		interval = maxf(interval - interval_step, min_interval)
	return offsets
