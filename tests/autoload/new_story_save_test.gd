extends GdUnitTestSuite
## The save and the new story (the wasteland pivot, N10): the save is still version 7 (the story
## is words, three people and flags read with defaults), and a version 7 save written by the game
## as it stood before N10 (a hero part-way through the old story: the main quest waiting on Elder
## Bram, Oda's eggs in his pack, Wenna's shuttle being looked for, the tampers beaten and not
## reported, Oda's seed wheat brought, two friends with marks and a recipe taught) loads with all
## it had and carries on from there under the new words.

const TEST_SLOT: int = 939
const OLD_SAVE: String = "res://tests/fixtures/saves/v7_before_the_new_story.json"
const MAIN: StringName = &"a_place_of_your_own"


func before_test() -> void:
	GameState.clear()
	SaveSystem.erase_slot(TEST_SLOT)


func after_test() -> void:
	GameState.clear()
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	SaveSystem.erase_slot(TEST_SLOT)


func test_the_save_is_still_version_7() -> void:
	assert_int(GameState.SAVE_VERSION).override_failure_message("N10 adds words and people, not a field: no new version").is_equal(7)


func test_a_version_7_save_from_before_the_new_story_loads_with_all_it_had() -> void:
	var old: Dictionary = _old()
	assert_int(int(old["version"])).is_equal(7)
	var text: String = JSON.stringify(old)
	for word: String in ["met_gleaners", "gleaners_trust", "gleaner_maud", "nell", "liftkeeper_hod"]:
		assert_bool(text.contains(word)).override_failure_message("written before there was a %s" % word).is_false()
	_load_old(old)
	assert_int(GameState.day).is_equal(4)
	assert_int(int(GameState.minute)).is_equal(11 * 60 + 20)
	assert_float(GameState.energy).is_equal(231.0)
	assert_float(GameState.thirst).is_equal(58.0)
	assert_str(str(GameState.player["area"])).is_equal("village")
	for item: Array in [[&"flask", 1], [&"hoe", 1], [&"watering_can", 1], [&"turnip_seeds", 2], [&"axe", 1],
			[&"wooden_sword", 1], [&"sweet_water", 2], [&"coin", 57], [&"scrap", 3], [&"bread", 1], [&"wheat", 2],
			[&"wood", 6], [&"stone", 4], [&"fibre", 5], [&"wild_berries", 3], [&"egg_basket", 1], [&"pumpkin_seeds", 3]]:
		assert_int(GameState.item_count(item[0])).override_failure_message("%s x%d" % item).is_equal(item[1])
	# The quests are where they were: same ids, same stages.
	assert_str(String(GameState.get_quest_stage(MAIN))).is_equal("bram")
	assert_str(String(GameState.get_quest_stage(&"eggs_for_tilda"))).is_equal("deliver")
	assert_str(String(GameState.get_quest_stage(&"lost_shuttle"))).is_equal("find")
	assert_str(String(GameState.get_quest_stage(&"slime_bounty"))).is_equal("report")
	assert_str(String(Quests.runner.status(&"seed_stock"))).is_equal(String(QuestState.COMPLETE))
	for flag: StringName in [&"took_flask", &"took_hoe", &"took_watering_can", &"took_first_seeds", &"took_axe",
			&"took_wooden_sword", &"planted_first_crop", &"south_field_slimes_beaten", &"seed_wheat_given"]:
		assert_bool(GameState.get_flag(flag) == true).override_failure_message("%s is still set" % flag).is_true()
	# His friends and what he was taught.
	assert_int(GameState.friend_points(&"farmer_oda")).is_equal(9)
	assert_int(GameState.friend_points(&"wenna")).is_equal(8)
	assert_int(GameState.friend_points(&"elder_bram")).is_equal(5)
	assert_int(GameState.friend_marks(&"farmer_oda")).is_equal(2)
	assert_bool(GameState.knows_recipe(&"berry_jam")).is_true()
	# Written again, it is still version 7 and holds the same quests.
	var again: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	assert_int(int(again["version"])).is_equal(7)
	assert_dict(again["quests"]).is_equal(old["quests"])


func test_every_stage_an_old_save_can_be_at_is_still_a_stage() -> void:
	# The seven stages the main quest had keep their ids, in their order, and so does every
	# favour's every stage: a save names a stage, and must find it.
	var stages: Array = (DataRegistry.get_quest(MAIN)["stages"] as Dictionary).keys()
	var kept: Array = ["settle", "plant", "bram", "keep", "rest", "crypt", "done"]
	assert_array(stages.filter(func(id: String) -> bool: return kept.has(id))).override_failure_message("the old seven, in their order").is_equal(kept)
	var old: Dictionary = _old()
	for quest: String in old["quests"]:
		var data: Dictionary = DataRegistry.get_quest(StringName(quest))
		assert_dict(data).override_failure_message("%s is still a quest" % quest).is_not_empty()
		assert_bool((data["stages"] as Dictionary).has(str(old["quests"][quest]))).override_failure_message("%s: stage '%s'" % [quest, old["quests"][quest]]).is_true()
	assert_array(DataRegistry.entries(&"quests").map(func(quest: Dictionary) -> String: return str(quest["id"]))).override_failure_message("thirteen quests, the same ids").is_equal([
		"a_place_of_your_own", "a_roof_for_the_flock", "black_for_the_loom", "eggs_for_tilda", "elders_supper", "lights_on_the_marsh", "lost_shuttle",
		"market_day", "new_shears", "pie_for_pip", "rations_for_the_watch", "seed_stock", "slime_bounty"])


