class_name AchievementIcons
extends RefCounted
## Painted achievement motifs: three 4 x 4 atlases (tools/pack_achievement_icons.py).
## Tiers share a motif; AchievementBadge adds the bronze/silver/gold frame.

const PAGES: Array[Texture2D] = [
	preload("res://assets/ui/achievements/achievement_icons_0.png"),
	preload("res://assets/ui/achievements/achievement_icons_1.png"),
	preload("res://assets/ui/achievements/achievement_icons_2.png"),
]
const CELL := 256
static var cache: Dictionary = {}


static func icon(definition: AchievementData) -> Texture2D:
	var art := str(definition.art)
	if art.begins_with("weapon:"):
		var weapon := WeaponCatalog.by_id(StringName(art.trim_prefix("weapon:")))
		if weapon != null: return RunSetupPresentation.weapon_icon(weapon)
	elif art.begins_with("class:"):
		var profile := ClassCatalog.by_id(StringName(art.trim_prefix("class:")))
		if profile != null and profile.portrait != null: return profile.portrait
	var page := clampi(definition.icon_page, 0, PAGES.size() - 1)
	var index := clampi(definition.icon_index, 0, 15)
	var key := page * 16 + index
	if not cache.has(key):
		var texture := AtlasTexture.new()
		texture.atlas = PAGES[page]
		texture.region = Rect2(index % 4 * CELL, index / 4 * CELL, CELL, CELL)
		texture.filter_clip = true
		cache[key] = texture
	return cache[key]
