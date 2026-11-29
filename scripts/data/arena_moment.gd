class_name ArenaMoment
extends Resource
## A rare small event on the mass around the arena: one cell of the theme's
## `ambient.png` (docs/tasks/CODEX_ARENA_AMBIENT.md) that drifts or rises
## over the painted terrain and fades out again.

enum Motion {
	DRIFT,  ## glides sideways while sinking a little (feather, leaf)
	RISE,   ## rises, grows and fades (steam, bubble, spark)
}

## Cell in the 4×2 atlas, row by row.
@export_range(0, 7) var cell := 6
@export var motion := Motion.DRIFT
## Drawn cell height in world units (Denti is about 84).
@export var size := 64.0
## Travel in world units over the whole life.
@export var travel := 100.0
## Life in seconds.
@export var duration := 4.0
