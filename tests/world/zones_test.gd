extends GdUnitTestSuite
## The zones of the three countryside maps (the wasteland pivot, N6) and of the Ploughlands
## (N8): where each lies, what it
## keeps clear, and the promise it keeps. Were every cell of a zone walled up, nothing outside it
## would be cut off: each way in still reaches every other, and every person, chest, sign,
## thing to search, forage spot, door and heart piece is still reached. N7, which lets him
## build there, leans on this test.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const SIDES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
## Each map with a zone: its scene, its size, how many cells its zone has, and what stands
## there in a new game (dead scrub, thorn and rubble on zone cells; old timber outside it).
## A map may say its own "on_zone" (else ON_A_ZONE), how many "ways" in it has at the least
## (else two), and that its zone has no strip one cell wide ("squares": the Ploughlands).
const MAPS: Dictionary = {
	&"south_field": {"scene": "res://world/areas/south_field/south_field.tscn", "size": Vector2i(40, 28), "cells": 295,
		"heaps": [Vector2i(23, 25), Vector2i(4, 6), Vector2i(37, 14)], "timber": [Vector2i(13, 3), Vector2i(12, 25), Vector2i(31, 26)],
		"needs": ["NorthRoad", "CellarStairs", "BerriesA", "SearchHusk", "SearchTrunk", "SearchHeap", "SearchHeapB", "SearchHeapC"]},
	&"north_fields": {"scene": "res://world/areas/north_fields/north_fields.tscn", "size": Vector2i(40, 30), "cells": 243,
		"heaps": [Vector2i(30, 14), Vector2i(27, 3), Vector2i(15, 27)], "timber": [Vector2i(10, 2), Vector2i(32, 12), Vector2i(36, 27)],
		"needs": ["SouthRoad", "NorthRoad", "QuarryMouth", "RoadSign", "MeadowChest", "FieldsHeartPiece", "ShepherdEdda", "Shuttle",
			"BerriesA", "BerriesB", "SearchTrunk", "SearchHusk", "SearchHeap", "SearchHeapB", "SearchHeapC"]},
	&"old_wood": {"scene": "res://world/areas/old_wood/old_wood.tscn", "size": Vector2i(40, 30), "cells": 430,
		"heaps": [Vector2i(6, 10), Vector2i(34, 20), Vector2i(4, 26)], "timber": [Vector2i(4, 4), Vector2i(35, 7), Vector2i(26, 27)],
		"needs": ["SouthRoad", "KeepGate", "KeepChain", "ShrineWall", "HeartPiece", "MushroomsA", "MushroomsB", "MushroomsC", "MushroomsD",
			"SearchTrunk", "SearchHusk", "SearchHeap", "SearchHeapB", "SearchHeapC"]},
	# N8's wide map: more of everything, one way in, and counts of its own.
	&"ploughlands": {"scene": "res://world/areas/ploughlands/ploughlands.tscn", "size": Vector2i(80, 45), "cells": 1847,
		"heaps": [Vector2i(39, 36), Vector2i(45, 39), Vector2i(26, 24), Vector2i(2, 26), Vector2i(50, 19), Vector2i(78, 28)],
		"timber": [
			Vector2i(1, 12), Vector2i(1, 31), Vector2i(12, 43), Vector2i(30, 43), Vector2i(33, 1), Vector2i(55, 43),
			Vector2i(66, 1), Vector2i(78, 10), Vector2i(78, 37)],
		"on_zone": {&"weeds": 18, &"bush": 9, &"rock": 12}, "ways": 1, "squares": true,
		"needs": [
			"WestRoad", "RoadSign", "SearchTrunk", "SearchTrunkB", "SearchTrunkC", "SearchTrunkD", "SearchTrunkE",
			"SearchHusk", "SearchHuskB", "SearchHuskC", "SearchHuskD", "SearchHut", "SearchHutB", "SearchHeap", "SearchHeapB",
			"SearchHeapC", "SearchHeapD", "SearchHeapE", "SearchHeapF", "SearchHulk", "SearchHulkB", "SearchHulkC",
			"SearchHulkD", "SearchHulkE", "GreatPlough", "DiggingWheel", "GreatGear", "SplitBoiler", "Crane", "WaterTower",
			"Tank", "StackBoiler"]},
}
const ON_A_ZONE: Dictionary = {&"weeds": 6, &"bush": 3, &"rock": 4}
## The maps that have no zone: nothing of N6 is on them.
const NO_ZONE: Array[String] = [
	"res://world/areas/village/village.tscn", "res://world/areas/willowmere/willowmere.tscn",
	"res://world/areas/homestead/homestead.tscn", "res://world/areas/quarry_1/quarry_1.tscn",
]

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()


