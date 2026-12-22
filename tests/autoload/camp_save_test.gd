extends GdUnitTestSuite
## What is built in the zones, in the save (the wasteland pivot, N7): each zone map's land
## keeps what lies and stands there, as his own land always did, and the chests that stand on a
## land keep their things by map and cell ("land.<area>.chests"). The save is still version 7:
## every new field is read with a default, a save with nothing built reads as it did, and a
## version 7 save written by the game as it stood before N7 loads with all it had.

const TEST_SLOT: int = 948
const OLD_SAVE: String = "res://tests/fixtures/saves/v7_before_building_in_the_zones.json"
const FARM: String = "res://world/areas/homestead/homestead.tscn"
const Steps: GDScript = preload("res://tests/support/area_steps.gd")

var _area: Node


func before_test() -> void:
	GameState.clear()
	SaveSystem.erase_slot(TEST_SLOT)


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	SaveSystem.erase_slot(TEST_SLOT)


func test_the_save_is_still_version_7_and_a_new_game_reads_as_before() -> void:
	assert_int(GameState.SAVE_VERSION).override_failure_message("N7 adds fields read with defaults: no new version").is_equal(7)
	GameState.new_game()
	assert_dict(GameState.to_dict()["land"]).is_equal({"homestead": {"cleared": []}})
	# A chest looked into and left empty writes nothing.
	GameState.store(GameState.chest_key(&"south_field", Vector2i(2, 2)))
	assert_dict(GameState.to_dict()["land"]).is_equal({"homestead": {"cleared": []}})


func test_what_is_built_in_a_zone_is_kept_by_map() -> void:
	GameState.new_game()
	for item: Array in [[&"clay_wall", 3], [&"plank_door", 1], [&"dirt_path", 2], [&"oak_sapling", 1], [&"field_chest", 2], [&"watch_fire", 1], [&"stone", 9], [&"scrap", 3]]:
		GameState.add_item(item[0], item[1])
	assert_bool(GameState.set_down(&"south_field", Vector2i(2, 2), &"clay_wall")).is_true()
	assert_bool(GameState.set_down(&"south_field", Vector2i(3, 2), &"plank_door")).is_true()
	assert_bool(GameState.set_down(&"south_field", Vector2i(3, 2), &"dirt_path")).override_failure_message("a path under the door").is_true()
	assert_bool(GameState.set_down(&"south_field", Vector2i(4, 2), &"field_chest")).is_true()
	assert_bool(GameState.set_down(&"old_wood", Vector2i(2, 3), &"oak_sapling")).is_true()
	assert_bool(GameState.set_down(&"old_wood", Vector2i(3, 3), &"field_chest")).is_true()
	assert_bool(GameState.set_down(&"north_fields", Vector2i(2, 2), &"watch_fire")).is_true()
	assert_bool(GameState.set_down(&"village", Vector2i(2, 2), &"clay_wall")).override_failure_message("a map with no zone keeps no land").is_false()
	assert_str(GameState.store_put(&"stone", GameState.chest_key(&"south_field", Vector2i(4, 2)))).is_equal("")
	assert_str(GameState.store_put(&"scrap", GameState.chest_key(&"old_wood", Vector2i(3, 3)))).is_equal("")
	GameState.start_next_day()
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	assert_int(int(saved["version"])).is_equal(7)
	assert_dict(saved["land"]["south_field"]).is_equal({
		"cleared": [], "lying": {"3,2": "dirt_path"},
		"standing": {"2,2": {"item": "clay_wall"}, "3,2": {"item": "plank_door"}, "4,2": {"item": "field_chest"}},
		"chests": {"4,2": [{"id": "stone", "count": 9.0}]},
	})
	assert_dict(saved["land"]["old_wood"]).is_equal({
		"cleared": [], "standing": {"2,3": {"item": "oak_sapling", "age": 1.0}, "3,3": {"item": "field_chest"}},
		"chests": {"3,3": [{"id": "scrap", "count": 3.0}]},
	})
	assert_dict(saved["land"]["north_fields"]).is_equal({"cleared": [], "standing": {"2,2": {"item": "watch_fire"}}})
	assert_dict(saved["land"]["homestead"]).override_failure_message("his own land holds none of it").is_equal({"cleared": []})
	assert_bool((saved["homestead"] as Dictionary).has("chests")).override_failure_message("a field chest is not a shed's").is_false()
	# Through the file and back: the same save, word for word.
	SaveSystem.current_slot = TEST_SLOT
	assert_int(SaveSystem.save_to_slot(TEST_SLOT)).is_equal(OK)
	var before: String = JSON.stringify(GameState.to_dict(), "", true)
	GameState.clear()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	assert_str(JSON.stringify(GameState.to_dict(), "", true)).is_equal(before)
	assert_that(GameState.land_of(&"south_field").standing_at(Vector2i(3, 2))).is_equal(&"plank_door")
	assert_that(GameState.land_of(&"south_field").lying_at(Vector2i(3, 2))).is_equal(&"dirt_path")
	assert_int(GameState.land_of(&"old_wood").age_at(Vector2i(2, 3))).is_equal(1)
	assert_int(GameState.store(GameState.chest_key(&"south_field", Vector2i(4, 2))).count_of("stone")).is_equal(9)
	assert_int(GameState.store(GameState.chest_key(&"south_field", Vector2i(4, 2))).slots).is_equal(12)
	assert_bool(GameState.chest_holds(&"old_wood", Vector2i(3, 3))).is_true()
	assert_bool(GameState.chest_holds(&"south_field", Vector2i(3, 3))).override_failure_message("a map's own cells").is_false()


