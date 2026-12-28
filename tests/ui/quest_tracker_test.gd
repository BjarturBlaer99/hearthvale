extends GdUnitTestSuite
## Quest tracking (the UI plan's step 2, 2026-12-04): a box under the corner's shows one quest and
## its stage's objectives (T1), the player's choice or else the main quest (T2); the quest log
## chooses it with two clicks and marks it with a pennant, greys finished quests and draws boxes
## for objectives (T3, T4); the setting "Quest tracker" hides it (T5); and the save keeps the
## choice as "tracked", still version 6.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const MAIN: StringName = &"a_place_of_your_own"
const SHUTTLE: StringName = &"lost_shuttle"
const SLIMES: StringName = &"slime_bounty"
const EGGS: StringName = &"eggs_for_tilda"
const TEST_SLOT: int = 974
const TEST_SETTINGS: String = "user://test_tracker_settings.cfg"
const OLD_SAVE: String = "res://tests/fixtures/saves/v6_buildings_before_animals.json"
const FRAME: float = 1.0 / 60.0

var _area: Node
var _sounds: Array[StringName] = []


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	SaveSystem.current_slot = TEST_SLOT
	Settings.path = TEST_SETTINGS
	Settings.load_settings()
	Quests.refresh()
	_sounds.clear()
	EventBus.sound.connect(_on_sound)


func after_test() -> void:
	EventBus.sound.disconnect(_on_sound)
	if is_instance_valid(_area):
		_area.free()
	_area = null
	get_tree().paused = false
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	if FileAccess.file_exists(TEST_SETTINGS):
		DirAccess.remove_absolute(TEST_SETTINGS)
	Settings.path = Settings.PATH
	Settings.load_settings()
	GameState.clear()


func _on_sound(id: StringName) -> void:
	_sounds.append(id)


# --- T1, T2: the box on the screen -------------------------------------------

func test_a_new_game_shows_the_main_quest_under_the_corner_box() -> void:
	var village: AreaController = await _load(VILLAGE)
	var hud: AreaHud = village.hud
	assert_bool(hud.tracker_shown()).is_true()
	assert_str(hud.tracker.shown_title()).is_equal("One Hearth More")
	assert_array(Array(hud.tracker.shown_objectives())).is_equal(["Take the flask in your farmhouse, west", "Take the hoe and the watering can", "Take the seeds"])
	assert_array(hud.tracker.shown_ticks()).is_equal([false, false, false])
	var corner: Rect2 = hud.get_node(^"Panel").get_global_rect()
	var box: Rect2 = hud.tracker.get_global_rect()
	assert_float(box.position.x).override_failure_message("in line with the corner box").is_equal(corner.position.x)
	assert_float(box.position.y).override_failure_message("just under it").is_equal(corner.end.y + AreaHud.TRACKER_GAP)
	assert_float(box.size.x).is_less_equal(AreaHud.BOX_MAX + 2.0 * QuestTracker.PAD)
	var high: float = float((hud.tracker.get_child(0) as Label).get_line_height())
	assert_float(box.size.y).override_failure_message("four lines").is_equal(2.0 * QuestTracker.PAD + 4.0 * high + 3.0 * QuestTracker.LINE_GAP)
	# The step that says which way to go is said whole: nothing is cut to "...".
	assert_str(hud.tracker.shown_objectives()[0]).contains("west")
	_assert_whole(box)


func test_an_objective_done_is_ticked_at_the_next_look() -> void:
	var village: AreaController = await _load(VILLAGE)
	GameState.set_flag(&"took_flask", true)
	village._process(FRAME)
	assert_array(village.hud.tracker.shown_ticks()).is_equal([true, false, false])
	# The hoe alone is half of the second thing to do: both tools tick it.
	GameState.set_flag(&"took_hoe", true)
	village._process(FRAME)
	assert_array(village.hud.tracker.shown_ticks()).is_equal([true, false, false])
	GameState.set_flag(&"took_watering_can", true)
	village._process(FRAME)
	assert_array(village.hud.tracker.shown_ticks()).is_equal([true, true, false])
	assert_str(village.hud.tracker.shown_title()).is_equal("One Hearth More")


func test_it_is_worked_out_on_a_change_and_not_every_frame() -> void:
	var village: AreaController = await _load(VILLAGE)
	village._process(FRAME)
	assert_bool(village._tracker_due).override_failure_message("nothing changed: nothing to work out").is_false()
	EventBus.quest_updated.emit(MAIN)
	assert_bool(village._tracker_due).is_true()
	village._process(FRAME)
	assert_bool(village._tracker_due).is_false()
	GameState.track_quest(MAIN)
	EventBus.quest_tracked.emit(MAIN)
	assert_bool(village._tracker_due).override_failure_message("a choice in the quest log").is_true()


