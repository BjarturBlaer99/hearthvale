class_name Searchable
extends Node2D
## Something the old world left, to be searched (the wasteland pivot, N4; GDD §6): face it and
## interact. What it gives is rolled from its kind's table (data/searchables/<kind>.json,
## Scavenge) for this save, this day and this place, and handed over through
## GameState.search(): what a full pack can't take lies at his feet, so a search loses nothing.
## Some kinds can be searched again after some days, some never (the kind's `returns`).
## Position = the cell's top-left corner. The area calls set_area().
##
## A kind with a picture (`look`: a frame of gameplay/art/searchables.png) stands in its cell
## and fills it. A kind with none ("": part of the map, as the fallen hut is) draws nothing but
## its glint and adds no collision: its cell is whatever the map made it. Unsearched, it shows a
## small steady glint; searched, it shows its searched picture if its look has one (the trunk
## open and empty, the heap picked over), else its own picture dimmed.

const SHEET: Texture2D = preload("res://gameplay/art/searchables.png")
const SIZE: Vector2i = Vector2i(16, 16)
## How many pictures the sheet holds.
const FRAME_COUNT: int = 5
## The pictures, by a kind's `look`.
const FRAMES: Dictionary = {"trunk": 0, "heap": 2, "husk": 4}
## A look's picture once it has been searched, where it has one of its own.
const SEARCHED_FRAMES: Dictionary = {"trunk": 1, "heap": 3}
## Where a frame's top-left is drawn: on its cell, as a crate's tile is.
const DRAW_AT: Vector2 = Vector2.ZERO
## A searched thing with no searched picture of its own is dimmed by this.
const SEARCHED_TINT: Color = Color(0.72, 0.7, 0.68)
## The glint of one not yet searched: where it is in the cell, and its colours.
const GLINT_AT: Vector2 = Vector2(11, 3)
const GLINT: Color = Color("fef0b9")
const GLINT_EDGE: Color = Color(1.0, 0.94, 0.72, 0.45)

## The kind of thing it is: an id of data/searchables.
@export var kind: StringName = &"trunk"

var area_id: StringName
## What the last search here found ([{ "item", "count" }]), for the area to show; emptied by
## whoever shows it.
var last_found: Array[Dictionary] = []


func _ready() -> void:
	EventBus.day_started.connect(_on_day_started)


func set_area(id: StringName) -> void:
	area_id = id
	queue_redraw()


func cell() -> Vector2i:
	return PlayerMotor.cell_of(position + Vector2(0.5, 0.5))


func covers(at: Vector2i) -> bool:
	return at == cell()


## Its kind's data entry.
func kind_data() -> Dictionary:
	return DataRegistry.get_searchable(kind)


## Whether it has a picture of its own.
func has_picture() -> bool:
	return FRAMES.has(str(kind_data().get("look", "")))


## One with a picture stands in its cell: the area marks the cell occupied. One without is part
## of the map and changes nothing.
func occupies() -> bool:
	return has_picture()


## Whether it has nothing to give today.
func is_searched() -> bool:
	return GameState.is_searched(area_id, cell(), kind)


func prompt() -> String:
	return "" if is_searched() else Scavenge.PROMPT % Scavenge.name_of(kind_data())


## Searches it. Returns the words for the HUD: what was found, or that it has been searched.
func use() -> String:
	var data: Dictionary = kind_data()
	var shown: String = Scavenge.name_of(data)
	if is_searched():
		EventBus.sound.emit(&"nope")
		return (Scavenge.EMPTY_WORDS if Scavenge.returns(data) == Scavenge.NEVER else Scavenge.EMPTY_LATER_WORDS) % shown
	last_found = GameState.search(area_id, cell(), kind)
	EventBus.sound.emit(&"search")
	Burst.spawn(get_parent(), position + Vector2(8, 6), &"chips")
	queue_redraw()
	return Scavenge.FOUND_WORDS % [shown, GameState.found_words(last_found)]


## A morning may bring a picked-over heap back.
## The frame of the sheet it shows now, or -1 with no picture.
func shown_frame() -> int:
	var look: String = str(kind_data().get("look", ""))
	if not FRAMES.has(look):
		return -1
	return int(SEARCHED_FRAMES[look]) if is_searched() and SEARCHED_FRAMES.has(look) else int(FRAMES[look])


func _on_day_started(_day: int) -> void:
	queue_redraw()


func _draw() -> void:
	var searched: bool = is_searched()
	var look: String = str(kind_data().get("look", ""))
	if FRAMES.has(look):
		SoftShadow.draw(self, Vector2(8, 14), Vector2(7, 2))
		draw_texture_rect_region(SHEET, Rect2(DRAW_AT, Vector2(SIZE)), Rect2(Vector2(shown_frame() * SIZE.x, 0), Vector2(SIZE)),
			SEARCHED_TINT if searched and not SEARCHED_FRAMES.has(look) else Color.WHITE)
	if searched:
		return
	# A small four-pointed glint, steady: there is something here.
	draw_rect(Rect2(GLINT_AT + Vector2(-2, 0), Vector2(5, 1)), GLINT_EDGE)
	draw_rect(Rect2(GLINT_AT + Vector2(0, -2), Vector2(1, 5)), GLINT_EDGE)
	draw_rect(Rect2(GLINT_AT + Vector2(-1, 0), Vector2(3, 1)), GLINT)
	draw_rect(Rect2(GLINT_AT + Vector2(0, -1), Vector2(1, 3)), GLINT)
