class_name HelpText
extends RefCounted
## The words of a How to play topic (the UI plan's step 3, H3; data/help/<id>.json), pure. A
## topic's words may name a key by its action, in braces: "{attack}: the sword". fill() puts in
## the key's name, read from the input map by the page (names()), so a change in
## tools/setup_input_map.gd changes the page. Two names stand for a group of actions: {move}
## (the four movement keys, "WASD") and {slots} (the bar's number keys, "1-9").

## The group names, each the actions it stands for, in the order their keys are named.
const GROUPS: Dictionary = {
	"move": ["move_up", "move_left", "move_down", "move_right"],
	"slots": ["slot_1", "slot_9"],
}
## What the mouse's buttons are called on the page (as MenuInput.INTERACT_KEY says it).
const MOUSE_NAMES: Dictionary = {
	MOUSE_BUTTON_LEFT: "Left click",
	MOUSE_BUTTON_RIGHT: "Right click",
	MOUSE_BUTTON_MIDDLE: "Middle click",
	MOUSE_BUTTON_WHEEL_UP: "Wheel",
	MOUSE_BUTTON_WHEEL_DOWN: "Wheel",
}
## Keys whose own name is longer than the game says it.
const SHORT_NAMES: Dictionary = {
	"Escape": "Esc",
}


## `text` with each "{name}" that `names` knows replaced by its key's name. A brace `names`
## doesn't know is left as it stands (the tests hold that every brace is known).
static func fill(text: String, names: Dictionary) -> String:
	var out: String = text
	for name: String in braces(text):
		if names.has(name):
			out = out.replace("{%s}" % name, str(names[name]))
	return out


## Every name in braces in `text`, in the order they come, each once.
static func braces(text: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var at: int = text.find("{")
	while at != -1:
		var end: int = text.find("}", at + 1)
		if end == -1:
			break
		var name: String = text.substr(at + 1, end - at - 1)
		if not out.has(name):
			out.append(name)
		at = text.find("{", end + 1)
	return out


## Whether a brace may name `name`: an action of `actions`, or a group whose actions all are.
static func is_known(name: String, actions: Array) -> bool:
	if GROUPS.has(name):
		for action: String in GROUPS[name]:
			if not actions.has(action) and not actions.has(StringName(action)):
				return false
		return true
	return actions.has(name) or actions.has(StringName(name))


## The name of each action's key, from `events_by_action` (an action -> its input events, as the
## input map lists them): the first key or mouse button it has (a pad's buttons are not named),
## and each group's ("WASD", "1-9"). An action with neither is left out.
static func names(events_by_action: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for action: Variant in events_by_action:
		var name: String = ""
		for event: Variant in events_by_action[action]:
			name = event_name(event)
			if not name.is_empty():
				break
		if not name.is_empty():
			out[String(action)] = name
	for group: String in GROUPS:
		var parts: PackedStringArray = []
		for action: String in GROUPS[group]:
			if out.has(action):
				parts.append(out[action])
		if parts.size() == (GROUPS[group] as Array).size():
			# The movement keys are one word ("WASD"); the number keys run from one to the other.
			out[group] = "".join(parts) if group == "move" else "-".join(parts)
	return out


## What `event` is called on the page: a key's own name ("Space", "Q", "Esc"), "Left click",
## "Right click" or "Wheel"; "" for anything else (a pad).
static func event_name(event: Variant) -> String:
	if event is InputEventKey:
		var key: InputEventKey = event
		var code: Key = key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode
		if code == KEY_NONE:
			return ""
		var name: String = OS.get_keycode_string(code)
		return str(SHORT_NAMES.get(name, name))
	if event is InputEventMouseButton:
		return str(MOUSE_NAMES.get((event as InputEventMouseButton).button_index, ""))
	return ""


## `topics` (the help files) in their `order`, ties by id; a new array.
static func in_order(topics: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for topic: Variant in topics:
		out.append(topic)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var first: float = float(a.get("order", 0))
		var second: float = float(b.get("order", 0))
		if first != second:
			return first < second
		return String(str(a.get("id", ""))) < String(str(b.get("id", ""))))
	return out
