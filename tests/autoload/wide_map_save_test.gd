extends GdUnitTestSuite
## The save and the wide map (the wasteland pivot, N8): the Ploughlands keep a land of their own
## in the save as the three old zone maps do, written only once something is done there; the
## save is still version 7; and a version 7 save written by the game as it stood before N8 (its
## hero standing in the village where the new road now runs) loads with all it had, and he
## walks on from there into the Ploughlands.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const TEST_SLOT: int = 945
const OLD_SAVE: String = "res://tests/fixtures/saves/v7_before_the_wide_map.json"
const VILLAGE: String = "res://world/areas/village/village.tscn"
const PLOUGHLANDS: String = "res://world/areas/ploughlands/ploughlands.tscn"
const AREA: StringName = &"ploughlands"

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


func test_the_save_is_still_version_7_and_a_new_game_writes_nothing_of_the_ploughlands() -> void:
	assert_int(GameState.SAVE_VERSION).override_failure_message("N8 adds a map, not a field: no new version").is_equal(7)
	GameState.new_game()
	assert_dict(GameState.to_dict()["land"]).is_equal({"homestead": {"cleared": []}})
	assert_object(GameState.land_of(AREA)).override_failure_message("the map keeps a land of its own").is_not_null()
	assert_bool(GameState.zone_rules().has_zone(AREA)).is_true()
	# Looked at and left alone, it still writes nothing.
	assert_bool(GameState.is_dug(AREA, Vector2i(8, 26))).is_false()
	assert_dict(GameState.to_dict()["land"]).is_equal({"homestead": {"cleared": []}})


func test_what_is_done_on_the_ploughlands_is_kept_under_its_own_name() -> void:
	GameState.new_game()
	for item: Array in [[&"clay_wall", 2], [&"dirt_path", 1], [&"field_chest", 1], [&"oak_sapling", 1], [&"scrap", 5]]:
		GameState.add_item(item[0], item[1])
	assert_bool(GameState.set_down(AREA, Vector2i(8, 26), &"clay_wall")).is_true()
	assert_bool(GameState.set_down(AREA, Vector2i(9, 26), &"dirt_path")).is_true()
	assert_bool(GameState.set_down(AREA, Vector2i(10, 26), &"field_chest")).is_true()
	assert_bool(GameState.set_down(AREA, Vector2i(70, 43), &"oak_sapling")).override_failure_message("in the map's far corner: cells past the old maps' sizes").is_true()
	assert_str(GameState.store_put(&"scrap", GameState.chest_key(AREA, Vector2i(10, 26)))).is_equal("")
	assert_bool(GameState.dig(AREA, Vector2i(12, 26))).is_true()
	assert_bool(GameState.clear_debris(AREA, Vector2i(14, 24))).is_true()
	assert_bool(GameState.search(AREA, Vector2i(63, 22), &"hulk").is_empty()).override_failure_message("the Great Plough searched").is_false()
	GameState.start_next_day()
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	assert_int(int(saved["version"])).is_equal(7)
	assert_dict(saved["land"]["ploughlands"]).is_equal({
		"cleared": ["14,24"], "dug": ["12,26"], "lying": {"9,26": "dirt_path"},
		"standing": {"8,26": {"item": "clay_wall"}, "10,26": {"item": "field_chest"}, "70,43": {"item": "oak_sapling", "age": 1.0}},
		"chests": {"10,26": [{"id": "scrap", "count": 5.0}]},
	})
	assert_bool((saved["land"] as Dictionary).has("south_field")).override_failure_message("the other zones are untouched and unwritten").is_false()
	assert_bool((saved["searched"] as Dictionary).has("ploughlands/63,22")).is_true()
	GameState.clear()
	GameState.from_dict(saved)
	var land: Land = GameState.land_of(AREA)
	assert_that(land.standing_at(Vector2i(8, 26))).is_equal(&"clay_wall")
	assert_that(land.lying_at(Vector2i(9, 26))).is_equal(&"dirt_path")
	assert_that(land.standing_at(Vector2i(70, 43))).is_equal(&"oak_sapling")
	assert_int(land.age_at(Vector2i(70, 43))).is_equal(1)
	assert_bool(GameState.is_dug(AREA, Vector2i(12, 26))).is_true()
	assert_bool(GameState.is_debris_cleared(AREA, Vector2i(14, 24))).is_true()
	assert_bool(GameState.is_searched(AREA, Vector2i(63, 22), &"hulk")).is_true()
	assert_int(GameState.store(GameState.chest_key(AREA, Vector2i(10, 26))).count_of("scrap")).is_equal(5)
	assert_int(land.placed_count()).is_equal(4)
	assert_str(_plain(GameState.to_dict()["land"])).override_failure_message("saved again it reads the same").is_equal(_plain(saved["land"]))


