extends GdUnitTestSuite
## The Ploughlands (the wasteland pivot, N8): one wide new map east of Hearthvale, joined at the
## village's south-east corner by a road's end. Its ground, its road and tracks, its water and
## its rise; the way in and back from both sides; the great hulks that stand on it and are
## searched; what else is there to search; its monsters by day and by night; its dead lamp
## posts and dead watch engines; its tune; digging and a camp there; and that it has no
## forage or chests of the story's. Since N10 two gleaners camp in its waystation (the two
## Lampmoths that roosted there moved to the north bank of the Cut): tests/world/new_story_test.gd.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const AREA: StringName = &"ploughlands"
const SCENE: String = "res://world/areas/ploughlands/ploughlands.tscn"
const VILLAGE: String = "res://world/areas/village/village.tscn"
const SIZE: Vector2i = Vector2i(80, 45)
const FRAME: float = 1.0 / 60.0
const SIDES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
## Where he arrives from the village, and the two cells of the way back.
const ARRIVAL: Vector2i = Vector2i(1, 21)
const WAY_BACK: Array[Vector2i] = [Vector2i(0, 21), Vector2i(0, 22)]
## The village's side: the road's end, where he arrives, and the sign.
const VILLAGE_WAY: Array[Vector2i] = [Vector2i(47, 32), Vector2i(47, 33)]
const VILLAGE_ARRIVAL: Vector2i = Vector2i(46, 32)
const VILLAGE_SIGN: Vector2i = Vector2i(27, 31)
## The old road (two cells wide) and the tracks (one), as [x, y, wide, high].
const ROAD: Array[Rect2i] = [Rect2i(0, 21, 30, 2), Rect2i(28, 21, 2, 8), Rect2i(28, 27, 26, 2), Rect2i(52, 21, 2, 8), Rect2i(52, 21, 10, 2)]
const TRACKS: Array[Rect2i] = [Rect2i(8, 8, 1, 13), Rect2i(43, 15, 1, 12), Rect2i(16, 23, 1, 13), Rect2i(14, 35, 3, 1), Rect2i(40, 29, 1, 5),
	Rect2i(60, 23, 1, 14), Rect2i(60, 36, 7, 1)]
## The Cut (the dry river's last water) and the Sump.
const WATER: Array[Rect2i] = [Rect2i(24, 2, 20, 2), Rect2i(42, 3, 18, 2), Rect2i(6, 33, 8, 6), Rect2i(8, 32, 4, 1), Rect2i(7, 39, 5, 1)]
## The Lookout: a rise one level up, its stairs on its south side.
const RISE: Rect2i = Rect2i(39, 8, 9, 6)
const STAIRS: Array[Vector2i] = [Vector2i(43, 14), Vector2i(44, 14)]
## Every hulk: its node, its look, and the bottom-left cell of its footprint.
const HULKS: Array = [
	["GreatPlough", &"great_plough", Vector2i(63, 22)], ["DiggingWheel", &"digging_wheel", Vector2i(36, 37)],
	["GreatGear", &"great_gear", Vector2i(43, 36)], ["SplitBoiler", &"split_boiler", Vector2i(41, 40)],
	["Crane", &"crane", Vector2i(35, 40)], ["WaterTower", &"water_tower", Vector2i(68, 36)],
	["Tank", &"tank", Vector2i(71, 38)], ["StackBoiler", &"stack_boiler", Vector2i(10, 15)],
]
## Everything there is to search: its node, its kind, its cell.
const TO_SEARCH: Array = [
	["SearchTrunk", &"trunk", Vector2i(16, 15)], ["SearchTrunkB", &"trunk", Vector2i(20, 15)], ["SearchTrunkC", &"trunk", Vector2i(9, 5)],
	["SearchTrunkD", &"trunk", Vector2i(70, 35)], ["SearchTrunkE", &"trunk", Vector2i(45, 9)],
	["SearchHusk", &"husk", Vector2i(38, 40)], ["SearchHuskB", &"husk", Vector2i(44, 34)], ["SearchHuskC", &"husk", Vector2i(66, 39)],
	["SearchHuskD", &"husk", Vector2i(56, 19)],
	["SearchHeap", &"heap", Vector2i(39, 36)], ["SearchHeapB", &"heap", Vector2i(45, 39)], ["SearchHeapC", &"heap", Vector2i(26, 24)],
	["SearchHeapD", &"heap", Vector2i(2, 26)], ["SearchHeapE", &"heap", Vector2i(50, 19)], ["SearchHeapF", &"heap", Vector2i(78, 28)],
	["SearchHut", &"hut", Vector2i(4, 5)], ["SearchHutB", &"hut", Vector2i(11, 4)],
	["SearchHulk", &"hulk", Vector2i(63, 22)], ["SearchHulkB", &"hulk", Vector2i(70, 21)], ["SearchHulkC", &"hulk", Vector2i(37, 37)],
	["SearchHulkD", &"hulk", Vector2i(43, 36)], ["SearchHulkE", &"hulk", Vector2i(68, 36)],
]
## The day's monsters and the night's: node, kind, cell.
const BY_DAY: Array = [
	["SlimeA", &"slime", Vector2i(6, 7)], ["SlimeB", &"slime", Vector2i(12, 6)], ["SlimeC", &"slime", Vector2i(40, 38)],
	["SlimeD", &"slime", Vector2i(37, 35)], ["SlimeE", &"slime", Vector2i(15, 37)], ["SlimeF", &"slime", Vector2i(61, 5)],
	["BatA", &"bat", Vector2i(27, 1)], ["BatB", &"bat", Vector2i(39, 1)], ["BatC", &"bat", Vector2i(70, 40)],
	["GoblinArcherA", &"goblin_archer", Vector2i(43, 11)], ["GoblinArcherB", &"goblin_archer", Vector2i(67, 38)],
]
const BY_NIGHT: Array = [
	["NightMothA", &"night_moth", Vector2i(22, 23)], ["NightMothB", &"night_moth", Vector2i(45, 29)], ["NightMothC", &"night_moth", Vector2i(56, 23)],
	["NightMothD", &"night_moth", Vector2i(9, 12)], ["NightBreakerA", &"night_breaker", Vector2i(41, 31)], ["NightBreakerB", &"night_breaker", Vector2i(61, 27)],
]
const LAMPS: Array[Vector2i] = [Vector2i(4, 20), Vector2i(12, 20), Vector2i(25, 20), Vector2i(30, 25), Vector2i(38, 26), Vector2i(48, 26),
	Vector2i(51, 24), Vector2i(58, 20)]
