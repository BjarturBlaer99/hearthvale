class_name ZoneRules
extends RefCounted
## The rules of the zones (the wasteland pivot, N6; docs/TECH_DESIGN.md §32), pure. They are
## data (data/rules/zones.json):
##   { "areas": ["south_field", "north_fields", "old_wood"],
##     "rocks": { "rock": { "blows": 2, "gives": "stone", "count": 2 } },
##     "dig": [ { "weight": 46 },
##              { "item": "clay", "count": [1, 2], "weight": 20 }, ... ] }
## `areas` are the maps with a zone: each keeps a Land of its own (GameState.land_of), where
## what he clears for good and what he digs are kept. `rocks` are the kinds of rock that stand
## there (rubble), read as the homestead's rocks are (HomesteadRules: blows, what it leaves, the
## pickaxe it wants). `dig` is what a dug cell may give, a weighted table as a search's is
## (Scavenge): an entry with no `item` is earth and nothing else.
## Where the zone lies on a map is not here: that is the map's own mask (Zone).
## Since N7 `most_things` (left out, or 0: no limit) is the most things that may be set down on
## one zone map, lying and standing together: build mode says so in words when a map is full.
## Since N8 a map may have a limit of its own: `most_by_area` names the map and its number
## ({ "ploughlands": 1000 }), and a map it does not name keeps `most_things`.

var _areas: Array[StringName] = []
## The zones' rocks, read by the class that reads the homestead's.
var rocks: HomesteadRules = HomesteadRules.new()
var _dig: Array = []
var _most_things: int = 0
var _most_by_area: Dictionary[StringName, int] = {}


func _init(rules: Dictionary = {}) -> void:
	var areas: Variant = rules.get("areas")
	if typeof(areas) == TYPE_ARRAY:
		for area: Variant in (areas as Array):
			if typeof(area) == TYPE_STRING and not str(area).is_empty() and not _areas.has(StringName(str(area))):
				_areas.append(StringName(str(area)))
	rocks = HomesteadRules.new({"rocks": rules.get("rocks", {})})
	var dig: Variant = rules.get("dig")
	if typeof(dig) == TYPE_ARRAY:
		_dig = dig
	var most: Variant = rules.get("most_things", 0)
	_most_things = maxi(int(most), 0) if typeof(most) == TYPE_INT or typeof(most) == TYPE_FLOAT else 0
	var by_area: Variant = rules.get("most_by_area")
	if typeof(by_area) == TYPE_DICTIONARY:
		for area: Variant in (by_area as Dictionary):
			var own: Variant = by_area[area]
			if typeof(own) == TYPE_INT or typeof(own) == TYPE_FLOAT:
				_most_by_area[StringName(str(area))] = maxi(int(own), 0)


## The maps with a zone, in the order the data lists them.
func areas() -> Array[StringName]:
	return _areas.duplicate()


## Whether `area` is a map with a zone.
func has_zone(area: StringName) -> bool:
	return _areas.has(area)


## The most things that may be set down on one zone map (N7), or 0 for no limit: the map's own
## number where the rules give `area` one (N8), else the one number for every map.
func most_things(area: StringName = &"") -> int:
	return int(_most_by_area.get(area, _most_things))


## What a dug cell may give: the weighted table.
func dig_table() -> Array:
	return _dig


## What is wrong with `rules` as the zones', in words: nothing, if they can be used. `item_of`
## gives an item's data by its id ({} if there is none); `is_area` says whether a map of that
## name exists.
static func problems(rules: Dictionary, item_of: Callable, is_area: Callable) -> PackedStringArray:
	var out: PackedStringArray = []
	var areas: Variant = rules.get("areas")
	if typeof(areas) != TYPE_ARRAY:
		out.append("'areas' must list the maps that have a zone.")
	else:
		var seen: Dictionary = {}
		for area: Variant in (areas as Array):
			if typeof(area) != TYPE_STRING or not bool(is_area.call(str(area))):
				out.append("'areas' names '%s', which is no map." % area)
			elif seen.has(area):
				out.append("'areas' names '%s' twice." % area)
			seen[area] = true
	var rocks_data: Variant = rules.get("rocks")
	if typeof(rocks_data) != TYPE_DICTIONARY:
		out.append("'rocks' must be an object: a kind of rock, then its blows and what it gives.")
	else:
		for problem: String in HomesteadRules.problems({"area": "zones", "rocks": rocks_data}, item_of):
			out.append(problem)
	if rules.has("most_things") and not Scavenge._is_whole(rules["most_things"], 0):
		out.append("'most_things' must be a whole number, 0 (no limit) or more.")
	if rules.has("most_by_area"):
		var by_area: Variant = rules["most_by_area"]
		if typeof(by_area) != TYPE_DICTIONARY:
			out.append("'most_by_area' must be an object: a map with a zone, then its own limit.")
		else:
			for area: Variant in (by_area as Dictionary):
				if typeof(areas) != TYPE_ARRAY or not (areas as Array).has(area):
					out.append("'most_by_area' names '%s', which is no map with a zone." % area)
				if not Scavenge._is_whole(by_area[area], 0):
					out.append("the limit of '%s' in 'most_by_area' must be a whole number, 0 (no limit) or more." % area)
	var dig: Variant = rules.get("dig")
	if typeof(dig) != TYPE_ARRAY or (dig as Array).is_empty():
		out.append("'dig' must list what a dug cell may give.")
		return out
	for entry: Variant in (dig as Array):
		if typeof(entry) != TYPE_DICTIONARY or not (entry as Dictionary).has("weight"):
			out.append("every entry in 'dig' has a 'weight'.")
			continue
		var weight: Variant = entry["weight"]
		if (typeof(weight) != TYPE_INT and typeof(weight) != TYPE_FLOAT) or float(weight) <= 0.0:
			out.append("a 'weight' in 'dig' must be a number above 0.")
		if not (entry as Dictionary).has("item"):
			continue
		if (item_of.call(str(entry["item"])) as Dictionary).is_empty():
			out.append("'dig' names an unknown item id '%s'." % entry["item"])
		var count: Variant = (entry as Dictionary).get("count", 1)
		var good: bool = Scavenge._is_whole(count, 1)
		if typeof(count) == TYPE_ARRAY:
			good = (count as Array).size() == 2 and Scavenge._is_whole(count[0], 1) and Scavenge._is_whole(count[1], 1) and int(count[1]) >= int(count[0])
		if not good:
			out.append("the 'count' of '%s' in 'dig' must be a number or [least, most], each 1 or more." % entry["item"])
	return out
