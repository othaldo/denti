class_name HerbSkills
extends ClassSkillModule

## Kräuterzahn: "Erst säen, dann ernten". The planting staff does not attack:
## in its attack rhythm it plants a herb where Denti stands. Herbs grow,
## fight and wilt after their lifetime, so the garden size follows the
## planting speed (lifetime / interval) up to a cap. Talents open roots for a
## second and third staff; every staff tends its own garden with its own cap,
## element, Mk tier and enchantments. Sage sprouts shoot with the damage,
## enchantments and crits of the staff that planted them. Skills add herbs to the
## planting rotation: Salbeistrauch (salvo bush), Kamillentotem (aura) and
## Nelkenknospe (numbing debuff). Enemies wear herbs down on contact, bosses
## trample them. Neutral herbs have a separate young pose. Elemental herbs
## grow into the painted form selected by the same staff as their shots.

enum Kind { SAGE, SHRUB, TOTEM, CLOVE }

const STAFF_ID := &"planting_staff"
const PLANTS_PATH := "res://assets/classes/herb_druid_plants.png"
const GROW_SECONDS := 0.6
## Garden size follows lifetime / planting interval; no gameplay cap.
const LIFETIME := 8.0
const LIFETIME_PER_TIER := 1.5
## Performance guard per staff, far above what planting speed normally reaches.
const SAFETY_CAP := 30
const MONOCULTURE_LIFE := 1.5
## Dichtes Beet: planting speed per rank.
const RATE_PER_RANK := 0.1
const SHOT_INTERVAL := 0.8
const SHRUB_INTERVAL := 1.6
const SHRUB_SHOTS := 3
const SHRUB_EVERY := 5
const SHRUB_WILD_EVERY := 4
const SHRUB_SHARE := 0.8
const SAGE_MUZZLE_HEIGHT := 44.0
const SHRUB_MUZZLE_HEIGHT := 51.0
const PLANT_HEALTH := 40.0
const PLANT_HEALTH_PER_TIER := 12.0
const PLANT_RADIUS := 16.0
const CONTACT_INTERVAL := 0.5
## Free herbs look for trampling enemies at this rate instead of every frame.
const CONTACT_PROBE := 0.1
const BOSS_TRAMPLE := 3.0
## New herbs land in a ring around Denti, preferring free spots.
const SPREAD_MIN := 18.0
const SPREAD_MAX := 62.0
const SPREAD_TRIES := 6
## Ernte: loot near a grown herb flies to Denti, so kills at range still pay.
const HARVEST_RADIUS := 90.0
const HARVEST_TICK := 0.25
const SOOTHE_RADIUS := 130.0
const SOOTHE_HEAL := 0.25
const SOOTHE_CAP := 4
const TOTEM_RADIUS := 110.0
const TOTEM_WREATH := 1.5
const TOTEM_HASTE := 20.0
const TOTEM_HEAL := 1.0
const HEAL_FEEDBACK_SECONDS := 0.7
const HEAL_PULSE_SECONDS := 0.55
const HEAL_COLOR := Color(0.64, 1.0, 0.72)
const TOTEM_SHOT_FACTOR := 0.75
const TOTEM_TEA := 8.0
const CEREMONY_SLOW := 0.8
const CLOVE_RADIUS := 95.0
const CLOVE_BONUS := 15.0
const CLOVE_OIL_BONUS := 25.0
const CLOVE_POISON := 4.0
const CLOVE_TICK := 0.5
const CLOVE_BURST := 20.0
const CLOVE_BURST_RANGED := 0.8
const SNARE_SECONDS := 0.8
const NUMB_SECONDS := 0.6
const MAX_SAVED := 48
const SAGE := Color(0.55, 0.78, 0.48)
const CHAMOMILE := Color(1.0, 0.93, 0.55)
const CLOVE := Color(0.62, 0.32, 0.22)
const STEM := Color(0.27, 0.45, 0.22)
## Drawn herb size relative to the base shapes; readable next to Denti.
const DRAW_SCALE := 1.7

var plants: Array[Dictionary] = []
var plantings := 0
var sage_plantings := 0
var clove_tick := 0.0
var tea_cooldown := 0.0
var heal_pending := 0.0
var heal_feedback_left := 0.0
var heal_pulse_left := 0.0
var heal_origin := Vector2.INF
## Enemy instance id -> seconds of clove numbing left (refreshed every tick).
var numbed: Dictionary = {}
## Enemy instance id -> [position, seconds] while a Würgeranke holds it.
var snared: Dictionary = {}
var snared_once: Dictionary = {}
var pierce_data: WeaponData
var pierce_source: WeaponData
var plant_art: Texture2D
## Staff uid -> remaining planting animation (HerbPlanting.CAST_SECONDS).
var casts: Dictionary = {}
var harvest_tick := 0.0
# Garden drawing (see _prepare_garden).
const BED_MARGIN := 1.0
const BED_REFRESH := 0.5
var bed_generation := 0
var bed_count := 0
var bed_age := 0.0
var bed_key: Array = []
var bed_auras := CanvasShapeBatch.new()
var bed_sprites: Array[Array] = []
var live_auras := CanvasShapeBatch.new()
var live_soil := CanvasShapeBatch.new()
var live_sparks := CanvasShapeBatch.new()
var live_sprites: Array[Array] = []
var bed_auras_layer: Node2D
var ground_layer: Node2D
var bed_plants_layer: Node2D

