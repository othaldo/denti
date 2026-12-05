class_name ItemInventory
extends Node2D

signal feedback(message: String, at: Vector2, color: Color)
signal enchantment_support(kind: StringName, amount: float)

const CHAIN_RANGE := 190.0
## Damage types that carry current: chain items and Leitlack act on them.
const CURRENT_TYPES: Array[String] = ["Wasser", "Licht", "Elektro"]
const SPLASH_RADIUS := 82.0
const THORNS_RADIUS := 110.0
const BURST_RADIUS := 145.0
const PUDDLE_RADIUS := 72.0
const PUDDLE_DURATION := 2.0
const OVERHEAL_SHIELD_THRESHOLD := 20.0
const DODGE_HEAL_COOLDOWN := 1.5
const DODGE_GUARD_COOLDOWN := 8.0
const DODGE_GUARD_THRESHOLD := 3
const LUCK_CRIT_CAP := 0.15
const MIN_COOLDOWN_EXEMPT: Array[StringName] = [&"command", &"plant"]
const FREE_ROOT_DAMAGE := 6.0
const FREE_ROOT_TEMPO := 3.0
const STILL_DODGE := 0.15
const STILL_REGEN := 2.0
const MOVING_DODGE := -0.05
const LOW_HEALTH_FRACTION := 0.5
const KILL_STACK_EVERY := 25
const KILL_STACK_CAP := 15.0
## Zahnernte (Brotato Harvesting, gold only): paid at wave end, then the
## total grows by this share (rounded up) until the final regular wave.
const HARVEST_GROWTH := 0.05
## Rabattmarken: shop prices never drop below this share.
const MIN_PRICE_FACTOR := 0.5

@onready var player: Player = get_node("../Player")
@onready var relics: RelicInventory = get_node("../Relics")

var inventory_data := ItemInventoryData.new()
var effect_context := ItemEffectContext.new(inventory_data)
var owned: Dictionary:
	get: return inventory_data.owned
	set(value): inventory_data.owned = value
var powers: Dictionary:
	get: return inventory_data.powers
var cooldowns: Dictionary:
	get: return effect_context.cooldowns
	set(value): effect_context.cooldowns = value
var coin_fraction: float = 0.0
var xp_fraction: float = 0.0
var kill_coin_progress: int = 0
var kill_heal_progress: int = 0
var kill_burst_progress: int = 0
var burst_busy: bool = false
var flashes: Array[Dictionary] = []
var puddles: Array[Dictionary] = []
var overheal_bank: float = 0.0
var sugar_kills_progress: int = 0
var sugar_rush_time: float = 0.0
var sugar_crash_time: float = 0.0
var dodge_guard_progress: int = 0
var tally_kills: int = 0
var _synergies: SynergyItems
var first_hit_guarded: bool = false
## Optional meta-unlock filter `func(id: StringName) -> bool` for item offers.
var item_available: Callable
var cached_pickup_range: float = Loot.MAGNET_DISTANCE


func _ready() -> void:
	effect_context.player = player
	effect_context.relics = relics
	effect_context.feedback.connect(feedback.emit)
	effect_context.enchantment_support.connect(enchantment_support.emit)
	effect_context.line_requested.connect(_line)
	effect_context.ring_requested.connect(_ring)
	effect_context.puddle_requested.connect(create_puddle)


