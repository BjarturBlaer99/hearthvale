class_name LampRules
extends RefCounted
## Where the valley's lamp posts still burn (the wasteland pivot's N5), read from data
## (data/rules/lamps.json): the areas named in "lit". In every other area a lamp post the map
## lays is dead: the area shows its dark picture and gives it no light (Ambience.darken_lamps).
## For show only: a lamp post fills its cell lit or dead, and no rule of play reads its light.
## Pure. What the hero sets down on his own land (a placed lamp post) is not a map's lamp and
## burns wherever it stands.

## What a missing rule falls back to (a test checks it is the game's own rule).
const DEFAULT_LIT: Array[String] = ["village"]

## The areas whose lamp posts burn from dusk to dawn.
var lit: Array[StringName] = []


func _init(rules: Dictionary = {}) -> void:
	var named: Variant = rules.get("lit", DEFAULT_LIT)
	if typeof(named) != TYPE_ARRAY:
		named = DEFAULT_LIT
	for area: Variant in named:
		lit.append(StringName(str(area)))


## Whether the lamp posts of `area_id` still burn.
func burn_in(area_id: StringName) -> bool:
	return lit.has(area_id)


## What is wrong with `rules` as the lamps' rules, in words: nothing, if they can be used.
## `is_area` says whether an id names an area of the game (left out, any name passes).
static func problems(rules: Dictionary, is_area: Callable = Callable()) -> PackedStringArray:
	var out: PackedStringArray = []
	var named: Variant = rules.get("lit")
	if typeof(named) != TYPE_ARRAY:
		out.append("'lit' must be a list of the areas whose lamp posts burn (it may be empty).")
		return out
	var seen: Array[String] = []
	for area: Variant in named:
		if typeof(area) != TYPE_STRING or str(area) == "":
			out.append("'lit' holds something that is not an area's id.")
			continue
		if seen.has(str(area)):
			out.append("'lit' names '%s' twice." % area)
		seen.append(str(area))
		if is_area.is_valid() and not is_area.call(str(area)):
			out.append("'lit' names an unknown area '%s'." % area)
	return out
