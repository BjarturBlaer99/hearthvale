extends GdUnitTestSuite
## The sword's picture in play (the sword plan, step 1, 2026-12-01): through every stroke of each
## attack, in each facing, and while he charges, SwordSprite shows the frame of the weapon's own
## sword nearest the blade's angle, its grip where the blade is drawn from (Sword.blade_pose()),
## on the side of him Sword.points_up() says; and nothing once the stroke is over. The reach, the
## arc and the hit are the Sword's, unchanged by the picture.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const VILLAGE: String = "res://world/areas/village/village.tscn"
const FRAME: float = 1.0 / 60.0
const FACINGS: Array[Vector2] = [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]
const MOVES: Dictionary = {Vector2.DOWN: &"move_down", Vector2.UP: &"move_up", Vector2.LEFT: &"move_left", Vector2.RIGHT: &"move_right"}

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	GameState.add_item(&"wooden_sword")


func after_test() -> void:
	for key: StringName in [&"attack", &"sprint", &"move_left", &"move_right", &"move_up", &"move_down"]:
		Input.action_release(key)
	if is_instance_valid(_area):
		_area.free()
	_area = null
	GameState.clear()


func test_a_slash_shows_the_wooden_sword_at_the_blades_angle_in_every_facing() -> void:
	var village: AreaController = _village()
	for facing: Vector2 in FACINGS:
		_stand(village, facing)
		assert_bool(village.player.swing()).is_true()
		var seen: Dictionary = _follow_the_stroke(village, &"sword", "slash facing %s" % facing)
		assert_int(seen.size()).override_failure_message("slash facing %s: the sword turns through its arc" % facing).is_greater_equal(8)
		_tick(village, 0.5)


func test_the_iron_sword_shows_its_own_picture() -> void:
	GameState.add_item(&"iron_sword")
	var village: AreaController = _village()
	_stand(village, Vector2.RIGHT)
	village.player.swing()
	var seen: Dictionary = _follow_the_stroke(village, &"iron_sword", "the iron sword")
	for frame: int in seen:
		assert_int(frame).override_failure_message("the iron sword's frames are the sheet's second half").is_greater_equal(SwordArt.ANGLES)


func test_the_heavy_blow_the_spin_and_the_lunge_each_show_it() -> void:
	var village: AreaController = _village()
	for facing: Vector2 in FACINGS:
		# The heavy blow: pressed again as the slash follows through.
		_stand(village, facing)
		village.player.swing()
		_tick(village, 0.2)
		village.player.swing()
		_tick(village, 0.12)
		assert_str(village.player.attack_kind()).is_equal(String(AttackRules.HEAVY))
		_follow_the_stroke(village, &"sword", "heavy facing %s" % facing)
		_tick(village, 0.6)
		# The spin: held through a slash, charged, let go.
		_stand(village, facing)
		Input.action_press(&"attack")
		_tick(village, 0.36)
		assert_bool(village.player.is_charging()).is_true()
		_check(village, &"sword", "charging facing %s" % facing)
		_tick(village, 0.62)
		_check(village, &"sword", "charged facing %s" % facing)
		Input.action_release(&"attack")
		_tick(village, FRAME)
		assert_str(village.player.attack_kind()).is_equal(String(AttackRules.SPIN))
		var spun: Dictionary = _follow_the_stroke(village, &"sword", "spin facing %s" % facing)
		assert_int(spun.size()).override_failure_message("spin facing %s: round him" % facing).is_greater_equal(16)
		_tick(village, 0.6)
		# The lunge: pressed while sprinting.
		_stand(village, facing)
		var key: StringName = MOVES[facing]
		Input.action_press(&"sprint")
		Input.action_press(key)
		_tick(village, FRAME * 4)
		assert_bool(village.player.swing()).is_true()
		assert_str(village.player.attack_kind()).is_equal(String(AttackRules.LUNGE))
		Input.action_release(key)
		Input.action_release(&"sprint")
		_follow_the_stroke(village, &"sword", "lunge facing %s" % facing)
		_tick(village, 0.6)


func test_the_reach_and_arc_are_the_swords_not_the_pictures() -> void:
	var village: AreaController = _village()
	_stand(village, Vector2.RIGHT)
	village.player.swing()
	_tick(village, FRAME)
	assert_float(village.player.sword.radius).override_failure_message("the slash's reach: the sword's length").is_equal(CombatRules.SWORD_LENGTH)
	assert_float(village.player.sword.arc_degrees).is_equal(CombatRules.SWORD_ARC_DEGREES)


## Steps the stroke under way to its end, checking the sprite at every tick; returns the frames
## seen. Once the stroke is over, no sword is shown.
func _follow_the_stroke(village: AreaController, picture: StringName, what: String) -> Dictionary:
	var seen: Dictionary = {}
	var ticks: int = 0
	while village.player.motor.is_attacking() and ticks < 60:
		_tick(village, FRAME)
		ticks += 1
		if not village.player.motor.is_attacking():
			break
		_check(village, picture, "%s, tick %d" % [what, ticks])
		seen[village.player.sword_sprite().frame_index] = true
	assert_bool(village.player.motor.is_attacking()).override_failure_message("%s ends" % what).is_false()
	assert_bool(village.player.sword_sprite().visible).override_failure_message("%s: put away once it ends" % what).is_false()
	return seen


func _check(village: AreaController, picture: StringName, what: String) -> void:
	var player: PlayerController = village.player
	var sprite: SwordSprite = player.sword_sprite()
	var pose: Dictionary = player.sword.blade_pose()
	assert_bool(pose.is_empty()).override_failure_message("%s: a blade is out" % what).is_false()
	assert_bool(sprite.visible).override_failure_message("%s: shown" % what).is_true()
	var angle: float = (pose["along"] as Vector2).angle()
	assert_int(sprite.frame_index).override_failure_message("%s: the frame nearest the blade's angle" % what).is_equal(SwordArt.frame_of(picture, angle))
	assert_that(sprite.region_rect).is_equal(SwordArt.region_of(sprite.frame_index))
	assert_that(sprite.position).override_failure_message("%s: its grip where the blade is drawn from" % what).is_equal((pose["root"] as Vector2).round())
	var behind: bool = sprite.get_index() < player.get_node(^"Sprite").get_index()
	assert_bool(behind).override_failure_message("%s: behind him when the blade points up" % what).is_equal(player.sword.points_up())
	assert_int(sprite.get_index()).override_failure_message("%s: just over the Sword's own drawing" % what).is_equal(player.sword.get_index() + 1)


func _village() -> AreaController:
	_area = Steps.load_area(VILLAGE, _area)
	return _area


## On open ground in the training yard, facing `facing`, rested.
func _stand(village: AreaController, facing: Vector2) -> void:
	var dummy: TrainingDummy = village.interactables.get_node(^"TrainingDummy")
	village.player.motor.place(dummy.cell() + Vector2i(0, 2))
	village.player.face(facing)
	GameState.energy = GameState.max_energy()


func _tick(area: AreaController, seconds: float) -> void:
	for i: int in maxi(roundi(seconds / FRAME), 1):
		area.player._physics_process(FRAME)
		area.resolve_combat()
