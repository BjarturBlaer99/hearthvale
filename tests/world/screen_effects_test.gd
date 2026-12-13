extends GdUnitTestSuite
## The look over the screen in an area (the shaders plan, step 1): a layer of its own between the
## world and the HUD (which, with build mode's ghost, is above it), never taking a click, laid on
## or off by Settings' "Screen effects" at once, and left off in a dark area (the crypt), so the
## screen there is exactly as the rules draw it. Uses its own settings file.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const HOME: String = "res://world/areas/home/home.tscn"
const CRYPT: String = "res://world/areas/crypt/crypt.tscn"
const TEST_SETTINGS: String = "user://test_screen_effects_settings.cfg"

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	Settings.path = TEST_SETTINGS
	Settings.load_settings()
	Quests.refresh()


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	if FileAccess.file_exists(TEST_SETTINGS):
		DirAccess.remove_absolute(TEST_SETTINGS)
	Settings.path = Settings.PATH
	Settings.load_settings()
	GameState.clear()


func test_the_look_lies_between_the_world_and_the_hud() -> void:
	var area: AreaController = Steps.load_area(VILLAGE)
	_area = area
	var look: ScreenEffects = area.screen_effects
	assert_object(look).is_not_null()
	var layer: CanvasLayer = look.get_parent() as CanvasLayer
	assert_int(layer.layer).is_equal(ScreenEffects.LAYER)
	assert_bool(layer.layer > 0).override_failure_message("over the world's canvas, its tint and its lights").is_true()
	assert_bool(area.hud.layer > layer.layer).override_failure_message("the HUD and menus are never under the look").is_true()
	assert_bool(BuildMode.GHOST_LAYER > layer.layer).override_failure_message("nor is build mode's ghost").is_true()
	assert_bool(look.visible).is_true()
	assert_int(look.mouse_filter).override_failure_message("it never takes a click").is_equal(Control.MOUSE_FILTER_IGNORE)
	assert_vector(look.size).is_equal(Vector2(640, 360))
	assert_float(look.corner()).is_equal(GameState.screen_look().vignette_corner)


func test_it_is_in_a_house_too() -> void:
	var area: AreaController = Steps.load_area(HOME)
	_area = area
	assert_bool(area.screen_effects.visible).is_true()
	assert_float(area.screen_effects.corner()).is_greater(0.0)


func test_the_setting_lays_it_on_and_off_at_once() -> void:
	var area: AreaController = Steps.load_area(VILLAGE)
	_area = area
	Settings.change(SettingsData.SCREEN_EFFECTS)
	assert_bool(Settings.data.screen_effects).is_false()
	assert_bool(area.screen_effects.visible).override_failure_message("off: the screen as it was").is_false()
	Settings.change(SettingsData.SCREEN_EFFECTS)
	assert_bool(area.screen_effects.visible).is_true()


func test_an_area_loaded_with_it_off_has_it_off() -> void:
	Settings.change(SettingsData.SCREEN_EFFECTS)
	var area: AreaController = Steps.load_area(VILLAGE)
	_area = area
	assert_bool(area.screen_effects.visible).is_false()


func test_the_crypt_is_left_as_the_rules_draw_it() -> void:
	var area: AreaController = Steps.load_area(CRYPT)
	_area = area
	assert_bool(area.dark).is_true()
	assert_float(area.screen_effects.corner()).override_failure_message("no vignette in the dark").is_equal(0.0)
	assert_bool(area.screen_effects.visible).override_failure_message("nothing laid over the dark").is_false()
	Settings.change(SettingsData.SCREEN_EFFECTS)
	Settings.change(SettingsData.SCREEN_EFFECTS)
	assert_bool(area.screen_effects.visible).override_failure_message("turned on again, still nothing in the dark").is_false()


# --- Step 2: the grade --------------------------------------------------------

func test_outdoors_the_grade_follows_the_hour() -> void:
	var area: AreaController = Steps.load_area(VILLAGE)
	_area = area
	var look: ScreenLook = GameState.screen_look()
	assert_that(area.screen_effects.grade()).is_equal(look.grade_at(GameState.minute, true))
	assert_float(area.screen_effects.grade().x).override_failure_message("warm at noon").is_greater(0.0)
	GameState.set_time(float(GameState.day_clock().in_day("23:00")))
	area._process(1.0 / 60.0)
	assert_float(area.screen_effects.grade().z).override_failure_message("cool at night").is_greater(0.0)
	assert_that(area.screen_effects.grade()).is_equal(look.grade_at(GameState.minute, true))


func test_indoors_and_underground_there_is_no_grade() -> void:
	var area: AreaController = Steps.load_area(HOME)
	_area = area
	assert_that(area.screen_effects.grade()).is_equal(Vector3.ZERO)
	GameState.go_to(&"quarry_5", MineRules.ARRIVAL)
	_area = Steps.load_area("res://world/areas/quarry_5/quarry_5.tscn", _area)
	assert_that((_area as AreaController).screen_effects.grade()).is_equal(Vector3.ZERO)
	assert_bool((_area as AreaController).screen_effects.visible).override_failure_message("its vignette still").is_true()
