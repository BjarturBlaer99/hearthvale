extends GdUnitTestSuite
## Land (the wasteland pivot, N4; save version 7): the cells of one map that he has cleared for
## good and what he has set down there, lying and standing. The homestead keeps its own in one
## (Homestead.land); a later phase gives one to every map he may dig and build on.


func test_a_cell_cleared_stays_cleared_and_is_cleared_once() -> void:
	var land: Land = Land.new()
	assert_bool(land.is_untouched()).is_true()
	assert_bool(land.clear(Vector2i(5, 9))).is_true()
	assert_bool(land.clear(Vector2i(5, 9))).override_failure_message("cleared once").is_false()
	assert_bool(land.is_cleared(Vector2i(5, 9))).is_true()
	assert_bool(land.is_cleared(Vector2i(9, 5))).is_false()
	assert_int(land.cleared_count()).is_equal(1)
	assert_bool(land.is_untouched()).is_false()


func test_a_cell_takes_one_lying_and_one_standing_thing() -> void:
	var land: Land = Land.new()
	assert_bool(land.set_down(Vector2i(3, 3), Placement.LYING, &"stone_path")).is_true()
	assert_bool(land.set_down(Vector2i(3, 3), Placement.LYING, &"wood_floor")).override_failure_message("one lying thing to a cell").is_false()
	assert_bool(land.set_down(Vector2i(3, 3), Placement.STANDING, &"oak_sapling", 2)).is_true()
	assert_that(land.lying_at(Vector2i(3, 3))).is_equal(&"stone_path")
	assert_that(land.standing_at(Vector2i(3, 3))).is_equal(&"oak_sapling")
	assert_that(land.thing_at(Vector2i(3, 3), Placement.STANDING)).is_equal(&"oak_sapling")
	assert_int(land.age_at(Vector2i(3, 3))).is_equal(2)
	assert_int(land.placed_count()).is_equal(2)
	assert_bool(land.move(Vector2i(3, 3), Vector2i(4, 3), Placement.STANDING)).is_true()
	assert_that(land.standing_at(Vector2i(3, 3))).is_equal(&"")
	assert_int(land.age_at(Vector2i(4, 3))).override_failure_message("a sapling keeps its mornings when moved").is_equal(2)
	assert_that(land.take_up(Vector2i(4, 3), Placement.STANDING)).is_equal(&"oak_sapling")
	assert_that(land.take_up(Vector2i(4, 3), Placement.STANDING)).is_equal(&"")
	assert_int(land.placed_count()).is_equal(1)


func test_it_goes_to_a_dictionary_and_back() -> void:
	var land: Land = Land.new()
	land.clear(Vector2i(28, 17))
	land.clear(Vector2i(5, 9))
	land.set_down(Vector2i(33, 12), Placement.LYING, &"stone_path")
	land.set_down(Vector2i(34, 12), Placement.STANDING, &"fence")
	land.set_down(Vector2i(35, 12), Placement.STANDING, &"oak_sapling", 3)
	var saved: Dictionary = land.to_dict()
	assert_array(saved["cleared"]).is_equal(["5,9", "28,17"])
	var again: Land = Land.new()
	again.load_saved(JSON.parse_string(JSON.stringify(saved)))
	assert_dict(again.to_dict()).is_equal(saved)
	assert_int(again.age_at(Vector2i(35, 12))).is_equal(3)
	assert_bool(again.is_cleared(Vector2i(28, 17))).is_true()
	# A land with nothing set down says only what is cleared, and one never saved is untouched.
	assert_dict(Land.new().to_dict()).is_equal({"cleared": []})
	var bare: Land = Land.new()
	bare.load_saved(null)
	assert_bool(bare.is_untouched()).is_true()
	bare.load_saved({"cleared": "nonsense", "lying": 4})
	assert_bool(bare.is_untouched()).override_failure_message("a save that makes no sense is an untouched land").is_true()


func test_a_cell_dug_stays_dug_and_is_dug_once() -> void:
	# N6: the fourth layer, the cells dug with the shovel.
	var land: Land = Land.new()
	assert_bool(land.is_dug(Vector2i(4, 7))).is_false()
	assert_bool(land.dig(Vector2i(4, 7))).is_true()
	assert_bool(land.dig(Vector2i(4, 7))).override_failure_message("dug once").is_false()
	assert_bool(land.dig(Vector2i(-1, 3))).override_failure_message("no cell at all").is_false()
	assert_bool(land.is_dug(Vector2i(4, 7))).is_true()
	assert_bool(land.is_dug(Vector2i(7, 4))).is_false()
	assert_int(land.dug_count()).is_equal(1)
	assert_bool(land.is_untouched()).override_failure_message("a dug land is touched").is_false()
	# Dug is not cleared, and cleared is not dug.
	assert_bool(land.is_cleared(Vector2i(4, 7))).is_false()
	land.clear(Vector2i(9, 9))
	assert_bool(land.is_dug(Vector2i(9, 9))).is_false()
	land.dig(Vector2i(2, 1))
	land.dig(Vector2i(30, 1))
	assert_array(land.dug_cells()).override_failure_message("row by row").is_equal([Vector2i(2, 1), Vector2i(30, 1), Vector2i(4, 7)])


func test_dug_cells_go_to_a_dictionary_and_back_and_an_older_save_has_none() -> void:
	var land: Land = Land.new()
	land.clear(Vector2i(5, 9))
	assert_bool(land.to_dict().has("dug")).override_failure_message("nothing dug: the save reads as it did before N6").is_false()
	land.dig(Vector2i(12, 3))
	land.dig(Vector2i(3, 2))
	var saved: Dictionary = land.to_dict()
	assert_array(saved["dug"]).is_equal(["3,2", "12,3"])
	assert_array(saved["cleared"]).is_equal(["5,9"])
	var again: Land = Land.new()
	again.load_saved(JSON.parse_string(JSON.stringify(saved)))
	assert_dict(again.to_dict()).is_equal(saved)
	assert_bool(again.is_dug(Vector2i(12, 3))).is_true()
	assert_bool(again.is_cleared(Vector2i(5, 9))).is_true()
	# Loading over a dug land forgets what was dug; a save from before N6 has no dug cells.
	again.load_saved({"cleared": ["5,9"]})
	assert_int(again.dug_count()).is_equal(0)
	assert_bool(again.is_cleared(Vector2i(5, 9))).is_true()
	again.load_saved({"cleared": [], "dug": "nonsense"})
	assert_bool(again.is_untouched()).is_true()
	again.load_saved({"dug": ["4,4", 7, "4,4"]})
	assert_int(again.dug_count()).override_failure_message("only cells, each once").is_equal(1)
