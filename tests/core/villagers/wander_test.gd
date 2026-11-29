extends GdUnitTestSuite
## Wander: a villager out of doors keeps to their patch, walks a cell at a time, claims the next
## cell before entering it and frees the last after, never steps into a blocked cell, finishes a
## step before holding still, rests in a cell, faces the way they walk and turns to whoever spoke
## to them, and walks the same for the same seed. The patch: within reach, joined, and only where
## the area lets them step.

const FRAME: float = 1.0 / 60.0
const HOME: Vector2i = Vector2i(5, 5)


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## A square patch of open ground round HOME, `reach` each way.
func _square(reach: int) -> Array[Vector2i]:
	return Wander.patch(HOME, reach, func(_from: Vector2i, _to: Vector2i) -> bool: return true)


func _never(_cell: Vector2i) -> bool:
	return false


func test_the_patch_is_within_reach_and_only_where_the_area_lets_them_step() -> void:
	assert_int(_square(3).size()).is_equal(49)
	# A wall down column 7, and a doorstep at (4, 4): the far side of the wall can't be reached.
	var can_step: Callable = func(_from: Vector2i, to: Vector2i) -> bool: return to.x != 7 and to != Vector2i(4, 4)
	var patch: Array[Vector2i] = Wander.patch(HOME, 3, can_step)
	for cell: Vector2i in patch:
		assert_bool(absi(cell.x - HOME.x) <= 3 and absi(cell.y - HOME.y) <= 3).is_true()
		assert_bool(cell.x >= 7).override_failure_message("past the wall at %s" % cell).is_false()
	assert_bool(patch.has(Vector2i(4, 4))).is_false()
	assert_bool(patch.has(HOME)).is_true()
	# Nowhere to step: home alone.
	assert_array(Wander.patch(HOME, 3, func(_from: Vector2i, _to: Vector2i) -> bool: return false)).is_equal([HOME])


func test_they_wait_first_then_walk_about_their_patch_and_never_leave_it() -> void:
	var cells: Array[Vector2i] = _square(3)
	var wander: Wander = Wander.new(HOME, cells, _rng(3))
	assert_that(wander.cell()).is_equal(HOME)
	assert_that(wander.position).is_equal(Vector2(80, 80))
	for i: int in roundi(Wander.PAUSE_MIN / FRAME) - 2:
		wander.step(FRAME, _never, false)
	assert_bool(wander.is_walking()).override_failure_message("waits before the first walk").is_false()
	assert_that(wander.cell()).is_equal(HOME)
	var visited: Dictionary = {}
	for i: int in roundi(120.0 / FRAME):
		wander.step(FRAME, _never, false)
		for held: Vector2i in wander.held_cells():
			assert_bool(cells.has(held)).override_failure_message("left the patch at %s" % held).is_true()
		visited[wander.cell()] = true
	assert_int(visited.size()).override_failure_message("gets about").is_greater(5)


func test_a_step_claims_the_next_cell_first_and_frees_the_last_after() -> void:
	var wander: Wander = Wander.new(HOME, _square(3), _rng(1))
	var changed: bool = false
	while not changed:
		changed = wander.step(FRAME, _never, false)
	assert_bool(wander.is_walking()).is_true()
	var held: Array[Vector2i] = wander.held_cells()
	assert_int(held.size()).is_equal(2)
	assert_that(held[0]).is_equal(HOME)
	var next: Vector2i = held[1]
	assert_int((next - HOME).length_squared()).override_failure_message("one cell, not slantwise").is_equal(1)
	assert_that(wander.facing).override_failure_message("faces the way they step").is_equal(next - HOME)
	# Two thirds of a second a cell.
	var frames: int = 0
	while wander.held_cells().has(HOME):
		wander.step(FRAME, _never, false)
		frames += 1
	assert_int(frames).is_between(38, 42)
	assert_that(wander.cell()).is_equal(next)