## The Watch Line down the east edge, and the one on the Lookout.
const ENGINES: Array[Vector2i] = [Vector2i(77, 5), Vector2i(77, 14), Vector2i(77, 23), Vector2i(77, 32), Vector2i(77, 41), Vector2i(41, 9)]
## The scavenged weapons that lie here (N9): node, item, how many, its flag, its cell.
const LYING: Array = [
	["PloughBlade", &"plough_blade", 1, &"took_plough_blade", Vector2i(62, 20)],
	["HarrowPike", &"harrow_pike", 1, &"took_harrow_pike", Vector2i(42, 37)],
	["SpringBow", &"spring_bow", 1, &"took_spring_bow", Vector2i(40, 10)],
	["ShardArrows", &"shard_arrow", 12, &"took_shard_arrows", Vector2i(42, 10)],
]
## The breaking yard, where the pike lies among the hulks.
const YARD: Rect2i = Rect2i(34, 34, 13, 8)
## Free ground of the zone south of the road, by the way in (columns 5 to 13, rows 25 to 27).
const START: Vector2i = Vector2i(8, 26)
const TEST_SLOT: int = 946

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()
	GameState.mine().number = 424242
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = TEST_SLOT


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	SaveSystem.erase_slot(TEST_SLOT)
	SaveSystem.current_slot = SaveSystem.GAME_SLOT
	GameState.clear()


# --- The map ----------------------------------------------------------------------------

func test_it_is_one_wide_outdoor_map_with_a_name_and_the_countrysides_tune() -> void:
	var land: AreaController = _arrive()
	assert_that(land.area_id).is_equal(AREA)
	assert_str(land.area_name).is_equal("The Ploughlands")
	assert_that(land.grid.size).override_failure_message("about four screens: 80 by 45").is_equal(SIZE)
	assert_bool(land.has_daylight()).override_failure_message("out of doors").is_true()
	assert_bool(land.underground).is_false()
	assert_bool(land.dark).is_false()
	assert_that(land.music).is_equal(&"countryside")
	assert_that(land.night_music).override_failure_message("no night tune of its own").is_equal(&"")
	assert_that(land.tune_now()).is_equal(&"countryside")
	assert_str(WorldPaths.scene_for(AREA)).is_equal(SCENE)
	# Wider than any map before it.
	for other: String in ["village", "homestead", "south_field", "north_fields", "old_wood", "willowmere"]:
		var scene: AreaController = (load(WorldPaths.scene_for(StringName(other))) as PackedScene).instantiate()
		var layer: TileMapLayer = scene.get_node(^"Height")
		var used: Rect2i = layer.get_used_rect()
		assert_int(used.size.x * used.size.y).override_failure_message("wider than %s" % other).is_less(SIZE.x * SIZE.y)
		scene.free()


func test_at_night_it_plays_the_nights_tune() -> void:
	GameState.set_time(float(GameState.day_clock().in_day("22:00")))
	var land: AreaController = _arrive()
	assert_bool(land.is_night_outdoors()).is_true()
	assert_that(land.tune_now()).is_equal(AreaController.NIGHT_TUNE)


func test_the_road_and_the_tracks_lie_where_the_plan_drew_them() -> void:
	var land: AreaController = _arrive()
	var layer: TileMapLayer = land.height_layer
	var wanted: Dictionary = _cells_of(ROAD)
	assert_int(wanted.size()).override_failure_message("the old road's cells").is_equal(148)
	wanted.merge(_cells_of(TRACKS))
	assert_int(wanted.size()).override_failure_message("the road and the tracks").is_equal(213)
	var laid: Dictionary = {}
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			if layer.get_cell_atlas_coords(Vector2i(x, y)).y == GreyboxTiles.ROW_PATH:
				laid[Vector2i(x, y)] = true
	assert_int(laid.size()).is_equal(wanted.size())
	for cell: Vector2i in wanted:
		assert_bool(laid.has(cell)).override_failure_message("%s is road or track" % cell).is_true()
		assert_bool(land.grid.is_solid(cell)).override_failure_message("%s is walked on" % cell).is_false()
		assert_int(land.grid.height_at(cell)).is_equal(0)
		assert_bool(land.zone.has(cell)).override_failure_message("no road is zone").is_false()


func test_the_cut_and_the_sump_are_water() -> void:
	var land: AreaController = _arrive()
	var layer: TileMapLayer = land.height_layer
	var wanted: Dictionary = _cells_of(WATER)
	assert_int(wanted.size()).is_equal(131)
	var laid: int = 0
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			var cell: Vector2i = Vector2i(x, y)
			if layer.get_cell_atlas_coords(cell) == GreyboxTiles.coords("water"):
				laid += 1
				assert_bool(wanted.has(cell)).override_failure_message("%s is water of the Cut or the Sump" % cell).is_true()
				assert_bool(land.grid.is_solid(cell)).override_failure_message("nobody walks on water").is_true()
	assert_int(laid).is_equal(wanted.size())
	# The can fills at the Sump, as at any water.
	GameState.add_item(&"watering_can")
	GameState.equip(&"watering_can")
	assert_int(GameState.item_count(&"water")).override_failure_message("the can comes empty").is_equal(0)
	_stand(land, Vector2i(5, 35), Vector2.RIGHT)
	assert_bool(land.use_item()).is_true()
	assert_int(GameState.item_count(&"water")).override_failure_message("filled at the Sump").is_greater(0)


func test_the_lookout_is_a_rise_with_stairs_on_its_south_side() -> void:
	var land: AreaController = _arrive()
	for y: int in range(RISE.position.y, RISE.end.y):
		for x: int in range(RISE.position.x, RISE.end.x):
			assert_int(land.grid.height_at(Vector2i(x, y))).override_failure_message("(%d, %d) is up on the Lookout" % [x, y]).is_equal(1)
	var high: int = 0
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			var cell: Vector2i = Vector2i(x, y)
			if land.grid.height_at(cell) > 0 and not STAIRS.has(cell) and not land.grid.is_solid(cell):
				high += 1
				assert_bool(RISE.has_point(cell)).override_failure_message("%s is high ground off the Lookout" % cell).is_true()
	# All of the rise is walked on but the dead engine's cell.
	assert_int(high).override_failure_message("the only high ground he walks on").is_equal(RISE.size.x * RISE.size.y - 1)
	for stair: Vector2i in STAIRS:
		assert_bool(land.grid.is_ramp(stair)).override_failure_message("stairs at %s" % stair).is_true()
		assert_bool(land.zone.has(stair)).is_false()
	var reached: Dictionary = _reachable(land, ARRIVAL)
	assert_bool(reached.has(Vector2i(43, 12))).override_failure_message("he can climb the Lookout").is_true()
	assert_bool(land.terrain.check_move(Vector2i(39, 14), Vector2i(39, 13)).is_allowed()).override_failure_message("only by the stairs").is_false()
	assert_bool(land.zone.has(Vector2i(43, 11))).override_failure_message("high ground is no zone").is_false()