func _process(delta: float) -> void:
	effect_context.poison_build.advance(delta)
	for key in cooldowns.keys():
		cooldowns[key] = maxf(float(cooldowns[key]) - delta, 0.0)
		if str(key).begins_with("enchantment_leech:") and float(cooldowns[key]) <= 0:
			cooldowns.erase(key)
	if sugar_rush_time > 0.0:
		sugar_rush_time = maxf(sugar_rush_time - delta, 0.0)
		if sugar_rush_time <= 0.0:
			sugar_crash_time = 3.0
			_announce("Zuckertief!", player.global_position, Color(0.94, 0.48, 0.65))
	elif sugar_crash_time > 0.0:
		sugar_crash_time = maxf(sugar_crash_time - delta, 0.0)
	var had_puddles := not puddles.is_empty()
	for index in range(puddles.size() - 1, -1, -1):
		var puddle := puddles[index]
		puddle["life"] = float(puddle["life"]) - delta
		if float(puddle["life"]) <= 0.0:
			puddles.remove_at(index)
			continue
		puddle["tick"] = float(puddle["tick"]) - delta
		if float(puddle["tick"]) <= 0.0:
			puddle["tick"] = 0.5
			_puddle_tick(puddle["at"])
	var had_flashes := not flashes.is_empty()
	for index in range(flashes.size() - 1, -1, -1):
		flashes[index]["life"] = float(flashes[index]["life"]) - delta
		if float(flashes[index]["life"]) <= 0.0:
			flashes.remove_at(index)
	if had_flashes or had_puddles:
		queue_redraw()


func _draw() -> void:
	for puddle in puddles:
		var at: Vector2 = puddle["at"]
		var fade := clampf(float(puddle["life"]) / PUDDLE_DURATION, 0.0, 1.0)
		GroundEffects.draw(self, GroundEffects.Shape.POOL, at, PUDDLE_RADIUS, Color(1, 1, 1, fade))
	for flash in flashes:
		var alpha := clampf(float(flash["life"]) / 0.25, 0.0, 1.0)
		var color := Color(flash["color"] as Color, alpha)
		if flash["kind"] == &"line":
			AttackEffects.strip(self, AttackEffects.Shape.THREAD, flash["from"], flash["to"], 18.0, color, 0.25 - float(flash["life"]))
			AttackEffects.flash(self, flash["to"], 14.0 * alpha, color)
		else:
			GroundEffects.draw(self, GroundEffects.Shape.RIPPLE, flash["to"], float(flash["radius"]) * (1.0 - alpha * 0.35), color)


func count(id: StringName) -> int:
	return inventory_data.count(id)


func can_acquire(item: ShopOfferData) -> bool:
	return inventory_data.can_acquire(item)


## Shop and chest rolls: acquirable and useful for the current class or build.
func can_offer(item: ShopOfferData) -> bool:
	return can_acquire(item) and fits_build(item) and (not item_available.is_valid() or bool(item_available.call(item.id)))


func fits_build(item: ShopOfferData) -> bool:
	if item.class_ids.is_empty(): return true
	var profile := player.stats.class_data if player != null and player.stats != null else null
	if profile != null and item.class_ids.has(profile.id): return true
	return item.enabling_item_ids.any(func(id: StringName) -> bool: return count(id) > 0)


func family_count(family_id: StringName) -> int:
	return inventory_data.family_count(family_id)


func acquire(item: ShopOfferData) -> bool:
	if not can_acquire(item):
		return false
	var key := str(item.id)
	owned[key] = count(item.id) + 1
	for stat in item.stat_changes:
		player.stats.apply_upgrade(StringName(stat), float(item.stat_changes[stat]))
	_rebuild_powers()
	return true


func preferred_tags(loadout: WeaponLoadout) -> Array[StringName]:
	var result: Array[StringName] = []
	if is_instance_valid(loadout.stats): result.assign(loadout.stats.class_data.preferred_tags)
	# Only an owned item's primary tag counts. Secondary tags such as "area" sit on
	# a third of the catalog and would otherwise make every offer "build-aware".
	for template in ItemCatalog.ALL:
		if template.weapon_data == null and count(template.id) > 0 and not template.tags.is_empty():
			if not result.has(template.tags[0]):
				result.append(template.tags[0])
	for weapon in loadout.equipped():
		if weapon.data.damage_type == "Wasser" and not result.has(&"water"): result.append(&"water")
		var tag: StringName = &"ranged" if weapon.data.attack_mode in [&"projectile", &"beam", &"beam_line", &"cone", &"bolt"] else &"melee"
		if weapon.data.damage_type == "Elektro":
			for build_tag: StringName in [&"electric", &"chain"]:
				if not result.has(build_tag): result.append(build_tag)
		if weapon.data.guard_arc_degrees > 0.0 and not result.has(&"shield"): result.append(&"shield")
		if not result.has(tag):
			result.append(tag)
		if weapon.data.damage_type == "Schnitt" and not result.has(&"bleed"):
			result.append(&"bleed")
		for affix in weapon.affixes:
			for build_tag in WeaponAffixes.by_id(StringName(affix.id)).build_tags:
				if not result.has(build_tag):
					result.append(build_tag)
	if is_instance_valid(loadout.stats) and loadout.stats.crit_chance >= 0.15 and not result.has(&"crit"): result.append(&"crit")
	if (power(&"wave_shield") > 0 or power(&"overheal_shield") > 0 or is_instance_valid(loadout.stats) and loadout.stats.shield_charges > 0) and not result.has(&"shield"): result.append(&"shield")
	return result


