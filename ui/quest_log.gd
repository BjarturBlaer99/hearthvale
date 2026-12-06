class_name QuestLog
extends Control
## The quest log (pause menu, "Quests"; docs/TECH_DESIGN.md §7): every started quest, active
## ones first, then finished ones, greyed. Up and down pick one; its journal line and objectives
## show below, each objective with a drawn box, ticked when done (QuestMarks). Esc (or Back)
## returns to the pause menu. It reads the quests as they stand when opened, and works while the
## game is paused. Five lines show at a time: a longer list scrolls to keep the cursor in view,
## and the corner says where in it he is (P4d). The mouse points at a quest to read it.
## Since the UI plan's step 2 (T3, T4) it chooses the quest on the screen: a click reads a quest,
## and a second click on the quest read (or Enter on the one highlighted) shows it on the screen
## (GameState.track_quest()), with the sound of a choice. The quest on the screen has a pennant
## beside its title; a finished quest can't be chosen. A click on "Back" goes back.

signal closed

const BACK: StringName = &"back"
## How many lines of the list the box has room for.
const ROWS: int = 5
const NO_QUESTS: String = "No quests yet. The folk of Hearthvale may have work for you."
const HELP: String = "Click: read   Click again: show on screen   Esc: back"

var cursor: MenuCursor = MenuCursor.new()
## The first line shown.
var top: int = 0

## Quest id -> its entry from QuestRunner.started_quests().
var _entries: Dictionary = {}
## The quest on the screen (Quests.tracked_id()), as it stood when last looked at.
var _tracked: StringName = &""
## The quest the last click read: a click on it again shows it on the screen.
var _read: StringName = &""
## Draws the pennant and the objectives' boxes over the words (made in _ready): over the whole
## log, after the box, so it is none of the box's own parts.
var _marks: Control

@onready var _panel: Control = $Panel
@onready var _list: Label = $Panel/List
## The finished quests' lines, greyed, in the list's place: a line is on one of the two and blank
## on the other (as the workbench greys what can't be made).
@onready var _done: Label = $Panel/Done
## The quest's journal line, and under it its objectives, beside their boxes.
@onready var _detail: Label = $Panel/Detail
@onready var _objectives: Label = $Panel/Objectives
@onready var _count: Label = $Panel/Count
@onready var _help: Label = $Panel/Help


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_help.text = HELP
	_marks = Control.new()
	_marks.name = "Marks"
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_marks)
	_marks.draw.connect(_draw_marks)
	hide()


func open() -> void:
	_entries.clear()
	var options: Array[Dictionary] = []
	for entry: Dictionary in Quests.runner.started_quests():
		_entries[entry["id"]] = entry
		options.append(MenuCursor.option(entry["id"], str(entry.get("title", ""))))
	options.append(MenuCursor.option(BACK, "Back"))
	_tracked = Quests.tracked_id()
	_read = &""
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


## Enter on the line highlighted: a quest is shown on the screen, "Back" goes back.
func confirm() -> void:
	if cursor.selected_id() == BACK:
		close()
	else:
		track_selected()


## A click on line `line` of the whole list (MenuPointer.NONE: on no line, which is a click on the
## one highlighted): "Back" goes back; a quest is read, and shown on the screen if the last click
## read it already.
func click(line: int) -> void:
	if not cursor.take_click(line):
		return
	var id: StringName = cursor.selected_id()
	if id == BACK:
		close()
	elif id == _read:
		track_selected()
	else:
		_read = id
		_refresh()


## Shows the quest highlighted on the screen. False (and no sound) for a finished one.
func track_selected() -> bool:
	var id: StringName = cursor.selected_id()
	if not QuestTracking.can_track(_entries.get(id, {})) or not GameState.track_quest(id):
		return false
	EventBus.sound.emit(&"menu_select")
	_tracked = id
	_refresh()
	return true


## The lines on screen now: at most ROWS of the list, the greyed ones too.
func shown_lines() -> PackedStringArray:
	return cursor.lines().slice(top, top + ROWS) if visible else PackedStringArray()


## Which of the shown lines are greyed (a finished quest).
func greyed_lines() -> Array[bool]:
	var out: Array[bool] = []
	if visible:
		for i: int in range(top, mini(top + ROWS, cursor.options.size())):
			out.append(_is_done(cursor.options[i]["id"]))
	return out