func test_everything_is_reached_from_the_way_in_and_no_ground_is_shut_away() -> void:
	var land: AreaController = _arrive()
	# What he can clear is counted cleared: scrub, thorn, rubble, timber, pots.
	for child: Node in land.interactables.get_children():
		if child is Breakable or child is Rock:
			land.terrain.set_occupied(child.call(&"cell") if child.has_method(&"cell") else GridBody.cell_of((child as Node2D).position), false)
	var reached: Dictionary = _reachable(land, ARRIVAL)
	var open: int = 0
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			var cell: Vector2i = Vector2i(x, y)
			if land.grid.is_solid(cell) or land.terrain.is_occupied(cell):
				continue
			open += 1
			assert_bool(reached.has(cell)).override_failure_message("%s is open ground nobody can reach" % cell).is_true()
	assert_int(reached.size()).is_equal(open)
	assert_int(open).override_failure_message("the map's open ground, less the six heaps, the trunks and the husks that fill a cell").is_greater(3300)
	for row: Array in TO_SEARCH:
		assert_bool(_beside(reached, row[2])).override_failure_message("%s can be walked up to" % row[0]).is_true()
	for cell: Vector2i in WAY_BACK:
		assert_bool(reached.has(cell)).is_true()
	for cell: Vector2i in LAMPS + ENGINES:
		assert_bool(reached.has(cell)).override_failure_message("nobody stands in %s" % cell).is_false()
		assert_bool(_beside(reached, cell)).override_failure_message("%s can be walked up to" % cell).is_true()
	# The corners of the map are walked to: it has no wood or wall round it.
	for corner: Vector2i in [Vector2i(0, 0), Vector2i(79, 0), Vector2i(0, 44), Vector2i(79, 44)]:
		assert_bool(reached.has(corner)).override_failure_message("the corner %s" % corner).is_true()


# --- The way in and back ----------------------------------------------------------------

func test_the_villages_road_runs_east_to_its_edge_and_leads_here() -> void:
	GameState.update_player(&"village", Vector2i(44, 32))
	var village: AreaController = _load(VILLAGE)
	var layer: TileMapLayer = village.height_layer
	for y: int in [32, 33]:
		for x: int in range(26, 48):
			var cell: Vector2i = Vector2i(x, y)
			assert_int(layer.get_cell_atlas_coords(cell).y).override_failure_message("the road east at %s" % cell).is_equal(GreyboxTiles.ROW_PATH)
			assert_bool(village.grid.is_solid(cell)).is_false()
			assert_bool(village.terrain.is_occupied(cell)).override_failure_message("nothing stands on the road at %s" % cell).is_false()
	for cell: Vector2i in VILLAGE_WAY:
		var way: AreaExit = village.exit_at(cell)
		assert_object(way).override_failure_message("the road's end at %s" % cell).is_not_null()
		assert_str(String(way.name)).is_equal("EastRoad")
		assert_that(way.target_area).is_equal(AREA)
		assert_that(way.target_entry).is_equal(&"west_road")
		assert_that(way.hours).override_failure_message("a road keeps no hours").is_equal(&"")
	assert_object(village.exit_at(Vector2i(47, 31))).is_null()
	assert_object(village.exit_at(Vector2i(47, 34))).is_null()
	var marker: Marker2D = village.entry_marker(&"east_road")
	assert_that(GridBody.cell_of(marker.position)).is_equal(VILLAGE_ARRIVAL)
	assert_float(absf(marker.rotation)).override_failure_message("he arrives facing west, into the village").is_equal_approx(PI, 0.001)
	# Walking east off the road's end changes the scene to the Ploughlands, at its west road.
	_stand(village, Vector2i(45, 32), Vector2.RIGHT)
	assert_str(Steps.walk_until_travel(village, Vector2.RIGHT)).is_equal(SCENE)
	assert_that(StringName(str(GameState.player["area"]))).is_equal(AREA)
	var land: AreaController = _load(SCENE)
	assert_that(land.player.motor.cell).override_failure_message("he arrives just inside the west gate").is_equal(ARRIVAL)
	assert_that(land.player.motor.facing).is_equal(Vector2.RIGHT)


func test_the_way_back_leads_to_the_villages_east_road() -> void:
	var land: AreaController = _arrive()
	assert_that(land.player.motor.cell).is_equal(ARRIVAL)
	var ways: Array[Node] = land.interactables.get_children().filter(func(child: Node) -> bool: return child is AreaExit)
	assert_int(ways.size()).override_failure_message("one way in, and it is the way back").is_equal(1)
	for cell: Vector2i in WAY_BACK:
		var way: AreaExit = land.exit_at(cell)
		assert_object(way).is_not_null()
		assert_that(way.target_area).is_equal(&"village")
		assert_that(way.target_entry).is_equal(&"east_road")
	assert_int(land.get_node(^"Entries").get_child_count()).is_equal(1)
	assert_str(Steps.walk_until_travel(land, Vector2.LEFT)).is_equal(VILLAGE)
	var village: AreaController = _load(VILLAGE)
	assert_that(village.player.motor.cell).is_equal(VILLAGE_ARRIVAL)
	assert_that(village.player.motor.facing).is_equal(Vector2.LEFT)
	# And he walks on west along the new road to the square's lane: nothing in his way.
	var reached: Dictionary = _reachable(village, VILLAGE_ARRIVAL)
	assert_bool(reached.has(Vector2i(26, 32))).is_true()
	assert_bool(reached.has(Vector2i(23, 20))).override_failure_message("the square").is_true()


