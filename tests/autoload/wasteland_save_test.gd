extends GdUnitTestSuite
## Save version 7 and the new game's own save place (the wasteland pivot, N4): a save is marked
## as the new game's, keeps thirst, whether he has eaten, what has been searched and what the
## shops sold today, and keeps the ground he has changed by map under "land" (the homestead's
## cleared, lying and standing cells under land.homestead; the homestead keeps its buildings,
## hay and animals). A version 6 save, written by the game as it stood, loads with all it had.
## And the cosy game's save is never written, moved or removed: tried here in a folder of the
## test's own, never on the player's file.

const TEST_SLOT: int = 957
const OLD_SAVES: String = "res://tests/fixtures/saves"
const V6_YARD: String = "v6_a_yard_on_the_farm.json"
const V6_BUILDINGS: String = "v6_buildings_before_animals.json"
## A folder of this test's own, standing in for the save folder: the "cosy" files lie in it
## and the new game's in its folder "wasteland".
const FOLDER: String = "user://test_n4_save_places"
const COSY_FILES: Dictionary = {
	"slot_1.json": "{\"version\": 6, \"note\": \"the cosy game, as the player left it\"}",
	"slot_1.backup.json": "{\"version\": 6, \"note\": \"the save before that\"}",
	"slot_1.json.tmp": "half a save",
}


func before_test() -> void:
	GameState.clear()


func after_test() -> void:
	GameState.clear()
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.save_dir = SaveSystem.SAVE_DIR
	SaveSystem.cosy_dir = SaveSystem.COSY_DIR
	_empty(FOLDER.path_join(SaveFiles.GAME_FOLDER))
	_empty(FOLDER)


func test_a_new_game_is_version_7_and_marked_as_the_new_game() -> void:
	assert_int(GameState.SAVE_VERSION).is_equal(7)
	GameState.new_game()
	var saved: Dictionary = GameState.to_dict()
	assert_int(int(saved["version"])).is_equal(7)
	assert_str(str(saved["game"])).is_equal("wasteland")
	assert_float(float(saved["thirst"])).override_failure_message("a new game has drunk").is_equal(100.0)
	assert_bool(bool(saved["ate"])).override_failure_message("and has not eaten yet").is_false()
	assert_dict(saved["searched"]).is_empty()
	assert_dict(saved["land"]).override_failure_message("the land's final shape: a map to its cells").is_equal({"homestead": {"cleared": []}})
	assert_dict(saved["homestead"]).override_failure_message("the homestead keeps only what is its own").is_empty()


func test_the_new_parts_go_through_a_save_and_back() -> void:
	GameState.new_game()
	GameState.mine().number = 4242
	GameState.set_thirst(41.5)
	GameState.ate_today = true
	GameState.add_item(GameState.COIN, 50)
	assert_bool(GameState.search(&"village", Vector2i(5, 13), &"trunk").is_empty()).is_false()
	GameState.search(&"south_field", Vector2i(22, 25), &"heap")
	var bread: Dictionary = _ware(&"bread")
	assert_str(GameState.buy(bread)).is_equal("")
	GameState.homestead().clear(Vector2i(28, 17))
	GameState.add_item(&"fence", 1)
	assert_bool(GameState.set_down(&"homestead", Vector2i(33, 12), &"fence")).is_true()
	assert_int(SaveSystem.save_to_slot(TEST_SLOT)).is_equal(OK)
	var on_disk: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SaveSystem.slot_path(TEST_SLOT)))
	assert_int(int(on_disk["version"])).is_equal(7)
	assert_float(float(on_disk["thirst"])).is_equal(41.5)
	assert_dict(on_disk["searched"]).is_equal({"village/5,13": 1.0, "south_field/22,25": 1.0})
	assert_dict(on_disk["shops"]).is_equal({"day": 1.0, "bought": {"tilda": {"bread": 1.0}}})
	assert_dict(on_disk["land"]).is_equal({"homestead": {"cleared": ["28,17"], "standing": {"33,12": {"item": "fence"}}}})
	assert_bool((on_disk["homestead"] as Dictionary).has("cleared")).override_failure_message("the cells are kept once, under land").is_false()
	var before: String = JSON.stringify(GameState.to_dict(), "", true)
	GameState.clear()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	assert_str(JSON.stringify(GameState.to_dict(), "", true)).is_equal(before)
	assert_float(GameState.thirst).is_equal(41.5)
	assert_bool(GameState.ate_today).is_true()
	assert_bool(GameState.is_searched(&"village", Vector2i(5, 13), &"trunk")).is_true()
	assert_bool(GameState.is_searched(&"village", Vector2i(12, 12), &"heap")).is_false()
	assert_int(GameState.bought_today(bread)).is_equal(1)
	assert_bool(GameState.homestead().is_cleared(Vector2i(28, 17))).is_true()
	assert_that(GameState.homestead().standing_at(Vector2i(33, 12))).is_equal(&"fence")


