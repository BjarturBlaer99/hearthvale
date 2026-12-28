extends RefCounted
## A save's homestead as it read until save version 7 (the wasteland pivot, N4): since then the
## cells he has cleared and what he has set down are kept under "land" by map
## (land.homestead: cleared, lying, standing) and "homestead" keeps what only it has
## (buildings, hay, animals, the rooms' furnaces and chests). whole() puts the two together
## again, so a test written against the old shape still says what it means.


## The saved game's homestead with its land's cells: { "cleared": [...], "lying", "standing",
## "buildings", "hay", "animals", ... }, each only if the save has it.
static func whole(saved: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var land: Variant = saved.get("land")
	if typeof(land) == TYPE_DICTIONARY and typeof((land as Dictionary).get("homestead")) == TYPE_DICTIONARY:
		out = ((land as Dictionary)["homestead"] as Dictionary).duplicate(true)
	var own: Variant = saved.get("homestead")
	if typeof(own) == TYPE_DICTIONARY:
		out.merge((own as Dictionary).duplicate(true))
	return out
