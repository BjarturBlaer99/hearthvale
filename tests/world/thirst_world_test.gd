extends GdUnitTestSuite
## Thirst and searching in the world (the wasteland pivot, N4): the flask in the farmhouse,
## water at a well and at a pond, the drink key, the thirst bar on the HUD, boiling at the
## hearth, the morning after a day without food, and the eighteen things to search on seven
## maps. The rules themselves are tests/core/thirst, tests/core/scavenge and
## tests/autoload/thirst_state_test.gd.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const HOME: String = "res://world/areas/home/home.tscn"
const VILLAGE: String = "res://world/areas/village/village.tscn"
const AREAS: String = "res://world/areas/%s/%s.tscn"
const TEST_SLOT: int = 957
const FRAME: float = 1.0 / 60.0
const SIDES: Array[Vector2i] = [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]
## Where the flask lies: the open floor west of the axe, in the row of the first tools.
const FLASK_CELL: Vector2i = Vector2i(3, 7)
## The village's well, the grass west of it, and its pond with the grass west of that.
const WELL: Vector2i = Vector2i(18, 19)
const BY_WELL: Vector2i = Vector2i(17, 19)
const BY_POND: Vector2i = Vector2i(27, 27)
## Every thing to search: its map, its node, its kind and its cell. (Eighteen as N4 laid them;
## the wasteland pivot's N6 added two scrap heaps on each of the three countryside maps.)
const PLACED: Array = [
	[&"ruin_cellar", "SearchTrunk", &"trunk", Vector2i(1, 23)], [&"ruin_cellar", "SearchHeap", &"heap", Vector2i(13, 23)],
	[&"ruin_cellar", "SearchTrunkHall", &"trunk", Vector2i(13, 12)],
	[&"cistern", "SearchTrunk", &"trunk", Vector2i(16, 23)], [&"cistern", "SearchHeap", &"heap", Vector2i(28, 12)],
	[&"willowmere", "SearchHut", &"hut", Vector2i(17, 12)], [&"willowmere", "SearchHeap", &"heap", Vector2i(16, 23)],
	[&"village", "SearchTrunk", &"trunk", Vector2i(5, 13)], [&"village", "SearchHeap", &"heap", Vector2i(12, 12)],
	[&"south_field", "SearchHusk", &"husk", Vector2i(17, 8)], [&"south_field", "SearchTrunk", &"trunk", Vector2i(28, 19)],
	[&"south_field", "SearchHeap", &"heap", Vector2i(23, 25)],
	[&"south_field", "SearchHeapB", &"heap", Vector2i(4, 6)], [&"south_field", "SearchHeapC", &"heap", Vector2i(37, 14)],
	[&"north_fields", "SearchTrunk", &"trunk", Vector2i(3, 19)], [&"north_fields", "SearchHusk", &"husk", Vector2i(25, 9)],
	[&"north_fields", "SearchHeap", &"heap", Vector2i(30, 14)],
	[&"north_fields", "SearchHeapB", &"heap", Vector2i(27, 3)], [&"north_fields", "SearchHeapC", &"heap", Vector2i(15, 27)],
	[&"old_wood", "SearchTrunk", &"trunk", Vector2i(14, 4)], [&"old_wood", "SearchHusk", &"husk", Vector2i(23, 11)],
	[&"old_wood", "SearchHeap", &"heap", Vector2i(6, 10)],
	[&"old_wood", "SearchHeapB", &"heap", Vector2i(34, 20)], [&"old_wood", "SearchHeapC", &"heap", Vector2i(4, 26)],
]

var _area: Node
var _heard: Array[StringName] = []


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	Quests.refresh()
	SaveSystem.current_slot = TEST_SLOT
	_heard.clear()
	EventBus.sound.connect(_on_sound)


func after_test() -> void:
	EventBus.sound.disconnect(_on_sound)
	if is_instance_valid(_area):
		_area.free()
	_area = null
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	GameState.clear()


