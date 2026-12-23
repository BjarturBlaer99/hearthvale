extends GdUnitTestSuite
## Lamps that burn again (the wasteland pivot's N10): the lamps' rules may name a flag and the
## areas whose lamp posts burn once it is set. The game's own rule: once the Pall is gone, the
## lamps on the three roads nearest Hearthvale.

const RULE: Dictionary = {"lit": ["village"], "relit": {"flag": "pall_gone", "areas": ["north_road", "south_road"]}}


func test_the_named_areas_burn_only_once_the_flag_is_set() -> void:
	var rules: LampRules = LampRules.new(RULE)
	assert_that(rules.relit_flag).is_equal(&"pall_gone")
	assert_array(rules.relit).is_equal([&"north_road", &"south_road"] as Array[StringName])
	assert_bool(rules.burn_in(&"north_road")).override_failure_message("dead while the flag is not set").is_false()
	assert_bool(rules.burn_in(&"north_road", false)).is_false()
	assert_bool(rules.burn_in(&"north_road", true)).is_true()
	assert_bool(rules.burn_in(&"south_road", true)).is_true()
	assert_bool(rules.burn_in(&"far_road", true)).override_failure_message("not named: dead with the flag too").is_false()
	assert_bool(rules.burn_in(&"", true)).is_false()


func test_the_lit_areas_burn_whatever_the_flag() -> void:
	var rules: LampRules = LampRules.new(RULE)
	assert_bool(rules.burn_in(&"village")).is_true()
	assert_bool(rules.burn_in(&"village", true)).is_true()


func test_rules_without_the_part_light_nothing_more() -> void:
	var rules: LampRules = LampRules.new({"lit": ["village"]})
	assert_that(rules.relit_flag).is_equal(&"")
	assert_array(rules.relit).is_empty()
	assert_bool(rules.burn_in(&"north_road", true)).is_false()
	# A part that is no object, or has no list, is the same as none.
	assert_bool(LampRules.new({"lit": [], "relit": "north_road"}).burn_in(&"north_road", true)).is_false()
	assert_bool(LampRules.new({"lit": [], "relit": {"flag": "pall_gone"}}).burn_in(&"north_road", true)).is_false()
	# Areas with no flag never light: nothing could set it.
	assert_bool(LampRules.new({"lit": [], "relit": {"areas": ["north_road"]}}).burn_in(&"north_road", true)).is_false()


func test_the_games_rule_lights_three_roads_once_the_pall_is_gone() -> void:
	var data: Dictionary = DataRegistry.get_rules(DataRegistry.RULES_LAMPS)
	assert_dict(data["relit"]).is_equal({"flag": "crypt_shade_beaten", "areas": ["north_fields", "south_field", "old_wood"]})
	assert_array(LampRules.problems(data, func(place: String) -> bool: return ResourceLoader.exists(WorldPaths.scene_for(StringName(place))))).is_empty()
	var rules: LampRules = LampRules.new(data)
	for area: StringName in [&"north_fields", &"south_field", &"old_wood"]:
		assert_bool(rules.burn_in(area)).override_failure_message("%s: dead until then" % area).is_false()
		assert_bool(rules.burn_in(area, true)).override_failure_message("%s: lit after" % area).is_true()
	for area: StringName in [&"ploughlands", &"willowmere", &"homestead"]:
		assert_bool(rules.burn_in(area, true)).override_failure_message("%s: no lamp of its lights again" % area).is_false()
	# The flag is the one the crypt sets when the Pall falls.
	assert_bool(FileAccess.get_file_as_string("res://world/areas/crypt/crypt.tscn").contains("clear_flag = &\"crypt_shade_beaten\"")).is_true()
	assert_array(Array(DataRegistry.errors)).is_empty()


func test_a_bad_part_is_reported() -> void:
	var known: Callable = func(place: String) -> bool: return ["village", "north_road", "south_road"].has(place)
	assert_array(LampRules.problems(RULE, known)).is_empty()
	assert_array(LampRules.problems({"lit": ["village"], "relit": "north_road"})).override_failure_message("no object").has_size(1)
	assert_array(LampRules.problems({"lit": ["village"], "relit": {"areas": ["north_road"]}})).override_failure_message("no flag").has_size(1)
	assert_array(LampRules.problems({"lit": ["village"], "relit": {"flag": "", "areas": ["north_road"]}})).override_failure_message("an empty flag").has_size(1)
	assert_array(LampRules.problems({"lit": ["village"], "relit": {"flag": "pall_gone"}})).override_failure_message("no areas").has_size(1)
	assert_array(LampRules.problems({"lit": ["village"], "relit": {"flag": "pall_gone", "areas": "north_road"}})).has_size(1)
	assert_array(LampRules.problems({"lit": ["village"], "relit": {"flag": "pall_gone", "areas": ["north_road", 3]}})).override_failure_message("not an id").has_size(1)
	assert_array(LampRules.problems({"lit": ["village"], "relit": {"flag": "pall_gone", "areas": ["north_road", "north_road"]}})).override_failure_message("named twice").has_size(1)
	assert_array(LampRules.problems({"lit": ["village"], "relit": {"flag": "pall_gone", "areas": ["village"]}})).override_failure_message("lit already").has_size(1)
	assert_array(LampRules.problems({"lit": ["village"], "relit": {"flag": "pall_gone", "areas": ["nowhere"]}}, known)).override_failure_message("an unknown area").has_size(1)
