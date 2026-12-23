extends GdUnitTestSuite
## The condition "found" (the wasteland pivot's N10): met once he has ever held a thing, whether
## or not he still carries it. The main quest's guide asks with it, so that sweet water drunk,
## scrap spent and a watch fire set down are never asked for a second time.


func test_it_is_met_by_what_he_has_ever_held() -> void:
	var check: ConditionEvaluator = ConditionEvaluator.new({"found": ["scrap", "watch_fire"], "inventory": []})
	assert_bool(check.is_met({"type": "found", "item": "scrap"})).is_true()
	assert_bool(check.is_met({"type": "found", "item": "watch_fire"})).is_true()
	assert_bool(check.is_met({"type": "found", "item": "clay"})).override_failure_message("never held").is_false()
	assert_bool(check.is_met({"type": "has_item", "item": "scrap", "count": 1})).override_failure_message("found is not carried").is_false()


func test_it_is_met_by_what_he_carries_though_the_list_does_not_say_so() -> void:
	var check: ConditionEvaluator = ConditionEvaluator.new({"inventory": [{"id": "clay", "count": 2}]})
	assert_bool(check.is_met({"type": "found", "item": "clay"})).override_failure_message("carried is found").is_true()
	assert_bool(check.is_met({"type": "found", "item": "scrap"})).is_false()
	assert_bool(check.has_found("clay")).is_true()


func test_a_state_without_the_list_or_with_a_bad_one_finds_nothing() -> void:
	assert_bool(ConditionEvaluator.new({}).is_met({"type": "found", "item": "scrap"})).is_false()
	assert_bool(ConditionEvaluator.new({"found": "scrap"}).is_met({"type": "found", "item": "scrap"})).override_failure_message("a list that is no list").is_false()


func test_it_joins_with_the_other_conditions() -> void:
	var check: ConditionEvaluator = ConditionEvaluator.new({"found": ["shovel"], "flags": {"a": true}})
	assert_bool(check.is_met({"type": "all", "of": [{"type": "found", "item": "shovel"}, {"type": "flag", "flag": "a", "value": true}]})).is_true()
	assert_bool(check.is_met({"type": "not", "condition": {"type": "found", "item": "shovel"}})).is_false()
	assert_bool(check.is_met({"type": "any", "of": [{"type": "found", "item": "clay"}, {"type": "found", "item": "shovel"}]})).is_true()


func test_the_game_hands_over_what_he_has_found() -> void:
	GameState.clear()
	GameState.new_game()
	var before: ConditionEvaluator = ConditionEvaluator.for_state(GameState)
	assert_bool(before.is_met({"type": "found", "item": "scrap"})).is_false()
	GameState.add_item(&"scrap", 2)
	GameState.add_item(&"scrap", -2)
	assert_int(GameState.item_count(&"scrap")).is_equal(0)
	var after: ConditionEvaluator = ConditionEvaluator.for_state(GameState)
	assert_bool(after.is_met({"type": "found", "item": "scrap"})).override_failure_message("spent, and still found").is_true()
	assert_bool(after.is_met({"type": "found", "item": "clay"})).is_false()
	# A save keeps it.
	var saved: Dictionary = GameState.to_dict()
	GameState.clear()
	GameState.from_dict(saved)
	assert_bool(ConditionEvaluator.for_state(GameState).is_met({"type": "found", "item": "scrap"})).override_failure_message("kept by a save").is_true()
	GameState.clear()


func test_the_registry_knows_it_and_wants_its_item() -> void:
	assert_array(DataRegistry.CONDITION_FIELDS.get("found", [])).is_equal(["item"])
	# A fresh, un-parented registry: loading a bad fixture only fills its errors.
	var registry: Node = auto_free((load("res://autoload/data_registry.gd") as GDScript).new())
	var errors: PackedStringArray = registry.call(&"load_all", "res://tests/fixtures/bad_found")
	var text: String = "\n".join(errors)
	assert_bool(text.contains("unknown item id 'unobtainium'")).override_failure_message("an item that is not in the game:\n" + text).is_true()
	assert_bool(text.contains("found") and text.contains("item")).override_failure_message("no item named:\n" + text).is_true()
	assert_int(errors.size()).override_failure_message(text).is_equal(2)
	# The game's own data uses it, and loads clean.
	assert_array(Array(DataRegistry.errors)).is_empty()
	assert_bool(JSON.stringify(DataRegistry.get_quest(&"a_place_of_your_own")).contains("\"type\":\"found\"")).is_true()
