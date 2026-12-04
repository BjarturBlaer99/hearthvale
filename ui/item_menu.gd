class_name ItemMenu
extends Control
## The Tab menu: two lists, turned as the shop's are (left and right, or a click on a name).
## "Food" (P2d) is the food he carries, with what each gives: a click or Enter eats the line
## under the cursor and closes (the area eats it: `chosen`). "Pack" (icons, an axe and the item
## bar, step I2) is everything he carries, in the pack's order, with its count (PackList).
## Choosing a line there asks whether to drop the whole stack (the drop-and-double plan,
## 2026-12-03): "Drop Turnip x23?", Yes or No, the cursor on No; yes sends `dropped` (the area
## lays it at his feet), and Tab or Esc go back to the list. A quest's thing, a key, coins and
## a kit are never dropped: choosing one says why. Nothing on it is eaten or put in hand (what
## is in hand is chosen on the bar). It opens on Food, or on Pack when he has no food, so
## Tab always opens. Up/down and the wheel move the cursor; Tab or Esc closes without changing
## anything. The area keeps the hero still while it is open. The box shows ROWS lines: a longer
## list scrolls to keep the cursor in view, and a corner says where in the list he is. Each
## line has its item's picture beside it (ItemIconColumn).

signal chosen(item_id: StringName)
## Yes to "Drop ...?": the whole stack of `item_id` is to be laid at his feet.
signal dropped(item_id: StringName)
signal closed

const CURSOR: String = "> "
## How many lines the box has room for.
const ROWS: int = 5
## The two lists.
const FOOD: StringName = &"food"
const PACK: StringName = &"pack"
const LISTS: Array[StringName] = [FOOD, PACK]
## The two lists as their tabs (and the heading) name them.
const TAB_NAMES: Dictionary = {FOOD: "Food", PACK: "Pack"}
## What stands between the two names.
const TAB_GAP: String = "  "
const NOTHING_TO_EAT: String = "You carry nothing to eat."
const NOTHING_CARRIED: String = "You carry nothing."
## Each list's help line.
const HELP: Dictionary = {FOOD: "Click: eat   A / D: turn   Tab: close", PACK: "Click: drop   A / D: turn   Tab: close"}
## The question's help line.
const ASK_HELP: String = "Click: answer   Tab: back"
## The question's two answers, in their order.
const YES: int = 0
const NO: int = 1
const ANSWERS: PackedStringArray = ["Yes", "No"]

## The list shown (FOOD or PACK).
var list: StringName = FOOD
## The entries of the list shown (item data, in order).
var items: Array[Dictionary] = []
var selected: int = 0
## The first item shown.
var top: int = 0
## The item asked about ("Drop ...?"), or "" when no question is asked.
var asking: StringName = &""
## The answer the cursor is on while asking (YES or NO).
var answer: int = NO
## Why the line chosen can't be dropped, shown on the help line until the cursor moves ("" if
## nothing was refused).
var refusal: String = ""

@onready var _title: Label = $Panel/Title
@onready var _tabs: Label = $Panel/Tabs
@onready var _help: Label = $Panel/Help
@onready var _list: Label = $Panel/List
@onready var _icons: ItemIconColumn = $Panel/Icons
@onready var _count: Label = $Panel/Count


## "Bow (Arrows x10)", "Bombs x3", "Bread x2 (+30 energy)": an item and what it has left to
## use, or what it gives if it is food.
static func describe(item: Dictionary) -> String:
	var name_text: String = str(item.get("name", item.get("id", "?")))
	if Food.is_food(item):
		var id: StringName = StringName(str(item.get("id", "")))
		return "%s x%d (%s)" % [name_text, GameState.item_count(id), Food.gives_text(item, GameState.food_energy(id))]
	var ammo: String = Inventory.ammo_for(item)
	if ammo.is_empty():
		return name_text
	var count: int = GameState.item_count(StringName(ammo))
	if ammo == str(item.get("id", "")):
		return "%s x%d" % [name_text, count]
	var ammo_name: String = str(DataRegistry.get_item(StringName(ammo)).get("name", ammo))
	return "%s (%s x%d)" % [name_text, ammo_name, count]


## The list Tab opens on: Food if he carries any, else Pack.
static func first_list() -> StringName:
	return FOOD if not food_held().is_empty() else PACK


## The food he carries, in the order it was picked up (item data).
static func food_held() -> Array[Dictionary]:
	return Food.edible_held(GameState.inventory, DataRegistry.entries(&"items"))


