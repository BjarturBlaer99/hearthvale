extends GdUnitTestSuite
## Where the valley's lamp posts still burn (the wasteland pivot's N5): the areas named in
## data/rules/lamps.json. Everywhere else a lamp post the map lays is dead.


func test_the_lamps_burn_only_where_the_rule_names() -> void:
	var rules: LampRules = LampRules.new({"lit": ["village", "somewhere"]})
	assert_bool(rules.burn_in(&"village")).is_true()
	assert_bool(rules.burn_in(&"somewhere")).is_true()
	assert_bool(rules.burn_in(&"south_field")).override_failure_message("not named: dead").is_false()
	assert_bool(rules.burn_in(&"")).is_false()


func test_an_empty_list_leaves_every_lamp_dead() -> void:
	var rules: LampRules = LampRules.new({"lit": []})
	assert_bool(rules.burn_in(&"village")).is_false()
	assert_array(LampRules.problems({"lit": []})).is_empty()


func test_a_missing_rule_falls_back_to_the_games_own() -> void:
	var rules: LampRules = LampRules.new({})
	assert_bool(rules.burn_in(&"village")).override_failure_message("the holdout's lamps burn").is_true()
	assert_bool(rules.burn_in(&"north_fields")).is_false()
	assert_bool(LampRules.new({"lit": "village"}).burn_in(&"village")).override_failure_message("a list that is no list: the game's own").is_true()


func test_the_games_rule_is_the_holdout_alone() -> void:
	var data: Dictionary = DataRegistry.get_rules(DataRegistry.RULES_LAMPS)
	assert_array(data["lit"]).is_equal(["village"])
	assert_array(LampRules.DEFAULT_LIT).override_failure_message("the fallback is the game's rule").is_equal(data["lit"])
	assert_array(LampRules.problems(data, func(place: String) -> bool: return ResourceLoader.exists(WorldPaths.scene_for(StringName(place))))).is_empty()


func test_bad_rules_are_reported() -> void:
	assert_array(LampRules.problems({})).override_failure_message("no list").has_size(1)
	assert_array(LampRules.problems({"lit": "village"})).has_size(1)
	assert_array(LampRules.problems({"lit": ["village", 3]})).override_failure_message("not an id").has_size(1)
	assert_array(LampRules.problems({"lit": ["village", "village"]})).override_failure_message("named twice").has_size(1)
	var known: Callable = func(place: String) -> bool: return place == "village"
	assert_array(LampRules.problems({"lit": ["village", "nowhere"]}, known)).override_failure_message("an unknown area").has_size(1)
	assert_array(LampRules.problems({"lit": ["village"]}, known)).is_empty()
