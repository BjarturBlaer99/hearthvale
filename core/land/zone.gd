class_name Zone
extends RefCounted
## The cells of one map where the hero may change the ground (the wasteland pivot, N6;
## docs/TECH_DESIGN.md §32), pure: a mask, a cell in it or not. In N6 a cell of the zone can be
## dug; N7 lets him build there. What stands on a map to be cleared need not be in it.
## A zone is laid in the map's sketch (tools/greybox/build_maps.gd, "zone") and kept in the scene
## as rows of text, a row for each row of cells and a letter for each cell (`AreaController.
## zone_rows`): IN for a cell of the zone, anything else for one that is not. It is never shown
## on the screen and has no name there.
## The promise a zone keeps (tests/world/zones_test.gd): were every cell of it walled up, each
## way into the map would still reach every other, and everything a quest or a day needs.

## The letter of a zone cell in a row, and of any other cell.
const IN: String = "#"
const OUT: String = "."

var _cells: Dictionary = {}
var _size: Vector2i = Vector2i.ZERO


## The zone `rows` lay: a row of text for each row of cells.
static func from_rows(rows: PackedStringArray) -> Zone:
	var zone: Zone = Zone.new()
	for y: int in rows.size():
		var row: String = rows[y]
		zone._size = Vector2i(maxi(zone._size.x, row.length()), y + 1)
		for x: int in row.length():
			if row[x] == IN:
				zone._cells[Vector2i(x, y)] = true
	return zone


## The rows of text that lay `cells` on a map of `size` cells (what the baker writes).
static func rows_of(cells: Array[Vector2i], size: Vector2i) -> PackedStringArray:
	var held: Dictionary = {}
	for cell: Vector2i in cells:
		held[cell] = true
	var rows: PackedStringArray = []
	for y: int in size.y:
		var row: String = ""
		for x: int in size.x:
			row += IN if held.has(Vector2i(x, y)) else OUT
		rows.append(row)
	return rows


## Whether `cell` is in the zone.
func has(cell: Vector2i) -> bool:
	return _cells.has(cell)


## Whether the map has no zone at all.
func is_empty() -> bool:
	return _cells.is_empty()


## How many cells the zone has.
func count() -> int:
	return _cells.size()


## The cells of the zone, row by row.
func cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for cell: Vector2i in _cells:
		out.append(cell)
	out.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return out


## How many cells wide and tall the rows were.
func size() -> Vector2i:
	return _size
