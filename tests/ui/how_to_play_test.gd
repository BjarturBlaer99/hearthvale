extends GdUnitTestSuite
## How to play (the UI plan's step 3): a line of the pause menu after Quests (H1), a page in
## the quest log's shape whose topics the mouse points at, the wheel steps through and Tab or
## Esc leave (H2), and topics that are data, with keys named by action and filled in from the
## input map (H3). Uses its own save slot.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")
const DataRegistryScript: GDScript = preload("res://autoload/data_registry.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const PAGE: String = "res://ui/how_to_play.tscn"
const TEST_SLOT: int = 943
## Well away from every list.
const NOWHERE: Vector2 = Vector2(3.0, 3.0)
## The topics as the step settled them, in their order.
const TITLES: Array[String] = [
	"Controls", "Your first days", "Water and thirst", "Energy, food and sleep",
	"Searching and digging", "Building", "Your field", "What you carry", "Fighting",
	"People and favours",
]

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	SaveSystem.current_slot = TEST_SLOT
	GameState.set_flag(StoryGates.FIRST_CROP, true)
	Quests.refresh()


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	get_tree().paused = false
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	GameState.clear()


func test_the_topics_are_data_in_their_order() -> void:
	var topics: Array[Dictionary] = HelpText.in_order(DataRegistry.entries(&"help"))
	assert_array(topics.map(func(topic: Dictionary) -> String: return topic["title"])).is_equal(TITLES)
	for topic: Dictionary in topics:
		assert_str(str(topic["_source"])).is_equal("res://data/help/%s.json" % topic["id"])


func test_every_brace_names_a_key_of_the_input_map_and_is_filled_in() -> void:
	var actions: Array = InputMap.get_actions()
	var names: Dictionary = HowToPlay.key_names()
	for topic: Dictionary in DataRegistry.entries(&"help"):
		var braces: PackedStringArray = HelpText.braces(str(topic["text"]))
		for name: String in braces:
			assert_bool(HelpText.is_known(name, actions)).override_failure_message("%s: {%s} names a key" % [topic["id"], name]).is_true()
			assert_bool(names.has(name)).override_failure_message("%s: {%s} has a name" % [topic["id"], name]).is_true()
		var filled: String = HelpText.fill(str(topic["text"]), names)
		assert_bool(filled.contains("{") or filled.contains("}")).override_failure_message("%s: every brace filled in" % topic["id"]).is_false()


func test_the_words_are_the_wastelands_and_no_other_games() -> void:
	# What the cosy game said, and what another game's players would know as its own.
	var gone: PackedStringArray = ["your farm", "coin", "cosy", "perk", "stimpak", "rad ", "vault", "raider", "caps"]
	var all: Array[Dictionary] = DataRegistry.entries(&"help")
	all.append_array(DataRegistry.entries(&"tips"))
	for entry: Dictionary in all:
		var words: String = (str(entry.get("title", "")) + " " + str(entry.get("text", "")) + " " + str(entry.get("words", ""))).to_lower().replace("your farmhouse", "")
		for word: String in gone:
			assert_bool(words.contains(word)).override_failure_message("'%s' says '%s'" % [entry["id"], word]).is_false()


func test_a_new_player_is_told_which_way_home_is() -> void:
	assert_str(str(DataRegistry.get_help(&"first_days")["text"])).contains("steading lies west").contains("past the last cottage").contains("One Hearth More")


func test_every_topic_fits_the_box() -> void:
	# Laid out by the page's own label, each topic's words end above its line of help (as
	# story_days_test measures the quest's stages against the quest log).
	var page: HowToPlay = auto_free((load(PAGE) as PackedScene).instantiate())
	add_child(page)
	var detail: Label = page.get_node(^"Panel/Detail")
	var room: float = (page.get_node(^"Panel/Help") as Label).position.y - detail.position.y
	var names: Dictionary = HowToPlay.key_names()
	for topic: Dictionary in DataRegistry.entries(&"help"):
		detail.text = HelpText.fill(str(topic["text"]), names)
		assert_int(detail.get_line_count()).override_failure_message("'%s' is laid out" % topic["id"]).is_greater(0)
		assert_float(float(detail.get_line_count()) * MenuInput.line_height(detail)).override_failure_message("'%s' fits the box: %d lines" % [topic["id"], detail.get_line_count()]).is_less_equal(room)
		assert_int(detail.get_line_count()).override_failure_message("'%s' is a page, not more" % topic["id"]).is_less_equal(detail.get_visible_line_count())


func test_the_controls_name_the_keys_the_game_has() -> void:
	var page: HowToPlay = _open_page()
	assert_that(page.cursor.selected_id()).is_equal(&"controls")
	var words: String = page.shown_words()
	for key: String in ["WASD: walk", "Shift: sprint", "Left click: use what is in hand", "Space: blade",
			"Right click: talk, take, open, search", "Q: tool or item", "F: shield up", "R: drink", "Tab: food and pack",
			"B: build mode", "Wheel or 1-9: choose what is in hand", "Esc: the menu"]:
		assert_str(words).contains(key)


func test_the_pause_menu_has_eight_lines_and_how_to_play_opens_the_page() -> void:
	var village: AreaController = _load(VILLAGE)
	assert_bool(village.open_pause_menu()).is_true()
	var menu: PauseMenu = village.hud.pause_menu
	assert_array(Array(menu.shown_lines())).is_equal(["> Resume", "  Save", "  Quests", "  How to play", "  Friends", "  Item bar", "  Settings", "  Quit to title"])
	# A click on its line opens the page in the pause panel's place, and the game stays paused.
	var list: Label = menu.get_node(^"Panel/List")
	menu._unhandled_input(_click(list, 3))
	var page: HowToPlay = menu.how_to_play
	assert_bool(page.is_open()).is_true()
	assert_bool(menu.get_node(^"Panel").visible).override_failure_message("the pause panel steps aside").is_false()
	assert_bool(get_tree().paused).is_true()
	assert_bool(page.can_process()).override_failure_message("it works while paused").is_true()
	# Five topics show, the list scrolls past them, and the corner says where he is.
	assert_array(Array(page.shown_lines())).is_equal(["> Controls", "  Your first days", "  Water and thirst", "  Energy, food and sleep", "  Searching and digging"])
	assert_array(Array(page.all_lines())).has_size(TITLES.size() + 1)
	assert_str(page.all_lines()[-1]).is_equal("  Back")
	assert_str(page.corner_text()).is_equal("  1/11 v")
	assert_str(page.help_text()).is_equal("Click: read   Esc: back")
	# Its heading and frame are held with the other boxes' in polish_test.


func test_the_mouse_points_at_a_topic_the_wheel_steps_and_the_list_scrolls() -> void:
	var page: HowToPlay = _open_page()
	var list: Label = page.get_node(^"Panel/List")
	# Pointing at a topic reads it.
	page._unhandled_input(_move(list, 2))
	assert_that(page.cursor.selected_id()).is_equal(&"water")
	assert_str(page.shown_words()).contains("fills your flask with sweet water")
	# The wheel steps a topic a notch, past the fifth: the list scrolls.
	for notch: int in 3:
		page._unhandled_input(_click_at(NOWHERE, MOUSE_BUTTON_WHEEL_DOWN))
	assert_that(page.cursor.selected_id()).is_equal(&"building")
	assert_array(Array(page.shown_lines())).is_equal(["  Your first days", "  Water and thirst", "  Energy, food and sleep", "  Searching and digging", "> Building"])
	assert_str(page.corner_text()).is_equal("^ 6/11 v")
	assert_str(page.shown_words()).contains("Watch Fire")
	# Pointing after the scroll finds the line where it stands.
	page._unhandled_input(_move(list, 0))
	assert_that(page.cursor.selected_id()).is_equal(&"first_days")
	assert_str(page.shown_words()).contains("west of Hearthvale")
	# A click on a topic reads it and stays.
	page._unhandled_input(_click(list, 1))
	assert_that(page.cursor.selected_id()).is_equal(&"water")
	assert_bool(page.is_open()).is_true()
	# Up from the first wraps to Back, which shows no words; a click on it goes back.
	page.cursor.select(0)
	page.move_cursor(-1)
	assert_that(page.cursor.selected_id()).is_equal(HowToPlay.BACK)
	assert_str(page.shown_words()).is_empty()
	assert_str(page.corner_text()).is_equal("^ 11/11  ")
	page._unhandled_input(_click(list, 4))
	assert_bool(page.is_open()).is_false()
	var menu: PauseMenu = page.get_parent()
	assert_bool(menu.get_node(^"Panel").visible).override_failure_message("back on the pause menu").is_true()
	assert_bool(menu.is_open()).is_true()


func test_tab_or_esc_go_back_to_the_pause_menu_and_resuming_closes_the_page() -> void:
	for back: StringName in [&"pause", &"item_menu"]:
		var page: HowToPlay = _open_page()
		page._unhandled_input(_action(back))
		assert_bool(page.is_open()).override_failure_message("%s goes back" % back).is_false()
		var menu: PauseMenu = page.get_parent()
		assert_bool(menu.is_open()).override_failure_message("%s leaves the pause menu open" % back).is_true()
		menu.resume()
	var page: HowToPlay = _open_page()
	var menu: PauseMenu = page.get_parent()
	menu.resume()
	assert_bool(page.is_open()).is_false()
	assert_bool(get_tree().paused).is_false()
	# Opened again, it starts at the top.
	page = _open_page()
	assert_that(page.cursor.selected_id()).is_equal(&"controls")


func test_a_topic_with_a_key_the_game_lacks_or_no_words_is_named() -> void:
	var registry: Node = auto_free(DataRegistryScript.new())
	var errors: String = "\n".join(registry.load_all("res://tests/fixtures/bad_help"))
	assert_str(errors).contains("help 'no_key': {sword} names no key of the input map.")
	assert_str(errors).not_contains("{attack}").not_contains("{move}")
	assert_str(errors).contains("help 'half_place': 'order' must be a whole number.")
	assert_str(errors).contains("help 'no_words' is missing required field 'text'.")


## Opens the village's pause menu and its How to play page (on the first topic).
func _open_page() -> HowToPlay:
	var village: AreaController = _area as AreaController if _area is AreaController else _load(VILLAGE)
	village.open_pause_menu()
	village.hud.pause_menu.choose(PauseMenu.HELP)
	return village.hud.pause_menu.how_to_play


func _move(label: Label, line: int) -> InputEventMouseMotion:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.position = _point(label, line)
	event.global_position = event.position
	return event


func _click(label: Label, line: int) -> InputEventMouseButton:
	return _click_at(_point(label, line))


func _click_at(at: Vector2, button: MouseButton = MOUSE_BUTTON_LEFT) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button
	event.pressed = true
	event.position = at
	event.global_position = at
	return event


func _action(action: StringName) -> InputEventAction:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


## A point on the screen in the middle of line `line` of `label`, a little in from its left.
func _point(label: Label, line: int) -> Vector2:
	return label.get_global_transform_with_canvas() * Vector2(4.0, MenuInput.line_height(label) * (float(line) + 0.5))


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area