func pickup_range() -> float:
	return cached_pickup_range * player.module_pickup_factor()


func coin_double_chance() -> float:
	var chance := power(&"coin_double")
	if chance <= 0.0:
		return 0.0
	return minf(chance + clampf(player.stats.luck, 0.0, 100.0) * 0.001, 0.50)


# Roll once when an enemy drops gold. Merged loot and saved loot retain this value.
# The extractor checks the enemy's base value, not a previously doubled pickup.
func coin_drop_value(base_coins: int) -> int:
	if base_coins <= 0:
		return 0
	var chance := coin_double_chance()
	var value := base_coins * (2 if chance > 0.0 and randf() < chance else 1)
	if base_coins >= 2:
		value += roundi(power(&"rich_coin_bonus"))
	return value


## Zahnfee-Pfand: Münzen pro eingesammelter Upgrade-Kapsel.
func capsule_coins() -> int:
	return roundi(power(&"capsule_coins"))


## Altgold-Ankauf: scrapping chests and capsules pays more.
func scrap_value(base_coins: int) -> int:
	return maxi(roundi(float(base_coins) * resale_factor()), 1)


func resale_factor() -> float:
	return 1.0 + maxf(power(&"resale_bonus"), 0.0)


## Rabattmarken: factor for newly rolled shop prices.
func shop_price_factor() -> float:
	return maxf(1.0 - power(&"shop_discount"), MIN_PRICE_FACTOR)


## Honorar paid at the end of the next wave (the stat, never negative).
func harvest() -> int:
	return maxi(roundi(player.stats.harvest), 0)


## Pays the Honorar once per wave and grows the stat for later waves.
func collect_harvest(wave_number: int) -> int:
	var amount := harvest()
	if wave_number < WaveController.MAX_WAVES:
		var growth := ceili(float(amount) * HARVEST_GROWTH) + roundi(power(&"harvest_growth"))
		if growth != 0: player.stats.apply_upgrade(&"harvest", float(growth))
	if amount > 0:
		_announce("Honorar +%d" % amount, player.global_position, Color(1.0, 0.83, 0.30))
	return amount


func projectile_return_factor() -> float:
	return power(&"projectile_return")


func attack_interval_factor() -> float:
	var temporary_bonus := 0.0
	if sugar_rush_time > 0.0:
		temporary_bonus = minf(power(&"sugar_rush"), 0.50) * 100.0
	elif sugar_crash_time > 0.0:
		temporary_bonus = -25.0
	temporary_bonus += free_roots() * FREE_ROOT_TEMPO * power(&"free_root")
	if player.stats.max_health > 0.0 and player.stats.health < player.stats.max_health * LOW_HEALTH_FRACTION:
		temporary_bonus += power(&"low_health_tempo")
	if player.molar_skills != null: temporary_bonus += player.molar_skills.attack_speed_bonus()
	temporary_bonus += player.module_attack_speed_bonus()
	return player.stats.attack_interval_with_bonus(temporary_bonus) / player.stats.attack_interval


## Behandlungsstuhl, Betäubungsspritze: regeneration that depends on the moment.
func situational_regen() -> float:
	var result := maxf(-player.stats.speed_bonus, 0.0) * power(&"slow_regen")
	if not player.is_moving: result += STILL_REGEN * power(&"still_guard")
	return result


