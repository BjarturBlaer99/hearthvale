class_name TipBox
extends PanelFrame
## A tip (the UI plan's step 4, P1): a small framed box at the bottom left of the screen, "Tip"
## in the heading face's gold over one or two lines of words. It shows for SHOW_TIME, then fades
## over FADE_TIME, and the next may come REST_TIME after it has gone: one at a time. While the
## hero is busy (a conversation, a menu, build mode, a fall) it is out of sight and its time
## stands still, so a tip is never seen behind a list. Which tip, and when, is decided elsewhere
## (Tips.next(), AreaController): this shows what it is given. It grows faint while the hero
## stands under it, as the item bar and the quest tracker do.

## How long a tip shows whole, how long it then takes to fade, and how long after it has gone
## the next may come (s).
const SHOW_TIME: float = 8.0
const FADE_TIME: float = 0.5
const REST_TIME: float = 4.0
## How far the words stand in from the box's sides, how far the heading's top and the box's last
## line stand from its top and bottom (px), and the most its inside may be wide (px): every tip's
## two lines fit it (tests/ui/tips_test.gd), and the box stays clear of a full item bar.
const PAD: float = 5.0
const PAD_TOP: float = 4.0
const PAD_BOTTOM: float = 5.0
const WIDE_MOST: float = 204.0
## Where the box stands: this far from the screen's left side and its bottom (px; the corner
## box's 6).
const MARGIN: float = 6.0
## The words' colour (the corner box's area line) and the box's inside (the tracker's).
const WORDS_COLOR: Color = Color(0.95, 0.95, 0.9)
const BACK_ALPHA: float = 0.55
## Where the first line of words starts under the heading's top: the heading face's line.
const WORDS_TOP: float = 18.0
## The heading.
const HEADING: String = "Tip"

## The tip showing (its data entry), or {} for none.
var tip: Dictionary = {}

var _heading: Label
var _lines: Array[Label] = []
## Seconds left of the tip showing (its fade the last FADE_TIME), and of the rest after it.
var _left: float = 0.0
var _rest: float = 0.0
## Whether the hero is busy: the box is out of sight and its time stands still.
var _held: bool = false
## How faint the box is for the hero under it (1: not at all).
var _under: float = 1.0


func _init() -> void:
	name = "Tip"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = Color(0.04, 0.06, 0.08, BACK_ALPHA)
	visible = false
	_heading = Label.new()
	_heading.name = "Title"
	_heading.theme_type_variation = &"Heading"
	_heading.text = HEADING
	_heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_heading)
	for i: int in 2:
		var line: Label = Label.new()
		line.name = "Line%d" % (i + 1)
		line.add_theme_font_size_override(&"font_size", 8)
		line.add_theme_color_override(&"font_color", WORDS_COLOR)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(line)
		_lines.append(line)


## Shows `entry` (a tip from data) with its words `lines` (its keys' names put in), for its time.
func show_tip(entry: Dictionary, lines: PackedStringArray) -> void:
	tip = entry
	for i: int in _lines.size():
		_lines[i].text = lines[i] if i < lines.size() else ""
		_lines[i].visible = i < lines.size()
	_left = SHOW_TIME + FADE_TIME
	_rest = 0.0
	_fit()
	_show_now()


## Takes the tip away at once (the setting turned off), with no rest after it.
func dismiss() -> void:
	tip = {}
	_left = 0.0
	_rest = 0.0
	_show_now()


## While `held` the box is out of sight and its time stands still (the hero is busy).
func set_held(held: bool) -> void:
	if held == _held:
		return
	_held = held
	_show_now()


## Whether a tip may come now: none showing (or waiting behind a list) and the rest after the
## last one over.
func is_free() -> bool:
	return _left <= 0.0 and _rest <= 0.0


func _process(delta: float) -> void:
	if _held:
		return
	if _left > 0.0:
		_left = maxf(0.0, _left - delta)
		if _left <= 0.0:
			tip = {}
			_rest = REST_TIME
		_show_now()
	elif _rest > 0.0:
		_rest = maxf(0.0, _rest - delta)


## As wide as its widest line (or its heading), never wider than WIDE_MOST inside; as tall as
## its lines; its bottom left MARGIN from the screen's.
func _fit() -> void:
	var widest: float = AreaHud.line_width(_heading)
	var count: int = 0
	for line: Label in _lines:
		if line.visible:
			widest = maxf(widest, AreaHud.line_width(line))
			count += 1
	var inside: float = minf(widest, WIDE_MOST)
	var high: float = float(_lines[0].get_line_height())
	_heading.position = Vector2(PAD, PAD_TOP)
	_heading.size = Vector2(inside, float(_heading.get_line_height()))
	for i: int in _lines.size():
		_lines[i].position = Vector2(PAD, PAD_TOP + WORDS_TOP + float(i) * high)
		_lines[i].size = Vector2(inside, high)
	size = Vector2(inside + PAD * 2.0, PAD_TOP + WORDS_TOP + float(count) * high + PAD_BOTTOM)
	var view: Vector2 = get_viewport_rect().size if is_inside_tree() else Vector2(Settings.BASE_SIZE)
	position = Vector2(MARGIN, view.y - MARGIN - size.y)
	queue_redraw()


func _show_now() -> void:
	visible = _left > 0.0 and not _held and not tip.is_empty()
	modulate.a = clampf(_left / FADE_TIME, 0.0, 1.0) * _under


## Fades it toward ItemBar.FADED while `over` (the hero on the screen) touches it, and back.
func fade_for(over: Rect2, delta: float) -> void:
	var under: bool = visible and get_rect().intersects(over)
	_under = move_toward(_under, ItemBar.FADED if under else 1.0, ItemBar.FADE_SPEED * delta)
	if visible:
		_show_now()


## What it shows, for tests: whether it shows, the tip's id, the heading and the words.
func is_showing() -> bool:
	return visible


func shown_id() -> StringName:
	return StringName(str(tip.get("id", ""))) if visible else &""


func shown_heading() -> String:
	return _heading.text if visible else ""


func shown_lines() -> PackedStringArray:
	var out: PackedStringArray = []
	if visible:
		for line: Label in _lines:
			if line.visible:
				out.append(line.text)
	return out


## The seconds left of the tip, its fade included, and of the rest after it.
func time_left() -> float:
	return _left


func rest_left() -> float:
	return _rest
