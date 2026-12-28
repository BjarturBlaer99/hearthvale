class_name LampRules
extends RefCounted
## Where the valley's lamp posts still burn (the wasteland pivot's N5), read from data
## (data/rules/lamps.json): the areas named in "lit". In every other area a lamp post the map
## lays is dead: the area shows its dark picture and gives it no light (Ambience.darken_lamps).
## For show only: a lamp post fills its cell lit or dead, and no rule of play reads its light.
## Pure. What the hero sets down on his own land (a placed lamp post) is not a map's lamp and
## burns wherever it stands.
## Since N10 the rules may name lamps that burn again: "relit" is a flag and the areas whose lamp
## posts burn once it is set (the story's ending: the Pall gone, the lamps on the three roads
## near Hearthvale hold a flame again). An area decides it as it loads, like the rest.

## What a missing rule falls back to (a test checks it is the game's own rule).
const DEFAULT_LIT: Array[String] = ["village"]

## The areas whose lamp posts burn from dusk to dawn.
var lit: Array[StringName] = []
## The flag that lights more lamps (&"" for none), and the areas whose lamp posts it lights.
var relit_flag: StringName = &""
var relit: Array[StringName] = []


func _init(rules: Dictionary = {}) -> void:
	var named: Variant = rules.get("lit", DEFAULT_LIT)
	if typeof(named) != TYPE_ARRAY:
		named = DEFAULT_LIT
	for area: Variant in named:
		lit.append(StringName(str(area)))
	var again: Variant = rules.get("relit")
	if typeof(again) == TYPE_DICTIONARY and typeof((again as Dictionary).get("areas")) == TYPE_ARRAY:
		relit_flag = StringName(str((again as Dictionary).get("flag", "")))
		for area: Variant in (again as Dictionary)["areas"]:
			relit.append(StringName(str(area)))


## Whether the lamp posts of `area_id` burn: always where "lit" names it, and where "relit"
## names it once its flag is set (`flag_set`: whether relit_flag is true in this game).
func burn_in(area_id: StringName, flag_set: bool = false) -> bool:
	if lit.has(area_id):
		return true
	return flag_set and relit_flag != &"" and relit.has(area_id)


## What is wrong with `rules` as the lamps' rules, in words: nothing, if they can be used.
## `is_area` says whether an id names an area of the game (left out, any name passes).
static func problems(rules: Dictionary, is_area: Callable = Callable()) -> PackedStringArray:
	var out: PackedStringArray = []
	var named: Variant = rules.get("lit")
	if typeof(named) != TYPE_ARRAY:
		out.append("'lit' must be a list of the areas whose lamp posts burn (it may be empty).")
		return out
	var seen: Array[String] = _areas_problems("lit", named, [], is_area, out)
	if not rules.has("relit"):
		return out
	var again: Variant = rules["relit"]
	if typeof(again) != TYPE_DICTIONARY:
		out.append("'relit' must be an object: the 'flag' that lights more lamps, and the 'areas' it lights.")
		return out
	var flag: Variant = (again as Dictionary).get("flag")
	if typeof(flag) != TYPE_STRING or str(flag) == "":
		out.append("'relit' must name the 'flag' that lights its lamps.")
	var areas: Variant = (again as Dictionary).get("areas")
	if typeof(areas) != TYPE_ARRAY:
		out.append("'relit' must list the 'areas' whose lamp posts burn again.")
		return out
	_areas_problems("relit", areas, seen, is_area, out)
	return out


## Checks one list of areas, adding what is wrong to `out`; `taken` are areas another list
## names already. Returns the areas the list names.
static func _areas_problems(list: String, named: Array, taken: Array[String], is_area: Callable, out: PackedStringArray) -> Array[String]:
	var seen: Array[String] = []
	for area: Variant in named:
		if typeof(area) != TYPE_STRING or str(area) == "":
			out.append("'%s' holds something that is not an area's id." % list)
			continue
		if seen.has(str(area)):
			out.append("'%s' names '%s' twice." % [list, area])
		elif taken.has(str(area)):
			out.append("'%s' names '%s', whose lamp posts burn already." % [list, area])
		seen.append(str(area))
		if is_area.is_valid() and not is_area.call(str(area)):
			out.append("'%s' names an unknown area '%s'." % [list, area])
	return seen
