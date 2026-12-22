class_name Food
extends RefCounted
## Food (P2d, GDD §6), pure: which items can be eaten, what one gives (energy, and for some
## meals hearts), and whether eating it now would do the hero any good. Works on item entries
## from data; GameState applies it (eat()).

## The item type that can be eaten. An "ingredient" is only cooked with.
const TYPE: String = "food"
## The item type that is drunk (the wasteland pivot, N4): water. It is on the Food list with the
## food, quenches thirst (its `stats` say `thirst`) and gives no energy; one whose stats say
## `foul` can't be drunk until it is boiled. Food's own stats may say `thirst` too (milk, tea).
const DRINK: String = "drink"
const TYPES: Array[String] = [TYPE, DRINK]
const HALVES_PER_HEART: int = 2


## Whether `item` is on the Food list: something eaten or drunk.
static func is_food(item: Dictionary) -> bool:
	return TYPES.has(str(item.get("type", "")))


## Whether `item` is a drink (water), not food: it never counts as having eaten.
static func is_drink(item: Dictionary) -> bool:
	return str(item.get("type", "")) == DRINK


## Whether `item` is water that must be boiled before it is drunk.
static func is_foul(item: Dictionary) -> bool:
	var foul: Variant = _stats(item).get("foul", false)
	return is_drink(item) and typeof(foul) == TYPE_BOOL and foul


## The thirst `item` quenches when eaten or drunk (nothing for foul water).
static func thirst_of(item: Dictionary) -> float:
	return 0.0 if is_foul(item) else maxf(float(_stats(item).get("thirst", 0.0)), 0.0)


## The energy `item` gives when eaten.
static func energy_of(item: Dictionary) -> float:
	return maxf(float(_stats(item).get("energy", 0.0)), 0.0)


## The hearts `item` mends when eaten, in half hearts (its data says hearts: 0.5, 1, 2).
static func halves_of(item: Dictionary) -> int:
	return maxi(roundi(float(_stats(item).get("hearts", 0.0)) * HALVES_PER_HEART), 0)


## Whether eating `item` would do any good: it gives energy and the bar isn't full, or it mends
## hearts and some are missing, or (N4) it quenches thirst and he could drink (`thirst` under
## `max_thirst`; left out, thirst is not asked about).
static func would_help(item: Dictionary, energy: float, max_energy: float, health: int, max_health: int, thirst: float = 0.0, max_thirst: float = 0.0) -> bool:
	if not is_food(item):
		return false
	return (energy_of(item) > 0.0 and energy < max_energy) or (halves_of(item) > 0 and health < max_health) \
		or (thirst_of(item) > 0.0 and thirst < max_thirst)


## "+30 energy", "+35 energy, +half a heart", "+1 heart": what `item` gives, for a menu.
## `energy` is what it gives the hero now, if that isn't what its data says (a good cook's dish).
static func gives_text(item: Dictionary, energy: float = -1.0) -> String:
	var parts: PackedStringArray = []
	var gives: float = energy if energy >= 0.0 else energy_of(item)
	if gives > 0.0:
		parts.append("+%d energy" % roundi(gives))
	var halves: int = halves_of(item)
	if halves == 1:
		parts.append("+half a heart")
	elif halves > 0:
		@warning_ignore("integer_division")
		var whole: int = halves / HALVES_PER_HEART
		parts.append("+%d%s heart%s" % [whole, " and a half" if halves % HALVES_PER_HEART == 1 else "", "" if halves == HALVES_PER_HEART else "s"])
	if is_foul(item):
		parts.append("boil it first")
	elif thirst_of(item) > 0.0:
		parts.append("+%d water" % roundi(thirst_of(item)))
	return ", ".join(parts)


## The food that `stacks` hold, looked up in `items` (data entries), in the order it was picked
## up.
static func edible_held(stacks: Array, items: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for held: Dictionary in PackList.entries(stacks, items):
		if is_food(held):
			out.append(held)
	return out


## What is wrong with `item` as food, in words: nothing, if it can be eaten.
static func problems(item: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	var stats: Variant = item.get("stats")
	if typeof(stats) != TYPE_DICTIONARY:
		out.append("food needs 'stats' with the 'energy' or the 'hearts' it gives.")
		return out
	for key: String in ["energy", "hearts", "thirst"]:
		var value: Variant = (stats as Dictionary).get(key, 0)
		if (typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT) or float(value) < 0.0:
			out.append("'%s' must be a number of 0 or more." % key)
	if (stats as Dictionary).has("foul") and typeof(stats["foul"]) != TYPE_BOOL:
		out.append("'foul' must be true or false.")
	if is_drink(item):
		if out.is_empty() and not is_foul(item) and thirst_of(item) <= 0.0:
			out.append("a drink must quench some 'thirst', or be 'foul'.")
		return out
	if out.is_empty() and energy_of(item) <= 0.0 and halves_of(item) <= 0:
		out.append("food must give some 'energy' or some 'hearts'.")
	return out


static func _stats(item: Dictionary) -> Dictionary:
	var stats: Variant = item.get("stats", {})
	return stats if typeof(stats) == TYPE_DICTIONARY else {}
