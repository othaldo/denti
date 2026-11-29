class_name WeaponKillRankData
extends Resource
## One lifetime kill rank of a single weapon. Ranks are trophies and unlock a
## purely cosmetic finish for that weapon; they never change combat values.

@export var id: StringName
@export var display_name: String
@export var kills: int = 500
@export var icon_index := 0
## Cosmetic finish this rank unlocks (WeaponFinishes).
@export var finish: StringName
@export var finish_name: String
