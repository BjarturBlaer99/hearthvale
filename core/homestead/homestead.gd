class_name Homestead
extends RefCounted
## The hero's homestead (2026-11-17, docs/TECH_DESIGN.md §30), pure: what he has done to his
## land. Phase 1: the overgrowth he has cleared, a cell of the homestead's map whose weeds,
## bush, log, stump, rock or boulder is gone, and which no morning brings back. Phase 2: what
## he has set down, a cell to two things at most, one lying (a path, a floor, a flower bed) and
## one standing (a fence, a gate, a lamp post, a sapling), each an item's id, and for a sapling
## the mornings it has seen. Cells are the map's own (the area `homestead`). It knows nothing
## of what an item is: Placement says what fits where, and GameState goes through both.
## Phase 3: the buildings, one of each at most, each where its top-left corner stands, the day
## its kit was set down (it is a building site that day, and stands from the next morning) and
## the day its upgrade was bought (finished the next morning); and the hay the silo holds. It
## knows nothing of a building's size: Buildings does, and GameState asks both.
## Since the wasteland pivot's N4 (save version 7) the cells of phases 1 and 2 (cleared, lying,
## standing, with a sapling's mornings) are kept by a Land (core/land/land.gd), `land`, which a
## later phase gives every map he may dig and build on; the homestead keeps its buildings, hay
## and animals. Every question here still answers as it did, and to_dict() still gives the
## whole of it in the old shape; own_dict() is what the save keeps under "homestead".
## Phase 4: the animals, in the order they were bought, each as Herd says (its kind, whether it
## was petted today, how near its next product is, whether one waits, whether it went hungry);
## which building one lives in is its kind's, so it goes wherever its building goes.
## GameState keeps one and saves it (the save's section `homestead`); later phases keep more.

## The land's three cell layers (N4): what he has cleared, and what lies and stands where he
## set it down. The methods below that ask about a cell go through it, so whoever asks the
## homestead need not know. The save keeps it apart, under "land": { "homestead": ... }.
var land: Land = Land.new()
## The buildings: id (String) -> { "at": Vector2i (its top-left corner), "day": the day it was
## set down, "big_day": the day its upgrade was bought, 0 for none }.
var _buildings: Dictionary = {}
## The hay in the silo.
var hay: int = 0
## The animals, in the order they were bought (Herd.new_animal's shape). None is ever taken
## away: nothing dies, runs off or is sold (D27).
var _animals: Array[Dictionary] = []


## Whether what stood in `cell` has been cleared.
func is_cleared(cell: Vector2i) -> bool:
	return land.is_cleared(cell)


## What stood in `cell` is cleared, for good. Returns whether that is news: false for a cell
## cleared already, or one that is no cell at all.
func clear(cell: Vector2i) -> bool:
	return land.clear(cell)


## How many cells have been cleared.
func cleared_count() -> int:
	return land.cleared_count()


## The cells cleared, row by row.
func cleared_cells() -> Array[Vector2i]:
	return land.cleared_cells()


## The id of the item lying in `cell`, or &"" if nothing does.
func lying_at(cell: Vector2i) -> StringName:
	return land.lying_at(cell)


## The id of the item standing in `cell`, or &"" if nothing does.
func standing_at(cell: Vector2i) -> StringName:
	return land.standing_at(cell)


## The id of what is in `cell` on `layer` (Placement.LYING or STANDING), or &"".
func thing_at(cell: Vector2i, layer: StringName) -> StringName:
	return land.thing_at(cell, layer)


## How many mornings what stands in `cell` has seen there (0 for nothing).
func age_at(cell: Vector2i) -> int:
	return land.age_at(cell)


## Sets `item_id` down in `cell` on `layer`, having seen `age` mornings. Returns whether it
## did: false where something of that layer is already, and for what is no cell, no layer or
## no item.
func set_down(cell: Vector2i, layer: StringName, item_id: StringName, age: int = 0) -> bool:
	return land.set_down(cell, layer, item_id, age)


## Takes up what is in `cell` on `layer`. Returns its item id, or &"" if nothing was there.
func take_up(cell: Vector2i, layer: StringName) -> StringName:
	return land.take_up(cell, layer)


## Moves what is in `from` on `layer` to `to`, as it is (a sapling keeps its mornings). Returns
## whether it moved: false with nothing to move, or with something of that layer at `to`.
func move(from: Vector2i, to: Vector2i, layer: StringName) -> bool:
	return land.move(from, to, layer)


## Everything set down on `layer`, row by row: [{ "cell": Vector2i, "item": StringName,
## "age": int }].
func placed(layer: StringName) -> Array[Dictionary]:
	return land.placed(layer)


## How many things are set down, lying and standing together.
func placed_count() -> int:
	return land.placed_count()


