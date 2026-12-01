class_name LightningField
extends Node2D
## Shared lightning of Leiter weapons and the Galvanist (docs/CLASS_GALVANIST.md):
## chain jumps from enemy to enemy, sparks that crawl over the floor, arcs and
## strikes from above. Weapon hits go through WeaponAttackShapes.hit, so items,
## enchantments, telemetry and growth apply like for every other weapon.
## Sparks and bolts are short-lived effects and are not saved.

const MAX_SPARKS := 48
const BOLT_SECONDS := 0.16
const ARC_SECONDS := 0.2
const SPARK_SPEED := 300.0
const SPARK_TURN_SECONDS := Vector2(0.12, 0.2)
## Sparks wander up to this far (radians) from their starting heading.
const SPARK_WANDER := 1.05
const SPARK_SPREAD := 1.05
const SPARK_HIT_RADIUS := 14.0
const SPARK_HOMING_RANGE := 160.0
const SPOT_RADIUS := 40.0
const SPOT_TICK := 0.5
const SPOT_SHARE := 0.3
const SPOT_SECONDS := 1.5
const STRIKE_HEIGHT := 230.0
const MAX_ORBS := 8
const ORB_RADIUS := 13.0
const ORB_POP_RADIUS := 70.0
const ORB_PULL_SPEED := 900.0
const PULSE_SECONDS := 0.3
const JAG_STEP := 18.0
const JAG_OFFSET := 7.0
const CORE := Color(1.0, 0.97, 0.78)
const GLOW := Color(0.72, 0.52, 1.0)
const WARNING := Color(0.86, 0.68, 1.0)
const SPARK_GLOW := Color(0.62, 0.74, 1.0)
const SPARK_CORE := Color(1.0, 1.0, 1.0)
const SPARK_TWIGS := 5
const SPARK_TWIG_LENGTH := Vector2(9.0, 22.0)
const SPARK_STREAK := 30.0

var player: Player
var bolts: Array[Dictionary] = []
var sparks: Array[Dictionary] = []
var spots: Array[Dictionary] = []
var strikes: Array[Dictionary] = []
var orbs: Array[Dictionary] = []
var pulses: Array[Dictionary] = []
var floor_layer: Node2D


static func for_player(denti: Player) -> LightningField:
	if denti == null or not is_instance_valid(denti) or denti.get_parent() == null: return null
	var existing := denti.get_parent().get_node_or_null("Lightning") as LightningField
	if existing != null: return existing
	var field := LightningField.new()
	field.name = "Lightning"
	field.player = denti
	denti.get_parent().add_child(field)
	return field


func _ready() -> void:
	# Bolts above enemies (z 3), below items and damage numbers.
	z_index = 6
	floor_layer = Node2D.new()
	floor_layer.name = "Floor"
	# Floor sparks crawl over the arena floor (z 0) but under enemies.
	floor_layer.z_as_relative = false
	floor_layer.z_index = 2
	floor_layer.draw.connect(_draw_floor)
	add_child(floor_layer)


func clear() -> void:
	bolts.clear()
	sparks.clear()
	spots.clear()
	strikes.clear()
	orbs.clear()
	pulses.clear()
	queue_redraw()
	if floor_layer != null: floor_layer.queue_redraw()


func galvanist() -> GalvanistSkills:
	return GalvanistSkills.for_player(player)