func situational_dodge() -> float:
	return (MOVING_DODGE if player.is_moving else STILL_DODGE) * power(&"still_guard")


## Zahnfee-Glitzer: luck becomes weapon crit chance.
func bonus_crit() -> float:
	return minf(maxf(player.stats.luck, 0.0) * power(&"luck_crit"), LUCK_CRIT_CAP)


## Langsamer Bohrer: the shortest weapon cooldown, 0 when unrestricted.
func minimum_interval(weapon: WeaponData) -> float:
	return 0.0 if weapon.attack_mode in MIN_COOLDOWN_EXEMPT else power(&"min_cooldown")


func free_roots() -> int:
	if power(&"free_root") <= 0.0 or not is_instance_valid(player.loadout): return 0
	return maxi(player.stats.root_capacity - player.loadout.used_slots(), 0)


func tally_bonus() -> float:
	return minf(float(tally_kills / KILL_STACK_EVERY) * power(&"kill_stack"), KILL_STACK_CAP)


## Pflaster: damage factor for an incoming hit; the first real hit of a wave is softened.
func first_hit_factor() -> float:
	if first_hit_guarded or power(&"first_hit_guard") <= 0.0: return 1.0
	return power(&"first_hit_guard")


func consume_first_hit() -> void:
	if first_hit_guarded or power(&"first_hit_guard") <= 0.0: return
	first_hit_guarded = true
	_announce("Pflaster!", player.global_position, Color(1.0, 0.80, 0.62))


func on_wave_start() -> void:
	effect_context.poison_build.clear()
	tally_kills = 0
	first_hit_guarded = false
	puddles.clear()
	sugar_kills_progress = 0
	sugar_rush_time = 0.0
	sugar_crash_time = 0.0
	queue_redraw()
	var shield := roundi(power(&"wave_shield"))
	if shield > 0:
		var before := player.stats.shield_charges
		player.stats.grant_shield(shield, 5)
		var gained := player.stats.shield_charges - before
		if gained > 0:
			_announce("Schild +%d" % gained, player.global_position, Color(0.45, 0.85, 1.0))
			_ring(player.global_position, 42.0, Color(0.45, 0.85, 1.0))


func on_wave_end(coins: int) -> int:
	puddles.clear()
	queue_redraw()
	var stacks := count(&"interest_tooth")
	if stacks <= 0:
		return 0
	var interest := mini(floori(float(coins) * power(&"wave_interest")), 6 * stacks)
	if interest > 0:
		_announce("Zins +%d" % interest, player.global_position, Color(1.0, 0.83, 0.30))
	return interest


func on_pickup(kind: StringName, amount: int) -> int:
	if kind == &"coin":
		coin_fraction += float(amount) * power(&"coin_bonus")
		var bonus := floori(coin_fraction + 0.0001)
		coin_fraction -= float(bonus)
		if bonus > 0:
			_announce("+%d Münze" % bonus, player.global_position, Color(1.0, 0.83, 0.30))
		return bonus
	xp_fraction += float(amount) * power(&"xp_bonus")
	var extra_xp := floori(xp_fraction + 0.0001)
	xp_fraction -= float(extra_xp)
	var heal_amount := float(amount) * power(&"xp_heal")
	var healed := player.stats.heal(heal_amount) if heal_amount > 0.0 else 0.0
	if healed > 0.0 and ready_proc(&"xp_heal_feedback", 0.75):
		_announce("+%s" % DentiAttributes.number(healed), player.global_position, Color(0.50, 1.0, 0.70))
	return extra_xp