func test_a_sign_stands_at_each_end_of_the_way() -> void:
	GameState.update_player(&"village", Vector2i(27, 32))
	var village: AreaController = _load(VILLAGE)
	var east: Signpost = village.interactables.get_node(^"EastSign")
	assert_that(east.cell()).is_equal(VILLAGE_SIGN)
	assert_that(east.dialogue_id).is_equal(&"sign_east_road")
	_stand(village, VILLAGE_SIGN + Vector2i.DOWN, Vector2.UP)
	assert_bool(village.interact()).is_true()
	assert_str(village.hud.dialogue.shown_text()).contains("East: the Ploughlands.")
	assert_str(str(DataRegistry.get_dialogue(&"sign_east_road")["nodes"]["read"]["text"])).is_equal(
		"East: the Ploughlands. Nobody farms them now.\nMind the road after dark.")
	var land: AreaController = _arrive()
	var sign: Signpost = land.interactables.get_node(^"RoadSign")
	assert_that(sign.cell()).is_equal(Vector2i(3, 20))
	assert_that(sign.dialogue_id).is_equal(&"sign_ploughlands")
	_stand(land, Vector2i(3, 21), Vector2.UP)
	assert_bool(land.interact()).is_true()
	assert_str(land.hud.dialogue.shown_text()).contains("THE PLOUGHLANDS.")
	assert_str(land.hud.dialogue.shown_text()).contains("West: Hearthvale.")
	assert_str(str(DataRegistry.get_dialogue(&"sign_ploughlands")["nodes"]["read"]["text"])).is_equal(
		"THE PLOUGHLANDS. The great ploughs stopped in their furrows.\nEast: the road's end.   West: Hearthvale.")


# --- The great hulks --------------------------------------------------------------------

func test_eight_hulks_stand_where_the_plan_set_them_and_fill_their_cells() -> void:
	var land: AreaController = _arrive()
	var hulks: Array[Node] = land.find_children("*", "Node2D", true, false).filter(func(node: Node) -> bool: return node is Hulk)
	assert_int(hulks.size()).is_equal(HULKS.size())
	var filled: Dictionary = {}
	for row: Array in HULKS:
		var hulk: Hulk = land.find_child(row[0], true, false)
		assert_object(hulk).override_failure_message("%s stands" % row[0]).is_not_null()
		assert_that(hulk.look).is_equal(row[1])
		assert_that(hulk.cell()).override_failure_message("%s: the bottom-left cell of its foot" % row[0]).is_equal(row[2])
		assert_bool(HulkArt.is_look(hulk.look)).is_true()
		var cells: Array[Vector2i] = hulk.cells()
		var foot: Vector2i = HulkArt.footprint(hulk.look)
		assert_int(cells.size()).is_equal(foot.x * foot.y)
		for cell: Vector2i in cells:
			assert_bool(land.grid.is_solid(cell)).override_failure_message("%s fills %s" % [row[0], cell]).is_true()
			assert_bool(filled.has(cell)).override_failure_message("no two hulks share %s" % cell).is_false()
			assert_bool(land.zone.has(cell)).is_false()
			filled[cell] = true
		# The picture stands on its foot: its bottom row is the foot's bottom row, and it is
		# centred over the foot.
		var region: Rect2 = HulkArt.region(hulk.look)
		var offset: Vector2 = HulkArt.draw_offset(hulk.look)
		assert_float(offset.y + region.size.y).override_failure_message("%s stands on the bottom of its cell" % row[0]).is_equal(16.0)
		assert_float(offset.x + region.size.x / 2.0).override_failure_message("%s is centred over its foot" % row[0]).is_equal(foot.x * 8.0)
	assert_int(filled.size()).override_failure_message("the plough 16, the wheel 3, six of 2").is_equal(31)
	# The Great Plough stands at the old road's end, its west end beside the road's last cell.
	assert_int(land.height_layer.get_cell_atlas_coords(Vector2i(61, 22)).y).is_equal(GreyboxTiles.ROW_PATH)
	assert_bool(land.grid.is_solid(Vector2i(62, 22))).override_failure_message("a cell to stand in before it").is_false()


func test_a_hulk_hides_nothing_that_matters_and_he_walks_behind_it() -> void:
	var land: AreaController = _arrive()
	for row: Array in HULKS:
		var hulk: Hulk = land.find_child(row[0], true, false)
		assert_bool(hulk.y_sort_enabled or (hulk.get_parent() as Node2D).y_sort_enabled).override_failure_message("%s is sorted with what stands" % row[0]).is_true()
		# Its picture covers no searchable but its own, no way in and no sign.
		var region: Rect2 = HulkArt.region(hulk.look)
		var drawn: Rect2 = Rect2(hulk.position + HulkArt.draw_offset(hulk.look), region.size)
		for child: Node in land.interactables.get_children():
			if child is AreaExit or child is Signpost:
				assert_bool(drawn.intersects(Rect2((child as Node2D).position, Vector2(16, 16)))).override_failure_message("%s covers %s" % [row[0], child.name]).is_false()


func test_five_hulks_are_searched_once_and_never_again() -> void:
	var kind: Dictionary = DataRegistry.get_searchable(&"hulk")
	assert_str(str(kind["name"])).is_equal("great hulk")
	assert_int(int(kind["returns"])).override_failure_message("never worth another look").is_equal(0)
	assert_int(int(kind["picks"])).is_equal(4)
	assert_str(str(kind["look"])).override_failure_message("the hulk itself is its picture").is_equal("")
	var land: AreaController = _arrive()
	var covered: Dictionary = {}
	for row: Array in HULKS:
		for cell: Vector2i in (land.find_child(row[0], true, false) as Hulk).cells():
			covered[cell] = true
	var searched: int = 0
	for row: Array in TO_SEARCH:
		if row[1] != &"hulk":
			continue
		var hulk: Searchable = land.interactables.get_node(NodePath(row[0]))
		assert_bool(hulk.has_picture()).is_false()
		assert_bool(hulk.occupies()).override_failure_message("the map fills its cell").is_false()
		assert_bool(covered.has(hulk.cell())).override_failure_message("%s is a cell of a hulk that stands" % row[0]).is_true()
		assert_bool(land.grid.is_solid(hulk.cell())).is_true()
		var from: Vector2i = _free_side(land, hulk.cell())
		_stand(land, from, Vector2(hulk.cell() - from))
		assert_object(land.usable_in_front()).override_failure_message("%s is faced from %s" % [row[0], from]).is_same(hulk)
		assert_str(hulk.prompt()).is_equal("Search the great hulk")
		assert_bool(land.interact()).is_true()
		assert_str(land.hud.message_text()).starts_with("You search the great hulk: ")
		assert_bool(hulk.is_searched()).is_true()
		searched += 1
	assert_int(searched).is_equal(5)
	for morning: int in 12:
		GameState.start_next_day()
	for row: Array in TO_SEARCH:
		if row[1] == &"hulk":
			assert_bool(GameState.is_searched(AREA, row[2], &"hulk")).override_failure_message("%s stays searched" % row[0]).is_true()