## One attack of a Leiter weapon on `targets[0]`.
func fire(weapon: WeaponInstance, targets: Array[Enemy], damage: float, critical: bool) -> void:
	var conductor := weapon.data.conductor
	if conductor == null or targets.is_empty(): return
	var origin := weapon.muzzle_position()
	var first := targets[0]
	var galv := galvanist()
	if conductor.health_cost > 0.0 and (galv == null or not player.is_moving):
		# Brausebatterie: the Galvanist pays only while standing still.
		player.stats.pay_health(conductor.health_cost)
	match conductor.form:
		ConductorData.Form.CHAIN:
			var jumps := galv.chain_jumps(conductor, weapon.tier) if galv != null else conductor.other_jumps
			chain(origin, first, damage, jumps, weapon)
			if galv != null and galv.fork_due():
				var other := _nearest(first.global_position, galv.jump_range(conductor), {first.get_instance_id(): true})
				if other != null: chain(first.global_position, other, damage * 0.7, jumps, weapon)
		ConductorData.Form.SPARK:
			var count := galv.spark_count(conductor.sparks) if galv != null else conductor.other_sparks
			spawn_sparks(origin, origin.direction_to(first.global_position), count, damage * conductor.spark_share, weapon, conductor.spark_charge if galv != null else 0.0)
		ConductorData.Form.ARC:
			var forks := conductor.arc_forks if galv != null else 0
			var hit := chain(origin, first, damage, forks, weapon, conductor.arc_range, 0.3, ARC_SECONDS)
			if galv != null:
				for enemy in hit:
					if is_instance_valid(enemy) and enemy.health > 0.0:
						enemy.apply_bleed(damage * conductor.arc_bleed * player.stats.damage_factor(), 2.5, 3)
		ConductorData.Form.STRIKE:
			var target := strongest(origin, weapon.data.range_at_tier(weapon.tier))
			if target == null: target = first
			strikes.append({"target": target, "at": target.global_position, "remaining": conductor.strike_warning,
				"warning": conductor.strike_warning, "damage": damage, "critical": critical, "weapon": weapon,
				"chains": conductor.strike_chains if galv != null else 0, "chain_jumps": conductor.strike_chain_jumps})
		ConductorData.Form.FIELD:
			var radius := conductor.field_radius * (1.0 + conductor.field_charge_growth * clampf(galv.charge / GalvanistSkills.BASE_CAP, 0.0, 1.0) if galv != null else 1.0)
			pulse(player.global_position, radius, damage, weapon)
			if galv != null: galv.on_field_pulse(conductor)
		ConductorData.Form.ORB:
			var speed := conductor.orb_speed if galv != null else conductor.other_orb_speed
			orbs.append({"at": origin, "velocity": origin.direction_to(first.global_position) * speed, "life": conductor.orb_seconds,
				"zap": 0.0, "damage": damage, "weapon": weapon, "pull": Vector2.INF, "scale": 1.0 if galv != null else 0.8})
			while orbs.size() > MAX_ORBS: _pop_orb(orbs.pop_front())
	if galv != null: galv.on_conductor_attack(weapon, origin, first)
	queue_redraw()


## Iontophorese: hits everything around Denti with a share of its current health.
func pulse(at: Vector2, radius: float, damage: float, weapon: WeaponInstance) -> void:
	var conductor := weapon.data.conductor
	for enemy in player.nearby_enemies(at, radius):
		if enemy == null or enemy.health <= 0.0 or not enemy.is_targetable(): continue
		var share := enemy.health * conductor.field_share
		if enemy.data.is_boss: share = minf(share, enemy.max_health * conductor.field_boss_cap)
		_hit(enemy, weapon, damage, true, at.direction_to(enemy.global_position))
		if enemy.health > 0.0 and share > 0.0: enemy.take_damage(share, null, false, &"conductor_field")
	pulses.append({"at": at, "radius": radius, "life": PULSE_SECONDS})


## Galvanist dash: every orb rushes to `at` and bursts there.
func pull_orbs(at: Vector2) -> void:
	for orb in orbs: orb.pull = at


func _advance_orbs(delta: float) -> void:
	for index in range(orbs.size() - 1, -1, -1):
		var orb: Dictionary = orbs[index]
		var weapon: WeaponInstance = _live(orb.weapon)
		if weapon == null:
			orbs.remove_at(index)
			continue
		if orb.pull != Vector2.INF:
			orb.at = orb.at.move_toward(orb.pull, ORB_PULL_SPEED * delta)
			if orb.at.distance_squared_to(orb.pull) < 4.0:
				orbs.remove_at(index)
				_pop_orb(orb)
			continue
		orb.life -= delta
		orb.at += orb.velocity * delta
		orb.zap -= delta
		var conductor := weapon.data.conductor
		if orb.zap <= 0.0:
			orb.zap = conductor.orb_zap_interval
			var target := _nearest(orb.at, conductor.orb_zap_range * orb.scale, {})
			if target != null:
				_hit(target, weapon, orb.damage * conductor.orb_zap_share, false, orb.at.direction_to(target.global_position))
				bolts.append({"points": PackedVector2Array([orb.at, target.global_position]), "life": 0.1, "duration": 0.1, "width": 0.8})
		if orb.life <= 0.0:
			orbs.remove_at(index)
			_pop_orb(orb)