func on_kill(at: Vector2, is_boss: bool, is_elite: bool = false) -> int:
	var bonus_coins := 0
	if (is_boss or is_elite) and power(&"elite_coins") > 0.0:
		bonus_coins += roundi(power(&"elite_coins"))
		_announce("+%d Münzen" % roundi(power(&"elite_coins")), at, Color(1.0, 0.83, 0.30))
	if power(&"kill_stack") > 0.0 and not is_boss:
		tally_kills += 1
	if power(&"sugar_rush") > 0.0 and not is_boss and sugar_rush_time <= 0.0 and sugar_crash_time <= 0.0:
		sugar_kills_progress += 1
		if sugar_kills_progress >= 12:
			sugar_kills_progress = 0
			sugar_rush_time = 4.0
			_announce("Zuckerschock!", player.global_position, Color(1.0, 0.54, 0.71))
	if power(&"kill_coin") > 0.0 and not is_boss:
		kill_coin_progress += 1
		if kill_coin_progress >= 12:
			kill_coin_progress -= 12
			bonus_coins += roundi(power(&"kill_coin"))
			_announce("+%d Münze" % bonus_coins, at, Color(1.0, 0.83, 0.30))
	if power(&"kill_heal") > 0.0 and not is_boss:
		kill_heal_progress += 1
		if kill_heal_progress >= 8:
			kill_heal_progress -= 8
			var healed := player.stats.heal(power(&"kill_heal"))
			if healed > 0.0:
				_announce("+%s" % DentiAttributes.number(healed), player.global_position, Color(0.50, 1.0, 0.70))
	if power(&"kill_burst") > 0.0 and not is_boss:
		kill_burst_progress += 1
		if kill_burst_progress >= 10 and not burst_busy:
			kill_burst_progress -= 10
			burst_busy = true
			_area_damage(at, BURST_RADIUS, player.stats.scale_damage(power(&"kill_burst")), null, &"kill_burst")
			_ring(at, BURST_RADIUS, Color(1.0, 0.78, 0.34))
			_announce("Zahnblitz!", at, Color(1.0, 0.85, 0.40))
			burst_busy = false
	return bonus_coins


func modify_damage(enemy: Enemy, weapon: WeaponData, base: float) -> float:
	var bonus := base_weapon_damage_bonus()
	bonus += player.class_combat.damage_bonus(enemy, weapon)
	bonus += player.module_damage_bonus(enemy, weapon)
	bonus += relics.weapon_damage_bonus(enemy)
	if not is_instance_valid(_synergies): _synergies = get_node_or_null(^"../Synergies") as SynergyItems
	if _synergies != null: bonus += _synergies.weapon_damage_bonus()
	if enemy.data.is_boss:
		bonus += power(&"boss_bonus") * 100.0
	if enemy.data.is_boss or enemy.data.is_elite:
		bonus += power(&"elite_bonus") * 100.0
	bonus += free_roots() * FREE_ROOT_DAMAGE * power(&"free_root")
	bonus += same_type_bonus(weapon)
	bonus += tally_bonus()
	if enemy.has_bleeding():
		bonus += power(&"bleed_bonus") * 100.0
	if enemy.wet_time > 0.0 and weapon.damage_type in CURRENT_TYPES:
		bonus += power(&"conductive_wet") * 100.0
	if player.is_moving:
		bonus += power(&"moving_damage") * 100.0
	return player.stats.scale_damage(base, bonus)


## Komplettgebiss: each further equipped weapon of this damage type adds a bonus.
func same_type_bonus(weapon: WeaponData) -> float:
	if power(&"same_type") <= 0.0 or weapon == null or weapon.damage_type == "" or not is_instance_valid(player.loadout): return 0.0
	var matching := 0
	for equipped in player.loadout.equipped():
		if equipped.data.damage_type == weapon.damage_type: matching += 1
	return maxf(matching - 1, 0) * power(&"same_type")


func base_weapon_damage_bonus() -> float:
	return (relics.damage_factor() - 1.0) * 100.0 + armor_damage_bonus()


func armor_damage_bonus() -> float:
	return minf(maxf(player.stats.armor, 0.0) * power(&"armor_damage"), 0.60) * 100.0


