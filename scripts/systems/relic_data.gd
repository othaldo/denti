class_name RelicData
extends Resource

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
## Cell in the painted relic atlases: 0-5 original relics, 6-17 the expansion
## atlas, 18-23 the second expansion (shield and lightning relics).
@export_range(0, 23) var icon_index: int = 0
@export var tags: Array[StringName] = []
## Placeholder item icon while the expansion atlas cell is not painted yet.
@export var placeholder_item_icon: int = -1
