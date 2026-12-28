extends GdUnitTestSuite
## The rules of the zones (the wasteland pivot, N6): the maps with a zone, the rubble that
## stands there, and what a dug cell may give. Data: data/rules/zones.json.

const EXAMPLE: String = "res://docs/data/rules_zones.example.json"


func _rules() -> Dictionary:
	return {
		"id": "zones", "areas": ["south_field", "north_fields"],
		"rocks": {"rock": {"blows": 2, "gives": "stone", "count": 2}},
		"dig": [{"weight": 3}, {"item": "clay", "count": [1, 2], "weight": 1}],
	}


func test_the_rules_read_their_data() -> void:
	var rules: ZoneRules = ZoneRules.new(_rules())
	assert_array(rules.areas()).is_equal([&"south_field", &"north_fields"])
	assert_bool(rules.has_zone(&"south_field")).is_true()
	assert_bool(rules.has_zone(&"north_fields")).is_true()
	assert_bool(rules.has_zone(&"village")).is_false()
	assert_bool(rules.has_zone(&"homestead")).is_false()
	assert_bool(rules.rocks.has_rock(&"rock")).is_true()
	assert_int(rules.rocks.blows(&"rock")).is_equal(2)
	assert_that(rules.rocks.gives(&"rock")).is_equal(&"stone")
	assert_int(rules.rocks.count(&"rock")).is_equal(2)
	assert_bool(rules.rocks.has_rock(&"boulder")).override_failure_message("only what the zones' data names").is_false()
	assert_int(rules.dig_table().size()).is_equal(2)
	# Changing the list handed out changes nothing in the rules.
	rules.areas().append(&"village")
	assert_bool(rules.has_zone(&"village")).is_false()


func test_rules_with_nothing_in_them_have_no_zone() -> void:
	var none: ZoneRules = ZoneRules.new()
	assert_array(none.areas()).is_empty()
	assert_bool(none.has_zone(&"south_field")).is_false()
	assert_array(none.dig_table()).is_empty()
	assert_bool(none.rocks.has_rock(&"rock")).is_false()


func test_the_games_own_rules() -> void:
	var rules: ZoneRules = GameState.zone_rules()
	assert_array(rules.areas()).override_failure_message("the three countryside maps, then the Ploughlands (N8)").is_equal([&"south_field", &"north_fields", &"old_wood", &"ploughlands"])
	assert_int(rules.rocks.blows(&"rock")).is_equal(2)
	assert_that(rules.rocks.gives(&"rock")).is_equal(&"stone")
	assert_int(rules.rocks.count(&"rock")).override_failure_message("rubble gives two stone").is_equal(2)
	assert_array(rules.rocks.rock_kinds()).is_equal([&"rock"])
	var table: Array = rules.dig_table()
	assert_int(table.size()).is_equal(10)
	var weight: float = 0.0
	var items: Array[String] = []
	for entry: Dictionary in table:
		weight += float(entry["weight"])
		if entry.has("item"):
			items.append(str(entry["item"]))
			assert_bool(DataRegistry.get_item(StringName(str(entry["item"]))).is_empty()).override_failure_message("%s is an item" % entry["item"]).is_false()
	assert_float(weight).override_failure_message("the weights are out of a hundred").is_equal(100.0)
	assert_array(items).is_equal(["clay", "stone", "scrap", "fibre", "coin", "wire", "glass", "copper_ore", "coal"])
	assert_float(Digging.empty_share(table)).override_failure_message("46 in 100 give earth and nothing else").is_equal_approx(0.46, 0.0001)
	assert_array(Array(DataRegistry.errors)).is_empty()
	# The example in the docs is the game's own file.
	var example: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EXAMPLE))
	assert_dict(example).is_equal(JSON.parse_string(FileAccess.get_file_as_string("res://data/rules/zones.json")))


func test_good_rules_have_no_problems() -> void:
	assert_array(Array(_problems(_rules()))).is_empty()


