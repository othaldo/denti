class_name ItemUnlockData
extends Resource
## A shop item that starts locked. It opens when a lifetime counter
## (MetaCounters.KEYS) reaches `amount`. Locked items never appear in shops
## or capsules; owned copies in saved runs stay usable.

@export var item_id: StringName
@export var counter: StringName = &"kills"
@export var amount := 0
