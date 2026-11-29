extends GdUnitTestSuite
## BowShot (attacks-shield-bow plan, step D; the user's "At the loose", 2026-11-29): the arrow
## leaves 0.15 s into a 0.45 s shot, and the pictures are the draw, the full draw and the loose.


func test_the_bow_draws_for_a_third_of_its_shot() -> void:
	var stats: Dictionary = DataRegistry.get_item(&"bow")["stats"]
	assert_float(BowShot.draw_of(stats)).is_equal(0.15)
	assert_float(BowShot.time_of(stats)).override_failure_message("the whole shot as before").is_equal(0.45)
	assert_float(BowShot.loose_at(stats)).is_equal_approx(1.0 / 3.0, 0.0001)


func test_what_the_data_leaves_out() -> void:
	assert_float(BowShot.draw_of({})).is_equal(BowShot.DEFAULT_DRAW)
	assert_float(BowShot.time_of({})).is_equal(BowShot.DEFAULT_COOLDOWN)
	assert_float(BowShot.loose_at({"draw": 1.0, "cooldown": 0.5})).override_failure_message("never past the shot's end").is_equal(1.0)


func test_the_pictures_go_draw_full_loose() -> void:
	var loose: float = 1.0 / 3.0
	assert_str(String(BowShot.pose(0.0, loose))).is_equal(String(BowShot.DRAW))
	assert_str(String(BowShot.pose(0.1, loose))).is_equal(String(BowShot.DRAW))
	assert_str(String(BowShot.pose(0.2, loose))).is_equal(String(BowShot.FULL))
	assert_str(String(BowShot.pose(loose, loose))).override_failure_message("the arrow away").is_equal(String(BowShot.LOOSE))
	assert_str(String(BowShot.pose(1.0, loose))).is_equal(String(BowShot.LOOSE))
