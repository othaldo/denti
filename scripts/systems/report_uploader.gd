class_name ReportUploader
extends Node
## Sends finished run reports to the playtest report server (tools/report_server)
## when the player opted in. Reports wait in an outbox until the server confirms
## them, so offline runs are sent on a later start. One request at a time.
##
## The server URL lives in project setting `denti/playtest/report_url`; empty
## disables uploading and hides the opt-in toggle.

const URL_SETTING := "denti/playtest/report_url"
const MAX_OUTBOX := 50
const TIMEOUT := 20.0

var outbox_dir: String = "user://report_outbox"
var enabled: bool = false
var http: HTTPRequest
var sending: String = ""


static func server_url() -> String:
	return str(ProjectSettings.get_setting(URL_SETTING, "")).strip_edges().trim_suffix("/")


static func configured() -> bool:
	return server_url().begins_with("https://")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	http = HTTPRequest.new()
	http.timeout = TIMEOUT
	http.request_completed.connect(_on_completed)
	add_child(http)
	flush.call_deferred()


## Queues `report` (already wrapped by RunReport) and starts sending.
func enqueue(report: Dictionary) -> void:
	if not enabled or not configured(): return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(outbox_dir))
	var pending := _pending()
	# A long offline streak keeps the newest reports only.
	while pending.size() >= MAX_OUTBOX:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(outbox_dir.path_join(pending.pop_front())))
	var file := FileAccess.open(outbox_dir.path_join("%s.json.gz" % str(report.get("run_id", Time.get_ticks_usec()))), FileAccess.WRITE)
	if file == null: return
	file.store_buffer(JSON.stringify(report).to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP))
	file.close()
	flush()


func flush() -> void:
	if not enabled or not configured() or sending != "" or http == null: return
	var pending := _pending()
	if pending.is_empty(): return
	sending = pending[0]
	var body := FileAccess.get_file_as_bytes(outbox_dir.path_join(sending))
	var error := http.request_raw(server_url() + "/reports", PackedStringArray(["Content-Type: application/octet-stream"]), HTTPClient.METHOD_POST, body)
	if error != OK: sending = ""


## Drops all queued reports, e.g. when the player opts out.
func clear() -> void:
	for name in _pending():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(outbox_dir.path_join(name)))


func _pending() -> Array[String]:
	var result: Array[String] = []
	if not DirAccess.dir_exists_absolute(outbox_dir): return result
	for name in DirAccess.get_files_at(outbox_dir):
		if name.ends_with(".json.gz"): result.append(name)
	result.sort()
	return result


func _on_completed(result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	var name := sending
	sending = ""
	if name == "": return
	# 2xx: stored. 4xx: the server will never accept this file; drop it too.
	# Network errors and 5xx keep the report for the next start.
	if result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 500:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(outbox_dir.path_join(name)))
		flush()
