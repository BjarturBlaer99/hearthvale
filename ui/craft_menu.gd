class_name CraftMenu
extends Control
## The workbench's list (crafting, 2026-11-17, docs/TECH_DESIGN.md §28): the recipes he knows,
## what the one under the cursor needs beside what he has ("Stone 12 of 20"), and the ones he
## can't make now greyed out. Up and down (or the wheel) move the cursor; a click or Enter makes
## the thing under it; Tab or Esc leaves. The mouse points: at a line to put the cursor there.
## The list has tabs, as Tilda's counter has (the Homestead, phase 2): "Make", the list as it
## always was, and "Place", what is made to be set down on his land. Left and right turn from
## one to the other, and so does a click on a tab's name. Phase 3 adds "Build": the plans of the
## buildings, each with its materials and coins (a plan bought is a kit in the pack), and the
## upgrades.
## It stays open for as many things as he likes, and a line says what was made, or why not.
## Crafting (pure) says what is known and what is missing; GameState makes it. The area opens it
## and keeps the hero still while it is open.

signal closed

const CURSOR: String = "> "
## How many recipes the box has room for.
const ROWS: int = 6
const TITLE: String = "Workbench"
const NOTHING_WORDS: String = "You know nothing to make yet."
## The heading over what the thing under the cursor needs: each need has a line of its own.
const NEEDS_WORDS: String = "Needs:"
## The tabs as they are named, and what stands between the names.
const TAB_NAMES: Dictionary = {Crafting.TAB_MAKE: "Make", Crafting.TAB_PLACE: "Place", Crafting.TAB_BUILD: "Build"}
## What buying a plan, and an upgrade, is announced with.
const KIT_WORDS: String = "Bought: %s. Set it down in build mode."
const UPGRADE_WORDS: String = "Bought: %s. It is finished tomorrow."
const TAB_GAP: String = "  "

var selected: int = 0
## The first entry shown.
var top: int = 0
## The tab he is looking at (Crafting.TABS).
var tab: String = Crafting.TAB_MAKE

@onready var _title: Label = $Panel/Title
@onready var _tabs: Label = $Panel/Tabs
## Two lists in the same place: what he can make now, and (greyed) what he can't. A line is on
## one of them and blank on the other.
@onready var _list: Label = $Panel/List
@onready var _dim: Label = $Panel/ListDim
## What the thing under the cursor needs, on two labels in the same place as the two lists are
## (the UI plan's U4): the lines he has in the plain colour, and those he is short of in the
## refused red (AreaHud.BUILD_REFUSED). A line is on one of them and blank on the other.
@onready var _needs: Label = $Panel/Needs
@onready var _short: Label = $Panel/NeedsShort
@onready var _note: Label = $Panel/Note
@onready var _count: Label = $Panel/Count


func _ready() -> void:
	hide()


## Opens the list on its first tab, "Make".
func open() -> void:
	tab = Crafting.TAB_MAKE
	selected = 0
	top = 0
	_note.text = ""
	show()
	_refresh()


func is_open() -> bool:
	return visible


## The recipes on the list: what the workbench makes that he knows, of the tab he is looking
## at, in their order.
func entries() -> Array[Dictionary]:
	return Crafting.of_tab(GameState.known_crafts(Crafting.WORKBENCH), tab)


## Turns to the next tab, round and round (`step` -1: the one before).
func switch_tab(step: int = 1) -> void:
	show_tab(Crafting.TABS[wrapi(Crafting.TABS.find(tab) + step, 0, Crafting.TABS.size())])


## Turns to `to` (one of Crafting.TABS). Returns whether the tab changed.
func show_tab(to: String) -> bool:
	if to == tab or not Crafting.TABS.has(to):
		return false
	tab = to
	selected = 0
	top = 0
	_note.text = ""
	EventBus.sound.emit(&"menu_move")
	_refresh()
	return true


## "[Make]   Place": the tabs, the one shown in brackets.
func tabs_text() -> String:
	return TAB_GAP.join(tab_parts())


