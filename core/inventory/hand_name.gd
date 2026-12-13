class_name HandName
extends RefCounted
## The words shown beside the item bar when what is in hand changes (the UI plan's U3,
## 2026-12-04): the thing's name, and how many it has left to use. Pure. "Carrot Seeds x3" for
## what is used up itself (seeds, bombs, a sprinkler), "Bow (Arrows x12)" for what uses up
## something else (the bow's arrows, the can's water), the name alone for the rest, and nothing
## for an empty hand.


## The words for `entry` (an item's data entry, or {} for an empty hand). `count_of` gives how
## many of an item id he carries; `names` gives an item's name by its id (for the ammunition).
static func words(entry: Dictionary, count_of: Callable, names: Dictionary = {}) -> String:
	if entry.is_empty():
		return ""
	var id: String = str(entry.get("id", ""))
	var name: String = str(entry.get("name", id))
	var ammo: String = Inventory.ammo_for(entry)
	if ammo.is_empty():
		return name
	var count: int = int(count_of.call(StringName(ammo)))
	if ammo == id:
		return "%s x%d" % [name, count]
	var ammo_name: String = str(names.get(ammo, names.get(StringName(ammo), ammo.capitalize())))
	return "%s (%s x%d)" % [name, ammo_name, count]