func on_weapon_hit(enemy: Enemy, amount: float, weapon: WeaponData, critical: bool) -> void:
	player.loadout.evolution_hit(enemy, amount, weapon, critical)
	# Glanzprämie: the killing blow was a crit (bosses excluded).
	if critical and enemy.health <= 0.0 and not enemy.data.is_boss and power(&"crit_coin") > 0.0 and randf() < minf(power(&"crit_coin"), 1.0):
		player.bonus_loot.emit(enemy.global_position, &"coin", 1)
	# Copies scale damage, not proc frequency. Secondary damage has no weapon,
	# so it cannot recursively trigger these on-hit effects.
	if enemy.health > 0.0 and weapon.enamel_exposure > 0.0:
		enemy.apply_enamel_exposure(weapon.enamel_exposure, weapon.exposure_duration)
	if enemy.health > 0.0 and weapon.bleed_dps > 0.0:
		var extra_stacks := roundi(power(&"bleed_clock"))
		enemy.apply_bleed((weapon.bleed_dps + power(&"bleed")) * player.stats.damage_factor(), weapon.bleed_duration + power(&"bleed_clock"), 3 + extra_stacks)
	if enemy.health > 0.0 and weapon.wet_duration > 0.0:
		enemy.apply_wet(weapon.wet_duration + (0.5 if power(&"conductive_wet") > 0.0 else 0.0))
	if weapon.damage_type == "Wasser" and power(&"water_puddle") > 0.0:
		create_puddle(enemy.global_position)
	if power(&"chain") > 0.0 and weapon.damage_type in CURRENT_TYPES and float(cooldowns.get("chain", 0.0)) <= 0.0:
		var chain_range := CHAIN_RANGE + (85.0 if enemy.wet_time > 0.0 else 0.0)
		var next := _nearest_other(enemy.global_position, enemy, chain_range)
		if next != null and ready_proc(&"chain", 0.45):
			next.take_damage(amount * power(&"chain"), null, false, &"chain")
			_line(enemy.global_position, next.global_position, Color(0.40, 0.94, 1.0))
	if power(&"splash") > 0.0 and weapon.attack_mode == &"projectile" and ready_proc(&"splash", 0.65):
		_area_damage(enemy.global_position, SPLASH_RADIUS, amount * power(&"splash"), enemy, &"splash")
		_ring(enemy.global_position, SPLASH_RADIUS, Color(0.44, 0.96, 0.78))
	if critical and power(&"crit_burst") > 0.0 and ready_proc(&"crit_burst", 0.8):
		_area_damage(enemy.global_position, 72.0, amount * power(&"crit_burst"), enemy, &"crit_burst")
		_ring(enemy.global_position, 72.0, Color(1.0, 0.68, 0.97))
	if critical and power(&"crit_beam") > 0.0 and float(cooldowns.get("crit_beam", 0.0)) <= 0.0:
		var beam_target := _nearest_other(enemy.global_position, enemy, 240.0)
		if beam_target != null and ready_proc(&"crit_beam", 0.65):
			var beam_factor := power(&"crit_beam") * (1.5 if weapon.damage_type == "Licht" else 1.0)
			beam_target.take_damage(amount * beam_factor, null, false, &"crit_beam")
			_line(enemy.global_position, beam_target.global_position, Color(1.0, 0.88, 0.42))


func create_puddle(at: Vector2) -> void:
	if not ready_proc(&"water_puddle", 1.5):
		return
	puddles.append({"at": at, "life": PUDDLE_DURATION * (1.0 + power(&"placed_duration")), "tick": 0.0})
	if puddles.size() > 4:
		puddles.pop_front()
	queue_redraw()


func on_enemy_died(enemy: Enemy, _amount: float) -> void:
	effect_context.poison_build.on_enemy_died(effect_context, enemy)
	WeaponEnchantmentEffects.on_enemy_died(effect_context, enemy)
	if not enemy.has_bleeding() or power(&"bleed_spread") <= 0.0:
		return
	var nearby := _nearest_other(enemy.global_position, enemy, 110.0 + power(&"bleed_spread"))
	if nearby == null or not ready_proc(&"bleed_spread", 0.4):
		return
	if enemy.bleed_stacks > 0:
		nearby.apply_bleed(enemy.bleed_dps, 2.5 + power(&"bleed_clock"), 3 + roundi(power(&"bleed_clock")))
	var budget := enemy.affix_effects.budget(&"bleed")
	if budget > 0:
		var additions: Array[Dictionary] = [{"id": "bleed", "damage": budget * 0.3, "duration": 3.0 + power(&"bleed_clock")}]
		nearby.take_damage(0, null, false, &"", additions)
	_line(enemy.global_position, nearby.global_position, Color(0.86, 0.31, 0.51))