## Everything he carries, in the pack's order (item data; PackList).
static func pack_held() -> Array[Dictionary]:
	return PackList.entries(GameState.inventory, DataRegistry.entries(&"items"))


## A stack of the pack as its line reads: "Stone x9", "Watering Can (Water x10)", "120 coins".
static func pack_line(item: Dictionary) -> String:
	var count: int = GameState.item_count(StringName(str(item.get("id", ""))))
	var holds: String = PackList.holds(item)
	if holds.is_empty():
		return PackList.line(item, count)
	var holds_name: String = str(DataRegistry.get_item(StringName(holds)).get("name", holds))
	return PackList.line(item, count, holds_name, GameState.item_count(StringName(holds)))


func _ready() -> void:
	hide()


## Opens on `start` (FOOD or PACK), the cursor on its first line.
func open(start: StringName = FOOD) -> void:
	list = start if LISTS.has(start) else FOOD
	selected = 0
	top = 0
	asking = &""
	refusal = ""
	show()
	_refresh()


func is_open() -> bool:
	return visible


func selected_id() -> StringName:
	if items.is_empty():
		return &""
	return StringName(str(items[selected].get("id", "")))


func move_cursor(step: int) -> void:
	if is_asking():
		answer = wrapi(answer + step, 0, ANSWERS.size())
		EventBus.sound.emit(&"menu_move")
		_refresh()
		return
	if items.is_empty():
		return
	refusal = ""
	selected = wrapi(selected + step, 0, items.size())
	EventBus.sound.emit(&"menu_move")
	_refresh()


## Turns to the other list.
func switch_list() -> void:
	list = PACK if list == FOOD else FOOD
	selected = 0
	top = 0
	asking = &""
	refusal = ""
	EventBus.sound.emit(&"menu_move")
	_refresh()


## On Food, eats the highlighted item and closes; returns its id. On Pack, asks whether to drop
## the highlighted stack (returns ""), or says why it can't be; while asking, answers with the
## answer under the cursor (yes returns the id dropped, no "").
func confirm() -> StringName:
	if is_asking():
		return _answer()
	if list == PACK:
		_ask()
		return &""
	var id: StringName = selected_id()
	if id != &"":
		EventBus.sound.emit(&"menu_select")
		chosen.emit(id)
	close()
	return id


## Whether "Drop ...?" is asked.
func is_asking() -> bool:
	return asking != &""


## The question asked ("Drop Turnip x23?"), or "" when none is.
func question_text() -> String:
	if not is_asking():
		return ""
	return PackList.drop_question(DataRegistry.get_item(asking), GameState.item_count(asking))


## Back to the list from the question, nothing dropped.
func back_to_list() -> void:
	if not is_asking():
		return
	asking = &""
	EventBus.sound.emit(&"menu_move")
	_refresh()


func _ask() -> void:
	var id: StringName = selected_id()
	if id == &"":
		return
	refusal = PackList.why_not_drop(DataRegistry.get_item(id))
	if not refusal.is_empty():
		EventBus.sound.emit(&"nope")
		_refresh()
		return
	asking = id
	answer = NO
	EventBus.sound.emit(&"menu_select")
	_refresh()


func _answer() -> StringName:
	var id: StringName = asking
	asking = &""
	if answer != YES:
		EventBus.sound.emit(&"menu_move")
		_refresh()
		return &""
	# The area takes it out of the pack and lays it at his feet; the list then reads again.
	dropped.emit(id)
	_refresh()
	return id


func close() -> void:
	if not visible:
		return
	asking = &""
	refusal = ""
	hide()
	closed.emit()


func shown_lines() -> PackedStringArray:
	return _list.text.split("\n") if visible else PackedStringArray()


## The icons of the lines shown, in order (none when it is closed).
func shown_icons() -> Array[StringName]:
	return _icons.icons.duplicate() if visible else ([] as Array[StringName])


## The heading as it reads now: the list's name.
func title_text() -> String:
	return _title.text


## The help line as it reads now.
func help_text() -> String:
	return _help.text


## "[Food]  Pack": the two lists, the one shown in brackets.
func tabs_text() -> String:
	return TAB_GAP.join(tab_parts())


