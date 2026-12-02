extends GdUnitTestSuite
## The Cragboar's brain (the quarry charger plan's step 1), on tiny grids: it idles and wanders
## near home, notices the hero within sight, walks to share his row or column along the
## shorter way, winds up only when he is in line and within reach, the aim fixed as the wind-up
## begins, then rushes along a row or column at its rush speed, no further than its cells.
## Anything that stops it short dazes it; reaching him, or running its full length, ends in a
## skid. Blows land only while it skids or is dazed, and keep it there. The shield dazes it
## only while it rushes.

const FRAME: float = 1.0 / 60.0
const BOAR: Dictionary = {"behaviour": "charger", "health": 6, "speed": 26, "sight": 96,
	"charge": {"reach": 80, "lane": 8, "windup": 0.7, "rush_speed": 150, "rush_cells": 6,
		"touch": 10, "daze": 1.6, "recover": 0.8, "recover_hit": 0.6, "rest": 0.8}}
const FAR_AWAY: Vector2 = Vector2(5000, 5000)
## What the two swords deal (data/items).
const WOODEN: int = 2
const IRON: int = 3
## How often the hero can slash (s): a press within the slash makes a heavy blow instead.
const SLASH: float = 0.5


func test_the_charger_behaviour_has_a_brain_with_its_numbers_from_data() -> void:
	var brain: ChargerBrain = _boar(_open(16), Vector2i(8, 8))
	assert_object(brain).is_not_null()
	assert_bool(EnemyBrains.has("charger")).is_true()
	assert_bool(brain.body.flying).override_failure_message("it walks: walls, rocks, ledges and pits stop it").is_false()
	assert_bool(brain.body.allow_drops).is_false()
	assert_float(brain.reach).is_equal(80.0)
	assert_float(brain.lane).is_equal(8.0)
	assert_float(brain.windup_time).is_equal(0.7)
	assert_float(brain.rush_speed).is_equal(150.0)
	assert_int(brain.rush_cells).is_equal(6)
	assert_float(brain.touch).is_equal(10.0)
	assert_float(brain.daze_time).is_equal(1.6)
	assert_float(brain.recover_time).is_equal(0.8)
	assert_float(brain.recover_hit_time).is_equal(0.6)
	assert_float(brain.rest_time).is_equal(0.8)
	assert_int(brain.max_health).is_equal(6)


func test_every_number_falls_back_when_the_data_names_none() -> void:
	var brain: ChargerBrain = _boar(_open(16), Vector2i(8, 8), {"behaviour": "charger", "health": 6, "speed": 26})
	assert_float(brain.reach).is_equal(float(ChargerBrain.DEFAULTS["reach"]))
	assert_float(brain.lane).is_equal(float(ChargerBrain.DEFAULTS["lane"]))
	assert_float(brain.windup_time).is_equal(float(ChargerBrain.DEFAULTS["windup"]))
	assert_float(brain.rush_speed).is_equal(float(ChargerBrain.DEFAULTS["rush_speed"]))
	assert_int(brain.rush_cells).is_equal(int(ChargerBrain.DEFAULTS["rush_cells"]))
	assert_float(brain.touch).is_equal(float(ChargerBrain.DEFAULTS["touch"]))
	assert_float(brain.daze_time).is_equal(float(ChargerBrain.DEFAULTS["daze"]))
	assert_float(brain.recover_time).is_equal(float(ChargerBrain.DEFAULTS["recover"]))
	assert_float(brain.recover_hit_time).is_equal(float(ChargerBrain.DEFAULTS["recover_hit"]))
	assert_float(brain.rest_time).is_equal(float(ChargerBrain.DEFAULTS["rest"]))
	# The cragboar's own file gives the plan's numbers, every one of them.
	var data: Dictionary = DataRegistry.get_enemy(&"cragboar")
	for number: String in ChargerBrain.DEFAULTS:
		assert_float(float(data["charge"][number])).override_failure_message(number).is_equal(float(ChargerBrain.DEFAULTS[number]))