func on_player_hurt(_at: Vector2, amount: float) -> void:
	if amount <= 0.0 or power(&"thorns") <= 0.0 or not ready_proc(&"thorns", 0.9):
		return
	_area_damage(player.global_position, THORNS_RADIUS, player.stats.scale_damage(power(&"thorns")), null, &"thorns")
	_ring(player.global_position, THORNS_RADIUS, Color(0.82, 0.78, 1.0))
	_announce("Keramiksplitter!", player.global_position, Color(0.82, 0.78, 1.0))


func on_player_dodged() -> void:
	_announce("Zahnflutsch!", player.global_position, Color(0.50, 0.94, 1.0))
	var healing := minf(power(&"dodge_heal"), 4.0)
	if healing > 0.0 and ready_proc(&"dodge_heal", DODGE_HEAL_COOLDOWN):
		player.stats.heal(healing)
	# Further copies improve the stat, not shield rate or shared cooldown.
	if power(&"dodge_guard") > 0.0 and float(cooldowns.get("dodge_guard", 0.0)) <= 0.0:
		dodge_guard_progress += 1
		if dodge_guard_progress >= DODGE_GUARD_THRESHOLD:
			dodge_guard_progress = 0
			ready_proc(&"dodge_guard", DODGE_GUARD_COOLDOWN)
			player.stats.grant_shield(1, 5)
			_announce("Schild +1", player.global_position, Color(0.45, 0.85, 1.0))


func on_shield_blocked() -> void:
	_announce("BLOCK!", player.global_position, Color(0.45, 0.85, 1.0))
	_ring(player.global_position, 48.0, Color(0.45, 0.85, 1.0))
	if power(&"shield_shards") > 0.0 and ready_proc(&"shield_shards", 0.9):
		_area_damage(player.global_position, THORNS_RADIUS, player.stats.scale_damage(power(&"shield_shards")), null, &"shield_shards")
		_ring(player.global_position, THORNS_RADIUS, Color(0.94, 0.89, 0.76))


func on_healed(_amount: float, overheal: float) -> void:
	if power(&"overheal_shield") <= 0.0 or overheal <= 0.0:
		return
	overheal_bank += overheal * minf(power(&"overheal_shield"), 1.0)
	while overheal_bank >= OVERHEAL_SHIELD_THRESHOLD and player.stats.shield_charges < 5:
		overheal_bank -= OVERHEAL_SHIELD_THRESHOLD
		player.stats.grant_shield(1, 5)
		_announce("Schild +1", player.global_position, Color(0.45, 0.85, 1.0))
	overheal_bank = minf(overheal_bank, OVERHEAL_SHIELD_THRESHOLD)


func save_data() -> Dictionary:
	var puddle_data: Array[Dictionary] = []
	for puddle in puddles:
		var at: Vector2 = puddle["at"]
		puddle_data.append({"x": at.x, "y": at.y, "life": puddle["life"], "tick": puddle["tick"]})
	return {"owned": owned.duplicate(), "cooldowns": cooldowns.duplicate(), "coin_fraction": coin_fraction,
		"xp_fraction": xp_fraction, "kill_coin": kill_coin_progress, "kill_heal": kill_heal_progress,
		"kill_burst": kill_burst_progress, "puddles": puddle_data, "overheal_bank": overheal_bank,
		"sugar_kills": sugar_kills_progress, "sugar_rush": sugar_rush_time, "sugar_crash": sugar_crash_time,
		"dodge_guard": dodge_guard_progress, "tally_kills": tally_kills, "first_hit_guarded": first_hit_guarded}