func class_id() -> StringName:
	return &"herb_druid"

func _ready() -> void:
	super._ready()
	if ResourceLoader.exists(PLANTS_PATH): plant_art = load(PLANTS_PATH)

func reset_wave() -> void:
	super.reset_wave()
	plants.clear()
	plantings = 0
	sage_plantings = 0
	clove_tick = 0.0
	tea_cooldown = 0.0
	heal_pending = 0.0
	heal_feedback_left = 0.0
	heal_pulse_left = 0.0
	heal_origin = Vector2.INF
	numbed.clear()
	snared.clear()
	snared_once.clear()
	casts.clear()
	_prepare_garden(0.0)

static func for_player(denti: Player) -> HerbSkills:
	return denti.skill_module(&"herb_druid") as HerbSkills if denti != null else null

## First planting staff (tests, previews, dash sprouts).
func staff() -> WeaponInstance:
	var all := staffs()
	return all[0] if not all.is_empty() else null

func staffs() -> Array[WeaponInstance]:
	var result: Array[WeaponInstance] = []
	for weapon in player.loadout.equipped():
		if weapon.data.attack_mode == &"plant": result.append(weapon)
	return result

## Staff that planted a herb; a sold or fused staff hands its herbs to the first.
func staff_of(entry: Dictionary) -> WeaponInstance:
	for weapon in staffs():
		if weapon.instance_uid == str(entry.get("staff", "")): return weapon
	return staff()

## Staff uid -> staff for one frame; "" holds the staff that inherits orphans.
func _staffs_by_uid() -> Dictionary:
	var result := {}
	for weapon in staffs():
		if not result.has(""): result[""] = weapon
		result[weapon.instance_uid] = weapon
	return result

func _tier(weapon: WeaponInstance) -> int:
	return clampi(weapon.tier if weapon != null else 1, 1, WeaponLoadout.MAX_TIER)

# --- Garden size --------------------------------------------------------------

## Safety limit per staff; the garden normally stays far below it.
func capacity(_weapon: WeaponInstance = null) -> int:
	return SAFETY_CAP

## Herbs a staff keeps alive at its current planting speed.
func expected_garden(weapon: WeaponInstance = null) -> float:
	if weapon == null: weapon = staff()
	if weapon == null: return 0.0
	return lifetime(Kind.SAGE, weapon) / maxf(weapon.attack_interval(), 0.05)

## Dichtes Beet: staffs plant faster.
func weapon_interval_factor(weapon: WeaponInstance) -> float:
	if not active() or weapon.data.attack_mode != &"plant": return 1.0
	return 1.0 / (1.0 + RATE_PER_RANK * power("herb_rate"))

func garden_size(weapon: WeaponInstance) -> int:
	var uid := weapon.instance_uid if weapon != null else ""
	return plants.filter(func(entry: Dictionary) -> bool: return str(entry.get("staff", "")) == uid).size()

func lifetime(kind: int, weapon: WeaponInstance = null) -> float:
	if weapon == null: weapon = staff()
	var seconds := LIFETIME + LIFETIME_PER_TIER * float(_tier(weapon) - 1) + power("herb_life")
	if kind == Kind.SHRUB and power("shrub_roots") > 0.0: seconds *= 2.0
	if power("herb_monoculture") > 0.0: seconds *= MONOCULTURE_LIFE
	return seconds * (1.0 + items().power(&"placed_duration"))

func plant_health(weapon: WeaponInstance = null) -> float:
	if weapon == null: weapon = staff()
	return (PLANT_HEALTH + PLANT_HEALTH_PER_TIER * float(_tier(weapon) - 1)) * (1.0 + power("herb_hedge")) * (1.0 + 2.0 * items().power(&"summon_power"))

## Next herb in the planting rotation.
func next_kind() -> int:
	if power("herb_monoculture") > 0.0: return _sage_kind()
	var slot := plantings % 4
	if slot == 1 and power("skill_totem") > 0.0: return Kind.TOTEM
	if slot == 3 and power("skill_clove") > 0.0: return Kind.CLOVE
	return _sage_kind()

func _sage_kind() -> int:
	if power("skill_shrub") <= 0.0: return Kind.SAGE
	var every := SHRUB_WILD_EVERY if power("shrub_wild") > 0.0 else SHRUB_EVERY
	return Kind.SHRUB if (sage_plantings + 1) % every == 0 else Kind.SAGE

## Called by a planting staff in its attack rhythm.
func plant(at: Vector2 = Vector2.INF, source: WeaponInstance = null) -> void:
	if not active(): return
	var kind := next_kind()
	plantings += 1
	if kind in [Kind.SAGE, Kind.SHRUB]: sage_plantings += 1
	if source == null: source = staff()
	var ground := planting_spot() if at == Vector2.INF else at
	var tip := Vector2.INF
	if source != null:
		casts[source.instance_uid] = HerbPlanting.CAST_SECONDS
		tip = source.muzzle_position()
	_add_plant(kind, ground, source, tip)

