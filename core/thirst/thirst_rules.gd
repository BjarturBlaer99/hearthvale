class_name ThirstRules
extends RefCounted
## The rules of the hero's thirst (the wasteland pivot, N4; GDD §6), read from data
## (data/rules/thirst.json): how big the bar is, how it runs down with the day, with work and
## over a night, when he is thirsty and what that does to what work costs, and how many drinks
## his flask holds. Pure: it keeps no thirst itself. GameState holds the bar and asks this.
##
## The bar is full when he has drunk and empty when he is parched. **Thirst is apart from
## hearts: nothing here ever touches a heart, and an empty bar never kills.** All it does is
## make what costs energy cost more.

## What a missing rule falls back to (a test checks they are the game's own rules).
const DEFAULTS: Dictionary = {
	"maximum": 100.0,
	"per_hour": 2.5,
	"per_energy": 0.15,
	"night": 10.0,
	"thirsty": {"below": 30.0, "cost": 1.25},
	"parched": {"cost": 1.5},
	"flask": 4,
}
## The two kinds of water there are to find: a well's, fit to drink, and any other (a pond, a
## stream, the marsh), which must be boiled first.
const CLEAN: StringName = &"clean"
const FOUL: StringName = &"foul"
## What is said at water, and of a drink.
const DRANK_WORDS: String = "You drink."
const NOT_THIRSTY_WORDS: String = "You aren't thirsty."
const NO_WATER_WORDS: String = "You have nothing fit to drink."
const FOUL_WORDS: String = "It is foul. Boil it at the hearth first."
const WELL_DRANK_WORDS: String = "You drink your fill at the well."
const WELL_BOTH_WORDS: String = "You drink your fill and fill your flask."
const WELL_FILLED_WORDS: String = "You fill your flask at the well."
const WELL_NOTHING_WORDS: String = "You aren't thirsty, and your flask is full."
const WELL_NO_THIRST_WORDS: String = "You aren't thirsty."
const DITCH_FILLED_WORDS: String = "You fill your flask. This water wants boiling."
const DITCH_FULL_WORDS: String = "Your flask is full."
const DITCH_NO_FLASK_WORDS: String = "The water is foul. It wants a flask, and boiling."
## What the HUD says as he crosses a line.
const THIRSTY_WORDS: String = "You are thirsty. Work will wear you out faster."
const PARCHED_WORDS: String = "You are parched. Drink something."

## A full bar.
var maximum: float
## What an hour of the day's clock takes, and what each point of energy spent takes with it.
var per_hour: float
var per_energy: float
## What a night's sleep takes.
var night: float
## Under this he is thirsty: what costs energy costs `thirsty_cost` times as much. At nothing
## he is parched, and it costs `parched_cost` times as much.
var thirsty_below: float
var thirsty_cost: float
var parched_cost: float
## How many drinks his flask holds, of both waters together.
var flask: int


func _init(rules: Dictionary = {}) -> void:
	maximum = maxf(float(rules.get("maximum", DEFAULTS["maximum"])), 1.0)
	per_hour = maxf(float(rules.get("per_hour", DEFAULTS["per_hour"])), 0.0)
	per_energy = maxf(float(rules.get("per_energy", DEFAULTS["per_energy"])), 0.0)
	night = maxf(float(rules.get("night", DEFAULTS["night"])), 0.0)
	var thirsty: Dictionary = _part(rules, "thirsty")
	thirsty_below = float(thirsty["below"])
	thirsty_cost = maxf(float(thirsty["cost"]), 1.0)
	parched_cost = maxf(float(_part(rules, "parched")["cost"]), thirsty_cost)
	flask = maxi(int(rules.get("flask", DEFAULTS["flask"])), 1)


## `thirst` kept between nothing and a full bar.
func kept(thirst: float) -> float:
	return clampf(thirst, 0.0, maximum)


## The bar after `minutes` of the day's clock have gone by.
func after_time(thirst: float, minutes: float) -> float:
	return kept(thirst - per_hour * maxf(minutes, 0.0) / 60.0)


## The bar after `energy` was spent on work, a fight or running.
func after_work(thirst: float, energy: float) -> float:
	return kept(thirst - per_energy * maxf(energy, 0.0))


## The bar after a night's sleep.
func after_night(thirst: float) -> float:
	return kept(thirst - night)


