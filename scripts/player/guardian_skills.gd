class_name GuardianSkills
extends ClassSkillModule

## Hüter: "Von vorn kommt nichts durch". A shield that always points where
## Denti looks (the shown walk heading) intercepts directed hits (contact,
## charges, pulses, projectiles, boss volleys) from its front arc. Each
## intercepted hit adds a fixed amount of load per attack kind; load beyond
## the shield's strength breaks the guard until it is repaired. The dash is a
## short shield shove that releases the load as frontal damage and knockback.
## The danger is being surrounded, not the front. Floor hazards and status
## ticks carry no origin and are never intercepted.
## Hüter 2.0 (docs/SHIELD_WEAPONS.md): the Hüter carries only shield weapons.
## Every equipped shield guards its own section in front of Denti, with its
## own arc (WeaponData.guard_arc_degrees), durability, load and break. The
## first shield sits in the middle, further ones alternate right and left; the
## front never spans more than 180°, extra width overlaps a neighbour. A break
## opens a gap exactly there. Walking into an enemy rams it with the covering
## shields. The Vorhut branch grows every section. Skills: Spiegelschild (blocks strike back), Erdstoß
## (high-load shove hits all around), Ramme (walking into enemies pushes them
## into others). Design: docs/CLASS_GUARDIAN.md.

## Hit labels from Player.take_hit() that the shield can intercept when their
## origin lies inside the front arc. Everything else always reaches Denti.
const INTERCEPTABLE: Dictionary = {
	&"contact": true, &"charge": true, &"dash_impact": true, &"pulse": true,
	&"boss_pulse": true, &"projectile": true, &"boss_volley": true,
}
const RANGED_SOURCES: Dictionary = {&"projectile": true, &"boss_volley": true}
const CHARGE_SOURCES: Dictionary = {&"charge": true, &"dash_impact": true}

## Load per intercepted hit, by attack kind (before Härte). Fixed amounts make
## every block visible from the first wave on.
const LOAD_GAIN: Dictionary = {
	&"contact": 10.0, &"charge": 22.0, &"dash_impact": 22.0, &"pulse": 14.0,
	&"boss_pulse": 25.0, &"projectile": 7.0, &"boss_volley": 6.0,
}
const BOSS_LOAD_FACTOR := 1.5

## Breiter Schild widens every section by this share per rank.
const ARC_PER_RANK := 0.12
## Sections never reach further than this to each side of the facing.
const MAX_SPAN_HALF := PI * 0.5
## Fusion makes a shield sturdier, never wider.
const STRENGTH_PER_TIER := 0.3
## Dicker Schmelz adds to every section. Thresholds are shares of the total.
const STRENGTH_PER_RANK := 15.0
const MAX_STRENGTH := 2000.0 # snapshot bound only
## Ramme: a blocked bite while walking lets the covering shield strike at
## once if at least this share of its pause has passed.
const RAM_READY_SHARE := 0.5
## Mundspiegel: a reflected shot seeks an enemy within this angle of where it came from.
const REFLECT_CONE := 0.45
## Striking strains the striking shield with this share of a blocked bite's
## load (contact). Strikes alone stop short of a break (STRIKE_LOAD_CAP); the
## next bite or shot then breaks it. Striking also counts as activity, so the
## load only recovers in a quiet moment.
const STRIKE_LOAD_SHARE := 1.0 / 3.0
const STRIKE_LOAD_CAP := 0.9
## Watterolle: stored charge never exceeds this many of the shield's own hits.
const ABSORB_CAP := 4.0
const READY_SHARE := 0.5
const QUAKE_SHARE := 0.8
const QUAKE_EARLY_SHARE := 0.6
## Repair after a break: Schnelle Reparatur shortens it, Unaufhaltsam doubles it.
const BREAK_SECONDS := 3.5
const REPAIR_PER_RANK := 0.6
const MIN_BREAK_SECONDS := 1.5
const BREAK_SLOW_SECONDS := 1.0
const BREAK_SLOW := 0.7
## Load recovery after a quiet moment: Zähe Deckung speeds it up.
const DECAY_DELAY := 2.0
const DECAY_RATE := 10.0
const RECOVER_PER_RANK := 0.3
const CONTACT_BOUNCE := 34.0

