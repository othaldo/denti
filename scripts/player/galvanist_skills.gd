class_name GalvanistSkills
extends ClassSkillModule

## Galvanist: "Laufen lädt, Funken entladen" (docs/CLASS_GALVANIST.md).
## Walking charges a voltage; the dash discharges it as a ring of floor sparks.
## Every Leiter hit jumps on at least once, without water. Holding full charge
## too long causes a short circuit. Lightning itself lives in LightningField.
## Skills: Funkenschwarm (spark volleys), Gabelblitz (forked chains),
## Entladung (the dash path becomes a wave of current).

const BASE_CAP := 100.0
const HIGH_CAP := 150.0
## Full charge after about five seconds of walking at base speed.
const CHARGE_PER_DISTANCE := BASE_CAP / (PlayerStats.BASE_MOVE_SPEED * 5.0)
const DRAIN_PER_SECOND := 10.0
const FULL_TEMPO := 1.0 / 1.2
const OVERLOAD_SECONDS := 4.0
const CONDENSER_SECONDS := 1.5
const SHORT_SHARE := 0.08
const HIGH_SHORT_SHARE := 0.15
const ROD_COOLDOWN := 20.0
const RING_SPARK_PER_CHARGE := 8.0
const DISCHARGE_BASE := 8.0
const DISCHARGE_RANGED := 1.2
const DISCHARGE_RADIUS := 90.0
const WAVE_RADIUS := 60.0
const SWARM_EVERY := 4
const SWARM_SPARKS := 6
const FORK_EVERY := 5
const KILL_CHARGE := 3.0
const BLAST_RADIUS := 70.0
const BLAST_SHARE := 0.5
const METAL_ITEMS: Array[StringName] = [&"gold_filling", &"amalgam_core", &"metal_crown", &"gold_probe"]
const CHARGE_COLOR := Color(0.9, 0.78, 1.0)
const FIELD_GUARD_FACTOR := 0.9

var charge := 0.0
var full_time := 0.0
var still_time := 0.0
var rod_cooldown := 0.0
var conductor_attacks := 0
var chain_attacks := 0
var last_position := Vector2.INF
## Iontophorese: after each pulse Denti takes less damage for a moment.
var field_guard := 0.0


func class_id() -> StringName:
	return &"galvanist"


static func for_player(denti: Player) -> GalvanistSkills:
	if denti == null or denti.stats == null or denti.stats.class_data == null or denti.stats.class_data.id != &"galvanist": return null
	return denti.skill_module(&"galvanist") as GalvanistSkills


func reset_wave() -> void:
	super.reset_wave()
	charge = 0.0
	full_time = 0.0
	still_time = 0.0
	conductor_attacks = 0
	chain_attacks = 0
	last_position = Vector2.INF
	var field := LightningField.for_player(player) if player != null and player.is_inside_tree() else null
	if field != null: field.clear()


func cap() -> float:
	return HIGH_CAP if power("galv_high_voltage") > 0.0 else BASE_CAP


func full() -> bool:
	return charge >= BASE_CAP - 0.001


func metal_items() -> int:
	var total := 0
	for id in METAL_ITEMS: total += items().count(id)
	return total


func charge_gain(distance: float) -> float:
	var factor := 1.0 + 0.25 * power("galv_friction") + 0.05 * power("galv_polarity") * metal_items()
	return distance * CHARGE_PER_DISTANCE * factor


func add_charge(amount: float) -> void:
	charge = clampf(charge + amount, 0.0, cap())


func advance(delta: float) -> void:
	if not active():
		return
	rod_cooldown = maxf(rod_cooldown - delta, 0.0)
	field_guard = maxf(field_guard - delta, 0.0)
	var at := player.global_position
	var moved := 0.0 if last_position == Vector2.INF else at.distance_to(last_position)
	last_position = at
	if moved > 0.5:
		still_time = 0.0
		add_charge(charge_gain(moved))
	else:
		still_time += delta
		var delay := 1.0 if power("galv_battery") > 0.0 else 0.0
		if still_time > delay: charge = maxf(charge - DRAIN_PER_SECOND * delta, 0.0)
	if full():
		full_time += delta
		if full_time >= OVERLOAD_SECONDS + CONDENSER_SECONDS * power("galv_condenser"): _short_circuit()
	else:
		full_time = 0.0
	super.advance(delta)


