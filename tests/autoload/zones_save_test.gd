extends GdUnitTestSuite
## The zone maps' land in the save (the wasteland pivot, N6): each map with a zone keeps what is
## cleared for good and what is dug under "land.<area>", written only once something is done
## there, so a save with nothing done reads as it did before N6. The save is still version 7,
## and a version 7 save written by the game as it stood before N6 loads with all it had.

const TEST_SLOT: int = 994
const OLD_SAVE: String = "res://tests/fixtures/saves/v7_before_the_zones.json"
const ZONE_MAPS: Array[StringName] = [&"south_field", &"north_fields", &"old_wood"]
const OTHER_MAPS: Array[StringName] = [&"village", &"willowmere", &"quarry", &"quarry_3", &"keep", &"home"]

var _changed: Array[StringName] = []
var _homestead_changes: int = 0


func before_test() -> void:
	GameState.clear()
	SaveSystem.erase_slot(TEST_SLOT)
	_changed.clear()
	_homestead_changes = 0
	EventBus.land_changed.connect(_on_land_changed)
	EventBus.homestead_changed.connect(_on_homestead_changed)


func after_test() -> void:
	EventBus.land_changed.disconnect(_on_land_changed)
	EventBus.homestead_changed.disconnect(_on_homestead_changed)
	GameState.clear()
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	SaveSystem.erase_slot(TEST_SLOT)


func test_the_save_is_still_version_7_and_a_new_game_reads_as_before() -> void:
	assert_int(GameState.SAVE_VERSION).override_failure_message("N6 adds fields read with defaults: no new version").is_equal(7)
	GameState.new_game()
	assert_dict(GameState.to_dict()["land"]).override_failure_message("nothing done on the zones: only his own land").is_equal({"homestead": {"cleared": []}})


func test_each_zone_map_has_a_land_of_its_own_and_no_other_map_has() -> void:
	GameState.new_game()
	for area: StringName in ZONE_MAPS:
		assert_bool(GameState.has_land(area)).override_failure_message(String(area)).is_true()
		assert_object(GameState.land_of(area)).is_not_null()
		assert_bool(GameState.land_of(area).is_untouched()).is_true()
		assert_object(GameState.land_of(area)).override_failure_message("the same land each time").is_same(GameState.land_of(area))
		assert_object(GameState.land_of(area)).override_failure_message("not his own land's").is_not_same(GameState.homestead().land)
		assert_object(GameState.rock_rules(area)).is_same(GameState.zone_rules().rocks)
		assert_bool(GameState.homestead_rules().is_land(area)).override_failure_message("a zone map is not his own land").is_false()
	assert_object(GameState.land_of(&"south_field")).is_not_same(GameState.land_of(&"old_wood"))
	assert_bool(GameState.has_land(&"homestead")).is_true()
	assert_object(GameState.land_of(&"homestead")).is_same(GameState.homestead().land)
	assert_object(GameState.rock_rules(&"homestead")).is_same(GameState.homestead_rules())
	for area: StringName in OTHER_MAPS:
		assert_bool(GameState.has_land(area)).override_failure_message(String(area)).is_false()
		assert_object(GameState.land_of(area)).is_null()
		assert_object(GameState.rock_rules(area)).is_null()
		assert_bool(GameState.clear_debris(area, Vector2i(5, 5))).is_false()
		assert_bool(GameState.dig(area, Vector2i(5, 5))).is_false()
		assert_bool(GameState.is_dug(area, Vector2i(5, 5))).is_false()
		assert_bool(GameState.is_debris_cleared(area, Vector2i(5, 5))).is_false()
	assert_array(_changed).is_empty()