func test_the_rules_name_the_four_maps() -> void:
	assert_array(GameState.zone_rules().areas()).is_equal(MAPS.keys())


func test_south_field_has_its_zone() -> void:
	_check_the_zone(&"south_field")


func test_north_fields_has_its_zone() -> void:
	_check_the_zone(&"north_fields")


func test_old_wood_has_its_zone() -> void:
	_check_the_zone(&"old_wood")


func test_the_ploughlands_have_their_zone() -> void:
	_check_the_zone(&"ploughlands")


func test_the_ploughlands_zone_is_half_the_map_and_more_than_the_old_three() -> void:
	var others: int = 0
	for id: StringName in MAPS:
		if id != &"ploughlands":
			others += int(MAPS[id]["cells"])
	var cells: int = int(MAPS[&"ploughlands"]["cells"])
	assert_int(cells).is_greater(others)
	assert_int(cells * 2).override_failure_message("half the map's 3,600 cells").is_greater(80 * 45)


func test_south_fields_zone_walled_up_cuts_off_nothing() -> void:
	_check_the_promise(&"south_field")


func test_north_fields_zone_walled_up_cuts_off_nothing() -> void:
	_check_the_promise(&"north_fields")


func test_old_woods_zone_walled_up_cuts_off_nothing() -> void:
	_check_the_promise(&"old_wood")


func test_the_ploughlands_zone_walled_up_cuts_off_nothing() -> void:
	_check_the_promise(&"ploughlands")


func test_the_other_maps_have_no_zone() -> void:
	for path: String in NO_ZONE:
		var area: AreaController = _load(path)
		assert_bool(area.zone.is_empty()).override_failure_message("%s has no zone" % path).is_true()
		assert_int(area.zone_rows.size()).is_equal(0)
		assert_object(area.dug).override_failure_message("%s shows no dug earth" % path).is_null()
		assert_bool(GameState.zone_rules().has_zone(area.area_id)).is_false()


