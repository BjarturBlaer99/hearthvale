class_name LastPage
extends Control
## The end of the plan, over the feast: what has become of the place, in so many words.

var main: Main


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false


func _process(_delta: float) -> void:
	visible = main.end_card >= 0.0
	if visible:
		queue_redraw()


## Whether it has been up long enough to be put away.
func read() -> bool:
	return main.end_card > 2.0


func _draw() -> void:
	if main.end_card < 0.0:
		return
	var t: float = main.end_card
	var a: float = clampf(t / 1.2, 0.0, 1.0)
	var st: State = main.st
	draw_rect(Rect2(0, 0, 640, 360), Color(0.03, 0.03, 0.05, 0.3 * a))
	draw_rect(Rect2(0, 126, 640, 108), Color(0.03, 0.04, 0.06, 0.78 * a))
	for y: float in [126.0, 233.0]:
		draw_rect(Rect2(0, y, 640, 1), Color("f7a8c0", 0.8 * a))
	var w: float = Ui.head.get_string_size("Tabbyhollow", HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	Ui.heading(self, Vector2(320 - roundf(w / 2.0), 134), "Tabbyhollow", Color(Ui.GOLD, a))
	var last: Array = State.work_data("feast")["last"]
	Ui.middle(self, Vector2(320, 160), last[0], Color(Ui.TEXT, clampf(t - 0.6, 0.0, 1.0)))
	Ui.middle(self, Vector2(320, 180), "%d cats.   Day %d.   %d wild things driven off.   %d dishes cooked." % [st.mouths(), st.day, int(st.tally.get("engine", 0)), int(st.tally.get("cook", 0))], Color(Ui.GOLD, clampf(t - 1.1, 0.0, 1.0)))
	Ui.middle(self, Vector2(320, 200), last[1], Color(Ui.TEXT, clampf(t - 1.6, 0.0, 1.0)))
	if read() and fmod(t, 1.2) < 0.8:
		Ui.middle(self, Vector2(320, 219), "Click to go on", Ui.DIM)
