class_name ArenaThemeCatalog
extends RefCounted
## Story chapters share their chapter id. The free run follows the story
## route, one area per block of waves; endless mode reaches the temple after
## the crown and then starts the route again.

const DEFAULT_ID := &"temple"
const WAVES_PER_THEME := 5
const FREE_RUN_ORDER: Array[StringName] = [&"pillow", &"sugar", &"acid", &"palace", &"temple"]
const ALL: Array[ArenaTheme] = [
	preload("res://data/arena_themes/temple.tres"),
	preload("res://data/arena_themes/pillow.tres"),
	preload("res://data/arena_themes/sugar.tres"),
	preload("res://data/arena_themes/acid.tres"),
	preload("res://data/arena_themes/palace.tres"),
]


static func by_id(id: StringName) -> ArenaTheme:
	for theme in ALL:
		if theme.id == id: return theme
	return null


static func for_wave(wave_number: int) -> ArenaTheme:
	var block: int = maxi(wave_number - 1, 0) / WAVES_PER_THEME
	return by_id(FREE_RUN_ORDER[block % FREE_RUN_ORDER.size()])


static func for_chapter(chapter: StoryChapter) -> ArenaTheme:
	var theme := by_id(chapter.id) if chapter != null else null
	return theme if theme != null else by_id(DEFAULT_ID)