## A morning comes to what grows: everything standing whose item is in `mornings` (item id
## (String) -> the mornings it takes to be a tree) has seen one more, up to that many. Nothing
## else changes: what is cleared stays cleared, and what is set down stays where it is. Returns
## whether anything grew.
func grow(mornings: Dictionary) -> bool:
	return land.grow(mornings)


## Whether `id` stands on the land, or is a site there.
func has_building(id: StringName) -> bool:
	return _buildings.has(String(id))


## The ids of every building and site, by id.
func building_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: String in _buildings:
		out.append(StringName(id))
	out.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return out


## Where building `id`'s top-left corner is (Buildings.NO_CELL for none).
func building_at(id: StringName) -> Vector2i:
	return (_buildings.get(String(id), {}) as Dictionary).get("at", Buildings.NO_CELL)


## The day building `id`'s kit was set down (0 for none).
func building_day(id: StringName) -> int:
	return int((_buildings.get(String(id), {}) as Dictionary).get("day", 0))


## Whether building `id` stands on `today`: it was set down on an earlier day.
func is_standing(id: StringName, today: int) -> bool:
	return has_building(id) and today > building_day(id)


## Whether building `id` is a site on `today`: set down today, standing tomorrow.
func is_site(id: StringName, today: int) -> bool:
	return has_building(id) and not is_standing(id, today)


## Whether building `id` is its bigger self on `today`: its upgrade was bought on an earlier day.
func is_big(id: StringName, today: int) -> bool:
	var big_day: int = int((_buildings.get(String(id), {}) as Dictionary).get("big_day", 0))
	return big_day > 0 and today > big_day


## Whether building `id`'s upgrade is bought and not finished yet on `today`.
func is_upgrading(id: StringName, today: int) -> bool:
	var big_day: int = int((_buildings.get(String(id), {}) as Dictionary).get("big_day", 0))
	return big_day > 0 and today <= big_day


## Whether building `id` has its upgrade, finished or on its way.
func has_upgrade(id: StringName) -> bool:
	return int((_buildings.get(String(id), {}) as Dictionary).get("big_day", 0)) > 0


## A kit is set down: building `id` is a site with its top-left corner at `at`, from `today`.
## Returns whether it was: false for one that is there already (one of each), and for no cell.
func put_building(id: StringName, at: Vector2i, today: int) -> bool:
	if id == &"" or has_building(id) or at.x < 0 or at.y < 0:
		return false
	_buildings[String(id)] = {"at": at, "day": maxi(today, 0), "big_day": 0}
	return true


## Building `id`'s upgrade is bought on `today`: it is finished the next morning. Returns
## whether it was: not for a site, one that has it already, or none.
func upgrade(id: StringName, today: int) -> bool:
	if not is_standing(id, today) or has_upgrade(id):
		return false
	_buildings[String(id)]["big_day"] = maxi(today, 1)
	return true


## Moves building `id` (or its site) so that its top-left corner is at `to`, as it is: what is
## in it goes with it. Returns whether it moved.
func move_building(id: StringName, to: Vector2i) -> bool:
	if not has_building(id) or to.x < 0 or to.y < 0 or to == building_at(id):
		return false
	_buildings[String(id)]["at"] = to
	return true


## Takes building `id` off the land (it is pulled down, or its site taken up). Returns whether
## it was there.
func remove_building(id: StringName) -> bool:
	return _buildings.erase(String(id))


