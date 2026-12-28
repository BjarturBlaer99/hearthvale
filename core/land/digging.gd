class_name Digging
extends RefCounted
## Digging, flat (the wasteland pivot, N6, decision 16; docs/TECH_DESIGN.md §32), pure. The
## shovel takes the top off the one cell he faces: the cell is dug for good (Land keeps it), it
## stays flat ground he walks on, and it can't be dug twice. No pits, mounds, heights or layers.
## What a use does is decide(); what the cell gives is roll(): one draw from the zones' table
## (ZoneRules.dig_table), from the save's own number and the place, so the same save finds the
## same thing in the same cell whenever it is dug, and a test can know it (as MineRolls and
## Scavenge roll). Often it gives nothing but earth.

## What a use can do (ToolUse's shape: { "does", "says" }).
const DIG: StringName = &"dig"
const NOTHING: StringName = &""
## What the cell he faces is, for decide().
const GROUND: StringName = &"ground"
const ROAD: StringName = &"road"
const SOLID: StringName = &"solid"
## What is said when a use does nothing.
const NO_ZONE_WORDS: String = "The ground here is not for digging."
const ROAD_WORDS: String = "That is the road."
const SOLID_WORDS: String = "You can't dig there."
const KEPT_WORDS: String = "This ground is kept clear."
const DONE_WORDS: String = "This ground is dug already."
## What is said of what came up.
const FOUND_WORDS: String = "You dig up %s."


## What using the shovel does: { "does": DIG or NOTHING, "says": words }, asked in this order.
## `standing` is whether something stands in the cell he faces (scrub, rubble, a heap, a
## person: anything that fills it); `has_zone` whether this map has a zone at all; `ground`
## what the cell is (GROUND: level open earth; ROAD: a road or a path; SOLID: water, a wall,
## a ledge, another height, off the map); `in_zone` whether the cell is in the zone; `dug`
## whether it is dug already.
static func decide(standing: bool, has_zone: bool, ground: StringName, in_zone: bool, dug: bool) -> Dictionary:
	if standing:
		return _no(ToolUse.CLEAR_FIRST)
	if not has_zone:
		return _no(NO_ZONE_WORDS)
	if ground == ROAD:
		return _no(ROAD_WORDS)
	if ground != GROUND:
		return _no(SOLID_WORDS)
	if not in_zone:
		return _no(KEPT_WORDS)
	if dug:
		return _no(DONE_WORDS)
	return {"does": DIG, "says": ""}


## The name a cell's roll is made under: "dig/south_field/17,8".
static func place(area: StringName, cell: Vector2i) -> String:
	return "dig/%s" % Scavenge.place(area, cell)


## What digging the place `where` gives, in the save whose own number is `number`, from `table`
## (weighted entries, as a search's): { "item": id (String), "count": how many }, or {} when
## nothing comes up but earth (an entry with no item, or an empty table).
static func roll(number: int, where: String, table: Array) -> Dictionary:
	if table.is_empty():
		return {}
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = Scavenge.seed_for(number, 0, where)
	var entry: Dictionary = DropTable.roll(table, rng.randf())
	var item: String = str(entry.get("item", ""))
	if item.is_empty():
		return {}
	var bounds: Vector2i = Scavenge.count_bounds(entry)
	return {"item": item, "count": rng.randi_range(bounds.x, bounds.y)}


## The share of `table`'s weight that gives nothing (0 to 1): for the tests and the reports.
static func empty_share(table: Array) -> float:
	var total: float = 0.0
	var empty: float = 0.0
	for entry: Variant in table:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var weight: float = maxf(float((entry as Dictionary).get("weight", 0.0)), 0.0)
		total += weight
		if str((entry as Dictionary).get("item", "")).is_empty():
			empty += weight
	return empty / total if total > 0.0 else 1.0


static func _no(words: String) -> Dictionary:
	return {"does": NOTHING, "says": words}
