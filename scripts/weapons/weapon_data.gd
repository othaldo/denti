class_name WeaponData
extends Resource

const MIN_ATTACK_COOLDOWN := 0.05
## Schmelz scaling counts maximum health above Denti's base, like other stat bonuses.
const BASE_MAX_HEALTH := 100.0
## Wachstum: one instance earns at most this many steps per Mk tier.
const GROWTH_STEPS_PER_TIER := 5
const WET_STATUS = preload("res://data/statuses/wet.tres")

@export var chest_upgrades: Dictionary = {}
@export var rolls: Dictionary = {}
@export var id: StringName
@export var class_roles: Array[StringName] = []
@export var required_class_id: StringName
@export var display_name: String
@export var role: String
@export_multiline var description: String
@export var hands: int = 1
@export var attack_mode: StringName = &"projectile"
@export var damage_type: String = "Schmelz"
@export var base_damage: float = 18.0
@export_enum("melee", "ranged") var damage_stat: String = "ranged"
@export_range(0.0, 3.0) var stat_scaling: float = 1.0
@export var interval: float = 0.8
@export var attack_range: float = 300.0
@export var projectile_speed: float = 520.0
@export var projectile_count: int = 1
@export var pierce: int = 0
@export var splash_radius: float = 0.0
@export var knockback: float = 0.0
@export var bleed_dps: float = 0.0
@export var bleed_duration: float = 0.0
@export var wet_duration: float = 0.0
@export var sprite: Texture2D
@export var element_skins: Dictionary = {}
var element_skin: StringName = &""
## Element enchantment that converts all of this weapon's damage (empty: none).
## Set by WeaponElementConversion; storage-only so copies keep it.
@export_storage var damage_element: StringName = &""
## The weapon's own Schadensart before a conversion; its form bonuses
## (Bohrung against bosses, Schnitt on fresh targets) stay with the weapon.
@export_storage var form_damage_type: String = ""
## True when the enchantment matches the weapon's own element: it keeps its sprite and art.
@export_storage var element_native: bool = false
@export var grip_anchor: Vector2 = Vector2(0.25, 0.85)
@export var projectile_color: Color = Color(0.75, 0.96, 1.0)
@export var visual_angle_degrees: float = 45.0
@export var price: int = 8
@export var damage_tiers: PackedFloat32Array
## Highest enchantment rank per effect on this weapon (WeaponUpgrades.LEVEL_LIMIT at most).
@export var enchantment_max_level: int = 10
@export var range_tiers: PackedFloat32Array
@export var projectile_count_tiers: PackedInt32Array
@export var pierce_tiers: PackedInt32Array
@export var splash_tiers: PackedFloat32Array
@export var knockback_tiers: PackedFloat32Array
@export var boss_bonus_tiers: PackedFloat32Array
@export var attack_width: float = 18.0
@export var arc_degrees: float = 60.0
@export var contact_retarget: bool = false
@export_range(0, 3) var contact_extra_targets: int = 0
@export_range(0.0, 1.0) var contact_extra_damage: float = 0.5
@export var crit_bonus: float = 0.0
@export var crit_multiplier: float = 1.5
@export var crit_cycle: int = 0
@export var focus_step: float = 0.0
@export var focus_cap: float = 0.0
@export var trash_damage_factor: float = 1.0
@export var elite_damage_bonus: float = 0.0
@export var enamel_exposure: float = 0.0
@export var exposure_duration: float = 0.0
@export var projectile_shape: StringName = &"orb"

@export_group("Shield")
## Schmelz: +this many base damage per point of maximum health above the base.
@export_range(0.0, 1.0) var health_scaling: float = 0.0
## Shield bash: chance to stun normal enemies (elites shorter, bosses show a Blöße).
@export_range(0.0, 1.0) var stun_chance: float = 0.0
@export var stun_seconds: float = 0.0
## Hüter only: width of the section this shield guards in front of Denti.
@export_range(0.0, 180.0) var guard_arc_degrees: float = 0.0
## Hüter only: load this shield takes before it breaks (Stufe I).
@export var guard_strength: float = 0.0
## Hüter only: a blocked bite is answered with this share of the shield's hit.
@export_range(0.0, 2.0) var guard_thorns: float = 0.0
## Hüter only: a blocked projectile flies back for this share of the shield's hit.
@export_range(0.0, 3.0) var guard_reflect: float = 0.0
## Hüter only: this share of blocked damage charges the shield's next strike.
@export_range(0.0, 2.0) var guard_absorb: float = 0.0
## Hüter only: blocked biters bounce away this many times as far.
@export_range(0.0, 5.0) var guard_bounce: float = 0.0
## Hüter only: repair time after a break, relative to the usual.
@export_range(0.2, 3.0) var guard_repair_factor: float = 1.0
## Every class: health restored by a strike that hits at least one enemy.
@export var bash_heal: float = 0.0