func test_a_version_7_save_from_before_n8_loads_with_all_it_had() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVE))
	assert_int(int(old["version"])).is_equal(7)
	assert_bool((old["land"] as Dictionary).has("ploughlands")).override_failure_message("written before the map was").is_false()
	assert_str(JSON.stringify(old)).override_failure_message("it names the new map nowhere").not_contains("ploughlands")
	DirAccess.make_dir_recursive_absolute(SaveSystem.save_dir)
	var file: FileAccess = FileAccess.open(SaveSystem.slot_path(TEST_SLOT), FileAccess.WRITE)
	file.store_string(JSON.stringify(old, "\t"))
	file.close()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	assert_int(GameState.day).is_equal(2)
	assert_float(GameState.energy).is_equal(201.0)
	assert_float(GameState.thirst).is_equal(71.5)
	assert_int(GameState.item_count(&"coin")).is_equal(233)
	assert_int(GameState.mine().number).is_equal(808080)
	assert_str(_plain(GameState.player)).is_equal(_plain(old["player"]))
	# The three old zones, cell for cell: the camp on the south field with its chest, the
	# walls, the lamp post and the sapling in the Old Wood, the bench in the North Fields.
	var south: Land = GameState.land_of(&"south_field")
	for cell: Vector2i in [Vector2i(10, 6), Vector2i(10, 7), Vector2i(10, 8), Vector2i(11, 6), Vector2i(12, 6), Vector2i(14, 6)]:
		assert_that(south.standing_at(cell)).override_failure_message("a clay wall at %s" % cell).is_equal(&"clay_wall")
	assert_that(south.standing_at(Vector2i(13, 6))).is_equal(&"plank_door")
	assert_that(south.standing_at(Vector2i(11, 7))).is_equal(&"field_chest")
	assert_that(south.standing_at(Vector2i(12, 8))).is_equal(&"watch_fire")
	assert_that(south.lying_at(Vector2i(13, 8))).is_equal(&"dirt_path")
	assert_int(south.placed_count()).is_equal(10)
	assert_int(GameState.store(GameState.chest_key(&"south_field", Vector2i(11, 7))).count_of("scrap")).is_equal(14)
	assert_int(GameState.store(GameState.chest_key(&"south_field", Vector2i(11, 7))).count_of("glass")).is_equal(2)
	for cell: Vector2i in [Vector2i(12, 8), Vector2i(13, 8), Vector2i(13, 9)]:
		assert_bool(GameState.is_dug(&"south_field", cell)).is_true()
	var wood: Land = GameState.land_of(&"old_wood")
	assert_that(wood.standing_at(Vector2i(33, 3))).is_equal(&"lamp_post")
	assert_that(wood.standing_at(Vector2i(35, 3))).is_equal(&"oak_sapling")
	assert_int(wood.age_at(Vector2i(35, 3))).is_equal(1)
	assert_int(wood.placed_count()).is_equal(5)
	assert_that(GameState.land_of(&"north_fields").standing_at(Vector2i(2, 2))).is_equal(&"bench")
	assert_bool(GameState.is_searched(&"north_fields", Vector2i(30, 14), &"heap")).is_true()
	assert_bool(bool(GameState.get_flag(&"cut/north_fields/10,2"))).override_failure_message("the timber he cut").is_true()
	assert_int(GameState.homestead().placed_count()).is_equal(6)
	# The new map is as a new game finds it.
	var ploughlands: Land = GameState.land_of(AREA)
	assert_int(ploughlands.placed_count()).is_equal(0)
	assert_bool(ploughlands.is_untouched()).is_true()
	assert_bool(GameState.is_searched(AREA, Vector2i(63, 22), &"hulk")).is_false()
	# Saved again it says what it said.
	var again: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	assert_int(int(again["version"])).is_equal(7)
	for part: String in ["land", "homestead", "home", "inventory", "farm", "flags", "found", "searched", "mine", "quests", "skills", "bar", "player", "tips_seen", "friends"]:
		assert_str(_plain(again[part])).override_failure_message("'%s' reads as it did" % part).is_equal(_plain(old[part]))


func test_the_old_saves_hero_stands_on_the_new_road_and_walks_east_into_the_ploughlands() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVE))
	GameState.from_dict(old)
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	SaveSystem.current_slot = TEST_SLOT
	var village: AreaController = _load(VILLAGE)
	var at: Vector2i = Vector2i(30, 32)
	assert_that(village.player.motor.cell).override_failure_message("where the save left him").is_equal(at)
	assert_bool(village.grid.is_solid(at)).override_failure_message("the new road is open ground, as the grass there was").is_false()
	assert_bool(village.terrain.is_occupied(at)).is_false()
	assert_int(village.height_layer.get_cell_atlas_coords(at).y).override_failure_message("he stands on the new road").is_equal(GreyboxTiles.ROW_PATH)
	assert_str(Steps.walk_until_travel(village, Vector2.RIGHT, 1200)).override_failure_message("east along the road to its end").is_equal(PLOUGHLANDS)
	var land: AreaController = _load(PLOUGHLANDS)
	assert_that(land.player.motor.cell).is_equal(Vector2i(1, 21))
	# And he builds there at once with what the old save's pack held.
	assert_int(GameState.item_count(&"fence")).is_equal(3)
	assert_bool(GameState.set_down(AREA, Vector2i(8, 26), &"fence")).is_true()
	assert_int(GameState.land_of(AREA).placed_count()).is_equal(1)
	assert_int(GameState.land_of(&"south_field").placed_count()).override_failure_message("a map's own count").is_equal(10)


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area


## A value as text, its keys in order, so two can be compared whatever order they were made in.
static func _plain(value: Variant) -> String:
	return JSON.stringify(JSON.parse_string(JSON.stringify(value)), "", true)
