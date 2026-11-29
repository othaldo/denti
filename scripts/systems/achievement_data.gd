class_name AchievementData
extends Resource
## One account achievement. `id` doubles as the Steam API name, so it must
## never change once released. Progress reads one lifetime stat (Achievements).

enum Mode {
	TOTAL, ## Lifetime sum of a stat across all runs.
	BEST, ## Best single value ever reached (run kills, endless wave, ...).
	DERIVED, ## Computed from the profile (ranks, seals, unlocks, ...).
}

@export var id: StringName
@export var title: String
@export var description: String
@export var category: StringName
@export var stat: StringName
@export var mode: Mode = Mode.TOTAL
@export var goal: int = 1
## 1 bronze, 2 silver, 3 gold; frames the shared family icon.
@export_range(1, 3) var tier := 1
## Icon family: atlas page (0..2) and cell (0..15) in AchievementIcons.
@export var icon_page := 0
@export var icon_index := 0
## Hidden achievements show "???" until earned (surprise conditions).
@export var hidden := false
## Optional painted art instead of an atlas motif: "weapon:<id>" or "class:<id>".
@export var art: StringName
