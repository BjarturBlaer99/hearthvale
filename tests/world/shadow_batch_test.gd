extends GdUnitTestSuite
## The overgrowth's shadows drawn together (the polish plan, step B2): one node draws the soft
## shadow of every breakable and rock below the first row, ring for ring as each drew its own,
## and they draw only their pictures. They are not asked anything each frame until a blow
## shakes them, and a struck weed or rock still shakes and flashes.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const HOMESTEAD: String = "res://world/areas/homestead/homestead.tscn"
const TEST_SLOT: int = 953
## A stump and a rock of the homestead that stand alone (CLAUDE.md).
const STUMP: Vector2i = Vector2i(24, 2)
const ROCK: Vector2i = Vector2i(3, 4)

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	Quests.refresh()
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


func test_the_batch_carries_the_shadows_of_everything_below_the_first_row() -> void:
	var farm: AreaController = _farm()
	var batch: ShadowBatch = farm.shadow_batch
	assert_object(batch).is_not_null()
	# The last of the area's children, at y 0.
	assert_int(batch.get_index()).is_equal(farm.get_child_count() - 1)
	assert_float(batch.position.y).is_equal(0.0)
	var count: int = 0
	for child: Node in farm.interactables.get_children():
		if child is Breakable or child is Rock:
			var thing: Node2D = child as Node2D
			var carried: bool = thing.position.y > 0.0
			assert_bool(batch.carried.has(thing)).override_failure_message(str(thing.name)).is_equal(carried)
			assert_bool(thing.get(&"shadow_batch") != null).is_equal(carried)
			count += 1 if carried else 0
	assert_int(count).is_greater(150)
	# In the order the engine draws them: by y, then by their place among their siblings.
	for i: int in range(1, batch.carried.size()):
		var a: Node2D = batch.carried[i - 1]
		var b: Node2D = batch.carried[i]
		assert_bool(a.position.y < b.position.y or (a.position.y == b.position.y and a.get_index() < b.get_index())).is_true()


func test_each_shadow_is_its_rings_as_drawn_before_where_it_stands() -> void:
	var farm: AreaController = _farm()
	var batch: ShadowBatch = farm.shadow_batch
	var made: Array = batch.triangles()
	var points: PackedVector2Array = made[0]
	var colours: PackedColorArray = made[1]
	var shadowed: int = 0
	for thing: Node2D in batch.carried:
		if not thing.call(&"shadow").is_empty() and thing.is_visible_in_tree():
			shadowed += 1
	# Two rings a shadow, each a fan of POINTS - 2 triangles.
	var per_ring: int = (SoftShadow.POINTS - 2) * 3
	assert_int(points.size()).is_equal(shadowed * 2 * per_ring)
	assert_int(colours.size()).is_equal(points.size())
	# The first shadow, ring for ring: its outline where it stands, in its colour.
	var first: Node2D = null
	for thing: Node2D in batch.carried:
		if not thing.call(&"shadow").is_empty() and thing.is_visible_in_tree():
			first = thing
			break
	var shadow: Array = first.call(&"shadow")
	var rings: Array = SoftShadow.rings(shadow[1], shadow[2])
	for r: int in 2:
		var outline: PackedVector2Array = SoftShadow.outline(shadow[0], rings[r][0])
		var corners: Dictionary = {}
		for i: int in per_ring:
			corners[points[r * per_ring + i]] = true
			assert_that(colours[r * per_ring + i]).is_equal(Color(SoftShadow.COLOR, float(rings[r][1])))
		assert_int(corners.size()).is_equal(SoftShadow.POINTS)
		for corner: Vector2 in outline:
			assert_bool(corners.has(corner + first.position)).is_true()


func test_still_things_are_not_asked_each_frame_until_a_blow_shakes_them() -> void:
	var farm: AreaController = _farm()
	var stump: Breakable = farm.debris_at(STUMP) as Breakable
	var rock: Rock = farm.debris_at(ROCK) as Rock
	for child: Node in farm.interactables.get_children():
		if child is Breakable or child is Rock:
			assert_bool(child.is_processing()).override_failure_message(str(child.name)).is_false()
	# A blow that doesn't break them: they shake and flash, and are asked each frame.
	assert_bool(stump.strike(&"axe")).is_false()
	assert_bool(rock.strike()).is_false()
	for thing: Node in [stump, rock]:
		assert_bool(thing.is_processing()).is_true()
		assert_bool(thing.call(&"is_flashing")).is_true()
	# Once the shudder is over they are still again.
	for i: int in 20:
		stump._process(1.0 / 60.0)
		rock._process(1.0 / 60.0)
	for thing: Node in [stump, rock]:
		assert_bool(thing.call(&"is_flashing")).is_false()
		assert_bool(thing.is_processing()).is_false()


func test_a_thing_cleared_takes_its_shadow_away() -> void:
	var farm: AreaController = _farm()
	var batch: ShadowBatch = farm.shadow_batch
	var rock: Rock = farm.debris_at(ROCK) as Rock
	var before: int = (batch.triangles()[0] as PackedVector2Array).size()
	assert_array(rock.shadow()).is_not_empty()
	while not rock.strike():
		pass
	assert_array(rock.shadow()).is_empty()
	assert_int((batch.triangles()[0] as PackedVector2Array).size()).is_equal(before - 2 * (SoftShadow.POINTS - 2) * 3)


func _farm() -> AreaController:
	GameState.update_player(&"homestead", Vector2i(30, 13))
	_area = Steps.load_area(HOMESTEAD, _area)
	return _area as AreaController