func test_what_a_hulk_gives_is_what_the_engines_were_made_of() -> void:
	var kind: Dictionary = DataRegistry.get_searchable(&"hulk")
	var items: Array[String] = []
	for entry: Dictionary in kind["table"]:
		items.append(str(entry["item"]))
		assert_bool(DataRegistry.get_item(StringName(str(entry["item"]))).is_empty()).is_false()
	assert_array(items).is_equal(["scrap", "wire", "glass", "coal", "copper_ore", "iron_ore"])
	# How many of each, and how often (the weights): mostly scrap, then wire; ore is rare.
	var rows: Array = []
	for entry: Dictionary in kind["table"]:
		var bounds: Vector2i = Scavenge.count_bounds(entry)
		rows.append([str(entry["item"]), bounds.x, bounds.y, int(entry["weight"])])
	assert_array(rows).is_equal([["scrap", 2, 5, 6], ["wire", 1, 3, 4], ["glass", 1, 2, 2], ["coal", 1, 2, 1], ["copper_ore", 1, 2, 1], ["iron_ore", 1, 1, 1]])
	assert_int(int(kind["picks"])).is_equal(4)
	assert_int(int(kind["returns"])).override_failure_message("a hulk is searched once").is_equal(0)
	for item: String in items:
		assert_bool(["food", "weapon", "tool", "quest", "key"].has(str(DataRegistry.get_item(StringName(item))["type"]))).override_failure_message(
			"%s: no food, weapon, tool or quest thing in a hulk" % item).is_false()


# --- What else is there to search -------------------------------------------------------

func test_twenty_two_things_to_search_of_five_kinds() -> void:
	var land: AreaController = _arrive()
	var found: Array[Node] = land.interactables.get_children().filter(func(child: Node) -> bool: return child is Searchable)
	assert_int(found.size()).is_equal(TO_SEARCH.size())
	var kinds: Dictionary = {}
	for row: Array in TO_SEARCH:
		var thing: Searchable = land.interactables.get_node_or_null(NodePath(row[0]))
		assert_object(thing).override_failure_message(row[0]).is_not_null()
		assert_that(thing.kind).override_failure_message(row[0]).is_equal(row[1])
		assert_that(thing.cell()).override_failure_message(row[0]).is_equal(row[2])
		assert_bool(land.zone.has(thing.cell())).override_failure_message("%s is off the zone" % row[0]).is_false()
		kinds[row[1]] = int(kinds.get(row[1], 0)) + 1
		assert_bool(thing.is_searched()).is_false()
	assert_dict(kinds).is_equal({&"trunk": 5, &"husk": 4, &"heap": 6, &"hut": 2, &"hulk": 5})
	# A fallen hut is the map's own ruin, searched where it lies.
	for hut_name: String in ["SearchHut", "SearchHutB"]:
		var hut: Searchable = land.interactables.get_node(NodePath(hut_name))
		assert_bool(hut.has_picture()).is_false()
		assert_bool(land.grid.is_solid(hut.cell())).override_failure_message("%s is a ruin's cell" % hut_name).is_true()


# --- Monsters ---------------------------------------------------------------------------

func test_eleven_monsters_by_day_of_the_three_old_kinds() -> void:
	var land: AreaController = _arrive()
	var enemies: Array[Node] = land.interactables.get_children().filter(func(child: Node) -> bool: return child is Enemy)
	assert_int(enemies.size()).override_failure_message("eleven of the day, six of the night").is_equal(BY_DAY.size() + BY_NIGHT.size())
	for row: Array in BY_DAY:
		var enemy: Enemy = land.interactables.get_node_or_null(NodePath(row[0]))
		assert_object(enemy).override_failure_message(row[0]).is_not_null()
		assert_that(enemy.enemy_id).override_failure_message(row[0]).is_equal(row[1])
		assert_that(GridBody.cell_of(enemy.position)).override_failure_message(row[0]).is_equal(row[2])
		assert_bool(enemy.lying_low).override_failure_message("%s is out by day" % row[0]).is_false()
		assert_object(enemy.brain).is_not_null()
		assert_int(enemy.brain.max_health).override_failure_message("%s is as its data says by day" % row[0]).is_equal(int(DataRegistry.get_enemy(row[1])["health"]))
		assert_bool(land.zone.has(row[2])).override_failure_message("%s stands off the zone" % row[0]).is_false()
		assert_bool(land.grid.is_solid(row[2])).is_false()
		assert_int(absi(row[2].x - ARRIVAL.x) + absi(row[2].y - ARRIVAL.y)).override_failure_message("%s is well away from the way in" % row[0]).is_greater(8)
	for row: Array in BY_NIGHT:
		var enemy: Enemy = land.interactables.get_node_or_null(NodePath(row[0]))
		assert_object(enemy).override_failure_message(row[0]).is_not_null()
		assert_that(enemy.enemy_id).is_equal(row[1])
		assert_that(GridBody.cell_of(enemy.position)).override_failure_message(row[0]).is_equal(row[2])
		assert_bool(enemy.lying_low).override_failure_message("%s lies low by day" % row[0]).is_true()
		assert_bool(enemy.visible).is_false()
		assert_bool(land.zone.has(row[2])).override_failure_message("%s stands off the zone" % row[0]).is_false()
		assert_int(absi(row[2].x - ARRIVAL.x) + absi(row[2].y - ARRIVAL.y)).is_greater(8)
	# No kind of monster that was not in the game before this map.
	for enemy: Node in enemies:
		assert_bool([&"slime", &"bat", &"goblin_archer", &"night_moth", &"night_breaker"].has((enemy as Enemy).enemy_id)).is_true()


func test_at_night_six_more_are_out_and_the_days_are_harder() -> void:
	GameState.set_time(float(GameState.day_clock().in_day("21:30")))
	var land: AreaController = _arrive()
	for row: Array in BY_NIGHT:
		var enemy: Enemy = land.interactables.get_node(NodePath(row[0]))
		var data: Dictionary = DataRegistry.get_enemy(row[1])
		assert_bool(enemy.lying_low).override_failure_message("%s is out" % row[0]).is_false()
		assert_bool(enemy.visible).is_true()
		assert_int(enemy.brain.max_health).override_failure_message("the night's own are as their data says").is_equal(int(data["health"]))
		assert_bool(enemy.shows_in_the_dark()).is_true()
	var slime: Enemy = land.interactables.get_node(^"SlimeA")
	assert_int(slime.brain.max_health).override_failure_message("the day's monsters are stronger at night, as on every map").is_greater(int(DataRegistry.get_enemy(&"slime")["health"]))


