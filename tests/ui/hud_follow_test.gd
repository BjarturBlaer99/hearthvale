extends GdUnitTestSuite
## The HUD followed, not worked out again every frame (the polish plan, step A4): the area's
## frame looks at the minute, the pack, the hand and what the hero faces, and the clock, the
## corner's lines, the item bar and the prompt follow a change within that frame.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const TEST_SLOT: int = 968
const FRAME: float = 1.0 / 60.0
## Open grass in Hearthvale, away from the plot and from water.
const GRASS: Vector2i = Vector2i(23, 20)

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	SaveSystem.current_slot = TEST_SLOT
	Quests.refresh()


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	GameState.clear()


func test_the_clock_follows_the_minute_within_a_frame() -> void:
	var village: AreaController = _village()
	village._process(FRAME)
	assert_str(village.hud.shown_lines()[0]).is_equal(GameState.time_text())
	GameState.set_time(float(GameState.day_clock().in_day("15:40")))
	village._process(FRAME)
	assert_str(village.hud.shown_lines()[0]).is_equal("Day 1  15:40")
	assert_float(village.hud.dial.minute()).is_equal(floorf(GameState.minute / ClockDial.STEP) * ClockDial.STEP)
	# A new day with the same hour is a change too.
	GameState.day = 2
	village._process(FRAME)
	assert_str(village.hud.shown_lines()[0]).starts_with("Day 2")


func test_the_corner_and_the_bar_follow_the_pack_and_the_hand_within_a_frame() -> void:
	var village: AreaController = _village()
	var bar: ItemBar = village.hud.item_bar
	village._process(FRAME)
	assert_bool(bar.shown_ids().has(&"bow")).is_false()
	GameState.add_item(&"bow", 1)
	GameState.add_item(&"arrow", 5)
	village._process(FRAME)
	assert_bool(bar.shown_ids().has(&"bow")).override_failure_message("a thing picked up is on the bar").is_true()
	assert_str("\n".join(village.hud.shown_lines())).contains("Bow")
	# Put in hand: lit at once.
	GameState.equip(&"bow")
	village._process(FRAME)
	assert_that(bar.shown_ids()[bar.lit_slot()]).is_equal(&"bow")
	# A count that changes in its stack is a change.
	GameState.add_item(&"arrow", -2)
	village._process(FRAME)
	assert_str(bar.shown_counts()[bar.shown_ids().find(&"bow")]).is_equal("3")


func test_the_prompt_follows_what_he_faces_within_a_frame() -> void:
	var village: AreaController = _village()
	Steps.stand_before(village, "WelcomeSign")
	village._process(FRAME)
	assert_str(village.hud.prompt_text()).is_not_empty()
	village.player.face(Vector2.DOWN)
	village._process(FRAME)
	assert_str(village.hud.prompt_text()).is_empty()


func test_the_bar_hides_while_he_talks_and_comes_back_within_a_frame() -> void:
	var village: AreaController = _village()
	var sign: Talkable = Steps.stand_before(village, "WelcomeSign")
	village._process(FRAME)
	assert_bool(village.hud.item_bar.visible).is_true()
	assert_bool(village.talk_to(sign)).is_true()
	village._process(FRAME)
	assert_bool(village.hud.item_bar.visible).is_false()
	assert_str(village.hud.prompt_text()).is_empty()


func _village() -> AreaController:
	GameState.update_player(&"village", GRASS)
	_area = Steps.load_area(VILLAGE, _area)
	var village: AreaController = _area as AreaController
	village.player.motor.place(GRASS)
	return village
