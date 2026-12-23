extends GdUnitTestSuite
## The title reads the first area while the menu waits (the polish plan, step A2): a new game's
## village is read on a thread of its own as the title opens, the area "Continue" names is kept
## once it is read to be named, and going into either takes the scene read, waiting for it if
## it isn't read yet. Uses a slot of its own.

const TITLE: String = "res://ui/title_screen.tscn"
const VILLAGE: String = "res://world/areas/village/village.tscn"
const WOOD: String = "res://world/areas/old_wood/old_wood.tscn"
const TEST_SLOT: int = 967

var _title_screen: TitleScreen
var _travelled: Array[String] = []


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = TEST_SLOT
	_travelled = []


func after_test() -> void:
	if is_instance_valid(_title_screen):
		_title_screen.free()
	_title_screen = null
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	GameState.clear()


func test_with_no_save_the_village_is_read_on_a_thread_as_the_title_opens() -> void:
	var title: TitleScreen = _title()
	assert_str(title.reading()).is_equal(VILLAGE)
	assert_int(ResourceLoader.load_threaded_get_status(VILLAGE)).is_not_equal(ResourceLoader.THREAD_LOAD_INVALID_RESOURCE)


func test_a_new_game_chosen_before_the_village_is_read_waits_for_it() -> void:
	var title: TitleScreen = _title()
	# Chosen at once: the scene to go into is the one being read, taken when it is done.
	title.choose(TitleScreen.NEW_GAME)
	assert_array(_travelled).is_equal([VILLAGE])
	var scene: PackedScene = title.scene_at(VILLAGE)
	assert_object(scene).is_not_null()
	assert_str(scene.resource_path).is_equal(VILLAGE)
	assert_str(title.reading()).is_empty()
	# Asked again, it is the same scene, kept.
	assert_bool(is_same(title.scene_at(VILLAGE), scene)).is_true()


func test_the_area_continue_names_is_kept_and_continue_goes_into_it() -> void:
	GameState.update_player(&"old_wood", Vector2i(10, 10))
	assert_int(SaveSystem.save_game()).is_equal(OK)
	var title: TitleScreen = _title()
	assert_str(title.shown_lines()[0]).starts_with("> Continue   The Old Wood")
	var scene: PackedScene = title.scene_at(WOOD)
	assert_object(scene).is_not_null()
	assert_str(scene.resource_path).is_equal(WOOD)
	title.choose(TitleScreen.CONTINUE)
	assert_array(_travelled).is_equal([WOOD])
	# The village is read ahead all the same, for a new game.
	assert_str(title.reading()).is_equal(VILLAGE)


func test_a_save_made_in_the_village_while_it_is_being_read_takes_the_threads_read() -> void:
	# The title is open and reading the village on its thread when a save made in the village
	# turns up (wasteland N4 found it): naming it on "Continue" takes that read. A plain read of
	# a scene a thread is still reading waited for ever.
	var title: TitleScreen = _title()
	assert_str(title.reading()).is_equal(VILLAGE)
	GameState.update_player(&"village", Vector2i(20, 18))
	assert_int(SaveSystem.save_game()).is_equal(OK)
	title.refresh()
	assert_str(title.shown_lines()[0]).starts_with("> Continue   Hearthvale")
	assert_str(title.reading()).override_failure_message("the thread's read was taken").is_empty()
	assert_str(title.scene_at(VILLAGE).resource_path).is_equal(VILLAGE)


func test_another_scene_wanted_while_the_village_is_read_waits_for_that_read_first() -> void:
	# A plain read beside the thread's can wait for ever: the title froze so with a save that
	# couldn't be read, as it looked up the name of the place its backup was made in.
	var title: TitleScreen = _title()
	assert_str(title.reading()).is_equal(VILLAGE)
	assert_str(title.scene_at(WOOD).resource_path).is_equal(WOOD)
	assert_str(title.reading()).override_failure_message("the thread's read was taken first").is_empty()
	assert_bool(title._kept.has(VILLAGE)).override_failure_message("and kept, for a new game to go into").is_true()
	assert_str(title.scene_at(VILLAGE).resource_path).is_equal(VILLAGE)


func test_a_scene_never_asked_for_is_read_when_wanted() -> void:
	var title: TitleScreen = _title()
	var scene: PackedScene = title.scene_at(WOOD)
	assert_str(scene.resource_path).is_equal(WOOD)


func _title() -> TitleScreen:
	_title_screen = (load(TITLE) as PackedScene).instantiate()
	_title_screen.travel = func(path: String) -> void: _travelled.append(path)
	get_tree().root.add_child(_title_screen)
	return _title_screen
