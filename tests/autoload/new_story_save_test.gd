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


func _old() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVE))


func _load_old(old: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(SaveSystem.save_dir)
	var file: FileAccess = FileAccess.open(SaveSystem.slot_path(TEST_SLOT), FileAccess.WRITE)
	file.store_string(JSON.stringify(old, "\t"))
	file.close()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	Quests.refresh()
