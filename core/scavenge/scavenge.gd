class_name Scavenge
extends RefCounted
## Searching what the old world left (the wasteland pivot, N4; GDD §6), pure. A thing to
## search is of a kind, and a kind is data (data/searchables/<kind>.json):
##   { "id": "trunk", "name": "old trunk", "picks": 2, "returns": 0, "look": "trunk",
##     "table": [ { "item": "scrap", "count": [1, 2], "weight": 3 },
##                { "item": "bread", "count": 1, "weight": 3 } ] }
## `picks` is how many times its table is drawn from at a search (the same thing drawn twice is
## one find of both together); `returns` how many days later it can be searched again (0, or
## left out: never); `look` its picture's name ("" for one that is part of the map and has no
## picture of its own); a table entry's `count` is a number or [least, most].
## What a search gives is rolled from three things: the save's own number, the day and the place
## (roll()), as the mine's rocks are (MineRolls), so the same save finds the same things in the
## same place on the same day, and a test can know them. What has been searched is kept as place
## -> the day it was searched (GameState.searched).

## What a kind's `returns` is when it never comes back.
const NEVER: int = 0
## What is said.
const PROMPT: String = "Search the %s"
const FOUND_WORDS: String = "You search the %s: %s."
const EMPTY_WORDS: String = "The %s has been searched."
const EMPTY_LATER_WORDS: String = "The %s has been picked over. Give it a few days."
const FNV_PRIME: int = 1099511628211


## The name a place is kept under: "south_field/17,8".
static func place(area: StringName, cell: Vector2i) -> String:
	return "%s/%d,%d" % [area, cell.x, cell.y]


## How many times `kind`'s table is drawn from at a search.
static func picks(kind: Dictionary) -> int:
	return maxi(int(kind.get("picks", 1)), 1)


## How many days after a search `kind` can be searched again: NEVER (0) for one that never can.
static func returns(kind: Dictionary) -> int:
	return maxi(int(kind.get("returns", NEVER)), NEVER)


## The name `kind` shows ("old trunk").
static func name_of(kind: Dictionary) -> String:
	return str(kind.get("name", kind.get("id", "thing")))


## Whether the place searched on `searched_day` (0: never searched) has nothing to give on
## `today`: searched, and not yet back.
static func is_searched(kind: Dictionary, searched_day: int, today: int) -> bool:
	if searched_day <= 0:
		return false
	var back: int = returns(kind)
	return back == NEVER or today - searched_day < back


## How many days until a searched place of `kind` can be searched again: 0 when it can be now,
## -1 when it never can.
static func days_left(kind: Dictionary, searched_day: int, today: int) -> int:
	if not is_searched(kind, searched_day, today):
		return 0
	return -1 if returns(kind) == NEVER else returns(kind) - (today - searched_day)


## The number a place's roll starts from on a day. A fixed formula (FNV-1a's step over the
## numbers and the place's letters), not the engine's hash(), which may change between versions
## of Godot (as MineRolls.seed_for).
static func seed_for(number: int, day: int, where: String) -> int:
	var mixed: int = (number ^ day) * FNV_PRIME
	for code: int in where.to_utf8_buffer():
		mixed = (mixed ^ code) * FNV_PRIME
	return mixed


## What searching the place `where` of `kind` gives on `day`, in the save whose own number is
## `number`: [{ "item": id (String), "count": how many }], in the order first drawn, each thing
## once. Nothing for a kind with no table.
static func roll(number: int, day: int, where: String, kind: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var table: Variant = kind.get("table", [])
	if typeof(table) != TYPE_ARRAY or (table as Array).is_empty():
		return out
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_for(number, day, where)
	for pick: int in picks(kind):
		var entry: Dictionary = DropTable.roll(table, rng.randf())
		var item: String = str(entry.get("item", ""))
		if item.is_empty():
			continue
		var bounds: Vector2i = count_bounds(entry)
		var count: int = rng.randi_range(bounds.x, bounds.y)
		var merged: bool = false
		for found: Dictionary in out:
			if str(found["item"]) == item:
				found["count"] = int(found["count"]) + count
				merged = true
		if not merged:
			out.append({"item": item, "count": count})
	return out


## The least and the most of a table entry: its `count`, a number or [least, most] (1 if it
## says nothing).
static func count_bounds(entry: Dictionary) -> Vector2i:
	var count: Variant = entry.get("count", 1)
	if typeof(count) == TYPE_ARRAY and (count as Array).size() == 2:
		var least: int = maxi(int(count[0]), 1)
		return Vector2i(least, maxi(int(count[1]), least))
	if typeof(count) == TYPE_INT or typeof(count) == TYPE_FLOAT:
		return Vector2i(maxi(int(count), 1), maxi(int(count), 1))
	return Vector2i.ONE


## "Bread, Arrows x5": what was found, in words. `names` maps item ids to the names they show.
static func found_text(found: Array, names: Dictionary) -> String:
	var parts: PackedStringArray = []
	for one: Dictionary in found:
		var shown: String = str(names.get(str(one["item"]), one["item"]))
		parts.append(shown if int(one["count"]) == 1 else "%s x%d" % [shown, int(one["count"])])
	return ", ".join(parts)


## What is wrong with `kind`, in words: nothing, if it can be used. `item_of` gives the item
## entry for an id (empty if there is none).
static func problems(kind: Dictionary, item_of: Callable) -> PackedStringArray:
	var out: PackedStringArray = []
	if typeof(kind.get("name")) != TYPE_STRING or str(kind.get("name", "")).is_empty():
		out.append("'name' must be what it is called in a sentence (\"old trunk\").")
	if not _is_whole(kind.get("picks", 1), 1):
		out.append("'picks' must be a whole number of 1 or more.")
	if not _is_whole(kind.get("returns", NEVER), 0):
		out.append("'returns' must be a whole number of days, 0 (never) or more.")
	if kind.has("look") and typeof(kind["look"]) != TYPE_STRING:
		out.append("'look' must be its picture's name (\"\" for none).")
	var table: Variant = kind.get("table")
	if typeof(table) != TYPE_ARRAY or (table as Array).is_empty():
		out.append("'table' must list one thing or more that a search may give.")
		return out
	for entry: Variant in table:
		if typeof(entry) != TYPE_DICTIONARY or not (entry as Dictionary).has("item") or not (entry as Dictionary).has("weight"):
			out.append("every entry in 'table' has an 'item' and a 'weight'.")
			continue
		if (item_of.call(str(entry["item"])) as Dictionary).is_empty():
			out.append("'table' names an unknown item id '%s'." % entry["item"])
		var weight: Variant = entry["weight"]
		if (typeof(weight) != TYPE_INT and typeof(weight) != TYPE_FLOAT) or float(weight) <= 0.0:
			out.append("the 'weight' of '%s' must be a number above 0." % entry["item"])
		var count: Variant = (entry as Dictionary).get("count", 1)
		if typeof(count) == TYPE_ARRAY:
			if (count as Array).size() != 2 or not _is_whole(count[0], 1) or not _is_whole(count[1], 1) or int(count[1]) < int(count[0]):
				out.append("the 'count' of '%s' must be a number or [least, most], each 1 or more." % entry["item"])
		elif not _is_whole(count, 1):
			out.append("the 'count' of '%s' must be a number or [least, most], each 1 or more." % entry["item"])
	return out


static func _is_whole(value: Variant, least: int) -> bool:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return false
	return float(value) >= float(least) and float(value) == roundf(float(value))
