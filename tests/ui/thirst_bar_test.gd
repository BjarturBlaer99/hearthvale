extends GdUnitTestSuite
## The thirst bar (the wasteland pivot, N4): a short bar drawn in code, under the energy bar.
## Where it sits on the HUD and how it follows the game is tests/world/thirst_world_test.gd's.


func test_it_fills_by_the_share_of_the_bar() -> void:
	var bar: ThirstBar = auto_free(ThirstBar.new())
	add_child(bar)
	assert_that(bar.custom_minimum_size).override_failure_message("room for the drop and the bar").is_equal(Vector2(ThirstBar.BAR_X + ThirstBar.WIDTH + 2, ThirstBar.HEIGHT + 2))
	bar.set_thirst(100.0, 100.0, 30.0)
	assert_float(bar.fraction()).is_equal(1.0)
	assert_int(bar.filled()).is_equal(ThirstBar.WIDTH)
	bar.set_thirst(25.0, 100.0, 30.0)
	assert_float(bar.fraction()).is_equal(0.25)
	assert_int(bar.filled()).is_equal(10)
	bar.set_thirst(0.4, 100.0, 30.0)
	assert_int(bar.filled()).override_failure_message("a drop left still shows a pixel").is_equal(1)
	bar.set_thirst(0.0, 100.0, 30.0)
	assert_int(bar.filled()).is_equal(0)
	bar.set_thirst(250.0, 100.0, 30.0)
	assert_float(bar.fraction()).override_failure_message("never over full").is_equal(1.0)
	bar.set_thirst(50.0, 0.0, 30.0)
	assert_float(bar.fraction()).override_failure_message("a bar of nothing is empty, not an error").is_equal(0.0)


func test_it_is_blue_and_turns_red_under_the_rules_line() -> void:
	var bar: ThirstBar = auto_free(ThirstBar.new())
	add_child(bar)
	bar.set_thirst(30.0, 100.0, 30.0)
	assert_bool(bar.is_low()).override_failure_message("30 is not yet thirsty").is_false()
	assert_that(bar.shown_color()).is_equal(ThirstBar.FULL_COLOR)
	bar.set_thirst(29.0, 100.0, 30.0)
	assert_bool(bar.is_low()).is_true()
	assert_that(bar.shown_color()).is_equal(ThirstBar.LOW_COLOR)
	assert_that(ThirstBar.LOW_COLOR).override_failure_message("the energy bar's own red").is_equal(EnergyBar.LOW_COLOR)
	assert_bool(ThirstBar.FULL_COLOR.b > ThirstBar.FULL_COLOR.r).override_failure_message("water is blue: not the energy bar's green").is_true()
	# Told no line, it is never low: the line is the rules', not a share of the bar.
	bar.set_thirst(4.0, 100.0)
	assert_bool(bar.is_low()).is_false()
	assert_that(bar.shown_color()).is_equal(ThirstBar.FULL_COLOR)
