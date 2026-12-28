extends Node
## The running game: its state, its save, its settings and its keys.

signal settings_changed

const KEYS: Dictionary = {
	"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN],
	"run": [KEY_SHIFT], "attack": [KEY_SPACE], "use": [KEY_E], "block": [KEY_F], "drink": [KEY_R], "pack": [KEY_TAB],
	"build": [KEY_B], "pause": [KEY_ESCAPE], "yes": [KEY_ENTER, KEY_KP_ENTER], "drop": [KEY_X],
}
const PAD: Dictionary = {
	"attack": [JOY_BUTTON_X], "use": [JOY_BUTTON_A], "block": [JOY_BUTTON_LEFT_SHOULDER], "drink": [JOY_BUTTON_Y], "pack": [JOY_BUTTON_BACK],
	"build": [JOY_BUTTON_LEFT_STICK], "pause": [JOY_BUTTON_START], "run": [JOY_BUTTON_B], "yes": [JOY_BUTTON_A],
	"left": [JOY_BUTTON_DPAD_LEFT], "right": [JOY_BUTTON_DPAD_RIGHT], "up": [JOY_BUTTON_DPAD_UP], "down": [JOY_BUTTON_DPAD_DOWN],
}

var state: State
var settings: Dictionary = {"music": 6, "sound": 8, "tips": true, "tracker": true, "full": false}
## Tests and tools point this at a folder of their own.
var folder: String = "user://saves"


func _ready() -> void:
	for a: String in KEYS:
		if not InputMap.has_action(a):
			InputMap.add_action(a, 0.4)
		for k: Key in KEYS[a]:
			var e: InputEventKey = InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)
		for b: JoyButton in PAD.get(a, []):
			var j: InputEventJoypadButton = InputEventJoypadButton.new()
			j.button_index = b
			InputMap.action_add_event(a, j)
	for s: Array in [["left", JOY_AXIS_LEFT_X, -1.0], ["right", JOY_AXIS_LEFT_X, 1.0], ["up", JOY_AXIS_LEFT_Y, -1.0], ["down", JOY_AXIS_LEFT_Y, 1.0]]:
		var m: InputEventJoypadMotion = InputEventJoypadMotion.new()
		m.axis = s[1]
		m.axis_value = s[2]
		InputMap.action_add_event(s[0], m)
	var saved: Variant = _read("user://settings.json")
	if saved is Dictionary:
		for k: String in settings:
			if saved.has(k):
				settings[k] = saved[k] if settings[k] is bool else int(saved[k])
	apply_settings()


func apply_settings() -> void:
	if DisplayServer.get_name() != "headless":
		var want: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_FULLSCREEN if settings["full"] else DisplayServer.WINDOW_MODE_WINDOWED
		if (DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN) != settings["full"]:
			DisplayServer.window_set_mode(want)
	settings_changed.emit()


func save_settings() -> void:
	_write("user://settings.json", settings)
	apply_settings()


func new_game() -> void:
	state = State.fresh()


func path() -> String:
	return folder + "/slot_1.json"


func has_save() -> bool:
	return FileAccess.file_exists(path()) or FileAccess.file_exists(path() + ".backup")


## Writes beside the old save, reads it back, and keeps the old one as a backup.
func save_game() -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	if not _write(path() + ".tmp", state.to_dict()):
		return false
	if State.from_dict(_read(path() + ".tmp") as Dictionary) == null:
		return false
	if FileAccess.file_exists(path()):
		DirAccess.rename_absolute(path(), path() + ".backup")
	return DirAccess.rename_absolute(path() + ".tmp", path()) == OK


## Loads the save, or its backup where the save can't be read.
func load_game() -> bool:
	for p: String in [path(), path() + ".backup"]:
		var d: Variant = _read(p)
		if d is Dictionary:
			var s: State = State.from_dict(d)
			if s != null:
				state = s
				return true
	return false


func _read(p: String) -> Variant:
	if not FileAccess.file_exists(p):
		return null
	var j: JSON = JSON.new()
	return j.data if j.parse(FileAccess.get_file_as_string(p)) == OK else null


func _write(p: String, d: Dictionary) -> bool:
	var f: FileAccess = FileAccess.open(p, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(d, "\t"))
	f.close()
	return true
