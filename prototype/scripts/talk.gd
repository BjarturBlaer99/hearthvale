class_name Talk
extends Control
## Somebody speaking: their face, their words a letter at a time, and his answers.

var main: Main
var open: bool = false
var who: String = ""
var person: Person
var lines: Array = []
var at_line: int = 0
var shown: float = 0.0
var answers: Array = []
var cursor: int = 0
var node: Dictionary = {}
var after: Callable
## Who says each line, where more than one of them speaks; then the words stand at the top, over the table.
var voices: Array = []

## How far down each face is in its picture, and how high a voice they have.
const FACE: Dictionary = {"pip": 14, "dot": 18, "button": 18}
const PITCH: Dictionary = {"tilda": 0.9, "bram": 0.62, "pip": 1.5, "hazel": 1.1, "soot": 0.75, "fern": 1.25, "dot": 1.85, "button": 1.65}


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE


func start(p: Person) -> void:
	person = p
	who = p.who
	after = Callable()
	open = true
	main.st.greet(who)
	for o: Array in Db.person(who)["start"]:
		if main.st.holds(o[0]):
			_enter(o[1])
			return


## Words with nobody's face to them.
func tell(words: Array, then: Callable = Callable()) -> void:
	person = null
	who = ""
	after = then
	open = true
	node = {"say": words}
	_begin()


## Several of them, one after another: [who, words], and nobody for what nobody says.
func scene(words: Array, then: Callable) -> void:
	person = null
	after = then
	open = true
	voices = words.map(func(l: Array) -> String: return l[0])
	who = voices[0]
	node = {"say": words.map(func(l: Array) -> String: return l[1])}
	_begin()


## Whether somebody is still speaking.
func busy() -> bool:
	return open and shown < str(lines[at_line]).length()


func _enter(id: String) -> void:
	node = Db.person(who)["nodes"][id]
	if not node.has("say"):
		_finish()
		return
	_begin()


func _begin() -> void:
	lines = node["say"]
	if node.get("one", false):
		lines = [lines[(main.st.day + int(main.st.tally.get("chat", 0))) % lines.size()]]
		main.st.count_deed("chat")
	at_line = 0
	shown = 0.0
	answers = []
	cursor = 0


func _process(delta: float) -> void:
	visible = open
	if not open:
		return
	var full: int = str(lines[at_line]).length()
	var before: int = int(shown)
	shown = minf(full, shown + delta * 62.0)
	if int(shown) != before and int(shown) % 3 == 0 and who != "":
		Sound.play("menu_move", PITCH[who])
	if person != null:
		person.speaking = shown < full
	if shown >= full and at_line == lines.size() - 1 and answers.is_empty():
		_offer()
	queue_redraw()


func _offer() -> void:
	for a: Array in node.get("ask", []):
		if a.size() < 3 or main.st.holds(a[2]):
			answers.append({"text": a[0], "to": a[1]})
	if who != "" and not node.get("plain", false) and (node.has("ask") or node.get("one", false)):
		# what can be asked of any of the crew at any time
		for a: Array in Db.person(who).get("also", []):
			if main.st.holds(a[2]):
				if answers.is_empty():
					answers.append({"text": "Goodbye.", "to": ""})
				answers.insert(answers.size() - 1, {"text": a[0], "to": a[1]})
	if who != "" and not node.get("plain", false) and (node.has("ask") or node.get("one", false)) and main.st.can_gift(who) and not main.gifts().is_empty():
		if answers.is_empty():
			answers.append({"text": "Goodbye.", "to": ""})
		answers.insert(answers.size() - 1, {"text": "I brought you something.", "to": "@gift"})


func say_yes() -> void:
	var full: int = str(lines[at_line]).length()
	if shown < full:
		shown = full
		return
	if at_line < lines.size() - 1:
		at_line += 1
		shown = 0.0
		if not voices.is_empty():
			who = voices[at_line]
		return
	if answers.is_empty():
		_offer()
	if answers.is_empty():
		_finish()
		return
	Sound.play("menu_select")
	var to: String = answers[cursor]["to"]
	main.st.apply(node.get("do", []))
	node = {}
	if to == "@gift":
		main.open_menu("gift", who)
	elif to == "":
		_finish()
	else:
		_enter(to)


