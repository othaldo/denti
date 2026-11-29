class_name RunResultHero
extends Control

## Denti on the run result: the expressive base molar cheers or is knocked out;
## classes with their own painted look show that portrait instead.

var body: Sprite2D
var expressions: DentiExpressions
var portrait: TextureRect
var face: DentiExpressions.Face = DentiExpressions.Face.CELEBRATE
var defeated := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = false
	body = Sprite2D.new()
	body.texture = DentiExpressions.BODY
	add_child(body)
	expressions = DentiExpressions.new()
	body.add_child(expressions)
	expressions.set_process(false)
	portrait = TextureRect.new()
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(portrait)
	resized.connect(_place)


func present(class_data: PlayerClassData, won: bool) -> void:
	defeated = not won
	var painted := class_data != null and class_data.combat_sprite != null and class_data.portrait != null
	portrait.visible = painted
	body.visible = not painted
	if painted: portrait.texture = class_data.portrait
	face = DentiExpressions.Face.CELEBRATE if won else DentiExpressions.Face.DEAD
	if is_instance_valid(expressions.face_sprite): expressions._set_face(face)
	# A knocked-out hero tips over and loses some shine; a winner stands tall.
	modulate = Color(0.78, 0.74, 0.8) if defeated else Color.WHITE
	_place()
	_animate()


func _place() -> void:
	pivot_offset = size * 0.5
	rotation = -0.16 if defeated else 0.0
	if body == null or body.texture == null: return
	body.position = size * 0.5
	body.scale = Vector2.ONE * minf(size.x, size.y) / float(body.texture.get_width()) * 1.08


func _animate() -> void:
	if has_meta("result_tween"):
		var previous: Tween = get_meta("result_tween")
		if previous.is_valid(): previous.kill()
	scale = Vector2.ONE
	if not is_inside_tree() or not DentiUIMotion.enabled(self): return
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	set_meta("result_tween", tween)
	if defeated:
		scale = Vector2(1.08, 0.9)
		tween.tween_property(self, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	else:
		scale = Vector2.ONE * 0.6
		tween.tween_property(self, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
