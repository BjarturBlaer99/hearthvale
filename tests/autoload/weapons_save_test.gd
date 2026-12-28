extends GdUnitTestSuite
## The save and the scavenged weapons (the wasteland pivot, N9): the save is still version 7 (a
## weapon is an item in the pack, a blade in hand is the item button's own id, and each weapon's
## slot is a column of the bar, as the bow's always was); and a version 7 save written by the
## game as it stood before N9 (a hero in the Ploughlands with both swords, the bow in hand and
## the makings of all three weapons in his pack) loads with all it had, his bar as he left it,
## and he makes and takes up the new weapons from there.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const TEST_SLOT: int = 947
const OLD_SAVE: String = "res://tests/fixtures/saves/v7_before_the_weapons.json"
const PLOUGHLANDS: String = "res://world/areas/ploughlands/ploughlands.tscn"
const WEAPONS: Array[StringName] = [&"plough_blade", &"harrow_pike", &"spring_bow", &"shard_arrow"]

var _area: Node


func before_test() -> void:
	GameState.clear()
	SaveSystem.erase_slot(TEST_SLOT)


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	SaveSystem.erase_slot(TEST_SLOT)


func test_the_save_is_still_version_7_and_a_new_game_carries_none_of_them() -> void:
	assert_int(GameState.SAVE_VERSION).override_failure_message("N9 adds items, not a field: no new version").is_equal(7)
	GameState.new_game()
	var saved: String = JSON.stringify(GameState.to_dict())
	for id: StringName in WEAPONS:
		assert_int(GameState.item_count(id)).is_equal(0)
		assert_bool(saved.contains(String(id))).override_failure_message("a new game's save names no %s" % id).is_false()


func test_a_blade_in_hand_and_each_weapons_slot_are_saved_and_come_back() -> void:
	GameState.new_game()
	for item: Array in [[&"wooden_sword", 1], [&"bow", 1], [&"arrow", 9], [&"plough_blade", 1], [&"spring_bow", 1], [&"shard_arrow", 17], [&"harrow_pike", 1]]:
		GameState.add_item(item[0], item[1])
	assert_bool(GameState.move_on_bar(_slot_of(&"harrow_pike"), _slot_of(&"bow"))).override_failure_message("the pike and the bow change places").is_true()
	GameState.equip(&"plough_blade")
	var bar: Array = _shown()
	assert_array(bar).is_equal(["wooden_sword", "harrow_pike", "plough_blade", "spring_bow", "bow"])
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	assert_int(int(saved["version"])).is_equal(7)
	assert_str(str(saved["equipped"])).is_equal("plough_blade")
	assert_array(saved["bar"]).is_equal([HandBar.SWORD, "harrow_pike", "plough_blade", "spring_bow", "bow"])
	GameState.clear()
	GameState.from_dict(saved)
	assert_str(String(GameState.equipped)).override_failure_message("the blade is in hand again").is_equal("plough_blade")
	assert_array(_shown()).is_equal(bar)
	assert_int(GameState.item_count(&"shard_arrow")).is_equal(17)
	assert_int(GameState.item_count(&"arrow")).is_equal(9)
	assert_str(str(PlayerController.blade().get("id", ""))).override_failure_message("what he swings").is_equal("plough_blade")
	assert_str(str(PlayerController.best_sword().get("id", ""))).is_equal("wooden_sword")
	for id: StringName in [&"plough_blade", &"harrow_pike", &"spring_bow", &"shard_arrow"]:
		assert_bool(GameState.has_found(id)).override_failure_message("%s was held" % id).is_true()


func test_a_version_7_save_from_before_n9_loads_with_all_it_had() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVE))
	assert_int(int(old["version"])).is_equal(7)
	var text: String = JSON.stringify(old)
	for id: StringName in WEAPONS:
		assert_bool(text.contains(String(id))).override_failure_message("written before there was a %s" % id).is_false()
	for flag: String in ["took_plough_blade", "took_harrow_pike", "took_spring_bow", "took_shard_arrows"]:
		assert_bool(text.contains(flag)).is_false()
	DirAccess.make_dir_recursive_absolute(SaveSystem.save_dir)
	var file: FileAccess = FileAccess.open(SaveSystem.slot_path(TEST_SLOT), FileAccess.WRITE)
	file.store_string(JSON.stringify(old, "\t"))
	file.close()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	assert_int(GameState.day).is_equal(2)
	assert_float(GameState.energy).is_equal(188.0)
	assert_float(GameState.thirst).is_equal(64.0)
	assert_int(GameState.mine().number).is_equal(909090)
	assert_str(_plain(GameState.player)).is_equal(_plain(old["player"]))
	var pack: Dictionary = {
		&"wooden_sword": 1, &"iron_sword": 1, &"bow": 1, &"arrow": 23, &"bomb": 4, &"hoe": 1, &"axe": 1, &"pickaxe": 1, &"shovel": 1,
		&"flask": 1, &"wooden_shield": 1, &"sweet_water": 3, &"coin": 187, &"scrap": 47, &"wire": 9, &"glass": 6, &"clay": 5, &"wood": 38,
		&"stone": 20, &"iron_bar": 4, &"copper_bar": 2, &"fibre": 7, &"bread": 2, &"clay_wall": 2,
	}
	assert_int(GameState.inventory.size()).override_failure_message("every stack it had, no more").is_equal(pack.size())
	for id: StringName in pack:
		assert_int(GameState.item_count(id)).override_failure_message("%s" % id).is_equal(int(pack[id]))
	# His bar as he left it, the bow in hand, and what he swings is still his best sword.
	assert_str(String(GameState.equipped)).is_equal("bow")
	assert_array(_shown()).is_equal(["iron_sword", "bow", "hoe", "bomb", "axe", "pickaxe", "shovel"])
	assert_str(str(PlayerController.blade().get("id", ""))).override_failure_message("the bow in hand: the sword's key swings the Iron Sword").is_equal("iron_sword")
	# What he did in the Ploughlands before the weapons lay there.
	assert_bool(GameState.is_searched(&"ploughlands", Vector2i(63, 22), &"hulk")).override_failure_message("the Great Plough searched").is_true()
	assert_bool(GameState.is_dug(&"ploughlands", Vector2i(8, 26))).is_true()
	assert_that(GameState.land_of(&"ploughlands").standing_at(Vector2i(6, 26))).is_equal(&"watch_fire")
	assert_that(GameState.land_of(&"ploughlands").standing_at(Vector2i(7, 27))).is_equal(&"clay_wall")
	assert_bool(bool(GameState.get_flag(&"took_wooden_shield"))).is_true()
	# Saved again it says what it said.
	var again: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	assert_int(int(again["version"])).is_equal(7)
	for part: String in ["land", "homestead", "home", "inventory", "farm", "flags", "found", "searched", "mine", "quests", "skills", "bar", "equipped", "player", "tips_seen", "friends"]:
		assert_str(_plain(again[part])).override_failure_message("'%s' reads as it did" % part).is_equal(_plain(old[part]))