func test_the_old_save_waits_on_bram_as_it_did_and_goes_on_at_his_word() -> void:
	_load_old(_old())
	assert_str(String(Quests.runner.stage(MAIN))).override_failure_message("past the guide: it is no new player's game").is_equal("bram")
	assert_str(Quests.runner.title(MAIN)).is_equal("One Hearth More")
	assert_bool(Quests.runner.journal(MAIN).contains("Elder Bram")).is_true()
	GameState.set_flag(StoryGates.KEEP_GATE, true)
	assert_str(String(Quests.runner.stage(MAIN))).is_equal("keep")
	GameState.set_flag(StoryGates.WARDEN_BEATEN, true)
	assert_str(String(Quests.runner.stage(MAIN))).is_equal("rest")
	GameState.start_next_day()
	assert_str(String(Quests.runner.stage(MAIN))).is_equal("crypt")
	assert_bool(GameState.get_flag(StoryGates.CRYPT_OPEN) == true).is_true()
	GameState.set_flag(&"crypt_shade_beaten", true)
	assert_str(String(Quests.runner.status(MAIN))).is_equal(String(QuestState.COMPLETE))


func test_an_old_save_still_planting_is_guided_from_the_first_thing_it_has_not_done() -> void:
	# The same hero a morning earlier, his first seed not yet in: "plant" led to Bram then, and
	# leads into the guide now. He has drunk sweet water and found scrap; he has dug nothing.
	var old: Dictionary = _old()
	old["quests"][String(MAIN)] = "plant"
	(old["flags"] as Dictionary).erase("planted_first_crop")
	_load_old(old)
	assert_str(String(Quests.runner.stage(MAIN))).is_equal("plant")
	GameState.set_flag(StoryGates.FIRST_CROP, true)
	assert_str(String(Quests.runner.stage(MAIN))).override_failure_message("water and scrap are found already: the shovel is next").is_equal("dig")
	# Bram will still speak of the keep at once: his gate is the seed, not the journal.
	assert_bool(ConditionEvaluator.for_state(GameState).is_met({"type": "flag", "flag": "planted_first_crop", "value": true})).is_true()


func test_the_old_saves_favours_go_on_under_their_new_names() -> void:
	_load_old(_old())
	assert_str(Quests.runner.title(&"eggs_for_tilda")).is_equal("Eggs for the Waystation")
	assert_str(Quests.runner.objectives(&"eggs_for_tilda")[0]["text"]).is_equal("Bring the eggs to Gleaner Maud")
	assert_bool(bool(Quests.runner.objectives(&"eggs_for_tilda")[0]["done"])).is_false()
	# The basket handed over (to Maud now), then Oda told: the flags are the ones they were.
	GameState.add_item(&"egg_basket", -1)
	GameState.set_flag(&"eggs_delivered", true)
	assert_str(String(Quests.runner.stage(&"eggs_for_tilda"))).is_equal("tell_oda")
	GameState.set_flag(&"told_oda_eggs", true)
	assert_str(String(Quests.runner.status(&"eggs_for_tilda"))).is_equal(String(QuestState.COMPLETE))
	# The shuttle is still looked for, and the tampers still to report.
	assert_str(String(Quests.runner.status(&"lost_shuttle"))).is_equal(String(QuestState.ACTIVE))
	assert_str(String(Quests.runner.stage(&"slime_bounty"))).is_equal("report")
	GameState.set_flag(&"reported_slimes", true)
	assert_str(String(Quests.runner.status(&"slime_bounty"))).is_equal(String(QuestState.COMPLETE))
	# What he had made friends for is as it was; the three new people are strangers.
	for who: StringName in [&"gleaner_maud", &"nell", &"liftkeeper_hod"]:
		assert_int(GameState.friend_points(who)).override_failure_message("%s is a stranger" % who).is_equal(0)
	assert_bool(GameState.get_flag(&"met_gleaners") == true).is_false()


func _old() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVE))


func _load_old(old: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(SaveSystem.save_dir)
	var file: FileAccess = FileAccess.open(SaveSystem.slot_path(TEST_SLOT), FileAccess.WRITE)
	file.store_string(JSON.stringify(old, "\t"))
	file.close()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	Quests.refresh()