func test_a_stage_with_nothing_to_do_shows_the_title_alone() -> void:
	var village: AreaController = await _load(VILLAGE)
	var hud: AreaHud = village.hud
	hud.show_tracker({"id": SHUTTLE, "title": "The Lost Shuttle", "status": QuestState.ACTIVE, "objectives": []})
	assert_str(hud.tracker.shown_title()).is_equal("The Lost Shuttle")
	assert_array(Array(hud.tracker.shown_objectives())).is_empty()
	var high: float = float((hud.tracker.get_child(0) as Label).get_line_height())
	assert_float(hud.tracker.size.y).is_equal(2.0 * QuestTracker.PAD + high)
	hud.show_tracker({})
	assert_bool(hud.tracker_shown()).override_failure_message("no quest: no box").is_false()


func test_a_long_line_ends_in_an_ellipsis_and_the_box_keeps_its_width() -> void:
	var village: AreaController = await _load(VILLAGE)
	var tracker: QuestTracker = village.hud.tracker
	tracker.show_quest({"id": SLIMES, "title": "Slimes in the South Field", "status": QuestState.ACTIVE, "objectives": [
		{"text": "Beat all three slimes in the South Field and then every other slime there is", "done": false},
	]})
	assert_float(tracker.size.x).is_equal(AreaHud.BOX_MAX + 2.0 * QuestTracker.PAD)
	var line: Label = tracker.get_child(1)
	assert_int(line.text_overrun_behavior).is_equal(TextServer.OVERRUN_TRIM_ELLIPSIS)
	assert_float(line.position.x + line.size.x).override_failure_message("the words end inside the box").is_less_equal(tracker.size.x - QuestTracker.PAD)
	assert_float(tracker.pennant_at().x).override_failure_message("the pennant stays inside too").is_less_equal(tracker.size.x - QuestTracker.PAD - 5.0)


func test_with_more_objectives_than_lines_those_done_give_way() -> void:
	var village: AreaController = await _load(VILLAGE)
	var tracker: QuestTracker = village.hud.tracker
	tracker.show_quest({"id": SLIMES, "title": "Four", "status": QuestState.ACTIVE, "objectives": [
		{"text": "One", "done": true}, {"text": "Two", "done": false}, {"text": "Three", "done": false}, {"text": "Four", "done": false},
	]})
	assert_array(Array(tracker.shown_objectives())).is_equal(["Two", "Three", "Four"])


func test_it_grows_faint_while_the_hero_stands_under_it() -> void:
	var village: AreaController = await _load(VILLAGE)
	var tracker: QuestTracker = village.hud.tracker
	tracker.fade_for(tracker.get_rect(), 1.0)
	assert_float(tracker.modulate.a).is_equal(ItemBar.FADED)
	tracker.fade_for(Rect2(600, 300, 8, 8), 1.0)
	assert_float(tracker.modulate.a).is_equal(1.0)


func test_the_players_choice_shows_and_a_finished_one_gives_way() -> void:
	Quests.runner.start(SHUTTLE)
	var village: AreaController = await _load(VILLAGE)
	assert_that(village.hud.tracker.shown_id()).override_failure_message("no choice: the main quest").is_equal(MAIN)
	assert_bool(GameState.track_quest(SHUTTLE)).is_true()
	village._process(FRAME)
	assert_that(village.hud.tracker.shown_id()).is_equal(SHUTTLE)
	assert_array(Array(village.hud.tracker.shown_objectives())).is_equal(["Find the weaver's shuttle"])
	GameState.add_item(&"weavers_shuttle")
	GameState.set_flag(&"returned_shuttle", true)
	assert_that(Quests.runner.status(SHUTTLE)).is_equal(QuestState.COMPLETE)
	village._process(FRAME)
	assert_that(village.hud.tracker.shown_id()).override_failure_message("finished: back to the main quest").is_equal(MAIN)
	assert_bool(GameState.track_quest(SHUTTLE)).override_failure_message("a finished quest can't be chosen").is_false()
	assert_bool(GameState.track_quest(&"no_such_quest")).is_false()
	assert_bool(GameState.track_quest(SLIMES)).override_failure_message("nor one not started").is_false()