func test_a_save_without_the_new_parts_reads_them_with_defaults() -> void:
	# What N6 and N7 lean on: a field a save doesn't have is read as nothing done.
	GameState.new_game()
	var bare: Dictionary = GameState.to_dict()
	for key: String in ["thirst", "ate", "searched", "shops", "land", "game"]:
		bare.erase(key)
	GameState.from_dict(bare)
	assert_float(GameState.thirst).override_failure_message("thirst left out is a full bar").is_equal(GameState.max_thirst())
	assert_bool(GameState.ate_today).override_failure_message("and its first night is no hungry one").is_true()
	assert_dict(GameState.searched).is_empty()
	assert_int(GameState.homestead().cleared_count()).is_equal(0)
	# A land that names other maps, or says nonsense, is no trouble.
	var odd: Dictionary = GameState.to_dict()
	odd["land"] = {"south_field": {"cleared": ["3,3"], "dug": ["4,4"]}, "homestead": "nonsense"}
	odd["searched"] = {"village/5,13": "yesterday", "old_wood/14,4": 2}
	odd["thirst"] = 400
	GameState.from_dict(odd)
	assert_int(GameState.homestead().cleared_count()).is_equal(0)
	assert_dict(GameState.searched).is_equal({"old_wood/14,4": 2})
	assert_float(GameState.thirst).is_equal(GameState.max_thirst())


func test_a_version_6_save_with_a_yard_loads_with_its_cells_under_land() -> void:
	var old: Dictionary = _old_save(V6_YARD)
	assert_int(int(old["version"])).is_equal(6)
	var yard: Dictionary = (old["homestead"] as Dictionary).duplicate(true)
	assert_int((yard["cleared"] as Array).size()).is_equal(3)
	var moved: Dictionary = SaveSystem.migrate(old.duplicate(true), 6)
	assert_str(str(moved["game"])).is_equal("wasteland")
	assert_dict(moved["land"]).override_failure_message("cleared, lying and standing move as they are").is_equal({"homestead": {"cleared": yard["cleared"], "lying": yard["lying"], "standing": yard["standing"]}})
	assert_dict(moved["homestead"]).override_failure_message("a yard with no buildings leaves the homestead empty").is_empty()
	_write_and_load(old)
	assert_int(int(GameState.to_dict()["version"])).is_equal(7)
	for cell_key: String in yard["cleared"]:
		assert_bool(GameState.homestead().is_cleared(Farm.cell_of(cell_key))).override_failure_message("%s is still cleared" % cell_key).is_true()
	for cell_key: String in yard["lying"]:
		assert_str(String(GameState.homestead().lying_at(Farm.cell_of(cell_key)))).is_equal(str(yard["lying"][cell_key]))
	for cell_key: String in yard["standing"]:
		assert_str(String(GameState.homestead().standing_at(Farm.cell_of(cell_key)))).is_equal(str(yard["standing"][cell_key]["item"]))
		assert_int(GameState.homestead().age_at(Farm.cell_of(cell_key))).is_equal(int((yard["standing"][cell_key] as Dictionary).get("age", 0)))
	assert_int(GameState.homestead().placed_count()).is_equal(8)
	# What it never had: a full thirst bar, a night that is no hungry one, nothing searched.
	assert_float(GameState.thirst).is_equal(GameState.max_thirst())
	assert_bool(GameState.ate_today).is_true()
	assert_dict(GameState.searched).is_empty()
	# And everything else it had, untouched.
	assert_int(GameState.day).is_equal(int(old["day"]))
	assert_float(GameState.energy).is_equal(float(old["energy"]))
	assert_str(_plain(GameState.player)).is_equal(_plain(old["player"]))
	assert_int(GameState.inventory.size()).is_equal((old["inventory"] as Array).size())
	assert_str(_plain(GameState.to_dict()["land"]["homestead"])).is_equal(_plain({"cleared": yard["cleared"], "lying": yard["lying"], "standing": yard["standing"]}))


