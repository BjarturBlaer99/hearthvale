extends GdUnitTestSuite
## DataRegistry: the shipped content is valid, and bad content is reported, not loaded.

const DataRegistryScript: GDScript = preload("res://autoload/data_registry.gd")
const FIXTURES: String = "res://tests/fixtures"

var _registry: Node


func before_test() -> void:
	# A fresh, un-parented instance: _ready() never runs, so loading bad fixtures
	# only fills `errors` instead of stopping the run.
	_registry = auto_free(DataRegistryScript.new())


func test_project_data_loads_without_errors() -> void:
	var errors: PackedStringArray = _registry.load_all()
	assert_array(Array(errors)).override_failure_message("\n".join(errors)).is_empty()


func test_starting_items_are_registered_in_id_order() -> void:
	# (P2d added the food: blossom_tea, bread, cherry_blossom, mushroom, wild_berries. P3a added
	# the farm's tools: hoe, watering_can, and the water the can holds. P3b added the five crops
	# and a seed for each. P3c added four dishes: mushroom_soup, pumpkin_pie, roast_turnip,
	# vegetable_stew. The Homestead's phase 3 added hay and a kit for each building, phase 4 an egg, milk,
	# wool, cloth and three dishes: custard, fried_egg, omelette. The icons-axe-bar plan's step A2
	# the three axes. The wasteland pivot's N4 the flask, its two waters, scrap, wire and glass.
	# N7 the camp's five: clay_wall, field_chest, plank_door, plate_wall, watch_fire. N9 the
	# scavenged weapons: harrow_pike, plough_blade, shard_arrow, spring_bow.)
	_registry.load_all()
	assert_array(_registry.ids(&"items")).is_equal([&"arrow", &"axe", &"barn_kit", &"bench", &"berry_jam", &"big_key", &"blossom_tea", &"bog_mushroom", &"bomb", &"bow", &"bread", &"carrot", &"carrot_cake", &"carrot_seeds", &"cattail_root", &"cherry_blossom", &"cherry_sapling", &"clay", &"clay_wall", &"cloth", &"coal", &"coin", &"coop_kit", &"copper_axe", &"copper_bar", &"copper_hoe", &"copper_ore", &"copper_pickaxe", &"copper_watering_can", &"crystal", &"custard", &"dirt_path", &"ditch_water", &"egg", &"egg_basket", &"ember_bar", &"ember_hoe", &"ember_ore", &"ember_pickaxe", &"ember_tea", &"ember_watering_can", &"fence", &"fibre", &"field_chest", &"flask", &"flower_bed_blue", &"flower_bed_red", &"flower_bed_yellow", &"fried_egg", &"gate", &"glass", &"gold_bar", &"gold_ore", &"harrow_pike", &"hay", &"hedge", &"hoe", &"iron_axe", &"iron_bar", &"iron_hoe", &"iron_ore", &"iron_pickaxe", &"iron_sword", &"iron_watering_can", &"lamp_post", &"lantern", &"marsh_berries", &"marsh_stew", &"milk", &"miners_lantern", &"mushroom", &"mushroom_soup", &"oak_sapling", &"omelette", &"pickaxe", &"plank_door", &"plate_wall", &"plough_blade", &"potato", &"potato_seeds", &"pumpkin", &"pumpkin_pie", &"pumpkin_seeds", &"roast_turnip", &"scrap", &"shard_arrow", &"shed_kit", &"shepherds_pie", &"shovel", &"silo_kit", &"small_key", &"spring_bow", &"sprinkler", &"stone", &"stone_flooring", &"stone_path", &"sweet_water", &"turnip", &"turnip_seeds", &"vegetable_stew", &"watch_fire", &"water", &"watering_can", &"weavers_shuttle", &"well_kit", &"wheat", &"wheat_seeds", &"wild_berries", &"wire", &"wisp_ember", &"wood", &"wood_path", &"wooden_flooring", &"wooden_shield", &"wooden_sword", &"wool"])
	assert_str(_registry.get_item(&"wooden_sword").get("name", "")).is_equal("Wooden Sword")
	var found: Array = []
	for entry: Dictionary in _registry.entries(&"items"):
		found.append(entry["id"])
	assert_array(found).is_equal(["arrow", "axe", "barn_kit", "bench", "berry_jam", "big_key", "blossom_tea", "bog_mushroom", "bomb", "bow", "bread", "carrot", "carrot_cake", "carrot_seeds", "cattail_root", "cherry_blossom", "cherry_sapling", "clay", "clay_wall", "cloth", "coal", "coin", "coop_kit", "copper_axe", "copper_bar", "copper_hoe", "copper_ore", "copper_pickaxe", "copper_watering_can", "crystal", "custard", "dirt_path", "ditch_water", "egg", "egg_basket", "ember_bar", "ember_hoe", "ember_ore", "ember_pickaxe", "ember_tea", "ember_watering_can", "fence", "fibre", "field_chest", "flask", "flower_bed_blue", "flower_bed_red", "flower_bed_yellow", "fried_egg", "gate", "glass", "gold_bar", "gold_ore", "harrow_pike", "hay", "hedge", "hoe", "iron_axe", "iron_bar", "iron_hoe", "iron_ore", "iron_pickaxe", "iron_sword", "iron_watering_can", "lamp_post", "lantern", "marsh_berries", "marsh_stew", "milk", "miners_lantern", "mushroom", "mushroom_soup", "oak_sapling", "omelette", "pickaxe", "plank_door", "plate_wall", "plough_blade", "potato", "potato_seeds", "pumpkin", "pumpkin_pie", "pumpkin_seeds", "roast_turnip", "scrap", "shard_arrow", "shed_kit", "shepherds_pie", "shovel", "silo_kit", "small_key", "spring_bow", "sprinkler", "stone", "stone_flooring", "stone_path", "sweet_water", "turnip", "turnip_seeds", "vegetable_stew", "watch_fire", "water", "watering_can", "weavers_shuttle", "well_kit", "wheat", "wheat_seeds", "wild_berries", "wire", "wisp_ember", "wood", "wood_path", "wooden_flooring", "wooden_shield", "wooden_sword", "wool"])


