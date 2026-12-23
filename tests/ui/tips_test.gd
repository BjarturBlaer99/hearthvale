extends GdUnitTestSuite
## Tips the first time (the UI plan's step 4): a small box at the bottom left shows a tip the first
## time its moment comes, for its time, one at a time with a rest between, never while he is busy,
## and never twice (P1); the tips are data (P2); the save keeps those seen as "tips_seen", still
## version 6, and a save from before tips has seen them all (P3); the setting "Tips" turns them off
## (P4). Uses its own save slot and settings file.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")
const DataRegistryScript: GDScript = preload("res://autoload/data_registry.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const HOME: String = "res://world/areas/home/home.tscn"
const HOMESTEAD: String = "res://world/areas/homestead/homestead.tscn"
const QUARRY: String = "res://world/areas/quarry/quarry.tscn"
const OLD_SAVE: String = "res://tests/fixtures/saves/v6_buildings_before_animals.json"
const TEST_SLOT: int = 941
const TEST_SETTINGS: String = "user://test_tips_settings.cfg"
const SCREEN: Vector2 = Vector2(640.0, 360.0)
const FRAME: float = 1.0 / 60.0
## The tips in their order: the UI plan's ten, the pivot's N4, N6 and N7 (the flask to the
## camp), and N11's four: the way home for one who went the wrong way, the gleaners, a blade
## made of scrap and the Spring Bow.
const IDS: Array[String] = [
	"farm_lies_west", "wrong_way", "in_the_farmhouse", "the_hoe", "seeds", "the_can", "the_sword", "tired",
	"night", "build_mode", "the_quarry", "the_flask", "thirsty", "searching", "the_shovel",
	"the_camp", "the_gleaners", "scrap_blade", "the_spring_bow",
]
## Where one who hasn't been home yet is told that it lies the other way.
const WRONG_WAYS: Array[StringName] = [&"willowmere", &"north_fields", &"south_field", &"ploughlands"]

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	SaveSystem.current_slot = TEST_SLOT
	Settings.path = TEST_SETTINGS
	Settings.load_settings()
	Quests.refresh()


func after_test() -> void:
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


# --- P2: the tips are data ---------------------------------------------------

func test_the_tips_are_data_in_their_order() -> void:
	var tips: Array[Dictionary] = Tips.in_order(DataRegistry.entries(&"tips"))
	assert_array(tips.map(func(tip: Dictionary) -> String: return tip["id"])).is_equal(IDS)
	for tip: Dictionary in tips:
		assert_str(str(tip["_source"])).is_equal("res://data/tips/tips.json")


func test_every_brace_is_a_key_and_every_tip_fits_two_lines_of_the_box() -> void:
	var actions: Array = InputMap.get_actions()
	var names: Dictionary = HowToPlay.key_names()
	var box: TipBox = auto_free(TipBox.new())
	add_child(box)
	for tip: Dictionary in DataRegistry.entries(&"tips"):
		for name: String in HelpText.braces(str(tip["words"])):
			assert_bool(HelpText.is_known(name, actions) and names.has(name)).override_failure_message("%s: {%s} names a key" % [tip["id"], name]).is_true()
		var lines: PackedStringArray = Tips.lines_of(tip, names)
		assert_int(lines.size()).override_failure_message("%s: one or two lines" % tip["id"]).is_between(1, 2)
		box.show_tip(tip, lines)
		for line: String in box.shown_lines():
			assert_bool(line.contains("{") or line.contains("}")).override_failure_message("%s: filled in" % tip["id"]).is_false()
		for i: int in lines.size():
			var label: Label = box.get_node(NodePath("Line%d" % (i + 1)))
			assert_float(AreaHud.line_width(label)).override_failure_message("%s: '%s' fits the box" % [tip["id"], label.text]).is_less_equal(TipBox.WIDE_MOST)


func test_each_tip_is_the_one_its_moment_brings() -> void:
	var hoe: Dictionary = DataRegistry.get_item(&"hoe")
	var moments: Dictionary = {
		"farm_lies_west": {"area": &"village"},
		"wrong_way": {"area": &"willowmere"},
		"in_the_farmhouse": {"area": &"home", "outdoors": false},
		"the_hoe": {"holding": hoe},
		"seeds": {"holding": DataRegistry.get_item(&"turnip_seeds")},
		"the_can": {"holding": DataRegistry.get_item(&"watering_can")},
		"the_sword": {"holding": DataRegistry.get_item(&"wooden_sword")},
		"tired": {"energy": 24.0},
		"night": {"minute": float(GameState.day_clock().in_day("20:00"))},
		"build_mode": {"area": &"homestead", "carrying": [hoe, DataRegistry.get_item(&"well_kit")]},
		"the_quarry": {"area": &"quarry", "outdoors": false},
		"the_flask": {"carrying": [DataRegistry.get_item(&"flask")]},
		"thirsty": {"thirst": 29.0},
		"searching": {"near": ["searchable"]},
		"the_shovel": {"holding": DataRegistry.get_item(&"shovel")},
		"the_camp": {"area": &"south_field", "carrying": [DataRegistry.get_item(&"clay_wall")]},
		"the_gleaners": {"area": &"ploughlands"},
		"scrap_blade": {"holding": DataRegistry.get_item(&"harrow_pike")},
		"the_spring_bow": {"holding": DataRegistry.get_item(&"spring_bow")},
	}
	var tips: Array[Dictionary] = DataRegistry.entries(&"tips")
	var plain: Dictionary = _context({})
	plain["area"] = &"old_wood"
	assert_dict(Tips.next(tips, plain)).override_failure_message("an ordinary moment brings none").is_empty()
	for id: String in IDS:
		var context: Dictionary = _context(moments[id])
		# Every other tip seen, so this one stands alone.
		context["seen"] = IDS.filter(func(other: String) -> bool: return other != id)
		assert_str(str(Tips.next(tips, context).get("id", ""))).override_failure_message("%s at its moment" % id).is_equal(id)
		context["seen"] = IDS.duplicate()
		assert_dict(Tips.next(tips, context)).override_failure_message("%s never twice" % id).is_empty()
	for area: StringName in WRONG_WAYS:
		assert_str(str(Tips.next(tips, _context({"area": area})).get("id", ""))).override_failure_message("told in %s" % area).is_equal("wrong_way")
	# The first two are for a new player only: once the farmhouse is reached, neither shows.
	GameState.set_flag(&"took_flask", true)
	GameState.set_flag(&"took_hoe", true)
	GameState.set_flag(&"took_watering_can", true)
	GameState.set_flag(&"took_first_seeds", true)
	Quests.refresh()
	var later: Dictionary = _context({"area": &"village"})
	later["seen"] = []
	assert_str(str(Tips.next(tips, later).get("id", ""))).is_not_equal("farm_lies_west")
	for area: StringName in WRONG_WAYS:
		assert_str(str(Tips.next(tips, _context({"area": area})).get("id", ""))).override_failure_message("he has been home: not in %s" % area).is_not_equal("wrong_way")
	# And the gleaners are no news to one who has met them.
	GameState.set_flag(&"met_gleaners", true)
	assert_dict(Tips.next(tips, _context({"area": &"ploughlands"}))).is_empty()


func test_the_registry_names_a_bad_tip() -> void:
	var registry: Node = auto_free(DataRegistryScript.new())
	var errors: String = "\n".join(registry.load_all("res://tests/fixtures/bad_tips"))
	assert_str(errors).contains("tip 'no_key': {sword} names no key of the input map.")
	assert_str(errors).not_contains("{attack}")
	assert_str(errors).contains("tip 'nowhere': 'area' names no area: 'the_moon'.")
	assert_str(errors).contains("tip 'spoon': 'holding' names no item or item type: 'spoon'.")
	assert_str(errors).contains("no_such_quest")
	assert_str(errors).contains("tip 'late': 'from_hour' must be a time of day")
	assert_str(errors).contains("tip 'no_when' is missing required field 'when'.")


# --- P1: the box --------------------------------------------------------------

func test_a_new_game_shows_the_first_tip_in_the_village_at_the_bottom_left() -> void:
	var village: AreaController = await _load(VILLAGE)
	var tip: TipBox = village.hud.tip
	assert_bool(tip.is_showing()).is_true()
	assert_that(tip.shown_id()).is_equal(&"farm_lies_west")
	assert_str(tip.shown_heading()).is_equal("Tip")
	assert_array(Array(tip.shown_lines())).is_equal(["Your steading lies west, down the lane.", "Esc opens the menu: How to play is there."])
	assert_array(Array(GameState.tips_seen)).override_failure_message("seen once shown").is_equal([&"farm_lies_west"])
	var heading: Label = tip.get_node(^"Title")
	assert_that(heading.theme_type_variation).is_equal(&"Heading")
	assert_int(heading.get_theme_font_size(&"font_size")).is_equal(16)
	for line: Label in [tip.get_node(^"Line1") as Label, tip.get_node(^"Line2") as Label]:
		assert_int(line.get_theme_font_size(&"font_size") % 8).override_failure_message("labels are whole multiples of 8").is_equal(0)
	var rect: Rect2 = tip.get_rect()
	assert_float(rect.position.x).is_equal(TipBox.MARGIN)
	assert_float(rect.end.y).is_equal(SCREEN.y - TipBox.MARGIN)
	assert_bool(rect.position == rect.position.round() and rect.size == rect.size.round()).override_failure_message("whole pixels: %s" % rect).is_true()
	# Clear of the item bar, even with all nine slots showing.
	var full_bar: float = float(HandBar.SLOTS * ItemBar.SLOT + (HandBar.SLOTS - 1) * ItemBar.GAP)
	assert_float(rect.end.x).override_failure_message("clear of a full item bar").is_less_equal((SCREEN.x - full_bar) / 2.0)
	assert_bool(rect.intersects(village.hud.tracker.get_rect())).override_failure_message("clear of the quest tracker").is_false()


func test_a_tip_lasts_its_time_and_the_next_waits_for_the_rest_after_it() -> void:
	var village: AreaController = await _load(VILLAGE)
	var tip: TipBox = village.hud.tip
	assert_that(tip.shown_id()).is_equal(&"farm_lies_west")
	# The hoe's moment comes while the first tip shows: it waits.
	GameState.add_item(&"hoe")
	village._follow_hud()
	assert_that(tip.shown_id()).is_equal(&"farm_lies_west")
	tip._process(TipBox.SHOW_TIME)
	assert_bool(tip.is_showing()).override_failure_message("fading, still there").is_true()
	assert_float(tip.modulate.a).is_less_equal(1.0)
	tip._process(TipBox.FADE_TIME)
	assert_bool(tip.is_showing()).override_failure_message("gone after its time").is_false()
	village._follow_hud()
	assert_bool(tip.is_showing()).override_failure_message("the rest after it").is_false()
	tip._process(TipBox.REST_TIME)
	village._follow_hud()
	assert_that(tip.shown_id()).is_equal(&"the_hoe")
	assert_array(Array(tip.shown_lines())).is_equal(["Face the field's clear corner; Left click tills.", "Wheel or 1-9 choose what is in hand."])


func test_a_tip_is_never_shown_twice() -> void:
	var village: AreaController = await _load(VILLAGE)
	assert_that(village.hud.tip.shown_id()).is_equal(&"farm_lies_west")
	village = await _load(VILLAGE)
	assert_bool(village.hud.tip.is_showing()).override_failure_message("a new area, the same moment, no tip").is_false()
	# Kept through a save.
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	GameState.from_dict(saved)
	village = await _load(VILLAGE)
	assert_bool(village.hud.tip.is_showing()).is_false()


func test_no_tip_shows_while_he_is_busy_and_one_waits_out_of_sight() -> void:
	GameState.see_tip(&"farm_lies_west")
	var village: AreaController = await _load(VILLAGE)
	var tip: TipBox = village.hud.tip
	assert_bool(tip.is_showing()).is_false()
	assert_bool(village.open_item_menu()).is_true()
	GameState.add_item(&"hoe")
	village._follow_hud()
	assert_bool(tip.is_showing()).override_failure_message("not in a menu").is_false()
	assert_bool(GameState.tips_seen.has(&"the_hoe")).is_false()
	village.hud.item_menu.close()
	village._follow_hud()
	assert_that(tip.shown_id()).override_failure_message("its moment kept").is_equal(&"the_hoe")
	# A tip showing goes out of sight in a menu and keeps its time.
	var left: float = tip.time_left()
	assert_bool(village.open_item_menu()).is_true()
	village._follow_hud()
	assert_bool(tip.is_showing()).is_false()
	tip._process(1.0)
	assert_float(tip.time_left()).is_equal(left)
	village.hud.item_menu.close()
	village._follow_hud()
	assert_that(tip.shown_id()).is_equal(&"the_hoe")


func test_it_grows_faint_while_the_hero_stands_under_it() -> void:
	var village: AreaController = await _load(VILLAGE)
	var tip: TipBox = village.hud.tip
	tip.fade_for(tip.get_rect(), 1.0)
	assert_float(tip.modulate.a).is_equal_approx(ItemBar.FADED, 0.001)
	tip.fade_for(Rect2(Vector2(600.0, 10.0), Vector2(8.0, 8.0)), 1.0)
	assert_float(tip.modulate.a).is_equal_approx(1.0, 0.001)


func test_tips_come_at_their_moments_in_the_world() -> void:
	# All seen but the one wanted, one place at a time.
	var farmhouse: AreaController = await _load_with_only(HOME, &"in_the_farmhouse")
	assert_that(farmhouse.hud.tip.shown_id()).is_equal(&"in_the_farmhouse")
	assert_str(farmhouse.hud.tip.shown_lines()[0]).is_equal("Right click takes things and talks to people.")
	var quarry: AreaController = await _load_with_only(QUARRY, &"the_quarry")
	assert_that(quarry.hud.tip.shown_id()).is_equal(&"the_quarry")
	GameState.add_item(&"fence", 4)
	var farm: AreaController = await _load_with_only(HOMESTEAD, &"build_mode")
	assert_that(farm.hud.tip.shown_id()).is_equal(&"build_mode")
	assert_str(farm.hud.tip.shown_lines()[0]).is_equal("B opens build mode here, on your own land:")
	GameState.set_time(float(GameState.day_clock().in_day("20:30")))
	var night: AreaController = await _load_with_only(VILLAGE, &"night")
	assert_that(night.hud.tip.shown_id()).is_equal(&"night")
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	var tired: AreaController = await _load_with_only(VILLAGE, &"tired")
	assert_bool(tired.hud.tip.is_showing()).is_false()
	GameState.set_energy(20.0)
	tired._follow_hud()
	assert_that(tired.hud.tip.shown_id()).is_equal(&"tired")
	assert_array(Array(tired.hud.tip.shown_lines())).is_equal(["You are tired, and slower.", "Eat something (Tab) or go to bed."])


func test_one_who_walks_east_first_is_told_his_home_is_the_other_way() -> void:
	var marsh: AreaController = await _load("res://world/areas/willowmere/willowmere.tscn")
	assert_that(marsh.hud.tip.shown_id()).is_equal(&"wrong_way")
	assert_array(Array(marsh.hud.tip.shown_lines())).is_equal(["Your steading is the other way: west of", "Hearthvale, past the last cottage."])
	# The corner of the screen says so too, for as long as he hasn't gone.
	assert_str("\n".join(marsh.hud.tracker.shown_objectives())).contains("farmhouse, west")


# --- P4: the setting ------------------------------------------------------------

func test_the_setting_turns_tips_off_and_on() -> void:
	assert_bool(Settings.data.show_tips).override_failure_message("on by default").is_true()
	var village: AreaController = await _load(VILLAGE)
	assert_bool(village.hud.tip.is_showing()).is_true()
	Settings.change(SettingsData.SHOW_TIPS)
	assert_bool(Settings.data.show_tips).is_false()
	assert_bool(village.hud.tip.is_showing()).override_failure_message("taken away at once").is_false()
	var config: ConfigFile = ConfigFile.new()
	assert_int(config.load(TEST_SETTINGS)).is_equal(OK)
	assert_bool(config.get_value("hud", "show_tips")).is_false()
	GameState.add_item(&"hoe")
	village = await _load(VILLAGE)
	village._follow_hud()
	assert_bool(village.hud.tip.is_showing()).is_false()
	assert_bool(GameState.tips_seen.has(&"the_hoe")).override_failure_message("not seen while off").is_false()
	Settings.change(SettingsData.SHOW_TIPS)
	village._follow_hud()
	assert_that(village.hud.tip.shown_id()).is_equal(&"the_hoe")


func test_the_settings_menu_lists_tips() -> void:
	var village: AreaController = await _load(VILLAGE)
	village.open_pause_menu()
	village.hud.pause_menu.choose(PauseMenu.SETTINGS)
	var settings: SettingsMenu = village.hud.pause_menu.get_node(^"SettingsMenu")
	assert_array(Array(settings.shown_lines())).contains(["  Tips: On"])
	var list: Label = settings.get_node(^"Panel/List")
	var help: Label = settings.get_node(^"Panel/Help")
	assert_float(list.position.y + MenuInput.line_height(list) * float(settings.shown_lines().size())).override_failure_message("the eight lines end above the help").is_less_equal(help.position.y)


# --- P3: the save ---------------------------------------------------------------

func test_a_new_game_has_seen_none_and_the_list_survives_a_save() -> void:
	assert_array(Array(GameState.tips_seen)).is_empty()
	GameState.see_tip(&"the_hoe")
	GameState.see_tip(&"seeds")
	GameState.see_tip(&"the_hoe")
	var saved: Dictionary = GameState.to_dict()
	assert_array(saved["tips_seen"]).is_equal(["the_hoe", "seeds"])
	assert_int(int(saved["version"])).override_failure_message("version 7 since the wasteland pivot (N4)").is_equal(7)
	var through_json: Dictionary = JSON.parse_string(JSON.stringify(saved))
	GameState.clear()
	assert_array(Array(GameState.tips_seen)).is_empty()
	GameState.from_dict(through_json)
	assert_array(Array(GameState.tips_seen)).is_equal([&"the_hoe", &"seeds"])
	GameState.new_game()
	assert_array(Array(GameState.tips_seen)).override_failure_message("a new game, none seen").is_empty()


func test_a_save_without_the_key_has_seen_every_tip() -> void:
	var saved: Dictionary = GameState.to_dict()
	saved.erase("tips_seen")
	GameState.from_dict(saved)
	assert_int(GameState.tips_seen.size()).is_equal(IDS.size())
	saved["tips_seen"] = "not a list"
	GameState.from_dict(saved)
	assert_int(GameState.tips_seen.size()).override_failure_message("not a list: none to show").is_equal(IDS.size())
	saved["tips_seen"] = []
	GameState.from_dict(saved)
	assert_array(Array(GameState.tips_seen)).override_failure_message("a game begun with tips that has seen none").is_empty()


func test_a_version_6_save_from_before_tips_shows_none() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVE))
	assert_int(int(old["version"])).is_equal(6)
	assert_bool(old.has("tips_seen")).override_failure_message("written before tips").is_false()
	GameState.from_dict(old)
	for id: String in IDS:
		assert_bool(GameState.tips_seen.has(StringName(id))).override_failure_message("%s seen" % id).is_true()
	GameState.energy = 10.0
	var farm: AreaController = await _load(HOMESTEAD)
	farm._follow_hud()
	assert_bool(farm.hud.tip.is_showing()).is_false()


# --- Helpers ---------------------------------------------------------------

func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	await await_idle_frame()
	return _area


## Loads `path` with every tip seen but `id`.
func _load_with_only(path: String, id: StringName) -> AreaController:
	GameState.tips_seen.clear()
	for other: String in IDS:
		if StringName(other) != id:
			GameState.see_tip(StringName(other))
	return await _load(path)


## A moment as Tips.next() reads it: the village at noon, outdoors, nothing in hand, a full bar,
## with `extra` laid over it.
func _context(extra: Dictionary) -> Dictionary:
	var context: Dictionary = {
		"area": &"village", "holding": {}, "carrying": [], "energy": GameState.max_energy(),
		"minute": float(GameState.day_clock().in_day("12:00")), "day_starts": GameState.day_clock().starts,
		"outdoors": true, "seen": [],
		"condition": func(condition: Dictionary) -> bool: return ConditionEvaluator.for_state(GameState).is_met(condition),
	}
	context.merge(extra, true)
	return context