# --- Dead lamps and dead engines --------------------------------------------------------

func test_its_eight_lamp_posts_are_dead_and_give_no_light() -> void:
	GameState.set_time(float(GameState.day_clock().in_day("23:00")))
	var land: AreaController = _arrive()
	var decor: TileMapLayer = land.get_node(^"Decor")
	assert_bool(land.lamps_burn_here()).is_false()
	assert_int(land.dead_lamps).is_equal(LAMPS.size())
	var dead: Array[Vector2i] = decor.get_used_cells_by_id(GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(GreyboxTiles.LAMP_DEAD))
	dead.sort()
	var wanted: Array[Vector2i] = LAMPS.duplicate()
	wanted.sort()
	assert_array(dead).is_equal(wanted)
	assert_int(decor.get_used_cells_by_id(GreyboxTiles.SOURCE_ID, GreyboxTiles.coords(GreyboxTiles.LAMP_LIT)).size()).is_equal(0)
	assert_array(land.glows_now().filter(func(glow: Dictionary) -> bool: return glow["color"] == Ambience.LAMP)).override_failure_message("no lamp gives light").is_empty()
	for cell: Vector2i in LAMPS:
		assert_bool(land.grid.is_solid(cell)).is_true()
		assert_bool(land.zone.has(cell)).is_false()


func test_six_dead_watch_engines_stand_the_watch_line_and_the_lookout() -> void:
	var land: AreaController = _arrive()
	var engines: Array[Vector2i] = []
	engines.assign(land.scenery.engines.keys())
	engines.sort()
	var wanted: Array[Vector2i] = ENGINES.duplicate()
	wanted.sort()
	assert_array(engines).is_equal(wanted)
	for cell: Vector2i in ENGINES:
		assert_bool(land.grid.is_solid(cell)).override_failure_message("an engine fills its cell at %s" % cell).is_true()
	# Five in a line down the east edge, nine rows apart.
	for index: int in 5:
		assert_that(ENGINES[index]).is_equal(Vector2i(77, 5 + index * 9))
	assert_int(land.grid.height_at(ENGINES[5])).override_failure_message("the sixth keeps watch from the Lookout").is_equal(1)


# --- The scavenged weapons (N9) -----------------------------------------------------------

func test_three_scavenged_weapons_and_a_dozen_arrows_lie_where_the_plan_set_them() -> void:
	var land: AreaController = _arrive()
	var pickups: Array[Node] = land.interactables.get_children().filter(func(child: Node) -> bool: return child is ItemPickup)
	assert_int(pickups.size()).is_equal(LYING.size())
	var reached: Dictionary = _reachable(land, ARRIVAL)
	var zone: Zone = land.zone
	var paths: Dictionary = _cells_of(ROAD)
	paths.merge(_cells_of(TRACKS))
	var decor: TileMapLayer = land.get_node(^"Decor")
	for row: Array in LYING:
		var pickup: ItemPickup = land.interactables.get_node(NodePath(str(row[0])))
		var cell: Vector2i = row[4]
		assert_that(pickup.item_id).override_failure_message("%s" % row[0]).is_equal(row[1])
		assert_int(pickup.count).override_failure_message("%s: how many" % row[0]).is_equal(int(row[2]))
		assert_that(pickup.taken_flag).is_equal(row[3])
		assert_that(pickup.cell()).override_failure_message("%s: its cell" % row[0]).is_equal(cell)
		assert_bool(pickup.taken()).override_failure_message("a new game finds it lying").is_false()
		assert_bool(DataRegistry.get_item(pickup.item_id).is_empty()).is_false()
		# Open ground he walks to, off the zone and a cell clear of it, off the road and the
		# tracks, with nothing else in its cell: it is never in the way and nothing is built on it.
		assert_bool(land.grid.is_solid(cell)).override_failure_message("%s lies on open ground" % row[0]).is_false()
		assert_bool(land.terrain.is_occupied(cell)).is_false()
		assert_bool(reached.has(cell)).override_failure_message("%s is walked to from the way in" % row[0]).is_true()
		assert_bool(paths.has(cell)).override_failure_message("%s lies off the road and the tracks" % row[0]).is_false()
		assert_int(decor.get_cell_source_id(cell)).override_failure_message("%s: nothing drawn under it" % row[0]).is_equal(-1)
		for dy: int in [-1, 0, 1]:
			for dx: int in [-1, 0, 1]:
				assert_bool(zone.has(cell + Vector2i(dx, dy))).override_failure_message("%s is a cell clear of the zone" % row[0]).is_false()
		for child: Node in land.interactables.get_children():
			if child != pickup and child is Node2D and not child is Enemy:
				assert_bool(PlayerMotor.cell_of((child as Node2D).position + Vector2(0.5, 0.5)) == cell).override_failure_message("%s shares its cell with %s" % [row[0], child.name]).is_false()
		# No hulk's picture covers it.
		for hulk_row: Array in HULKS:
			var hulk: Hulk = land.find_child(hulk_row[0], true, false)
			var drawn: Rect2 = Rect2(hulk.position + HulkArt.draw_offset(hulk.look), HulkArt.region(hulk.look).size)
			assert_bool(drawn.intersects(Rect2(pickup.position, Vector2(16, 16)))).override_failure_message("%s hides %s" % [hulk_row[0], row[0]]).is_false()
	# Each by its landmark: the blade before the Great Plough's nose, the pike in the breaking
	# yard, the bow and its arrows on the Lookout by the dead watch engine.
	assert_bool(land.terrain.is_occupied(Vector2i(63, 21)) or land.grid.is_solid(Vector2i(63, 21))).override_failure_message("the Great Plough's nose is the cell south-east of the blade").is_true()
	assert_that((land.interactables.get_node(^"PloughBlade") as ItemPickup).cell() + Vector2i(1, 1)).is_equal(Vector2i(63, 21))
	assert_bool(land.grid.is_solid(Vector2i(62, 22))).override_failure_message("the cell to stand in to search the plough stays free").is_false()
	assert_bool(YARD.has_point((land.interactables.get_node(^"HarrowPike") as ItemPickup).cell())).override_failure_message("the pike lies in the breaking yard").is_true()
	for cell: Vector2i in [Vector2i(40, 10), Vector2i(42, 10)]:
		assert_bool(RISE.has_point(cell)).is_true()
		assert_int(land.grid.height_at(cell)).override_failure_message("up on the Lookout").is_greater(0)
		assert_int(maxi(absi(cell.x - ENGINES[5].x), absi(cell.y - ENGINES[5].y))).override_failure_message("beside the dead watch engine").is_equal(1)


