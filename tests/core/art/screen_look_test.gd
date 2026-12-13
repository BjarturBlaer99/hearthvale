extends GdUnitTestSuite
## ScreenLook (the shaders plan, step 1): the vignette darkens only the corners, by multiplying,
## in whole game pixels, the same in every quarter; none in a dark area; its numbers are data.

const PICTURE: Vector2 = Vector2(640, 360)


func test_the_middle_is_untouched_and_nothing_is_brightened() -> void:
	var look: ScreenLook = ScreenLook.new()
	assert_float(look.vignette_at(Vector2(320, 180), PICTURE)).is_equal(1.0)
	assert_float(look.vignette_at(Vector2(319, 179), PICTURE)).is_equal(1.0)
	for y: int in range(0, 360, 9):
		for x: int in range(0, 640, 9):
			var shade: float = look.vignette_at(Vector2(x, y), PICTURE)
			assert_bool(shade <= 1.0 and shade >= 1.0 - look.vignette_corner).override_failure_message("(%d, %d) is x%f" % [x, y, shade]).is_true()


func test_the_middle_half_is_untouched_and_the_corners_darken_most() -> void:
	var look: ScreenLook = ScreenLook.new()
	# Half-way to a corner (share 0.5 of the half-diagonal) is still inside `from`.
	assert_float(look.vignette_at(Vector2(160, 90), PICTURE)).is_equal(1.0)
	var corner: float = look.vignette_at(Vector2(0, 0), PICTURE)
	assert_float(corner).override_failure_message("the very corner, a little short of the whole").is_between(1.0 - look.vignette_corner, 1.0 - look.vignette_corner * 0.95)
	# Further out is never lighter.
	var last: float = 1.0
	for step: int in range(0, 321, 8):
		var shade: float = look.vignette_at(Vector2(320 - step, 180 - step * 180.0 / 320.0), PICTURE)
		assert_bool(shade <= last + 0.000001).override_failure_message("lighter further out at %d" % step).is_true()
		last = shade
	# The sides' middles are darker than the middle's but lighter than the corners.
	var side: float = look.vignette_at(Vector2(0, 180), PICTURE)
	assert_bool(side <= 1.0 and side > corner).is_true()


func test_it_is_the_same_in_every_quarter() -> void:
	var look: ScreenLook = ScreenLook.new()
	for at: Vector2 in [Vector2(0, 0), Vector2(30, 12), Vector2(100, 300), Vector2(5, 200)]:
		var shade: float = look.vignette_at(at, PICTURE)
		assert_float(look.vignette_at(Vector2(639 - at.x, at.y), PICTURE)).is_equal_approx(shade, 0.000001)
		assert_float(look.vignette_at(Vector2(at.x, 359 - at.y), PICTURE)).is_equal_approx(shade, 0.000001)
		assert_float(look.vignette_at(Vector2(639 - at.x, 359 - at.y), PICTURE)).is_equal_approx(shade, 0.000001)


func test_it_comes_in_whole_game_pixels() -> void:
	var look: ScreenLook = ScreenLook.new()
	var pixel: Vector2 = Vector2(12, 7)
	var shade: float = look.vignette_at(pixel, PICTURE)
	for inside: Vector2 in [Vector2(0.0, 0.0), Vector2(0.34, 0.0), Vector2(0.67, 0.67), Vector2(0.99, 0.5)]:
		assert_float(look.vignette_at(pixel + inside, PICTURE)).is_equal(shade)


func test_a_dark_area_has_none_and_the_look_then_does_nothing() -> void:
	var look: ScreenLook = ScreenLook.new()
	assert_float(look.corner_for(true)).is_equal(0.0)
	assert_bool(look.does_nothing(true)).is_true()
	assert_float(look.corner_for(false)).is_equal(look.vignette_corner)
	assert_bool(look.does_nothing(false)).is_false()
	assert_float(look.vignette_at(Vector2(0, 0), PICTURE, look.corner_for(true))).is_equal(1.0)


func test_the_games_data_is_soft_and_has_no_problems() -> void:
	var data: Dictionary = DataRegistry.get_rules(DataRegistry.RULES_SCREEN)
	assert_bool(DataRegistry.RULE_SETS.has(DataRegistry.RULES_SCREEN)).is_true()
	assert_array(Array(ScreenLook.problems(data))).is_empty()
	var look: ScreenLook = GameState.screen_look()
	assert_float(look.vignette_from).override_failure_message("the middle half untouched (Q2)").is_equal(0.55)
	assert_float(look.vignette_corner).override_failure_message("about 12 per cent at the very corners (Q2)").is_equal(0.12)


func test_problems_name_what_is_wrong() -> void:
	assert_array(Array(ScreenLook.problems({}))).has_size(1)
	assert_array(Array(ScreenLook.problems({"vignette": {"from": 1.0, "corner": 0.1}}))).has_size(1)
	assert_array(Array(ScreenLook.problems({"vignette": {"from": 0.5, "corner": -0.1}}))).has_size(1)
	assert_array(Array(ScreenLook.problems({"vignette": {"from": 0.5, "corner": 0.1}}))).is_empty()
	var odd: ScreenLook = ScreenLook.new({"vignette": "none"})
	assert_float(odd.vignette_corner).override_failure_message("unusable: the defaults").is_equal(0.12)