func _on_sound(id: StringName) -> void:
	_heard.append(id)


# --- The flask ----------------------------------------------------------------

func test_the_flask_lies_in_the_farmhouse_by_the_first_tools() -> void:
	var home: AreaController = _load(HOME)
	var flask: ItemPickup = home.interactables.get_node(^"Flask")
	assert_that(flask.item_id).is_equal(&"flask")
	assert_that(flask.cell()).is_equal(FLASK_CELL)
	assert_bool(home.grid.is_solid(FLASK_CELL) or home.terrain.is_occupied(FLASK_CELL)).override_failure_message("it lies on open floor").is_false()
	for child: Node in home.interactables.get_children():
		if child != flask and child.has_method(&"covers"):
			assert_bool(child.call(&"covers", FLASK_CELL)).override_failure_message("%s shares its cell" % child.name).is_false()
	home.player.motor.place(FLASK_CELL)
	home.player.sync_from_motor()
	assert_bool(home.interact()).is_true()
	assert_bool(GameState.has_flask()).is_true()
	assert_bool(GameState.get_flag(&"took_flask") == true).is_true()
	assert_str(home.hud.message_text()).is_equal("You pick up the Flask. Fill it at a well; R drinks.")
	# It is carried, and never in hand: the item bar is as it was.
	home._process(FRAME)
	for entry: Dictionary in GameState.hand_entries():
		assert_str(str(entry.get("id", ""))).is_not_equal("flask")
	home = _load(HOME)
	assert_bool((home.interactables.get_node(^"Flask") as ItemPickup).taken()).is_true()


# --- Water ----------------------------------------------------------------------

func test_a_right_click_at_the_well_drinks_and_fills_the_flask() -> void:
	var village: AreaController = _load(VILLAGE)
	_stand(village, BY_WELL, Vector2.RIGHT)
	assert_that(village.water_in_front()).is_equal(ThirstRules.CLEAN)
	assert_str(village.water_prompt()).is_equal(AreaController.WELL_PROMPT)
	GameState.set_thirst(35.0)
	village._process(FRAME)
	assert_str(village.hud.prompt_text()).contains(AreaController.WELL_PROMPT)
	assert_bool(village.interact()).is_true()
	assert_float(GameState.thirst).is_equal(100.0)
	assert_str(village.hud.message_text()).is_equal(ThirstRules.WELL_DRANK_WORDS)
	assert_array(_heard).contains([&"drink"])
	# With the flask, the same click fills it; with nothing to do, it says so and makes no splash.
	GameState.add_item(GameState.FLASK, 1)
	assert_str(village.water_prompt()).is_equal(AreaController.WELL_FLASK_PROMPT)
	assert_bool(village.interact()).is_true()
	assert_int(GameState.item_count(GameState.SWEET_WATER)).is_equal(4)
	assert_str(village.hud.message_text()).is_equal(ThirstRules.WELL_FILLED_WORDS)
	_heard.clear()
	assert_bool(village.interact()).is_true()
	assert_str(village.hud.message_text()).is_equal(ThirstRules.WELL_NOTHING_WORDS)
	assert_array(_heard).contains_exactly([&"nope"])
	# Facing no water, a right click is as it always was.
	_stand(village, BY_WELL, Vector2.LEFT)
	assert_that(village.water_in_front()).is_equal(&"")
	assert_bool(village.use_water()).is_false()