func test_each_is_taken_once_goes_in_its_slot_and_never_lies_there_again() -> void:
	GameState.add_item(&"wooden_sword")
	var land: AreaController = _arrive()
	for row: Array in LYING:
		var pickup: ItemPickup = land.interactables.get_node(NodePath(str(row[0])))
		land.player.motor.place(pickup.cell())
		land.player.sync_from_motor()
		assert_that(land.pickup_to_take()).is_equal(pickup)
		assert_bool(land.interact()).override_failure_message("%s is taken" % row[0]).is_true()
		assert_int(GameState.item_count(row[1])).is_equal(int(row[2]))
		assert_bool(bool(GameState.get_flag(row[3]))).is_true()
		assert_str(land.hud.message_text()).is_equal("You pick up the %s." % DataRegistry.get_item(row[1])["name"])
		assert_bool(pickup.taken()).is_true()
		assert_bool(pickup.covers(pickup.cell())).override_failure_message("nothing left to stand on").is_false()
		for i: int in 80:
			land.player.motor.step(Vector2.ZERO, FRAME)
			land._process(FRAME)
		assert_bool(land.interact() and GameState.item_count(row[1]) > int(row[2])).override_failure_message("%s is not taken twice" % row[0]).is_false()
	var shown: Array = []
	for entry: Dictionary in GameState.hand_entries():
		shown.append(str(entry.get("id", "")))
	assert_array(shown).override_failure_message("each weapon in a slot of its own, in the order taken").is_equal(["wooden_sword", "plough_blade", "harrow_pike", "spring_bow"])
	assert_bool(GameState.is_out_of_ammo(&"spring_bow")).override_failure_message("the arrows beside it are its own").is_false()
	# Come back another day: none of them lies there.
	GameState.start_next_day()
	land = _arrive()
	for row: Array in LYING:
		var pickup: ItemPickup = land.interactables.get_node(NodePath(str(row[0])))
		assert_bool(pickup.taken()).override_failure_message("%s is gone for good" % row[0]).is_true()
		land.player.motor.place(pickup.cell())
		land.player.sync_from_motor()
		assert_object(land.pickup_to_take()).is_null()
	assert_int(GameState.item_count(&"shard_arrow")).is_equal(12)


# --- Nobody lives here ------------------------------------------------------------------

func test_it_has_no_forage_chests_or_creatures_of_the_cosy_game_and_only_the_gleaners_live_here() -> void:
	var land: AreaController = _arrive()
	for child: Node in land.interactables.get_children():
		if child is Villager:
			assert_bool(["GleanerMaud", "Nell"].has(String(child.name))).override_failure_message("%s: only the two gleaners camp here" % child.name).is_true()
		assert_bool(child is ForageSpot).override_failure_message("%s: nothing grows to gather" % child.name).is_false()
		assert_bool(child is Chest).override_failure_message("%s: no chest" % child.name).is_false()
		assert_bool(child is Critter).override_failure_message("%s: no creatures" % child.name).is_false()
		assert_bool(child is DungeonDoor or child is HeartPiece).override_failure_message("%s: nothing of the story's" % child.name).is_false()
		# The only things lying here are the scavenged weapons (N9), which no quest names.
		if child is ItemPickup:
			assert_bool(LYING.any(func(row: Array) -> bool: return str(row[0]) == String(child.name))).override_failure_message("%s: only the scavenged weapons lie here" % child.name).is_true()
	assert_object(land.plot).override_failure_message("no plot to farm").is_null()
	assert_object(land.animals).is_null()
	# Since N10 the story sends him here (the main quest's "road" step, and Oda's eggs), and the
	# gleaners speak of it; no quest asks for anything the map alone holds but a meeting.
	var named: Array = []
	for quest: Dictionary in DataRegistry.entries(&"quests"):
		if JSON.stringify(quest).to_lower().contains("ploughlands"):
			named.append(str(quest["id"]))
	assert_array(named).override_failure_message("the quests that name this map").is_equal(["a_place_of_your_own", "eggs_for_tilda"])


func test_its_scrub_thorn_rubble_and_timber() -> void:
	var land: AreaController = _arrive()
	var counts: Dictionary = {}
	for thing: Node2D in land.debris():
		var kind: String = String(thing.get(&"breakable_id")) if thing is Breakable else "rock"
		counts[kind] = int(counts.get(kind, 0)) + 1
	assert_dict(counts).override_failure_message("cleared for good: 18 scrub, 9 thorn, 12 rubble").is_equal({"weeds": 18, "bush": 9, "rock": 12})
	var timber: int = 0
	var pots: int = 0
	for child: Node in land.interactables.get_children():
		if child is Breakable and not (child as Breakable).is_for_good():
			if (child as Breakable).breakable_id == &"pot":
				pots += 1
			else:
				timber += 1
				assert_bool(land.zone.has((child as Breakable).cell())).override_failure_message("timber comes back, so it is off the zone").is_false()
	assert_int(timber).is_equal(9)
	assert_int(pots).is_equal(2)


# --- Digging and a camp there -----------------------------------------------------------

func test_he_digs_its_zone_with_the_shovel() -> void:
	GameState.add_item(&"shovel")
	GameState.equip(&"shovel")
	GameState.update_player(AREA, START)
	var land: AreaController = _load(SCENE)
	assert_bool(land.zone.has(START + Vector2i.RIGHT)).is_true()
	_stand(land, START, Vector2.RIGHT)
	assert_bool(land.use_item()).is_true()
	assert_bool(GameState.is_dug(AREA, START + Vector2i.RIGHT)).is_true()
	assert_bool(GameState.land_of(AREA).is_dug(START + Vector2i.RIGHT)).is_true()
	# The road is kept clear, here as anywhere.
	_finish(land)
	_stand(land, Vector2i(8, 23), Vector2.UP)
	var energy: float = GameState.energy
	land.use_item()
	assert_bool(GameState.is_dug(AREA, Vector2i(8, 22))).override_failure_message("no digging the road").is_false()
	assert_float(GameState.energy).override_failure_message("a refusal costs nothing").is_equal(energy)


