class_name TextBand
extends RefCounted
## The dark band behind words that lie over the world (the UI plan's U1, 2026-12-04): the news
## at the top, the prompt and the message line at the bottom, build mode's words, and the name of
## what is in hand. Pure: where the band lies, worked out from how wide the longest line is and
## how many lines there are. It hugs the words, with PAD on each side and PAD_Y above and below,
## in whole pixels. WordBand draws it.

## How far the band reaches past the words on the left and the right (px).
const PAD: int = 5
## How far it reaches above the first line and below the last (px).
const PAD_Y: int = 1


## The band behind `lines` lines of words centred on `centre_x`, the widest `width` px, the first
## line's top at `top`, each line `line_height` px. An empty rectangle when there are no words.
static func rect_for(width: float, lines: int, centre_x: float, top: float, line_height: float) -> Rect2:
	var wide: float = ceilf(width)
	return rect_from(wide, lines, roundf(centre_x - wide / 2.0), top, line_height)


## The same band, for words whose left edge is at `left`.
static func rect_from(width: float, lines: int, left: float, top: float, line_height: float) -> Rect2:
	if width <= 0.0 or lines <= 0:
		return Rect2()
	var x: float = floorf(left) - PAD
	var y: float = floorf(top) - PAD_Y
	var wide: float = ceilf(width) + PAD * 2
	var high: float = ceilf(line_height) * lines + PAD_Y * 2
	return Rect2(x, y, wide, high)
