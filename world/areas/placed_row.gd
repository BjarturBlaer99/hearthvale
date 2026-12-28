class_name PlacedRow
extends Node2D
## One row of cells of what the hero has set down, drawn by one node (the wasteland pivot, N7;
## docs/TECH_DESIGN.md §30): PlacedThings hands it what to draw and it draws it, pictures first
## and then rims, so the engine draws a whole row in a batch or two however many things stand
## in it. A row of standing things sits in the area's Interactables at the top of its row of
## cells, where each thing's own node used to be, so the hero walks before it and behind it as
## he did; a row of lying things is a child of PlacedThings, flat on the ground.
## It knows nothing of what a thing is. For show only: nothing that moves, hits or collides
## knows of it.

## What it draws, in order: [frame (PlacedArt), mirrored, the cell's column].
var pieces: Array = []
## The columns of the things whose shadow it draws itself, before their pictures (the first
## row's: PlacedShadows draws the others').
var own_shadows: PackedInt32Array = PackedInt32Array()
## Rims drawn over the pictures, in its own coordinates (what lies: PlacedThings.RIM).
var rims: Array[Rect2] = []


## Shows these pieces, shadows and rims in place of what it showed.
func show_row(new_pieces: Array, shadows: PackedInt32Array = PackedInt32Array(), new_rims: Array[Rect2] = []) -> void:
	pieces = new_pieces
	own_shadows = shadows
	rims = new_rims
	queue_redraw()


## The frames drawn in column `x`, in order: [frame, mirrored] each (for tests).
func pieces_at(x: int) -> Array:
	var out: Array = []
	for piece: Array in pieces:
		if int(piece[2]) == x:
			out.append([piece[0], piece[1]])
	return out


func _draw() -> void:
	var size: float = float(PlacedArt.SIZE.x)
	for x: int in own_shadows:
		SoftShadow.draw(self, Vector2(x * size, 0.0) + PlacedThing.SHADOW_AT, PlacedThing.SHADOW_RADII, PlacedThing.SHADOW_STRENGTH)
	for piece: Array in pieces:
		PlacedArt.draw(self, piece[0], Vector2(int(piece[2]) * size, 0.0), piece[1])
	for rim: Rect2 in rims:
		draw_rect(rim, PlacedThings.RIM)
