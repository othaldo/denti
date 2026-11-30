class_name SessionSettings
extends RefCounted

enum ControllerMode { AUTOMATIC, XBOX, PLAYSTATION, DISABLED }
## Fenster, randloses Vollbild (Godot FULLSCREEN) und exklusives Vollbild.
enum WindowMode { WINDOWED, BORDERLESS, EXCLUSIVE }
enum DamageNumbers { ALL, FEW, OFF }

## 0 = unbegrenzt. Feste Stufen statt freier Eingabe halten das Menü kurz.
const FPS_LIMITS: Array[int] = [0, 30, 60, 120, 144, 165, 240]
const WINDOW_SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]

var master_volume_percent: int = 100
var music_volume_percent: int = 100
var sfx_volume_percent: int = 100
var show_fps: bool = false
var ui_sounds: bool = true
var reduced_ui_motion: bool = false
var graphics_mode: int = 0
## Web: highest rendered height automatic graphics found smooth; 0 = native.
var web_render_height: int = 0
var code_entry_unlocked: bool = false
var window_mode: int = WindowMode.WINDOWED
## Vector2i.ZERO lässt die Fenstergröße des Projekts bzw. Betriebssystems stehen.
var window_size: Vector2i = Vector2i.ZERO
## -1 = Monitor nicht festgelegt.
var monitor: int = -1
var vsync: bool = true
var fps_limit: int = 0
var screen_shake: bool = true
## Attack warnings of ordinary enemies; bosses and elites always warn.
var enemy_warnings: bool = false
var damage_numbers: int = DamageNumbers.ALL
var controller_symbols: int = 0
## Playtest opt-in: send finished run reports (ReportUploader). Off by default.
var report_upload: bool = false
## The one-time playtest question was answered (either way).
var report_consent_asked: bool = false
## Random anonymous install id for grouping one player's reports; no hardware link.
var player_id: String = ""

var fullscreen: bool:
	get: return window_mode != WindowMode.WINDOWED
	set(value):
		if value != fullscreen:
			window_mode = WindowMode.BORDERLESS if value else WindowMode.WINDOWED


func load_from(path: String) -> void:
	var config := ConfigFile.new()
	if config.load(path) == OK:
		master_volume_percent = clampi(int(config.get_value("audio", "master", config.get_value("audio", "volume", 100))), 0, 100)
		music_volume_percent = clampi(int(config.get_value("audio", "music", 100)), 0, 100)
		sfx_volume_percent = clampi(int(config.get_value("audio", "sfx", 100)), 0, 100)
		show_fps = bool(config.get_value("display", "show_fps", false))
		ui_sounds = bool(config.get_value("ui", "sounds", true))
		reduced_ui_motion = bool(config.get_value("ui", "reduced_motion", false))
		graphics_mode = clampi(int(config.get_value("display", "graphics_mode", 0)), 0, 2)
		web_render_height = maxi(int(config.get_value("display", "web_render_height", 0)), 0)
		code_entry_unlocked = bool(config.get_value("debug", "code_entry_unlocked", false))
		# Ältere Einstellungen kennen nur Vollbild an/aus; das war bereits randlos.
		var legacy_mode := WindowMode.BORDERLESS if bool(config.get_value("display", "fullscreen", false)) else WindowMode.WINDOWED
		window_mode = clampi(int(config.get_value("display", "window_mode", legacy_mode)), 0, WindowMode.EXCLUSIVE)
		window_size = _stored_size(config.get_value("display", "window_size", Vector2i.ZERO))
		monitor =maxi(int(config.get_value("display", "monitor", -1)), -1)
		vsync = bool(config.get_value("display", "vsync", true))
		var limit := int(config.get_value("display", "fps_limit", 0))
		fps_limit = limit if limit in FPS_LIMITS else 0
		screen_shake = bool(config.get_value("display", "screen_shake", true))
		enemy_warnings = bool(config.get_value("display", "enemy_warnings", false))
		damage_numbers = clampi(int(config.get_value("display", "damage_numbers", DamageNumbers.ALL)), 0, DamageNumbers.OFF)
		controller_symbols = clampi(int(config.get_value("input", "controller_symbols", 0)), 0, ControllerMode.DISABLED)
		report_upload = bool(config.get_value("privacy", "report_upload", false))
		report_consent_asked = bool(config.get_value("privacy", "consent_asked", false))
		var stored_id := str(config.get_value("privacy", "player_id", ""))
		player_id = stored_id if stored_id.is_valid_hex_number() and stored_id.length() == 32 else ""


## Mit VSync deckelt der Monitor die Bildrate; Limits ab seiner Frequenz entfallen.
static func usable_fps_limits(refresh_hz: int, synced: bool) -> Array[int]:
	var choices: Array[int] = []
	for limit in FPS_LIMITS:
		if limit == 0 or not synced or refresh_hz <= 0 or limit < refresh_hz:
			choices.append(limit)
	return choices


static func _stored_size(value: Variant) -> Vector2i:
	return value if value is Vector2i and (value as Vector2i).x > 0 and (value as Vector2i).y > 0 else Vector2i.ZERO


func save_to(path: String) -> Error:
	var config := ConfigFile.new()
	config.set_value("audio", "master", master_volume_percent)
	config.set_value("audio", "music", music_volume_percent)
	config.set_value("audio", "sfx", sfx_volume_percent)
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("display", "window_mode", window_mode)
	config.set_value("display", "window_size", window_size)
	config.set_value("display", "monitor", monitor)
	config.set_value("display", "vsync", vsync)
	config.set_value("display", "fps_limit", fps_limit)
	config.set_value("display", "screen_shake", screen_shake)
	config.set_value("display", "enemy_warnings", enemy_warnings)
	config.set_value("display", "damage_numbers", damage_numbers)
	config.set_value("display", "show_fps", show_fps)
	config.set_value("display", "graphics_mode", graphics_mode)
	config.set_value("display", "web_render_height", web_render_height)
	config.set_value("ui", "sounds", ui_sounds)
	config.set_value("ui", "reduced_motion", reduced_ui_motion)
	config.set_value("debug", "code_entry_unlocked", code_entry_unlocked)
	config.set_value("input", "controller_symbols", controller_symbols)
	config.set_value("privacy", "report_upload", report_upload)
	config.set_value("privacy", "consent_asked", report_consent_asked)
	config.set_value("privacy", "player_id", player_id)
	return config.save(path)