const SHOVE_RANGE := 140.0
const SHOVE_HALF := 0.9
const SHOVE_WIDE_RANGE := 1.35
const SHOVE_WIDE_HALF := 1.25
const SHOVE_BASE := 10.0
## Extra shove damage at full strength (scales with the filled share).
const SHOVE_FULL := 63.0
const SHOVE_PER_RANK := 0.2
const SHOVE_PUSH := 40.0
const SHOVE_PUSH_FULL := 84.0
const STRAIN_SHOVE_FACTOR := 1.5

const QUAKE_RADIUS := 170.0
const QUAKE_FACTOR := 1.5
const AFTERSHOCK_DELAY := 0.5
const AFTERSHOCK_SHARE := 0.5
const QUAKE_HEAL_PER_ENEMY := 1.0
const QUAKE_HEAL_CAP := 8

const MIRROR_RANGE := 420.0
const MIRROR_BASE := 8.0
const MIRROR_SHARE := 1.0
const RETALIATE_BASE := 6.0
const RETALIATE_SHARE := 0.5
const SHARD_RADIUS := 64.0
const SHARD_SHARE := 0.5
const MIRROR_WALL_FACTOR := 2.0
const MIRROR_WALL_LOAD := 1.3

const PARRY_STUN := 1.0
const EXPOSE_SECONDS := 2.0
const EXPOSE_COOLDOWN := 6.0
const EXPOSE_BONUS := 20.0

const RAM_PUSH := 70.0
const RAM_IMPACT := 8.0
const RAM_IMPACT_RADIUS := 52.0
const RAM_LOAD_FACTOR := 0.5
const PLOUGH_FACTOR := 1.6
const PLOUGH_RADIUS_FACTOR := 1.5
const SPRINT_SECONDS := 2.0
const SPRINT_FACTOR := 1.1

const FLANK_FACTOR := 2.0 # hits that bypass the raised shield bite twice as hard
const BACK_FACTOR := 0.5 # Rückendeckung: the whole hit, flank penalty included
const BACK_COOLDOWN := 8.0

const IVORY := Color(1.0, 0.96, 0.84)
const STRAIN := Color(1.0, 0.45, 0.22)
const BROKEN := Color(0.55, 0.5, 0.48)
const GOLD := Color(1.0, 0.8, 0.3)
const SHIELD_RADIUS := 64.0
const GAUGE_RADIUS := 40.0

## A shield broke; `at` is the middle of its section, in world space.
signal guard_broken(at: Vector2)

var facing := Vector2.DOWN
## One section per equipped shield: {uid, tier, weapon, center, half,
## strength, load, broken, length}. Angles are relative to the facing.
var sections: Array[Dictionary] = []
## Section states read from a snapshot, applied in equip order on next sync.
var pending_sections: Array = []
## Seconds since the most recent break, for the short stagger after it.
var since_break := INF
## Total load of all sections; setting it spreads the value by strength.
var guard_load: float:
	get:
		_sync_sections()
		var total := 0.0
		for section in sections: total += float(section.load)
		return total
	set(value):
		var total := strength()
		for section in sections:
			section.load = clampf(value, 0.0, total) * float(section.strength) / maxf(total, 0.001)
## Seconds until the front is back; > 0 only while every section is broken.
var broken: float:
	get:
		_sync_sections()
		if sections.is_empty(): return 0.0
		var least := INF
		for section in sections: least = minf(least, float(section.broken))
		return least
	set(value):
		_sync_sections()
		for section in sections:
			section.broken = maxf(value, 0.0)
			section.length = maxf(float(section.length), float(section.broken))
## Length of the current whole-front break, for the repair ring.
var break_length: float:
	get:
		var longest := 0.0
		for section in sections: longest = maxf(longest, float(section.length))
		return longest if longest > 0.0 else BREAK_SECONDS
var quiet := 0.0
var clock := 0.0
var sprint := 0.0
var back_cooldown := 0.0
var expose_cooldown := 0.0
## Boss instance id -> remaining Blöße seconds.
var exposed: Dictionary = {}
## Enemy instance id -> [held position, remaining stun seconds].
var stunned: Dictionary = {}
## Pending Nachbeben waves: {at, time, amount}.
var aftershocks: Array[Dictionary] = []
## Intercepted hits this wave, for tests and the debug overlay.
var blocked_hits := 0
var breaks := 0

func class_id() -> StringName:
	return &"guardian"

func reset_wave() -> void:
	super.reset_wave()
	sections.clear()
	pending_sections.clear()
	since_break = INF
	quiet = 0.0
	sprint = 0.0
	back_cooldown = 0.0
	expose_cooldown = 0.0
	exposed.clear()
	stunned.clear()
	aftershocks.clear()
	blocked_hits = 0
	breaks = 0