## A spot in the ring around Denti, as far as possible from other herbs.
func planting_spot() -> Vector2:
	var centre := player.global_position
	var lower := Vector2.ONE * DentiArena.PLAYER_MARGIN
	var upper := player.arena.arena_size - lower
	var best := centre
	var best_gap := -1.0
	for attempt in SPREAD_TRIES:
		var offset := Vector2.from_angle(randf() * TAU) * randf_range(SPREAD_MIN, SPREAD_MAX)
		var spot := centre + offset
		# Reflect outward throws back into the arena without shortening the spread.
		if spot.x < lower.x or spot.x > upper.x: spot.x = centre.x - offset.x
		if spot.y < lower.y or spot.y > upper.y: spot.y = centre.y - offset.y
		var gap := INF
		for entry in plants: gap = minf(gap, spot.distance_squared_to(entry.at))
		if gap > best_gap:
			best_gap = gap
			best = spot
	return best

## Remaining planting animation of one staff, 0 when idle.
func cast_left(uid: String) -> float:
	return float(casts.get(uid, 0.0))

func _add_plant(kind: int, at: Vector2, source: WeaponInstance = null, tip: Vector2 = Vector2.INF) -> void:
	if source == null: source = staff()
	var uid := source.instance_uid if source != null else ""
	# A full garden replaces this staff's oldest herb, so it follows Denti.
	var cap := capacity(source)
	while garden_size(source) >= cap:
		for index in plants.size():
			if str(plants[index].get("staff", "")) == uid:
				plants.remove_at(index)
				break
	plants.append({"kind": kind, "at": at, "grow": GROW_SECONDS, "life": lifetime(kind, source), "health": plant_health(source),
		"shot": randf_range(0.0, SHOT_INTERVAL), "contact": randf_range(0.0, CONTACT_PROBE), "staff": uid, "tip": tip, "seed": randi() % 7})
	support(&"class_herb_plantings")

func grown(plant_entry: Dictionary) -> bool:
	return float(plant_entry.grow) <= 0.0

func has_grown_plant_near(at: Vector2, radius: float) -> bool:
	if not active(): return false
	var radius_squared := radius * radius
	for entry in plants:
		if grown(entry) and entry.life > 0.0 and entry.health > 0.0 and at.distance_squared_to(entry.at) <= radius_squared:
			return true
	return false

# --- Hooks ----------------------------------------------------------------------

## Ranken: a dash leaves a sage sprout at its start.
func on_dash_started() -> void:
	if active() and power("herb_tendril") > 0.0: _add_plant(Kind.SAGE, player.global_position)

func attack_speed_bonus() -> float:
	return TOTEM_HASTE * _ceremony() if active() and _in_aura(player.global_position) else 0.0

func move_factor() -> float:
	return CEREMONY_SLOW if active() and power("herb_ceremony") > 0.0 and _in_aura(player.global_position) else 1.0

## Nelkenknospe: numbed enemies take more weapon damage.
func damage_bonus(enemy: Enemy, _weapon: WeaponData) -> float:
	if not active() or not numbed.has(enemy.get_instance_id()): return 0.0
	return CLOVE_OIL_BONUS if power("clove_oil") > 0.0 else CLOVE_BONUS

func advance(delta: float) -> void:
	for uid in casts.keys():
		casts[uid] = float(casts[uid]) - delta
		if casts[uid] <= 0.0: casts.erase(uid)
	if active():
		tea_cooldown = maxf(tea_cooldown - delta, 0.0)
		harvest_tick -= delta
		if harvest_tick <= 0.0:
			harvest_tick = HARVEST_TICK
			_harvest()
		_tick_numbing(delta)
		_hold_snared(delta)
		var soothing := 0
		# Resolved once per frame: every herb needs its staff and the totem spots.
		var owners := _staffs_by_uid()
		var fallback: WeaponInstance = owners.get("", null)
		var totems := _totem_spots()
		var soothe := power("herb_soothe") > 0.0
		var denti := player.global_position
		# Hot loop over up to 90 herbs: timers count down inline and the
		# helpers run only when a timer is due.
		for index in range(plants.size() - 1, -1, -1):
			var entry := plants[index]
			var grow: float = maxf(float(entry.grow) - delta, 0.0)
			var life: float = float(entry.life) - delta
			entry.grow = grow
			entry.life = life
			if life <= 0.0 or entry.health <= 0.0:
				_wilt(entry, life <= 0.0)
				plants.remove_at(index)
				continue
			if grow > 0.0: continue
			var contact: float = maxf(float(entry.contact) - delta, 0.0)
			entry.contact = contact
			if contact <= 0.0: _contact(entry)
			var kind: int = entry.kind
			if kind == Kind.SAGE or kind == Kind.SHRUB:
				var weapon: WeaponInstance = owners.get(entry.get("staff", ""), fallback)
				if weapon != null:
					var shot: float = float(entry.shot) - delta
					entry.shot = shot
					if shot <= 0.0: _shoot(entry, weapon, totems)
			if soothe and entry.at.distance_squared_to(denti) <= SOOTHE_RADIUS * SOOTHE_RADIUS: soothing += 1
		var healed := 0.0
		if soothing > 0: healed = player.stats.heal(SOOTHE_HEAL * mini(soothing, SOOTHE_CAP) * delta)
		var totem := _aura_source(player.global_position)
		var healed_by_totem := 0.0
		if totem.is_finite():
			healed_by_totem = player.stats.heal(TOTEM_HEAL * _ceremony() * delta)
			if power("totem_tea") > 0.0 and tea_cooldown <= 0.0:
				tea_cooldown = TOTEM_TEA
				player.stats.grant_shield(1)
		_healing_feedback(healed + healed_by_totem, totem if healed_by_totem > 0.0 else Vector2.INF, delta)
	super.advance(delta)
	_prepare_garden(delta)


