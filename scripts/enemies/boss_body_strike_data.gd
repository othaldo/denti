class_name BossBodyStrikeData
extends Resource
## One announced body attack a boss uses between its signature patterns.

enum Kind { SWEEP, LUNGE, SLAM }
@export var kind := Kind.LUNGE
## Starts only while Denti is at most this far from the boss centre.
@export var trigger_distance := 360.0
## Sweep radius, lunge distance, or slam targeting distance.
@export var reach := 300.0
## A lunge ends this far beyond Denti's locked position, within `reach`.
@export var overshoot := 70.0
@export var half_angle_degrees := 50.0
## Narrow a sweep near the arena boundary to leave a way out along the wall.
@export var edge_half_angle_degrees := 0.0
@export var edge_margin := 100.0
## Minimum distance for a follow-up when the player is near a wall.
@export var edge_min_followup_distance := 0.0
## Fraction of the boss radius used for a lunge or slam hit.
@export var body_scale := 0.85
@export var warning_seconds := 0.8
@export var strike_seconds := 0.35
## Recovery after the last strike in a chain.
@export var recovery_seconds := 0.45
## Recovery before a follow-up. Negative uses the final recovery for both.
@export var chain_recovery_seconds := -1.0
@export var damage_factor := 0.85
@export var source := &"boss_body"
@export var warning_color := Color(1, 0.29, 0.16, 0.95)
## Strikes per chain by boss phase; follow-ups re-aim with a shorter warning.
@export var chain_by_phase := PackedInt32Array([1])
@export var followup_warning_seconds := 0.5
## Only subsequent slams lead a moving target. The warning still locks the impact point.
@export var slam_followup_lead_seconds := 0.0
@export var slam_followup_lead_distance := 0.0
## Optional second attack type after the first group of strikes.
@export var finisher: BossBodyStrikeData

func with_recovery_multiplier(multiplier: float, minimum: float) -> BossBodyStrikeData:
	var tuned := _scaled_recovery(multiplier, minimum)
	if finisher != null: tuned.finisher = finisher._scaled_recovery(multiplier, minimum)
	return tuned

func _scaled_recovery(multiplier: float, minimum: float) -> BossBodyStrikeData:
	var tuned := duplicate() as BossBodyStrikeData
	tuned.recovery_seconds = maxf(minf(recovery_seconds, minimum), recovery_seconds * multiplier)
	if chain_recovery_seconds >= 0: tuned.chain_recovery_seconds *= multiplier
	return tuned

func chain_count(phase: int) -> int:
	if chain_by_phase.is_empty(): return 1
	return maxi(chain_by_phase[clampi(phase, 0, chain_by_phase.size() - 1)], 1)

func total_seconds(warning: float = -1, has_followup: bool = false) -> float:
	var recovery := chain_recovery_seconds if has_followup and chain_recovery_seconds >= 0 else recovery_seconds
	return (warning_seconds if warning < 0 else warning) + strike_seconds + recovery
