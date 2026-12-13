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


# --- Step 2: the grade --------------------------------------------------------

func _look() -> ScreenLook:
	return GameState.screen_look()


func _at(time: String) -> float:
	return float(GameState.day_clock().in_day(time))


func test_white_stays_white_and_black_stays_black_at_every_hour() -> void:
	var look: ScreenLook = _look()
	for hour: int in range(6, 26):
		var shift: Vector3 = look.grade_at(float(hour * 60), true)
		assert_that(ScreenLook.graded(Color.WHITE, shift)).override_failure_message("white at %d:00" % hour).is_equal(Color.WHITE)
		assert_that(ScreenLook.graded(Color.BLACK, shift)).override_failure_message("black at %d:00" % hour).is_equal(Color.BLACK)
		# The crypt's dark ambient (AreaLighting.DARK) is nearly black: it is barely moved.
		var dark: Color = ScreenLook.graded(AreaLighting.DARK, shift)
		assert_float(absf(dark.r - AreaLighting.DARK.r) + absf(dark.b - AreaLighting.DARK.b)).is_less(0.02)


func test_a_middle_tone_is_warmer_by_day_and_cooler_at_night() -> void:
	var look: ScreenLook = _look()
	var grey: Color = Color(0.5, 0.5, 0.5)
	var noon: Color = ScreenLook.graded(grey, look.grade_at(_at("12:00"), true))
	assert_bool(noon.r > grey.r and noon.b < grey.b).override_failure_message("noon: warmer, %s" % noon).is_true()
	var night: Color = ScreenLook.graded(grey, look.grade_at(_at("23:00"), true))
	assert_bool(night.b > grey.b and night.r < grey.r).override_failure_message("night: cooler, %s" % night).is_true()
	# A little: no part moves more than the rules' most.
	assert_float(absf(noon.r - grey.r)).is_less_equal(ScreenLook.MOST_SHIFT)


func test_it_eases_between_the_rules_hours() -> void:
	var look: ScreenLook = _look()
	var dusk: Vector3 = look.grade_at(_at("18:30"), true)
	var turned: Vector3 = look.grade_at(_at("19:45"), true)
	var between: Vector3 = look.grade_at(_at("19:07") + 0.5, true)
	assert_bool(between.x < dusk.x and between.x > turned.x).is_true()
	assert_that(look.grade_at(_at("01:30"), true)).override_failure_message("the small hours keep the night's").is_equal(look.grade_at(_at("21:00"), true))


func test_none_indoors_underground_or_in_the_dark() -> void:
	var look: ScreenLook = _look()
	assert_that(look.grade_at(_at("12:00"), false)).is_equal(Vector3.ZERO)
	assert_that(look.grade_at(_at("12:00"), true, true)).is_equal(Vector3.ZERO)
	assert_bool(look.does_nothing(true)).is_true()


func test_the_grade_is_most_in_the_middle_tones() -> void:
	assert_float(ScreenLook.grade_weight(0.5)).is_equal(1.0)
	assert_float(ScreenLook.grade_weight(0.0)).is_equal(0.0)
	assert_float(ScreenLook.grade_weight(1.0)).is_equal(0.0)
	assert_bool(ScreenLook.grade_weight(0.9) < ScreenLook.grade_weight(0.7)).is_true()
	assert_bool(ScreenLook.grade_weight(0.1) < ScreenLook.grade_weight(0.3)).is_true()


func test_a_broken_grade_is_named() -> void:
	var vignette: Dictionary = {"from": 0.5, "corner": 0.1}
	assert_array(Array(ScreenLook.problems({"vignette": vignette, "grade": "warm"}))).has_size(1)
	assert_array(Array(ScreenLook.problems({"vignette": vignette, "grade": [{"at": "noon", "shift": [0, 0, 0]}]}))).has_size(1)
	assert_array(Array(ScreenLook.problems({"vignette": vignette, "grade": [{"at": "12:00", "shift": [0.5, 0, 0]}]}))).has_size(1)
	assert_array(Array(ScreenLook.problems({"vignette": vignette, "grade": [{"at": "12:00", "shift": [0, 0, 0]}, {"at": "08:00", "shift": [0, 0, 0]}]}))).has_size(1)
	assert_array(Array(ScreenLook.problems({"vignette": vignette, "grade": [{"at": "21:00", "shift": [0, 0, 0]}, {"at": "01:00", "shift": [0, 0, 0]}]}))).override_failure_message("past midnight is later").is_empty()
	assert_array(ScreenLook.new({"vignette": vignette}).grade).override_failure_message("left out: none").is_empty()


# --- Step 3: the glow ---------------------------------------------------------

func _light(kind: StringName, at: Vector2 = Vector2(100, 50), radius: float = 30.0, flickers: bool = false) -> Dictionary:
	return AreaLighting.light(at, radius, Ambience.FIRE, kind, 0.4, flickers)


func test_the_emitters_are_the_glowing_lights_that_bloom() -> void:
	var look: ScreenLook = _look()
	var wisp: Dictionary = _light(AreaLighting.GLOW)
	wisp["bloom"] = false
	var shown: Array = [_light(AreaLighting.POOL), _light(AreaLighting.GLOW, Vector2(10, 20), 30.0, true), wisp, _light(AreaLighting.GLOW, Vector2(40, 8), 20.0)]
	var made: Array = look.emitters(shown, Transform2D.IDENTITY)
	assert_int(made.size()).override_failure_message("no pool, no wisp").is_equal(2)
	assert_that(made[0]["at"]).is_equal(Vector2(10, 20))
	assert_float(float(made[0]["radius"])).is_equal_approx(30.0 * look.glow_reach, 0.0001)
	# The flickering light and the steady one bloom alike.
	assert_float(float(made[0]["strength"])).is_equal(look.glow_strength)
	assert_float(float(made[1]["strength"])).is_equal(look.glow_strength)


