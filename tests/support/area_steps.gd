extends RefCounted
## Helpers for area scene tests: load areas one at a time, and walk the hero until they take
## an exit (without changing the real scene).


## Frees `previous` (if any), then loads the area at `path` into the running tree. Its _ready
## has run when this returns. The caller frees the last one.
static func load_area(path: String, previous: Node = null) -> AreaController:
	if previous != null and is_instance_valid(previous):
		previous.free()
	var area: AreaController = (load(path) as PackedScene).instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(area)
	return area


## Walks the hero one way, a frame's worth at a time, until the area asks to change scene.
## Returns that scene's path, or "" if the hero never left.
static func walk_until_travel(area: AreaController, direction: Vector2, max_steps: int = 240) -> String:
	var travelled: Array[String] = []
	area.travel = func(path: String) -> void: travelled.append(path)
	for i: int in max_steps:
		area.player.motor.step(direction, 1.0 / 60.0)
		if not travelled.is_empty():
			return travelled[0]
	return ""


## Puts the hero in the cell below the named Interactables child, facing up at it.
static func stand_before(area: AreaController, node_name: String) -> Talkable:
	var talkable: Talkable = area.interactables.get_node(NodePath(node_name))
	area.player.motor.place(talkable.cell() + Vector2i.DOWN)
	area.player.face(Vector2.UP)
	return talkable


## Steps the hero's stroke of work until its blow has come (tool polish): a stroke's sound, its
## effects and the new look of what it worked wait for the blow, though the work is done at once.
## Leaves him mid-stroke, standing still.
static func to_the_blow(area: AreaController) -> void:
	var motor: PlayerMotor = area.player.motor
	while motor.is_attacking() and (motor.state as PlayerAttackState).progress() < ToolStroke.BLOW:
		motor.step(Vector2.ZERO, 1.0 / 60.0)
	area.player.sync_from_motor()


## Steps the hero's shot of the bow until the arrow has left (attacks-shield-bow plan, step D: it
## leaves at the loose, its draw into the shot, not as the button is pressed). Leaves him
## lowering the bow.
static func to_the_loose(area: AreaController) -> void:
	var motor: PlayerMotor = area.player.motor
	while motor.is_attacking() and (motor.state as PlayerAttackState).progress() < (motor.state as PlayerAttackState).blow:
		motor.step(Vector2.ZERO, 1.0 / 60.0)
	area.player.sync_from_motor()


## Brings a game past the main quest's guide (the wasteland pivot's N10: sweet water, scrap,
## clay, a watch fire and the gleaners' camp), as a hero who has done those five things. The
## story's own flags (a first crop in, Bram's promise, the Vigil's fall) then move the journal
## as they always did. Call it after GameState.new_game().
static func past_the_guide() -> void:
	for item: StringName in [&"sweet_water", &"scrap", &"clay", &"watch_fire"]:
		GameState.found[item] = true
	GameState.set_flag(&"met_gleaners", true)