## Where the zone lies, and what it keeps clear: the plan's rules, asked of the baked mask.
func _check_the_zone(id: StringName) -> void:
	var map: Dictionary = MAPS[id]
	var area: AreaController = _load(map["scene"])
	var zone: Zone = area.zone
	assert_that(area.area_id).is_equal(id)
	assert_that(area.grid.size).is_equal(map["size"])
	assert_that(zone.size()).override_failure_message("a row of text for each row of cells").is_equal(map["size"])
	assert_int(zone.count()).override_failure_message("%s: the zone's cells" % id).is_equal(map["cells"])
	assert_object(area.dug).override_failure_message("dug earth is drawn here").is_not_null()
	var layer: TileMapLayer = area.height_layer
	var decor: TileMapLayer = area.get_node(^"Decor")
	for cell: Vector2i in zone.cells():
		# Waste ground only: never the vegetable patch (the North Fields' fenced one) or the rails
		# before the quarry's mouth, which are flat pictures on open ground and somebody's.
		var laid: Vector2i = decor.get_cell_atlas_coords(cell)
		assert_bool(laid == GreyboxTiles.coords("crops") or laid.y == GreyboxTiles.ROW_QUARRY_DECOR).override_failure_message("%s: %s is waste ground, not a vegetable patch or rails" % [id, cell]).is_false()
		# Open level ground, with open level ground on all eight sides: never the map's edge, a
		# bank, a cliff's foot, stairs, a wall, a dead lamp post or anything else that stands.
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				var beside: Vector2i = cell + Vector2i(dx, dy)
				var open: bool = area.grid.in_bounds(beside) and not area.grid.is_solid(beside) and not area.grid.is_ramp(beside) and area.grid.height_at(beside) == 0
				assert_bool(open).override_failure_message("%s: %s beside the zone cell %s is open level ground" % [id, beside, cell]).is_true()
				# Never a road or a path, nor the verge beside one.
				assert_bool(layer.get_cell_atlas_coords(beside).y == GreyboxTiles.ROW_PATH).override_failure_message("%s: %s is no road's verge" % [id, cell]).is_false()
		assert_int(layer.get_cell_atlas_coords(cell).y).override_failure_message("%s: %s is plain ground" % [id, cell]).is_equal(GreyboxTiles.ROW_GROUND)
		assert_object(area.exit_at(cell)).is_null()
		# No ragged ends: a zone cell has two zone cells beside it.
		var beside_it: int = 0
		for side: Vector2i in SIDES:
			if zone.has(cell + side):
				beside_it += 1
		assert_int(beside_it).override_failure_message("%s: %s has zone cells beside it" % [id, cell]).is_greater_equal(2)
		# No strip one cell wide (the Ploughlands): the cell is a corner of a square of four.
		if bool(map.get("squares", false)):
			var squared: bool = false
			for corner: Vector2i in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i.ZERO]:
				squared = squared or (zone.has(cell + corner) and zone.has(cell + corner + Vector2i.RIGHT)
					and zone.has(cell + corner + Vector2i.DOWN) and zone.has(cell + corner + Vector2i.ONE))
			assert_bool(squared).override_failure_message("%s: %s is no strip one cell wide" % [id, cell]).is_true()
	# The ways in and the cells before them.
	for entry: Node in area.get_node(^"Entries").get_children():
		_is_clear_round(id, zone, GridBody.cell_of((entry as Node2D).position), 2, "the way in %s" % entry.name)
	# What stands on the map, and what stands on the zone.
	var on_zone: Dictionary = {}
	var timber: Array[Vector2i] = []
	var heaps: Array[Vector2i] = []
	for child: Node in area.interactables.get_children():
		if not child is Node2D or child is ItemDrop:
			continue
		var cell: Vector2i = child.call(&"cell") if child.has_method(&"cell") else GridBody.cell_of((child as Node2D).position)
		if child is AreaExit:
			for dy: int in (child as AreaExit).size.y:
				for dx: int in (child as AreaExit).size.x:
					_is_clear_round(id, zone, cell + Vector2i(dx, dy), 2, "the exit %s" % child.name)
		elif child is Rock:
			assert_bool(zone.has(cell)).override_failure_message("%s: rubble at %s stands on the zone" % [id, cell]).is_true()
			assert_that((child as Rock).kind).is_equal(&"rock")
			on_zone[&"rock"] = int(on_zone.get(&"rock", 0)) + 1
		elif child is Breakable and (child as Breakable).is_for_good():
			assert_bool(zone.has(cell)).override_failure_message("%s: %s at %s stands on the zone" % [id, (child as Breakable).breakable_id, cell]).is_true()
			on_zone[(child as Breakable).breakable_id] = int(on_zone.get((child as Breakable).breakable_id, 0)) + 1
		elif child is Breakable:
			# What comes back (grass, a branch, a stump, a pot, old timber) is never on the zone,
			# nor is the cell beside it.
			_is_clear_round(id, zone, cell, 1, "%s" % (child as Breakable).breakable_id)
			if (child as Breakable).breakable_id == &"timber":
				timber.append(cell)
		elif child is Critter:
			assert_bool(zone.has(cell)).override_failure_message("%s: a critter's cell %s is kept clear" % [id, cell]).is_false()
		elif child is Villager:
			_is_clear_round(id, zone, cell, int(child.get(&"reach")) + 1, "%s, and where they walk" % child.name)
		else:
			# A person, a chest, a sign, a thing to search, a forage spot, a door, a pickup, a
			# heart piece, a monster's place: its cell and every cell round it.
			_is_clear_round(id, zone, cell, 1, String(child.name))
			if child is Searchable and (child as Searchable).kind == &"heap":
				heaps.append(cell)
	var wanted: Dictionary = map.get("on_zone", ON_A_ZONE)
	assert_dict(on_zone).override_failure_message("%s: dead scrub, thorn and rubble on the zone" % id).is_equal(wanted)
	var standing: int = 0
	for kind: StringName in wanted:
		standing += int(wanted[kind])
	assert_int(area.debris().size()).is_equal(standing)
	assert_array(timber).override_failure_message("%s: old timber" % id).contains_exactly_in_any_order(map["timber"])
	assert_array(heaps).override_failure_message("%s: scrap heaps" % id).contains_exactly_in_any_order(map["heaps"])
	assert_bool(GameState.land_of(id).is_untouched()).override_failure_message("a new game has done nothing here").is_true()