func restore(saved: Dictionary) -> void:
	effect_context.poison_build.clear()
	owned.clear()
	for key in saved.get("owned", {}):
		var template := ItemCatalog.by_id(StringName(str(key)))
		if template != null and template.weapon_data == null:
			owned[str(key)] = clampi(int(saved["owned"][key]), 0, template.max_stacks if template.max_stacks > 0 else 99)
	cooldowns = saved.get("cooldowns", {}).duplicate()
	coin_fraction = clampf(float(saved.get("coin_fraction", 0.0)), 0.0, 1.0)
	xp_fraction = clampf(float(saved.get("xp_fraction", 0.0)), 0.0, 1.0)
	kill_coin_progress = clampi(int(saved.get("kill_coin", 0)), 0, 11)
	kill_heal_progress = clampi(int(saved.get("kill_heal", 0)), 0, 7)
	kill_burst_progress = clampi(int(saved.get("kill_burst", 0)), 0, 10)
	puddles.clear()
	for entry in saved.get("puddles", []):
		if entry is Dictionary and puddles.size() < 4:
			puddles.append({"at": Vector2(float(entry.get("x", 0.0)), float(entry.get("y", 0.0))),
				"life": clampf(float(entry.get("life", 0.0)), 0.0, PUDDLE_DURATION),
				"tick": clampf(float(entry.get("tick", 0.0)), 0.0, 0.5)})
	overheal_bank = clampf(float(saved.get("overheal_bank", 0.0)), 0.0, OVERHEAL_SHIELD_THRESHOLD)
	sugar_kills_progress = clampi(int(saved.get("sugar_kills", 0)), 0, 11)
	sugar_rush_time = clampf(float(saved.get("sugar_rush", 0.0)), 0.0, 4.0)
	sugar_crash_time = clampf(float(saved.get("sugar_crash", 0.0)), 0.0, 3.0)
	dodge_guard_progress = clampi(int(saved.get("dodge_guard", 0)), 0, DODGE_GUARD_THRESHOLD - 1)
	tally_kills = maxi(int(saved.get("tally_kills", 0)), 0)
	first_hit_guarded = bool(saved.get("first_hit_guarded", false))
	_rebuild_powers()
	queue_redraw()


func _rebuild_powers() -> void:
	inventory_data.rebuild_powers()
	effect_context.refresh_powers()
	cached_pickup_range = Loot.MAGNET_DISTANCE + power(&"magnet")
	if is_instance_valid(player) and is_instance_valid(player.stats): player.stats.extra_dash_charges = roundi(power(&"dash_charge"))
	if is_instance_valid(player) and is_instance_valid(player.loadout): player.loadout.refund_bonus = maxf(power(&"resale_bonus"), 0.0)


func power(effect_kind: StringName) -> float:
	return float(effect_context.combat_powers.get(effect_kind, 0.0))


func ready_proc(effect_kind: StringName, wait: float) -> bool:
	return effect_context.ready_proc(effect_kind, wait)


func _nearest_other(at: Vector2, excluded: Enemy, radius: float) -> Enemy:
	var result := EnemySpatialIndex.nearest(get_tree(), player.enemy_index, at, radius, false, excluded)
	# These item procs have always used a strict range boundary.
	return result if result != null and at.distance_squared_to(result.global_position) < radius * radius else null


func _area_damage(at: Vector2, radius: float, amount: float, excluded: Enemy, proc_id: StringName) -> void:
	for enemy in player.nearby_enemies(at, radius):
		if enemy != excluded and enemy.health > 0.0:
			enemy.take_damage(amount, null, false, proc_id)


func _puddle_tick(at: Vector2) -> void:
	for enemy in player.nearby_enemies(at, PUDDLE_RADIUS):
		if enemy.health > 0.0:
			enemy.apply_wet(1.1)
			enemy.take_damage(player.stats.scale_damage(power(&"water_puddle")), null, false, &"water_puddle")


func _announce(message: String, at: Vector2, color: Color) -> void:
	feedback.emit(message, at + Vector2(0.0, -35.0), color)


func _ring(at: Vector2, radius: float, color: Color) -> void:
	flashes.append({"kind": &"ring", "to": at, "radius": radius, "color": color, "life": 0.25})
	queue_redraw()


func _line(from: Vector2, to: Vector2, color: Color) -> void:
	flashes.append({"kind": &"line", "from": from, "to": to, "color": color, "life": 0.25})
	queue_redraw()
