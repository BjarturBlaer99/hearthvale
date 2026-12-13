extends GdUnitTestSuite
## The look over the screen in an area (the shaders plan, step 1): a layer of its own between the
## world and the HUD (which, with build mode's ghost, is above it), never taking a click, laid on
## or off by Settings' "Screen effects" at once, and with no vignette or grade in a dark area (the
## crypt), so the screen there is as the rules draw it but for the bloom round a flame, held
## inside the flame's own light (step 3). Uses its own settings file.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const HOME: String = "res://world/areas/home/home.tscn"
const CRYPT: String = "res://world/areas/crypt/crypt.tscn"
const FLOOR_8: String = "res://world/areas/quarry_8/quarry_8.tscn"
const FRAME: float = 1.0 / 60.0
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
	assert_that(area.screen_effects.grade()).override_failure_message("no grade in the dark").is_equal(Vector3.ZERO)
	# Laid over the dark only while a flame blooms (step 3), and then only round it.
	assert_bool(area.screen_effects.visible).is_equal(not area.screen_effects.shown_emitters.is_empty())
	Settings.change(SettingsData.SCREEN_EFFECTS)
	assert_bool(area.screen_effects.visible).override_failure_message("turned off, nothing").is_false()
	assert_array(area.screen_effects.shown_emitters).is_empty()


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


# --- Step 3: the glow ---------------------------------------------------------

func test_the_farmhouse_s_flames_bloom_alike_and_steadily() -> void:
	GameState.set_time(float(GameState.day_clock().in_day("21:00")))
	var area: AreaController = Steps.load_area(HOME)
	_area = area
	var effects: ScreenEffects = area.screen_effects
	var look: ScreenLook = GameState.screen_look()
	# The camera puts the world on the screen in a frame of its own.
	await await_idle_frame()
	area._process(FRAME)
	assert_bool(effects.shown_emitters.is_empty()).override_failure_message("the hearth and the candle bloom").is_false()
	var made: ShaderMaterial = effects.material
	assert_int(int(made.get_shader_parameter(&"emitter_count"))).is_equal(effects.shown_emitters.size())
	# Indoors the camera's zoom is 2: an art pixel is two game pixels, and so is the bloom's reach.
	assert_float(float(made.get_shader_parameter(&"art_pixel"))).is_equal(2.0)
	var glows: Array = area.lighting.shown.filter(func(light: Dictionary) -> bool: return light["kind"] == AreaLighting.GLOW)
	for i: int in effects.shown_emitters.size():
		var emitter: Dictionary = effects.shown_emitters[i]
		assert_float(float(emitter["strength"])).override_failure_message("every flame alike, never its flicker").is_equal(look.glow_strength)
		assert_float(float(emitter["radius"])).is_equal_approx(look.bloom_radius(float(glows[i]["radius"])) * 2.0, 0.001)
	# A moment later the fire has flickered; the bloom has not.
	var before: Array = effects.shown_emitters.duplicate(true)
	area._process(0.37)
	assert_that(effects.shown_emitters).is_equal(before)


func test_by_day_in_the_village_nothing_blooms() -> void:
	var area: AreaController = Steps.load_area(VILLAGE)
	_area = area
	assert_array(area.screen_effects.shown_emitters).override_failure_message("the lamps are out: a pale wall at noon never glows").is_empty()
	assert_int(int((area.screen_effects.material as ShaderMaterial).get_shader_parameter(&"emitter_count"))).is_equal(0)
	GameState.set_time(float(GameState.day_clock().in_day("22:00")))
	area._process(FRAME)
	assert_bool(area.screen_effects.shown_emitters.is_empty()).override_failure_message("the lamps at night").is_false()


func test_with_the_look_off_nothing_blooms() -> void:
	GameState.set_time(float(GameState.day_clock().in_day("21:00")))
	var area: AreaController = Steps.load_area(HOME)
	_area = area
	Settings.change(SettingsData.SCREEN_EFFECTS)
	assert_array(area.screen_effects.shown_emitters).is_empty()
	assert_int(int((area.screen_effects.material as ShaderMaterial).get_shader_parameter(&"emitter_count"))).is_equal(0)


func test_in_the_crypt_every_bloom_lies_inside_a_rule_s_light() -> void:
	var area: AreaController = Steps.load_area(CRYPT)
	_area = area
	# By the crypt's first torches, which always burn.
	area.player.motor.place(Vector2i(22, 38))
	area.player.sync_from_motor()
	area._process(FRAME)
	var look: ScreenLook = GameState.screen_look()
	var rules: Array = area.lights()
	var blooming: Array = area.lighting.shown.filter(func(light: Dictionary) -> bool: return light["kind"] == AreaLighting.GLOW and light.get("bloom", true))
	assert_bool(blooming.is_empty()).override_failure_message("the torches bloom").is_false()
	assert_bool(area.screen_effects.visible).is_true()
	for light: Dictionary in blooming:
		# The bloom's circle, and the samples' reach past it (art pixels are area pixels).
		var reach: float = look.bloom_radius(float(light["radius"])) + ScreenLook.SAMPLE_REACH
		var inside: bool = false
		for rule: Dictionary in rules:
			if (light["at"] as Vector2).distance_to(rule["at"]) + reach <= float(rule["radius"]) * LightRules.CORE:
				inside = true
		assert_bool(inside).override_failure_message("a bloom at %s reaches past every rule's light" % light["at"]).is_true()


func test_a_bogwisp_s_light_and_the_lantern_never_bloom() -> void:
	GameState.add_item(&"lantern", 1)
	GameState.go_to(&"quarry_8", MineRules.ARRIVAL)
	var area: AreaController = Steps.load_area(FLOOR_8)
	_area = area
	var wisps: Array = area.interactables.get_children().filter(func(child: Node) -> bool: return child is Enemy and (child as Enemy).brain is WispBrain)
	assert_bool(wisps.is_empty()).is_false()
	for state: StringName in [WispBrain.REST, WispBrain.FLARE, WispBrain.DART]:
		for wisp: Enemy in wisps:
			(wisp.brain as WispBrain).change_state(state)
			for lit: bool in [true, false]:
				(wisp.brain as WispBrain).lit = lit
				assert_bool(wisp.glow_now().get("bloom", true)).override_failure_message("a wisp, %s, lit %s" % [state, lit]).is_false()
		area._process(FRAME)
		var wisp_lights: int = 0
		for light: Dictionary in area.lighting.shown:
			if (light["color"] as Color).is_equal_approx(Enemy.WISP_COLOR) and light["kind"] == AreaLighting.GLOW:
				wisp_lights += 1
		assert_int(wisp_lights).override_failure_message("the wisps give light (%s)" % state).is_greater(0)
		for emitter: Dictionary in area.screen_effects.shown_emitters:
			assert_bool((emitter["color"] as Color).is_equal_approx(Enemy.WISP_COLOR)).override_failure_message("a wisp's light blooms (%s)" % state).is_false()
			assert_bool((emitter["color"] as Color).is_equal_approx(Ambience.LAMP)).override_failure_message("the Lantern blooms").is_false()