## The tabs' names as they are written, the one shown in brackets.
func tab_parts() -> PackedStringArray:
	var parts: PackedStringArray = []
	for name_of_tab: String in Crafting.TABS:
		parts.append("[%s]" % TAB_NAMES[name_of_tab] if name_of_tab == tab else " %s " % TAB_NAMES[name_of_tab])
	return parts


## The tab whose name the mouse is on in `event`, or "" if it is on none.
func tab_under(event: InputEvent) -> String:
	if MenuInput.line_under(_tabs, event, 1) == MenuPointer.NONE:
		return ""
	var widths: PackedFloat32Array = []
	for part_words: String in tab_parts():
		widths.append(MenuInput.width_of(_tabs, part_words))
	var x: float = (_tabs.make_input_local(event) as InputEventMouse).position.x
	var part: int = MenuPointer.part_at(x, widths, MenuInput.width_of(_tabs, TAB_GAP))
	return Crafting.TABS[part] if part != MenuPointer.NONE else ""


## Whether entry `index` can be made now.
func can_make(index: int) -> bool:
	var list: Array[Dictionary] = entries()
	return index >= 0 and index < list.size() and GameState.why_not_craft(list[index]).is_empty()


func move_cursor(step: int) -> void:
	var count: int = entries().size()
	if count == 0:
		return
	selected = wrapi(selected + step, 0, count)
	_note.text = ""
	EventBus.sound.emit(&"menu_move")
	_refresh()


## Makes the thing under the cursor. Returns whether it was made; the note says what was made,
## or why not.
func confirm() -> bool:
	var list: Array[Dictionary] = entries()
	if list.is_empty():
		return false
	var recipe: Dictionary = list[clampi(selected, 0, list.size() - 1)]
	var words: String = Crafting.name_of(recipe, _names())
	var why_not: String = GameState.craft(StringName(str(recipe["id"])))
	if why_not.is_empty():
		EventBus.sound.emit(&"craft")
		_note.text = Crafting.MADE_WORDS % words
		if not Crafting.upgrade_made(recipe).is_empty():
			_note.text = UPGRADE_WORDS % words
		elif Buildings.is_kit(DataRegistry.get_item(StringName(Crafting.item_made(recipe)))):
			_note.text = KIT_WORDS % str(DataRegistry.get_item(StringName(Crafting.item_made(recipe))).get("name", words))
	else:
		EventBus.sound.emit(&"nope")
		_note.text = why_not
	_refresh()
	return why_not.is_empty()


func close() -> void:
	if not visible:
		return
	hide()
	closed.emit()


## The lines of the list as they read, whichever of the two lists each is on.
func shown_lines() -> PackedStringArray:
	if not visible:
		return PackedStringArray()
	var bright: PackedStringArray = _list.text.split("\n")
	var grey: PackedStringArray = _dim.text.split("\n")
	var out: PackedStringArray = []
	for index: int in bright.size():
		out.append(bright[index] if not bright[index].is_empty() else (grey[index] if index < grey.size() else ""))
	return out


## The lines of the bright list alone: a line he can't make now is blank here, since it is on
## the dim list (the two are drawn in the same place).
func bright_lines() -> PackedStringArray:
	return _list.text.split("\n") if visible else PackedStringArray()


## Which of the shown lines are greyed out (true: it can't be made now).
func greyed_lines() -> Array[bool]:
	var out: Array[bool] = []
	if not visible:
		return out
	for line: String in _dim.text.split("\n"):
		out.append(not line.is_empty())
	return out


## What the thing under the cursor needs, beside what he has: "Stone 12 of 20".
func need_lines() -> PackedStringArray:
	var list: Array[Dictionary] = entries()
	if list.is_empty():
		return PackedStringArray()
	return Crafting.need_lines(list[clampi(selected, 0, list.size() - 1)], func(item_id: String) -> int: return GameState.item_count(StringName(item_id)), _names())


