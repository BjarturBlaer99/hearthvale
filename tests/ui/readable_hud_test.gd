extends GdUnitTestSuite
## Easier to read (the UI plan's step 1, 2026-12-04): a dark band behind the words that lie over
## the world (U1), the controls hint in two true lines in a box that fits them (U2), the name of
## what is in hand beside the item bar when the hand changes (U3), and the workbench's needs he is
## short of in red (U4).

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const HOME: String = "res://world/areas/home/home.tscn"
const HOMESTEAD: String = "res://world/areas/homestead/homestead.tscn"
const TEST_SLOT: int = 973
const FRAME: float = 1.0 / 60.0
const GRASS: Vector2i = Vector2i(23, 20)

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


# --- U1: bands behind words ------------------------------------------------

func test_the_news_lies_on_a_band_that_fits_it_and_grows_with_it() -> void:
	var village: AreaController = await _load(VILLAGE)
	var hud: AreaHud = village.hud
	var notice: Label = hud.get_node(^"Notice")
	assert_bool(hud.band_rect(&"notice").has_area()).override_failure_message("no news, no band").is_false()
	hud.show_notice("New quest: A Place of Your Own")
	var one: Rect2 = hud.band_rect(&"notice")
	assert_bool(one.has_area()).is_true()
	_assert_whole(one)
	assert_float(one.size.x).override_failure_message("as wide as the words and 5 px each side").is_equal(WordBand.words_width(notice, "New quest: A Place of Your Own") + 2 * TextBand.PAD)
	assert_float(absf(one.get_center().x - village.get_viewport_rect().size.x / 2.0)).override_failure_message("in the middle, under the words").is_less_equal(1.0)
	hud.show_notice("Farming rose to level 2.")
	var two: Rect2 = hud.band_rect(&"notice")
	assert_float(two.position.y).is_equal(one.position.y)
	assert_float(two.size.y - one.size.y).override_failure_message("a line taller with the news joined").is_equal(float(notice.get_line_height()))
	assert_float(two.size.x).override_failure_message("as wide as the longer line").is_equal(one.size.x)
	# It fades with its words: it is theirs, drawn behind them, with no fade of its own.
	var band: WordBand = notice.get_node(^"Band")
	assert_bool(band.show_behind_parent).is_true()
	assert_float(band.modulate.a).is_equal(1.0)
	assert_float(band.color.a).is_equal_approx(0.6, 0.01)
	hud._process(AreaHud.NOTICE_TIME + 0.1)
	assert_float(notice.modulate.a).override_failure_message("the news has faded, and its band with it").is_equal(0.0)


func test_the_prompt_and_the_message_lie_on_bands_clear_of_the_bar() -> void:
	GameState.add_item(&"wooden_sword", 1)
	var village: AreaController = await _load(VILLAGE)
	var hud: AreaHud = village.hud
	hud.set_prompt(MenuInput.prompt("Pick the Turnip"))
	var prompt: Rect2 = hud.band_rect(&"prompt")
	assert_bool(prompt.has_area()).is_true()
	_assert_whole(prompt)
	assert_float(prompt.size.x).is_equal(WordBand.words_width(hud.get_node(^"Prompt"), hud.prompt_text()) + 2 * TextBand.PAD)
	hud.show_message("You can't drop that.")
	var message: Rect2 = hud.band_rect(&"message")
	assert_bool(message.has_area()).is_true()
	assert_float(message.end.y).override_failure_message("the message's band ends above the prompt's").is_less_equal(prompt.position.y)
	assert_float(prompt.end.y).override_failure_message("the prompt's band ends above the bar").is_less_equal(hud.item_bar.position.y)
	hud.set_prompt("")
	assert_bool(hud.band_rect(&"prompt").has_area()).override_failure_message("no prompt, no band").is_false()


func test_build_modes_words_lie_on_a_band() -> void:
	var farm: AreaController = await _load(HOMESTEAD)
	farm.player.motor.place(Vector2i(30, 13))
	farm.player.sync_from_motor()
	await await_idle_frame()
	assert_bool(farm.open_build()).is_true()
	farm.build.point_at(Vector2i(33, 12))
	await await_idle_frame()
	assert_str(farm.hud.build_words()).is_not_empty()
	var band: Rect2 = farm.hud.band_rect(&"build")
	assert_bool(band.has_area()).is_true()
	_assert_whole(band)
	farm.build.close()
	assert_bool(farm.hud.band_rect(&"build").has_area()).override_failure_message("gone with build mode").is_false()


# --- U2: the controls hint ---------------------------------------------------