func test_the_old_saves_hero_makes_all_three_and_finds_them_lying_too() -> void:
	GameState.from_dict(JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVE)))
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	SaveSystem.current_slot = TEST_SLOT
	# He has held scrap, wire and glass already, so the workbench knows all four at once.
	var known: Array[String] = []
	for recipe: Dictionary in Crafting.of_tab(GameState.known_crafts(Crafting.WORKBENCH), Crafting.TAB_MAKE):
		known.append(str(recipe["id"]))
	for id: String in ["plough_blade", "harrow_pike", "spring_bow", "shard_arrows"]:
		assert_bool(known.has(id)).override_failure_message("%s is on the workbench's list" % id).is_true()
		assert_str(GameState.craft(StringName(id))).override_failure_message("%s is made from what the old pack held" % id).is_equal("")
	assert_int(GameState.item_count(&"shard_arrow")).is_equal(6)
	assert_int(GameState.item_count(&"scrap")).override_failure_message("47, less 6, 4 and 5").is_equal(32)
	assert_int(GameState.item_count(&"wire")).override_failure_message("9, less 3 and 4").is_equal(2)
	assert_int(GameState.item_count(&"iron_bar")).override_failure_message("4, less 2 and 1").is_equal(1)
	assert_int(GameState.item_count(&"wood")).override_failure_message("38, less 1, 4, 2 and 1").is_equal(30)
	assert_int(GameState.item_count(&"glass")).is_equal(5)
	# Each new weapon takes a column at the bar's end, in the order made; nothing moved.
	assert_array(_shown()).is_equal(["iron_sword", "bow", "hoe", "bomb", "axe", "pickaxe", "shovel", "plough_blade", "harrow_pike", "spring_bow"])
	assert_str(String(GameState.equipped)).override_failure_message("the bow stays in hand").is_equal("bow")
	# And in the Ploughlands the four still lie where a new game finds them.
	_area = Steps.load_area(PLOUGHLANDS, _area)
	var land: AreaController = _area
	assert_that(land.player.motor.cell).override_failure_message("where the save left him").is_equal(Vector2i(3, 21))
	for row: Array in [["PloughBlade", &"plough_blade"], ["HarrowPike", &"harrow_pike"], ["SpringBow", &"spring_bow"], ["ShardArrows", &"shard_arrow"]]:
		var pickup: ItemPickup = land.interactables.get_node(NodePath(str(row[0])))
		assert_bool(pickup.taken()).override_failure_message("%s lies there" % row[0]).is_false()
		assert_that(pickup.item_id).is_equal(row[1])
	# A second Plough Blade has no room: a weapon doesn't stack, so it stays lying.
	var blade: ItemPickup = land.interactables.get_node(^"PloughBlade")
	assert_bool(blade.has_room()).is_false()
	var arrows: ItemPickup = land.interactables.get_node(^"ShardArrows")
	land.player.motor.place(arrows.cell())
	land.player.sync_from_motor()
	assert_bool(land.interact()).is_true()
	assert_int(GameState.item_count(&"shard_arrow")).override_failure_message("6 made and 12 found").is_equal(18)
	assert_bool(bool(GameState.get_flag(&"took_shard_arrows"))).is_true()


func _shown() -> Array:
	var out: Array = []
	for entry: Dictionary in GameState.hand_entries():
		out.append(str(entry.get("id", "")))
	return out


func _slot_of(id: StringName) -> int:
	return _shown().find(String(id))


## A value as text, its keys in order, so two can be compared whatever order they were made in.
static func _plain(value: Variant) -> String:
	return JSON.stringify(JSON.parse_string(JSON.stringify(value)), "", true)
