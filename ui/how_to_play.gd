class_name HowToPlay
extends Control
## The How to play page (pause menu, "How to play"; the UI plan's step 3, H2): the topics above
## the rule, the chosen topic's words below it, as the quest log is laid out. The topics are data
## (data/help, HelpText): their words name keys by action, filled in from the input map as the
## page opens. Up and down (the wheel too) pick a topic; the mouse points at one to read it; a
## click on "Back", Tab or Esc returns to the pause menu. Five lines show at a time: the list
## scrolls to keep the cursor in view (MenuCursor.window_top()), and the corner says where in it
## he is. It works while the game is paused.

signal closed

const BACK: StringName = &"back"
## How many lines of the list the box has room for.
const ROWS: int = 5
const HELP: String = "Click: read   Esc: back"

var cursor: MenuCursor = MenuCursor.new()
## The first line shown.
var top: int = 0

## Topic id -> its words, filled in (HelpText.fill()) as the page opened.
var _words: Dictionary = {}

@onready var _list: Label = $Panel/List
@onready var _detail: Label = $Panel/Detail
@onready var _count: Label = $Panel/Count
@onready var _help: Label = $Panel/Help


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_help.text = HELP
	hide()


## Opens on the first topic, its words filled in with the keys as the input map has them now.
func open() -> void:
	var names: Dictionary = key_names()
	_words.clear()
	var options: Array[Dictionary] = []
	for topic: Dictionary in HelpText.in_order(DataRegistry.entries(&"help")):
		var id: StringName = StringName(str(topic["id"]))
		_words[id] = HelpText.fill(str(topic.get("text", "")), names)
		options.append(MenuCursor.option(id, str(topic.get("title", ""))))
	options.append(MenuCursor.option(BACK, "Back"))
	cursor.set_options(options)
	top = 0
	show()
	_refresh()


func is_open() -> bool:
	return visible


func close() -> void:
	if not visible:
		return
	hide()
	closed.emit()


func move_cursor(step: int) -> void:
	EventBus.sound.emit(&"menu_move")
	cursor.move(step)
	_refresh()


## Enter on the line highlighted: "Back" goes back; a topic is being read already.
func confirm() -> void:
	if cursor.selected_id() == BACK:
		close()


## A click on line `line` of the whole list (MenuPointer.NONE: on no line, which is a click on the
## one highlighted): "Back" goes back, a topic is read.
func click(line: int) -> void:
	if not cursor.take_click(line):
		return
	if cursor.selected_id() == BACK:
		close()
	else:
		_refresh()


## The lines on screen now: at most ROWS of the list.
func shown_lines() -> PackedStringArray:
	return cursor.lines().slice(top, top + ROWS) if visible else PackedStringArray()


## Every line of the list, shown or not.
func all_lines() -> PackedStringArray:
	return cursor.lines() if visible else PackedStringArray()


## What the corner says: where he is in a list longer than its box, or nothing.
func corner_text() -> String:
	return _count.text if visible else ""


## The words of the topic highlighted (nothing on "Back").
func shown_words() -> String:
	return _detail.text if visible else ""


func help_text() -> String:
	return _help.text


## The name of each action's key as the input map has it now (HelpText.names()).
static func key_names() -> Dictionary:
	var events: Dictionary = {}
	for action: StringName in InputMap.get_actions():
		events[action] = InputMap.action_get_events(action)
	return HelpText.names(events)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var viewport: Viewport = get_viewport()
	if MenuInput.is_pointing(event):
		point_at(event)
		return
	if MenuInput.is_up(event):
		move_cursor(-1)
	elif MenuInput.is_down(event):
		move_cursor(1)
	elif MenuInput.is_back(event):
		close()
	elif MenuInput.is_confirm(event):
		if event is InputEventMouseButton:
			click(line_under(event))
		else:
			confirm()
	else:
		return
	viewport.set_input_as_handled()


## Which line of the whole list the mouse is on in `event` (the list shows ROWS of them from
## `top`), or MenuPointer.NONE.
func line_under(event: InputEvent) -> int:
	var line: int = MenuInput.line_under(_list, event, mini(ROWS, cursor.options.size() - top))
	return line if line == MenuPointer.NONE else top + line


## Puts the cursor on the line the mouse is on in `event`, if it is on one: its words show.
func point_at(event: InputEvent) -> void:
	if cursor.select(line_under(event)):
		EventBus.sound.emit(&"menu_move")
		_refresh()


func _refresh() -> void:
	var lines: PackedStringArray = cursor.lines()
	top = MenuCursor.window_top(top, cursor.selected, lines.size(), ROWS)
	_list.text = "\n".join(lines.slice(top, top + ROWS))
	_count.text = MenuCursor.count_text(top, cursor.selected, lines.size(), ROWS)
	_detail.text = str(_words.get(cursor.selected_id(), ""))
