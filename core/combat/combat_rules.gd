class_name CombatRules
extends RefCounted
## Pure combat geometry and rules (docs/TECH_DESIGN.md §4). Hitboxes and hurtboxes are circles;
## the sword's hitbox is a slice of a circle pointing the way the hero faces.

## The sword's length from the grip to the point (px), and the swing's width. Since the sword
## plan's step 2 (2026-12-01, the user's "Match the blade") the hit is the drawn blade: a slice
## of this radius centred on the paw that holds it (SwordReach), not on his feet. (The reach was
## 20 from his feet until 2026-11-25, then 28.)
const SWORD_LENGTH: float = 20.0
const SWORD_ARC_DEGREES: float = 120.0
## How finely clear_between() walks its line (px): well under a cell, so no cell is stepped over.
const LINE_STEP: float = 2.0
## How far into a blocking cell a line may pass and still be let by as a graze (px).
const GRAZE: float = 3.0
## Used when a weapon's data leaves a stat out. A `length` of 0 is "the attack's own reach" (the
## swords' 20), and `effort` is what each attack's energy is multiplied by (N9).
const DEFAULT_WEAPON_STATS: Dictionary = {"damage": 1, "knockback": 0.0, "cooldown": 0.3, "length": 0.0, "effort": 1.0}


static func circles_touch(a: Vector2, a_radius: float, b: Vector2, b_radius: float) -> bool:
	return a.distance_to(b) < a_radius + b_radius


## Whether a target circle is touched by the slice of a circle around `origin` (radius `reach`)
## that points along `facing` and spans `arc` radians: its centre in the slice, or its circle
## over one of the slice's straight edges (the sword plan, step 2: with the slice centred on the
## paw, a narrow arc held forward would otherwise pass over a target right before him whose
## body it plainly touches). A target over the origin always counts.
static func in_arc(origin: Vector2, facing: Vector2, arc: float, reach: float, target: Vector2, target_radius: float) -> bool:
	var offset: Vector2 = target - origin
	var distance: float = offset.length()
	if distance - target_radius > reach:
		return false
	if distance <= target_radius or facing.is_zero_approx() or arc >= TAU:
		return true
	if absf(facing.angle_to(offset)) <= arc / 2.0:
		return true
	for side: float in [-1.0, 1.0]:
		var edge: Vector2 = facing.normalized().rotated(side * arc / 2.0)
		if offset.distance_to(edge * clampf(offset.dot(edge), 0.0, reach)) <= target_radius:
			return true
	return false


## Whether a blow from `from` reaches `to` with nothing in the way: no cell on the straight line
## between them, leaving out the cells at either end, is one `blocks` (a Callable(cell) -> bool)
## says stops it. A line that only grazes a blocking cell, within GRAZE px of an edge with open
## ground (or either end's cell) across it, is let by: a blow at something diagonally beside him
## isn't stopped by a wall's corner, but the seam between two walls lets nothing through. A sword
## stops at a wall as an arrow does (2026-11-25).
static func clear_between(from: Vector2, to: Vector2, blocks: Callable) -> bool:
	var first: Vector2i = GridBody.cell_of(from)
	var last: Vector2i = GridBody.cell_of(to)
	var stops: Callable = func(cell: Vector2i) -> bool:
		return cell != first and cell != last and bool(blocks.call(cell))
	var steps: int = ceili(from.distance_to(to) / LINE_STEP)
	for i: int in range(1, steps):
		var point: Vector2 = from.lerp(to, float(i) / float(steps))
		var cell: Vector2i = GridBody.cell_of(point)
		if not stops.call(cell):
			continue
		var inside: Vector2 = point - Vector2(cell) * GridBody.TILE
		var grazed: bool = (inside.x < GRAZE and not stops.call(cell + Vector2i.LEFT)) \
				or (GridBody.TILE - inside.x < GRAZE and not stops.call(cell + Vector2i.RIGHT)) \
				or (inside.y < GRAZE and not stops.call(cell + Vector2i.UP)) \
				or (GridBody.TILE - inside.y < GRAZE and not stops.call(cell + Vector2i.DOWN))
		if not grazed:
			return false
	return true