func test_pond_water_goes_in_the_flask_and_is_never_drunk() -> void:
	var village: AreaController = _load(VILLAGE)
	_stand(village, BY_POND, Vector2.RIGHT)
	assert_that(village.water_in_front()).is_equal(ThirstRules.FOUL)
	GameState.set_thirst(20.0)
	assert_str(village.water_prompt()).override_failure_message("without a flask there is nothing to do there").is_equal("")
	assert_bool(village.interact()).is_true()
	assert_str(village.hud.message_text()).is_equal(ThirstRules.DITCH_NO_FLASK_WORDS)
	assert_float(GameState.thirst).is_equal(20.0)
	GameState.add_item(GameState.FLASK, 1)
	assert_str(village.water_prompt()).is_equal(AreaController.DITCH_PROMPT)
	_heard.clear()
	assert_bool(village.interact()).is_true()
	assert_int(GameState.item_count(GameState.DITCH_WATER)).is_equal(4)
	assert_str(village.hud.message_text()).is_equal(ThirstRules.DITCH_FILLED_WORDS)
	assert_array(_heard).contains([&"fill"])
	assert_float(GameState.thirst).is_equal(20.0)
	assert_str(village.water_prompt()).override_failure_message("a full flask asks nothing").is_equal("")
	# The drink key says it is foul; the Tab menu's Food list shows it and won't drink it either.
	assert_bool(village.drink()).is_false()
	assert_str(village.hud.message_text()).is_equal(ThirstRules.FOUL_WORDS)
	assert_array(ItemMenu.food_held().map(func(item: Dictionary) -> String: return str(item["id"]))).is_equal(["ditch_water"])
	assert_str(ItemMenu.describe(DataRegistry.get_item(GameState.DITCH_WATER))).is_equal("Ditch Water x4 (boil it first)")
	assert_float(GameState.thirst).is_equal(20.0)


func test_the_drink_key_drinks_from_the_flask() -> void:
	var village: AreaController = _load(VILLAGE)
	GameState.add_item(GameState.FLASK, 1)
	GameState.add_item(GameState.SWEET_WATER, 2)
	GameState.set_thirst(40.0)
	assert_bool(InputMap.has_action(&"drink")).is_true()
	var press: InputEventAction = InputEventAction.new()
	press.action = &"drink"
	press.pressed = true
	village._unhandled_input(press)
	assert_float(GameState.thirst).is_equal(75.0)
	assert_int(GameState.item_count(GameState.SWEET_WATER)).is_equal(1)
	assert_str(village.hud.message_text()).is_equal(ThirstRules.DRANK_WORDS)
	assert_array(_heard).contains([&"drink"])
	assert_str(ItemMenu.describe(DataRegistry.get_item(GameState.SWEET_WATER))).is_equal("Sweet Water x1 (+35 water)")
	# Not thirsty, nothing is wasted.
	GameState.set_thirst(100.0)
	assert_bool(village.drink()).is_false()
	assert_str(village.hud.message_text()).is_equal(ThirstRules.NOT_THIRSTY_WORDS)
	assert_int(GameState.item_count(GameState.SWEET_WATER)).is_equal(1)
	# Not while he is talking or in a menu.
	GameState.set_thirst(40.0)
	village.open_item_menu()
	assert_bool(village.drink()).is_false()
	assert_float(GameState.thirst).is_equal(40.0)


func test_ditch_water_is_boiled_at_the_hearth() -> void:
	var home: AreaController = _load(HOME)
	GameState.add_item(GameState.FLASK, 1)
	GameState.add_item(GameState.DITCH_WATER, 2)
	var cooking: int = int(GameState.skill_points.get(Skills.COOKING, 0))
	Steps.stand_before(home, "Hearth")
	assert_bool(home.interact()).is_true()
	assert_array(Array(home.hud.dialogue.shown_options())).contains(["Sweet Water (1 Ditch Water)"])
	_say(home, "Sweet Water (1 Ditch Water)")
	assert_int(GameState.item_count(GameState.SWEET_WATER)).is_equal(1)
	assert_int(GameState.item_count(GameState.DITCH_WATER)).is_equal(1)
	assert_str(home.hud.dialogue.shown_text()).is_equal("You make sweet water.")
	assert_int(int(GameState.skill_points.get(Skills.COOKING, 0))).override_failure_message("boiling water is no practice").is_equal(cooking)
	_say(home, Cooking.MORE_WORDS)
	_say(home, "Sweet Water (1 Ditch Water)")
	_say(home, Cooking.MORE_WORDS)
	_say(home, "Sweet Water (1 Ditch Water)")
	assert_str(home.hud.dialogue.shown_text()).override_failure_message("no ditch water left").is_equal(Cooking.LACKING_WORDS)
	assert_int(GameState.item_count(GameState.SWEET_WATER)).is_equal(2)