func _pop_orb(orb: Dictionary) -> void:
	var weapon: WeaponInstance = _live(orb.weapon)
	if weapon == null: return
	for enemy in player.nearby_enemies(orb.at, ORB_POP_RADIUS * orb.scale):
		if enemy != null and enemy.health > 0.0 and enemy.is_targetable():
			_hit(enemy, weapon, orb.damage, false, orb.at.direction_to(enemy.global_position))
	pulses.append({"at": orb.at, "radius": ORB_POP_RADIUS * orb.scale, "life": PULSE_SECONDS})


## Hits `first`, then jumps to the nearest enemy not hit yet. Returns the
## enemies hit in order. Damage falls off by `falloff` per jump.
func chain(origin: Vector2, first: Enemy, damage: float, jumps: int, weapon: WeaponInstance, jump_range: float = -1.0, falloff: float = -1.0, seconds: float = BOLT_SECONDS) -> Array[Enemy]:
	var hit_list: Array[Enemy] = []
	if first == null or not is_instance_valid(first): return hit_list
	var conductor := weapon.data.conductor if weapon != null else null
	var galv := galvanist()
	if jump_range < 0.0:
		jump_range = galv.jump_range(conductor) if galv != null and conductor != null else (conductor.jump_range if conductor != null else 150.0)
	if falloff < 0.0:
		falloff = galv.falloff(conductor) if galv != null and conductor != null else (conductor.falloff if conductor != null else 0.12)
	var visited := {}
	var points := PackedVector2Array([origin])
	var current := first
	var value := damage
	var returned := false
	while current != null:
		visited[current.get_instance_id()] = true
		points.append(current.global_position)
		var direction := points[points.size() - 2].direction_to(current.global_position)
		var dealt_value := value
		if hit_list.size() == 1 and galv != null: dealt_value *= galv.first_jump_factor()
		_hit(current, weapon, dealt_value, hit_list.is_empty(), direction)
		hit_list.append(current)
		if hit_list.size() > jumps: break
		value *= 1.0 - falloff
		var next := _nearest(current.global_position, jump_range, visited)
		if next == null and galv != null and galv.can_return() and not returned and hit_list.size() > 1 and is_instance_valid(hit_list[0]) and hit_list[0].health > 0.0:
			# Rückschlag: one jump back to the first target.
			returned = true
			next = hit_list[0]
			value *= 1.0 - falloff
		current = next
	if galv != null and hit_list.size() > 1: galv.on_chain_end(hit_list[hit_list.size() - 1], damage)
	bolts.append({"points": points, "life": seconds, "duration": seconds, "width": 1.0})
	queue_redraw()
	return hit_list


func _hit(enemy: Enemy, weapon: WeaponInstance, damage: float, primary: bool, direction: Vector2) -> float:
	if weapon == null or not is_instance_valid(enemy) or enemy.health <= 0.0: return 0.0
	var at := enemy.global_position
	var dealt := WeaponAttackShapes.hit(enemy, weapon.data, weapon.tier, damage, false, player.items, direction, weapon.affixes, 1.0 if primary else 0.5, true, weapon.instance_uid)
	var conductor := weapon.data.conductor
	if dealt > 0.0 and enemy.health <= 0.0 and conductor != null:
		# Goldelektrode: lightning kills create coins (not just pull them in).
		var chance := conductor.coin_chance if galvanist() != null else conductor.other_coin_chance
		if chance > 0.0 and randf() < chance: player.bonus_loot.emit(at, &"coin", 1)
	return dealt


## Sparks, orbs and strikes outlive a weapon that was sold or fused meanwhile.
func _live(weapon: Variant) -> WeaponInstance:
	return weapon as WeaponInstance if is_instance_valid(weapon) else null


func _nearest(at: Vector2, radius: float, excluded: Dictionary) -> Enemy:
	var best: Enemy
	var best_distance := INF
	for enemy in player.nearby_enemies(at, radius):
		if enemy == null or enemy.health <= 0.0 or not enemy.is_targetable(): continue
		if excluded.has(enemy.get_instance_id()): continue
		var distance := enemy.global_position.distance_squared_to(at)
		if distance < best_distance:
			best_distance = distance
			best = enemy
	return best