func _healing_feedback(amount: float, source: Vector2, delta: float) -> void:
	heal_pulse_left = maxf(heal_pulse_left - delta, 0.0)
	if amount > 0.0:
		heal_pending += amount
		if heal_feedback_left <= 0.0:
			heal_feedback_left = HEAL_FEEDBACK_SECONDS
			heal_pulse_left = HEAL_PULSE_SECONDS
			heal_origin = source
	if heal_feedback_left <= 0.0: return
	heal_feedback_left = maxf(heal_feedback_left - delta, 0.0)
	if heal_feedback_left == 0.0:
		if heal_pending >= 0.05:
			var label := "+%s" % DentiAttributes.number(heal_pending).replace(".", ",")
			items().effect_context.announce(label, player.global_position, HEAL_COLOR)
		heal_pending = 0.0

## Herbs hand their harvest to Denti: loot beside a grown herb flies over.
func _harvest() -> void:
	if plants.is_empty() or not player.combat_active(): return
	var index := player.get_parent().get_node_or_null("Loot") as LootSpatialIndex
	if index == null: return
	# One pass over the loot cells the garden covers instead of one query per
	# herb: dense gardens overlap heavily, so each drop is tested only once.
	var spots: Array[Vector2] = []
	var cells := {}
	for entry in plants:
		if not grown(entry): continue
		spots.append(entry.at)
		var first := index._cell(index.to_local(entry.at - Vector2.ONE * HARVEST_RADIUS))
		var last := index._cell(index.to_local(entry.at + Vector2.ONE * HARVEST_RADIUS))
		for y in range(first.y, last.y + 1):
			for x in range(first.x, last.x + 1): cells[Vector2i(x, y)] = true
	var radius_squared := HARVEST_RADIUS * HARVEST_RADIUS
	for cell in cells:
		for drop: Loot in index.cells.get(cell, []):
			if drop.wave_collecting or drop.kind == &"chest" or drop.is_queued_for_deletion(): continue
			var at := drop.global_position
			for spot in spots:
				if spot.distance_squared_to(at) <= radius_squared:
					drop.begin_wave_collection()
					break

# --- Plants in combat -----------------------------------------------------------

## A herb whose shot timer ran out fires (advance() counts the timer down).
func _shoot(entry: Dictionary, weapon: WeaponInstance, totems: Array[Vector2]) -> void:
	var reach := weapon.data.range_at_tier(weapon.tier)
	var shots := 1 if entry.kind == Kind.SAGE else SHRUB_SHOTS + roundi(power("shrub_seeds"))
	var targets := _focus_targets(entry.at, reach, shots)
	if targets.is_empty():
		entry.shot = 0.15
		return
	var in_aura := _aura_among(totems, entry.at).is_finite()
	entry.shot = (SHRUB_INTERVAL if entry.kind == Kind.SHRUB else SHOT_INTERVAL) * (TOTEM_SHOT_FACTOR if in_aura else 1.0)
	var data := _shot_data(weapon.data)
	var pool := player.get_parent().get_node_or_null("Projectiles") as PlayerProjectilePool
	if pool == null: return
	var muzzle: Vector2 = entry.at - Vector2(0, SHRUB_MUZZLE_HEIGHT if entry.kind == Kind.SHRUB else SAGE_MUZZLE_HEIGHT)
	# The base hit is the same for every shot of a salvo; only crits roll per shot.
	var base := data.raw_damage_with_stats(weapon.tier, player.stats) + scaled(power("herb_damage"))
	if entry.kind == Kind.SHRUB: base *= SHRUB_SHARE
	base *= 1.0 + items().power(&"summon_power")
	for index in shots:
		var target: Enemy = targets[index % targets.size()]
		var damage := player.stats.roll_critical_damage(base, data.crit_bonus, data.crit_multiplier)
		var critical := player.stats.last_roll_critical
		var projectile := pool.acquire(data, weapon.tier)
		projectile.launch(muzzle, muzzle.direction_to(target.global_position), damage, data, player.items, critical, weapon.tier, weapon.affixes, 1.0, weapon.instance_uid)
	if power("herb_numb") > 0.0:
		for target in targets: _numb_slow(target, NUMB_SECONDS)

## Focus fire: every herb shoots at the enemies closest to Denti, so threats
## die instead of many enemies being scratched, and loot falls near Denti.
## Picks the few nearest directly instead of sorting every enemy in reach.
func _focus_targets(at: Vector2, reach: float, count: int) -> Array[Enemy]:
	var targets: Array[Enemy] = []
	var denti := player.global_position
	var index := player.enemy_index
	if not is_instance_valid(index):
		for enemy in player.nearby_enemies(at, reach):
			if enemy.is_targetable(): targets.append(enemy)
		targets.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.distance_squared_to(denti) < b.global_position.distance_squared_to(denti))
		if targets.size() > count: targets.resize(count)
		return targets
	var taken := {}
	for pick in count:
		var enemy := index.closest(at, reach, true, null, denti, taken)
		if enemy == null: break
		targets.append(enemy)
		taken[enemy.get_instance_id()] = true
	return targets