func test_they_never_step_into_a_blocked_cell() -> void:
	var cells: Array[Vector2i] = _square(3)
	var blocked_cells: Array[Vector2i] = [HOME + Vector2i.RIGHT, HOME + Vector2i.UP, Vector2i(3, 6)]
	var blocked: Callable = func(cell: Vector2i) -> bool: return blocked_cells.has(cell)
	var wander: Wander = Wander.new(HOME, cells, _rng(8))
	for i: int in roundi(120.0 / FRAME):
		wander.step(FRAME, blocked, false)
		for held: Vector2i in wander.held_cells():
			assert_bool(blocked_cells.has(held)).override_failure_message("stepped into %s" % held).is_false()


func test_held_they_finish_the_step_and_stand_in_a_cell() -> void:
	var wander: Wander = Wander.new(HOME, _square(3), _rng(2))
	while not wander.is_walking():
		wander.step(FRAME, _never, false)
	wander.step(FRAME, _never, false)
	for i: int in roundi(10.0 / FRAME):
		wander.step(FRAME, _never, true)
	assert_bool(wander.is_walking()).is_false()
	assert_int(wander.held_cells().size()).is_equal(1)
	assert_that(wander.position).override_failure_message("rests on a cell").is_equal(Vector2(wander.cell() * 16))
	var stood: Vector2i = wander.cell()
	for i: int in roundi(20.0 / FRAME):
		wander.step(FRAME, _never, true)
	assert_that(wander.cell()).override_failure_message("stands while held").is_equal(stood)


func test_they_go_round_a_blocked_cell_by_their_patch() -> void:
	# A corridor that bends: home (5, 5), then (6, 5), (6, 6), (6, 7). The only way is round.
	var corridor: Array[Vector2i] = [HOME, Vector2i(6, 5), Vector2i(6, 6), Vector2i(6, 7)]
	var can_step: Callable = func(_from: Vector2i, to: Vector2i) -> bool: return corridor.has(to)
	var cells: Array[Vector2i] = Wander.patch(HOME, 3, can_step)
	assert_array(cells).contains_exactly_in_any_order(corridor)
	var wander: Wander = Wander.new(HOME, cells, _rng(4))
	var reached: bool = false
	for i: int in roundi(120.0 / FRAME):
		wander.step(FRAME, _never, false)
		var cell: Vector2i = wander.cell()
		assert_bool(corridor.has(cell)).is_true()
		reached = reached or cell == Vector2i(6, 7)
	assert_bool(reached).override_failure_message("walks to the corridor's end").is_true()


func test_spoken_to_they_turn_to_the_speaker_and_wait_a_while() -> void:
	var wander: Wander = Wander.new(HOME, _square(3), _rng(6))
	wander.face_toward(HOME + Vector2i(0, -1))
	assert_that(wander.facing).is_equal(Vector2i.UP)
	wander.face_toward(HOME + Vector2i(1, 0))
	assert_that(wander.facing).is_equal(Vector2i.RIGHT)
	assert_bool(wander.is_turned()).is_true()
	for i: int in roundi((Wander.TURNED_FOR + Wander.PAUSE_MIN - 0.1) / FRAME):
		wander.step(FRAME, _never, false)
	assert_bool(wander.is_walking()).override_failure_message("waits turned, then pauses").is_false()
	assert_that(wander.cell()).is_equal(HOME)


func test_reset_puts_them_back_where_the_scene_stands_them() -> void:
	var wander: Wander = Wander.new(HOME, _square(3), _rng(5))
	for i: int in roundi(30.0 / FRAME):
		wander.step(FRAME, _never, false)
	wander.reset()
	assert_that(wander.cell()).is_equal(HOME)
	assert_array(wander.held_cells()).is_equal([HOME])
	assert_that(wander.facing).is_equal(Vector2i.DOWN)
	assert_that(wander.position).is_equal(Vector2(80, 80))


func test_the_same_seed_walks_the_same_way() -> void:
	var a: Wander = Wander.new(HOME, _square(3), _rng(11))
	var b: Wander = Wander.new(HOME, _square(3), _rng(11))
	for i: int in roundi(60.0 / FRAME):
		a.step(FRAME, _never, false)
		b.step(FRAME, _never, false)
		assert_that(a.position).is_equal(b.position)
