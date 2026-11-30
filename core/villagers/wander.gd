class_name Wander
extends RefCounted
## How a villager who stands out of doors walks about (docs/progress/wandering-villagers-plan.md),
## pure. They keep to their patch, the cells round where they stand that the area worked out as
## it loaded (`patch()`), and walk a cell at a time, up, down, left or right, a short way by the
## shortest road through it; then they pause. Before a step they claim the next cell and keep the
## one they leave until they are in it (`held_cells()`), so nobody walks through them. A step
## into a cell the area says is blocked is not taken: the walk ends and they pause. Told to hold,
## they finish the step they are in and stand. Random numbers come from the generator given.

## How fast they walk, px a second (the hero walks at 72).
const SPEED: float = 24.0
## How long a pause lasts, in seconds, at the least and the most.
const PAUSE_MIN: float = 2.0
const PAUSE_MAX: float = 6.0
## The longest walk, in cells.
const LONGEST_WALK: int = 3
## How long they stay turned to someone who spoke to them, in seconds.
const TURNED_FOR: float = 3.0
const STEPS: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

## Where they stand when nothing has moved them: the cell the scene puts them in.
var home: Vector2i = Vector2i.ZERO
## Their place in the area, the top-left corner of a cell when they rest (as a Talkable's is).
var position: Vector2 = Vector2.ZERO
## The way they face: down (to the viewer), up, left or right.
var facing: Vector2i = Vector2i.DOWN

var _cells: Dictionary[Vector2i, bool] = {}
var _rng: RandomNumberGenerator
## The cell they stand in, or are leaving while they step.
var _from: Vector2i = Vector2i.ZERO
## The cell they are stepping into (`_from` while they rest).
var _to: Vector2i = Vector2i.ZERO
var _route: Array[Vector2i] = []
var _pause: float = 0.0
var _turned: float = 0.0


## A villager at `start`, who may walk among `cells` (`start` is always one of them).
func _init(start: Vector2i, cells: Array[Vector2i], rng: RandomNumberGenerator) -> void:
	home = start
	_rng = rng
	for cell: Vector2i in cells:
		_cells[cell] = true
	_cells[start] = true
	reset()


## Back where the scene puts them, resting, facing the viewer, with a pause before they walk.
func reset() -> void:
	_from = home
	_to = home
	position = Vector2(home * GridBody.TILE)
	facing = Vector2i.DOWN
	_route.clear()
	_turned = 0.0
	_pause = _rng.randf_range(PAUSE_MIN, PAUSE_MAX)


## The cells they may walk among.
func cells() -> Array[Vector2i]:
	return _cells.keys()


## The cell they stand in, or the one they are leaving while they step.
func cell() -> Vector2i:
	return _from


## The cells nobody else may enter: the one they stand in, and while they step the next too.
func held_cells() -> Array[Vector2i]:
	if _to == _from:
		return [_from]
	return [_from, _to]


func is_walking() -> bool:
	return _to != _from


## Moves them on by `delta` seconds. `blocked` is asked of each cell before they step into it
## (a Callable taking a Vector2i, true if they may not). While `hold` is true they finish the step
## they are in and stand. Returns whether `held_cells()` changed.
func step(delta: float, blocked: Callable, hold: bool) -> bool:
	if is_walking():
		var goal: Vector2 = Vector2(_to * GridBody.TILE)
		var offset: Vector2 = goal - position
		var stride: float = SPEED * delta
		if offset.length() > stride:
			position += offset.normalized() * stride
			return false
		position = goal
		_from = _to
		if hold or _route.is_empty():
			_route.clear()
			_pause = _rng.randf_range(PAUSE_MIN, PAUSE_MAX)
			return true
		_take_step(blocked)
		return true
	if hold:
		return false
	if _turned > 0.0:
		_turned -= delta
		return false
	_pause -= delta
	if _pause > 0.0:
		return false
	_route = _plan_walk()
	if _route.is_empty():
		_pause = _rng.randf_range(PAUSE_MIN, PAUSE_MAX)
		return false
	return _take_step(blocked)


## Turns them to face `cell` (someone who speaks to them), if they are standing; they stay
## turned a while before they walk on.
func face_toward(cell: Vector2i) -> void:
	if is_walking():
		return
	var offset: Vector2i = cell - _from
	if offset == Vector2i.ZERO:
		return
	if absi(offset.x) > absi(offset.y):
		facing = Vector2i(signi(offset.x), 0)
	else:
		facing = Vector2i(0, signi(offset.y))
	_turned = TURNED_FOR


## Whether they are turned to someone and waiting.
func is_turned() -> bool:
	return _turned > 0.0


func _take_step(blocked: Callable) -> bool:
	var next: Vector2i = _route.pop_front()
	if not _cells.has(next) or bool(blocked.call(next)):
		_route.clear()
		_pause = _rng.randf_range(PAUSE_MIN, PAUSE_MAX)
		return false
	facing = next - _from
	_to = next
	return true


## The road to a cell of the patch one to LONGEST_WALK steps away (by the patch), chosen at
## random: the cells to step into, in order. Empty if there is nowhere to go.
func _plan_walk() -> Array[Vector2i]:
	var came_from: Dictionary[Vector2i, Vector2i] = {_from: _from}
	var distance: Dictionary[Vector2i, int] = {_from: 0}
	var queue: Array[Vector2i] = [_from]
	var choices: Array[Vector2i] = []
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		if distance[at] >= LONGEST_WALK:
			continue
		for way: Vector2i in STEPS:
			var next: Vector2i = at + way
			if _cells.has(next) and not distance.has(next):
				distance[next] = distance[at] + 1
				came_from[next] = at
				queue.append(next)
				choices.append(next)
	if choices.is_empty():
		return []
	var goal: Vector2i = choices[_rng.randi_range(0, choices.size() - 1)]
	var road: Array[Vector2i] = []
	while goal != _from:
		road.push_front(goal)
		goal = came_from[goal]
	return road


## The patch of a villager who stands at `home`: the cells within `reach` of it (a square,
## `reach` cells each way), joined to it by steps up, down, left and right that `can_step`
## allows (a Callable taking the cell stepped from and the cell stepped into). `home` is always
## in it. Sorted, so the same map gives the same patch.
static func patch(home: Vector2i, reach: int, can_step: Callable) -> Array[Vector2i]:
	var seen: Dictionary[Vector2i, bool] = {home: true}
	var queue: Array[Vector2i] = [home]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		for way: Vector2i in STEPS:
			var next: Vector2i = at + way
			if seen.has(next) or absi(next.x - home.x) > reach or absi(next.y - home.y) > reach:
				continue
			if bool(can_step.call(at, next)):
				seen[next] = true
				queue.append(next)
	var out: Array[Vector2i] = seen.keys()
	out.sort()
	return out
