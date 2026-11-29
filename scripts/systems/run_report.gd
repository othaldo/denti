class_name RunReport
extends RefCounted
## End-of-run report envelope and export. The report body is the end-screen
## recap (build, telemetry, per-wave summaries, decision journal); the envelope
## adds what an offline analysis needs to compare runs across builds.
## Reports contain no personal data: no names, paths or hardware IDs.

const SCHEMA := 2
const EXPORT_NAME := "denti_run_reports.json"


static func wrap(recap: Dictionary, story_mode: bool) -> Dictionary:
	var report := recap.duplicate(true)
	# `waves` already holds every wave summary; drop the resume-only buffers.
	if report.get("telemetry") is Dictionary:
		for key in ["wave_history", "damage_events", "kill_events", "taken_events"]: report.telemetry.erase(key)
	report["schema"] = SCHEMA
	report["game_version"] = str(ProjectSettings.get_setting("application/config/version", "0.0.0"))
	report["build"] = str(ProjectSettings.get_setting("denti/build", "dev"))
	report["platform"] = OS.get_name()
	report["debug_build"] = OS.is_debug_build()
	report["story_mode"] = story_mode
	report["ended_at"] = Time.get_datetime_string_from_system(true)
	report["run_id"] = "%08x%08x" % [randi(), Time.get_ticks_usec() & 0xffffffff]
	return report


## Every saved report in `directory`, oldest first.
static func load_all(directory: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not DirAccess.dir_exists_absolute(directory): return result
	var names := DirAccess.get_files_at(directory)
	names.sort()
	for file_name in names:
		if not file_name.ends_with(".json"): continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(directory.path_join(file_name)))
		if parsed is Dictionary: result.append(parsed)
	return result


## One JSON document holding all reports; the run viewer (tools/run_viewer.html)
## reads both this bundle and single report files.
static func bundle(directory: String) -> String:
	return JSON.stringify({"denti_reports": SCHEMA, "reports": load_all(directory)})


## Web: downloads the bundle in the browser. Desktop: opens the report folder.
## Returns the number of reports found.
static func export_all(directory: String) -> int:
	var reports := load_all(directory)
	if OS.has_feature("web"):
		if not reports.is_empty():
			JavaScriptBridge.download_buffer(bundle(directory).to_utf8_buffer(), EXPORT_NAME, "application/json")
		return reports.size()
	var absolute := ProjectSettings.globalize_path(directory)
	DirAccess.make_dir_recursive_absolute(absolute)
	OS.shell_open(absolute)
	return reports.size()
