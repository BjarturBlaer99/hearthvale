class_name DugEarth
extends Node2D
## The earth the hero has dug on a map with a zone (the wasteland pivot, N6; docs/TECH_DESIGN.md
## §32), drawn over the ground as the field's soil is: each dug cell a flat patch of turned
## earth, in two kinds so a row of them isn't a pattern, with a dark rim where no dug earth lies
## beside it. GameState's Land for this map says which cells are dug. It is ground to walk on:
## it blocks nothing, changes no height, and nothing reads it but the eye. Nothing in it moves.
## A cell dug by a stroke is drawn as it was until the stroke's blow: the area holds it (hold())
## as the cell is dug and lets go at the blow (let_go()). For show only: it is dug at once.
## Whatever the map grew on a dug cell (a tuft on the Decor layer) is taken off it.

const SHEET: Texture2D = preload("res://gameplay/art/soil.png")
const CELL: Vector2i = Vector2i(16, 16)
## The patch's rim: the dug earth's own darkest brown, a pixel wide.
const RIM: Color = Color("362314")

var _area: AreaController
## The cells dug but not shown yet (a stroke's blow hasn't come).
var _held: Dictionary = {}


## Shows what is dug in `area`, and keeps in step with it (EventBus.land_changed).
func setup(area: AreaController) -> void:
	_area = area
	EventBus.land_changed.connect(_on_land_changed)
	_clear_ground()
	queue_redraw()


## Keeps drawing `cell` as it is now, whatever happens to it, until let_go().
func hold(cell: Vector2i) -> void:
	if not is_shown(cell):
		_held[cell] = true


## Draws every cell as it is again.
func let_go() -> void:
	_held.clear()
	_clear_ground()
	queue_redraw()


## Whether `cell` is drawn as dug earth now.
func is_shown(cell: Vector2i) -> bool:
	return _area != null and not _held.has(cell) and GameState.is_dug(_area.area_id, cell)


## The cells drawn as dug earth now, row by row.
func shown_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if _area == null:
		return out
	var land: Land = GameState.land_of(_area.area_id)
	if land == null:
		return out
	for cell: Vector2i in land.dug_cells():
		if not _held.has(cell):
			out.append(cell)
	return out


## The picture a dug cell shows: one of two, by its place.
static func frame_for(cell: Vector2i) -> StringName:
	return &"dug_b" if (cell.x * 5 + cell.y * 11) % 3 == 0 else &"dug"


## The sides of `cell` drawn with a rim: those with no dug earth shown beside them.
func rim_sides(cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if not is_shown(cell + side):
			out.append(side)
	return out


func _on_land_changed(area: StringName) -> void:
	if _area == null or area != _area.area_id:
		return
	_clear_ground()
	queue_redraw()


## Takes what the map grew on the dug cells shown off the Decor layer: it is turned earth. For
## show: those tiles block nothing (a zone cell is open ground).
func _clear_ground() -> void:
	var decor: TileMapLayer = _area.get_node_or_null(^"Decor") as TileMapLayer if _area != null else null
	if decor == null:
		return
	for cell: Vector2i in shown_cells():
		decor.erase_cell(cell)


func _draw() -> void:
	var cells: Array[Vector2i] = shown_cells()
	for cell: Vector2i in cells:
		SpriteSheet.draw(self, SHEET, FarmPlot.FRAMES[frame_for(cell)], CELL, Vector2(cell * CELL))
	for cell: Vector2i in cells:
		var at: Vector2 = Vector2(cell * CELL)
		for side: Vector2i in rim_sides(cell):
			match side:
				Vector2i.UP:
					draw_rect(Rect2(at.x, at.y, CELL.x, 1.0), RIM)
				Vector2i.DOWN:
					draw_rect(Rect2(at.x, at.y + CELL.y - 1.0, CELL.x, 1.0), RIM)
				Vector2i.LEFT:
					draw_rect(Rect2(at.x, at.y, 1.0, CELL.y), RIM)
				Vector2i.RIGHT:
					draw_rect(Rect2(at.x + CELL.x - 1.0, at.y, 1.0, CELL.y), RIM)