func test_missing_required_field_is_reported_and_not_loaded() -> void:
	var errors: PackedStringArray = _registry.load_all(FIXTURES.path_join("missing_field"))
	_assert_reported(errors, "missing required field 'name'")
	assert_bool(_registry.has_entry(&"items", &"nameless")).is_false()


func test_duplicate_ids_are_reported() -> void:
	var errors: PackedStringArray = _registry.load_all(FIXTURES.path_join("duplicate"))
	_assert_reported(errors, "duplicate item id 'twin'")


func test_unresolved_references_are_reported() -> void:
	var errors: PackedStringArray = _registry.load_all(FIXTURES.path_join("bad_reference"))
	_assert_reported(errors, "unknown item id 'unobtainium'")
	_assert_reported(errors, "unknown stage 'nowhere'")
	_assert_reported(errors, "unknown quest status 'abandoned'")
	_assert_reported(errors, "can never finish")


func test_the_sorted_lists_are_kept_as_copies_and_follow_the_data() -> void:
	# The lists are worked out once (the dungeons' lag, 2026-11-25): what a caller does to one
	# never reaches the next, and loading other data gives that data's lists.
	_registry.load_all()
	var ids: Array[StringName] = _registry.ids(&"items")
	var count: int = ids.size()
	ids.clear()
	var entries: Array[Dictionary] = _registry.entries(&"items")
	entries.reverse()
	assert_int(_registry.ids(&"items").size()).is_equal(count)
	assert_str(str(_registry.entries(&"items")[0]["id"])).override_failure_message("still in id order").is_equal("arrow")
	_registry.load_all(FIXTURES.path_join("bad_wood"))
	var fixture_ids: Array[StringName] = _registry.ids(&"items")
	assert_bool(fixture_ids.size() < count).override_failure_message("the fixture's own items, not the project's kept list").is_true()
	var expected: Array = fixture_ids.map(func(id: StringName) -> String: return String(id))
	expected.sort()
	assert_array(fixture_ids.map(func(id: StringName) -> String: return String(id))).is_equal(expected)
	assert_int(_registry.entries(&"items").size()).is_equal(fixture_ids.size())
	_registry.load_all()
	assert_int(_registry.ids(&"items").size()).is_equal(count)