## Every line of the list, shown or not.
func all_lines() -> PackedStringArray:
	return cursor.lines() if visible else PackedStringArray()


## What the corner says: where he is in a list longer than its box, or nothing.
func corner_text() -> String:
	return _count.text if visible else ""


## The quest's words and its objectives, a line each after them.
func shown_detail() -> String:
	if not visible:
		return ""
	return _detail.text if _objectives.text.is_empty() else "%s\n%s" % [_detail.text, _objectives.text]


## Which of the objectives showing are done (ticked).
func shown_ticks() -> Array[bool]:
	var out: Array[bool] = []
	var entry: Dictionary = _entries.get(cursor.selected_id(), {})
	if visible:
		for objective: Dictionary in entry.get("objectives", []):
			out.append(bool(objective.get("done", false)))
	return out


## The quest with the pennant (the one on the screen), or &"".
func pennant_quest() -> StringName:
	return _tracked if visible and _entries.has(_tracked) else &""


func help_text() -> String:
	return _help.text


## A quest's journal line, then its objectives, a line each (laid out as the log lays them out;
## story_days_test measures every stage of the main quest with it).
static func detail_text(entry: Dictionary) -> String:
	var lines: PackedStringArray = [str(entry.get("journal", ""))]
	for objective: Dictionary in entry.get("objectives", []):
		lines.append(QuestTracking.objective_words(objective))
	return "\n".join(lines)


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


## Puts the cursor on the line the mouse is on in `event`, if it is on one.
func point_at(event: InputEvent) -> void:
	if cursor.select(line_under(event)):
		EventBus.sound.emit(&"menu_move")
		_refresh()


func _is_done(id: StringName) -> bool:
	return (_entries.get(id, {}) as Dictionary).get("status", &"") == QuestState.COMPLETE


func _refresh() -> void:
	var lines: PackedStringArray = cursor.lines()
	top = MenuCursor.window_top(top, cursor.selected, lines.size(), ROWS)
	var bright: PackedStringArray = []
	var dim: PackedStringArray = []
	for i: int in range(top, mini(top + ROWS, lines.size())):
		var done: bool = _is_done(cursor.options[i]["id"])
		bright.append("" if done else lines[i])
		dim.append(lines[i] if done else "")
	_list.text = "\n".join(bright)
	_done.text = "\n".join(dim)
	_count.text = MenuCursor.count_text(top, cursor.selected, lines.size(), ROWS)
	var id: StringName = cursor.selected_id()
	var objectives: PackedStringArray = []
	if _entries.has(id):
		_detail.text = str(_entries[id].get("journal", ""))
		for objective: Dictionary in _entries[id].get("objectives", []):
			objectives.append(QuestTracking.objective_words(objective))
	else:
		_detail.text = NO_QUESTS if _entries.is_empty() else ""
	_objectives.text = "\n".join(objectives)
	# The objectives stand under the journal's last line, however many lines it wraps to.
	var journal_lines: int = _detail.get_line_count() if not _detail.text.is_empty() else 0
	_objectives.position.y = _detail.position.y + float(journal_lines) * MenuInput.line_height(_detail)
	_marks.queue_redraw()


## The pennant beside the quest on the screen, if its line shows, and a box before each objective.
func _draw_marks() -> void:
	if not visible:
		return
	var pitch: float = MenuInput.line_height(_list)
	var at: int = -1
	for i: int in cursor.options.size():
		if cursor.options[i]["id"] == _tracked:
			at = i
	if at >= top and at < top + ROWS:
		var line_at: Vector2 = _panel.position + _list.position + Vector2(0.0, float(at - top) * pitch)
		QuestMarks.draw_pennant(_marks, QuestMarks.pennant_at(line_at, WordBand.words_width(_list, cursor.lines()[at])))
	var ticks: Array[bool] = shown_ticks()
	for i: int in ticks.size():
		var line_at: Vector2 = _panel.position + Vector2(_detail.position.x, _objectives.position.y + float(i) * MenuInput.line_height(_objectives))
		QuestMarks.draw_box(_marks, QuestMarks.box_at(line_at), ticks[i])