## The present given, and their thanks.
func thank(id: String) -> void:
	var p: Dictionary = Db.person(who)
	var liked: bool = id in p["likes"]
	if main.st.gift(who, id):
		Sound.play("friend" if liked else "take_up")
		node = {"say": [p["thanks"][0 if liked else 1]]}
		_begin()


func _finish() -> void:
	open = false
	voices = []
	if person != null:
		person.speaking = false
	main.st.apply(node.get("do", []))
	node = {}
	if after.is_valid():
		var a: Callable = after
		after = Callable()
		a.call()


func _answer_rect(i: int) -> Rect2:
	return Rect2(400 - 8, 262 - (answers.size() - i) * 14 - 2, 176, 14)


func handle(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		for i: int in answers.size():
			if _answer_rect(i).has_point(e.position) and i != cursor:
				cursor = i
				Sound.play("menu_move")
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			_step(-1)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_step(1)
		elif e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			say_yes()
	elif e.is_action_pressed("up"):
		_step(-1)
	elif e.is_action_pressed("down"):
		_step(1)
	elif e.is_action_pressed("yes") or e.is_action_pressed("use") or e.is_action_pressed("attack"):
		say_yes()
	elif e.is_action_pressed("pause") or e.is_action_pressed("pack"):
		if not answers.is_empty():
			cursor = answers.size() - 1
		say_yes()


func _step(by: int) -> void:
	if not answers.is_empty():
		cursor = posmod(cursor + by, answers.size())
		Sound.play("menu_move")


func _draw() -> void:
	if not open:
		return
	if not voices.is_empty():
		draw_set_transform(Vector2(0, -258))
	var r: Rect2 = Rect2(60, 268, 520, 78)
	Ui.box(self, r)
	var x: float = 76.0
	if who != "":
		draw_rect(Rect2(70, 278, 58, 58), Color("08080e"))
		draw_rect(Rect2(71, 279, 56, 56), Color("2c4a42"))
		var k: int = 3 if ((person != null and person.speaking) or (not voices.is_empty() and busy())) and int(shown) % 6 < 3 else 0
		draw_texture_rect_region(Art.tex("people/" + who), Rect2(71, 279, 56, 56), Rect2(k * 56 + 14, FACE.get(who, 9), 28, 28))
		x = 140.0
		Ui.heading(self, Vector2(x, 276), Db.person(who)["name"])
		var m: int = main.st.marks(who)
		for i: int in 4:
			draw_texture_rect_region(Art.tex("ui/hearts"), Rect2(510 + i * 13, 276, 15, 14), Rect2((2 if i < m else 0) * 15, 0, 15, 14))
	var y: float = 296.0 if who != "" else 286.0
	var left: int = int(shown)
	for l: String in Ui.fold(lines[at_line], 568.0 - x):
		Ui.text(self, Vector2(x, y), l.left(left))
		left -= l.length() + 1
		y += Ui.LINE + 1
		if left <= 0:
			break
	if shown >= str(lines[at_line]).length() and answers.is_empty():
		draw_texture(Art.tex("ui/paw"), Vector2(562, 331 + (1 if int(Time.get_ticks_msec() / 400) % 2 == 0 else 0)))
	if not answers.is_empty():
		var top: Rect2 = _answer_rect(0)
		Ui.box(self, Rect2(top.position - Vector2(18, 8), Vector2(206, answers.size() * 14 + 15)))
		for i: int in answers.size():
			var a: Rect2 = _answer_rect(i)
			if i == cursor:
				draw_texture(Art.tex("ui/paw"), a.position + Vector2(-9, 2))
			Ui.text(self, a.position + Vector2(5, 3), answers[i]["text"], Ui.GOLD if i == cursor else Ui.TEXT)
