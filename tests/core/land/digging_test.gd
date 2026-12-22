extends GdUnitTestSuite
## Digging, flat (the wasteland pivot, N6): what a use of the shovel does, in the order it is
## asked, and what a dug cell gives, rolled once from the save's own number and the place.

const TABLE: Array = [
	{"weight": 46}, {"item": "clay", "count": [1, 2], "weight": 20}, {"item": "stone", "count": 1, "weight": 12},
	{"item": "scrap", "count": 1, "weight": 8}, {"item": "fibre", "count": 1, "weight": 5}, {"item": "coin", "count": [1, 3], "weight": 4},
	{"item": "wire", "count": 1, "weight": 2}, {"item": "glass", "count": 1, "weight": 1}, {"item": "copper_ore", "count": 1, "weight": 1},
	{"item": "coal", "count": 1, "weight": 1},
]


func test_open_ground_of_the_zone_is_dug() -> void:
	var use: Dictionary = Digging.decide(false, true, Digging.GROUND, true, false)
	assert_that(use["does"]).is_equal(Digging.DIG)
	assert_str(str(use["says"])).is_equal("")


func test_each_refusal_has_its_words() -> void:
	# [standing, has_zone, ground, in_zone, dug, the words]
	var rows: Array = [
		[true, true, Digging.GROUND, true, false, "Clear this first."],
		[false, false, Digging.GROUND, false, false, "The ground here is not for digging."],
		[false, true, Digging.ROAD, false, false, "That is the road."],
		[false, true, Digging.SOLID, false, false, "You can't dig there."],
		[false, true, Digging.GROUND, false, false, "This ground is kept clear."],
		[false, true, Digging.GROUND, true, true, "This ground is dug already."],
	]
	for row: Array in rows:
		var use: Dictionary = Digging.decide(row[0], row[1], row[2], row[3], row[4])
		assert_that(use["does"]).override_failure_message(str(row[5])).is_equal(Digging.NOTHING)
		assert_str(str(use["says"])).is_equal(str(row[5]))
	assert_str(ToolUse.CLEAR_FIRST).is_equal("Clear this first.")


func test_the_refusals_are_asked_in_order() -> void:
	# Something standing is said first, whatever else is true.
	assert_str(str(Digging.decide(true, false, Digging.SOLID, false, true)["says"])).is_equal(ToolUse.CLEAR_FIRST)
	# A map with no zone says so before the road or the wall.
	assert_str(str(Digging.decide(false, false, Digging.ROAD, false, false)["says"])).is_equal(Digging.NO_ZONE_WORDS)
	assert_str(str(Digging.decide(false, false, Digging.SOLID, false, false)["says"])).is_equal(Digging.NO_ZONE_WORDS)
	# The road and the wall before "kept clear" (neither is ever in a zone).
	assert_str(str(Digging.decide(false, true, Digging.ROAD, false, true)["says"])).is_equal(Digging.ROAD_WORDS)
	assert_str(str(Digging.decide(false, true, Digging.SOLID, true, false)["says"])).is_equal(Digging.SOLID_WORDS)
	# Kept clear before dug.
	assert_str(str(Digging.decide(false, true, Digging.GROUND, false, true)["says"])).is_equal(Digging.KEPT_WORDS)


func test_a_place_has_a_name_of_its_own() -> void:
	assert_str(Digging.place(&"south_field", Vector2i(17, 8))).is_equal("dig/south_field/17,8")
	assert_str(Digging.place(&"south_field", Vector2i(17, 8))).override_failure_message("not a search's place").is_not_equal(Scavenge.place(&"south_field", Vector2i(17, 8)))


func test_a_cell_gives_the_same_thing_whenever_it_is_asked() -> void:
	var differs: int = 0
	for x: int in 40:
		var where: String = Digging.place(&"old_wood", Vector2i(x, 7))
		var first: Dictionary = Digging.roll(424242, where, TABLE)
		for again: int in 3:
			assert_dict(Digging.roll(424242, where, TABLE)).override_failure_message(where).is_equal(first)
		if Digging.roll(77, where, TABLE) != first:
			differs += 1
	assert_int(differs).override_failure_message("another save finds other things").is_greater(5)


func test_the_rolls_follow_the_table() -> void:
	var counts: Dictionary = {}
	var clay_by: Dictionary = {}
	var total: int = 0
	for y: int in 60:
		for x: int in 60:
			var found: Dictionary = Digging.roll(1234, Digging.place(&"north_fields", Vector2i(x, y)), TABLE)
			var id: String = str(found.get("item", ""))
			counts[id] = int(counts.get(id, 0)) + 1
			total += 1
			if id == "":
				assert_dict(found).override_failure_message("earth and nothing else is {}").is_empty()
				continue
			var count: int = int(found["count"])
			match id:
				"clay":
					assert_bool(count == 1 or count == 2).is_true()
					clay_by[count] = true
				"coin":
					assert_bool(count >= 1 and count <= 3).is_true()
				_:
					assert_int(count).override_failure_message(id).is_equal(1)
	assert_int(clay_by.size()).override_failure_message("clay comes up by ones and by twos").is_equal(2)
	# 3,600 cells: the shares are the table's, within a few in a hundred.
	assert_float(float(counts[""]) / total).is_between(0.41, 0.51)
	assert_float(float(counts["clay"]) / total).is_between(0.16, 0.24)
	assert_float(float(counts["stone"]) / total).is_between(0.09, 0.15)
	assert_float(float(counts["scrap"]) / total).is_between(0.05, 0.11)
	for id: String in ["fibre", "coin", "wire", "glass", "copper_ore", "coal"]:
		assert_int(int(counts.get(id, 0))).override_failure_message("%s comes up somewhere" % id).is_greater(0)
	for id: String in counts:
		assert_bool(id == "" or ["clay", "stone", "scrap", "fibre", "coin", "wire", "glass", "copper_ore", "coal"].has(id)).override_failure_message("%s is on the table" % id).is_true()


func test_an_empty_table_gives_nothing() -> void:
	assert_dict(Digging.roll(1, "dig/x/1,1", [])).is_empty()
	assert_dict(Digging.roll(1, "dig/x/1,1", [{"weight": 5}])).is_empty()
	var always: Dictionary = Digging.roll(1, "dig/x/1,1", [{"item": "clay", "count": 2, "weight": 1}])
	assert_dict(always).is_equal({"item": "clay", "count": 2})


func test_how_much_of_a_table_is_earth() -> void:
	assert_float(Digging.empty_share(TABLE)).is_equal_approx(0.46, 0.0001)
	assert_float(Digging.empty_share([])).is_equal(1.0)
	assert_float(Digging.empty_share([{"item": "clay", "weight": 3}])).is_equal(0.0)
	assert_float(Digging.empty_share([{"weight": 1}, {"item": "clay", "weight": 3}])).is_equal_approx(0.25, 0.0001)
