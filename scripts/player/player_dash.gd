class_name PlayerDash
extends RefCounted

signal started
@warning_ignore("unused_signal")
signal contacted

const DEFAULT: DashData = preload("res://data/player/dash.tres")
var config: DashData = DEFAULT
var stats: PlayerStats
var capacity: float:
	get: return stats.max_stamina() if is_instance_valid(stats) else config.capacity
var charge: float = 100.0
var cooldown: float = 0.0
var recovery: float = 0.0
var remaining: float = 0.0
## Contact grace left after the last dash ended.
var grace: float = 0.0
var direction := Vector2.DOWN
var last_direction := Vector2.DOWN
## Talent reduction of the per-dash cost; never below half the class cost.
var cost_cut := 0.0
## Talent bonus to dash length; duration stays fixed, so the dash gets faster.
var distance_bonus := 0.0
## Assassin Rausch: dashes cost no root power while it lasts.
var free_dashes := false
var active: bool:
	get: return remaining > 0.0

func distance() -> float:
	return config.distance + maxf(distance_bonus, 0.0)

func in_contact_grace() -> bool:
	return not active and grace > 0.0

func cost() -> float:
	if free_dashes: return 0.0
	return maxf(config.cost - cost_cut, config.cost * 0.5)

func ready_to_dash() -> bool:
	return not active and charge >= cost() - 0.00001 and cooldown <= 0.00001

func request(movement: Vector2, in_combat: bool) -> bool:
	clamp_charge()
	if not in_combat or not ready_to_dash():
		return false
	direction = movement.normalized() if not movement.is_zero_approx() else last_direction
	last_direction = direction
	charge = maxf(charge - cost(), 0.0)
	cooldown = config.cooldown
	remaining = config.duration
	recovery = config.recovery_delay
	started.emit()
	return true

func reset_wave() -> void:
	charge = capacity
	cooldown = 0.0
	recovery = 0.0
	remaining = 0.0
	grace = 0.0

func finish() -> void:
	if active:
		remaining = 0.0
		recovery = config.recovery_delay
		grace = config.contact_grace

# Returns the time occupied by motion. Recovery can consume the rest of a
# long frame, but never overlaps the actual dash or its recovery delay.
func advance(player: Player, delta: float) -> void:
	var time := maxf(delta, 0.0)
	if time <= 0.0: return
	cooldown = maxf(cooldown - time, 0.0)
	if not active: grace = maxf(grace - time, 0.0)
	if active:
		var used := minf(time, remaining)
		var before := player.global_position
		var stopped := DashCollision.move(player, direction * distance() / config.duration * used, used)
		if stopped:
			used *= clampf(before.distance_to(player.global_position) / (distance() / config.duration * used), 0, 1)
		player.dash_motion_seconds = used
		remaining = maxf(remaining - used, 0.0)
		time -= used
		if stopped:
			finish()
		elif not active:
			grace = config.contact_grace
		if active:
			return
	var delay := minf(recovery, time)
	recovery -= delay
	time -= delay
	charge = minf(capacity, charge + time * config.recharge_rate)

func clamp_charge() -> void:
	# Capacity upgrades never grant free charge; reductions cannot overfill it.
	charge = clampf(charge, 0.0, capacity)

func save_data() -> Dictionary:
	return {"charge": charge, "cooldown": cooldown, "recovery": recovery, "remaining": remaining, "grace": grace,
		"direction": SnapshotValues.vector_data(direction), "last_direction": SnapshotValues.vector_data(last_direction)}

func restore(saved: Dictionary) -> void:
	charge = clampf(float(saved.get("charge", capacity)), 0.0, capacity)
	cooldown = clampf(float(saved.get("cooldown", 0.0)), 0.0, config.cooldown)
	recovery = clampf(float(saved.get("recovery", 0.0)), 0.0, config.recovery_delay)
	remaining = clampf(float(saved.get("remaining", 0.0)), 0.0, config.duration)
	grace = clampf(float(saved.get("grace", 0.0)), 0.0, config.contact_grace)
	direction = SnapshotValues.read_vector(saved.get("direction", [0.0, 1.0])).normalized()
	last_direction = SnapshotValues.read_vector(saved.get("last_direction", [0.0, 1.0])).normalized()
	if direction.is_zero_approx(): direction = Vector2.DOWN
	if last_direction.is_zero_approx(): last_direction = Vector2.DOWN
