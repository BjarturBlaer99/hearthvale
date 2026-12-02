class_name EnergyBar
extends Control
## The hero's energy as a bar (GDD §5), under the hearts in the HUD's corner: a gold bolt, then
## a framed bar (new art, step 4: PixelLab's UI sheet's bolt, wood and green, cut in segments) that empties from the right and turns from green to amber to red as it runs
## low. Drawn in whole pixels. It only shows what it is told; the energy rules come in P2, and
## until then the HUD keeps it hidden.

## The bar's inside, in pixels.
const WIDTH: int = 64
const HEIGHT: int = 5
## Where the bar starts, after the leaf.
const BAR_X: float = 9.0
## At or under this share of the whole, energy counts as low.
const LOW: float = 0.25
## The Ninja Adventure pack's colours (the farm look's phase C): its grass green, its gold and
## its heart red, in a slot of its dark slate framed in its wood's orange. Brightened with the
## world since the polish plan's D6 (the vibrant plan's change).
const FULL_COLOR: Color = Color("54c93c")
const MID_COLOR: Color = Color("fee6b2")
const LOW_COLOR: Color = Color("ef300e")
const SHINE: Color = Color(1.0, 1.0, 1.0, 0.28)
const BACK: Color = Color("444453")
const FRAME: Color = Color("ffbb2c")
## The line between two segments of the bar, darker than what fills it.
const SEGMENT: int = 8
const SEGMENT_LINE: Color = Color(0.0, 0.0, 0.0, 0.22)
const BOLT: Array[String] = [
	"....oo.",
	"...oYo.",
	"..oYo..",
	".oYYYo.",
	"..oYo..",
	".oYo...",
	".oo....",
]
const BOLT_COLORS: Dictionary = {"o": Color("162929"), "Y": Color("fef0b9")}

var _current: float = 0.0
var _maximum: float = 1.0
## The energy under which he is tired, as the rules say it (25, whatever the bar's size), or
## below 0 for none told: then a quarter of the bar.
var _low: float = -1.0


func _init() -> void:
	custom_minimum_size = Vector2(BAR_X + WIDTH + 2.0, HEIGHT + 2.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## `low` is where he tires, in energy (the rules' `low.below`); left out, a quarter of the bar.
## Since the bar became 150 (2026-12-01) the two are not the same: the rules' line is kept.
func set_energy(current: float, maximum: float, low: float = -1.0) -> void:
	_current = clampf(current, 0.0, maxf(maximum, 0.0))
	_maximum = maxf(maximum, 0.001)
	_low = low
	queue_redraw()


## How full it is, 0 to 1.
func fraction() -> float:
	return clampf(_current / _maximum, 0.0, 1.0)


func is_low() -> bool:
	if _low >= 0.0:
		return _current < _low
	return fraction() <= LOW


## Where it turns red, in energy.
func low_mark() -> float:
	return _low if _low >= 0.0 else _maximum * LOW


## The colour it is drawn in now: red when he is tired, else as `color_for()` says.
func shown_color() -> Color:
	return LOW_COLOR if is_low() else color_for(maxf(fraction(), LOW + 0.001))


## How many pixels of a bar `width` wide are filled at `share` (0 to 1): none only when empty,
## all only when full.
static func filled_pixels(share: float, width: int) -> int:
	if share <= 0.0:
		return 0
	if share >= 1.0:
		return width
	return clampi(roundi(share * float(width)), 1, width - 1)


## Green when there's plenty, amber under a half, red when low.
static func color_for(share: float) -> Color:
	if share <= LOW:
		return LOW_COLOR
	return MID_COLOR if share < 0.5 else FULL_COLOR


func _draw() -> void:
	for y: int in BOLT.size():
		for x: int in BOLT[y].length():
			var pixel: String = BOLT[y][x]
			if pixel != ".":
				draw_rect(Rect2(x, y, 1, 1), BOLT_COLORS[pixel])
	draw_rect(Rect2(BAR_X, 0.0, WIDTH + 2.0, HEIGHT + 2.0), FRAME)
	draw_rect(Rect2(BAR_X + 1.0, 1.0, WIDTH, HEIGHT), BACK)
	var filled: int = filled_pixels(fraction(), WIDTH)
	if filled > 0:
		draw_rect(Rect2(BAR_X + 1.0, 1.0, filled, HEIGHT), shown_color())
		draw_rect(Rect2(BAR_X + 1.0, 1.0, filled, 1.0), SHINE)
		for at: int in range(SEGMENT, filled, SEGMENT):
			draw_rect(Rect2(BAR_X + 1.0 + at, 1.0, 1.0, HEIGHT), SEGMENT_LINE)
