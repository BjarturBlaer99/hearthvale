extends GdUnitTestSuite
## When a breakable is back after it is cut (the wasteland pivot, N6): on every visit, the next
## morning, after a number of days, or never.


func test_what_returns_says() -> void:
	assert_int(BreakableReturns.days({})).override_failure_message("left out: every visit").is_equal(BreakableReturns.EVERY_VISIT)
	assert_int(BreakableReturns.days({"returns": "daily"})).is_equal(1)
	assert_int(BreakableReturns.days({"returns": "never"})).is_equal(BreakableReturns.FOR_GOOD)
	assert_int(BreakableReturns.days({"returns": 4})).is_equal(4)
	assert_int(BreakableReturns.days({"returns": 4.0})).override_failure_message("a number read from JSON").is_equal(4)
	assert_bool(BreakableReturns.keeps_day({})).is_false()
	assert_bool(BreakableReturns.keeps_day({"returns": "never"})).override_failure_message("the land keeps what is gone for good, not a flag").is_false()
	assert_bool(BreakableReturns.keeps_day({"returns": "daily"})).is_true()
	assert_bool(BreakableReturns.keeps_day({"returns": 4})).is_true()


func test_a_daily_one_is_gone_today_and_back_tomorrow() -> void:
	var daily: Dictionary = {"returns": "daily"}
	assert_bool(BreakableReturns.is_gone(daily, 3, 3)).is_true()
	assert_bool(BreakableReturns.is_gone(daily, 3, 4)).is_false()
	assert_bool(BreakableReturns.is_gone(daily, 0, 3)).override_failure_message("never cut").is_false()


func test_one_that_waits_four_days_is_back_on_the_fourth_morning() -> void:
	var timber: Dictionary = {"returns": 4}
	for today: int in [5, 6, 7, 8]:
		assert_bool(BreakableReturns.is_gone(timber, 5, today)).override_failure_message("cut on day 5, day %d" % today).is_true()
	assert_bool(BreakableReturns.is_gone(timber, 5, 9)).override_failure_message("back on day 9").is_false()
	assert_bool(BreakableReturns.is_gone(timber, 5, 30)).is_false()
	assert_bool(BreakableReturns.is_gone(timber, 0, 1)).override_failure_message("never cut").is_false()


func test_the_others_keep_no_day() -> void:
	assert_bool(BreakableReturns.is_gone({}, 3, 3)).override_failure_message("every visit").is_false()
	assert_bool(BreakableReturns.is_gone({"returns": "never"}, 3, 3)).override_failure_message("for good is the land's to say").is_false()


func test_what_a_returns_may_say() -> void:
	for good: Variant in ["daily", "never", 2, 4, 30, 4.0]:
		assert_bool(BreakableReturns.is_valid(good)).override_failure_message("%s is allowed" % str(good)).is_true()
	for bad: Variant in ["weekly", "", 1, 0, -3, 2.5, true, null, [4]]:
		assert_bool(BreakableReturns.is_valid(bad)).override_failure_message("%s is refused" % str(bad)).is_false()
	assert_int(BreakableReturns.LEAST_DAYS).is_equal(2)