# --- Shield values -----------------------------------------------------------

## Equipped shields in equip order.
func shields() -> Array[WeaponInstance]:
	var result: Array[WeaponInstance] = []
	if player == null or not is_instance_valid(player.loadout): return result
	for weapon in player.loadout.equipped():
		if weapon.data != null and weapon.data.guard_arc_degrees > 0.0: result.append(weapon)
	return result

## Section centres for the given half-arcs: the first in the middle, further
## ones alternately right and left, pulled inward to stay within 180°.
static func layout(halves: Array[float]) -> Array[float]:
	var centers: Array[float] = []
	var right := 0.0
	var left := 0.0
	for index in halves.size():
		var half := minf(halves[index], MAX_SPAN_HALF)
		if index == 0:
			centers.append(0.0)
			right = half
			left = -half
		elif index % 2 == 1:
			var center := minf(right + half, MAX_SPAN_HALF - half)
			centers.append(center)
			right = maxf(right, center + half)
		else:
			var center := maxf(left - half, -MAX_SPAN_HALF + half)
			centers.append(center)
			left = minf(left, center - half)
	return centers

## Matches the sections to the equipped shields; state follows each shield.
func _sync_sections() -> void:
	var equipped := shields()
	var same := equipped.size() == sections.size()
	for index in equipped.size():
		if not same: break
		same = String(sections[index].uid) == equipped[index].instance_uid and int(sections[index].tier) == equipped[index].tier
	if same and pending_sections.is_empty(): return
	var previous := {}
	for section in sections: previous[section.uid] = section
	var halves: Array[float] = []
	var widen := 1.0 + ARC_PER_RANK * power("guard_arc")
	for weapon in equipped: halves.append(deg_to_rad(weapon.data.guard_arc_degrees) * 0.5 * widen)
	var centers := layout(halves)
	var rebuilt: Array[Dictionary] = []
	for index in equipped.size():
		var weapon := equipped[index]
		var old: Dictionary = previous.get(weapon.instance_uid, {"load": 0.0, "broken": 0.0, "length": 0.0})
		var total := weapon.data.guard_strength * (1.0 + STRENGTH_PER_TIER * float(weapon.tier - 1)) + STRENGTH_PER_RANK * power("guard_thick")
		var saved: Dictionary = pending_sections[index] if index < pending_sections.size() and pending_sections[index] is Dictionary else {}
		var length := clampf(float(saved.get("length", old.length)), 0.0, BREAK_SECONDS * 2.0)
		weapon.guard_held = true
		weapon.guard_offset = centers[index]
		rebuilt.append({"uid": weapon.instance_uid, "tier": weapon.tier, "weapon": weapon,
			"center": centers[index], "half": minf(halves[index], MAX_SPAN_HALF), "strength": total,
			"load": clampf(float(saved.get("load", old.load)), 0.0, total),
			"broken": clampf(float(saved.get("broken", old.broken)), 0.0, length), "length": length})
	sections = rebuilt
	pending_sections.clear()

func strength() -> float:
	_sync_sections()
	var total := 0.0
	for section in sections: total += float(section.strength)
	return total

func break_seconds() -> float:
	var seconds := maxf(BREAK_SECONDS - REPAIR_PER_RANK * power("guard_repair"), MIN_BREAK_SECONDS)
	return seconds * (2.0 if power("guard_unstoppable") > 0.0 else 1.0)

func decay_rate() -> float:
	if power("guard_strain") > 0.0: return 0.0 # Zerreißprobe: only the shove empties it
	return DECAY_RATE * (1.0 + RECOVER_PER_RANK * power("guard_recover"))

func fill() -> float:
	var total := strength()
	return clampf(guard_load / total, 0.0, 1.0) if total > 0.0 else 0.0

func shove_ready() -> bool:
	return fill() >= READY_SHARE and broken <= 0.0

func quake_share() -> float:
	return QUAKE_EARLY_SHARE if power("quake_early") > 0.0 else QUAKE_SHARE

## Index of the intact section that takes a hit from `toward`: where sections
## overlap, the one with the most durability left. -1 when none covers it.
func section_for(toward: Vector2) -> int:
	_sync_sections()
	if toward.length_squared() < 1.0: return -1
	var angle := facing.angle_to(toward)
	var best := -1
	var best_left := -INF
	for index in sections.size():
		var section := sections[index]
		if float(section.broken) > 0.0: continue
		if absf(angle_difference(float(section.center), angle)) > float(section.half): continue
		var left := float(section.strength) - float(section.load)
		if left > best_left:
			best_left = left
			best = index
	return best