## The buildings that a morning of `today` finished: sites set down the day before, and
## upgrades bought the day before. [{ "id", "big": whether it was the upgrade }]
func finished_on(today: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id: StringName in building_ids():
		var entry: Dictionary = _buildings[String(id)]
		if int(entry["day"]) == today - 1:
			out.append({"id": id, "big": false})
		elif int(entry["big_day"]) == today - 1 and int(entry["big_day"]) > 0:
			out.append({"id": id, "big": true})
	return out


## Puts `count` hay in the silo, up to `most` in all. Returns how many went in.
func add_hay(count: int, most: int) -> int:
	var room: int = maxi(most - hay, 0)
	var added: int = clampi(count, 0, room)
	hay += added
	return added


## An animal of kind `kind_id` comes to the land (bought: it is in its building). Returns its
## place in the herd, or -1 for no kind.
func add_animal(kind_id: StringName) -> int:
	if kind_id == &"":
		return -1
	_animals.append(Herd.new_animal(kind_id))
	return _animals.size() - 1


## The animals, in the order they were bought: the herd's own records, which Herd and GameState
## change in place.
func animals() -> Array[Dictionary]:
	return _animals


## The animal at `index` in the herd, or {} for none.
func animal(index: int) -> Dictionary:
	return _animals[index] if index >= 0 and index < _animals.size() else {}


func animal_count() -> int:
	return _animals.size()


## The homestead as it is saved, each part row by row:
##   { "cleared": ["x,y", ...], "lying": { "x,y": item id },
##     "standing": { "x,y": { "item": id, "age": mornings } },
##     "buildings": { id: { "at": "x,y", "day": n, "big_day": n } }, "hay": n,
##     "animals": [ { "kind", "petted", "progress", "ready", "hungry" } ] }
## "lying" and "standing" are there only when something lies or stands (a homestead with
## nothing set down is saved as phase 1 saved it), and "age" only for what has seen a morning;
## "buildings" only when one is set down, "big_day" only for one with its upgrade, and "hay"
## only when the silo holds some; "animals" only when there is one.
func to_dict() -> Dictionary:
	var out: Dictionary = land.to_dict()
	out.merge(own_dict())
	return out


## What a save keeps of the homestead itself (N4): its buildings, its hay and its animals, each
## only when there is some. The cell layers are the land's (land.to_dict()).
func own_dict() -> Dictionary:
	var out: Dictionary = {}
	var buildings: Dictionary = {}
	for id: StringName in building_ids():
		var entry: Dictionary = _buildings[String(id)]
		var saved: Dictionary = {"at": Farm.key(entry["at"]), "day": int(entry["day"])}
		if int(entry["big_day"]) > 0:
			saved["big_day"] = int(entry["big_day"])
		buildings[String(id)] = saved
	if not buildings.is_empty():
		out["buildings"] = buildings
	if hay > 0:
		out["hay"] = hay
	if not _animals.is_empty():
		var herd: Array = []
		for one: Dictionary in _animals:
			herd.append({"kind": str(one["kind"]), "petted": bool(one["petted"]), "progress": int(one["progress"]),
				"ready": bool(one["ready"]), "hungry": bool(one["hungry"])})
		out["animals"] = herd
	return out


## Takes up a saved homestead in place of this one. Anything in it that doesn't read as what
## it should be is left out; a save with no homestead in it (or one that isn't what it should
## be) is a homestead with nothing cleared and nothing set down, and one from before things
## could be set down (phase 1's) has nothing set down. `layer_of` gives the layer an item id
## (String) belongs on (Placement.LYING, STANDING, or &"" for what is no placeable): a thing
## saved on another layer than its own, or that the game no longer has, is left out. Without
## it, every item is taken at its word.
func load_saved(saved: Variant, layer_of: Callable = Callable(), is_building: Callable = Callable(), is_animal: Callable = Callable()) -> void:
	land.load_saved(saved, layer_of)
	_buildings.clear()
	_animals.clear()
	hay = 0
	if typeof(saved) != TYPE_DICTIONARY:
		return
	# Phase 4's animals: a save from before them has none, and a kind the game no longer has is
	# left out (`is_animal`).
	var herd: Variant = (saved as Dictionary).get("animals")
	if typeof(herd) == TYPE_ARRAY:
		for one: Variant in (herd as Array):
			if typeof(one) != TYPE_DICTIONARY or typeof((one as Dictionary).get("kind")) != TYPE_STRING or str(one["kind"]).is_empty():
				continue
			if is_animal.is_valid() and not bool(is_animal.call(str(one["kind"]))):
				continue
			var kept: Dictionary = Herd.new_animal(StringName(str(one["kind"])))
			kept["petted"] = bool((one as Dictionary).get("petted", false))
			kept["progress"] = maxi(int((one as Dictionary).get("progress", 0)), 0)
			kept["ready"] = bool((one as Dictionary).get("ready", false))
			kept["hungry"] = bool((one as Dictionary).get("hungry", false))
			_animals.append(kept)
	# Phase 3's buildings and hay: a save from before them has none (each is read with a
	# default), and a building the game no longer has is left out (`is_building`).
	var buildings: Variant = (saved as Dictionary).get("buildings")
	if typeof(buildings) == TYPE_DICTIONARY:
		for id: Variant in (buildings as Dictionary):
			var entry: Variant = buildings[id]
			if typeof(entry) != TYPE_DICTIONARY or typeof((entry as Dictionary).get("at")) != TYPE_STRING:
				continue
			if is_building.is_valid() and not bool(is_building.call(str(id))):
				continue
			if put_building(StringName(str(id)), Farm.cell_of(str(entry["at"])), int((entry as Dictionary).get("day", 0))):
				_buildings[str(id)]["big_day"] = maxi(int((entry as Dictionary).get("big_day", 0)), 0)
	hay = maxi(int((saved as Dictionary).get("hay", 0)), 0) if typeof((saved as Dictionary).get("hay")) in [TYPE_INT, TYPE_FLOAT] else 0
