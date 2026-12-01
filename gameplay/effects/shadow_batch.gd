class_name ShadowBatch
extends Node2D
## The soft shadows of many still things drawn by one node, in one go (the polish plan's B2):
## the overgrowth of the hero's land, the grass and the pots. Each drew its own two rings and
## then its picture, so the engine broke its batch twice a thing (about 260 of the farm's 364
## draw calls). Here every ring of every shadow is one list of triangles, in the order the things
## are drawn, and the pictures of things side by side are drawn in one batch.
## - Each thing it carries (`carry()`) says where its shadow is, if it has one now
##   (`shadow() -> [centre, radii, strength]`, the thing's own coordinates, or [] for none),
##   and asks for a redraw (`queue_redraw()`) when that changes.
## - The area adds it as the last of its children at y 0: depth-sorted with everything, it comes
##   after all that lies on the ground (every y-0 node) and before everything standing in the
##   second row of cells or lower. So it only carries things below the first row; a thing in the
##   first row draws its own shadow, as before. Nothing else is drawn between a thing's shadow and
##   its picture, so the pixels are the same.
## For show only: nothing that moves, hits or collides knows of it.

## What it carries, in the order they are drawn (by y, then by their place among their
## siblings, as the engine sorts them).
var carried: Array[Node2D] = []


func _init() -> void:
	name = "ShadowBatch"


## Whether `thing` can be carried: it stands below the first row of cells.
func can_carry(thing: Node2D) -> bool:
	return thing.position.y > position.y


## Carries the shadows of `things` (those it can): they no longer draw their own. Returns how
## many it carries.
func carry(things: Array[Node2D]) -> int:
	for thing: Node2D in things:
		if can_carry(thing) and not carried.has(thing):
			carried.append(thing)
			thing.set(&"shadow_batch", self)
			thing.tree_exiting.connect(_let_go.bind(thing))
			thing.queue_redraw()
	carried.sort_custom(_drawn_before)
	queue_redraw()
	return carried.size()


static func _drawn_before(a: Node2D, b: Node2D) -> bool:
	if a.position.y != b.position.y:
		return a.position.y < b.position.y
	return a.get_index() < b.get_index()


func _let_go(thing: Node2D) -> void:
	carried.erase(thing)
	queue_redraw()


## The triangles of every shadow carried now: [points, colours], three points a triangle, each
## ring its own fan, in the order drawn (for tests too).
func triangles() -> Array:
	var points: PackedVector2Array = []
	var colours: PackedColorArray = []
	for thing: Node2D in carried:
		if not is_instance_valid(thing) or thing.is_queued_for_deletion() or not thing.is_visible_in_tree():
			continue
		var shadow: Array = thing.call(&"shadow")
		if shadow.is_empty():
			continue
		for ring: Array in SoftShadow.rings(shadow[1], float(shadow[2])):
			# Its own outline, then moved to where it stands, as the engine moved its own.
			var outline: PackedVector2Array = SoftShadow.outline(shadow[0], ring[0])
			for i: int in outline.size():
				outline[i] += thing.position
			var colour: Color = Color(SoftShadow.COLOR, float(ring[1]))
			for i: int in range(1, outline.size() - 1):
				points.append_array([outline[0], outline[i], outline[i + 1]])
				colours.append_array([colour, colour, colour])
	return [points, colours]


func _draw() -> void:
	var made: Array = triangles()
	var points: PackedVector2Array = made[0]
	if points.is_empty():
		return
	var indices: PackedInt32Array = []
	indices.resize(points.size())
	for i: int in points.size():
		indices[i] = i
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, made[1])