## Whether a hit from `origin` lies inside an intact section.
func covers(origin: Vector2) -> bool:
	if not origin.is_finite() or player == null: return false
	return section_for(origin - player.global_position) >= 0

## Whether a direction lies within any section, intact or broken.
func in_front(toward: Vector2) -> bool:
	var angle := facing.angle_to(toward)
	for section in sections:
		if absf(angle_difference(float(section.center), angle)) <= float(section.half): return true
	return false

func load_gain(source: StringName, boss: bool) -> float:
	var gain := float(LOAD_GAIN.get(source, 10.0)) * (BOSS_LOAD_FACTOR if boss else 1.0) * player.stats.armor_damage_factor()
	return gain * (MIRROR_WALL_LOAD if power("guard_mirror_wall") > 0.0 else 1.0)

# --- Blocking ------------------------------------------------------------------

func intercept_hit(amount: float, source: StringName, origin: Vector2, attacker: Node2D) -> bool:
	if not active() or not INTERCEPTABLE.has(source) or not origin.is_finite(): return false
	var index := section_for(origin - player.global_position)
	if index < 0: return false
	var section := sections[index]
	var enemy := attacker as Enemy
	if enemy != null and not is_instance_valid(enemy): enemy = null
	var normal_enemy := enemy != null and not enemy.data.is_boss
	var boss := enemy != null and enemy.data.is_boss or source.begins_with("boss")
	var gain := load_gain(source, boss)
	if player.dash.active: gain = 0.0 # mid-shove the front is untouchable
	elif power("skill_ram") > 0.0 and normal_enemy and source == &"contact" and player.is_moving:
		gain *= RAM_LOAD_FACTOR
		_ram(enemy)
	elif normal_enemy and source in [&"contact", &"charge"]:
		enemy.apply_push(player.global_position.direction_to(enemy.global_position) * CONTACT_BOUNCE)
	if enemy != null and source in [&"contact", &"charge"]: _shield_answer(section, enemy)
	_shield_keeps(section, amount, source, origin)
	if power("guard_parry") > 0.0 and enemy != null and CHARGE_SOURCES.has(source): _parry(enemy)
	if power("skill_mirror") > 0.0: _mirror(amount, source, enemy)
	blocked_hits += 1
	quiet = 0.0
	section.load = minf(float(section.load) + gain, float(section.strength))
	var share := float(section.load) / maxf(float(section.strength), 0.001)
	flash(player.global_position + facing.rotated(float(section.center)) * SHIELD_RADIUS, 18.0, IVORY.lerp(STRAIN, share))
	if float(section.load) >= float(section.strength): _break(section)
	support(&"class_guardian_blocks")
	return true

## Rückendeckung: the first hit from behind in a while loses half its damage.
## Sides and back are the price of the shield: while it stands, a hit from
## outside its arc deals double damage. Rückendeckung softens one back hit.
func incoming_factor(_source: StringName, origin: Vector2) -> float:
	if not active() or not origin.is_finite(): return 1.0
	_sync_sections()
	if sections.is_empty() or broken > 0.0: return 1.0
	var toward := origin - player.global_position
	if toward.length_squared() < 1.0 or covers(origin): return 1.0
	if power("guard_back") > 0.0 and back_cooldown <= 0.0 and absf(facing.angle_to(toward)) > PI * 0.5:
		back_cooldown = BACK_COOLDOWN
		flash(player.global_position - facing * SHIELD_RADIUS * 0.6, 22.0, GOLD)
		return BACK_FACTOR
	return FLANK_FACTOR

func _break(section: Dictionary) -> void:
	section.load = 0.0
	var weapon := section.weapon as WeaponInstance
	section.length = break_seconds() * (weapon.data.guard_repair_factor if is_instance_valid(weapon) else 1.0)
	section.broken = section.length
	since_break = 0.0
	breaks += 1
	var at := player.global_position + facing.rotated(float(section.center)) * SHIELD_RADIUS
	flash(at, SHIELD_RADIUS, STRAIN)
	if is_instance_valid(weapon): weapon.guard_broken_share = 1.0
	guard_broken.emit(at)