@export_group("Conductor")
## Leiter (attack_mode bolt): how the weapon releases its lightning.
@export var conductor: ConductorData

@export_group("Growth")
## Wachstum: every `growth_kills` final blows by this weapon instance give
## Denti `growth_amount` of `growth_stat` for the rest of the run.
@export var growth_stat: StringName = &""
@export var growth_amount: float = 0.0
## Final blows per step, by Mk I-IV.
@export var growth_kills: PackedInt32Array = PackedInt32Array([30, 25, 20, 15])
## Goldzahn: chance that a final blow drops an extra coin.
@export_range(0.0, 1.0) var growth_coin_chance: float = 0.0

@export_group("Evolution")
@export var evolution_kind: StringName = &""
@export var evolution_damage_factor: float = 1.0
@export var evolution_radius: float = 110.0
@export var evolution_duration: float = 3.0
@export var evolution_interval: float = 0.8
@export var evolution_threshold: int = 4

@export_group("Held animation")
@export_enum("aimed", "upright", "staff") var held_style: String = "aimed"
@export_enum("shoot", "lob", "pull", "thrust", "slash", "spin", "drill", "polish", "spray", "beam", "floss_cut", "bash") var attack_animation: String = "shoot"
@export var tip_anchor: Vector2 = Vector2(0.85, 0.15)
@export var visual_size: float = 58.0
## Compensates painted canvas padding; shared by every element of this weapon.
@export_range(0.1, 2.0) var held_scale: float = 1.0
@export var held_sprite: Texture2D
@export var upright_at_rest: bool = false
## Spin from this radius and size the visible blade to cover the full reach.
## Zero preserves the ordinary target-dependent orbit used by other weapons.
@export_range(0.0, 32.0) var spin_grip_radius: float = 0.0
@export_range(0.08, 0.8) var animation_duration: float = 0.32
@export_range(0.0, 0.3) var working_head_radius: float = 0.0
@export var working_head_texture: Texture2D
@export var working_head_aspect: float = 0.65
@export var working_head_angle_degrees: float = -25.0
@export var head_turns_per_second: float = 5.0
@export var pull_texture: Texture2D
@export var fork_left_anchor: Vector2 = Vector2(0.23, 0.20)
@export var fork_right_anchor: Vector2 = Vector2(0.77, 0.20)
@export var pouch_anchor: Vector2 = Vector2(0.5, 0.38)
@export var pouch_width: float = 0.24
@export var floss_left_texture: Texture2D
@export var floss_right_texture: Texture2D
@export var floss_left_tip: Vector2
@export var floss_right_tip: Vector2
@export var floss_wave_amplitude: float = 12.0
@export var floss_strand_spacing: float = 20.0


func held_texture() -> Texture2D:
	return held_sprite if held_sprite != null else sprite


func roots_text() -> String:
	return "%d %s" % [hands, "Wurzel" if hands == 1 else "Wurzeln"]


func damage_at_tier(tier: int) -> float:
	if damage_tiers.size() >= clampi(tier, 1, 4):
		return base_damage * damage_tiers[clampi(tier, 1, 4) - 1]
	return base_damage * pow(1.38, clampi(tier, 1, 4) - 1)


func interval_at_tier(tier: int) -> float:
	return interval * pow(0.94, clampi(tier, 1, 4) - 1)


func raw_damage_with_stats(tier: int, stats: PlayerStats) -> float:
	var flat := stats.melee_damage if damage_stat == "melee" else stats.ranged_damage
	return maxf(damage_at_tier(tier) + flat * stat_scaling + maxf(stats.max_health - BASE_MAX_HEALTH, 0.0) * health_scaling, 0.0)


