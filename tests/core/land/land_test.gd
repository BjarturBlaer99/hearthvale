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