## The shield that blocked a bite answers it: Zahnsteinstachel's thorns hit
## back, and walking into the enemy rams it with an early shield strike.
func _shield_answer(section: Dictionary, enemy: Enemy) -> void:
	var weapon := section.weapon as WeaponInstance
	if not is_instance_valid(weapon) or not enemy.is_targetable(): return
	var direction := player.global_position.direction_to(enemy.global_position)
	if weapon.data.guard_bounce > 0.0 and not enemy.data.is_boss:
		enemy.apply_push(direction * CONTACT_BOUNCE * weapon.data.guard_bounce)
	if weapon.data.guard_thorns > 0.0:
		var damage := player.stats.scale_damage(weapon.data.raw_damage_with_stats(weapon.tier, player.stats)) * weapon.data.guard_thorns
		WeaponAttackShapes.hit(enemy, weapon.data, weapon.tier, damage, false, player.items, direction, weapon.affixes, 1.0, true, weapon.instance_uid)
	if player.is_moving and enemy.is_targetable() and weapon.attack_time <= 0.0 and weapon.cooldown <= weapon.attack_interval() * RAM_READY_SHARE:
		weapon.cooldown = 0.0
		weapon.engagement_pending = false
		weapon._bash_when_ready()

## A Hüter shield strike strains that shield's own section.
func strike_strain(weapon: WeaponInstance) -> void:
	if not active(): return
	_sync_sections()
	for section in sections:
		if section.weapon != weapon or float(section.broken) > 0.0: continue
		var cap := float(section.strength) * STRIKE_LOAD_CAP
		var gain := load_gain(&"contact", false) * STRIKE_LOAD_SHARE
		section.load = maxf(float(section.load), minf(float(section.load) + gain, cap))
		quiet = 0.0
		return

## What the blocking shield does with the blocked hit itself: Watterolle stores
## it for its next strike, Mundspiegel sends projectiles back at the shooter.
func _shield_keeps(section: Dictionary, amount: float, source: StringName, origin: Vector2) -> void:
	var weapon := section.weapon as WeaponInstance
	if not is_instance_valid(weapon): return
	var hit := player.stats.scale_damage(weapon.data.raw_damage_with_stats(weapon.tier, player.stats))
	if weapon.data.guard_absorb > 0.0:
		weapon.bash_charge = minf(weapon.bash_charge + amount * weapon.data.guard_absorb, hit * ABSORB_CAP)
	if weapon.data.guard_reflect > 0.0 and RANGED_SOURCES.has(source):
		var from := player.global_position
		var toward := from.direction_to(origin)
		var target: Enemy = null
		var best := INF
		for enemy in player.nearby_enemies(from, MIRROR_RANGE):
			if not enemy.is_targetable(): continue
			var offset := enemy.global_position - from
			if absf(toward.angle_to(offset)) > REFLECT_CONE: continue
			if offset.length_squared() < best:
				best = offset.length_squared()
				target = enemy
		if target == null: return
		WeaponAttackShapes.hit(target, weapon.data, weapon.tier, hit * weapon.data.guard_reflect, false, player.items, toward, weapon.affixes, 1.0, true, weapon.instance_uid)
		beam(from + facing.rotated(float(section.center)) * SHIELD_RADIUS, target.global_position, IVORY, 3.0)

## Parade: a blocked charge stuns a normal charger; a boss shows a Blöße.
func _parry(enemy: Enemy) -> void:
	if enemy.data.is_boss:
		if expose_cooldown > 0.0: return
		exposed[enemy.get_instance_id()] = EXPOSE_SECONDS
		expose_cooldown = EXPOSE_COOLDOWN
		flash(enemy.global_position, 60.0, GOLD)
		return
	if not enemy.is_targetable(): return
	stunned[enemy.get_instance_id()] = [enemy.global_position, PARRY_STUN]
	if enemy.special_phase == Enemy.SpecialPhase.ACTIVE: enemy._reset_special()
	flash(enemy.global_position, 30.0, GOLD)

func damage_bonus(enemy: Enemy, _weapon: WeaponData) -> float:
	if not active() or enemy == null: return 0.0
	return EXPOSE_BONUS if float(exposed.get(enemy.get_instance_id(), 0.0)) > 0.0 else 0.0

func mirror_factor() -> float:
	return MIRROR_WALL_FACTOR if power("guard_mirror_wall") > 0.0 else 1.0

