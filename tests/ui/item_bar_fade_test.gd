extends GdUnitTestSuite
## The item bar grows faint while the hero stands under it (the polish plan's D5, the user's
## "as a tree's crown does"): the bottom row of a dungeon room is under it, and the hero at the
## keep's door was drawn behind it.

const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const KEEP: String = "res://world/areas/keep/keep.tscn"
const VILLAGE: String = "res://world/areas/village/village.tscn"
const FRAME: float = 1.0 / 60.0

var _area: Node
var _bar: ItemBar


func before_test() -> void:
	GameState.clear()
	GameState.new_game()
	GameState.add_item(&"wooden_sword")


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	if is_instance_valid(_bar):
		_bar.free()
	_bar = null
	GameState.clear()


func test_the_bar_fades_while_something_touches_it_and_comes_back() -> void:
	_bar = ItemBar.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(_bar)
	var held: Array[Dictionary] = [DataRegistry.get_item(&"wooden_sword")]
	_bar.show_hand(held, 0)
	var on_it: Rect2 = Rect2(_bar.position + Vector2(4.0, 4.0), Vector2(8.0, 30.0))
	var above_it: Rect2 = Rect2(_bar.position - Vector2(0.0, 40.0), Vector2(8.0, 30.0))
	_bar.fade_for(on_it, FRAME)
	assert_float(_bar.modulate.a).override_failure_message("it fades, not blinks out").is_between(ItemBar.FADED, 0.99)
	for i: int in 60:
		_bar.fade_for(on_it, FRAME)
	assert_float(_bar.modulate.a).override_failure_message("half seen").is_equal_approx(ItemBar.FADED, 0.001)
	for i: int in 60:
		_bar.fade_for(above_it, FRAME)
	assert_float(_bar.modulate.a).override_failure_message("whole again once he steps away").is_equal(1.0)
	# An empty bar has nothing to fade.
	_bar.show_hand([] as Array[Dictionary], HandBar.NONE)
	_bar.fade_for(Rect2(_bar.position - Vector2(50.0, 50.0), Vector2(100.0, 100.0)), FRAME)
	assert_float(_bar.modulate.a).is_equal(1.0)


func test_the_hero_at_the_keeps_door_is_under_the_bar_and_in_the_hall_is_not() -> void:
	_area = Steps.load_area(KEEP, _area)
	var keep: AreaController = _area
	keep.travel = func(_path: String) -> void: pass
	# The doorway of the keep's first room, its bottom row: where he stands as he comes in.
	_stand(keep, Vector2i(22, 43))
	var bar: ItemBar = keep.hud.item_bar
	assert_bool(bar.get_rect().intersects(keep.hero_on_screen())).override_failure_message("at the door he stands under the bar: %s, %s" % [bar.get_rect(), keep.hero_on_screen()]).is_true()
	assert_float(bar.modulate.a).is_equal_approx(ItemBar.FADED, 0.001)
	_stand(keep, Vector2i(22, 37))
	assert_bool(bar.get_rect().intersects(keep.hero_on_screen())).override_failure_message("a few steps in he doesn't").is_false()
	assert_float(bar.modulate.a).is_equal(1.0)


## Puts the hero on `cell` with the camera where play would have it (headless, nothing steps the
## camera), and lets a second pass.
func _stand(area: AreaController, cell: Vector2i) -> void:
	area.player.motor.place(cell)
	area.player.sync_from_motor()
	var camera: Camera2D = area.player.get_node(^"Camera2D")
	for i: int in 60:
		area._process(FRAME)
		camera.reset_smoothing()
		camera.force_update_scroll()