func test_the_controls_hint_is_two_true_lines_in_a_box_that_fits_them() -> void:
	var village: AreaController = await _load(VILLAGE)
	var hud: AreaHud = village.hud
	var lines: PackedStringArray = hud.hint_text().split("\n")
	assert_array(Array(lines)).is_equal(["WASD: move   Shift: sprint   Tab: food and pack   R: drink", "Left click: use   Right click: talk / take   Esc: menu"])
	var hint: Label = hud.get_node(^"Hint")
	var box: Rect2 = hud.hint_rect()
	var screen: Vector2 = village.get_viewport_rect().size
	assert_float(box.end.x).override_failure_message("it hangs from the right edge as it did").is_equal(screen.x - 6.0)
	assert_float(box.position.y).is_equal(6.0)
	var widest: float = maxf(WordBand.words_width(hint, lines[0]), WordBand.words_width(hint, lines[1]))
	assert_float(box.size.x).override_failure_message("as wide as its longer line").is_equal(widest + 2.0 * AreaHud.HINT_PAD)
	assert_float(box.size.y).is_equal(2.0 * hint.get_line_height() + 2.0 * AreaHud.HINT_PAD_Y)
	assert_float(hint.get_global_rect().end.x).override_failure_message("the words end inside it").is_equal(box.end.x - AreaHud.HINT_PAD)


func test_build_modes_hint_keeps_its_three_lines_in_a_box_fitted_the_same_way() -> void:
	var farm: AreaController = await _load(HOMESTEAD)
	farm.player.motor.place(Vector2i(30, 13))
	farm.player.sync_from_motor()
	await await_idle_frame()
	var play: Rect2 = farm.hud.hint_rect()
	assert_bool(farm.open_build()).is_true()
	assert_str(farm.hud.hint_text()).is_equal(AreaHud.BUILD_HINT)
	var hint: Label = farm.hud.get_node(^"Hint")
	var building: Rect2 = farm.hud.hint_rect()
	assert_float(building.size.y).is_equal(3.0 * hint.get_line_height() + 2.0 * AreaHud.HINT_PAD_Y)
	assert_float(building.end.x).is_equal(play.end.x)
	var widest: float = 0.0
	for line: String in AreaHud.BUILD_HINT.split("\n"):
		widest = maxf(widest, WordBand.words_width(hint, line))
	assert_float(building.size.x).is_equal(widest + 2.0 * AreaHud.HINT_PAD)
	farm.build.close()
	assert_str(farm.hud.hint_text()).is_equal(AreaHud.PLAY_HINT)
	assert_that(farm.hud.hint_rect()).override_failure_message("back to its two lines").is_equal(play)


func test_the_setting_hides_the_hint_and_its_box() -> void:
	var village: AreaController = await _load(VILLAGE)
	var shown: bool = Settings.data.show_controls
	Settings.data.show_controls = false
	EventBus.settings_changed.emit()
	assert_bool(village.hud.hint_shown()).is_false()
	assert_bool((village.hud.get_node(^"HintPanel") as Control).visible).is_false()
	Settings.data.show_controls = shown
	EventBus.settings_changed.emit()
	assert_bool((village.hud.get_node(^"HintPanel") as Control).visible).is_true()


# --- U3: the name of what is in hand -------------------------------------------

func test_the_name_of_what_is_in_hand_shows_by_the_bar_when_the_hand_changes() -> void:
	for item: Array in [[&"wooden_sword", 1], [&"turnip_seeds", 5], [&"carrot_seeds", 3]]:
		GameState.add_item(item[0], item[1])
	var village: AreaController = await _load(VILLAGE)
	var hud: AreaHud = village.hud
	village._process(FRAME)
	assert_str(hud.hand_name_text()).override_failure_message("what he arrives holding is no change").is_equal("")
	var carrots: int = HandBar.index_of(GameState.hand_entries(), &"carrot_seeds")
	assert_bool(village.choose_slot(carrots - hud.item_bar.top)).is_true()
	assert_str(hud.hand_name_text()).is_equal("Carrot Seeds x3")
	var bar: ItemBar = hud.item_bar
	var band: Rect2 = hud.band_rect(&"hand")
	assert_bool(band.has_area()).is_true()
	_assert_whole(band)
	assert_float(band.position.x).override_failure_message("right of the bar").is_equal(bar.position.x + bar.size.x + AreaHud.HAND_NAME_GAP)
	assert_bool(band.position.y >= bar.position.y - 1.0 and band.end.y <= bar.position.y + bar.size.y + 1.0).override_failure_message("beside the slots, %s by %s" % [band, bar.get_rect()]).is_true()
	# Its count follows while it shows.
	GameState.add_item(&"carrot_seeds", -1)
	village._process(FRAME)
	assert_str(hud.hand_name_text()).is_equal("Carrot Seeds x2")
	# Two seconds, then it fades.
	hud._process(AreaHud.HAND_NAME_TIME)
	assert_str(hud.hand_name_text()).is_equal("Carrot Seeds x2")
	assert_float((hud.get_node(^"HandName") as Label).modulate.a).is_equal_approx(1.0, 0.05)
	hud._process(AreaHud.HAND_NAME_FADE / 2.0)
	assert_float((hud.get_node(^"HandName") as Label).modulate.a).override_failure_message("fading").is_equal_approx(0.5, 0.05)
	hud._process(AreaHud.HAND_NAME_FADE)
	assert_str(hud.hand_name_text()).is_equal("")
	assert_bool((hud.get_node(^"HandName") as Label).visible).is_false()
	GameState.add_item(&"carrot_seeds", -1)
	village._process(FRAME)
	assert_str(hud.hand_name_text()).override_failure_message("a count changing is no change of hand").is_equal("")
	# The wheel.
	assert_bool(village.step_hand(-1)).is_true()
	assert_str(hud.hand_name_text()).is_equal("Turnip Seeds x5")