func test_what_is_wrong_is_said() -> void:
	var rules: Dictionary = _rules()
	rules.erase("areas")
	assert_array(Array(_problems(rules))).contains(["'areas' must list the maps that have a zone."])
	rules = _rules()
	rules["areas"] = ["south_field", "nowhere"]
	assert_array(Array(_problems(rules))).contains(["'areas' names 'nowhere', which is no map."])
	rules = _rules()
	rules["areas"] = ["south_field", "south_field"]
	assert_array(Array(_problems(rules))).contains(["'areas' names 'south_field' twice."])
	rules = _rules()
	rules.erase("rocks")
	assert_int(_problems(rules).size()).is_equal(1)
	rules = _rules()
	rules["rocks"] = {"rock": {"blows": 2, "gives": "moon_rock", "count": 1}}
	assert_int(_problems(rules).size()).override_failure_message("a rock that gives no item of the game").is_greater(0)
	rules = _rules()
	rules["dig"] = []
	assert_array(Array(_problems(rules))).contains(["'dig' must list what a dug cell may give."])
	rules = _rules()
	rules["dig"] = [{"item": "clay"}]
	assert_array(Array(_problems(rules))).contains(["every entry in 'dig' has a 'weight'."])
	rules = _rules()
	rules["dig"] = [{"item": "clay", "weight": 0}]
	assert_array(Array(_problems(rules))).contains(["a 'weight' in 'dig' must be a number above 0."])
	rules = _rules()
	rules["dig"] = [{"item": "moon_rock", "weight": 1}]
	assert_array(Array(_problems(rules))).contains(["'dig' names an unknown item id 'moon_rock'."])
	for bad: Variant in [0, [2, 1], [1], "two", [1, 2, 3]]:
		rules = _rules()
		rules["dig"] = [{"item": "clay", "count": bad, "weight": 1}]
		assert_array(Array(_problems(rules))).override_failure_message("count %s" % str(bad)).contains(["the 'count' of 'clay' in 'dig' must be a number or [least, most], each 1 or more."])


func _problems(rules: Dictionary) -> PackedStringArray:
	return ZoneRules.problems(rules,
		func(id: String) -> Dictionary: return DataRegistry.get_item(StringName(id)),
		func(area: String) -> bool: return ["south_field", "north_fields", "old_wood", "village"].has(area))


func test_a_map_holds_so_many_things() -> void:
	# N7: the most things set down on one zone map, lying and standing together.
	assert_int(ZoneRules.new(_rules()).most_things()).override_failure_message("rules that say nothing set no limit").is_equal(0)
	var rules: Dictionary = _rules()
	rules["most_things"] = 120
	assert_int(ZoneRules.new(rules).most_things()).is_equal(120)
	assert_array(Array(_problems(rules))).is_empty()
	rules["most_things"] = -3
	assert_int(ZoneRules.new(rules).most_things()).override_failure_message("never below none").is_equal(0)
	assert_array(Array(_problems(rules))).contains(["'most_things' must be a whole number, 0 (no limit) or more."])
	rules["most_things"] = "lots"
	assert_int(ZoneRules.new(rules).most_things()).is_equal(0)
	assert_array(Array(_problems(rules))).contains(["'most_things' must be a whole number, 0 (no limit) or more."])
	rules["most_things"] = 2.5
	assert_array(Array(_problems(rules))).contains(["'most_things' must be a whole number, 0 (no limit) or more."])
	# The game's own: five hundred, the number the measure was made at.
	assert_int(GameState.zone_rules().most_things()).is_equal(500)
	assert_int(GameState.most_things(&"old_wood")).is_equal(500)
	assert_int(GameState.most_things(&"homestead")).override_failure_message("his own land has no limit").is_equal(0)