## Which of need_lines() he is short of (true: shown in red), in their order.
func short_flags() -> Array[bool]:
	var list: Array[Dictionary] = entries()
	if list.is_empty():
		return []
	return Crafting.short_of(list[clampi(selected, 0, list.size() - 1)], func(item_id: String) -> int: return GameState.item_count(StringName(item_id)))


## The lines of what the thing under the cursor needs that he is short of, as they read in red.
func short_lines() -> PackedStringArray:
	var out: PackedStringArray = []
	if not visible:
		return out
	for line: String in _short.text.split("\n"):
		if not line.is_empty():
			out.append(line)
	return out


## The heading and every line of need, as they read, whichever label each is on.
func needs_text() -> String:
	var plain: PackedStringArray = _needs.text.split("\n")
	var red: PackedStringArray = _short.text.split("\n")
	var out: PackedStringArray = []
	for index: int in plain.size():
		out.append(plain[index] if not plain[index].is_empty() or index >= red.size() else red[index])
	return "\n".join(out) if not _needs.text.is_empty() else ""


func note_text() -> String:
	return _note.text


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if MenuInput.is_pointing(event):
		point_at(event)
		return
	if MenuInput.is_confirm(event):
		# A click on a tab's name turns to it; a click on a line makes that thing; on neither,
		# the thing under the cursor. (A click beside the names does nothing: it was aimed at
		# them.)
		if MenuInput.line_under(_tabs, event, 1) != MenuPointer.NONE:
			show_tab(tab_under(event))
		else:
			point_at(event)
			confirm()
	elif MenuInput.is_back(event):
		close()
	elif MenuInput.is_up(event):
		move_cursor(-1)
	elif MenuInput.is_down(event):
		move_cursor(1)
	elif event.is_action_pressed(&"move_left"):
		switch_tab(-1)
	elif event.is_action_pressed(&"move_right"):
		switch_tab(1)
	else:
		return
	get_viewport().set_input_as_handled()


## Puts the cursor on the line the mouse is on in `event`, if it is on one.
func point_at(event: InputEvent) -> void:
	var line: int = MenuInput.line_under(_list, event, mini(ROWS, entries().size() - top))
	if line == MenuPointer.NONE or top + line == selected:
		return
	selected = top + line
	_note.text = ""
	EventBus.sound.emit(&"menu_move")
	_refresh()


## The names of what a recipe needs and makes: each item's, and "Coins" for coins.
func _names() -> Dictionary:
	return GameState.need_names()


func _refresh() -> void:
	var list: Array[Dictionary] = entries()
	var names: Dictionary = _names()
	selected = clampi(selected, 0, maxi(list.size() - 1, 0))
	top = MenuCursor.window_top(top, selected, list.size(), ROWS)
	var bright: PackedStringArray = []
	var grey: PackedStringArray = []
	for i: int in range(top, mini(top + ROWS, list.size())):
		var words: String = (CURSOR if i == selected else "  ") + Crafting.name_of(list[i], names)
		var able: bool = GameState.why_not_craft(list[i]).is_empty()
		bright.append(words if able else "")
		grey.append("" if able else words)
	if list.is_empty():
		bright.append(NOTHING_WORDS)
		grey.append("")
	_title.text = TITLE
	_tabs.text = tabs_text()
	_list.text = "\n".join(bright)
	_dim.text = "\n".join(grey)
	var plain: PackedStringArray = [NEEDS_WORDS]
	var red: PackedStringArray = [""]
	var lines: PackedStringArray = need_lines()
	var short: Array[bool] = short_flags()
	for index: int in lines.size():
		plain.append("" if short[index] else lines[index])
		red.append(lines[index] if short[index] else "")
	_needs.text = "\n".join(plain) if not list.is_empty() else ""
	_short.text = "\n".join(red) if not list.is_empty() else ""
	_count.text = MenuCursor.count_text(top, selected, list.size(), ROWS)