func test_it_idles_and_wanders_near_home_until_it_notices_him() -> void:
	var brain: ChargerBrain = _boar(_open(30), Vector2i(15, 15))
	var seen: Dictionary = {}
	brain.state_changed.connect(func(state: StringName) -> void: seen[state] = true)
	for i: int in roundi(12.0 / FRAME):
		brain.step(FAR_AWAY, FRAME)
		assert_float(brain.body.position.distance_to(brain.home)).override_failure_message("it keeps near home").is_less(EnemyBrain.LEASH + 24.0)
	assert_bool(seen.has(EnemyBrain.WANDER)).override_failure_message("it wanders now and then").is_true()
	assert_bool(seen.has(EnemyBrain.CHASE)).is_false()
	# Just past its sight: nothing. Inside it: it comes.
	brain.change_state(EnemyBrain.IDLE)
	var at: Vector2 = brain.body.position
	brain.step(at + Vector2(0, 97) + Vector2(20, 0), FRAME)
	assert_that(brain.state).is_not_equal(EnemyBrain.CHASE)
	brain.step(at + Vector2(20, 90), FRAME)
	assert_that(brain.state).is_equal(EnemyBrain.CHASE)


func test_it_lines_up_along_the_shorter_way() -> void:
	# Nearer his column than his row: it walks across to his column, not down.
	var brain: ChargerBrain = _awake(_open(30), Vector2i(10, 10))
	var start: Vector2 = brain.body.position
	var hero: Vector2 = start + Vector2(30, 90)
	_run(brain, hero, 0.5)
	assert_that(brain.state).is_equal(EnemyBrain.CHASE)
	assert_float(brain.body.position.x - start.x).override_failure_message("across, toward his column").is_greater(10.0)
	assert_float(brain.body.position.y).is_equal_approx(start.y, 0.01)
	assert_float((brain.body.position.x - start.x) / 0.5).override_failure_message("at its slow walk").is_equal_approx(26.0, 1.0)
	# Nearer his row: it walks down to his row.
	brain = _awake(_open(30), Vector2i(10, 10))
	start = brain.body.position
	hero = start + Vector2(90, 30)
	_run(brain, hero, 0.5)
	assert_float(brain.body.position.y - start.y).override_failure_message("down, toward his row").is_greater(10.0)
	assert_float(brain.body.position.x).is_equal_approx(start.x, 0.01)
	# And once in his row, beyond reach, along it toward him until he is in reach: a wind-up.
	_run_until(brain, hero, ChargerBrain.WINDUP, 4.0)
	assert_that(brain.state).is_equal(ChargerBrain.WINDUP)
	assert_that(brain.aim).is_equal(Vector2.RIGHT)


func test_it_winds_up_only_in_line_and_within_reach() -> void:
	var brain: ChargerBrain = _awake(_open(30), Vector2i(10, 10))
	var at: Vector2 = brain.body.position
	# In its row, beyond reach.
	brain.step(at + Vector2(100, 0), FRAME)
	assert_that(brain.state).is_equal(EnemyBrain.CHASE)
	# Within reach, but out of its row by more than its lane.
	brain = _awake(_open(30), Vector2i(10, 10))
	brain.step(brain.body.position + Vector2(40, 12), FRAME)
	assert_that(brain.state).is_equal(EnemyBrain.CHASE)
	# Within its lane and its reach: it winds up, facing him, one of the four ways.
	for case: Array in [[Vector2(70, 6), Vector2.RIGHT], [Vector2(-60, -7), Vector2.LEFT], [Vector2(5, 75), Vector2.DOWN], [Vector2(-8, -40), Vector2.UP]]:
		brain = _awake(_open(30), Vector2i(10, 10))
		brain.step(brain.body.position + case[0], FRAME)
		assert_that(brain.state).override_failure_message("%s" % case[0]).is_equal(ChargerBrain.WINDUP)
		assert_that(brain.aim).override_failure_message("%s" % case[0]).is_equal(case[1])
		assert_that(brain.facing).is_equal(case[1])


