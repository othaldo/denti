class_name TestArenaData
extends Resource

enum Diagnostic { NONE, FULL, NO_TEXT, NO_EFFECTS, NO_WEAPONS, NO_HITS, NO_DRAW, NO_CLASS_DRAW }

@export var id: StringName
@export var code: String
@export var display_name: String
@export var wave_number: int = 17
@export var random_seed: int = 88817
@export var enemy_count: int = 110
@export var loot_count: int = 1200
@export var enemy_health: float = 1000000000.0
@export var enemies: Array[EnemyData] = []
@export var boss: EnemyData
@export var weapons: Array[StringName] = []
@export var weapon_tier: int = 4
@export var items: Array[StringName] = []
@export var diagnostic: Diagnostic = Diagnostic.NONE
## Optional class for class-specific presets (e.g. the Kräuterzahn garden).
@export var class_id: StringName
## Talent powers applied as if learned; `extra_roots` widens the loadout.
@export var class_powers: Dictionary = {}
## Element enchantment per weapon slot (same order as `weapons`), "" for none.
@export var weapon_elements: Array[StringName] = []
## Herbs planted before the measurement starts (Kräuterzahn only).
@export var garden_size: int = 0