func _is_clear_round(id: StringName, zone: Zone, centre: Vector2i, radius: int, what: String) -> void:
	for dy: int in range(-radius, radius + 1):
		for dx: int in range(-radius, radius + 1):
			assert_bool(zone.has(centre + Vector2i(dx, dy))).override_failure_message("%s: %s is kept clear (%s at %s)" % [id, centre + Vector2i(dx, dy), what, centre]).is_false()


## The promise. Everything he can clear or open is counted open (scrub, thorn, rubble, timber,
## grass; the keep's chain, the shrine's cracked wall), so the floods ask only what the ground
## and the zone allow. Then every cell of the zone is counted a wall.
func _check_the_promise(id: StringName) -> void:
	var area: AreaController = _load(MAPS[id]["scene"])
	var zone: Zone = area.zone
	var needed: Array = []          # [name, cell]: what must still be reached, or stood beside
	var ways: Array[Vector2i] = []
	for child: Node in area.interactables.get_children():
		if not child is Node2D or child is ItemDrop or child is Enemy or child is Critter:
			continue
		var cell: Vector2i = child.call(&"cell") if child.has_method(&"cell") else GridBody.cell_of((child as Node2D).position)
		if child is Breakable or child is Rock:
			area.terrain.set_occupied(cell, false)
			if child is Breakable and not (child as Breakable).is_for_good():
				needed.append([String(child.name), cell])
			continue
		if child is DungeonDoor:
			area.terrain.set_occupied(cell, false)
			area.terrain.set_sealed(cell, false)
		if child is AreaExit:
			for dy: int in (child as AreaExit).size.y:
				for dx: int in (child as AreaExit).size.x:
					ways.append(cell + Vector2i(dx, dy))
		needed.append([String(child.name), cell])
	var entries: Array[Vector2i] = []
	for entry: Node in area.get_node(^"Entries").get_children():
		entries.append(GridBody.cell_of((entry as Node2D).position))
	assert_int(entries.size()).is_greater_equal(int(MAPS[id].get("ways", 2)))
	assert_int(needed.size()).override_failure_message("%s has things to reach" % id).is_greater(10)
	# The things the story, a quest or a day needs are on that list at all.
	var names: Array = needed.map(func(thing: Array) -> String: return thing[0])
	for wanted: String in MAPS[id]["needs"]:
		assert_bool(names.has(wanted)).override_failure_message("%s: %s is among what must be reached" % [id, wanted]).is_true()
	var open: Dictionary = _flood(area, entries[0], {})
	var walls: Dictionary = {}
	for cell: Vector2i in zone.cells():
		walls[cell] = true
	var walled: Dictionary = _flood(area, entries[0], walls)
	assert_int(walled.size()).override_failure_message("the walled flood is a real one").is_greater(300)
	# Nothing outside the zone is cut off.
	var lost: Array[Vector2i] = []
	for cell: Vector2i in open:
		if not zone.has(cell) and not walled.has(cell):
			lost.append(cell)
	assert_array(lost).override_failure_message("%s: walled up, the zone cuts off %s" % [id, str(lost)]).is_empty()
	assert_int(open.size() - walled.size()).override_failure_message("only the zone's own cells are lost").is_equal(zone.count())
	# Each way in still reaches every other.
	for entry: Vector2i in entries:
		assert_bool(walled.has(entry)).override_failure_message("%s: the way in at %s" % [id, entry]).is_true()
	# (A way out is a cell he walks onto, or, for the keep's gate, a door he walks up to.)
	for way: Vector2i in ways:
		assert_bool(walled.has(way) == open.has(way)).override_failure_message("%s: the way out at %s" % [id, way]).is_true()
	# And everything a quest or a day needs is still reached: stood on, or stood beside.
	for thing: Array in needed:
		var reached: bool = walled.has(thing[1])
		for side: Vector2i in SIDES:
			reached = reached or walled.has((thing[1] as Vector2i) + side)
		assert_bool(reached).override_failure_message("%s: %s at %s is still reached" % [id, thing[0], thing[1]]).is_true()


## The cells he can walk to from `start`, counting each of `walls` a wall.
func _flood(area: AreaController, start: Vector2i, walls: Dictionary) -> Dictionary:
	var seen: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for side: Vector2i in SIDES:
			var next: Vector2i = cell + side
			if seen.has(next) or walls.has(next) or not area.terrain.check_move(cell, next).is_allowed():
				continue
			seen[next] = true
			queue.append(next)
	return seen


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area
