class_name QuestMarks
extends RefCounted
## The marks the quest tracker and the quest log draw in code (the UI plan's step 2, T1 and T4):
## a box before each objective, ticked when it is done, and the small pennant of the quest shown
## on the screen. No new art: each is a few rectangles of whole pixels, worked out here (pure, for
## tests) and drawn by `draw_box()` and `draw_pennant()` on any CanvasItem.

## A box's side (px), and how far an objective's words stand right of where its box begins.
const BOX: int = 7
const INDENT: float = 10.0
## How far down a line of words (11 px of the 8 px face) its box begins.
const BOX_DROP: float = 2.0
## The pennant: its pole's height, and its flag's widths from the top down; how far right of the
## words it stands and how far down their line.
const POLE: int = 8
const FLAG: Array[int] = [4, 3, 2, 1]
const PENNANT_GAP: float = 3.0
const PENNANT_DROP: float = 1.0
## How wide the pennant is with its gap before it (px): room a title leaves for it.
const PENNANT_ROOM: float = PENNANT_GAP + 5.0

## The box's rim while its objective waits, once it is done, and the tick.
const RIM: Color = Color(0.95, 0.92, 0.8)
const RIM_DONE: Color = Color(0.62, 0.6, 0.52)
const TICK: Color = PanelFrame.GOLD
const PENNANT: Color = PanelFrame.GOLD
## The words of an objective done, dimmed.
const DONE_WORDS: Color = Color(0.62, 0.6, 0.52)


## The rim of a box whose top-left corner is `at`: four one-pixel sides.
static func rim(at: Vector2) -> Array[Rect2]:
	var side: float = float(BOX)
	return [
		Rect2(at, Vector2(side, 1.0)),
		Rect2(at + Vector2(0.0, side - 1.0), Vector2(side, 1.0)),
		Rect2(at + Vector2(0.0, 1.0), Vector2(1.0, side - 2.0)),
		Rect2(at + Vector2(side - 1.0, 1.0), Vector2(1.0, side - 2.0)),
	]


## The tick inside a box at `at`: a short stroke down and a long one up, a pixel each.
static func tick(at: Vector2) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for point: Vector2i in [Vector2i(1, 3), Vector2i(2, 4), Vector2i(3, 5), Vector2i(4, 4), Vector2i(5, 3), Vector2i(5, 2), Vector2i(5, 1)]:
		out.append(Rect2(at + Vector2(point), Vector2.ONE))
	return out


## The pennant whose pole's top is `at`: the pole, then its flag, a row at a time.
static func pennant(at: Vector2) -> Array[Rect2]:
	var out: Array[Rect2] = [Rect2(at, Vector2(1.0, float(POLE)))]
	for row: int in FLAG.size():
		out.append(Rect2(at + Vector2(1.0, float(row)), Vector2(float(FLAG[row]), 1.0)))
	return out


## Where a line's box begins, for a line of words whose top-left is `line_at`.
static func box_at(line_at: Vector2) -> Vector2:
	return line_at + Vector2(0.0, BOX_DROP)


## Where the pennant stands after words `words_width` wide whose top-left is `line_at`.
static func pennant_at(line_at: Vector2, words_width: float) -> Vector2:
	return line_at + Vector2(words_width + PENNANT_GAP, PENNANT_DROP)


static func draw_box(canvas: CanvasItem, at: Vector2, done: bool) -> void:
	for part: Rect2 in rim(at):
		canvas.draw_rect(part, RIM_DONE if done else RIM)
	if done:
		for part: Rect2 in tick(at):
			canvas.draw_rect(part, TICK)


static func draw_pennant(canvas: CanvasItem, at: Vector2) -> void:
	for part: Rect2 in pennant(at):
		canvas.draw_rect(part, PENNANT)
