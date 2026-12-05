class_name DamageNumber
extends Label

const LIFETIME := 0.58
var batch: DamageNumberBatch
var elapsed := 0.0
var origin: Vector2
var travel: Vector2
var baseline: Vector2
var render_font: Font
var render_size := 25
var render_color: Color
var render_outline_color: Color
var render_outline_size := 5
var render_line: TextLine
var render_transform: Transform2D
var render_alpha := 1.0
var render_extent: Vector2
## Enemy damage summed into this popup while it is young (DamageNumberBatch.stack).
var stack_amount := 0.0
## Element color of that popup; hits only stack onto the same color.
var stack_element: StringName = &""


func show_amount(at: Vector2, amount: float, player_hit: bool = false, element: StringName = &"") -> void:
	text = "-%d" % maxi(roundi(amount), 1) if player_hit else "%d" % maxi(roundi(amount), 1)
	stack_element = element
	var color := Color(1.0, 0.40, 0.35) if player_hit else Color(1.0, 0.95, 0.84)
	if not player_hit and element != &"": color = WeaponAffixes.by_id(element).color
	add_theme_color_override("font_color", color)
	_animate(at)


func show_affix(at: Vector2, amount: float, kind: StringName) -> void:
	var data := WeaponAffixes.by_id(kind)
	text = "%.1f" % amount
	add_theme_color_override("font_color", data.color)
	_animate(at)


func show_message(at: Vector2, message: String, color: Color) -> void:
	text = message
	add_theme_color_override("font_color", color)
	_animate(at)


func _animate(at: Vector2) -> void:
	if batch != null:
		batch.begin(self, at)
		return
	global_position = at + Vector2(randf_range(-12.0, 12.0) - size.x / 2.0, -size.y / 2.0)
	scale = Vector2(0.85, 0.85)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position", position + Vector2(randf_range(-14.0, 14.0), -48.0), LIFETIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, LIFETIME).set_delay(0.08)
	tween.tween_property(self, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_callback(queue_free)