# --- T5: the setting -------------------------------------------------------

func test_the_setting_hides_it_and_brings_it_back() -> void:
	var village: AreaController = await _load(VILLAGE)
	Settings.change(SettingsData.SHOW_TRACKER)
	assert_bool(village.hud.tracker_shown()).override_failure_message("hidden at once").is_false()
	var config: ConfigFile = ConfigFile.new()
	assert_int(config.load(TEST_SETTINGS)).is_equal(OK)
	assert_bool(config.get_value("hud", "show_tracker")).is_false()
	village._process(FRAME)
	assert_bool(village.hud.tracker_shown()).override_failure_message("and stays hidden").is_false()
	Settings.change(SettingsData.SHOW_TRACKER)
	assert_bool(village.hud.tracker_shown()).is_true()


# --- T3, T4: the quest log -------------------------------------------------

func test_the_quest_log_tracks_with_two_clicks() -> void:
	Quests.runner.start(SHUTTLE)
	var village: AreaController = await _load(VILLAGE)
	var quest_log: QuestLog = _open_log(village)
	var list: Label = quest_log.get_node(^"Panel/List")
	assert_array(Array(quest_log.shown_lines())).is_equal(["> One Hearth More", "  The Lost Shuttle", "  Back"])
	assert_that(quest_log.pennant_quest()).override_failure_message("the main quest is on the screen").is_equal(MAIN)
	_sounds.clear()
	quest_log._unhandled_input(_click(list, 1))
	assert_that(quest_log.cursor.selected_id()).is_equal(SHUTTLE)
	assert_str(quest_log.shown_detail()).contains("Wenna the weaver lost her shuttle").contains("\nFind the weaver's shuttle")
	assert_that(GameState.tracked_quest).override_failure_message("the first click only reads it").is_equal(&"")
	assert_bool(_sounds.has(&"menu_select")).is_false()
	quest_log._unhandled_input(_click(list, 1))
	assert_that(GameState.tracked_quest).override_failure_message("the second shows it on the screen").is_equal(SHUTTLE)
	assert_bool(_sounds.has(&"menu_select")).is_true()
	assert_that(quest_log.pennant_quest()).is_equal(SHUTTLE)
	assert_bool(quest_log.is_open()).override_failure_message("the log stays open").is_true()
	quest_log.close()
	village.hud.pause_menu.resume()
	village._process(FRAME)
	assert_that(village.hud.tracker.shown_id()).is_equal(SHUTTLE)


func test_pointing_then_a_click_only_reads() -> void:
	Quests.runner.start(SHUTTLE)
	var village: AreaController = await _load(VILLAGE)
	var quest_log: QuestLog = _open_log(village)
	var list: Label = quest_log.get_node(^"Panel/List")
	var move: InputEventMouseMotion = InputEventMouseMotion.new()
	move.position = _point(list, 1)
	move.global_position = move.position
	quest_log._unhandled_input(move)
	assert_that(quest_log.cursor.selected_id()).override_failure_message("pointing highlights it").is_equal(SHUTTLE)
	quest_log._unhandled_input(_click(list, 1))
	assert_that(GameState.tracked_quest).override_failure_message("a click on the line pointed at reads it first").is_equal(&"")
	quest_log._unhandled_input(_click(list, 1))
	assert_that(GameState.tracked_quest).is_equal(SHUTTLE)


func test_enter_tracks_the_quest_highlighted_but_never_a_finished_one() -> void:
	Quests.runner.start(SHUTTLE)
	Quests.runner.start(EGGS)
	GameState.set_flag(&"eggs_delivered", true)
	GameState.set_flag(&"told_oda_eggs", true)
	assert_that(Quests.runner.status(EGGS)).is_equal(QuestState.COMPLETE)
	var village: AreaController = await _load(VILLAGE)
	var quest_log: QuestLog = _open_log(village)
	assert_array(Array(quest_log.shown_lines())).is_equal(["> One Hearth More", "  The Lost Shuttle", "  Eggs for the Waystation", "  Back"])
	assert_array(quest_log.greyed_lines()).override_failure_message("the finished quest is greyed").is_equal([false, false, true, false])
	var done: Label = quest_log.get_node(^"Panel/Done")
	assert_str(done.text).is_equal("\n\n  Eggs for the Waystation\n")
	quest_log.move_cursor(1)
	quest_log.confirm()
	assert_that(GameState.tracked_quest).is_equal(SHUTTLE)
	quest_log.move_cursor(1)
	_sounds.clear()
	quest_log.confirm()
	assert_that(GameState.tracked_quest).override_failure_message("a finished quest can't be chosen").is_equal(SHUTTLE)
	assert_bool(_sounds.has(&"menu_select")).is_false()
	assert_bool(quest_log.track_selected()).is_false()
	quest_log.move_cursor(1)
	quest_log.confirm()
	assert_bool(quest_log.is_open()).override_failure_message("Enter on Back goes back").is_false()


