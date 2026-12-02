class_name JumpWatch
extends RefCounted
## Physics interpolation (the polish plan's step C, P8): the engine draws what moves in the
## physics step between its last two places, so the 120 Hz and 75 Hz screens show smooth motion.
## Something put somewhere new in one go (a respawn, a climb out of a pit, a monster sent home) must
## say so, or it would be drawn sliding there across a step. A node keeps one JumpWatch and moves
## by it: it tells the engine whenever its GridBody was placed (GridBody.places) since the last
## look, or, for a node with no body (a light, a reflection), whenever it moves further than JUMP.
## For show only: nothing in the physics changes.

## Further than this in one move (px) is a jump: more than anything walks, runs, is knocked or
## lunges in one physics step (a cell).
const JUMP: float = 16.0

## How many times it has told the engine (for tests).
var resets: int = 0

## The body's `places` at the last look (-1: never looked).
var _places_seen: int = -1


## Moves `node` to `body`'s position; if the body was placed since the last look, the node is
## drawn there at once. Returns whether it was.
func follow(node: Node2D, body: GridBody) -> bool:
	node.position = body.position
	if body.places == _places_seen:
		return false
	_places_seen = body.places
	return _reset(node)


## Moves `node` to `to`; a move further than JUMP is drawn there at once. Returns whether it was.
func move(node: Node2D, to: Vector2) -> bool:
	var far: bool = node.position.distance_to(to) > JUMP
	node.position = to
	return _reset(node) if far else false


## Tells the engine that `node` is where it is now, with no slide from where it was.
func _reset(node: Node2D) -> bool:
	resets += 1
	if node.is_inside_tree():
		node.reset_physics_interpolation()
	return true
