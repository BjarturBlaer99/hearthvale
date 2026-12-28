extends GdUnitTestSuite
## ThirstRules (the wasteland pivot, N4): how the thirst bar runs down, when he is thirsty and
## what that does to what work costs, and what the flask holds. The numbers are the game's own
## (data/rules/thirst.json), each a working choice.

const THIRST_RULES: String = "res://data/rules/thirst.json"

var _data: Dictionary
var _rules: ThirstRules


func before_test() -> void:
	_data = JSON.parse_string(FileAccess.get_file_as_string(THIRST_RULES))
	_rules = ThirstRules.new(_data)


func test_the_rules_are_the_games_own_and_the_fallbacks_match_them() -> void:
	assert_array(ThirstRules.problems(_data)).is_empty()
	assert_float(_rules.maximum).is_equal(100.0)
	assert_float(_rules.per_hour).is_equal(4.0)
	assert_float(_rules.per_energy).is_equal(0.15)
	assert_float(_rules.night).is_equal(10.0)
	assert_float(_rules.thirsty_below).is_equal(30.0)
	assert_float(_rules.thirsty_cost).is_equal(1.25)
	assert_float(_rules.parched_cost).is_equal(1.5)
	assert_int(_rules.flask).is_equal(4)
	var bare: ThirstRules = ThirstRules.new()
	for name: String in ["maximum", "per_hour", "per_energy", "night", "thirsty_below", "thirsty_cost", "parched_cost", "flask"]:
		assert_float(float(bare.get(name))).override_failure_message("the fallback for %s" % name).is_equal(float(_rules.get(name)))


func test_the_day_work_and_the_night_run_the_bar_down() -> void:
	assert_float(_rules.after_time(100.0, 60.0)).override_failure_message("an hour of the clock").is_equal(96.0)
	assert_float(_rules.after_time(100.0, 20.0 * 60.0)).override_failure_message("a whole day awake, 06:00 to 02:00, takes most of a bar").is_equal(20.0)
	assert_float(_rules.after_time(1.0, 600.0)).override_failure_message("never under nothing").is_equal(0.0)
	assert_float(_rules.after_time(40.0, -30.0)).override_failure_message("a clock set back gives nothing").is_equal(40.0)
	assert_float(_rules.after_work(100.0, 100.0)).override_failure_message("a hundred points of energy spent").is_equal(85.0)
	assert_float(_rules.after_work(100.0, 300.0)).override_failure_message("a whole bar of energy worked away is under half the thirst bar").is_equal(55.0)
	assert_float(_rules.after_work(50.0, -20.0)).is_equal(50.0)
	assert_float(_rules.after_night(100.0)).is_equal(90.0)
	assert_float(_rules.after_night(4.0)).is_equal(0.0)
	assert_float(_rules.after_drink(40.0, 35.0)).is_equal(75.0)
	assert_float(_rules.after_drink(90.0, 35.0)).override_failure_message("never over a full bar").is_equal(100.0)
	assert_float(_rules.after_drink(40.0, -5.0)).is_equal(40.0)
	assert_float(_rules.kept(140.0)).is_equal(100.0)
	assert_float(_rules.kept(-3.0)).is_equal(0.0)


func test_thirsty_under_thirty_and_parched_at_nothing() -> void:
	assert_bool(_rules.is_thirsty(30.0)).override_failure_message("30 is not yet thirsty").is_false()
	assert_bool(_rules.is_thirsty(29.9)).is_true()
	assert_bool(_rules.is_parched(0.1)).is_false()
	assert_bool(_rules.is_parched(0.0)).is_true()
	assert_bool(_rules.is_thirsty(0.0)).override_failure_message("parched is thirsty too").is_true()
	assert_float(_rules.cost_factor(100.0)).is_equal(1.0)
	assert_float(_rules.cost_factor(30.0)).is_equal(1.0)
	assert_float(_rules.cost_factor(29.0)).override_failure_message("thirsty, work costs a quarter more").is_equal(1.25)
	assert_float(_rules.cost_factor(0.0)).override_failure_message("parched, half as much again").is_equal(1.5)
	assert_bool(_rules.wants_drink(99.0)).is_true()
	assert_bool(_rules.wants_drink(100.0)).is_false()


func test_thirst_never_makes_work_cheaper_whatever_the_data_says() -> void:
	var odd: ThirstRules = ThirstRules.new({"thirsty": {"below": 30, "cost": 0.5}, "parched": {"cost": 0.2}})
	assert_float(odd.cost_factor(10.0)).is_equal(1.0)
	assert_float(odd.cost_factor(0.0)).is_equal(1.0)
	var lower: ThirstRules = ThirstRules.new({"thirsty": {"below": 30, "cost": 1.4}, "parched": {"cost": 1.1}})
	assert_float(lower.cost_factor(0.0)).override_failure_message("parched is never cheaper than thirsty").is_equal(1.4)


func test_the_flask_holds_four_drinks_of_both_waters_together() -> void:
	assert_int(_rules.room(0, 0)).is_equal(4)
	assert_int(_rules.room(1, 2)).is_equal(1)
	assert_int(_rules.room(3, 3)).is_equal(0)
	assert_int(_rules.room(-2, 0)).is_equal(4)


func test_a_well_fills_the_flask_and_pours_out_what_was_foul() -> void:
	assert_dict(_rules.filled(ThirstRules.CLEAN, 0, 0)).is_equal({"sweet": 4, "ditch": 0, "added": 4, "poured": 0})
	assert_dict(_rules.filled(ThirstRules.CLEAN, 1, 3)).is_equal({"sweet": 4, "ditch": 0, "added": 3, "poured": 3})
	assert_dict(_rules.filled(ThirstRules.CLEAN, 4, 0)).is_equal({"sweet": 4, "ditch": 0, "added": 0, "poured": 0})
	assert_dict(_rules.filled(ThirstRules.CLEAN, 0, 4)).override_failure_message("a flask of ditch water comes away sweet").is_equal({"sweet": 4, "ditch": 0, "added": 4, "poured": 4})


func test_ditch_water_fills_only_the_room_there_is_and_never_fouls_the_sweet() -> void:
	assert_dict(_rules.filled(ThirstRules.FOUL, 0, 0)).is_equal({"sweet": 0, "ditch": 4, "added": 4, "poured": 0})
	assert_dict(_rules.filled(ThirstRules.FOUL, 3, 0)).is_equal({"sweet": 3, "ditch": 1, "added": 1, "poured": 0})
	assert_dict(_rules.filled(ThirstRules.FOUL, 2, 2)).is_equal({"sweet": 2, "ditch": 2, "added": 0, "poured": 0})
	assert_dict(_rules.filled(&"wine", 1, 1)).override_failure_message("a kind it doesn't know changes nothing").is_equal({"sweet": 1, "ditch": 1, "added": 0, "poured": 0})


func test_rules_that_cant_be_used_are_named() -> void:
	assert_array(ThirstRules.problems({})).is_not_empty()
	var bad: Dictionary = _data.duplicate(true)
	bad["thirsty"]["cost"] = 0.8
	assert_str("\n".join(ThirstRules.problems(bad))).contains("never makes work cheaper")
	bad = _data.duplicate(true)
	bad["thirsty"]["below"] = 100
	assert_str("\n".join(ThirstRules.problems(bad))).contains("always be thirsty")
	bad = _data.duplicate(true)
	bad["parched"]["cost"] = 1.1
	assert_str("\n".join(ThirstRules.problems(bad))).contains("no less than")
	bad = _data.duplicate(true)
	bad["flask"] = 2.5
	assert_str("\n".join(ThirstRules.problems(bad))).contains("whole number of drinks")
	bad = _data.duplicate(true)
	bad["per_hour"] = -1
	assert_str("\n".join(ThirstRules.problems(bad))).contains("per_hour")