func test_a_map_may_have_a_limit_of_its_own() -> void:
	# N8: a wider map holds more. "most_by_area" names the map and its number; a map it does not
	# name keeps the one number.
	var rules: Dictionary = _rules()
	rules["most_things"] = 120
	rules["most_by_area"] = {"north_fields": 300}
	var read: ZoneRules = ZoneRules.new(rules)
	assert_int(read.most_things()).override_failure_message("asked of no map: the one number").is_equal(120)
	assert_int(read.most_things(&"south_field")).is_equal(120)
	assert_int(read.most_things(&"north_fields")).override_failure_message("the map's own").is_equal(300)
	assert_array(Array(_problems(rules))).is_empty()
	# With no number for every map, only the named map has a limit.
	rules.erase("most_things")
	read = ZoneRules.new(rules)
	assert_int(read.most_things(&"north_fields")).is_equal(300)
	assert_int(read.most_things(&"south_field")).override_failure_message("no limit").is_equal(0)
	assert_array(Array(_problems(rules))).is_empty()
	# A map's own number may be smaller than the others', and 0 lifts the limit there.
	rules["most_things"] = 120
	rules["most_by_area"] = {"north_fields": 40, "south_field": 0}
	read = ZoneRules.new(rules)
	assert_int(read.most_things(&"north_fields")).is_equal(40)
	assert_int(read.most_things(&"south_field")).override_failure_message("0: no limit on that map").is_equal(0)
	assert_array(Array(_problems(rules))).is_empty()
	# What is wrong is said, and never read as a limit below none.
	rules["most_by_area"] = {"north_fields": -4}
	assert_int(ZoneRules.new(rules).most_things(&"north_fields")).override_failure_message("never below none").is_equal(0)
	assert_array(Array(_problems(rules))).contains(["the limit of 'north_fields' in 'most_by_area' must be a whole number, 0 (no limit) or more."])
	rules["most_by_area"] = {"north_fields": "many"}
	assert_int(ZoneRules.new(rules).most_things(&"north_fields")).override_failure_message("words are no number: the one number holds").is_equal(120)
	assert_array(Array(_problems(rules))).contains(["the limit of 'north_fields' in 'most_by_area' must be a whole number, 0 (no limit) or more."])
	rules["most_by_area"] = {"north_fields": 2.5}
	assert_array(Array(_problems(rules))).contains(["the limit of 'north_fields' in 'most_by_area' must be a whole number, 0 (no limit) or more."])
	rules["most_by_area"] = {"village": 50}
	assert_array(Array(_problems(rules))).override_failure_message("a map with no zone has no limit to set").contains(["'most_by_area' names 'village', which is no map with a zone."])
	rules["most_by_area"] = [300]
	assert_int(ZoneRules.new(rules).most_things(&"north_fields")).is_equal(120)
	assert_array(Array(_problems(rules))).contains(["'most_by_area' must be an object: a map with a zone, then its own limit."])


func test_the_ploughlands_hold_a_thousand_and_the_old_maps_five_hundred() -> void:
	# The game's own (N8): the number the Ploughlands were measured at.
	var rules: ZoneRules = GameState.zone_rules()
	assert_int(rules.most_things(&"ploughlands")).is_equal(1000)
	assert_int(GameState.most_things(&"ploughlands")).is_equal(1000)
	for old_map: StringName in [&"south_field", &"north_fields", &"old_wood"]:
		assert_int(GameState.most_things(old_map)).override_failure_message("%s keeps its five hundred" % old_map).is_equal(500)
	assert_int(rules.most_things()).is_equal(500)
	assert_int(GameState.most_things(&"village")).override_failure_message("a map with no zone holds nothing, and has no limit to speak of").is_equal(0)
	assert_array(Array(ZoneRules.problems(JSON.parse_string(FileAccess.get_file_as_string("res://data/rules/zones.json")),
		func(id: String) -> Dictionary: return DataRegistry.get_item(StringName(id)),
		func(area: String) -> bool: return ResourceLoader.exists(WorldPaths.scene_for(StringName(area)))))).is_empty()