func test_the_wind_up_is_still_and_lasts_its_time_and_the_aim_is_fixed() -> void:
	var brain: ChargerBrain = _awake(_open(40), Vector2i(10, 10))
	var start: Vector2 = brain.body.position
	var hero: Vector2 = start + Vector2(60, 0)
	brain.step(hero, FRAME)
	assert_bool(brain.is_winding_up()).is_true()
	# He steps aside at once: it stays put for the whole tell, its aim as it was.
	var aside: Vector2 = hero + Vector2(0, -40)
	var frames: int = 1
	while brain.is_winding_up() and frames < 200:
		brain.step(aside, FRAME)
		frames += 1
	assert_float(frames * FRAME).override_failure_message("0.7 s of warning").is_equal_approx(0.7, 0.05)
	assert_that(brain.body.position).override_failure_message("still while it winds up").is_equal(start)
	assert_bool(brain.is_rushing()).is_true()
	assert_that(brain.aim).is_equal(Vector2.RIGHT)
	# The rush misses him: along its row, its full six cells, and a skid at the end.
	_run_while(brain, aside, ChargerBrain.RUSH, 2.0)
	assert_that(brain.state).is_equal(ChargerBrain.SKID)
	assert_bool(brain.reached).is_false()
	assert_float(brain.body.position.y).override_failure_message("straight along the row").is_equal_approx(start.y, 0.001)
	assert_float(brain.body.position.x - start.x).override_failure_message("six cells").is_equal_approx(96.0, 0.01)


func test_the_rush_is_at_its_speed_and_never_longer_than_its_cells() -> void:
	var brain: ChargerBrain = _awake(_open(40), Vector2i(30, 20))
	var hero: Vector2 = brain.body.position + Vector2(-70, 0)
	brain.step(hero, FRAME)
	_run_while(brain, hero + Vector2(0, 100), ChargerBrain.WINDUP, 1.0)
	assert_bool(brain.is_rushing()).is_true()
	var before: Vector2 = brain.body.position
	brain.step(FAR_AWAY, FRAME)
	assert_float(before.x - brain.body.position.x).override_failure_message("150 px a second").is_equal_approx(150.0 * FRAME, 0.01)
	var frames: int = 1
	while brain.is_rushing() and frames < 200:
		brain.step(FAR_AWAY, FRAME)
		frames += 1
	assert_float(frames * FRAME).override_failure_message("96 px at 150 px/s").is_equal_approx(0.64, 0.03)
	assert_float(before.x - brain.body.position.x).is_equal_approx(96.0, 0.01)
	# The skid after a full run lasts `recover`, then it rests, then it lines up again.
	assert_that(brain.state).is_equal(ChargerBrain.SKID)
	assert_float(_time_in(brain, ChargerBrain.SKID, FAR_AWAY)).is_equal_approx(0.8, 0.03)
	assert_that(brain.state).is_equal(ChargerBrain.REST)
	assert_float(_time_in(brain, ChargerBrain.REST, brain.body.position + Vector2(0, 90))).is_equal_approx(0.8, 0.03)
	assert_that(brain.state).is_equal(EnemyBrain.CHASE)


func test_anything_that_stops_a_rush_short_dazes_it() -> void:
	# A wall, a rock's cell, higher ground, lower ground, a pit: each between it and the hero.
	var cases: Dictionary = {
		"a wall": [_rows("0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0", 10), Vector2i(6, 5), "0s"],
		"higher ground": [_rows("0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0", 10), Vector2i(6, 5), "1"],
		"lower ground": [_rows("1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1", 10), Vector2i(6, 5), "0"],
		"a rock": [_open_rows(16, 10), Vector2i(6, 5), "rock"],
		"a pit": [_open_rows(16, 10), Vector2i(6, 5), "pit"],
	}
	for what: String in cases:
		var rows: Array = (cases[what][0] as Array).duplicate()
		var stop: Vector2i = cases[what][1]
		var kind: String = cases[what][2]
		if kind != "rock" and kind != "pit":
			var cells: PackedStringArray = str(rows[stop.y]).split(" ")
			cells[stop.x] = kind
			rows[stop.y] = " ".join(cells)
		var brain: ChargerBrain = _awake(rows, Vector2i(10, 5))
		if kind == "rock":
			brain.body.terrain.set_occupied(stop)
		if kind == "pit":
			brain.body.terrain.set_pit(stop)
		var crashes: Array[Vector2] = []
		brain.crashed.connect(func(at: Vector2) -> void: crashes.append(at))
		var hero: Vector2 = GridBody.cell_center(Vector2i(5, 5))
		brain.step(hero, FRAME)
		assert_that(brain.state).override_failure_message(what).is_equal(ChargerBrain.WINDUP)
		_run_while(brain, hero, ChargerBrain.WINDUP, 1.0)
		_run_while(brain, hero, ChargerBrain.RUSH, 1.0)
		assert_that(brain.state).override_failure_message("%s dazes it" % what).is_equal(ChargerBrain.DAZED)
		assert_int(brain.body.cell.x).override_failure_message("%s: it stopped short of it" % what).is_equal(stop.x + 1)
		assert_int(crashes.size()).override_failure_message(what).is_equal(1)
		assert_int(GridBody.cell_of(crashes[0]).x).override_failure_message("%s: the crash is at its face" % what).is_less_equal(stop.x + 1)
		assert_float(_time_in(brain, ChargerBrain.DAZED, hero)).override_failure_message(what).is_equal_approx(1.6, 0.03)
		assert_that(brain.state).is_equal(ChargerBrain.REST)


