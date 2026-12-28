class_name ThirstBar
extends Control
## The hero's thirst as a short bar (the wasteland pivot, N4; GDD §6), under the energy bar in
## the HUD's corner: a drop, then a framed bar that empties from the right as he dries out, blue
## while he has drunk and red once he is thirsty (the rules' line, told by the area). Drawn in
## whole pixels, in the palette's colours. It only shows what it is told.

## The bar's inside, in pixels: shorter than the energy bar's 64.
const WIDTH: int = 40
const HEIGHT: int = 3
## Where the bar starts, after the drop: the energy bar's own start, so the two line up.
const BAR_X: float = EnergyBar.BAR_X
## The palette's water blue, and the energy bar's red, slate and frame.
const FULL_COLOR: Color = Color("5b7eb2")
const LOW_COLOR: Color = EnergyBar.LOW_COLOR
const SHINE: Color = Color(1.0, 1.0, 1.0, 0.28)
const BACK: Color = EnergyBar.BACK
const FRAME: Color = EnergyBar.FRAME
const DROP: Array[String] = [
	"...o...",
	"..oBo..",
	".oBBBo.",
	".oWBBo.",
	"..ooo..",
]
const DROP_COLORS: Dictionary = {"o": Color("162929"), "B": Color("5b7eb2"), "W": Color("cbcfba")}

var _current: float = 1.0
var _maximum: float = 1.0
## The thirst under which he is thirsty, as the rules say it; below 0 for none told.
var _low: float = -1.0


func _init() -> void:
	custom_minimum_size = Vector2(BAR_X + WIDTH + 2.0, HEIGHT + 2.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## `low` is where he is thirsty (the rules' `thirsty.below`).
func set_thirst(current: float, maximum: float, low: float = -1.0) -> void:
	_current = clampf(current, 0.0, maxf(maximum, 0.0))
	_maximum = maxf(maximum, 0.001)
	_low = low
	queue_redraw()


## How full it is, 0 to 1.
func fraction() -> float:
	return clampf(_current / _maximum, 0.0, 1.0)


## Whether it shows him thirsty.
func is_low() -> bool:
	return _low >= 0.0 and _current < _low


## The colour it is drawn in now.
func shown_color() -> Color:
	return LOW_COLOR if is_low() else FULL_COLOR


## How many of its pixels are filled.
func filled() -> int:
	return EnergyBar.filled_pixels(fraction(), WIDTH)


func _draw() -> void:
	for y: int in DROP.size():
		for x: int in DROP[y].length():
			var pixel: String = DROP[y][x]
			if pixel != ".":
				draw_rect(Rect2(x, y, 1, 1), DROP_COLORS[pixel])
	draw_rect(Rect2(BAR_X, 0.0, WIDTH + 2.0, HEIGHT + 2.0), FRAME)
	draw_rect(Rect2(BAR_X + 1.0, 1.0, WIDTH, HEIGHT), BACK)
	var full: int = filled()
	if full > 0:
		draw_rect(Rect2(BAR_X + 1.0, 1.0, full, HEIGHT), shown_color())
		draw_rect(Rect2(BAR_X + 1.0, 1.0, full, 1.0), SHINE)