## The enemy with the most health in reach (Apex-Lokator).
func strongest(at: Vector2, radius: float) -> Enemy:
	var best: Enemy
	for enemy in player.nearby_enemies(at, radius):
		if enemy == null or enemy.health <= 0.0 or not enemy.is_targetable(): continue
		if best == null or enemy.health > best.health: best = enemy
	return best


## Sparks crawl over the floor in a zigzag and strike the first enemy they touch.
func spawn_sparks(origin: Vector2, direction: Vector2, count: int, damage: float, weapon: WeaponInstance, charge: float = 0.0, spread: float = SPARK_SPREAD, proc_id: StringName = &"") -> void:
	if direction.is_zero_approx(): direction = Vector2.RIGHT
	var galv := galvanist()
	var seconds := weapon.data.conductor.spark_seconds if weapon != null and weapon.data.conductor != null else 1.4
	if galv != null: seconds *= galv.spark_life_factor()
	for index in count:
		var heading := direction.rotated(randf_range(-spread, spread))
		sparks.append({"at": origin, "base": heading, "heading": heading, "turn": randf_range(SPARK_TURN_SECONDS.x, SPARK_TURN_SECONDS.y),
			"life": seconds, "damage": damage, "weapon": weapon, "charge": charge, "trail": [origin, origin], "hit": {}, "split": false, "proc": proc_id})
	while sparks.size() > MAX_SPARKS: sparks.pop_front()


## Sparks in all directions, e.g. the Galvanist's dash discharge.
func spark_ring(origin: Vector2, count: int, damage: float, weapon: WeaponInstance, proc_id: StringName = &"class_galvanist_discharge") -> void:
	for index in count:
		spawn_sparks(origin, Vector2.from_angle(TAU * index / maxi(count, 1)), 1, damage, weapon, 0.0, 0.25, proc_id)


func _process(delta: float) -> void:
	if player == null or not is_instance_valid(player): return
	if get_tree().paused: return
	for index in range(bolts.size() - 1, -1, -1):
		bolts[index].life -= delta
		if bolts[index].life <= 0.0: bolts.remove_at(index)
	_advance_sparks(delta)
	_advance_spots(delta)
	_advance_strikes(delta)
	_advance_orbs(delta)
	for index in range(pulses.size() - 1, -1, -1):
		pulses[index].life -= delta
		if pulses[index].life <= 0.0: pulses.remove_at(index)
	queue_redraw()
	floor_layer.queue_redraw()


func _advance_sparks(delta: float) -> void:
	var galv := galvanist()
	var pierce := galv != null and galv.sparks_pierce()
	var homing := galv != null and galv.sparks_home()
	var bounds := player.arena.inner_rect(DentiArena.PLAYER_MARGIN) if player.arena != null else Rect2(-1e6, -1e6, 2e6, 2e6)
	for index in range(sparks.size() - 1, -1, -1):
		var spark: Dictionary = sparks[index]
		spark.life -= delta
		if spark.life <= 0.0:
			if galv != null and galv.leaves_spots(): spots.append({"at": spark.at, "life": SPOT_SECONDS * galv.spot_factor(), "tick": 0.0, "damage": spark.damage * SPOT_SHARE})
			sparks.remove_at(index)
			continue
		spark.turn -= delta
		if spark.turn <= 0.0:
			spark.turn = randf_range(SPARK_TURN_SECONDS.x, SPARK_TURN_SECONDS.y)
			var base: Vector2 = spark.base
			if homing:
				var prey := _nearest(spark.at, SPARK_HOMING_RANGE, spark.hit)
				if prey != null: base = base.slerp(spark.at.direction_to(prey.global_position), 0.6).normalized()
			spark.heading = base.rotated(randf_range(-SPARK_WANDER, SPARK_WANDER))
		var next: Vector2 = spark.at + spark.heading * SPARK_SPEED * delta
		if not bounds.has_point(next):
			spark.base = -spark.base
			spark.heading = -spark.heading
			next = next.clamp(bounds.position, bounds.end)
		spark.trail = [spark.trail[1], spark.at]
		spark.at = next
		for enemy in player.nearby_enemies(spark.at, SPARK_HIT_RADIUS):
			if enemy == null or enemy.health <= 0.0 or not enemy.is_targetable() or spark.hit.has(enemy.get_instance_id()): continue
			spark.hit[enemy.get_instance_id()] = true
			_spark_hit(spark, enemy, galv, pierce)
			if not pierce:
				spark.life = 0.0
			break
		if spark.life <= 0.0 and index < sparks.size() and sparks[index] == spark:
			sparks.remove_at(index)