func test_the_edge_of_the_map_dazes_it_too() -> void:
	var brain: ChargerBrain = _awake(_open(16), Vector2i(3, 8))
	var hero: Vector2 = GridBody.cell_center(Vector2i(0, 8))
	brain.step(hero, FRAME)
	assert_that(brain.aim).is_equal(Vector2.LEFT)
	# He steps out of the row; the rush runs on to the map's edge, nearer than six cells.
	_run_while(brain, hero + Vector2(0, -48), ChargerBrain.WINDUP, 1.0)
	_run_while(brain, hero + Vector2(0, -48), ChargerBrain.RUSH, 1.0)
	assert_that(brain.state).is_equal(ChargerBrain.DAZED)
	assert_float(brain.body.position.x).is_equal_approx(GridBody.BODY_RADIUS, 0.01)


func test_reaching_him_ends_the_rush_in_a_short_skid() -> void:
	var brain: ChargerBrain = _awake(_open(30), Vector2i(10, 10))
	var hero: Vector2 = brain.body.position + Vector2(64, 0)
	brain.step(hero, FRAME)
	_run_while(brain, hero, ChargerBrain.WINDUP, 1.0)
	_run_while(brain, hero, ChargerBrain.RUSH, 1.0)
	assert_that(brain.state).is_equal(ChargerBrain.SKID)
	assert_bool(brain.reached).is_true()
	assert_float(brain.distance_to(hero)).override_failure_message("it ends where it meets him").is_less_equal(10.0)
	# Its touch is live for the blow it lands, then rests through the skid.
	assert_bool(brain.touch_hurts()).is_true()
	brain.step(hero, ChargerBrain.REACH_CONTACT)
	assert_bool(brain.touch_hurts()).is_false()
	assert_float(_time_in(brain, ChargerBrain.SKID, hero) + ChargerBrain.REACH_CONTACT).is_equal_approx(0.6, 0.03)