# --- The bar ---------------------------------------------------------------------

func test_the_thirst_bar_is_under_the_energy_bar_and_follows_the_thirst() -> void:
	var village: AreaController = _load(VILLAGE)
	var hud: AreaHud = village.hud
	assert_bool(hud.thirst.visible).is_true()
	assert_float(hud.thirst.fraction()).is_equal(1.0)
	assert_bool(hud.thirst.is_low()).is_false()
	assert_that(hud.thirst.shown_color()).is_equal(ThirstBar.FULL_COLOR)
	assert_int(hud.thirst.get_index()).override_failure_message("right under the energy bar").is_equal(hud.energy.get_index() + 1)
	assert_int(ThirstBar.HEIGHT).override_failure_message("a short bar: lower than the energy bar").is_less(EnergyBar.HEIGHT)
	GameState.set_thirst(50.0)
	assert_float(hud.thirst.fraction()).is_equal(0.5)
	assert_int(hud.thirst.filled()).is_equal(ThirstBar.WIDTH / 2)
	# Crossing the line he is told once, and the bar turns the colour of the low energy bar.
	GameState.set_thirst(29.0)
	assert_bool(hud.thirst.is_low()).is_true()
	assert_that(hud.thirst.shown_color()).is_equal(ThirstBar.LOW_COLOR)
	assert_str(hud.message_text()).is_equal(ThirstRules.THIRSTY_WORDS)
	hud.show_message("")
	GameState.set_thirst(20.0)
	assert_str(hud.message_text()).override_failure_message("told once, not at every point").is_equal("")
	GameState.set_thirst(0.0)
	assert_str(hud.message_text()).is_equal(ThirstRules.PARCHED_WORDS)
	assert_int(hud.thirst.filled()).is_equal(0)
	# The panel still holds its boxes: nothing spills out below it.
	await await_idle_frame()
	var panel: Control = hud.get_node(^"Panel")
	assert_float(hud.thirst.get_global_rect().end.y).is_less_equal(panel.get_global_rect().end.y)
	assert_str(hud.hint_text()).contains("R: drink")


func test_thirsty_a_stroke_of_work_costs_more_in_the_world() -> void:
	var farm: AreaController = _load(AREAS % ["homestead", "homestead"])
	GameState.add_item(&"hoe")
	GameState.equip(&"hoe")
	var plot: Vector2i = Vector2i(22, 17)
	farm.player.motor.place(plot + Vector2i(0, -1))
	farm.player.face(Vector2.DOWN)
	var before: float = GameState.energy
	assert_bool(farm.use_item()).is_true()
	Steps.to_the_blow(farm)
	var plain: float = before - GameState.energy
	assert_float(plain).is_equal(2.0)
	for i: int in 40:
		farm.player.motor.step(Vector2.ZERO, FRAME)
	GameState.set_thirst(10.0)
	farm.player.motor.place(plot + Vector2i(1, -1))
	farm.player.face(Vector2.DOWN)
	before = GameState.energy
	assert_bool(farm.use_item()).is_true()
	Steps.to_the_blow(farm)
	assert_float(before - GameState.energy).override_failure_message("a quarter more when thirsty").is_equal_approx(plain * 1.25, 0.001)
	assert_int(GameState.health).is_equal(GameState.max_health())


