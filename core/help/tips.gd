class_name Tips
extends RefCounted
## Which tip to show (the UI plan's step 4, P2; data/tips/tips.json), pure. A tip is shown the
## first time its moment comes, then never again. Each tip has an `id`, its `words`, an `order`
## and `when`: one or more checks, all of which must hold:
## - `area`: he is in that area (an area id: "village", "home", "homestead", "quarry"); a list
##   is any of them;
## - `holding`: what is in hand is that item, or of that item type ("hoe", "seed"); a list is
##   any of them;
## - `carrying`: he carries that item, or one of that type, anywhere in the pack ("placeable");
##   a list is any of them (the plan's ninth tip, "carrying something to set down", wants it);
## - `condition`: any condition of docs/data/CONDITIONS_AND_EFFECTS.md;
## - `energy_below`: his energy is under that number;
## - `thirst_below`: his thirst bar is under that number (the wasteland pivot, N4);
## - `near`: a thing of that kind is within a few cells of him ("searchable": something not
##   yet searched; N4); a list is any of them;
## - `from_hour`: out of doors, from that hour ("20:00") to the day's end.
## next() picks the first unseen tip, in `order` (ties by id), whose checks all hold.
##
## The context is what the area knows of the moment:
## { "area": StringName, "holding": an item entry ({} for an empty hand), "carrying": the item
##   entries of what he carries, "energy": float, "minute": float (GameState.minute),
##   "thirst": float, "near": the kinds of thing close by (Array of String),
##   "day_starts": int (minutes; DayClock.starts), "outdoors": bool, "seen": the ids seen,
##   "condition": a Callable(Dictionary) -> bool that says whether a condition is met }

## The checks a tip's `when` may make.
const CHECKS: Array[String] = ["area", "holding", "carrying", "condition", "energy_below", "thirst_below", "near", "from_hour"]
## The kinds of thing a tip may ask to be near.
const NEAR_KINDS: Array[String] = ["searchable"]
## Minutes in a day, for an hour after midnight.
const DAY: int = 1440


## The first tip of `tips` (data entries) not in the context's `seen` whose checks all hold, in
## their order; {} for none.
static func next(tips: Array, context: Dictionary) -> Dictionary:
	var seen: Array = context.get("seen", [])
	for tip: Dictionary in in_order(tips):
		var id: String = str(tip.get("id", ""))
		if seen.has(id) or seen.has(StringName(id)):
			continue
		if holds(tip, context):
			return tip
	return {}


## Whether every check of `tip`'s `when` holds in `context`. A tip with no checks never shows:
## a tip is for a moment.
static func holds(tip: Dictionary, context: Dictionary) -> bool:
	var when: Variant = tip.get("when", {})
	if typeof(when) != TYPE_DICTIONARY or (when as Dictionary).is_empty():
		return false
	# The condition last: it is the one that reads the whole state.
	for check: Variant in when:
		if str(check) != "condition" and not _check(str(check), (when as Dictionary)[check], context):
			return false
	return not (when as Dictionary).has("condition") or _check("condition", (when as Dictionary)["condition"], context)


static func _check(check: String, value: Variant, context: Dictionary) -> bool:
	match check:
		"area":
			var areas: Array = value if typeof(value) == TYPE_ARRAY else [value]
			for area: Variant in areas:
				if str(context.get("area", "")) == str(area):
					return true
			return false
		"holding":
			var hand: Dictionary = context.get("holding", {})
			return not hand.is_empty() and is_one_of(hand, value)
		"carrying":
			for item: Variant in context.get("carrying", []):
				if is_one_of(item, value):
					return true
			return false
		"condition":
			var met: Callable = context.get("condition", Callable())
			return met.is_valid() and bool(met.call(value))
		"energy_below":
			return float(context.get("energy", 0.0)) < float(value)
		"thirst_below":
			return context.has("thirst") and float(context["thirst"]) < float(value)
		"near":
			var close: Array = context.get("near", [])
			for kind: Variant in (value if typeof(value) == TYPE_ARRAY else [value]):
				if close.has(str(kind)):
					return true
			return false
		"from_hour":
			var from: int = minute_of(str(value), int(context.get("day_starts", 360)))
			return bool(context.get("outdoors", false)) and from >= 0 and float(context.get("minute", 0.0)) >= float(from)
	return false