func test_blows_clink_off_it_but_while_it_skids_or_is_dazed() -> void:
	var brain: ChargerBrain = _awake(_open(30), Vector2i(10, 10))
	for state: StringName in [EnemyBrain.CHASE, ChargerBrain.WINDUP, ChargerBrain.RUSH, ChargerBrain.REST]:
		brain.change_state(state)
		assert_bool(brain.is_armoured()).override_failure_message(String(state)).is_true()
		assert_bool(brain.take_hit(WOODEN, Vector2.RIGHT * 24.0, &"sword")).override_failure_message(String(state)).is_false()
		assert_bool(brain.take_hit(WOODEN, Vector2.RIGHT * 24.0, &"arrow")).is_false()
		assert_bool(brain.take_hit(4, Vector2.RIGHT * 24.0, &"bomb")).is_false()
	assert_int(brain.health).override_failure_message("no damage through its hide").is_equal(6)
	for state: StringName in [ChargerBrain.SKID, ChargerBrain.DAZED]:
		brain = _awake(_open(30), Vector2i(10, 10))
		brain.change_state(state)
		var at: Vector2 = brain.body.position
		assert_bool(brain.is_armoured()).is_false()
		assert_bool(brain.take_hit(WOODEN, Vector2.RIGHT * 24.0, &"sword")).override_failure_message(String(state)).is_true()
		assert_int(brain.health).is_equal(4)
		# The flinch: a second blow at once does nothing, and it is not knocked out of the state.
		assert_bool(brain.take_hit(WOODEN, Vector2.RIGHT * 24.0, &"sword")).is_false()
		brain.step(FAR_AWAY, EnemyBrain.HURT_TIME + FRAME)
		assert_that(brain.state).override_failure_message("still %s" % state).is_equal(state)
		assert_that(brain.body.position).override_failure_message("not pushed").is_equal(at)
		assert_bool(brain.take_hit(WOODEN, Vector2.RIGHT * 24.0, &"sword")).is_true()
		assert_int(brain.health).is_equal(2)


func test_a_blow_wakes_it_when_it_was_idle() -> void:
	var brain: ChargerBrain = _boar(_open(30), Vector2i(10, 10))
	assert_that(brain.state).is_equal(EnemyBrain.IDLE)
	assert_bool(brain.take_hit(WOODEN, Vector2.ZERO, &"arrow")).is_false()
	assert_that(brain.state).is_equal(EnemyBrain.CHASE)


func test_on_the_deep_floors_two_dazes_beat_it_with_the_wooden_sword_and_one_with_the_iron() -> void:
	# Health 9 on floors 4 to 6 (6, and DungeonRules' x1.5). A daze holds three or four of the
	# hero's slashes, one each SLASH (two slashes are half a second apart, or the second is a
	# heavy blow); its own flinch would let more land.
	var deep: Dictionary = BOAR.duplicate(true)
	deep["health"] = 9
	var brain: ChargerBrain = _boar(_open(30), Vector2i(10, 10), deep)
	brain.change_state(ChargerBrain.DAZED)
	var landed: int = 0
	while brain.is_dazed():
		if brain.take_hit(WOODEN, Vector2.ZERO, &"sword"):
			landed += 1
		brain.step(FAR_AWAY, SLASH)
	assert_int(landed).override_failure_message("three or four blows in a daze").is_between(3, 4)
	assert_bool(brain.is_dead()).override_failure_message("the wooden sword wants a second daze").is_false()
	assert_that(brain.state).is_equal(ChargerBrain.REST)
	brain.change_state(ChargerBrain.DAZED)
	while brain.is_dazed():
		brain.take_hit(WOODEN, Vector2.ZERO, &"sword")
		brain.step(FAR_AWAY, SLASH)
	assert_bool(brain.is_dead()).override_failure_message("dying in its second daze").is_true()
	assert_bool(brain.take_hit(IRON, Vector2.ZERO, &"sword")).override_failure_message("dead is dead").is_false()
	assert_bool(brain.daze()).is_false()
	brain = _boar(_open(30), Vector2i(10, 10), deep)
	brain.change_state(ChargerBrain.DAZED)
	while brain.is_dazed():
		brain.take_hit(IRON, Vector2.ZERO, &"sword")
		brain.step(FAR_AWAY, SLASH)
	assert_bool(brain.is_dead()).override_failure_message("three iron blows in one daze").is_true()