## Dornen: a copy of the staff data with one more pierce.
func _shot_data(source: WeaponData) -> WeaponData:
	if power("herb_pierce") <= 0.0: return source
	if pierce_source != source:
		pierce_source = source
		pierce_data = source.duplicate() as WeaponData
		pierce_data.pierce = source.pierce + 1
		var tiers := PackedInt32Array()
		for value in source.pierce_tiers: tiers.append(value + 1)
		pierce_data.pierce_tiers = tiers
	return pierce_data

## Enemies standing on a free herb wear it down (advance() counts the timer down).
func _contact(entry: Dictionary) -> void:
	var damage := 0.0
	for enemy in _enemies_near(entry.at, PLANT_RADIUS):
		if not enemy.is_targetable(): continue
		# Bosses trample herbs with heavy contact damage instead of instantly.
		damage = maxf(damage, enemy.contact_damage * (BOSS_TRAMPLE if enemy.data.is_boss else 1.0))
	if damage <= 0.0:
		entry.contact = CONTACT_PROBE
		return
	entry.contact = CONTACT_INTERVAL
	entry.health = maxf(float(entry.health) - damage, 0.0)

func _wilt(entry: Dictionary, natural: bool) -> void:
	var synergies := player.get_parent().get_node_or_null("Synergies") as SynergyItems
	if synergies != null: synergies.on_summon_lost(entry.at)
	if entry.kind == Kind.TOTEM and natural and power("totem_cutting") > 0.0:
		var source := staff_of(entry)
		plants.append({"kind": Kind.SAGE, "at": entry.at, "grow": GROW_SECONDS, "life": lifetime(Kind.SAGE, source), "health": plant_health(source),
			"shot": SHOT_INTERVAL, "contact": 0.0, "staff": str(entry.get("staff", ""))})
	if entry.kind == Kind.CLOVE and power("clove_burst") > 0.0:
		var amount := scaled(CLOVE_BURST + maxf(player.stats.ranged_damage, 0.0) * CLOVE_BURST_RANGED)
		for enemy in player.nearby_enemies(entry.at, CLOVE_RADIUS):
			if enemy.is_targetable(): enemy.take_damage(amount, null, false, &"class_herb")
		flash(entry.at, CLOVE_RADIUS, CLOVE)

# --- Auras ------------------------------------------------------------------------

func _ceremony() -> float:
	return 2.0 if power("herb_ceremony") > 0.0 else 1.0

func totem_radius() -> float:
	return TOTEM_RADIUS * (TOTEM_WREATH if power("totem_wreath") > 0.0 else 1.0)

func _in_aura(at: Vector2) -> bool:
	return _aura_source(at).is_finite()

func _aura_source(at: Vector2) -> Vector2:
	return _aura_among(_totem_spots(), at)

## Grown totems, collected once so a frame does not rescan the garden per herb.
func _totem_spots() -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for entry in plants:
		if entry.kind == Kind.TOTEM and grown(entry): spots.append(entry.at)
	return spots

func _aura_among(totems: Array[Vector2], at: Vector2) -> Vector2:
	var radius := totem_radius()
	for spot in totems:
		if spot.distance_squared_to(at) <= radius * radius: return spot
	return Vector2.INF

func _tick_numbing(delta: float) -> void:
	for id in numbed.keys():
		numbed[id] = float(numbed[id]) - delta
		if numbed[id] <= 0.0: numbed.erase(id)
	clove_tick -= delta
	if clove_tick > 0.0: return
	clove_tick = CLOVE_TICK
	var poison := power("herb_poison_garden") > 0.0
	var snare := power("clove_snare") > 0.0
	# Overlapping cloves reach the same enemies: numbing, slow and snare are
	# applied once per enemy and tick, poison still once per clove.
	var reached := {}
	for entry in plants:
		if entry.kind != Kind.CLOVE or not grown(entry): continue
		for enemy in _enemies_near(entry.at, CLOVE_RADIUS):
			if not enemy.is_targetable(): continue
			var id := enemy.get_instance_id()
			if poison:
				var additions: Array[Dictionary] = [{"id": "poison", "damage": scaled(CLOVE_POISON), "proc_id": "class_herb"}]
				enemy.take_damage(0, null, false, &"class_herb", additions)
			if reached.has(id): continue
			reached[id] = true
			numbed[id] = CLOVE_TICK + 0.1
			if not poison: _numb_slow(enemy, CLOVE_TICK + 0.1)
			if snare and not enemy.data.is_boss and not snared_once.has(id):
				snared_once[id] = true
				snared[id] = [enemy.global_position, SNARE_SECONDS]

## Enemies around a spot in any order; callers here do not depend on the
## spawn-order sorting that nearby_enemies() pays for on every query.
func _enemies_near(at: Vector2, radius: float) -> Array[Enemy]:
	if is_instance_valid(player.enemy_index): return player.enemy_index.in_circle(at, radius, true, false)
	return player.nearby_enemies(at, radius)