func test_a_night_without_food_is_said_in_the_morning() -> void:
	var home: AreaController = _load(HOME)
	var travelled: Array[String] = []
	home.travel = func(path: String) -> void: travelled.append(path)
	var bed: Bed = home.interactables.get_node(^"Bed")
	home.player.motor.place(bed.cell() + Vector2i.RIGHT)
	home.player.face(Vector2.LEFT)
	GameState.set_energy(30.0)
	GameState.set_time(float(GameState.day_clock().in_day("21:00")))
	assert_bool(home.interact()).is_true()
	home.hud.dialogue.confirm()
	assert_int(GameState.day).is_equal(2)
	assert_float(GameState.energy).is_equal(225.0)
	assert_str(home.hud.message_text()).is_equal(AreaController.SLEPT_HUNGRY_WORDS)
	assert_str(AreaController.SLEPT_HUNGRY_WORDS).contains("hungry")


# --- Searching ---------------------------------------------------------------------

func test_eighteen_things_to_search_stand_on_seven_maps() -> void:
	assert_int(PLACED.size()).override_failure_message("N4's eighteen and N6's six heaps").is_equal(24)
	var by_area: Dictionary = {}
	for row: Array in PLACED:
		if not by_area.has(row[0]):
			by_area[row[0]] = []
		(by_area[row[0]] as Array).append(row)
	assert_int(by_area.size()).is_equal(7)
	for area_id: StringName in by_area:
		var area: AreaController = _load(AREAS % [area_id, area_id])
		var found: Array[Searchable] = []
		for child: Node in area.interactables.get_children():
			if child is Searchable:
				found.append(child)
		assert_int(found.size()).override_failure_message("%s: its things to search" % area_id).is_equal((by_area[area_id] as Array).size())
		for row: Array in by_area[area_id]:
			var where: String = "%s %s" % [area_id, row[1]]
			var thing: Searchable = area.interactables.get_node(NodePath(str(row[1])))
			assert_that(thing.kind).override_failure_message(where).is_equal(row[2])
			assert_that(thing.cell()).override_failure_message(where).is_equal(row[3])
			assert_that(thing.area_id).override_failure_message(where + ": told its area").is_equal(area_id)
			assert_bool(thing.kind_data().is_empty()).override_failure_message(where + ": its kind is data").is_false()
			var cell: Vector2i = thing.cell()
			# Nothing else is in its cell, and no way in arrives on it.
			for child: Node in area.interactables.get_children():
				if child != thing and child.has_method(&"covers"):
					assert_bool(child.call(&"covers", cell)).override_failure_message("%s: %s shares its cell" % [where, child.name]).is_false()
			for marker: Node in area.get_node(^"Entries").get_children():
				assert_bool(PlayerMotor.cell_of((marker as Node2D).position) == cell).override_failure_message("%s: %s arrives on it" % [where, marker.name]).is_false()
			if thing.has_picture():
				# It stands in its own cell on open ground, and fills only that.
				assert_bool(area.grid.is_solid(cell)).override_failure_message(where + ": stands on open ground").is_false()
				assert_bool(area.terrain.is_occupied(cell)).override_failure_message(where + ": fills its cell").is_true()
			else:
				# Part of the map (the fallen hut): its cell is as the map made it, and it adds nothing.
				assert_bool(area.grid.is_solid(cell)).override_failure_message(where + ": the map's own solid cell").is_true()
				assert_bool(area.terrain.is_occupied(cell)).override_failure_message(where + ": no collision added").is_false()
			# It can be faced from a cell he can stand in, and from there a right click searches it.
			var open: Array[Vector2i] = _open_beside(area, cell)
			assert_bool(open.is_empty()).override_failure_message(where + ": a cell to stand in beside it").is_false()
			if open.is_empty():
				continue
			# It blocks no way: the cells round it still reach one another without it.
			var reach: Dictionary = _reachable(area, open[0], 1500)
			for other: Vector2i in _open_around(area, cell):
				assert_bool(reach.has(other)).override_failure_message("%s: %s is still reached from %s" % [where, other, open[0]]).is_true()
			area.player.motor.place(open[0])
			area.player.face(Vector2(cell - open[0]))
			assert_object(area.usable_in_front()).override_failure_message(where + ": faced from %s" % open[0]).is_same(thing)
			assert_str(thing.prompt()).is_equal("Search the %s" % Scavenge.name_of(thing.kind_data()))


