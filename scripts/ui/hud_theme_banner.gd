class_name HUDThemeBanner
extends VBoxContainer
## Names the wave theme for a moment as the wave starts; a rule theme adds a
## short rule line. Never takes input and fades out on its own.

const FADE_IN := 0.25
const HOLD := 1.9
const FADE_OUT := 0.7
const TOP := 92.0

var title: Label
var rule: Label
var _tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	offset_top = TOP
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 0)
	title = _caption(30, DentiUIStyle.GOLD)
	rule = _caption(16, DentiUIStyle.INK)
	modulate.a = 0.0
	visible = false


func _caption(font_size: int, color: Color) -> Label:
	var caption := Label.new()
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DentiUIStyle.style_hud_text(caption, color, font_size, 6, DentiUIStyle.BACKGROUND)
	add_child(caption)
	return caption


func announce(profile: WaveProfileData) -> void:
	if profile == null:
		return
	title.text = profile.display_name
	rule.text = rule_text(profile)
	rule.visible = rule.text != ""
	visible = true
	if _tween != null:
		_tween.kill()
	modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, FADE_IN)
	_tween.tween_interval(HOLD)
	_tween.tween_property(self, "modulate:a", 0.0, FADE_OUT)
	_tween.tween_callback(hide)


static func rule_text(profile: WaveProfileData) -> String:
	var parts: PackedStringArray = []
	if profile.enemy_speed_factor > 1.0:
		parts.append("Gegner schneller")
	elif profile.enemy_speed_factor < 1.0:
		parts.append("Gegner langsamer")
	if profile.enemy_health_factor < 1.0:
		parts.append("zerbrechlicher")
	elif profile.enemy_health_factor > 1.0:
		parts.append("zäher")
	return " · ".join(parts)