func damage_with_stats(tier: int, stats: PlayerStats, additional_bonus: float = 0.0) -> float:
	if attack_mode == &"command": return 0.0
	return stats.scale_damage(raw_damage_with_stats(tier, stats), additional_bonus)


func scaling_family() -> String:
	return "Nahkampf" if damage_stat == "melee" else "Fernkampf"


func scaling_label() -> String:
	if attack_mode == &"command": return role
	return "%s · %.0f %%" % [scaling_family(), stat_scaling * 100.0]


func scaling_text() -> String:
	return "%s: %.0f %% %s" % [scaling_family(), stat_scaling * 100.0, DentiAttributes.name_for(DentiAttributes.Type.MELEE_DAMAGE if damage_stat == "melee" else DentiAttributes.Type.RANGED_DAMAGE)]


func scaling_description() -> String:
	if attack_mode == &"command": return "Verzauberungen wirken auf die Zähne. Reichweite gilt für den Befehl."
	var stat_name := DentiAttributes.name_for(DentiAttributes.Type.MELEE_DAMAGE if damage_stat == "melee" else DentiAttributes.Type.RANGED_DAMAGE)
	return "%s\n+1 %s ergibt +%s Basis-Schaden pro Treffer, vor Bisskraft." % [scaling_text(), stat_name, ("%.2f" % stat_scaling).replace(".", ",")]


func cooldown_at_tier(tier: int, player_interval: float, item_interval_factor: float) -> float:
	return maxf(interval_at_tier(tier) * player_interval / PlayerStats.BASE_ATTACK_INTERVAL * item_interval_factor, MIN_ATTACK_COOLDOWN)


func range_at_tier(tier: int) -> float:
	return range_tiers[clampi(tier, 1, 4) - 1] if range_tiers.size() >= clampi(tier, 1, 4) else attack_range


func projectile_count_at_tier(tier: int) -> int:
	return projectile_count_tiers[clampi(tier, 1, 4) - 1] if projectile_count_tiers.size() >= clampi(tier, 1, 4) else projectile_count


func pierce_at_tier(tier: int) -> int:
	return pierce_tiers[clampi(tier, 1, 4) - 1] if pierce_tiers.size() >= clampi(tier, 1, 4) else pierce


func splash_at_tier(tier: int) -> float:
	return splash_tiers[clampi(tier, 1, 4) - 1] if splash_tiers.size() >= clampi(tier, 1, 4) else splash_radius


func knockback_at_tier(tier: int) -> float:
	return knockback_tiers[clampi(tier, 1, 4) - 1] if knockback_tiers.size() >= clampi(tier, 1, 4) else knockback


func stats_text(tier: int) -> String:
	if attack_mode == &"command":
		return "%d Befehlsreichweite" % roundi(range_at_tier(tier))
	var result := "%d Basis-Schaden · %.2f s · %d Reichweite" % [roundi(damage_at_tier(tier)), interval_at_tier(tier), roundi(range_at_tier(tier))]
	if projectile_count_tiers.size() > 0:
		var count := projectile_count_at_tier(tier)
		result += " · %d %s" % [count, "Geschoss" if count == 1 else "Geschosse"]
	if pierce_tiers.size() > 0:
		result += " · %d Durchschlag" % pierce_at_tier(tier)
	if splash_radius > 0.0 or splash_tiers.size() > 0:
		result += " · %d Explosionsradius" % roundi(splash_at_tier(tier))
	if boss_bonus_tiers.size() > 0:
		result += " · +%d %% Boss" % roundi(boss_bonus_tiers[clampi(tier, 1, 4) - 1] * 100.0)
	return result


## Final blows per growth step at this tier; 0 without growth.
func growth_kills_at_tier(tier: int) -> int:
	if growth_stat == &"" or growth_kills.is_empty(): return 0
	return maxi(growth_kills[clampi(tier, 1, growth_kills.size()) - 1], 1)


## Highest number of growth steps one instance can earn at this tier.
func growth_cap(tier: int) -> int:
	return GROWTH_STEPS_PER_TIER * clampi(tier, 1, 4) if growth_stat != &"" else 0


## Schadensart of the weapon itself, ignoring an element conversion.
func form_type() -> String:
	return form_damage_type if not form_damage_type.is_empty() else damage_type


