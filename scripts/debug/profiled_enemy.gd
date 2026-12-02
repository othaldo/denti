extends Enemy

var diagnostics: CombatDiagnostics

func _physics_process(delta: float) -> void:
	# The central owner measures its whole step, including complex enemies.
	if spatial_index != null and spatial_index.motion.stepping:
		super._physics_process(delta)
		return
	var measured := diagnostics.should_sample(true)
	var started := Time.get_ticks_usec() if measured else 0
	super._physics_process(delta)
	if measured:
		diagnostics.record(&"enemy_physics", started)

func _process(delta: float) -> void:
	var measured := diagnostics.should_sample(false)
	var started := Time.get_ticks_usec() if measured else 0
	super._process(delta)
	if measured:
		diagnostics.record(&"enemy_visuals", started)

func _draw() -> void:
	if diagnostics.hide_effects():
		return
	var measured := diagnostics.should_sample(false)
	var started := Time.get_ticks_usec() if measured else 0
	super._draw()
	if measured:
		diagnostics.record(&"drawing", started)

func take_damage(amount: float, weapon: WeaponData = null, critical: bool = false, proc_id: StringName = &"", additions: Array[Dictionary] = [], incoming_direction: Vector2 = Vector2.ZERO, emit_hit: bool = true) -> float:
	if diagnostics.no_hits():
		return 0.0
	var measured := diagnostics.should_sample(Engine.is_in_physics_frame())
	var started := Time.get_ticks_usec() if measured else 0
	var dealt := super.take_damage(amount, weapon, critical, proc_id, additions, incoming_direction, emit_hit)
	if measured:
		diagnostics.record(&"hits", started)
	return dealt
