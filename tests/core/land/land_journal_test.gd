extends GdUnitTestSuite
## A land keeps a short journal of the cells where something was set down or taken up (N7), so
## whoever draws it looks only at what changed: with hundreds of things on a map, one more is
## the work of one cell and its neighbours, not of them all.

const STANDING: StringName = &"standing"
const LYING: StringName = &"lying"


func test_a_new_land_has_touched_nothing() -> void:
	var land: Land = Land.new()
	assert_int(land.serial()).is_equal(0)
	assert_bool(land.knows_since(0)).is_true()
	assert_array(land.touched_since(0)).is_empty()
	assert_bool(land.knows_since(1)).override_failure_message("a look from the future is no look").is_false()
	assert_bool(land.knows_since(-1)).override_failure_message("nor one never made").is_false()


func test_setting_down_and_taking_up_are_written_in_order() -> void:
	var land: Land = Land.new()
	assert_bool(land.set_down(Vector2i(3, 4), STANDING, &"fence")).is_true()
	assert_bool(land.set_down(Vector2i(5, 4), LYING, &"dirt_path")).is_true()
	assert_int(land.serial()).is_equal(2)
	assert_array(land.touched_since(0)).is_equal([Vector2i(3, 4), Vector2i(5, 4)])
	var seen: int = land.serial()
	assert_array(land.touched_since(seen)).override_failure_message("nothing since the last look").is_empty()
	assert_that(land.take_up(Vector2i(3, 4), STANDING)).is_equal(&"fence")
	assert_array(land.touched_since(seen)).is_equal([Vector2i(3, 4)])
	assert_array(land.touched_since(0)).override_failure_message("a cell touched twice is told once").is_equal([Vector2i(3, 4), Vector2i(5, 4)])
	# What changes nothing is not written: a thing set on a taken cell, nothing taken up.
	seen = land.serial()
	assert_bool(land.set_down(Vector2i(5, 4), LYING, &"stone_path")).is_false()
	assert_that(land.take_up(Vector2i(9, 9), STANDING)).is_equal(&"")
	assert_int(land.serial()).is_equal(seen)
	# Clearing and digging are not things set down: whoever draws them listens for themselves.
	land.clear(Vector2i(1, 1))
	land.dig(Vector2i(2, 2))
	assert_int(land.serial()).is_equal(seen)


func test_a_move_touches_both_cells() -> void:
	var land: Land = Land.new()
	land.set_down(Vector2i(3, 4), STANDING, &"fence")
	var seen: int = land.serial()
	assert_bool(land.move(Vector2i(3, 4), Vector2i(7, 4), STANDING)).is_true()
	assert_array(land.touched_since(seen)).contains_exactly_in_any_order([Vector2i(3, 4), Vector2i(7, 4)])


func test_the_journal_is_short_and_an_old_look_is_told_to_look_at_everything() -> void:
	var land: Land = Land.new()
	assert_int(Land.JOURNAL_MOST).is_equal(256)
	for i: int in 300:
		land.set_down(Vector2i(i, 0), STANDING, &"fence")
	assert_int(land.serial()).is_equal(300)
	assert_bool(land.knows_since(0)).override_failure_message("the first look is too long ago").is_false()
	assert_array(land.touched_since(0)).is_empty()
	assert_bool(land.knows_since(299)).is_true()
	assert_array(land.touched_since(299)).is_equal([Vector2i(299, 0)])
	assert_bool(land.knows_since(300)).is_true()
	assert_array(land.touched_since(300)).is_empty()
	# It forgot the older half, never the newest.
	var kept: int = 0
	for seen: int in 300:
		if land.knows_since(seen):
			kept += 1
	assert_int(kept).override_failure_message("between half and all of JOURNAL_MOST").is_between(Land.JOURNAL_MOST / 2, Land.JOURNAL_MOST)


func test_a_load_and_a_mornings_growth_make_every_look_too_old() -> void:
	var land: Land = Land.new()
	land.set_down(Vector2i(3, 4), STANDING, &"oak_sapling")
	land.set_down(Vector2i(4, 4), STANDING, &"fence")
	var seen: int = land.serial()
	# A morning in which nothing grew changed nothing to draw.
	assert_bool(land.grow({})).is_false()
	assert_bool(land.knows_since(seen)).is_true()
	assert_bool(land.grow({"oak_sapling": 4})).is_true()
	assert_bool(land.knows_since(seen)).override_failure_message("a sapling is a morning older: look again").is_false()
	seen = land.serial()
	assert_bool(land.knows_since(seen)).is_true()
	var saved: Dictionary = land.to_dict()
	land.load_saved(saved)
	assert_bool(land.knows_since(seen)).override_failure_message("a load may have changed everything").is_false()
	assert_that(land.standing_at(Vector2i(4, 4))).is_equal(&"fence")
	# And from the new look on, it is followed again.
	seen = land.serial()
	land.take_up(Vector2i(4, 4), STANDING)
	assert_array(land.touched_since(seen)).is_equal([Vector2i(4, 4)])


func test_the_cells_of_a_layer_are_given_without_sorting() -> void:
	var land: Land = Land.new()
	assert_array(land.cells_on(STANDING)).is_empty()
	land.set_down(Vector2i(9, 2), STANDING, &"fence")
	land.set_down(Vector2i(1, 7), STANDING, &"gate")
	land.set_down(Vector2i(1, 7), LYING, &"dirt_path")
	assert_array(land.cells_on(STANDING)).contains_exactly_in_any_order([Vector2i(9, 2), Vector2i(1, 7)])
	assert_array(land.cells_on(LYING)).is_equal([Vector2i(1, 7)])
	assert_array(land.cells_on(&"floating")).is_empty()
	assert_int(land.placed_count()).is_equal(3)