func damage_type_label() -> String:
	if attack_mode == &"command": return "Befehl"
	# Keep the legacy resource/save value; distinguish the label from max HP.
	return "Schmelzbruch" if damage_type == "Schmelz" else damage_type


## Schadensart, scaling and every effect line with its detail, " · "-joined;
## for tooltips and compact summaries. Cards use effect_lines() directly.
func combat_text(viewer_class: StringName = &"") -> String:
	if attack_mode == &"command": return description
	var parts: PackedStringArray = ["Schadensart: %s" % damage_type_label(), scaling_text()]
	parts.append_array(EffectLines.full_texts(effect_lines(1, viewer_class)))
	return " · ".join(parts)


## What this weapon does beyond its base values (damage, pause, range, crit
## chance), one effect per line. Costs come last and are marked as such.
## `viewer_class` empty: class-specific quirks show both variants.
func effect_lines(tier: int = 1, viewer_class: StringName = &"") -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	if attack_mode == &"command":
		var own := description.trim_prefix(roots_text() + " · ")
		lines.append_array(EffectLines.from_description(own))
		return lines
	if attack_mode in [&"thrust", &"beam_line"]:
		lines.append(EffectLines.line("Trifft alle Gegner entlang der Linie"))
	if attack_mode == &"melee" and contact_extra_targets > 0:
		lines.append(EffectLines.line("+%d Ziel auf der Hiebspur mit %d %% Schaden" % [contact_extra_targets, roundi(contact_extra_damage * 100.0)]))
	if attack_mode in [&"cone", &"sweep"]:
		lines.append(EffectLines.line("Trifft alle Gegner im %d°-Bogen vor Denti" % roundi(arc_degrees)))
	if attack_mode == &"bash":
		lines.append(EffectLines.line("Schlägt nur in Laufrichtung"))
	if projectile_count_at_tier(tier) > 1:
		lines.append(EffectLines.line("%d Geschosse pro Angriff" % projectile_count_at_tier(tier)))
	if pierce_at_tier(tier) > 0:
		lines.append(EffectLines.line("Durchschlägt %d %s" % [pierce_at_tier(tier), "Gegner"]))
	if splash_at_tier(tier) > 0.0:
		lines.append(EffectLines.line("Explodiert beim Treffer (Radius %d)" % roundi(splash_at_tier(tier))))
	if conductor != null:
		lines.append_array(_conductor_lines(tier, viewer_class))
	if bleed_dps > 0.0:
		lines.append(EffectLines.line("Blutung: %s Schaden/s für %s s" % [EffectLines.num(bleed_dps), EffectLines.num(bleed_duration)]))
	if wet_duration > 0.0:
		lines.append(EffectLines.line("Macht %s s nass: %s" % [EffectLines.num(wet_duration), WET_STATUS.short_text()],
			EffectLines.NORMAL, "Eliten -%d %%, Bosse -%d %%; Anstürme unverändert" % [roundi(WET_STATUS.elite_slow * 100.0), roundi(WET_STATUS.boss_slow * 100.0)]))
	if enamel_exposure > 0.0:
		lines.append(EffectLines.line("Ziel nimmt %s s lang +%d %% Schmelzbruch-Schaden" % [EffectLines.num(exposure_duration), roundi(enamel_exposure * 100.0)], EffectLines.NORMAL, "nicht stapelbar"))
	if stun_chance > 0.0:
		lines.append(EffectLines.line("%d %% Chance auf %s s Betäubung" % [roundi(stun_chance * 100.0), EffectLines.num(stun_seconds)], EffectLines.NORMAL, "Eliten kürzer, Bosse zeigen eine Blöße"))
	if crit_cycle > 0:
		lines.append(EffectLines.line("Jeder %d. Angriff ist kritisch" % crit_cycle, EffectLines.NORMAL, "auch nach Zielwechsel"))
	if crit_bonus > 0.0:
		lines.append(EffectLines.line("+%d %% Krit-Chance" % roundi(crit_bonus * 100.0), EffectLines.NORMAL, "", &"crit"))
	if crit_multiplier > 1.5:
		lines.append(EffectLines.line("×%s Krit-Schaden" % EffectLines.num(crit_multiplier), EffectLines.NORMAL, "", &"crit"))
	if focus_cap > 0.0:
		lines.append(EffectLines.line("Bis +%d %% Schaden bei Treffern in Folge auf dasselbe Ziel" % roundi(focus_cap * 100.0)))
	if boss_bonus_tiers.size() > 0:
		lines.append(EffectLines.line("+%d %% Schaden gegen Bosse" % roundi(boss_bonus_tiers[clampi(tier, 1, 4) - 1] * 100.0)))
	if elite_damage_bonus > 0.0:
		lines.append(EffectLines.line("+%d %% Schaden gegen Eliten" % roundi(elite_damage_bonus * 100.0)))
	if health_scaling > 0.0:
		lines.append(EffectLines.line("+%s Schaden je Schmelz über %d" % [EffectLines.num(health_scaling), roundi(BASE_MAX_HEALTH)]))
	if bash_heal > 0.0:
		lines.append(EffectLines.line("Heilt %s je treffendem Schlag" % EffectLines.num(bash_heal)))
	if growth_stat != &"":
		var type := DentiAttributes.from_key(growth_stat)
		var gain := DentiAttributes.bonus_text(type as DentiAttributes.Type, growth_amount) if type >= 0 else str(growth_stat)
		var steps: Array[String] = []
		for value in growth_kills: steps.append(str(value))
		lines.append(EffectLines.line("Wachstum: %s je %d Todesstöße" % [gain, growth_kills_at_tier(tier)], EffectLines.NORMAL,
			"Mk I–IV: %s · bis %d Stufen je Mk" % ["/".join(steps), GROWTH_STEPS_PER_TIER]))
		if growth_coin_chance > 0.0:
			lines.append(EffectLines.line("%d %% Chance auf eine Extramünze je Todesstoß" % roundi(growth_coin_chance * 100.0)))
	if guard_arc_degrees > 0.0:
		var extras: PackedStringArray = []
		if guard_thorns > 0.0: extras.append("Dornen")
		if guard_reflect > 0.0: extras.append("wirft Geschosse zurück")
		if guard_absorb > 0.0: extras.append("speichert Geblocktes für den nächsten Schlag")
		if guard_bounce > 0.0: extras.append("schleudert Beißer weg")
		if guard_repair_factor < 1.0: extras.append("schnelle Reparatur")
		lines.append(EffectLines.line("Hüter: deckt %d° vor Denti, %d Haltbarkeit" % [roundi(guard_arc_degrees), roundi(guard_strength)]))
		if not extras.is_empty():
			lines.append(EffectLines.line("Hüter-Block: " + ", ".join(extras)))
	if trash_damage_factor < 1.0:
		lines.append(EffectLines.line("Nur %d %% Schaden gegen normale Gegner" % roundi(trash_damage_factor * 100.0), EffectLines.COST))
	if conductor != null and conductor.health_cost > 0.0:
		var cost := "-%s Leben pro Angriff" % EffectLines.num(conductor.health_cost)
		match viewer_class:
			&"": cost += " · Galvanist: nur im Stand"
			&"galvanist": cost += ", nur im Stand"
		lines.append(EffectLines.line(cost, EffectLines.COST))
	return lines