func test_a_right_click_searches_and_hands_over_what_was_found() -> void:
	GameState.mine().number = 4242
	var village: AreaController = _load(VILLAGE)
	var trunk: Searchable = village.interactables.get_node(^"SearchTrunk")
	var due: Array[Dictionary] = Scavenge.roll(4242, GameState.day, "village/5,13", trunk.kind_data())
	var stand: Vector2i = _open_beside(village, trunk.cell())[0]
	_stand(village, stand, Vector2(trunk.cell() - stand))
	village._process(FRAME)
	assert_str(village.hud.prompt_text()).contains("Search the old trunk")
	assert_array(village.things_near()).is_equal(["searchable"])
	assert_bool(village.interact()).is_true()
	for one: Dictionary in due:
		assert_int(GameState.item_count(StringName(str(one["item"])))).override_failure_message(str(one["item"])).is_equal(int(one["count"]))
	assert_str(village.hud.message_text()).is_equal("You search the old trunk: %s." % GameState.found_words(due))
	assert_array(_heard).contains([&"search"])
	assert_bool(village.player.is_holding_up()).override_failure_message("the first of it is held up").is_true()
	assert_bool(trunk.is_searched()).is_true()
	assert_int(trunk.shown_frame()).override_failure_message("searched, the trunk stands open and empty").is_equal(Searchable.SEARCHED_FRAMES["trunk"])
	assert_str(trunk.prompt()).override_failure_message("searched, it asks nothing").is_equal("")
	assert_array(village.things_near()).is_empty()
	# Again, it says so, gives nothing, and it still stands where it stood.
	var pack: String = JSON.stringify(GameState.inventory)
	_heard.clear()
	for i: int in 90:
		village.player.motor.step(Vector2.ZERO, FRAME)
		village.player._process(FRAME)
	assert_bool(village.interact()).is_true()
	assert_str(village.hud.message_text()).is_equal("The old trunk has been searched.")
	assert_array(_heard).contains_exactly([&"nope"])
	assert_str(JSON.stringify(GameState.inventory)).is_equal(pack)
	assert_bool(village.terrain.is_occupied(trunk.cell())).is_true()
	# It is searched on the next visit, and after a save.
	assert_int(SaveSystem.save_to_slot(TEST_SLOT)).is_equal(OK)
	GameState.clear()
	assert_int(SaveSystem.load_from_slot(TEST_SLOT)).is_equal(OK)
	village = _load(VILLAGE)
	assert_bool((village.interactables.get_node(^"SearchTrunk") as Searchable).is_searched()).is_true()
	assert_bool((village.interactables.get_node(^"SearchHeap") as Searchable).is_searched()).is_false()


func test_a_picked_over_heap_says_to_give_it_a_few_days() -> void:
	var village: AreaController = _load(VILLAGE)
	var heap: Searchable = village.interactables.get_node(^"SearchHeap")
	var stand: Vector2i = _open_beside(village, heap.cell())[0]
	_stand(village, stand, Vector2(heap.cell() - stand))
	assert_bool(village.interact()).is_true()
	assert_bool(heap.is_searched()).is_true()
	assert_int(heap.shown_frame()).override_failure_message("picked over, the heap is low").is_equal(Searchable.SEARCHED_FRAMES["heap"])
	assert_str(heap.use()).is_equal("The scrap heap has been picked over. Give it a few days.")
	for morning: int in 3:
		GameState.start_next_day()
	assert_bool(heap.is_searched()).override_failure_message("three mornings on it is worth a look again").is_false()
	assert_int(heap.shown_frame()).is_equal(Searchable.FRAMES["heap"])
	assert_str(heap.prompt()).is_equal("Search the scrap heap")


