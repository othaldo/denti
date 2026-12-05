class_name ConductorData
extends Resource
## How a Leiter weapon releases its lightning (docs/CLASS_GALVANIST.md).
## Every class sees the basic form; the Galvanist adds the weapon's quirk.

enum Form { CHAIN, SPARK, ARC, STRIKE, FIELD, ORB }
## Galvanist: damage taken shortly after an Iontophorese pulse.
const FIELD_GUARD_FACTOR := 0.9
@export var form := Form.CHAIN

@export_group("Chain")
## Jumps after the first hit for the Galvanist, by Mk tier I-IV.
@export var jumps := PackedInt32Array([3, 4, 5, 6])
## Jumps after the first hit for every other class.
@export var other_jumps := 1
@export var jump_range := 150.0
## Share of damage lost on every jump.
@export_range(0.0, 0.9) var falloff := 0.12

@export_group("Sparks")
@export var sparks := 3
@export var other_sparks := 1
## Spark damage as a share of the attack's damage.
@export var spark_share := 0.55
@export var spark_seconds := 1.4
## Galvanist charge returned by one spark hit.
@export var spark_charge := 2.0

@export_group("Arc")
## Extra targets the Galvanist's arc forks to.
@export var arc_forks := 1
@export var arc_range := 140.0
## Bleed per second as a share of the arc damage (Galvanist only).
@export var arc_bleed := 0.25

@export_group("Strike")
@export var strike_warning := 0.55
@export var strike_radius := 70.0
## Share of the strike damage for other enemies inside the radius.
@export var strike_splash := 0.6
## Chains the Galvanist's strike sends out, and jumps per chain.
@export var strike_chains := 2
@export var strike_chain_jumps := 3

@export_group("Field")
## Iontophorese: a pulse around Denti hits every enemy in range with a share
## of its current health (capped against bosses).
@export var field_share := 0.05
@export var field_boss_cap := 0.004
@export var field_radius := 150.0
## Galvanist: radius grows with charge up to this factor; after a pulse he
## takes 10 % less damage for this long.
@export var field_charge_growth := 0.6
@export var field_armor_seconds := 1.5

@export_group("Orb")
@export var orb_speed := 120.0
@export var orb_seconds := 3.0
@export var orb_zap_interval := 0.3
@export var orb_zap_range := 120.0
@export var orb_zap_share := 0.4
@export var other_orb_speed := 90.0

@export_group("Extras")
## Goldelektrode: chance that a kill by this weapon's lightning drops a coin.
@export_range(0.0, 1.0) var coin_chance := 0.0
@export_range(0.0, 1.0) var other_coin_chance := 0.0
## Brausebatterie: health lost per attack (Galvanist only while standing still).
@export var health_cost := 0.0


func jumps_at_tier(tier: int) -> int:
	if jumps.is_empty(): return 0
	return jumps[clampi(tier, 1, jumps.size()) - 1]