func _spark_hit(spark: Dictionary, enemy: Enemy, galv: GalvanistSkills, pierce: bool) -> void:
	var damage: float = spark.damage * (0.5 if pierce else 1.0)
	var weapon: WeaponInstance = _live(spark.weapon)
	var killed := false
	if spark.proc != &"" or weapon == null:
		enemy.take_damage(player.stats.scale_damage(damage), null, false, spark.proc if spark.proc != &"" else &"class_galvanist_spark")
	else:
		_hit(enemy, weapon, damage, false, spark.heading)
		# Strom springt immer: a Galvanist spark jumps on once.
		if galv != null and enemy.health > 0.0:
			var next := _nearest(enemy.global_position, galv.jump_range(weapon.data.conductor), {enemy.get_instance_id(): true})
			if next != null: chain(enemy.global_position, next, damage * 0.5, 0, weapon)
	killed = enemy.health <= 0.0
	if galv != null:
		galv.on_spark_hit(spark.charge, killed)
		if galv.sparks_split() and not spark.split:
			for side in [-1, 1]:
				sparks.append({"at": spark.at, "base": spark.heading.rotated(side * 0.8), "heading": spark.heading.rotated(side * 0.8),
					"turn": SPARK_TURN_SECONDS.x, "life": 0.6, "damage": damage * 0.5, "weapon": weapon, "charge": 0.0,
					"trail": [spark.at, spark.at], "hit": spark.hit.duplicate(), "split": true, "proc": spark.proc})
	while sparks.size() > MAX_SPARKS: sparks.pop_front()


func _advance_spots(delta: float) -> void:
	for index in range(spots.size() - 1, -1, -1):
		var spot: Dictionary = spots[index]
		spot.life -= delta
		spot.tick -= delta
		if spot.tick <= 0.0:
			spot.tick = SPOT_TICK / maxf(galvanist().spot_factor() if galvanist() != null else 1.0, 1.0)
			for enemy in player.nearby_enemies(spot.at, SPOT_RADIUS):
				if enemy != null and enemy.health > 0.0 and enemy.is_targetable():
					enemy.take_damage(player.stats.scale_damage(spot.damage), null, false, &"class_galvanist_spot")
		if spot.life <= 0.0: spots.remove_at(index)


func _advance_strikes(delta: float) -> void:
	for index in range(strikes.size() - 1, -1, -1):
		var strike: Dictionary = strikes[index]
		if is_instance_valid(strike.target) and strike.target.health > 0.0: strike.at = strike.target.global_position
		strike.remaining -= delta
		if strike.remaining > 0.0: continue
		strikes.remove_at(index)
		_land_strike(strike)


func _land_strike(strike: Dictionary) -> void:
	var weapon: WeaponInstance = _live(strike.weapon)
	if weapon == null: return
	var conductor := weapon.data.conductor
	var at: Vector2 = strike.at
	var struck := {}
	for enemy in player.nearby_enemies(at, conductor.strike_radius):
		if enemy == null or enemy.health <= 0.0 or not enemy.is_targetable(): continue
		var primary: bool = is_instance_valid(strike.target) and enemy == strike.target
		struck[enemy.get_instance_id()] = true
		_hit(enemy, weapon, strike.damage * (1.0 if primary else conductor.strike_splash), primary, Vector2.DOWN)
	bolts.append({"points": PackedVector2Array([at + Vector2(0, -STRIKE_HEIGHT), at]), "life": 0.24, "duration": 0.24, "width": 1.8})
	for chain_index in int(strike.chains):
		var next := _nearest(at, galvanist().jump_range(conductor) if galvanist() != null else conductor.jump_range, struck)
		if next == null: break
		for enemy in chain(at, next, strike.damage * 0.5, int(strike.chain_jumps) - 1, weapon): struck[enemy.get_instance_id()] = true
	queue_redraw()