## Knockback for something at `target` hit from `source`: `distance` px straight away from the
## source, or along `fallback` when they're in the same spot.
static func push(source: Vector2, target: Vector2, distance: float, fallback: Vector2 = Vector2.DOWN) -> Vector2:
	var away: Vector2 = target - source
	if away.is_zero_approx():
		away = fallback
	return away.normalized() * distance if not away.is_zero_approx() else Vector2.ZERO


## The strongest sword among held `stacks` ({ "id", "count" }, as in GameState.inventory),
## looked up in `items` (item entries from data): the one for the sword's slot. A blade that
## keeps a slot of its own (Inventory.has_own_slot) is no sword. Ties go to the first in `items`.
## Empty if none.
static func best_melee_weapon(stacks: Array, items: Array) -> Dictionary:
	return _best_melee(stacks, items, false)


## The blade he swings now (the wasteland pivot, N9): the melee weapon on the item button
## (`equipped`) if he carries it, else his best sword, else, with no sword at all, the strongest
## blade he carries. Empty if he carries no melee weapon.
static func blade_in_hand(stacks: Array, items: Array, equipped: StringName) -> Dictionary:
	if equipped != &"":
		for item: Variant in items:
			if typeof(item) == TYPE_DICTIONARY and str((item as Dictionary).get("id", "")) == String(equipped):
				if str((item as Dictionary).get("type", "")) == Inventory.MELEE_TYPE and _holds(stacks, String(equipped)):
					return item
				break
	var sword: Dictionary = _best_melee(stacks, items, false)
	return sword if not sword.is_empty() else _best_melee(stacks, items, true)


## A weapon item's damage, knockback and cooldown, its `length` (grip to point, px; 0 if its data
## names none: the attack's own reach) and its `effort` (times each attack's energy), with
## defaults for anything missing.
static func weapon_stats(item: Dictionary) -> Dictionary:
	var stats: Dictionary = DEFAULT_WEAPON_STATS.duplicate()
	var given: Variant = item.get("stats", {})
	if typeof(given) == TYPE_DICTIONARY:
		for key: String in DEFAULT_WEAPON_STATS:
			if (given as Dictionary).has(key):
				stats[key] = given[key]
	stats["damage"] = int(stats["damage"])
	stats["knockback"] = float(stats["knockback"])
	stats["cooldown"] = float(stats["cooldown"])
	stats["length"] = maxf(float(stats["length"]), 0.0)
	stats["effort"] = maxf(float(stats["effort"]), 0.0)
	return stats


## What is wrong with a weapon item's stats, in words: nothing, if it can be used (N9).
static func weapon_problems(item: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	var stats: Variant = item.get("stats", {})
	if typeof(stats) != TYPE_DICTIONARY:
		return out
	var given: Dictionary = stats
	for key: String in ["length", "effort"]:
		if given.has(key) and ((typeof(given[key]) != TYPE_INT and typeof(given[key]) != TYPE_FLOAT) or float(given[key]) <= 0.0):
			out.append("a weapon's '%s' must be a number above 0 (or left out)." % key)
	if given.has("slot") and str(given["slot"]) != Inventory.OWN_SLOT:
		out.append("a weapon's 'slot' is '%s' (a slot of its own on the item bar) or left out." % Inventory.OWN_SLOT)
	return out


static func _holds(stacks: Array, id: String) -> bool:
	for stack: Variant in stacks:
		if typeof(stack) == TYPE_DICTIONARY and str((stack as Dictionary).get("id", "")) == id and int((stack as Dictionary).get("count", 0)) > 0:
			return true
	return false


## The strongest held melee weapon: the swords (`own_slot` false) or the blades with a slot of
## their own (true).
static func _best_melee(stacks: Array, items: Array, own_slot: bool) -> Dictionary:
	var held: Dictionary = {}
	for stack: Variant in stacks:
		if typeof(stack) == TYPE_DICTIONARY and int((stack as Dictionary).get("count", 0)) > 0:
			held[str((stack as Dictionary).get("id", ""))] = true
	var best: Dictionary = {}
	for item: Variant in items:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = item
		if str(entry.get("type", "")) != Inventory.MELEE_TYPE or not held.has(str(entry.get("id", ""))):
			continue
		if Inventory.has_own_slot(entry) != own_slot:
			continue
		if best.is_empty() or float(weapon_stats(entry)["damage"]) > float(weapon_stats(best)["damage"]):
			best = entry
	return best