func test_the_shield_dazes_it_only_while_it_rushes() -> void:
	var brain: ChargerBrain = _awake(_open(30), Vector2i(10, 10))
	for state: StringName in [EnemyBrain.IDLE, EnemyBrain.CHASE, ChargerBrain.WINDUP, ChargerBrain.SKID, ChargerBrain.REST]:
		brain.change_state(state)
		assert_bool(brain.daze()).override_failure_message(String(state)).is_false()
		assert_that(brain.state).is_equal(state)
	brain.change_state(ChargerBrain.RUSH)
	var crashes: Array[Vector2] = []
	brain.crashed.connect(func(at: Vector2) -> void: crashes.append(at))
	assert_bool(brain.daze()).is_true()
	assert_bool(brain.is_dazed()).is_true()
	assert_int(crashes.size()).is_equal(1)
	assert_bool(brain.daze()).override_failure_message("dazed already").is_false()
	# And as a rush that reached him turns into its skid (the shield meets that touch).
	brain = _awake(_open(30), Vector2i(10, 10))
	var hero: Vector2 = brain.body.position + Vector2(64, 0)
	brain.step(hero, FRAME)
	_run_while(brain, hero, ChargerBrain.WINDUP, 1.0)
	_run_while(brain, hero, ChargerBrain.RUSH, 1.0)
	assert_bool(brain.is_skidding()).is_true()
	assert_bool(brain.daze()).is_true()
	assert_float(_time_in(brain, ChargerBrain.DAZED, hero)).is_equal_approx(1.6, 0.03)


func test_its_touch_hurts_but_while_it_skids_or_is_dazed() -> void:
	var brain: ChargerBrain = _awake(_open(30), Vector2i(10, 10))
	for state: StringName in [EnemyBrain.IDLE, EnemyBrain.WANDER, EnemyBrain.CHASE, ChargerBrain.WINDUP, ChargerBrain.RUSH, ChargerBrain.REST]:
		brain.change_state(state)
		assert_bool(brain.touch_hurts()).override_failure_message(String(state)).is_true()
	brain.change_state(ChargerBrain.DAZED)
	assert_bool(brain.touch_hurts()).is_false()
	brain.reached = false
	brain.change_state(ChargerBrain.SKID)
	assert_bool(brain.touch_hurts()).override_failure_message("a skid after a full run").is_false()


func test_it_loses_him_and_walks_home() -> void:
	var brain: ChargerBrain = _awake(_open(40), Vector2i(10, 20))
	var home: Vector2 = brain.home
	# Drawn off along its row, then he runs far away.
	var hero: Vector2 = home + Vector2(150, 30)
	_run(brain, hero, 2.0)
	assert_that(brain.body.position).is_not_equal(home)
	_run(brain, home + Vector2(400, 0), 0.1)
	assert_that(brain.state).is_equal(EnemyBrain.WANDER)
	_run(brain, FAR_AWAY, 8.0)
	assert_float(brain.body.position.distance_to(home)).override_failure_message("home again").is_less_equal(EnemyBrain.LEASH + 16.0)


func _boar(rows: Array, at: Vector2i, data: Dictionary = BOAR) -> ChargerBrain:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var body: GridBody = GridBody.new(TerrainQuery.new(HeightGrid.from_rows(PackedStringArray(rows))))
	body.place(at)
	return EnemyBrains.create(data, body, rng) as ChargerBrain


## A boar that has noticed the hero already: lining up.
func _awake(rows: Array, at: Vector2i) -> ChargerBrain:
	var brain: ChargerBrain = _boar(rows, at)
	brain.change_state(EnemyBrain.CHASE)
	return brain


func _run(brain: EnemyBrain, hero: Vector2, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME):
		brain.step(hero, FRAME)


func _run_while(brain: EnemyBrain, hero: Vector2, state: StringName, longest: float) -> void:
	var frames: int = 0
	while brain.state == state and frames * FRAME < longest:
		brain.step(hero, FRAME)
		frames += 1


func _run_until(brain: EnemyBrain, hero: Vector2, state: StringName, longest: float) -> void:
	var frames: int = 0
	while brain.state != state and frames * FRAME < longest:
		brain.step(hero, FRAME)
		frames += 1


## How long (s) it stays in `state` from now, the hero at `hero`.
func _time_in(brain: EnemyBrain, state: StringName, hero: Vector2) -> float:
	var frames: int = 0
	while brain.state == state and frames < 1000:
		brain.step(hero, FRAME)
		frames += 1
	return frames * FRAME


func _open(size: int) -> Array:
	return _rows(("0 ").repeat(size).strip_edges(), size)


func _open_rows(width: int, count: int) -> Array:
	return _rows(("0 ").repeat(width).strip_edges(), count)


func _rows(row: String, count: int) -> Array:
	var rows: Array = []
	for i: int in count:
		rows.append(row)
	return rows