func test_a_save_that_names_a_chest_where_none_stands_loses_nothing_else() -> void:
	GameState.new_game()
	GameState.add_item(&"field_chest", 1)
	GameState.add_item(&"stone", 4)
	GameState.set_down(&"south_field", Vector2i(4, 2), &"field_chest")
	GameState.store_put(&"stone", GameState.chest_key(&"south_field", Vector2i(4, 2)))
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	# Written by hand: things under a cell where a wall stands, under one where nothing does,
	# things that are no stacks, and a chest on a map that keeps no land.
	saved["land"]["south_field"]["standing"]["5,2"] = {"item": "clay_wall"}
	saved["land"]["south_field"]["chests"]["5,2"] = [{"id": "stone", "count": 3}]
	saved["land"]["south_field"]["chests"]["9,9"] = [{"id": "stone", "count": 3}]
	saved["land"]["south_field"]["chests"]["4,2"].append("a rock")
	saved["land"]["village"] = {"cleared": [], "chests": {"1,1": [{"id": "stone", "count": 3}]}}
	saved["land"]["north_fields"] = {"cleared": [], "chests": "full"}
	GameState.clear()
	GameState.from_dict(saved)
	assert_int(GameState.store(GameState.chest_key(&"south_field", Vector2i(4, 2))).count_of("stone")).override_failure_message("the chest that stands keeps its stone").is_equal(4)
	assert_bool(GameState.chest_holds(&"south_field", Vector2i(5, 2))).override_failure_message("a wall is no chest").is_false()
	assert_bool(GameState.chest_holds(&"south_field", Vector2i(9, 9))).is_false()
	assert_bool(GameState.chest_holds(&"village", Vector2i(1, 1))).is_false()
	assert_dict(GameState.to_dict()["land"]["south_field"]["chests"]).is_equal({"4,2": [{"id": "stone", "count": 4}]})
	assert_that(GameState.take_up(&"south_field", Vector2i(5, 2), Placement.STANDING)).override_failure_message("the wall is taken up as any wall").is_equal(&"clay_wall")