func test_digging_and_clearing_are_kept_by_map_and_told() -> void:
	GameState.new_game()
	assert_bool(GameState.dig(&"south_field", Vector2i(3, 2))).is_true()
	assert_bool(GameState.dig(&"south_field", Vector2i(3, 2))).override_failure_message("dug once").is_false()
	assert_bool(GameState.clear_debris(&"north_fields", Vector2i(1, 7))).is_true()
	assert_bool(GameState.clear_debris(&"north_fields", Vector2i(1, 7))).is_false()
	assert_array(_changed).override_failure_message("each told once, with its map").is_equal([&"south_field", &"north_fields"])
	assert_int(_homestead_changes).override_failure_message("his own land hears nothing of it").is_equal(0)
	assert_bool(GameState.is_dug(&"south_field", Vector2i(3, 2))).is_true()
	assert_bool(GameState.is_dug(&"north_fields", Vector2i(3, 2))).override_failure_message("a map's own cells").is_false()
	assert_bool(GameState.is_dug(&"homestead", Vector2i(3, 2))).is_false()
	assert_bool(GameState.is_debris_cleared(&"north_fields", Vector2i(1, 7))).is_true()
	assert_bool(GameState.is_debris_cleared(&"south_field", Vector2i(5, 7))).is_false()
	assert_bool(GameState.is_debris_cleared(&"homestead", Vector2i(5, 7))).is_false()
	# His own land is never dug (N6 digs on the zone maps only), and tells its own signal.
	assert_bool(GameState.dig(&"homestead", Vector2i(30, 13))).is_false()
	assert_bool(GameState.clear_debris(&"homestead", Vector2i(3, 4))).is_true()
	assert_int(_homestead_changes).is_equal(1)
	assert_int(_changed.size()).is_equal(2)
	# Through a save and back.
	assert_int(SaveSystem.save_to_slot(TEST_SLOT)).is_equal(OK)
	var on_disk: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SaveSystem.slot_path(TEST_SLOT)))
	assert_int(int(on_disk["version"])).is_equal(7)
	assert_dict(on_disk["land"]).is_equal({
		"homestead": {"cleared": ["3,4"]},
		"south_field": {"cleared": [], "dug": ["3,2"]},
		"north_fields": {"cleared": ["1,7"]},
	})
	var before: String = JSON.stringify(GameState.to_dict(), "", true)
	GameState.clear()
	assert_bool(GameState.is_dug(&"south_field", Vector2i(3, 2))).override_failure_message("a cleared game has dug nothing").is_false()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	assert_str(JSON.stringify(GameState.to_dict(), "", true)).is_equal(before)
	assert_bool(GameState.is_dug(&"south_field", Vector2i(3, 2))).is_true()
	assert_bool(GameState.is_debris_cleared(&"north_fields", Vector2i(1, 7))).is_true()
	assert_bool(GameState.land_of(&"old_wood").is_untouched()).is_true()
	# A new game forgets it all.
	GameState.new_game()
	for area: StringName in ZONE_MAPS:
		assert_bool(GameState.land_of(area).is_untouched()).override_failure_message("%s in a new game" % area).is_true()


func test_what_a_cell_gives_is_the_saves_own_and_the_same_each_time() -> void:
	GameState.new_game()
	GameState.mine().number = 424242
	var table: Array = GameState.zone_rules().dig_table()
	var something: int = 0
	for x: int in range(1, 30):
		var cell: Vector2i = Vector2i(x, 5)
		var found: Dictionary = GameState.dig_find(&"south_field", cell)
		assert_dict(found).is_equal(Digging.roll(424242, "dig/south_field/%d,5" % x, table))
		assert_dict(GameState.dig_find(&"south_field", cell)).override_failure_message("asked twice").is_equal(found)
		if not found.is_empty():
			something += 1
	assert_int(something).override_failure_message("some cells give something, some only earth").is_between(5, 25)
	# Digging the cell changes nothing about what it gives, nor does the day.
	var first: Dictionary = GameState.dig_find(&"south_field", Vector2i(3, 5))
	GameState.dig(&"south_field", Vector2i(3, 5))
	GameState.start_next_day()
	assert_dict(GameState.dig_find(&"south_field", Vector2i(3, 5))).is_equal(first)


