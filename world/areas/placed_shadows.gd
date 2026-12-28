class_name PlacedShadows
extends Node2D
## The soft shadows of every plain thing the hero has set down (a fence, a wall, a hedge, a
## bench), drawn by one node as one list of triangles (the wasteland pivot, N7; as ShadowBatch
## draws the overgrowth's). Each drew its own two rings and then its picture, so five hundred
## things were over a thousand draw calls; here they are one.
## - PlacedThings tells it which cells of each row hold such a thing (`set_row`); only the rows
##   that changed are worked out again.
## - It is a child of the area at y 0, so it is drawn after all that lies on the ground and
##   before everything standing in the second row of cells or lower: a thing in the first row
##   keeps its own shadow (PlacedRow.own_shadows). A shadow lies inside its own cell, so no
##   picture of another row is under it.
## For show only: nothing that moves, hits or collides knows of it.

## The triangles of each row's shadows, in the area's coordinates: row -> points, and colours.
var _points: Dictionary[int, PackedVector2Array] = {}
var _colours: Dictionary[int, PackedColorArray] = {}
## How many shadows each row has.
var _counts: Dictionary[int, int] = {}
## 0, 1, 2 and so on, as long as the longest list drawn so far.
var _indices: PackedInt32Array = PackedInt32Array()

## One shadow's triangles with the cell's corner at the origin, and their colours.
static var _unit_points: PackedVector2Array = PackedVector2Array()
static var _unit_colours: PackedColorArray = PackedColorArray()


func _init() -> void:
	name = "PlacedShadows"


## The things of row `y` that have a shadow here stand in the columns `xs` (none: the row is
## empty).
func set_row(y: int, xs: PackedInt32Array) -> void:
	if xs.is_empty():
		if not _counts.has(y):
			return
		_points.erase(y)
		_colours.erase(y)
		_counts.erase(y)
		queue_redraw()
		return
	_make_unit()
	var size: Vector2 = Vector2(PlacedArt.SIZE)
	var points: PackedVector2Array = PackedVector2Array()
	var colours: PackedColorArray = PackedColorArray()
	for x: int in xs:
		points.append_array(Transform2D(0.0, Vector2(x, y) * size) * _unit_points)
		colours.append_array(_unit_colours)
	_points[y] = points
	_colours[y] = colours
	_counts[y] = xs.size()
	queue_redraw()


## How many shadows it draws.
func shadow_count() -> int:
	var count: int = 0
	for y: int in _counts:
		count += _counts[y]
	return count


## How many shadows it draws in row `y`.
func count_in_row(y: int) -> int:
	return int(_counts.get(y, 0))


static func _make_unit() -> void:
	if not _unit_points.is_empty():
		return
	for ring: Array in SoftShadow.rings(PlacedThing.SHADOW_RADII, PlacedThing.SHADOW_STRENGTH):
		var outline: PackedVector2Array = SoftShadow.outline(PlacedThing.SHADOW_AT, ring[0])
		var colour: Color = Color(SoftShadow.COLOR, float(ring[1]))
		for i: int in range(1, outline.size() - 1):
			_unit_points.append_array([outline[0], outline[i], outline[i + 1]])
			_unit_colours.append_array([colour, colour, colour])


func _draw() -> void:
	var points: PackedVector2Array = PackedVector2Array()
	var colours: PackedColorArray = PackedColorArray()
	for y: int in _points:
		points.append_array(_points[y])
		colours.append_array(_colours[y])
	if points.is_empty():
		return
	var have: int = _indices.size()
	if have < points.size():
		_indices.resize(points.size())
		for i: int in range(have, points.size()):
			_indices[i] = i
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _indices.slice(0, points.size()), points, colours)