func test_villagers_and_signs_have_their_conversations() -> void:
	_registry.load_all()
	for id: StringName in [&"elder_bram", &"wenna_weaver", &"sign_welcome"]:
		assert_bool(_registry.has_entry(&"dialogues", id)).override_failure_message("dialogue '%s'" % id).is_true()


func test_enemies_are_registered() -> void:
	_registry.load_all()
	assert_array(Array(_registry.ids(&"enemies")).map(func(id: StringName) -> String: return String(id))).is_equal(["bat", "bogwisp", "cragboar", "crypt_shade", "goblin_archer", "iron_warden", "night_breaker", "night_moth", "slime"])
	assert_str(str(_registry.get_enemy(&"slime").get("behaviour", ""))).is_equal("hopper")
	assert_str(str(_registry.get_enemy(&"iron_warden")["boss"]["weak_point"])).override_failure_message("the keep's boss needs the bow").is_equal("arrow")


func test_a_ranged_weapons_ammo_must_be_an_item() -> void:
	var errors: PackedStringArray = _registry.load_all(FIXTURES.path_join("bad_ammo"))
	_assert_reported(errors, "unknown item id 'pebble'")


func test_bad_enemies_are_reported() -> void:
	var errors: PackedStringArray = _registry.load_all(FIXTURES.path_join("bad_enemy"))
	_assert_reported(errors, "unknown behaviour 'teleporter'")
	_assert_reported(errors, "unknown item id 'ruby'")
	_assert_reported(errors, "unknown type 'treasure'")
	_assert_reported(errors, "needs a 'weight' above 0")
	_assert_reported(errors, "unknown weak_point 'song'")


func test_breakables_are_registered() -> void:
	_registry.load_all()
	assert_array(Array(_registry.ids(&"breakables")).map(func(id: StringName) -> String: return String(id))).contains_exactly_in_any_order(["grass", "pot", "branch", "stump", "weeds", "bush", "log", "farm_stump", "meadow_grass", "timber"])
	assert_array(_registry.get_breakable(&"pot")["breaks_on"]).contains(["sword", "bomb"])


func test_bad_breakables_are_reported() -> void:
	var errors: PackedStringArray = _registry.load_all(FIXTURES.path_join("bad_breakable"))
	_assert_reported(errors, "'breaks_on' has unknown 'song'")
	_assert_reported(errors, "unknown burst 'confetti'")
	_assert_reported(errors, "unknown item id 'gold_bar'")


func test_dialogue_speakers_must_be_a_map() -> void:
	var errors: PackedStringArray = _registry.load_all(FIXTURES.path_join("bad_speakers"))
	_assert_reported(errors, "'speakers' must be an object")


func test_unknown_data_folders_are_reported() -> void:
	# The old water network folder is no longer a kind of content.
	var errors: PackedStringArray = _registry.load_all(FIXTURES.path_join("old_water"))
	_assert_reported(errors, "unknown data directory")


func test_missing_data_root_is_reported() -> void:
	var errors: PackedStringArray = _registry.load_all(FIXTURES.path_join("does_not_exist"))
	_assert_reported(errors, "data directory does not exist")


func _assert_reported(errors: PackedStringArray, fragment: String) -> void:
	var found: bool = false
	for message: String in errors:
		if message.contains(fragment):
			found = true
			break
	var message: String = "Expected an error containing \"%s\"; got:\n%s" % [fragment, "\n".join(errors)]
	assert_bool(found).override_failure_message(message).is_true()
