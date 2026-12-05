## Runs several test scripts one after another in one Godot process.
##
## tools/run_tests.py passes the scripts after the first as
## `-- --chain=res://tests/a.gd,res://tests/b.gd`. When a test finishes, the
## SceneTree takes the next script instead of quitting. Every test still gets
## fresh autoloads, empty user data and default window settings; what stays is
## the compiled script and resource cache, which is what made each process
## spend seconds before its first frame. Markers on stdout let the runner
## attribute output, errors and exit codes to the right test.

const FLAG := "--chain="
## Set by tools/run_tests.py to the run's own user-data folder. Chaining
## clears user:// between tests, so it only runs inside that folder.
const ISOLATION_ENV := "DENTI_TEST_USERDATA"
const BEGIN := "DENTI_TEST_BEGIN "
const END := "DENTI_TEST_END "

static var _position := 0


static func queue() -> PackedStringArray:
	if not isolated(): return PackedStringArray()
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with(FLAG): return PackedStringArray(argument.trim_prefix(FLAG).split(",", false))
	return PackedStringArray()


## True only when user:// lies inside the runner's throwaway folder.
static func isolated() -> bool:
	var folder := OS.get_environment(ISOLATION_ENV).replace("\\", "/").to_lower().trim_suffix("/")
	var user := OS.get_user_data_dir().replace("\\", "/").to_lower()
	return not folder.is_empty() and user.begins_with(folder + "/")


static func next_test() -> String:
	var tests := queue()
	return tests[_position] if _position < tests.size() else ""


static func report_begin(path: String) -> void:
	_position += 1
	print(BEGIN + path)


static func report_end(code: int) -> void:
	print(END + "%d %d" % [code, Time.get_ticks_msec()])


## Window settings as the process started, before the first test ran.
static var _window := {}

const WINDOW_PROPERTIES := [&"size", &"content_scale_size", &"content_scale_mode",
	&"content_scale_aspect", &"content_scale_factor", &"content_scale_stretch", &"min_size", &"max_size"]


## Called once as the process starts (deferred from test_runtime.gd _init).
static func remember_start(tree: SceneTree) -> void:
	if not _window.is_empty(): return
	for property in WINDOW_PROPERTIES: _window[property] = tree.root.get(property)


## Leaves the tree as a fresh process would start the next test.
static func reset(tree: SceneTree) -> void:
	tree.paused = false
	tree.current_scene = null
	Engine.time_scale = 1.0
	var root := tree.root
	for property in WINDOW_PROPERTIES: root.set(property, _window[property])
	root.gui_release_focus()
	for action in InputMap.get_actions(): Input.action_release(action)
	# GameInput narrows bindings to the active device; start from the project's.
	InputMap.load_from_project_settings()
	Input.emulate_touch_from_mouse = ProjectSettings.get_setting("input_devices/pointing/emulate_touch_from_mouse")
	Input.emulate_mouse_from_touch = ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch")
	if isolated(): _clear_user_data("user://")
	for property in ProjectSettings.get_property_list():
		var name: String = property.name
		if not name.begins_with("autoload/"): continue
		var path := str(ProjectSettings.get_setting(name)).trim_prefix("*")
		var resource := load(path)
		var node: Node = resource.instantiate() if resource is PackedScene else resource.new()
		node.name = name.trim_prefix("autoload/")
		root.add_child(node)


static func _clear_user_data(directory: String) -> void:
	for file in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory.path_join(file))
	for folder in DirAccess.get_directories_at(directory):
		_clear_user_data(directory.path_join(folder))
		DirAccess.remove_absolute(directory.path_join(folder))