func test_the_last_seed_used_puts_the_sword_in_hand_and_says_so() -> void:
	for item: Array in [[&"wooden_sword", 1], [&"carrot_seeds", 1]]:
		GameState.add_item(item[0], item[1])
	GameState.equip(&"carrot_seeds")
	var village: AreaController = await _load(VILLAGE)
	village._process(FRAME)
	GameState.add_item(&"carrot_seeds", -1)
	village._process(FRAME)
	assert_str(village.hud.hand_name_text()).is_equal("Wooden Sword")


func test_an_empty_hand_shows_no_name() -> void:
	GameState.add_item(&"carrot_seeds", 1)
	var village: AreaController = await _load(VILLAGE)
	village._process(FRAME)
	GameState.add_item(&"carrot_seeds", -1)
	village._process(FRAME)
	assert_that(GameState.hand_index()).is_equal(HandBar.NONE)
	assert_str(village.hud.hand_name_text()).is_equal("")
	assert_bool((village.hud.get_node(^"HandName") as Label).visible).is_false()
	village.hud.show_hand_name("")
	assert_str(village.hud.hand_name_text()).is_equal("")


func test_the_bow_and_the_can_name_what_they_use_up() -> void:
	for item: Array in [[&"wooden_sword", 1], [&"bow", 1], [&"arrow", 12], [&"watering_can", 1], [&"water", 7]]:
		GameState.add_item(item[0], item[1])
	# The sword in hand (the bow, the first thing for the item button, went on it).
	GameState.equip(&"")
	var village: AreaController = await _load(VILLAGE)
	village._process(FRAME)
	var entries: Array[Dictionary] = GameState.hand_entries()
	assert_bool(village.choose_slot(HandBar.index_of(entries, &"bow") - village.hud.item_bar.top)).is_true()
	assert_str(village.hud.hand_name_text()).is_equal("Bow (Arrows x12)")
	assert_bool(village.choose_slot(HandBar.index_of(entries, &"watering_can") - village.hud.item_bar.top)).is_true()
	assert_str(village.hud.hand_name_text()).is_equal("Watering Can (Water x7)")


# --- U4: the workbench's shortfall in red ---------------------------------------

func test_the_workbench_shows_what_he_is_short_of_in_red() -> void:
	GameState.add_item(&"copper_ore", 5)
	GameState.add_item(&"stone", 12)
	GameState.add_item(&"coal", 1)
	var home: AreaController = await _load(HOME)
	assert_bool(home.open_craft()).is_true()
	var menu: CraftMenu = home.hud.craft_menu
	assert_array(Array(menu.need_lines())).override_failure_message("need_lines() is as it was").is_equal(["Stone 12 of 20", "Copper Ore 5 of 5"])
	assert_array(Array(menu.short_lines())).is_equal(["Stone 12 of 20"])
	assert_str(menu.needs_text()).is_equal("Needs:\nStone 12 of 20\nCopper Ore 5 of 5")
	var plain: Label = menu.get_node(^"Panel/Needs")
	var red: Label = menu.get_node(^"Panel/NeedsShort")
	assert_str(plain.text).override_failure_message("a line he is short of is blank on the plain label").is_equal("Needs:\n\nCopper Ore 5 of 5")
	assert_str(red.text).is_equal("\nStone 12 of 20\n")
	assert_that(red.get_theme_color(&"font_color")).is_equal(AreaHud.BUILD_REFUSED)
	assert_that(red.position).override_failure_message("drawn in the same place").is_equal(plain.position)
	# The bombs: he has all of it.
	menu.move_cursor(1)
	assert_array(Array(menu.short_lines())).is_empty()
	assert_str(menu.needs_text()).is_equal("Needs:\nCoal 1 of 1\nStone 3 of 3")


func _assert_whole(rect: Rect2) -> void:
	for value: float in [rect.position.x, rect.position.y, rect.size.x, rect.size.y]:
		assert_float(value).override_failure_message("%s is whole pixels" % rect).is_equal(floorf(value))


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	await await_idle_frame()
	return _area