func _short_circuit() -> void:
	var over := charge > BASE_CAP
	charge = 0.0
	full_time = 0.0
	if power("galv_rod") > 0.0 and rod_cooldown <= 0.0:
		# Blitzableiter: the overload becomes a shield charge.
		rod_cooldown = ROD_COOLDOWN
		player.stats.grant_shield(1)
		flash(player.global_position, 40.0, CHARGE_COLOR)
		return
	var amount := player.stats.max_health * (HIGH_SHORT_SHARE if over else SHORT_SHARE)
	player.stats.take_damage(amount, false)
	flash(player.global_position, 46.0, Color(1.0, 0.45, 0.4))


func weapon_interval_factor(weapon: WeaponInstance) -> float:
	if not active() or weapon == null or weapon.data.conductor == null: return 1.0
	return FULL_TEMPO if full() else 1.0


func damage_bonus(_enemy: Enemy, weapon: WeaponData) -> float:
	# Hochspannung: above the normal cap every bolt hits twice as hard.
	if not active() or weapon == null or weapon.conductor == null: return 0.0
	return 100.0 if charge > BASE_CAP else 0.0


func on_dash_ended(start: Vector2, end: Vector2) -> void:
	if not active() or not player.combat_active(): return
	var field := LightningField.for_player(player)
	# Kugelblitz: every orb rushes to the dash end and bursts there.
	if field != null: field.pull_orbs(end)
	if charge <= 1.0: return
	var share := charge / BASE_CAP
	var damage := (DISCHARGE_BASE + DISCHARGE_RANGED * player.stats.ranged_damage) * share
	var count := int(charge / RING_SPARK_PER_CHARGE) + int(power("galv_spark_flight"))
	field.spark_ring(end, count, damage, null)
	for enemy in player.nearby_enemies(end, DISCHARGE_RADIUS):
		if enemy != null and enemy.health > 0.0 and enemy.is_targetable():
			enemy.take_damage(player.stats.scale_damage(damage), null, false, &"class_galvanist_discharge")
	if power("skill_discharge") > 0.0:
		# Entladung: a wave of current along the whole dash path.
		for enemy in player.enemies_on_segment(start, end, WAVE_RADIUS):
			if enemy != null and enemy.health > 0.0 and enemy.is_targetable():
				enemy.take_damage(player.stats.scale_damage(damage * 1.5), null, false, &"class_galvanist_discharge")
		field.bolts.append({"points": PackedVector2Array([start, end]), "life": 0.3, "duration": 0.3, "width": 2.2})
	flash(end, DISCHARGE_RADIUS, CHARGE_COLOR)
	charge = 0.0
	full_time = 0.0


func on_field_pulse(conductor: ConductorData) -> void:
	field_guard = conductor.field_armor_seconds


func incoming_factor(_source: StringName, _origin: Vector2) -> float:
	return FIELD_GUARD_FACTOR if active() and field_guard > 0.0 else 1.0


## Called by LightningField after every Leiter attack.
func on_conductor_attack(weapon: WeaponInstance, origin: Vector2, first: Enemy) -> void:
	conductor_attacks += 1
	if power("skill_spark_swarm") > 0.0 and conductor_attacks % SWARM_EVERY == 0:
		var field := LightningField.for_player(player)
		var targets := _nearest_three(origin)
		var damage := weapon.data.raw_damage_with_stats(weapon.tier, player.stats) * 0.55
		for index in SWARM_SPARKS:
			var at: Vector2 = targets[index % targets.size()].global_position if not targets.is_empty() else first.global_position
			field.spawn_sparks(origin, origin.direction_to(at), 1, damage, weapon, 0.0, 0.3)


func _nearest_three(at: Vector2) -> Array[Enemy]:
	var found := player.nearby_enemies(at, 400.0)
	found.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.distance_squared_to(at) < b.global_position.distance_squared_to(at))
	var result: Array[Enemy] = []
	for enemy in found:
		if enemy != null and enemy.health > 0.0 and enemy.is_targetable(): result.append(enemy)
		if result.size() >= 3: break
	return result


func chain_jumps(conductor: ConductorData, tier: int) -> int:
	return conductor.jumps_at_tier(tier) + int(power("galv_conductor"))