func test_the_emitters_are_put_on_the_screen_by_the_camera() -> void:
	var look: ScreenLook = _look()
	var canvas: Transform2D = Transform2D(0.0, Vector2(2, 2), 0.0, Vector2(-30, 12))
	var made: Array = look.emitters([_light(AreaLighting.GLOW, Vector2(100, 50), 30.0)], canvas)
	assert_that(made[0]["at"]).is_equal(Vector2(170, 112))
	assert_float(float(made[0]["radius"])).is_equal_approx(look.bloom_radius(30.0) * 2.0, 0.0001)


func test_no_more_emitters_than_lights_may_be_shown() -> void:
	var shown: Array = []
	for i: int in 20:
		shown.append(_light(AreaLighting.GLOW, Vector2(i * 10, 0)))
	assert_int(_look().emitters(shown, Transform2D.IDENTITY).size()).is_equal(ScreenLook.MAX_EMITTERS)
	assert_int(ScreenLook.MAX_EMITTERS).is_equal(AreaLighting.MAX_LIGHTS)


func _ring(color: Color) -> Array:
	var out: Array = []
	for i: int in 8:
		out.append(color)
	return out


func test_a_pixel_with_only_dark_round_it_gets_no_glow() -> void:
	var look: ScreenLook = _look()
	assert_float(look.spread(AreaLighting.DARK, _ring(AreaLighting.DARK), _ring(AreaLighting.DARK))).is_equal(0.0)
	assert_float(look.spread(Color.BLACK, _ring(Color(0.6, 0.6, 0.6)), _ring(Color(0.6, 0.6, 0.6)))).override_failure_message("nothing under the threshold spills").is_equal(0.0)
	var added: Color = ScreenLook.glow_added(look.spread(AreaLighting.DARK, _ring(AreaLighting.DARK), _ring(AreaLighting.DARK)), Ambience.FIRE, look.glow_strength, 0.0)
	assert_float(added.r + added.g + added.b).is_equal(0.0)


func test_a_flame_spills_onto_what_is_beside_it() -> void:
	var look: ScreenLook = _look()
	var near: Array = _ring(AreaLighting.DARK)
	near[0] = Color(1.0, 0.9, 0.4)
	var spilled: float = look.spread(AreaLighting.DARK, near, _ring(AreaLighting.DARK))
	assert_float(spilled).is_greater(0.0)
	var far: Array = _ring(AreaLighting.DARK)
	far[0] = Color(1.0, 0.9, 0.4)
	assert_float(look.spread(AreaLighting.DARK, _ring(AreaLighting.DARK), far)).override_failure_message("two pixels off spills less").is_less(spilled)
	# What is bright already takes none: the flame keeps its own colours.
	assert_float(look.spread(Color.WHITE, _ring(Color.WHITE), _ring(Color.WHITE))).is_equal(0.0)
	assert_float(look.spread(AreaLighting.DARK, _ring(Color.WHITE), _ring(Color.WHITE))).is_equal(1.0)


func test_the_glow_fades_to_its_circle_s_edge() -> void:
	var look: ScreenLook = _look()
	var middle: Color = ScreenLook.glow_added(0.5, Ambience.FIRE, look.glow_strength, 0.0)
	var halfway: Color = ScreenLook.glow_added(0.5, Ambience.FIRE, look.glow_strength, 0.5)
	assert_float(middle.r).is_greater(halfway.r)
	assert_float(halfway.r).is_greater(0.0)
	assert_float(ScreenLook.glow_added(0.5, Ambience.FIRE, look.glow_strength, 1.0).r).is_equal(0.0)
	assert_float(ScreenLook.glow_added(0.5, Ambience.FIRE, look.glow_strength, 1.3).r).is_equal(0.0)


func test_a_bloom_stays_inside_its_light() -> void:
	var look: ScreenLook = _look()
	assert_float(look.glow_reach).is_greater(0.0)
	assert_float(look.glow_reach).is_less_equal(1.0)
	# The smallest glowing light (a crystal's 18) holds its bloom and the samples' reach.
	assert_float(look.bloom_radius(18.0) + ScreenLook.SAMPLE_REACH).is_less_equal(18.0)


func test_a_broken_glow_is_named() -> void:
	var vignette: Dictionary = {"from": 0.5, "corner": 0.1}
	assert_array(Array(ScreenLook.problems({"vignette": vignette, "glow": "soft"}))).has_size(1)
	assert_array(Array(ScreenLook.problems({"vignette": vignette, "glow": {"reach": 1.5, "threshold": 0.7, "strength": 1.0}}))).has_size(1)
	assert_array(Array(ScreenLook.problems({"vignette": vignette, "glow": {"reach": 0.6, "threshold": 1.0, "strength": 1.0}}))).has_size(1)
	assert_array(Array(ScreenLook.problems({"vignette": vignette, "glow": {"reach": 0.6, "threshold": 0.7, "strength": 9.0}}))).has_size(1)
	assert_array(Array(ScreenLook.problems({"vignette": vignette, "glow": {"reach": 0.6, "threshold": 0.7, "strength": 1.0}}))).is_empty()
	assert_array(_look().emitters([_light(AreaLighting.GLOW)], Transform2D.IDENTITY)).has_size(1)
	assert_array(ScreenLook.new({"vignette": vignette, "glow": {"reach": 0.6, "threshold": 0.7, "strength": 0.0}}).emitters([_light(AreaLighting.GLOW)], Transform2D.IDENTITY)).override_failure_message("no strength, no emitters").is_empty()
