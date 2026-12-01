class_name WeaponUnlockData
extends Resource
## A standard weapon that starts locked. It opens when a lifetime counter
## (MetaCounters.KEYS) reaches `amount`, when Denti once ends a wave with
## `attribute` at `amount` or more, or after the first wave-20 victory with
## `class_victory`. Never depends on another locked weapon.

@export var weapon_id: StringName
## Lifetime counter key such as &"kills"; empty when a class victory is needed.
@export var counter: StringName = &""
@export var amount := 0
## Attribute key (PlayerStatKeys) whose best wave-end value must reach
## `amount`; growth weapons open through the attribute they grow.
@export var attribute: StringName = &""
## Class whose first wave-20 victory opens the weapon.
@export var class_victory: StringName = &""
## Class that always has this weapon, even while it is locked for the others.
@export var open_for_class: StringName = &""