## Spiegelschild: projectiles fly back at enemies in front; blocked melee
## attackers take retaliation damage.
func _mirror(amount: float, source: StringName, attacker: Enemy) -> void:
	if RANGED_SOURCES.has(source):
		var damage := (scaled(MIRROR_BASE) + amount * MIRROR_SHARE) * mirror_factor()
		var first := _front_enemy(MIRROR_RANGE, null, power("mirror_hunter") > 0.0)
		if first == null: return
		first.take_damage(damage, null, false, &"class_guardian")
		beam(player.global_position + facing * SHIELD_RADIUS, first.global_position, IVORY, 3.0)
		# Hochglanz: the reflection pierces on to the next enemy in front.
		if power("mirror_pierce") > 0.0:
			var second := _front_enemy(MIRROR_RANGE, first)
			if second != null:
				second.take_damage(damage, null, false, &"class_guardian")
				beam(first.global_position, second.global_position, IVORY, 2.5)
	elif attacker != null and attacker.is_targetable():
		var damage := (scaled(RETALIATE_BASE) + amount * RETALIATE_SHARE) * mirror_factor()
		attacker.take_damage(damage, null, false, &"class_guardian")
		# Splitterkante: enamel shards also hit the attacker's neighbours.
		if power("mirror_shards") > 0.0:
			for other in player.nearby_enemies(attacker.global_position, SHARD_RADIUS):
				if other == attacker or not other.is_targetable(): continue
				other.take_damage(damage * SHARD_SHARE, null, false, &"class_guardian")
			flash(attacker.global_position, SHARD_RADIUS, IVORY)

## Ramme: the attacker is shoved ahead; it and the enemies it hits take damage.
func _ram(attacker: Enemy) -> void:
	var plough := power("ram_plough") > 0.0
	attacker.apply_push(facing * RAM_PUSH * (PLOUGH_FACTOR if plough else 1.0))
	var radius := RAM_IMPACT_RADIUS * (PLOUGH_RADIUS_FACTOR if plough else 1.0)
	var impact := scaled(RAM_IMPACT)
	var struck := false
	for other in player.nearby_enemies(attacker.global_position, radius):
		if other == attacker or not other.is_targetable(): continue
		other.take_damage(impact, null, false, &"class_guardian")
		struck = true
	if struck and attacker.is_targetable(): attacker.take_damage(impact, null, false, &"class_guardian")
	if struck: flash(attacker.global_position, radius, IVORY)
	if power("ram_sprint") > 0.0: sprint = SPRINT_SECONDS

## Nearest enemy inside the shield arc; Kopfjäger prefers elites and bosses.
func _front_enemy(radius: float, excluded: Enemy = null, prefer_elites: bool = false) -> Enemy:
	var best: Enemy = null
	var best_score := INF
	for enemy in player.nearby_enemies(player.global_position, radius):
		if enemy == excluded or not enemy.is_targetable(): continue
		var toward := enemy.global_position - player.global_position
		if not in_front(toward): continue
		var score := toward.length_squared()
		if prefer_elites and (enemy.data.is_elite or enemy.data.is_boss): score -= radius * radius * 4.0
		if score < best_score:
			best_score = score
			best = enemy
	return best

# --- Shove -----------------------------------------------------------------------

## Schildstoß: the dash releases all load as frontal damage and knockback.
func on_dash_ended(_start: Vector2, end: Vector2) -> void:
	if not active(): return
	var direction := player.dash.direction if not player.dash.direction.is_zero_approx() else facing
	facing = direction.normalized()
	var share := fill()
	var quake := power("skill_quake") > 0.0 and share >= quake_share()
	var factor := (1.0 + SHOVE_PER_RANK * power("guard_shove")) * (QUAKE_FACTOR if quake else 1.0) * (STRAIN_SHOVE_FACTOR if power("guard_strain") > 0.0 else 1.0)
	var amount := scaled((SHOVE_BASE + SHOVE_FULL * share) * factor)
	var push := SHOVE_PUSH + SHOVE_PUSH_FULL * share
	var wide := power("shove_wide") > 0.0
	var radius := QUAKE_RADIUS if quake else SHOVE_RANGE * (SHOVE_WIDE_RANGE if wide else 1.0)
	var half := SHOVE_WIDE_HALF if wide else SHOVE_HALF
	var hit := _strike(end, radius, half if not quake else PI, amount, push)
	if quake:
		if power("quake_after") > 0.0: aftershocks.append({"at": end, "time": AFTERSHOCK_DELAY, "amount": amount * AFTERSHOCK_SHARE})
		if power("quake_heal") > 0.0 and hit > 0: player.stats.heal(QUAKE_HEAL_PER_ENEMY * mini(hit, QUAKE_HEAL_CAP))
	flash(end + (Vector2.ZERO if quake else facing * radius * 0.5), radius if quake else radius * 0.6, STRAIN if share > 0.0 else IVORY)
	for section in sections: section.load = 0.0
	support(&"class_guardian_shoves")