func test_he_builds_a_camp_on_its_zone_and_nowhere_else_on_it() -> void:
	for item: Array in [[&"clay_wall", 4], [&"field_chest", 1], [&"watch_fire", 1]]:
		GameState.add_item(item[0], item[1])
	GameState.update_player(AREA, START)
	var land: AreaController = _load(SCENE)
	await await_idle_frame()
	assert_bool(land.open_build()).override_failure_message("B opens build mode here").is_true()
	_choose(land, &"clay_wall")
	land.build.point_at(START + Vector2i(1, -1))
	assert_str(land.build.why_not()).is_equal("")
	assert_bool(land.build.set_down()).is_true()
	assert_that(GameState.land_of(AREA).standing_at(START + Vector2i(1, -1))).is_equal(&"clay_wall")
	assert_bool(land.terrain.is_occupied(START + Vector2i(1, -1))).override_failure_message("it blocks at once").is_true()
	# Off the zone: the road, and the ground kept clear round the way in.
	for kept: Vector2i in [Vector2i(8, 22), Vector2i(3, 23)]:
		land.build.point_at(kept)
		assert_str(land.build.why_not()).override_failure_message("%s is kept clear" % kept).is_not_equal("")
		assert_bool(land.build.set_down()).is_false()
	_choose(land, &"field_chest")
	land.build.point_at(START + Vector2i(2, 0))
	assert_bool(land.build.set_down()).is_true()
	assert_str(GameState.store_put(&"clay_wall", GameState.chest_key(AREA, START + Vector2i(2, 0)))).is_equal("")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_dict()))
	assert_int(int(saved["version"])).is_equal(7)
	assert_bool((saved["land"] as Dictionary).has("ploughlands")).override_failure_message("the map keeps a land of its own in the save").is_true()
	assert_dict(saved["land"]["ploughlands"]["standing"]).is_equal({"9,25": {"item": "clay_wall"}, "10,26": {"item": "field_chest"}})
	GameState.clear()
	GameState.from_dict(saved)
	assert_that(GameState.land_of(AREA).standing_at(START + Vector2i(1, -1))).is_equal(&"clay_wall")
	assert_int(GameState.store(GameState.chest_key(AREA, START + Vector2i(2, 0))).count_of("clay_wall")).is_equal(3)


func test_it_holds_a_thousand_things_and_says_so() -> void:
	var most: int = GameState.most_things(AREA)
	assert_int(most).override_failure_message("twice an old map's five hundred").is_equal(1000)
	# Filled by the land's own call, off where the camp will be: one short of all it holds.
	var land_kept: Land = GameState.land_of(AREA)
	for index: int in most - 1:
		land_kept.set_down(Vector2i(index % 80, 30 + index / 80), Placement.LYING, &"dirt_path")
	assert_int(land_kept.placed_count()).is_equal(999)
	assert_bool(GameState.is_land_full(AREA)).override_failure_message("999 is not full").is_false()
	GameState.add_item(&"clay_wall", 3)
	GameState.update_player(AREA, START)
	var land: AreaController = _load(SCENE)
	await await_idle_frame()
	land.open_build()
	_choose(land, &"clay_wall")
	land.build.point_at(START + Vector2i(1, 0))
	assert_str(land.build.why_not()).is_equal("")
	assert_bool(land.build.set_down()).override_failure_message("the thousandth").is_true()
	assert_bool(GameState.is_land_full(AREA)).is_true()
	land.build.point_at(START + Vector2i(2, 0))
	assert_str(land.build.why_not()).is_equal(Placement.FULL_WORDS)
	assert_bool(land.build.set_down()).is_false()
	assert_bool(GameState.set_down(AREA, START + Vector2i(2, 0), &"clay_wall")).is_false()
	assert_int(GameState.item_count(&"clay_wall")).is_equal(2)
	assert_bool(GameState.is_land_full(&"south_field")).override_failure_message("a map's own count").is_false()
	# An old map is full at its own five hundred, whatever this one holds.
	var south: Land = GameState.land_of(&"south_field")
	for index: int in 500:
		south.set_down(Vector2i(index % 40, 10 + index / 40), Placement.LYING, &"dirt_path")
	assert_bool(GameState.is_land_full(&"south_field")).is_true()


func test_the_camps_tip_holds_here_too() -> void:
	var tip: Dictionary = {}
	for entry: Dictionary in DataRegistry.entries(&"tips"):
		if str(entry["id"]) == "the_camp":
			tip = entry
	GameState.add_item(&"clay_wall", 1)
	GameState.update_player(AREA, START)
	var land: AreaController = _load(SCENE)
	assert_bool(Tips.holds(tip, land.tip_context())).is_true()


# --- Helpers ----------------------------------------------------------------------------

func _arrive() -> AreaController:
	GameState.go_to(AREA, &"west_road")
	return _load(SCENE)


func _load(path: String) -> AreaController:
	_area = Steps.load_area(path, _area)
	return _area


func _stand(area: AreaController, cell: Vector2i, way: Vector2) -> void:
	area.player.motor.place(cell)
	area.player.face(way)
	area.player.sync_from_motor()


func _finish(area: AreaController) -> void:
	for frame: int in 40:
		area.player.motor.step(Vector2.ZERO, FRAME)
	area.player.sync_from_motor()


func _choose(area: AreaController, id: StringName) -> void:
	for step: int in area.build.entries().size():
		if area.build.chosen == id:
			break
		area.build.step(1)
	assert_that(area.build.chosen).override_failure_message("%s is on the bar" % id).is_equal(id)


func _cells_of(rects: Array[Rect2i]) -> Dictionary:
	var out: Dictionary = {}
	for rect: Rect2i in rects:
		for y: int in range(rect.position.y, rect.end.y):
			for x: int in range(rect.position.x, rect.end.x):
				out[Vector2i(x, y)] = true
	return out


func _free_side(area: AreaController, cell: Vector2i) -> Vector2i:
	for side: Vector2i in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
		var from: Vector2i = cell + side
		if area.grid.in_bounds(from) and not area.grid.is_solid(from) and not area.terrain.is_occupied(from):
			return from
	fail("no free cell beside %s" % cell)
	return cell


func _beside(reachable: Dictionary, cell: Vector2i) -> bool:
	if reachable.has(cell):
		return true
	for side: Vector2i in SIDES:
		if reachable.has(cell + side):
			return true
	return false


func _reachable(area: AreaController, start: Vector2i) -> Dictionary:
	var seen: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for side: Vector2i in SIDES:
			var next: Vector2i = cell + side
			if not seen.has(next) and area.terrain.check_move(cell, next).is_allowed():
				seen[next] = true
				queue.append(next)
	return seen