func jump_range(conductor: ConductorData) -> float:
	var base := conductor.jump_range if conductor != null else 150.0
	return base * (1.3 if power("galv_reach") > 0.0 else 1.0)


func falloff(conductor: ConductorData) -> float:
	var base := conductor.falloff if conductor != null else 0.12
	base *= maxf(1.0 - 0.3 * power("galv_low_loss"), 0.1)
	return minf(base * (2.0 if can_return() else 1.0), 0.9)


func fork_due() -> bool:
	if power("skill_fork") <= 0.0: return false
	chain_attacks += 1
	return chain_attacks % FORK_EVERY == 0


## Zündfunke: the first jump may hit like a critical strike.
func first_jump_factor() -> float:
	var ranks := power("galv_ignition")
	return 1.5 if ranks > 0.0 and randf() < 0.2 * ranks else 1.0


func can_return() -> bool:
	return power("galv_backlash") > 0.0


func on_chain_end(last: Enemy, damage: float) -> void:
	if power("galv_final_blast") > 0.0 and is_instance_valid(last):
		# Schlussknall: the last jump discharges around its target.
		var at := last.global_position
		for enemy in player.nearby_enemies(at, BLAST_RADIUS):
			if enemy != null and enemy.health > 0.0 and enemy.is_targetable():
				enemy.take_damage(player.stats.scale_damage(damage * BLAST_SHARE), null, false, &"class_galvanist_blast")
		flash(at, BLAST_RADIUS, CHARGE_COLOR)
	if power("galv_nerve") > 0.0 and is_instance_valid(last) and not last.data.is_boss:
		last.apply_stun(0.25)


func spark_count(base: int) -> int:
	return base + int(power("galv_spark_flight"))


func spark_life_factor() -> float:
	return 1.0 + 0.3 * power("galv_restless")


func sparks_pierce() -> bool:
	return power("galv_storm_floor") > 0.0


func sparks_home() -> bool:
	return power("galv_hunter") > 0.0


func sparks_split() -> bool:
	return power("galv_split") > 0.0


func leaves_spots() -> bool:
	return power("galv_ground") > 0.0


func spot_factor() -> float:
	return 2.0 if power("galv_afterglow") > 0.0 else 1.0


func on_spark_hit(charge_gain_value: float, killed: bool) -> void:
	add_charge(charge_gain_value)
	if killed and power("galv_collector") > 0.0: add_charge(KILL_CHARGE)


func _draw() -> void:
	super._draw()
	if not active() or player == null: return
	var share := clampf(charge / BASE_CAP, 0.0, 1.5)
	if share <= 0.01: return
	var at := to_local(player.global_position + Vector2(0, -4))
	var color := CHARGE_COLOR if share < 1.0 else Color(1.0, 0.95, 0.55)
	if charge > BASE_CAP: color = Color(1.0, 0.5, 0.45)
	draw_arc(at, 30.0, -PI * 0.5, -PI * 0.5 + TAU * minf(share, 1.0), 32, Color(color, 0.85), 3.0, true)
	if full():
		var warn := clampf(full_time / (OVERLOAD_SECONDS + CONDENSER_SECONDS * power("galv_condenser")), 0.0, 1.0)
		draw_arc(at, 35.0, 0.0, TAU, 32, Color(1.0, 0.45, 0.4, 0.25 + 0.5 * warn), 2.0, true)


func save_data() -> Dictionary:
	return {"charge": charge, "full_time": full_time, "rod_cooldown": rod_cooldown, "conductor_attacks": conductor_attacks, "chain_attacks": chain_attacks}


func restore(saved: Dictionary) -> void:
	reset_wave()
	charge = clampf(float(saved.get("charge", 0.0)), 0.0, HIGH_CAP)
	full_time = clampf(float(saved.get("full_time", 0.0)), 0.0, OVERLOAD_SECONDS + CONDENSER_SECONDS * 3.0)
	rod_cooldown = clampf(float(saved.get("rod_cooldown", 0.0)), 0.0, ROD_COOLDOWN)
	conductor_attacks = maxi(int(saved.get("conductor_attacks", 0)), 0)
	chain_attacks = maxi(int(saved.get("chain_attacks", 0)), 0)