## The bar after a drink that gives `amount`.
func after_drink(thirst: float, amount: float) -> float:
	return kept(thirst + maxf(amount, 0.0))


## Whether he is thirsty at `thirst` (parched counts).
func is_thirsty(thirst: float) -> bool:
	return thirst < thirsty_below


## Whether he is parched: the bar is empty.
func is_parched(thirst: float) -> bool:
	return thirst <= 0.0


## Whether a drink would do him any good.
func wants_drink(thirst: float) -> bool:
	return thirst < maximum


## What everything that costs energy is multiplied by at `thirst`: 1 when he has drunk.
func cost_factor(thirst: float) -> float:
	if is_parched(thirst):
		return parched_cost
	return thirsty_cost if is_thirsty(thirst) else 1.0


## How many more drinks the flask takes, holding `sweet` of the one water and `ditch` of the other.
func room(sweet: int, ditch: int) -> int:
	return maxi(flask - maxi(sweet, 0) - maxi(ditch, 0), 0)


## What filling the flask at water of `kind` (CLEAN or FOUL) does to one that holds `sweet` and
## `ditch`: { "sweet", "ditch": what it holds afterwards, "added": how many drinks came in,
## "poured": how much ditch water was poured out first }. A well's water takes the place of
## ditch water; ditch water only fills the room there is, and never fouls what is sweet.
func filled(kind: StringName, sweet: int, ditch: int) -> Dictionary:
	sweet = maxi(sweet, 0)
	ditch = maxi(ditch, 0)
	if kind == CLEAN:
		var full: int = maxi(flask, sweet)
		return {"sweet": full, "ditch": 0, "added": full - sweet, "poured": ditch}
	if kind == FOUL:
		var more: int = room(sweet, ditch)
		return {"sweet": sweet, "ditch": ditch + more, "added": more, "poured": 0}
	return {"sweet": sweet, "ditch": ditch, "added": 0, "poured": 0}


## What is wrong with `rules` as thirst rules, in words: nothing, if they can be used.
static func problems(rules: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	if not _is_number(rules.get("maximum")) or float(rules["maximum"]) <= 0.0:
		out.append("'maximum' must be a number above 0.")
	for rate: String in ["per_hour", "per_energy", "night"]:
		if not _is_number(rules.get(rate)) or float(rules[rate]) < 0.0:
			out.append("'%s' must be a number of 0 or more." % rate)
	var thirsty: Variant = rules.get("thirsty")
	if typeof(thirsty) != TYPE_DICTIONARY or not _is_number((thirsty as Dictionary).get("below")) or not _is_number((thirsty as Dictionary).get("cost")):
		out.append("'thirsty' needs 'below', the bar under which he is thirsty, and 'cost', what energy costs are multiplied by.")
	else:
		if float(thirsty["cost"]) < 1.0:
			out.append("'thirsty' 'cost' must be 1 or more: thirst never makes work cheaper.")
		if _is_number(rules.get("maximum")) and (float(thirsty["below"]) < 0.0 or float(thirsty["below"]) >= float(rules["maximum"])):
			out.append("'thirsty' 'below' must be from 0 to under 'maximum', or he would always be thirsty.")
	var parched: Variant = rules.get("parched")
	if typeof(parched) != TYPE_DICTIONARY or not _is_number((parched as Dictionary).get("cost")):
		out.append("'parched' needs 'cost', what energy costs are multiplied by with an empty bar.")
	elif typeof(thirsty) == TYPE_DICTIONARY and _is_number((thirsty as Dictionary).get("cost")) and float(parched["cost"]) < float(thirsty["cost"]):
		out.append("'parched' 'cost' must be no less than 'thirsty' 'cost'.")
	if not _is_number(rules.get("flask")) or float(rules["flask"]) < 1.0 or float(rules["flask"]) != roundf(float(rules["flask"])):
		out.append("'flask' must be a whole number of drinks, 1 or more.")
	return out


## The part of `rules` called `key`, with the fallback for anything it leaves out.
static func _part(rules: Dictionary, key: String) -> Dictionary:
	var out: Dictionary = (DEFAULTS[key] as Dictionary).duplicate()
	var given: Variant = rules.get(key)
	if typeof(given) == TYPE_DICTIONARY:
		out.merge(given, true)
	return out


static func _is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT
