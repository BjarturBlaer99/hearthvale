extends GdUnitTestSuite
## Tips (the UI plan's step 4, P2): next() picks the first tip not yet seen, in its order, whose
## checks all hold: the area, what is in hand, what he carries, a condition, the energy and the
## hour out of doors.

const HOE: Dictionary = {"id": "hoe", "type": "tool"}
const SEEDS: Dictionary = {"id": "turnip_seeds", "type": "seed"}
const FENCE: Dictionary = {"id": "fence", "type": "placeable"}


func _tip(id: String, order: int, when: Dictionary) -> Dictionary:
	return {"id": id, "order": order, "words": "Words.", "when": when}


func _context(extra: Dictionary = {}) -> Dictionary:
	var context: Dictionary = {
		"area": &"village", "holding": {}, "carrying": [], "energy": 300.0, "minute": 720.0,
		"day_starts": 360, "outdoors": true, "seen": [],
		"condition": func(condition: Dictionary) -> bool: return bool(condition.get("met", false)),
	}
	context.merge(extra, true)
	return context


func test_the_area_check() -> void:
	var tip: Dictionary = _tip("a", 1, {"area": "home"})
	assert_bool(Tips.holds(tip, _context({"area": &"home"}))).is_true()
	assert_bool(Tips.holds(tip, _context({"area": &"village"}))).is_false()


func test_holding_takes_an_id_a_type_or_a_list_and_an_empty_hand_holds_nothing() -> void:
	assert_bool(Tips.holds(_tip("a", 1, {"holding": "hoe"}), _context({"holding": HOE}))).is_true()
	assert_bool(Tips.holds(_tip("a", 1, {"holding": "seed"}), _context({"holding": SEEDS}))).is_true()
	assert_bool(Tips.holds(_tip("a", 1, {"holding": ["copper_hoe", "hoe"]}), _context({"holding": HOE}))).is_true()
	assert_bool(Tips.holds(_tip("a", 1, {"holding": "seed"}), _context({"holding": HOE}))).is_false()
	assert_bool(Tips.holds(_tip("a", 1, {"holding": "tool"}), _context())).override_failure_message("nothing in hand").is_false()


func test_carrying_looks_through_the_whole_pack() -> void:
	var tip: Dictionary = _tip("a", 1, {"carrying": ["placeable", "kit"]})
	assert_bool(Tips.holds(tip, _context({"carrying": [HOE, FENCE]}))).is_true()
	assert_bool(Tips.holds(tip, _context({"carrying": [HOE, SEEDS]}))).is_false()
	assert_bool(Tips.holds(tip, _context())).is_false()


func test_the_condition_check_asks_the_context() -> void:
	assert_bool(Tips.holds(_tip("a", 1, {"condition": {"met": true}}), _context())).is_true()
	assert_bool(Tips.holds(_tip("a", 1, {"condition": {"met": false}}), _context())).is_false()
	assert_bool(Tips.holds(_tip("a", 1, {"condition": {"met": true}}), _context({"condition": Callable()}))).override_failure_message("no way to ask: not met").is_false()


func test_the_condition_is_asked_only_when_the_other_checks_hold() -> void:
	var asked: Array[int] = [0]
	var counting: Callable = func(_condition: Dictionary) -> bool:
		asked[0] += 1
		return true
	var tip: Dictionary = {"id": "a", "order": 1, "words": "W.", "when": {"condition": {}, "area": "home"}}
	assert_bool(Tips.holds(tip, _context({"condition": counting}))).is_false()
	assert_int(asked[0]).override_failure_message("in the village, the condition is never read").is_equal(0)
	assert_bool(Tips.holds(tip, _context({"condition": counting, "area": &"home"}))).is_true()
	assert_int(asked[0]).is_equal(1)


func test_energy_below_is_strictly_under() -> void:
	var tip: Dictionary = _tip("a", 1, {"energy_below": 25})
	assert_bool(Tips.holds(tip, _context({"energy": 24.9}))).is_true()
	assert_bool(Tips.holds(tip, _context({"energy": 25.0}))).is_false()