## Whether `item` (an item entry) is `wanted`: an item id or an item type, or a list of them.
static func is_one_of(item: Dictionary, wanted: Variant) -> bool:
	var names: Array = wanted if typeof(wanted) == TYPE_ARRAY else [wanted]
	for name: Variant in names:
		if str(name) == str(item.get("id", "")) or str(name) == str(item.get("type", "")):
			return true
	return false


## "HH:MM" as minutes in the game's day (GameState.minute's count): an hour before the day's
## start (`day_starts`) is in the small hours, after midnight. -1 if it is no time of day.
static func minute_of(text: String, day_starts: int) -> int:
	var at: int = DayClock.parse(text)
	if at < 0:
		return -1
	return at + DAY if at < day_starts else at


## `tips` in their `order`, ties by id; a new array.
static func in_order(tips: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for tip: Variant in tips:
		if typeof(tip) == TYPE_DICTIONARY:
			out.append(tip)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var first: float = float(a.get("order", 0))
		var second: float = float(b.get("order", 0))
		if first != second:
			return first < second
		return String(str(a.get("id", ""))) < String(str(b.get("id", ""))))
	return out


## The words of `tip` as the box shows them: each key's name put in (HelpText.fill), a line each.
static func lines_of(tip: Dictionary, names: Dictionary) -> PackedStringArray:
	return HelpText.fill(str(tip.get("words", "")), names).split("\n", false)


## What is wrong with `tip` (a data entry) as data, beside its condition and braces, which the
## registry checks as it checks every other: `known_area` and `known_item` (an id or a type)
## are Callable(String) -> bool. Empty when nothing is.
static func problems(tip: Dictionary, known_area: Callable, known_item: Callable) -> PackedStringArray:
	var out: PackedStringArray = []
	if typeof(tip.get("words")) != TYPE_STRING or str(tip.get("words")).is_empty():
		out.append("'words' must be words.")
	elif str(tip["words"]).split("\n", false).size() > 2:
		out.append("a tip is at most two lines.")
	var order: Variant = tip.get("order")
	if typeof(order) not in [TYPE_INT, TYPE_FLOAT] or float(order) != floorf(float(order)):
		out.append("'order' must be a whole number.")
	var when: Variant = tip.get("when")
	if typeof(when) != TYPE_DICTIONARY or (when as Dictionary).is_empty():
		out.append("'when' must have one check or more (%s)." % ", ".join(CHECKS))
		return out
	for check: Variant in when:
		var value: Variant = (when as Dictionary)[check]
		match str(check):
			"area":
				var areas: Array = value if typeof(value) == TYPE_ARRAY else [value]
				if areas.is_empty():
					out.append("'area' names nothing.")
				for area: Variant in areas:
					if not known_area.call(str(area)):
						out.append("'area' names no area: '%s'." % area)
			"holding", "carrying":
				var names: Array = value if typeof(value) == TYPE_ARRAY else [value]
				if names.is_empty():
					out.append("'%s' names nothing." % check)
				for name: Variant in names:
					if not known_item.call(str(name)):
						out.append("'%s' names no item or item type: '%s'." % [check, name])
			"condition":
				pass
			"energy_below", "thirst_below":
				if typeof(value) not in [TYPE_INT, TYPE_FLOAT] or float(value) <= 0.0:
					out.append("'%s' must be a number above 0." % check)
			"near":
				var kinds: Array = value if typeof(value) == TYPE_ARRAY else [value]
				if kinds.is_empty():
					out.append("'near' names nothing.")
				for kind: Variant in kinds:
					if not NEAR_KINDS.has(str(kind)):
						out.append("'near' names no kind of thing: '%s'. Known: %s." % [kind, ", ".join(NEAR_KINDS)])
			"from_hour":
				if DayClock.parse(str(value)) < 0:
					out.append("'from_hour' must be a time of day, \"HH:MM\": '%s'." % value)
			_:
				out.append("unknown check '%s'. Known: %s." % [check, ", ".join(CHECKS)])
	return out