func test_a_version_7_save_from_before_n7_loads_with_all_it_had() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVE))
	assert_int(int(old["version"])).is_equal(7)
	for area: String in ["south_field", "old_wood"]:
		assert_bool((old["land"][area] as Dictionary).has("standing") or (old["land"][area] as Dictionary).has("lying") or (old["land"][area] as Dictionary).has("chests")).override_failure_message(
			"written before N7: nothing built on %s" % area).is_false()
	DirAccess.make_dir_recursive_absolute(SaveSystem.save_dir)
	var file: FileAccess = FileAccess.open(SaveSystem.slot_path(TEST_SLOT), FileAccess.WRITE)
	file.store_string(JSON.stringify(old, "\t"))
	file.close()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	assert_int(GameState.day).is_equal(3)
	assert_float(GameState.energy).is_equal(188.0)
	assert_float(GameState.thirst).is_equal(64.5)
	assert_int(GameState.mine().number).is_equal(717171)
	assert_str(_plain(GameState.player)).is_equal(_plain(old["player"]))
	# His own land, cell for cell: the yard, the saplings' mornings, the buildings, the hay, the
	# hens, the shed's chest and furnace, the chest at home.
	var land: Homestead = GameState.homestead()
	for x: int in range(32, 36):
		assert_that(land.lying_at(Vector2i(x, 12))).is_equal(&"dirt_path")
	assert_that(land.lying_at(Vector2i(34, 13))).is_equal(&"flower_bed_red")
	for row: Array in [[Vector2i(32, 10), &"fence"], [Vector2i(33, 10), &"fence"], [Vector2i(34, 10), &"gate"], [Vector2i(35, 10), &"fence"],
			[Vector2i(36, 10), &"fence"], [Vector2i(36, 11), &"fence"], [Vector2i(36, 12), &"lamp_post"], [Vector2i(32, 13), &"hedge"],
			[Vector2i(33, 13), &"bench"], [Vector2i(36, 13), &"oak_sapling"], [Vector2i(37, 13), &"oak_sapling"]]:
		assert_that(land.standing_at(row[0])).override_failure_message("%s stands at %s" % [row[1], row[0]]).is_equal(row[1])
	assert_int(land.age_at(Vector2i(36, 13))).is_equal(2)
	assert_int(land.placed_count()).is_equal(16)
	for id: StringName in [&"coop", &"shed", &"silo"]:
		assert_bool(GameState.is_built(id)).override_failure_message("the %s stands" % id).is_true()
	assert_that(land.building_at(&"coop")).is_equal(Vector2i(20, 3))
	assert_int(land.hay).is_equal(7)
	assert_int(land.animals().size()).is_equal(2)
	assert_int(GameState.store(&"shed_a").count_of("stone")).is_equal(70)
	assert_int(GameState.store(&"shed_a").count_of("fibre")).is_equal(30)
	assert_int(GameState.store(&"shed_a").slots).override_failure_message("a shed's chest is as big as it was").is_equal(24)
	assert_bool(GameState.furnace(&"shed").is_burning(2)).is_true()
	assert_int(GameState.store().count_of("clay")).is_equal(11)
	# The zones as they were: cleared and dug, with nothing built.
	assert_bool(GameState.is_debris_cleared(&"south_field", Vector2i(4, 1))).is_true()
	assert_bool(GameState.is_dug(&"south_field", Vector2i(6, 3))).is_true()
	assert_bool(GameState.is_dug(&"old_wood", Vector2i(2, 2))).is_true()
	for area: StringName in [&"south_field", &"north_fields", &"old_wood"]:
		assert_int(GameState.land_of(area).placed_count()).override_failure_message(String(area)).is_equal(0)
	# Saved again it says what it said.
	var again: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	assert_int(int(again["version"])).is_equal(7)
	for part: String in ["land", "homestead", "home", "inventory", "farm", "flags", "found", "searched", "mine", "quests", "skills", "bar"]:
		assert_str(_plain(again[part])).override_failure_message("'%s' reads as it did" % part).is_equal(_plain(old[part]))
	# The farm loads as it did: every fence in its place, the gate walked through.
	GameState.update_player(&"homestead", Vector2i(30, 13))
	var farm: AreaController = _load(FARM)
	assert_int(farm.placed.standing_count()).is_equal(11)
	assert_bool(farm.terrain.is_occupied(Vector2i(33, 10))).is_true()
	assert_bool(farm.terrain.is_occupied(Vector2i(34, 10))).override_failure_message("the gate").is_false()
	assert_int(farm.placed.joined_at(Vector2i(33, 10))).is_equal(PlacedArt.EAST | PlacedArt.WEST)
	assert_object(farm.placed.standing_node(Vector2i(36, 12))).override_failure_message("the lamp post").is_not_null()
	# And he can build in a zone at once, in the dug cell.
	GameState.add_item(&"clay_wall", 1)
	assert_bool(GameState.set_down(&"south_field", Vector2i(5, 2), &"clay_wall")).is_true()
	assert_that(GameState.land_of(&"south_field").standing_at(Vector2i(5, 2))).is_equal(&"clay_wall")


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area


## A value as text, its keys in order, so two can be compared whatever order they were made in.
static func _plain(value: Variant) -> String:
	return JSON.stringify(JSON.parse_string(JSON.stringify(value)), "", true)
