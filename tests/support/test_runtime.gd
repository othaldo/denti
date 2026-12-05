extends SceneTree

## Runs the next queued test script in this process (see test_chain.gd).
const TestChain = preload("res://tests/support/test_chain.gd")

var _finish_requested: bool = false


func _init() -> void:
	# Deferred: the engine applies the project's window settings after _init.
	TestChain.remember_start.call_deferred(self)

var _finish_code: int = 0
var _owned_stats: Array[PlayerStats] = []
## Messages of failed check() calls; the test fails if any were recorded.
var failures: Array[String] = []


## Records a failed expectation without stopping the test.
func check(condition: bool, message: String = "check failed") -> bool:
	if not condition:
		failures.append(message)
		push_error(message)
	return condition


## Ends the test, failing it if any check() did not hold.
func finish_checks() -> void:
	finish(0 if failures.is_empty() else 1)


func new_stats() -> PlayerStats:
	var stats := PlayerStats.new()
	_owned_stats.append(stats)
	return stats


func finish(exit_code: int = 0) -> void:
	_finish_code = maxi(_finish_code, exit_code)
	if _finish_requested:
		return
	_finish_requested = true
	call_deferred("_finish_test")


func _finish_test() -> void:
	paused = true
	_stop_audio(root)
	# --fixed-fps can complete two frames before the audio thread consumes stop.
	OS.delay_msec(100)
	for stats in _owned_stats:
		if is_instance_valid(stats) and not stats.is_inside_tree():
			stats.free()
	_owned_stats.clear()
	var next := TestChain.next_test()
	for child in root.get_children():
		if child.name != &"GameSession" or not next.is_empty():
			child.process_mode = Node.PROCESS_MODE_DISABLED
			child.queue_free()
	# Audio playback and queued UI callbacks release resources on the next frame.
	await process_frame
	await process_frame
	# Frees from earlier scene replacements also reach the audio mixer asynchronously.
	OS.delay_msec(100)
	if next.is_empty():
		TestChain.report_end(_finish_code)
		quit(_finish_code)
		return
	TestChain.report_end(_finish_code)
	TestChain.reset(self)
	TestChain.report_begin(next)
	# Compiled scripts and loaded resources stay cached: the next test skips
	# the several seconds a fresh process spends compiling the game.
	set_script.call_deferred(load(next))
	call_deferred(&"_initialize")


func _stop_audio(node: Node) -> void:
	if node is MusicController:
		node.stop_music()
	elif node is AudioStreamPlayer or node is AudioStreamPlayer2D:
		node.stop()
	if node is AudioStreamPlayer or node is AudioStreamPlayer2D:
		node.stream = null
	for child in node.get_children():
		_stop_audio(child)


## Check inward routes first. Outward angles often clamp to the same endpoint.
static func escape_goals(corner: Vector2, arena_size: Vector2, radii: Array[int]) -> PackedVector2Array:
	const DIRECTIONS := 32
	const ANGLE_STEP := TAU / DIRECTIONS
	const MARGIN := Vector2(48, 48)
	var inward := roundi(corner.angle_to_point(arena_size * 0.5) / ANGLE_STEP)
	var goals := PackedVector2Array()
	var seen: Dictionary[Vector2, bool] = {}
	for radius in radii:
		for index in DIRECTIONS:
			var offset := ceili(index * 0.5) * (1 if index % 2 else -1)
			var angle := posmod(inward + offset, DIRECTIONS) * ANGLE_STEP
			var goal := (corner + Vector2.from_angle(angle) * radius).clamp(MARGIN, arena_size - MARGIN)
			if seen.has(goal): continue
			seen[goal] = true
			goals.append(goal)
	return goals


# Existing gameplay fixtures retain their original three starting loadouts.
# Exercise the real preview + explicit confirmation flow before combat.
func choose_panel(panel: ChoicePanel, index: int) -> void:
	if panel.mode == &"starter":
		var legacy_ids := [&"magic_toothbrush", &"turbo_drill", &"water_jet"]
		var selected := panel.starter_options[index].id
		if index < legacy_ids.size() and WeaponCatalog.by_id(legacy_ids[index]) in panel.starter_options:
			selected = legacy_ids[index]
		for option in panel.starter_options.size():
			if panel.starter_options[option].id == selected:
				panel.starter_selection.select_weapon(option)
				panel.starter_selection.confirm_selection()
				return
	else:
		panel._on_choice_pressed(index)