## Damage and push every enemy in a cone (half angle `half`, PI = all around).
func _strike(at: Vector2, radius: float, half: float, amount: float, push: float) -> int:
	var hit := 0
	for enemy in player.nearby_enemies(at, radius):
		if not enemy.is_targetable(): continue
		var toward := enemy.global_position - at
		if half < PI and not toward.is_zero_approx() and absf(facing.angle_to(toward)) > half: continue
		enemy.take_damage(amount, null, false, &"class_guardian")
		if not enemy.data.is_boss and push > 0.0:
			enemy.apply_push((toward.normalized() if not toward.is_zero_approx() else facing) * push)
		hit += 1
	return hit

func move_factor() -> float:
	if not active(): return 1.0
	var factor := BREAK_SLOW if since_break < BREAK_SLOW_SECONDS else 1.0
	return factor * (SPRINT_FACTOR if sprint > 0.0 else 1.0)

# --- Frame update ------------------------------------------------------------------

func advance(delta: float) -> void:
	clock += delta
	if active():
		_turn()
		sprint = maxf(sprint - delta, 0.0)
		back_cooldown = maxf(back_cooldown - delta, 0.0)
		expose_cooldown = maxf(expose_cooldown - delta, 0.0)
		_sync_sections()
		since_break += delta
		quiet += delta
		var total := strength()
		for section in sections:
			var held := section.weapon as WeaponInstance
			if float(section.broken) > 0.0:
				section.broken = maxf(float(section.broken) - delta, 0.0)
				if float(section.broken) <= 0.0:
					section.length = 0.0
					flash(player.global_position + facing.rotated(float(section.center)) * SHIELD_RADIUS, 22.0, IVORY)
			elif quiet >= DECAY_DELAY:
				section.load = maxf(float(section.load) - decay_rate() * delta * float(section.strength) / maxf(total, 0.001), 0.0)
			if is_instance_valid(held):
				held.guard_broken_share = float(section.broken) / maxf(float(section.length), 0.001) if float(section.broken) > 0.0 else 0.0
		_tick_timers(delta)
	super.advance(delta)

func _tick_timers(delta: float) -> void:
	for id in exposed.keys():
		exposed[id] = float(exposed[id]) - delta
		if float(exposed[id]) <= 0.0 or not is_instance_valid(instance_from_id(id)): exposed.erase(id)
	for id in stunned.keys():
		var enemy := instance_from_id(id) as Enemy
		var hold: Array = stunned[id]
		hold[1] = float(hold[1]) - delta
		if not is_instance_valid(enemy) or not enemy.is_targetable() or float(hold[1]) <= 0.0:
			stunned.erase(id)
			continue
		enemy.global_position = hold[0]
	for index in range(aftershocks.size() - 1, -1, -1):
		var shock := aftershocks[index]
		shock.time = float(shock.time) - delta
		if float(shock.time) > 0.0: continue
		_strike(shock.at, QUAKE_RADIUS, PI, float(shock.amount), SHOVE_PUSH)
		flash(shock.at, QUAKE_RADIUS, STRAIN)
		aftershocks.remove_at(index)

## The shield points exactly where Denti looks: the eight-way heading of the
## walk art, which only changes while walking and stays put when standing.
func _turn() -> void:
	facing = heading_vector(player.locomotion.facing)

static func heading_vector(heading: int) -> Vector2:
	return DentiLocomotion.heading_direction(heading)

# --- Drawing -------------------------------------------------------------------------

func _load_color() -> Color:
	var share := fill()
	return IVORY if share < READY_SHARE else GOLD.lerp(STRAIN, clampf((share - READY_SHARE) * 2.0, 0.0, 1.0))

func _draw() -> void:
	if active() and player != null:
		var centre := to_local(player.global_position)
		var glow := 0.5 + 0.5 * sin(clock * 9.0) if shove_ready() else 0.0
		for section in sections: _draw_section(centre, section, glow)
		if not sections.is_empty(): _draw_gauge(centre)
	draw_effects()

