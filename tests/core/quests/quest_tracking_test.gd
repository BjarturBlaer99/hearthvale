extends GdUnitTestSuite
## QuestTracking (the UI plan's T2): the tracker shows the player's choice while it lasts, else
## the main quest while it lasts, else the first active quest in the log's order, else nothing;
## and when a stage has more objectives than lines, the done ones give way first.


static func _entry(id: String, status: StringName) -> Dictionary:
	return {"id": StringName(id), "title": id.capitalize(), "status": status, "journal": "", "objectives": []}


## As the quest log lists them: active ones first (by title), then finished ones.
func _log() -> Array[Dictionary]:
	return [
		_entry("a_place_of_your_own", QuestState.ACTIVE),
		_entry("lost_shuttle", QuestState.ACTIVE),
		_entry("slime_bounty", QuestState.ACTIVE),
		_entry("eggs_for_tilda", QuestState.COMPLETE),
	]


func test_the_players_choice_comes_first_while_it_is_active() -> void:
	assert_that(QuestTracking.shown(&"slime_bounty", _log(), &"a_place_of_your_own")).is_equal(&"slime_bounty")


func test_with_no_choice_the_main_quest_shows() -> void:
	assert_that(QuestTracking.shown(&"", _log(), &"a_place_of_your_own")).is_equal(&"a_place_of_your_own")


func test_a_finished_choice_gives_way_to_the_main_quest() -> void:
	assert_that(QuestTracking.shown(&"eggs_for_tilda", _log(), &"a_place_of_your_own")).is_equal(&"a_place_of_your_own")


func test_a_choice_that_names_no_quest_gives_way() -> void:
	assert_that(QuestTracking.shown(&"no_such_quest", _log(), &"a_place_of_your_own")).is_equal(&"a_place_of_your_own")


func test_with_the_main_quest_finished_the_first_active_one_shows() -> void:
	var quests: Array[Dictionary] = [
		_entry("lost_shuttle", QuestState.ACTIVE),
		_entry("slime_bounty", QuestState.ACTIVE),
		_entry("a_place_of_your_own", QuestState.COMPLETE),
	]
	assert_that(QuestTracking.shown(&"", quests, &"a_place_of_your_own")).is_equal(&"lost_shuttle")


func test_the_main_quest_not_yet_started_gives_way_too() -> void:
	var quests: Array[Dictionary] = [_entry("lost_shuttle", QuestState.ACTIVE)]
	assert_that(QuestTracking.shown(&"", quests, &"a_place_of_your_own")).is_equal(&"lost_shuttle")


func test_with_nothing_active_nothing_shows() -> void:
	var quests: Array[Dictionary] = [_entry("a_place_of_your_own", QuestState.COMPLETE), _entry("eggs_for_tilda", QuestState.COMPLETE)]
	assert_that(QuestTracking.shown(&"eggs_for_tilda", quests, &"a_place_of_your_own")).is_equal(&"")
	assert_that(QuestTracking.shown(&"", [] as Array[Dictionary], &"")).is_equal(&"")


func test_only_an_active_quest_can_be_chosen() -> void:
	assert_bool(QuestTracking.can_track(_entry("lost_shuttle", QuestState.ACTIVE))).is_true()
	assert_bool(QuestTracking.can_track(_entry("eggs_for_tilda", QuestState.COMPLETE))).is_false()
	assert_bool(QuestTracking.can_track({})).is_false()


func test_entry_of_finds_a_quest_or_nothing() -> void:
	assert_str(str(QuestTracking.entry_of(&"lost_shuttle", _log())["id"])).is_equal("lost_shuttle")
	assert_dict(QuestTracking.entry_of(&"nothing", _log())).is_empty()
	assert_dict(QuestTracking.entry_of(&"", _log())).is_empty()


func test_objectives_that_fit_all_show_in_their_order() -> void:
	var objectives: Array = [
		{"text": "Take the hoe", "done": true}, {"text": "Take the watering can", "done": false}, {"text": "Take the seeds", "done": false},
	]
	var shown: Array = QuestTracking.objectives_shown(objectives).map(func(o: Dictionary) -> String: return o["text"])
	assert_array(shown).is_equal(["Take the hoe", "Take the watering can", "Take the seeds"])


func test_with_too_many_objectives_the_done_ones_give_way_first() -> void:
	var objectives: Array = [
		{"text": "A", "done": true}, {"text": "B", "done": false}, {"text": "C", "done": true}, {"text": "D", "done": false},
	]
	var shown: Array = QuestTracking.objectives_shown(objectives).map(func(o: Dictionary) -> String: return o["text"])
	assert_array(shown).is_equal(["B", "C", "D"])
	shown = QuestTracking.objectives_shown(objectives, 2).map(func(o: Dictionary) -> String: return o["text"])
	assert_array(shown).is_equal(["B", "D"])


func test_with_too_many_undone_the_last_give_way() -> void:
	var objectives: Array = [{"text": "A"}, {"text": "B"}, {"text": "C"}, {"text": "D"}, {"text": "E"}]
	var shown: Array = QuestTracking.objectives_shown(objectives).map(func(o: Dictionary) -> String: return o["text"])
	assert_array(shown).is_equal(["A", "B", "C"])
	assert_array(QuestTracking.objectives_shown(objectives, 0)).is_empty()


func test_the_tracker_has_four_lines_with_its_title() -> void:
	assert_int(QuestTracking.LINES).is_equal(4)
	assert_int(QuestTracking.OBJECTIVE_LINES).is_equal(3)


func test_an_optional_objective_says_so() -> void:
	assert_str(QuestTracking.objective_words({"text": "Find a heart piece", "optional": true})).is_equal("Find a heart piece (optional)")
	assert_str(QuestTracking.objective_words({"text": "Take the hoe"})).is_equal("Take the hoe")
