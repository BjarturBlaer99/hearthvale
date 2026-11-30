extends GdUnitTestSuite
## BlockRules (attacks-shield-bow plan, step C; the user's "Stand, stop it", 2026-11-29): a blow
## from inside the 120 degrees he faces is blocked, a quarter of its push kept, 0.3 s guarded.


func test_a_blow_from_the_front_is_blocked_and_from_aside_or_behind_not() -> void:
	var rules: BlockRules = BlockRules.new()
	assert_bool(rules.blocks(Vector2(16, 0), Vector2.RIGHT)).override_failure_message("straight ahead").is_true()
	assert_bool(rules.blocks(Vector2(16, -8), Vector2.RIGHT)).override_failure_message("ahead and a little aside").is_true()
	assert_bool(rules.blocks(Vector2(16, -30), Vector2.RIGHT)).override_failure_message("past the arc's edge").is_false()
	assert_bool(rules.blocks(Vector2(0, -16), Vector2.RIGHT)).override_failure_message("beside").is_false()
	assert_bool(rules.blocks(Vector2(-16, 0), Vector2.RIGHT)).override_failure_message("behind").is_false()
	assert_bool(rules.blocks(Vector2(0, 200), Vector2.DOWN)).override_failure_message("an arrow from far off").is_true()


func test_a_blocked_blow_keeps_a_quarter_of_its_push() -> void:
	var rules: BlockRules = BlockRules.new()
	assert_that(rules.kept_push(Vector2(-40, 0))).is_equal(Vector2(-10, 0))
	assert_float(rules.guard).is_equal(0.3)
	assert_float(rules.arc).is_equal(120.0)


func test_the_games_data_is_the_defaults_and_has_no_problems() -> void:
	var data: Dictionary = DataRegistry.get_rules(DataRegistry.RULES_SHIELD)
	assert_array(Array(BlockRules.problems(data))).is_empty()
	var rules: BlockRules = BlockRules.new(data)
	assert_float(rules.arc).is_equal(float(BlockRules.DEFAULTS["arc"]))
	assert_float(rules.push_kept).is_equal(float(BlockRules.DEFAULTS["push_kept"]))
	assert_float(rules.guard).is_equal(float(BlockRules.DEFAULTS["guard"]))
	assert_float(GameState.energy_rules().cost(EnergyRules.BLOCK)).override_failure_message("2 energy a blow").is_equal(2.0)
	var combat: Dictionary = DataRegistry.get_rules(DataRegistry.RULES_SKILLS)["skills"]["combat"]
	assert_bool((combat["eases"] as Array).has(EnergyRules.BLOCK)).override_failure_message("Combat eases it").is_true()


func test_bad_data_is_named() -> void:
	var problems: String = "\n".join(BlockRules.problems({"arc": 0, "push_kept": 2, "guard": -1}))
	assert_str(problems).contains("'arc'")
	assert_str(problems).contains("'push_kept'")
	assert_str(problems).contains("'guard'")