func test_from_hour_holds_out_of_doors_from_that_hour_into_the_small_hours() -> void:
	var tip: Dictionary = _tip("a", 1, {"from_hour": "20:00"})
	assert_bool(Tips.holds(tip, _context({"minute": 1199.0}))).is_false()
	assert_bool(Tips.holds(tip, _context({"minute": 1200.0}))).is_true()
	assert_bool(Tips.holds(tip, _context({"minute": 1530.0}))).override_failure_message("01:30 is still that night").is_true()
	assert_bool(Tips.holds(tip, _context({"minute": 1300.0, "outdoors": false}))).override_failure_message("indoors").is_false()
	var small_hours: Dictionary = _tip("b", 1, {"from_hour": "01:00"})
	assert_bool(Tips.holds(small_hours, _context({"minute": 1300.0}))).is_false()
	assert_bool(Tips.holds(small_hours, _context({"minute": 1500.0}))).is_true()
	assert_int(Tips.minute_of("20:00", 360)).is_equal(1200)
	assert_int(Tips.minute_of("01:00", 360)).is_equal(1500)
	assert_int(Tips.minute_of("noon", 360)).is_equal(-1)


func test_every_check_must_hold_and_a_tip_with_none_never_shows() -> void:
	var tip: Dictionary = _tip("a", 1, {"area": "homestead", "carrying": "placeable"})
	assert_bool(Tips.holds(tip, _context({"area": &"homestead", "carrying": [FENCE]}))).is_true()
	assert_bool(Tips.holds(tip, _context({"area": &"homestead"}))).is_false()
	assert_bool(Tips.holds(tip, _context({"carrying": [FENCE]}))).is_false()
	assert_bool(Tips.holds(_tip("b", 1, {}), _context())).is_false()


func test_next_picks_the_first_in_order_ties_by_id() -> void:
	var tips: Array = [
		_tip("late", 9, {"area": "village"}),
		_tip("b_second", 2, {"area": "village"}),
		_tip("a_second", 2, {"area": "village"}),
		_tip("elsewhere", 1, {"area": "home"}),
	]
	assert_str(str(Tips.next(tips, _context())["id"])).is_equal("a_second")
	assert_array(Tips.in_order(tips).map(func(tip: Dictionary) -> String: return tip["id"])).is_equal(["elsewhere", "a_second", "b_second", "late"])


func test_next_never_gives_a_tip_seen() -> void:
	var tips: Array = [_tip("first", 1, {"area": "village"}), _tip("second", 2, {"area": "village"})]
	assert_str(str(Tips.next(tips, _context({"seen": [&"first"]}))["id"])).is_equal("second")
	assert_str(str(Tips.next(tips, _context({"seen": ["first"]}))["id"])).override_failure_message("seen as words too").is_equal("second")
	assert_dict(Tips.next(tips, _context({"seen": [&"first", &"second"]}))).is_empty()
	assert_dict(Tips.next([], _context())).is_empty()


func test_lines_of_fills_the_keys_and_splits_the_lines() -> void:
	var tip: Dictionary = {"id": "a", "words": "{pause} opens the menu.\n{interact} talks."}
	assert_array(Array(Tips.lines_of(tip, {"pause": "Esc", "interact": "Right click"}))).is_equal(["Esc opens the menu.", "Right click talks."])


func test_problems_names_what_is_wrong() -> void:
	var known_area: Callable = func(name: String) -> bool: return name == "village"
	var known_item: Callable = func(name: String) -> bool: return name in ["hoe", "seed"]
	assert_array(Array(Tips.problems(_tip("a", 1, {"area": "village", "holding": ["hoe", "seed"], "energy_below": 25, "from_hour": "20:00", "condition": {}}), known_area, known_item))).is_empty()
	var bad: Array = [
		{"id": "a", "order": 1, "words": "", "when": {"area": "village"}},
		{"id": "a", "order": 1, "words": "One\nTwo\nThree", "when": {"area": "village"}},
		{"id": "a", "order": 1.5, "words": "W.", "when": {"area": "village"}},
		_tip("a", 1, {}),
		_tip("a", 1, {"area": "moon"}),
		_tip("a", 1, {"holding": "spoon"}),
		_tip("a", 1, {"carrying": []}),
		_tip("a", 1, {"energy_below": 0}),
		_tip("a", 1, {"from_hour": "late"}),
		_tip("a", 1, {"weather": "rain"}),
	]
	for tip: Dictionary in bad:
		assert_int(Tips.problems(tip, known_area, known_item).size()).override_failure_message("%s is wrong" % str(tip)).is_equal(1)
