class_name AchievementBadge
extends Control
## Painted motif inside a round bronze/silver/gold frame. Locked badges are
## dimmed; hidden locked ones show only a question mark.

var definition: AchievementData
var earned := false


func setup(data: AchievementData, reached: bool) -> AchievementBadge:
	definition = data
	earned = reached
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()
	return self


func _draw() -> void:
	if definition == null: return
	var radius := minf(size.x, size.y) * 0.5
	var center := size * 0.5
	var color := Achievements.tier_color(definition.tier)
	if not earned: color = color.darkened(0.55)
	draw_circle(center, radius, DentiUIStyle.PANEL.darkened(0.25))
	draw_arc(center, radius - 1.5, 0, TAU, 48, color, 3.0, true)
	var inner := radius * 0.78
	var rect := Rect2(center - Vector2(inner, inner), Vector2(inner, inner) * 2.0)
	if definition.hidden and not earned:
		var font := get_theme_default_font()
		var font_size := int(radius)
		draw_string(font, Vector2(0, center.y + font_size * 0.35), "?", HORIZONTAL_ALIGNMENT_CENTER, size.x, font_size, DentiUIStyle.MUTED)
		return
	var texture := AchievementIcons.icon(definition)
	if texture == null: return
	# Weapon and class art is not square; keep its proportions inside the frame.
	var fit := texture.get_size() * minf(rect.size.x / texture.get_width(), rect.size.y / texture.get_height())
	draw_texture_rect(texture, Rect2(center - fit * 0.5, fit), false, Color.WHITE if earned else Color(0.45, 0.4, 0.5, 0.55))
