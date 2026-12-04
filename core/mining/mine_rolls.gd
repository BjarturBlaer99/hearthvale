class_name MineRolls
extends RefCounted
## The day's roll for one floor of the mine (2026-11-17, docs/TECH_DESIGN.md §27), pure: a
## floor's rocks are always in the same cells, and each day a shuffle decides which of them
## hold ore and which plain rock's place is the ladder down. The shuffle comes from three
## numbers: the save's own (so no two games are alike), the day, and the floor. So it is the
## same all day, and after a save and a load, and another one tomorrow.
## Since 2026-12-03 (the user's word: "its visible at all times") no rock stands where the
## ladder is: it is in sight from the moment he arrives, in a place he can walk to with no rock
## broken and whose rock walled nothing in (`open`), and the floor has one plain rock fewer.

## No cell: a floor with no ladder down.
const NO_CELL: Vector2i = Vector2i(-1, -1)
## The four ways a step goes (open_cells).
const SIDES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
## The 64-bit FNV prime: what seed_for() multiplies by.
const FNV_PRIME: int = 1099511628211


## Today's rocks for a floor: { "kinds": { cell: kind }, "ladder": cell }.
## `cells` are where the floor's rocks could stand (its markers); `ores` how many of them hold
## each kind of ore (kind -> count, MineRules.ores_of); the rest are `plain`. With
## `has_ladder`, the place of one plain rock is the ladder down's, and no rock stands there:
## that cell is not in "kinds" (NO_CELL if there is no ladder, or no plain place for it). It
## is the first plain place in the day's order that is in `open` (the places he can walk to
## with no rock broken; empty: all of them), or the first plain place if none is. Where the
## ladder is changes no rock of ore. With more ore than rocks, the kinds listed first get theirs.
static func roll(number: int, day: int, floor: int, cells: Array[Vector2i], ores: Dictionary, has_ladder: bool, plain: StringName = MineRules.STONE, open: Array[Vector2i] = []) -> Dictionary:
	var order: Array[Vector2i] = shuffled(number, day, floor, cells)
	var kinds: Dictionary = {}
	var next: int = 0
	for kind: Variant in ores:
		for _n: int in int(ores[kind]):
			if next >= order.size():
				break
			kinds[order[next]] = StringName(str(kind))
			next += 1
	var ladder: Vector2i = NO_CELL
	if has_ladder and next < order.size():
		ladder = order[next]
		for index: int in range(next, order.size()):
			if open.has(order[index]):
				ladder = order[index]
				break
	for index: int in range(next, order.size()):
		if order[index] != ladder:
			kinds[order[index]] = plain
	return {"kinds": kinds, "ladder": ladder}


## Which of `cells` (a floor's rock places) could be the ladder's: he can walk up to it from
## `from` on `grid` with no rock broken (it is beside ground he can reach round the rocks, on
## its own height), and its rock walls nothing in (all the open ground beside it is reached
## anyway), so the ladder never opens a way the rocks closed (floor 9's heart piece).
static func open_cells(grid: HeightGrid, cells: Array[Vector2i], from: Vector2i) -> Array[Vector2i]:
	var rocks: Dictionary = {}
	for cell: Vector2i in cells:
		rocks[cell] = true
	var seen: Dictionary = {from: true}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for side: Vector2i in SIDES:
			var next: Vector2i = cell + side
			if seen.has(next) or rocks.has(next) or not grid.in_bounds(next) or grid.is_solid(next):
				continue
			seen[next] = true
			queue.append(next)
	var out: Array[Vector2i] = []
	for cell: Vector2i in cells:
		var reached: bool = false
		var walls_in: bool = false
		for side: Vector2i in SIDES:
			var beside: Vector2i = cell + side
			if seen.has(beside):
				reached = reached or grid.height_at(beside) == grid.height_at(cell)
			elif grid.in_bounds(beside) and not grid.is_solid(beside) and not rocks.has(beside):
				walls_in = true
		if reached and not walls_in:
			out.append(cell)
	return out


## `cells` in the day's order for a floor: the same cells in any order give the same answer.
static func shuffled(number: int, day: int, floor: int, cells: Array[Vector2i]) -> Array[Vector2i]:
	var order: Array[Vector2i] = cells.duplicate()
	order.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_for(number, day, floor)
	for index: int in range(order.size() - 1, 0, -1):
		var other: int = rng.randi_range(0, index)
		var held: Vector2i = order[index]
		order[index] = order[other]
		order[other] = held
	return order


## The number a floor's shuffle starts from on a day.
## A fixed formula (FNV-1a's step over the three numbers), not the engine's hash(): that may
## change between versions of Godot, and a day's floors must not change with it (the review of
## 2026-11-23).
static func seed_for(number: int, day: int, floor: int) -> int:
	var mixed: int = number
	for part: int in [day, floor]:
		mixed = (mixed ^ part) * FNV_PRIME
	return mixed
