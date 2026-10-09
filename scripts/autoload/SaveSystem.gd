extends Node

const SAVE_PATH := "user://save.json"
const MAX_RUN_HISTORY := 50

var settings: Dictionary = {
	"sfx_volume":   1.0,
	"music_volume": 0.6,
	"fullscreen":   false,
}

var run_history: Array = []

func _ready() -> void:
	load_data()
	_apply_settings()

# ── Public API ───────────────────────────────────────────────────────────────

func save_data() -> void:
	var payload := {
		"settings":    settings,
		"run_history": run_history,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("SaveSystem: could not open %s for writing" % SAVE_PATH)
		return
	file.store_string(JSON.stringify(payload))
	file.close()

func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var data: Dictionary = parsed
	if data.has("settings") and typeof(data.settings) == TYPE_DICTIONARY:
		for key in data.settings:
			settings[key] = data.settings[key]
	if data.has("run_history") and typeof(data.run_history) == TYPE_ARRAY:
		run_history = data.run_history

func set_sfx_volume(vol: float) -> void:
	settings.sfx_volume = clampf(vol, 0.0, 1.0)
	AudioManager.set_sfx_volume(settings.sfx_volume)
	save_data()

func set_music_volume(vol: float) -> void:
	settings.music_volume = clampf(vol, 0.0, 1.0)
	AudioManager.set_music_volume(settings.music_volume)
	save_data()

func set_fullscreen(enabled: bool) -> void:
	settings.fullscreen = enabled
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED
	)
	save_data()

func append_run(data: Dictionary) -> void:
	data["timestamp"] = Time.get_datetime_string_from_system()
	run_history.append(data)
	if run_history.size() > MAX_RUN_HISTORY:
		run_history = run_history.slice(run_history.size() - MAX_RUN_HISTORY)
	save_data()

# ── Internal ─────────────────────────────────────────────────────────────────

func _apply_settings() -> void:
	AudioManager.set_sfx_volume(float(settings.sfx_volume))
	AudioManager.set_music_volume(float(settings.music_volume))
	if bool(settings.fullscreen):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