## A Leiter's lightning, for the viewing class (both variants if unknown).
func _conductor_lines(tier: int, viewer_class: StringName) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	var galvanist := viewer_class == &"galvanist"
	var both := viewer_class == &""
	var text := ""
	match conductor.form:
		ConductorData.Form.CHAIN:
			var other := _jump_text(conductor.other_jumps)
			var own := _jump_text(conductor.jumps_at_tier(tier))
			text = "Blitz springt auf " + (own if galvanist else other)
			if both: text += " · Galvanist: %d" % conductor.jumps_at_tier(tier)
			lines.append(EffectLines.line(text, EffectLines.NORMAL, "-%d %% Schaden je Sprung" % roundi(conductor.falloff * 100.0)))
		ConductorData.Form.SPARK:
			var count := conductor.sparks if galvanist else conductor.other_sparks
			text = "%d %s kriech%s am Boden zum Gegner (%d %% Schaden)" % [count, "Funke" if count == 1 else "Funken", "t" if count == 1 else "en", roundi(conductor.spark_share * 100.0)]
			if both: text += " · Galvanist: %d" % conductor.sparks
			lines.append(EffectLines.line(text))
		ConductorData.Form.ARC:
			lines.append(EffectLines.line("Lichtbogen auf kurze Distanz"))
			if galvanist or both:
				lines.append(EffectLines.line(("Galvanist: " if both else "") + "Bogen gabelt sich auf +%d Ziel und lässt bluten" % conductor.arc_forks))
		ConductorData.Form.STRIKE:
			lines.append(EffectLines.line("Schlägt nach kurzer Warnung im stärksten Gegner ein", EffectLines.NORMAL, "%d %% Schaden für Gegner im Umkreis" % roundi(conductor.strike_splash * 100.0)))
			if galvanist or both:
				lines.append(EffectLines.line(("Galvanist: " if both else "") + "+%d Kettenblitze mit je %d Sprüngen" % [conductor.strike_chains, conductor.strike_chain_jumps]))
		ConductorData.Form.FIELD:
			lines.append(EffectLines.line("Puls um Denti nimmt allen Gegnern im Umkreis %d %% ihres Lebens" % roundi(conductor.field_share * 100.0), EffectLines.NORMAL, "bei Bossen gedeckelt"))
			if galvanist or both:
				lines.append(EffectLines.line(("Galvanist: " if both else "") + "Puls wächst mit der Spannung, danach kurz %d %% weniger Schaden" % roundi((1.0 - ConductorData.FIELD_GUARD_FACTOR) * 100.0)))
		ConductorData.Form.ORB:
			lines.append(EffectLines.line("Langsame Kugel blitzt Gegner im Vorbeiziehen an (%d %% Schaden)" % roundi(conductor.orb_zap_share * 100.0)))
			if galvanist or both:
				lines.append(EffectLines.line(("Galvanist: " if both else "") + "schnellere Kugel, Dash zieht Kugeln mit und lässt sie platzen"))
	var coin := conductor.coin_chance if galvanist else conductor.other_coin_chance
	if coin > 0.0:
		text = "%d %% Münzchance je Blitz-Kill" % roundi(coin * 100.0)
		if both: text += " · Galvanist: %d %%" % roundi(conductor.coin_chance * 100.0)
		lines.append(EffectLines.line(text))
	return lines