func _numb_slow(enemy: Enemy, seconds: float) -> void:
	if enemy.affix_effects.depot.nerve_lock > 0: return
	enemy.affix_effects.depot.nerve_time = maxf(enemy.affix_effects.depot.nerve_time, minf(seconds, PoisonDepotState.RULES.nerve_duration))
	enemy.queue_redraw()

func _hold_snared(delta: float) -> void:
	for id in snared.keys():
		var enemy := instance_from_id(id) as Enemy
		var hold: Array = snared[id]
		hold[1] = float(hold[1]) - delta
		if not is_instance_valid(enemy) or not enemy.is_targetable() or hold[1] <= 0.0:
			snared.erase(id)
			continue
		enemy.global_position = hold[0]

# --- Drawing ----------------------------------------------------------------------

## Drawn in layers so every layer batches: aura fills, aura outlines, soil
## of new herbs, herb sprites by texture, then seeds and sparkles on top.
## Settled herbs (grown, not fading soon) sit in "bed" layers that redraw only
## when that set changes; growing, fading and new herbs redraw every frame.
## Order: bed auras, live auras, soil, bed herbs, live herbs, sparks, effects.
func _draw() -> void:
	for sprite in live_sprites: _draw_plant(self, sprite[0], sprite[1], sprite[2], sprite[3], sprite[4])
	live_sparks.draw_discs(self)
	if heal_pulse_left > 0.0: _draw_heal_pulse()
	draw_effects()

## Canvas layer below the module that paints through a callable.
class GardenLayer extends Node2D:
	var paint: Callable
	func _init(painter: Callable) -> void:
		paint = painter
		show_behind_parent = true
	func _draw() -> void:
		paint.call(self)

func _garden_layers() -> void:
	if bed_auras_layer != null: return
	bed_auras_layer = GardenLayer.new(func(canvas: CanvasItem) -> void: bed_auras.draw(canvas))
	ground_layer = GardenLayer.new(func(canvas: CanvasItem) -> void:
		live_auras.draw(canvas)
		live_soil.draw(canvas))
	bed_plants_layer = GardenLayer.new(func(canvas: CanvasItem) -> void:
		for sprite in bed_sprites: _draw_plant(canvas, sprite[0], sprite[1], sprite[2], sprite[3], sprite[4]))
	for layer in [bed_auras_layer, ground_layer, bed_plants_layer]: add_child(layer)

## Herbs that can join the bed: grown and far enough from fading.
func _settled(entry: Dictionary) -> bool:
	return grown(entry) and float(entry.life) >= 1.0 + BED_MARGIN

## Rebuilds what the garden layers draw; called once per frame and after
## changes outside the frame (wave reset, restore). Same picture as drawing
## every herb every frame, but the bed only rebuilds when it must.
func _prepare_garden(delta: float) -> void:
	_garden_layers()
	live_auras.clear()
	live_soil.clear()
	live_sparks.clear()
	live_sprites.clear()
	var radius := totem_radius() if active() else 0.0
	var weapons := staffs() if active() else ([] as Array[WeaponInstance])
	var elements: Dictionary[String, StringName] = {}
	for weapon in weapons:
		elements[weapon.instance_uid] = WeaponElementVisuals.element(weapon.data, weapon.affixes)
	# Match staff_of(): a plant whose staff was sold follows the first one.
	var inherited_element: StringName = elements[weapons[0].instance_uid] if not weapons.is_empty() else &""
	var garden: Array[Dictionary] = plants if active() else ([] as Array[Dictionary])
	# The bed stays valid while all its herbs live, none fades and the look
	# (aura radius, staff elements) is unchanged. New settled herbs wait in the
	# live layer for at most BED_REFRESH seconds before the bed takes them in.
	var key := [radius, elements, inherited_element]
	bed_age += delta
	var present := 0
	var waiting := false
	var broken := false
	var live_neutral: Array[Array] = []
	for entry in garden:
		if entry.get("bed", -1) == bed_generation:
			present += 1
			if float(entry.life) < 1.0: broken = true
			continue
		if not waiting and _settled(entry): waiting = true
		_collect_herb(entry, elements.get(str(entry.get("staff", "")), inherited_element), radius, live_auras, live_soil, live_sparks, live_sprites, live_neutral)
	if broken or present != bed_count or key != bed_key or (waiting and bed_age >= BED_REFRESH):
		bed_generation += 1
		bed_count = 0
		bed_age = 0.0
		bed_key = key
		bed_auras.clear()
		bed_sprites.clear()
		var neutral: Array[Array] = []
		var unused := CanvasShapeBatch.new()
		for entry in garden:
			if not _settled(entry): continue
			entry.bed = bed_generation
			bed_count += 1
			_collect_herb(entry, elements.get(str(entry.get("staff", "")), inherited_element), radius, bed_auras, unused, unused, bed_sprites, neutral)
		bed_sprites.append_array(neutral)
		bed_auras_layer.queue_redraw()
		bed_plants_layer.queue_redraw()
		# Collect the live herbs again without the ones the bed just took in.
		live_auras.clear()
		live_soil.clear()
		live_sparks.clear()
		live_sprites.clear()
		live_neutral.clear()
		for entry in garden:
			if entry.get("bed", -1) == bed_generation: continue
			_collect_herb(entry, elements.get(str(entry.get("staff", "")), inherited_element), radius, live_auras, live_soil, live_sparks, live_sprites, live_neutral)
	live_sprites.append_array(live_neutral)
	ground_layer.queue_redraw()
	queue_redraw()