## One shield section: its own load colour and cracks; a broken one blinks
## as grey shards in its gap until it is repaired.
func _draw_section(centre: Vector2, section: Dictionary, glow: float) -> void:
	var angle := facing.angle() + float(section.center)
	var half := float(section.half)
	if float(section.broken) > 0.0:
		var blink := 0.6 + 0.25 * sin(clock * 12.0)
		var pieces := maxi(roundi(half * 4.0), 2)
		for index in pieces:
			var from := angle - half + 2.0 * half * (float(index) + 0.2) / float(pieces)
			draw_arc(centre, SHIELD_RADIUS, from, from + 2.0 * half * 0.5 / float(pieces), 6, Color(BROKEN, blink), 5.0, true)
		return
	var share := float(section.load) / maxf(float(section.strength), 0.001)
	var color := IVORY.lerp(STRAIN, clampf((share - 0.5) * 2.0, 0.0, 1.0)) if glow <= 0.0 else _load_color()
	var width := 5.0 + 4.0 * share
	# Soft shield face: shows the covered side even at zero load. A small gap
	# between neighbours keeps the sections readable as separate shields.
	var inset := minf(0.03, half * 0.2)
	draw_arc(centre, SHIELD_RADIUS - 6.0, angle - half + inset, angle + half - inset, 16, Color(color, 0.22 + 0.25 * glow), 14.0 + 6.0 * glow, true)
	if share < 0.85:
		draw_arc(centre, SHIELD_RADIUS, angle - half + inset, angle + half - inset, 16, Color(color, 0.9), width, true)
	else:
		var plates := maxi(roundi(half * 5.0), 2)
		for index in plates:
			var from := angle - half + 2.0 * half * float(index) / float(plates)
			draw_arc(centre, SHIELD_RADIUS, from + 0.04, from + 2.0 * half / float(plates) - 0.04, 6, Color(color, 0.9), width, true)

## Load gauge as a ring around Denti, like the Glutzahn heat ring. The notch
## marks the strong shove; a broken guard shows the ring refilling.
func _draw_gauge(centre: Vector2) -> void:
	draw_arc(centre, GAUGE_RADIUS, 0.0, TAU, 40, Color(0.15, 0.1, 0.12, 0.4), 5.0, true)
	var top := -PI * 0.5
	if broken > 0.0:
		var back := 1.0 - broken / maxf(break_length, 0.01)
		draw_arc(centre, GAUGE_RADIUS, top, top + TAU * back, 40, Color(BROKEN, 0.8), 5.0, true)
		return
	if guard_load > 0.0:
		draw_arc(centre, GAUGE_RADIUS, top, top + TAU * fill(), 40, _load_color(), 5.0, true)
	var notch := top + TAU * READY_SHARE
	draw_line(centre + Vector2.from_angle(notch) * (GAUGE_RADIUS - 5.0), centre + Vector2.from_angle(notch) * (GAUGE_RADIUS + 5.0), Color(GOLD, 0.9), 2.0, true)

# --- Snapshot ------------------------------------------------------------------------

func save_data() -> Dictionary:
	var saved_sections: Array[Dictionary] = []
	for section in sections:
		saved_sections.append({"load": float(section.load), "broken": float(section.broken), "length": float(section.length)})
	return {"facing": SnapshotValues.vector_data(facing), "sections": saved_sections, "quiet": quiet,
		"sprint": sprint, "back_cooldown": back_cooldown}

## Section states are matched to the shields in equip order on the next sync,
## because restored weapons receive new instance ids.
func restore(saved: Dictionary) -> void:
	reset_wave()
	var saved_facing := SnapshotValues.read_vector(saved.get("facing", [0.0, 1.0]))
	facing = saved_facing.normalized() if not saved_facing.is_zero_approx() else Vector2.DOWN
	var saved_sections: Variant = saved.get("sections", [])
	if saved_sections is Array:
		for entry: Variant in saved_sections:
			if not entry is Dictionary: continue
			var length := clampf(float(entry.get("length", 0.0)), 0.0, BREAK_SECONDS * 2.0)
			pending_sections.append({"load": clampf(float(entry.get("load", 0.0)), 0.0, MAX_STRENGTH),
				"broken": clampf(float(entry.get("broken", 0.0)), 0.0, length), "length": length})
	quiet = clampf(float(saved.get("quiet", 0.0)), 0.0, DECAY_DELAY)
	sprint = clampf(float(saved.get("sprint", 0.0)), 0.0, SPRINT_SECONDS)
	back_cooldown = clampf(float(saved.get("back_cooldown", 0.0)), 0.0, BACK_COOLDOWN)