func test_a_version_6_save_with_buildings_keeps_them_on_the_homestead() -> void:
	var old: Dictionary = _old_save(V6_BUILDINGS)
	assert_int(int(old["version"])).is_equal(6)
	var was: Dictionary = (old["homestead"] as Dictionary).duplicate(true)
	_write_and_load(old)
	var now: Dictionary = GameState.to_dict()
	assert_int(GameState.homestead().cleared_count()).is_equal(48)
	for key: String in ["cleared", "lying", "standing"]:
		assert_str(_plain(now["land"]["homestead"][key])).override_failure_message(key).is_equal(_plain(was[key]))
	assert_str(_plain(now["homestead"]["buildings"])).is_equal(_plain(was["buildings"]))
	assert_int(int(now["homestead"]["hay"])).is_equal(12)
	for key: String in ["cleared", "lying", "standing"]:
		assert_bool((now["homestead"] as Dictionary).has(key)).override_failure_message("%s is under land, not under homestead" % key).is_false()
	for id: String in was["buildings"]:
		assert_bool(GameState.homestead().has_building(StringName(id))).override_failure_message("%s still stands" % id).is_true()


func test_the_new_games_saves_have_a_folder_of_their_own() -> void:
	assert_str(SaveSystem.COSY_DIR).is_equal("user://saves")
	assert_str(SaveSystem.SAVE_DIR).is_equal("user://saves/wasteland")
	assert_str(SaveSystem.save_dir).is_equal(SaveSystem.SAVE_DIR)
	assert_str(SaveFiles.game_dir("user://saves")).is_equal(SaveSystem.SAVE_DIR)
	for slot: int in [1, 900, 901, 956, 957]:
		assert_str(SaveSystem.slot_path(slot)).override_failure_message("slot %d" % slot).is_equal("user://saves/wasteland/slot_%d.json" % slot)
		assert_str(SaveSystem.backup_path(slot)).is_equal("user://saves/wasteland/slot_%d.backup.json" % slot)
	# The cosy game's three files are kept apart; the new game's are not.
	for name: String in COSY_FILES:
		assert_bool(SaveFiles.is_kept_apart("C:/x/saves/" + name, "C:/x/saves")).override_failure_message(name).is_true()
		assert_bool(SaveFiles.is_kept_apart("C:/x/saves/wasteland/" + name, "C:/x/saves")).is_false()
	assert_bool(SaveFiles.is_kept_apart("C:\\X\\Saves\\slot_1.json", "c:/x/saves/")).override_failure_message("however the path is written").is_true()
	assert_bool(SaveFiles.is_kept_apart("C:/x/saves/wasteland/../slot_1.json", "C:/x/saves")).is_true()
	assert_bool(SaveFiles.is_kept_apart("C:/x/other/slot_1.json", "C:/x/saves")).is_false()
	assert_bool(SaveFiles.is_kept_apart("C:/x/saves/slot_1.json", "")).is_false()