static func _jump_text(jumps: int) -> String:
	return "%d %s" % [jumps, "weiteren Gegner" if jumps == 1 else "weitere Gegner"]


func estimated_dps(tier: int, stats: PlayerStats, item_interval_factor: float = 1.0, additional_bonus: float = 0.0) -> float:
	if attack_mode == &"command": return 0.0
	var chance := clampf(stats.crit_chance + crit_bonus, 0.0, 1.0)
	if crit_cycle > 0:
		chance = 1.0 / float(crit_cycle) + (1.0 - 1.0 / float(crit_cycle)) * chance
	var raw := raw_damage_with_stats(tier, stats)
	var normal_hit := maxf(stats.scale_damage(raw, additional_bonus) * trash_damage_factor, 1.0)
	var critical_hit := maxf(stats.scale_damage(raw * crit_multiplier, additional_bonus) * trash_damage_factor, 1.0)
	var hit := normal_hit * (1.0 - chance) + critical_hit * chance
	var cooldown := cooldown_at_tier(tier, stats.attack_interval, item_interval_factor)
	return hit * (1.0 + 0.55 * float(projectile_count_at_tier(tier) - 1)) / cooldown


func damage_against(enemy: Node2D, attack_damage: float, tier: int = 1) -> float:
	var enemy_data: EnemyData = enemy.get("data") as EnemyData
	var result := attack_damage
	if not enemy_data.is_boss and not enemy_data.is_elite:
		result *= trash_damage_factor
	if enemy_data.is_elite:
		result *= 1.0 + elite_damage_bonus
	if damage_type == "Schmelz" and float(enemy.get("exposure_time")) > 0.0:
		result *= 1.0 + float(enemy.get("enamel_exposure"))
	if form_type() == "Bohrung" and enemy_data.is_boss:
		var bonus := boss_bonus_tiers[clampi(tier, 1, 4) - 1] if boss_bonus_tiers.size() >= clampi(tier, 1, 4) else 0.25
		return result * (1.0 + bonus)
	if form_type() == "Schnitt" and float(enemy.get("health")) >= float(enemy.get("max_health")) * 0.95:
		return result * 1.15
	return result
