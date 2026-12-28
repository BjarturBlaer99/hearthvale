extends GdUnitTestSuite
## No cell of any area is a trap: from wherever the hero can come to, walking and hopping down,
## he can come back to where he entered. (The ten days played for the wasteland pivot's N11 found
## two that were: the archers' places on the quarry's floor 6 were holes in their shelves, which he
## could hop into and not out of until the day ended.)

const Steps: GDScript = preload("res://tests/support/area_steps.gd")
const AREAS: String = "res://world/areas"
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

var _area: AreaController


func before_test() -> void:
	GameState.clear()
	GameState.new_game()


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()


func test_from_wherever_he_can_come_to_he_can_come_back() -> void:
	var looked: int = 0
	for name: String in DirAccess.get_directories_at(AREAS):
		var path: String = "%s/%s/%s.tscn" % [AREAS, name, name]
		if not ResourceLoader.exists(path):
			continue
		_area = Steps.load_area(path, _area)
		var start: Vector2i = _area.player.motor.cell
		var next: Dictionary = _steps_from(start)
		assert_int(next.size()).override_failure_message("%s has ground to walk on" % name).is_greater(20)
		assert_array(_no_way_back(next, start)).override_failure_message("%s: cells he can come to and never leave: %s" % [name, _no_way_back(next, start)]).is_empty()
		looked += 1
	assert_int(looked).override_failure_message("every area was looked at").is_greater(25)


func test_the_archers_of_floor_six_stand_on_their_shelves() -> void:
	_area = Steps.load_area("%s/quarry_6/quarry_6.tscn" % AREAS)
	for name: String in ["ArcherA", "ArcherB"]:
		var archer: Node2D = _area.get_node("Interactables/" + name)
		var cell: Vector2i = PlayerMotor.cell_of(archer.position)
		assert_int(_area.terrain.standing_level(cell)).override_failure_message("%s at %s" % [name, cell]).is_equal(1)


## Every cell he can come to from `start`, each with the cells he can step or hop to from it.
func _steps_from(start: Vector2i) -> Dictionary:
	var out: Dictionary = {}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_back()
		if out.has(at):
			continue
		var next: Array[Vector2i] = []
		for side: Vector2i in SIDES:
			if _area.terrain.check_move(at, at + side).is_allowed():
				next.append(at + side)
		out[at] = next
		queue.append_array(next)
	return out


## Those of the cells in `next` from which no walk or hop leads back to `start`.
func _no_way_back(next: Dictionary, start: Vector2i) -> Array[Vector2i]:
	var from: Dictionary = {}
	for at: Vector2i in next:
		for to: Vector2i in next[at]:
			if not from.has(to):
				from[to] = []
			(from[to] as Array).append(at)
	var good: Dictionary = {start: true}
	var queue: Array = [start]
	while not queue.is_empty():
		for before: Vector2i in from.get(queue.pop_back(), []):
			if not good.has(before):
				good[before] = true
				queue.append(before)
	var out: Array[Vector2i] = []
	for at: Vector2i in next:
		if not good.has(at):
			out.append(at)
	return out