func _collect_herb(entry: Dictionary, element: StringName, radius: float, auras: CanvasShapeBatch, soil: CanvasShapeBatch,
		sparks: CanvasShapeBatch, elemental: Array[Array], neutral: Array[Array]) -> void:
	var at := to_local(entry.at)
	var growth := 1.0 - float(entry.grow) / GROW_SECONDS
	var fade := clampf(float(entry.life), 0.0, 1.0)
	if entry.kind == Kind.TOTEM and grown(entry):
		auras.disc(at, radius, Color(CHAMOMILE, 0.07 * fade))
		auras.ring_sprite(at, radius, Color(CHAMOMILE, 0.45 * fade), 2.0)
	elif entry.kind == Kind.CLOVE and grown(entry):
		auras.ring_sprite(at, CLOVE_RADIUS, Color(CLOVE.lightened(0.3), 0.45 * fade), 2.0)
	# Planting: the seed arcs from the staff head, then the soil bursts open.
	if not grown(entry):
		var glow := _element_color(element)
		var elapsed := GROW_SECONDS - float(entry.grow)
		var tip: Vector2 = entry.get("tip", Vector2.INF)
		if tip.is_finite(): HerbPlanting.draw_seed(sparks, to_local(tip), at + Vector2(0, -6), elapsed / HerbPlanting.SEED_SECONDS, glow)
		HerbPlanting.draw_sprout(soil, sparks, at, (elapsed - HerbPlanting.SEED_SECONDS * 0.5) / (GROW_SECONDS - HerbPlanting.SEED_SECONDS * 0.5), glow, int(entry.get("seed", 0)))
	# The sprout appears once the seed has landed.
	var in_flight: bool = Vector2(entry.get("tip", Vector2.INF)).is_finite() and GROW_SECONDS - float(entry.grow) < HerbPlanting.SEED_SECONDS * 0.8
	if in_flight: return
	var sprite := [at, int(entry.kind), growth, fade, element]
	if HerbElementArt.plant_region(element, int(entry.kind)).has_area(): elemental.append(sprite)
	else: neutral.append(sprite)

func _draw_heal_pulse() -> void:
	var age := 1.0 - heal_pulse_left / HEAL_PULSE_SECONDS
	var center := to_local(player.global_position)
	var source := to_local(heal_origin) + Vector2(0, -34) if heal_origin.is_finite() else center + Vector2(0, 16)
	var wave := sin(age * PI)
	var ring_radius := lerpf(19, 36, age)
	var ground := center + Vector2(0, 28)
	var shadow := CanvasShapeBatch.new()
	var glow := CanvasShapeBatch.new()
	shadow.ring(ground, Vector2(ring_radius, ring_radius * 0.45), 32, Color(0.2, 0.34, 0.25, wave * 0.6), 5.0)
	glow.ring(ground, Vector2(ring_radius, ring_radius * 0.45), 32, Color(HEAL_COLOR, wave * 0.92), 3.0)
	var petals := CanvasShapeBatch.new()
	for index in 5:
		var step := clampf(age * 1.4 - index * 0.09, 0.0, 1.0)
		var fade := sin(step * PI)
		var spread := Vector2.from_angle(index * TAU / 5.0) * 12.0
		var at := source.lerp(center + Vector2(0, -24), step) + (spread + Vector2.UP * 12.0) * fade
		# Petals as flat ellipses; the old per-petal rotation broke batching.
		petals.disc(at, Vector2(1.55, 0.85) * 3.7, Color(0.41, 0.29, 0.18, fade * 0.85))
		petals.disc(at, Vector2(1.55, 0.85) * 2.9, Color(CHAMOMILE, fade))
		petals.disc(at + Vector2(-1.1, -0.55), Vector2(1.55, 0.85) * 1.25, Color(1, 0.99, 0.92, fade))
	shadow.draw_lines(self)
	glow.draw_lines(self)
	petals.draw_discs(self)

## Element color of a staff's enchantment, transparent without one.
func element_color(weapon: WeaponInstance = null) -> Color:
	if weapon == null: weapon = staff()
	if weapon == null: return Color.TRANSPARENT
	return _element_color(WeaponElementVisuals.element(weapon.data, weapon.affixes))

func _element_color(element: StringName) -> Color:
	return WeaponSkins.STAFF_WATER_COLOR if element == &"wet" else WeaponElementVisuals.color(element, Color.TRANSPARENT)

