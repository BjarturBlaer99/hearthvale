class_name Title
extends Control
## The first screen: his door, and him before it.

var main: Main
var open: bool = false
var cursor: int = 0
var clock: float = 0.0
var lines: Array[String] = []


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE


func show_it() -> void:
	open = true
	cursor = 0
	lines = (["Continue"] as Array[String]) if Game.has_save() else ([] as Array[String])
	lines.append_array(["New game", "Settings", "Quit"])
	Sound.music("title")


func _rect(i: int) -> Rect2:
	return Rect2(268, 286 + i * 16 - (8 if lines.size() == 4 else 0), 104, 15)


func handle(e: InputEvent) -> void:
	if e is InputEventMouse:
		for i: int in lines.size():
			if _rect(i).has_point(e.position) and i != cursor:
				cursor = i
				Sound.play("menu_move")
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT:
			choose()
	elif e.is_action_pressed("up", true):
		cursor = posmod(cursor - 1, lines.size())
		Sound.play("menu_move")
	elif e.is_action_pressed("down", true):
		cursor = posmod(cursor + 1, lines.size())
		Sound.play("menu_move")
	elif e.is_action_pressed("yes") or e.is_action_pressed("use") or e.is_action_pressed("attack"):
		choose()


func choose() -> void:
	Sound.play("menu_select")
	match lines[cursor]:
		"Continue": main.continue_game()
		"New game":
			if Game.has_save():
				main.menu.open("new")
			else:
				main.new_game()
		"Settings": main.menu.open("settings")
		"Quit": get_tree().quit()


func _process(delta: float) -> void:
	visible = open
	clock += delta
	if open:
		queue_redraw()


func _draw() -> void:
	draw_texture(Art.tex("title"), Vector2.ZERO)
	for i: int in lines.size():
		var r: Rect2 = _rect(i)
		if i == cursor:
			draw_texture(Art.tex("ui/paw"), r.position + Vector2(4, 3))
		Ui.middle(self, Vector2(320, r.position.y + 4), lines[i], Ui.GOLD if i == cursor else Ui.TEXT, true)
	Ui.right(self, Vector2(634, 348), "a small version", Ui.DIM, true)
