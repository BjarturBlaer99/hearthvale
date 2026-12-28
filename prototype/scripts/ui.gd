class_name Ui
extends RefCounted
## Writing and boxes, the same everywhere.

const TEXT := Color("d8dcc8")
const DIM := Color("7f8c84")
const GOLD := Color("f2c458")
const RED := Color("e0705a")
const GREEN := Color("a8d070")
const SIZE := 8
const LINE := 11

static var font: Font = load("res://ui/hearth_font.tres")
static var head: Font = load("res://ui/hearth_heading.tres")
static var _box: StyleBoxTexture


static func box(on: CanvasItem, r: Rect2) -> void:
	if _box == null:
		_box = StyleBoxTexture.new()
		_box.texture = Art.tex("ui/panel")
		_box.set_texture_margin_all(7)
	on.draw_style_box(_box, r)


static func text(on: CanvasItem, at: Vector2, words: String, colour: Color = TEXT, shade: bool = false) -> void:
	if shade:
		for o: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1), Vector2(1, 1)]:
			on.draw_string(font, at + Vector2(0, SIZE) + o, words, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, Color("08080e"))
	on.draw_string(font, at + Vector2(0, SIZE), words, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, colour)


static func heading(on: CanvasItem, at: Vector2, words: String, colour: Color = GOLD) -> void:
	on.draw_string(head, at + Vector2(0, 12), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, colour)


static func wide(words: String) -> float:
	return font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE).x


static func right(on: CanvasItem, at: Vector2, words: String, colour: Color = TEXT, shade: bool = false) -> void:
	text(on, at - Vector2(roundf(wide(words)), 0), words, colour, shade)


static func middle(on: CanvasItem, at: Vector2, words: String, colour: Color = TEXT, shade: bool = false) -> void:
	text(on, at - Vector2(roundf(wide(words) / 2.0), 0), words, colour, shade)


static func fold(words: String, width: float) -> PackedStringArray:
	var out: PackedStringArray = []
	var line: String = ""
	for w: String in words.split(" "):
		var longer: String = w if line == "" else line + " " + w
		if wide(longer) > width and line != "":
			out.append(line)
			line = w
		else:
			line = longer
	out.append(line)
	return out


static func para(on: CanvasItem, at: Vector2, words: String, width: float, colour: Color = TEXT) -> float:
	var y: float = at.y
	for l: String in fold(words, width):
		text(on, Vector2(at.x, y), l, colour)
		y += LINE
	return y


static func icon(on: CanvasItem, id: String, at: Vector2, grey: bool = false, big: int = 1) -> void:
	on.draw_texture_rect_region(Art.tex("icons"), Rect2(at, Vector2(26, 26) * big), Rect2(Art.icon_index(id) * 26, 0, 26, 26), Color(1, 1, 1, 0.4) if grey else Color.WHITE)