func test_the_fallen_hut_in_the_marsh_is_searched_where_it_lies() -> void:
	var marsh: AreaController = _load(AREAS % ["willowmere", "willowmere"])
	var hut: Searchable = marsh.interactables.get_node(^"SearchHut")
	assert_bool(hut.has_picture()).override_failure_message("it is the map's own ruin").is_false()
	assert_bool(hut.occupies()).is_false()
	_stand(marsh, Vector2i(17, 13), Vector2.UP)
	assert_object(marsh.usable_in_front()).is_same(hut)
	assert_bool(marsh.interact()).is_true()
	assert_str(marsh.hud.message_text()).starts_with("You search the fallen hut: ")
	assert_bool(hut.is_searched()).is_true()


func test_the_searchables_sheet_has_a_frame_for_every_look() -> void:
	var sheet: Texture2D = Searchable.SHEET
	assert_that(Vector2i(sheet.get_size())).is_equal(Vector2i(Searchable.SIZE.x * Searchable.FRAME_COUNT, Searchable.SIZE.y * 2))
	assert_that(Searchable.SIZE).override_failure_message("a cell and no more: he walks past it on every side").is_equal(Vector2i(16, 16))
	for kind: Dictionary in DataRegistry.entries(&"searchables"):
		var look: String = str(kind.get("look", ""))
		assert_bool(look.is_empty() or Searchable.FRAMES.has(look)).override_failure_message("%s: its look '%s' is a frame" % [kind["id"], look]).is_true()
	var image: Image = sheet.get_image()
	var frames: Dictionary = Searchable.FRAMES.duplicate()
	for look: String in Searchable.SEARCHED_FRAMES:
		assert_bool(Searchable.FRAMES.has(look)).override_failure_message("%s: a searched picture of a look there is" % look).is_true()
		frames[look + ", searched"] = Searchable.SEARCHED_FRAMES[look]
	for look: String in frames:
		var frame: int = int(frames[look])
		assert_int(frame).is_less(Searchable.FRAME_COUNT)
		var foot: int = 0
		for x: int in Searchable.SIZE.x:
			if image.get_pixel(frame * Searchable.SIZE.x + x, Searchable.SIZE.y - 1).a > 0.5:
				foot += 1
		assert_int(foot).override_failure_message("%s stands on its frame's last row" % look).is_greater(0)


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area


func _stand(area: AreaController, cell: Vector2i, way: Vector2) -> void:
	area.player.motor.place(cell)
	area.player.face(way)


## Chooses the answer that reads `text` in the open conversation.
func _say(area: AreaController, text: String) -> void:
	var box: DialogueBox = area.hud.dialogue
	var options: PackedStringArray = box.shown_options()
	var at: int = options.find(text)
	assert_int(at).override_failure_message("'%s' is among %s" % [text, options]).is_greater_equal(0)
	box.move_cursor(at - box.selected)
	box.confirm()


## The cells beside `cell` (its four sides) that he can stand in.
func _open_beside(area: AreaController, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for side: Vector2i in SIDES:
		if _is_open(area, cell + side):
			out.append(cell + side)
	return out


## The cells round `cell` (its eight neighbours) that he can stand in.
func _open_around(area: AreaController, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x: int in range(-1, 2):
		for y: int in range(-1, 2):
			if (x != 0 or y != 0) and _is_open(area, cell + Vector2i(x, y)):
				out.append(cell + Vector2i(x, y))
	return out


func _is_open(area: AreaController, cell: Vector2i) -> bool:
	return area.grid.in_bounds(cell) and not area.grid.is_solid(cell) and not area.terrain.is_occupied(cell) and not area.terrain.is_pit(cell)


## The cells he could walk to from `start`, no more than `most` of them.
func _reachable(area: AreaController, start: Vector2i, most: int) -> Dictionary:
	var seen: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty() and seen.size() < most:
		var cell: Vector2i = queue.pop_front()
		for side: Vector2i in SIDES:
			var next: Vector2i = cell + side
			if not seen.has(next) and area.terrain.check_move(cell, next).is_allowed():
				seen[next] = true
				queue.append(next)
	return seen