func test_the_log_draws_boxes_and_a_pennant_in_whole_pixels() -> void:
	var rim: Array[Rect2] = QuestMarks.rim(Vector2(10, 20))
	assert_int(rim.size()).is_equal(4)
	var covered: Rect2 = rim[0]
	for part: Rect2 in rim:
		covered = covered.merge(part)
		_assert_whole(part)
	assert_that(covered).is_equal(Rect2(10, 20, QuestMarks.BOX, QuestMarks.BOX))
	for part: Rect2 in QuestMarks.tick(Vector2(10, 20)):
		assert_bool(Rect2(11, 21, QuestMarks.BOX - 2, QuestMarks.BOX - 2).encloses(part)).override_failure_message("the tick lies inside the rim").is_true()
	var flag: Array[Rect2] = QuestMarks.pennant(Vector2(50, 4))
	assert_that(flag[0]).override_failure_message("the pole").is_equal(Rect2(50, 4, 1, QuestMarks.POLE))
	var widest: float = 0.0
	for part: Rect2 in flag:
		widest = maxf(widest, part.end.x - 50.0)
	assert_float(widest + QuestMarks.PENNANT_GAP).override_failure_message("a title leaves room for it").is_equal(QuestMarks.PENNANT_ROOM)


# --- The save --------------------------------------------------------------

func test_the_choice_is_saved_as_tracked() -> void:
	Quests.runner.start(SHUTTLE)
	assert_str(str(GameState.to_dict()["tracked"])).is_equal("")
	assert_bool(GameState.track_quest(SHUTTLE)).is_true()
	var saved: Dictionary = GameState.to_dict()
	assert_str(str(saved["tracked"])).is_equal("lost_shuttle")
	assert_int(int(saved["version"])).override_failure_message("version 7 since the wasteland pivot (N4)").is_equal(7)
	var through_json: Dictionary = JSON.parse_string(JSON.stringify(saved))
	GameState.clear()
	assert_that(GameState.tracked_quest).is_equal(&"")
	GameState.from_dict(through_json)
	assert_that(GameState.tracked_quest).is_equal(SHUTTLE)
	assert_that(Quests.tracked_id()).is_equal(SHUTTLE)


func test_an_unknown_id_reads_as_no_choice() -> void:
	var saved: Dictionary = GameState.to_dict()
	saved["tracked"] = "a_quest_the_game_never_had"
	GameState.from_dict(saved)
	assert_that(GameState.tracked_quest).is_equal(&"")
	saved["tracked"] = 42
	GameState.from_dict(saved)
	assert_that(GameState.tracked_quest).override_failure_message("not even a word").is_equal(&"")


func test_a_version_6_save_from_before_loads_with_the_main_quest_on_the_screen() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVE))
	assert_int(int(old["version"])).is_equal(6)
	assert_bool(old.has("tracked")).override_failure_message("written before the tracker").is_false()
	GameState.from_dict(old)
	assert_that(GameState.tracked_quest).is_equal(&"")
	assert_that(Quests.tracked_id()).is_equal(MAIN)
	assert_str(str(Quests.tracked_entry()["title"])).is_equal("One Hearth More")


# --- Helpers ---------------------------------------------------------------

func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	await await_idle_frame()
	return _area


func _open_log(village: AreaController) -> QuestLog:
	village.open_pause_menu()
	village.hud.pause_menu.choose(PauseMenu.QUESTS)
	var quest_log: QuestLog = village.hud.pause_menu.quest_log
	assert_bool(quest_log.is_open()).is_true()
	return quest_log


func _click(label: Label, line: int) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = _point(label, line)
	event.global_position = event.position
	return event


func _point(label: Label, line: int) -> Vector2:
	return label.get_global_transform_with_canvas() * Vector2(4.0, MenuInput.line_height(label) * (float(line) + 0.5))


func _assert_whole(rect: Rect2) -> void:
	for value: float in [rect.position.x, rect.position.y, rect.size.x, rect.size.y]:
		assert_float(value).override_failure_message("whole pixels: %s" % rect).is_equal(roundf(value))