func test_a_version_7_save_from_before_the_zones_loads_with_all_it_had() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVE))
	assert_int(int(old["version"])).is_equal(7)
	assert_array((old["land"] as Dictionary).keys()).override_failure_message("written before N6: only his own land").is_equal(["homestead"])
	DirAccess.make_dir_recursive_absolute(SaveSystem.save_dir)
	var file: FileAccess = FileAccess.open(SaveSystem.slot_path(TEST_SLOT), FileAccess.WRITE)
	file.store_string(JSON.stringify(old, "\t"))
	file.close()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	# Everything it had.
	assert_int(GameState.day).is_equal(2)
	assert_float(GameState.energy).is_equal(float(old["energy"]))
	assert_float(GameState.thirst).is_equal(float(old["thirst"]))
	assert_int(GameState.mine().number).is_equal(424242)
	assert_str(_plain(GameState.player)).is_equal(_plain(old["player"]))
	assert_str(_plain(GameState.searched)).is_equal(_plain(old["searched"]))
	for cell: Vector2i in [Vector2i(3, 4), Vector2i(36, 5), Vector2i(7, 17)]:
		assert_bool(GameState.is_debris_cleared(&"homestead", cell)).override_failure_message("%s is still cleared" % cell).is_true()
	assert_that(GameState.homestead().lying_at(Vector2i(33, 12))).is_equal(&"dirt_path")
	assert_that(GameState.homestead().standing_at(Vector2i(34, 12))).is_equal(&"fence")
	for row: Array in [[&"scrap", 7], [&"wire", 3], [&"glass", 4], [&"wood", 14], [&"stone", 11], [&"coin", 57], [&"sweet_water", 3]]:
		assert_int(GameState.item_count(row[0])).override_failure_message(String(row[0])).is_equal(row[1])
	assert_bool(GameState.farm().is_tilled(Vector2i(0, 0))).is_true()
	# And what it never had: nothing dug, nothing cleared on the zones.
	for area: StringName in ZONE_MAPS:
		assert_bool(GameState.land_of(area).is_untouched()).override_failure_message(String(area)).is_true()
	# Saved again it says what it said: the same version, the same land.
	var again: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	assert_int(int(again["version"])).is_equal(7)
	assert_str(_plain(again["land"])).is_equal(_plain(old["land"]))
	assert_str(_plain(again["inventory"])).is_equal(_plain(old["inventory"]))
	# He can dig in it at once.
	assert_bool(GameState.dig(&"south_field", Vector2i(2, 2))).is_true()
	assert_dict(GameState.to_dict()["land"]["south_field"]).is_equal({"cleared": [], "dug": ["2,2"]})


func test_a_land_in_a_save_that_makes_no_sense_is_no_trouble() -> void:
	GameState.new_game()
	var odd: Dictionary = GameState.to_dict()
	odd["land"] = {"south_field": "nonsense", "old_wood": {"dug": ["4,4", 9], "cleared": ["1,1"]}, "village": {"dug": ["2,2"]}}
	GameState.from_dict(odd)
	assert_bool(GameState.land_of(&"south_field").is_untouched()).is_true()
	assert_bool(GameState.is_dug(&"old_wood", Vector2i(4, 4))).is_true()
	assert_int(GameState.land_of(&"old_wood").dug_count()).is_equal(1)
	assert_bool(GameState.is_debris_cleared(&"old_wood", Vector2i(1, 1))).is_true()
	assert_bool(GameState.is_dug(&"village", Vector2i(2, 2))).override_failure_message("a map with no zone keeps nothing").is_false()
	assert_bool((GameState.to_dict()["land"] as Dictionary).has("village")).is_false()


func _plain(value: Variant) -> String:
	return JSON.stringify(JSON.parse_string(JSON.stringify(value)), "", true)


func _on_land_changed(area: StringName) -> void:
	_changed.append(area)


func _on_homestead_changed() -> void:
	_homestead_changes += 1
