class_name HulkArt
extends RefCounted
## The great hulks' pictures (the wasteland pivot, N8): dead ironwork taller and wider than a
## cell, that the hero walks behind. Each look has a picture, and a footprint in cells: how many
## cells wide and deep it stands on the ground. The map makes those cells solid; this only says
## where the picture is drawn. Pure: Hulk draws it, tests and tools ask it.
##
## Seven looks are frames of one sheet (world/tiles/hulks.png, 48 by 48 each, a hulk's lowest
## pixels on row 46); the Great Plough is a picture of its own (world/tiles/great_plough.png).

const SHEET_PATH: String = "res://world/tiles/hulks.png"
const PLOUGH_PATH: String = "res://world/tiles/great_plough.png"
const FRAME: Vector2i = Vector2i(48, 48)
const PLOUGH: StringName = &"great_plough"
const PLOUGH_SIZE: Vector2i = Vector2i(128, 72)
## The looks of the sheet, in the order their frames stand.
const FRAMES: Dictionary = {
	&"digging_wheel": 0, &"great_gear": 1, &"split_boiler": 2, &"crane": 3,
	&"water_tower": 4, &"tank": 5, &"stack_boiler": 6,
}
## How many cells wide and deep each look stands on the ground.
const FOOTPRINT: Dictionary = {
	&"great_plough": Vector2i(8, 2), &"digging_wheel": Vector2i(3, 1), &"great_gear": Vector2i(2, 1),
	&"split_boiler": Vector2i(2, 1), &"crane": Vector2i(2, 1), &"water_tower": Vector2i(2, 1),
	&"tank": Vector2i(2, 1), &"stack_boiler": Vector2i(2, 1),
}
const CELL: int = 16


## Every look, the sheet's first and the Great Plough last.
static func looks() -> Array[StringName]:
	var out: Array[StringName] = []
	for look: StringName in FRAMES:
		out.append(look)
	out.append(PLOUGH)
	return out


static func is_look(look: StringName) -> bool:
	return FOOTPRINT.has(look)


## The PNG a look is drawn from.
static func texture_path(look: StringName) -> String:
	return PLOUGH_PATH if look == PLOUGH else SHEET_PATH


## The part of its PNG a look is.
static func region(look: StringName) -> Rect2:
	if look == PLOUGH:
		return Rect2(Vector2.ZERO, PLOUGH_SIZE)
	return Rect2(Vector2(int(FRAMES.get(look, 0)) * FRAME.x, 0), FRAME)


## How many cells wide and deep a look stands (one cell for a look nobody knows).
static func footprint(look: StringName) -> Vector2i:
	return FOOTPRINT.get(look, Vector2i.ONE)


## Where a look's picture is drawn, from the top-left corner of the bottom-left cell of its
## footprint: centred over the footprint's width, its last row on the cell's last row.
static func draw_offset(look: StringName) -> Vector2:
	var size: Vector2 = region(look).size
	return Vector2((footprint(look).x * CELL - size.x) / 2.0, CELL - size.y)


## The cells a look stands on with the bottom-left cell of its footprint at `at`.
static func cells(look: StringName, at: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var foot: Vector2i = footprint(look)
	for dy: int in foot.y:
		for dx: int in foot.x:
			out.append(at + Vector2i(dx, -dy))
	return out