func _draw() -> void:
	for bolt in bolts:
		var alpha: float = clampf(bolt.life / bolt.duration, 0.0, 1.0)
		var points := _jagged(bolt.points)
		draw_polyline(points, Color(SPARK_GLOW, 0.5 * alpha), 10.0 * bolt.width, true)
		draw_polyline(points, Color(GLOW, 0.6 * alpha), 5.0 * bolt.width, true)
		draw_polyline(points, Color(SPARK_CORE, alpha), 2.6 * bolt.width, true)
	for pulse in pulses:
		var fade: float = clampf(pulse.life / PULSE_SECONDS, 0.0, 1.0)
		draw_arc(pulse.at, pulse.radius * (1.1 - 0.3 * fade), 0.0, TAU, 40, Color(GLOW, 0.6 * fade), 4.0, true)
		draw_arc(pulse.at, pulse.radius * (1.0 - 0.3 * fade), 0.0, TAU, 40, Color(CORE, 0.7 * fade), 1.5, true)
	for orb in orbs:
		var r: float = ORB_RADIUS * orb.scale
		draw_circle(orb.at, r * 1.8, Color(GLOW, 0.3))
		draw_circle(orb.at, r, Color(CORE, 0.9))
		for spoke in 3:
			var tip: Vector2 = orb.at + Vector2.from_angle(randf() * TAU) * r * randf_range(1.4, 2.2)
			draw_line(orb.at, tip, Color(CORE, 0.8), 1.5, true)
	for strike in strikes:
		var progress: float = 1.0 - strike.remaining / maxf(strike.warning, 0.001)
		var radius: float = _live(strike.weapon).data.conductor.strike_radius if _live(strike.weapon) != null else 60.0
		draw_arc(strike.at, radius * lerpf(1.6, 1.0, progress), 0.0, TAU, 32, Color(WARNING, 0.35 + 0.5 * progress), 3.0, true)
		draw_circle(strike.at, 6.0 + 6.0 * progress, Color(CORE, 0.5 + 0.5 * progress))


func _draw_floor() -> void:
	for spot in spots:
		var alpha: float = clampf(spot.life / SPOT_SECONDS, 0.0, 1.0)
		floor_layer.draw_circle(spot.at, SPOT_RADIUS, Color(GLOW, 0.18 * alpha))
		floor_layer.draw_arc(spot.at, SPOT_RADIUS * randf_range(0.6, 0.95), 0.0, TAU, 12, Color(CORE, 0.45 * alpha), 1.5)
	for spark in sparks:
		_draw_spark(spark.at, spark.heading, clampf(spark.life / 0.25, 0.35, 1.0))


## One crackling floor spark: soft glow, a bright streak behind it and a few
## jagged twigs that flicker every frame, readable among many enemies.
func _draw_spark(at: Vector2, heading: Vector2, strength: float) -> void:
	floor_layer.draw_circle(at, 13.0, Color(SPARK_GLOW, 0.22 * strength))
	var tail := at - heading * SPARK_STREAK
	floor_layer.draw_line(tail, at, Color(SPARK_GLOW, 0.55 * strength), 6.0, true)
	floor_layer.draw_line(at.lerp(tail, 0.6), at, Color(SPARK_CORE, 0.9 * strength), 2.2, true)
	for twig in SPARK_TWIGS:
		var direction := Vector2.from_angle(randf() * TAU)
		var length := randf_range(SPARK_TWIG_LENGTH.x, SPARK_TWIG_LENGTH.y)
		var kink := at + direction * length * 0.5 + direction.orthogonal() * randf_range(-5.0, 5.0)
		var points := PackedVector2Array([at, kink, at + direction * length])
		floor_layer.draw_polyline(points, Color(SPARK_GLOW, 0.5 * strength), 3.5, true)
		floor_layer.draw_polyline(points, Color(SPARK_CORE, 0.95 * strength), 1.4, true)
	floor_layer.draw_circle(at, 4.5, Color(SPARK_CORE, strength))


## Crackling path: every segment gets fresh sideways offsets each frame.
func _jagged(points: PackedVector2Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	for index in points.size() - 1:
		var a := points[index]
		var b := points[index + 1]
		var steps := maxi(int(a.distance_to(b) / JAG_STEP), 1)
		var normal := (b - a).orthogonal().normalized()
		result.append(a)
		for step in range(1, steps):
			result.append(a.lerp(b, float(step) / steps) + normal * randf_range(-JAG_OFFSET, JAG_OFFSET))
	if not points.is_empty(): result.append(points[points.size() - 1])
	return result
