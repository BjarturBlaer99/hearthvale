class_name BowOverlay
extends Sprite2D
## A scavenged bow over the hero's own bow while he shoots with it (the wasteland pivot, N9): a
## frame of HeldBows.SHEET, a child of his sprite and exactly over his frame, so it moves, hops,
## shrinks, blinks and is tinted with him; mirrored as he is. For show only: it changes nothing
## of the shot. PlayerController shows it.

## The frame shown, or -1 while there is none (no shot, or the plain Bow's).
var frame_index: int = -1


func _init() -> void:
	name = "BowOverlay"
	texture = HeldBows.SHEET
	centered = false
	region_enabled = true
	visible = false


## Shows `frame` (HeldBows), mirrored when `flipped`; -1 hides it.
func show_frame(frame: int, flipped: bool) -> void:
	frame_index = frame
	visible = frame >= 0
	if frame < 0:
		return
	region_rect = HeldBows.region_of(frame)
	flip_h = flipped
