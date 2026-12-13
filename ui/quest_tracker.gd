class_name QuestTracker
extends PanelFrame
## The quest on the screen (the UI plan's step 2, T1): a framed box under the corner's, with the
## quest's title in gold and its pennant, then its stage's objectives, each with a drawn box,
## ticked and dimmed when done (QuestMarks). Four lines at the most (QuestTracking), no wider than
## the corner's box may be (AreaHud.BOX_MAX): a longer line ends in an ellipsis. A stage with
## nothing to do shows the title alone. It grows faint while the hero stands under it, as the
## item bar does. Which quest it shows is decided elsewhere (Quests.tracked_entry()): this only
## draws what it is given, when it is given it, and hides with no quest or with the setting off.

## How far the words stand in from the box's sides (the corner box's 5), and the gap between lines.
const PAD: float = 5.0
const LINE_GAP: float = 1.0
## The words' colours: the title in the notices' gold, the things to do as the corner's area.
const TITLE_COLOR: Color = Color(1.0, 0.86, 0.45)
const WORDS_COLOR: Color = Color(0.95, 0.95, 0.9)
## The box's inside, as the corner's.
const BACK_ALPHA: float = 0.55

## The quest shown (a QuestRunner.started_quests() entry), or {} for none.
var entry: Dictionary = {}
## Whether the player's setting lets it show (Settings' "Quest tracker").
var enabled: bool = true

var _title: Label
var _lines: Array[Label] = []
## The objectives showing, in their order (QuestTracking.objectives_shown()).
var _shown: Array[Dictionary] = []


func _init() -> void:
	name = "Tracker"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = Color(0.04, 0.06, 0.08, BACK_ALPHA)
	visible = false
	_title = _add_line(TITLE_COLOR)
	for i: int in QuestTracking.OBJECTIVE_LINES:
		_lines.append(_add_line(WORDS_COLOR))


func _add_line(tint: Color) -> Label:
	var line: Label = Label.new()
	line.add_theme_font_size_override(&"font_size", 8)
	line.add_theme_color_override(&"font_color", tint)
	line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.visible = false
	add_child(line)
	return line


## Shows `quest` (a started_quests() entry; {} for none) as it stands now.
func show_quest(quest: Dictionary) -> void:
	entry = quest
	_shown = QuestTracking.objectives_shown(entry.get("objectives", []))
	_title.text = str(entry.get("title", ""))
	for i: int in _lines.size():
		var line: Label = _lines[i]
		line.visible = i < _shown.size()
		if line.visible:
			line.text = QuestTracking.objective_words(_shown[i])
			line.add_theme_color_override(&"font_color", QuestMarks.DONE_WORDS if bool(_shown[i].get("done", false)) else WORDS_COLOR)
	_fit()
	_show_now()


## Lets the setting show or hide it.
func set_enabled(on: bool) -> void:
	enabled = on
	_show_now()


func _show_now() -> void:
	visible = enabled and not entry.is_empty()


## As wide as its widest line (with the pennant after the title and the boxes before the things to
## do), never wider than AreaHud.BOX_MAX inside; as tall as its lines.
func _fit() -> void:
	var high: float = float(_title.get_line_height())
	var widest: float = AreaHud.line_width(_title) + QuestMarks.PENNANT_ROOM
	for i: int in _shown.size():
		widest = maxf(widest, QuestMarks.INDENT + AreaHud.line_width(_lines[i]))
	var inside: float = minf(widest, AreaHud.BOX_MAX)
	_title.visible = not entry.is_empty()
	_title.position = Vector2(PAD, PAD)
	_title.size = Vector2(inside - QuestMarks.PENNANT_ROOM, high)
	for i: int in _shown.size():
		_lines[i].position = Vector2(PAD + QuestMarks.INDENT, PAD + float(i + 1) * (high + LINE_GAP))
		_lines[i].size = Vector2(inside - QuestMarks.INDENT, high)
	var count: int = 1 + _shown.size()
	size = Vector2(inside + PAD * 2.0, PAD * 2.0 + float(count) * high + float(count - 1) * LINE_GAP)
	queue_redraw()


func _draw() -> void:
	super()
	if entry.is_empty():
		return
	QuestMarks.draw_pennant(self, pennant_at())
	for i: int in _shown.size():
		QuestMarks.draw_box(self, QuestMarks.box_at(Vector2(PAD, _lines[i].position.y)), bool(_shown[i].get("done", false)))


## Where the pennant stands: after the title's words, or at the end of its room when they are cut.
func pennant_at() -> Vector2:
	return QuestMarks.pennant_at(_title.position, minf(AreaHud.line_width(_title), _title.size.x))


## Fades it toward ItemBar.FADED while `over` (the hero on the screen) touches it, and back.
func fade_for(over: Rect2, delta: float) -> void:
	var under: bool = visible and get_rect().intersects(over)
	modulate.a = move_toward(modulate.a, ItemBar.FADED if under else 1.0, ItemBar.FADE_SPEED * delta)


## What it shows, for tests: whether it shows, the title, the things to do and which are done.
func is_showing() -> bool:
	return visible


func shown_title() -> String:
	return _title.text if visible else ""


func shown_objectives() -> PackedStringArray:
	var out: PackedStringArray = []
	if visible:
		for i: int in _shown.size():
			out.append(_lines[i].text)
	return out


func shown_ticks() -> Array[bool]:
	var out: Array[bool] = []
	if visible:
		for objective: Dictionary in _shown:
			out.append(bool(objective.get("done", false)))
	return out


## The quest shown (its id), or &"".
func shown_id() -> StringName:
	return StringName(str(entry.get("id", ""))) if visible else &""