func _draw_plant(canvas: CanvasItem, at: Vector2, kind: int, growth: float, fade: float, element: StringName) -> void:
	var painted_size := (44.0 if kind == Kind.SHRUB else 36.0) * DRAW_SCALE
	var elemental_cell := HerbElementArt.plant_region(element, kind)
	if elemental_cell.has_area():
		var size := Vector2.ONE * painted_size * lerpf(0.36, 1.0, growth)
		canvas.draw_texture_rect_region(HerbElementArt.PLANTS, Rect2(at - Vector2(size.x * 0.5, size.y * 0.85), size), elemental_cell, Color(1, 1, 1, fade))
		return
	if plant_art != null:
		var cell := Vector2(plant_art.get_size()) / Vector2(4, 2)
		var row := 0 if growth >= 1.0 else 1
		var size := Vector2.ONE * painted_size * lerpf(0.6, 1.0, growth)
		canvas.draw_texture_rect_region(plant_art, Rect2(at - Vector2(size.x * 0.5, size.y * 0.85), size), Rect2(Vector2(kind, row) * cell, cell), Color(1, 1, 1, fade))
		return
	# Procedural stand-in until the painted sheet exists.
	var growth_scale := lerpf(0.4, 1.0, growth) * DRAW_SCALE
	var color: Color = [SAGE, SAGE.darkened(0.15), CHAMOMILE, CLOVE][kind]
	canvas.draw_line(at, at + Vector2(0, -16) * growth_scale, Color(STEM, fade), 4.0, true)
	match kind:
		Kind.SAGE:
			canvas.draw_circle(at + Vector2(-5, -12) * growth_scale, 5.0 * growth_scale, Color(color, fade))
			canvas.draw_circle(at + Vector2(5, -14) * growth_scale, 5.0 * growth_scale, Color(color, fade))
			canvas.draw_circle(at + Vector2(0, -20) * growth_scale, 4.0 * growth_scale, Color(color.lightened(0.2), fade))
		Kind.SHRUB:
			canvas.draw_circle(at + Vector2(0, -16) * growth_scale, 13.0 * growth_scale, Color(color, fade))
			canvas.draw_circle(at + Vector2(-7, -22) * growth_scale, 6.0 * growth_scale, Color(color.lightened(0.2), fade))
			canvas.draw_circle(at + Vector2(7, -22) * growth_scale, 6.0 * growth_scale, Color(color.lightened(0.2), fade))
		Kind.TOTEM:
			canvas.draw_rect(Rect2(at + Vector2(-4, -22) * growth_scale, Vector2(8, 22) * growth_scale), Color(0.82, 0.68, 0.48, fade))
			for petal in 8:
				canvas.draw_circle(at + (Vector2(0, -26) + Vector2.RIGHT.rotated(TAU * petal / 8.0) * 6.0) * growth_scale, 3.5 * growth_scale, Color(1, 1, 1, fade))
			canvas.draw_circle(at + Vector2(0, -26) * growth_scale, 4.0 * growth_scale, Color(color, fade))
		Kind.CLOVE:
			canvas.draw_circle(at + Vector2(0, -20) * growth_scale, 7.0 * growth_scale, Color(color, fade))
			for point in 4:
				canvas.draw_circle(at + (Vector2(0, -20) + Vector2.UP.rotated(TAU * point / 4.0) * 7.0) * growth_scale, 3.0 * growth_scale, Color(color.darkened(0.2), fade))
	canvas.draw_arc(at + Vector2(0, -14) * growth_scale, 14.0 * growth_scale, 0.0, TAU, 20, Color(0.17, 0.12, 0.08, 0.5 * fade), 1.5, true)

# --- Save ---------------------------------------------------------------------------

func save_data() -> Dictionary:
	if not active(): return {}
	var saved: Array = []
	for entry in plants.slice(maxi(plants.size() - MAX_SAVED, 0)):
		saved.append({"kind": int(entry.kind), "at": SnapshotValues.vector_data(entry.at), "grow": float(entry.grow),
			"life": float(entry.life), "health": float(entry.health), "shot": float(entry.shot), "staff": str(entry.get("staff", ""))})
	return {"plants": saved, "plantings": plantings, "sage": sage_plantings, "tea": tea_cooldown}

func restore(saved: Dictionary) -> void:
	reset_wave()
	if not active(): return
	plantings = clampi(int(saved.get("plantings", 0)), 0, 100000)
	sage_plantings = clampi(int(saved.get("sage", 0)), 0, 100000)
	tea_cooldown = clampf(float(saved.get("tea", 0.0)), 0.0, TOTEM_TEA)
	var entries: Variant = saved.get("plants", [])
	if not entries is Array: return
	for entry in entries:
		if not entry is Dictionary or not SnapshotValues.is_vector(entry.get("at")): continue
		var kind := clampi(int(entry.get("kind", 0)), Kind.SAGE, Kind.CLOVE)
		var staff_owner: String = entry.get("staff", "") if entry.get("staff", "") is String else ""
		var source := staff_of({"staff": staff_owner})
		if source != null: staff_owner = source.instance_uid
		plants.append({"kind": kind, "at": SnapshotValues.read_vector(entry.at), "grow": clampf(float(entry.get("grow", 0)), 0.0, GROW_SECONDS),
			"life": clampf(float(entry.get("life", 0)), 0.0, lifetime(kind, source)), "health": clampf(float(entry.get("health", 1)), 0.0, plant_health(source)),
			"shot": clampf(float(entry.get("shot", 0)), 0.0, SHRUB_INTERVAL), "contact": 0.0, "staff": staff_owner})
		if plants.size() >= MAX_SAVED: break
	_prepare_garden(0.0)