## The two lists' names as they are written, the one shown in brackets.
func tab_parts() -> PackedStringArray:
	var parts: PackedStringArray = []
	for tab: StringName in LISTS:
		parts.append("[%s]" % TAB_NAMES[tab] if tab == list else " %s " % TAB_NAMES[tab])
	return parts


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if MenuInput.is_pointing(event):
		point_at(event)
		return
	if MenuInput.is_confirm(event) or event.is_action_pressed(&"use_item"):
		# A click on "Food" or "Pack" turns to that list (beside the two names, nothing: it was
		# aimed at them). A click on a line picks that line; on no line, the highlighted one.
		# On Pack a click only points.
		if is_asking():
			# A click on an answer chooses it; on neither, the highlighted one.
			point_at(event)
			confirm()
		elif MenuInput.line_under(_tabs, event, 1) != MenuPointer.NONE:
			var tab: StringName = tab_under(event)
			if tab != &"" and tab != list:
				switch_list()
		else:
			point_at(event)
			confirm()
	elif MenuInput.is_back(event):
		# Tab or Esc, as in every other list: out, and nothing changed (from the question, back
		# to the list).
		if is_asking():
			back_to_list()
		else:
			close()
	elif MenuInput.is_up(event):
		move_cursor(-1)
	elif MenuInput.is_down(event):
		move_cursor(1)
	elif event.is_action_pressed(&"move_left") or event.is_action_pressed(&"move_right"):
		if not is_asking():
			switch_list()
	else:
		return
	get_viewport().set_input_as_handled()


## Puts the cursor on the line the mouse is on in `event`, if it is on one.
func point_at(event: InputEvent) -> void:
	if is_asking():
		# The question is the first line; the answers are the two after it.
		var at: int = MenuInput.line_under(_list, event, 1 + ANSWERS.size(), ItemIconColumn.WIDTH)
		if at == MenuPointer.NONE or at == 0 or at - 1 == answer:
			return
		answer = at - 1
		EventBus.sound.emit(&"menu_move")
		_refresh()
		return
	var line: int = MenuInput.line_under(_list, event, mini(ROWS, items.size() - top), ItemIconColumn.WIDTH)
	if line == MenuPointer.NONE or top + line == selected:
		return
	refusal = ""
	selected = top + line
	EventBus.sound.emit(&"menu_move")
	_refresh()


## The list whose name the mouse is on in `event` (FOOD or PACK), or "" if it is on neither.
func tab_under(event: InputEvent) -> StringName:
	if MenuInput.line_under(_tabs, event, 1) == MenuPointer.NONE:
		return &""
	var widths: PackedFloat32Array = []
	for part_words: String in tab_parts():
		widths.append(MenuInput.width_of(_tabs, part_words))
	var x: float = (_tabs.make_input_local(event) as InputEventMouse).position.x
	var part: int = MenuPointer.part_at(x, widths, MenuInput.width_of(_tabs, TAB_GAP))
	return LISTS[part] if part != MenuPointer.NONE else &""


func _refresh() -> void:
	items = food_held() if list == FOOD else pack_held()
	selected = clampi(selected, 0, maxi(items.size() - 1, 0))
	if is_asking():
		_show_question()
		return
	top = MenuCursor.window_top(top, selected, items.size(), ROWS)
	var lines: PackedStringArray = []
	var ids: Array = []
	for i: int in range(top, mini(top + ROWS, items.size())):
		var words: String = describe(items[i]) if list == FOOD else pack_line(items[i])
		lines.append((CURSOR if i == selected else "  ") + words)
		ids.append(str(items[i].get("id", "")))
	if items.is_empty():
		lines.append(NOTHING_TO_EAT if list == FOOD else NOTHING_CARRIED)
	_title.text = TAB_NAMES[list]
	_tabs.text = tabs_text()
	_help.text = refusal if not refusal.is_empty() else HELP[list]
	_list.text = "\n".join(lines)
	_icons.show_icons(ItemIconColumn.icons_of(ids), MenuInput.line_height(_list))
	_count.text = MenuCursor.count_text(top, selected, items.size(), ROWS)


## The question in the list's place: "Drop Turnip x23?" with the item's picture, then the two
## answers.
func _show_question() -> void:
	var lines: PackedStringArray = [question_text()]
	for i: int in ANSWERS.size():
		lines.append((CURSOR if i == answer else "  ") + ANSWERS[i])
	_title.text = TAB_NAMES[list]
	_tabs.text = tabs_text()
	_help.text = ASK_HELP
	_list.text = "\n".join(lines)
	var shown: Array[StringName] = [ItemIcons.name_for(asking), &"", &""]
	_icons.show_icons(shown, MenuInput.line_height(_list))
	_count.text = ""