func test_the_cosy_save_is_never_written_moved_or_removed() -> void:
	_lay_cosy_files()
	SaveSystem.cosy_dir = FOLDER
	SaveSystem.save_dir = SaveFiles.game_dir(FOLDER)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	# The title offers only the new game's saves: with a cosy save lying there, nothing to continue.
	assert_bool(SaveSystem.has_save()).override_failure_message("the cosy save is no save of this game").is_false()
	assert_bool(SaveSystem.has_backup()).is_false()
	assert_dict(SaveSystem.summary()).is_empty()
	assert_int(SaveSystem.load_game()).is_equal(ERR_FILE_NOT_FOUND)
	# A whole life of the new game's slot 1: saved, saved again (a backup is kept), loaded, erased.
	GameState.new_game()
	assert_int(SaveSystem.save_game()).is_equal(OK)
	GameState.add_item(&"bread", 2)
	assert_int(SaveSystem.save_game()).is_equal(OK)
	assert_bool(FileAccess.file_exists(FOLDER.path_join("wasteland/slot_1.json"))).is_true()
	assert_bool(FileAccess.file_exists(FOLDER.path_join("wasteland/slot_1.backup.json"))).is_true()
	assert_int(SaveSystem.load_game()).is_equal(OK)
	assert_int(SaveSystem.load_backup()).is_equal(OK)
	_cosy_files_are_as_they_were("after saving, loading and a backup")
	SaveSystem.erase_slot(SaveSystem.GAME_SLOT)
	assert_bool(SaveSystem.has_save()).is_false()
	_cosy_files_are_as_they_were("after erasing the new game's slot")
	# Even pointed at the cosy folder by mistake, nothing is written, moved or removed there.
	SaveSystem.save_dir = FOLDER
	assert_int(SaveSystem.save_game()).override_failure_message("a save into the cosy folder is refused").is_equal(ERR_FILE_NO_PERMISSION)
	SaveSystem.erase_slot(SaveSystem.GAME_SLOT)
	assert_int(SaveSystem.write_file.call(FOLDER.path_join("slot_1.json"), "{}")).is_equal(ERR_FILE_NO_PERMISSION)
	_cosy_files_are_as_they_were("after a save and an erase pointed at the cosy folder itself")
	assert_int(DirAccess.get_files_at(FOLDER).size()).override_failure_message("no file was added beside them").is_equal(COSY_FILES.size())


func test_the_real_folders_are_where_the_test_left_them() -> void:
	# after_test put them back: a later suite saves to the new game's folder.
	assert_str(SaveSystem.save_dir).is_equal(SaveSystem.SAVE_DIR)
	assert_str(SaveSystem.cosy_dir).is_equal(SaveSystem.COSY_DIR)


func _ware(item: StringName) -> Dictionary:
	for ware: Dictionary in Shop.wares(DataRegistry.get_shop(&"tilda"), DataRegistry.entries(&"crops")):
		if StringName(str(ware.get("item", ""))) == item:
			return ware
	return {}


func _old_save(name: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVES.path_join(name)))


## The old save, written as it is to this test's slot and loaded as the game loads a save.
func _write_and_load(old: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(SaveSystem.save_dir)
	var file: FileAccess = FileAccess.open(SaveSystem.slot_path(TEST_SLOT), FileAccess.WRITE)
	file.store_string(JSON.stringify(old, "\t"))
	file.close()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)


func _lay_cosy_files() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	for name: String in COSY_FILES:
		var file: FileAccess = FileAccess.open(FOLDER.path_join(name), FileAccess.WRITE)
		file.store_string(str(COSY_FILES[name]))
		file.close()


func _cosy_files_are_as_they_were(when: String) -> void:
	for name: String in COSY_FILES:
		assert_bool(FileAccess.file_exists(FOLDER.path_join(name))).override_failure_message("%s is still there %s" % [name, when]).is_true()
		assert_str(FileAccess.get_file_as_string(FOLDER.path_join(name))).override_failure_message("%s is as it was %s" % [name, when]).is_equal(str(COSY_FILES[name]))


## Removes this test's own files from `folder` (never anything else: only the names it made).
func _empty(folder: String) -> void:
	if not DirAccess.dir_exists_absolute(folder):
		return
	for name: String in DirAccess.get_files_at(folder):
		if name.begins_with("slot_1."):
			DirAccess.remove_absolute(folder.path_join(name))
	DirAccess.remove_absolute(folder)


## `value` as a save file would hold it (whole numbers read back from JSON are decimals), keys
## in order, so that what is in the game and what was read from a file compare alike.
func _plain(value: Variant) -> String:
	return JSON.stringify(JSON.parse_string(JSON.stringify(value)), "", true)
