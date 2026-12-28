class_name Villager
extends Talkable
## A villager who stands in one spot and talks. Their name comes from their conversation (the
## start node's speaker, through the dialogue's "speakers" map). Pixel art
## (gameplay/art/villager.png): each villager is a figure of their own from the art pack (the
## farm-look plan, phase D: F5, "Eight faces"), named by `figure`. Three more stand at the sheet's end
## since the wasteland pivot's N10: Gleaner Maud, Nell and Liftkeeper Hod, who stand still. They are the pack's short
## people (F3), standing at the foot of a frame as tall as the hero's, feet in the middle of the
## cell as before. They breathe and blink in their own time (Idling), for show only.
## One who stands out of doors walks about a patch round where they stand (`reach`; a Wander,
## set up by the area, which also keeps the cells they hold; docs/progress/wandering-villagers-plan.md).
## Walking, and standing facing up or to the side, they are drawn from villager_walk.png
## (WALKERS: PixelLab characters made from their own front pictures, W3); facing the viewer they
## stand, breathe and blink as before. A figure with no walking pictures walks in its front
## picture with a small hop at each step.

const SHEET: Texture2D = preload("res://gameplay/art/villager.png")
## The figures, in the sheet's order: each has three frames, resting, breathing out and blinking.
const FIGURES: Array[StringName] = [&"bram", &"tilda", &"wenna", &"pip", &"rolf", &"oda", &"edda", &"henrik", &"maud", &"nell", &"hod"]
## Frames in the order the tool paints them (a test checks).
const FRAMES: Dictionary = {
	&"bram": 0, &"bram_breathe": 1, &"bram_blink": 2,
	&"tilda": 3, &"tilda_breathe": 4, &"tilda_blink": 5,
	&"wenna": 6, &"wenna_breathe": 7, &"wenna_blink": 8,
	&"pip": 9, &"pip_breathe": 10, &"pip_blink": 11,
	&"rolf": 12, &"rolf_breathe": 13, &"rolf_blink": 14,
	&"oda": 15, &"oda_breathe": 16, &"oda_blink": 17,
	&"edda": 18, &"edda_breathe": 19, &"edda_blink": 20,
	&"henrik": 21, &"henrik_breathe": 22, &"henrik_blink": 23,
	&"maud": 24, &"maud_breathe": 25, &"maud_blink": 26,
	&"nell": 27, &"nell_breathe": 28, &"nell_blink": 29,
	&"hod": 30, &"hod_breathe": 31, &"hod_blink": 32,
}
const SIZE: Vector2i = Vector2i(16, 32)
## The pictures of those who walk about: for each of WALKERS, in order, walking down, up and to
## the side (facing left) six frames each, then standing facing up and to the side.
const WALK_SHEET: Texture2D = preload("res://gameplay/art/villager_walk.png")
const WALKERS: Array[StringName] = [&"pip", &"rolf", &"oda", &"edda", &"henrik"]
const WALK_SIZE: Vector2i = Vector2i(32, 32)
## A walk's frames, and how far they walk to a frame (six to two cells).
const WALK_STEPS: int = 6
const STRIDE: float = 32.0 / WALK_STEPS
## The frames of WALK_SHEET by name (a test checks them against art/sheets.json).
static var WALK_FRAMES: Dictionary = _walk_frames()
## What each look of Idling adds to the frame's name.
const LOOKS: Dictionary = {Idling.Look.REST: "", Idling.Look.BREATHE: "_breathe", Idling.Look.BLINK: "_blink"}
## How far the figure is drawn up from the bottom of its cell, so its feet are mid-cell (signs
## stand the same way).
const LIFT: float = 5.0
## Where the feet are, down from the top of the cell.
const FEET_Y: float = 14.0 - LIFT
## How high the hop of a step is, in px, and how far apart the hops are (two to a cell).
const HOP: float = 1.0
const HOP_EVERY: float = 8.0

## Which figure of the sheet is theirs (one of FIGURES; any other name shows the first).
@export var figure: StringName = &"pip"
## How far they walk from where the scene stands them, in cells each way; 0 stands still (the
## villagers indoors).
@export var reach: int = 0

## Whether they are here. A villager who stands outdoors goes home for the night (P2e): the area
## keeps their hours, and frees their cell while they are away.
var present: bool = true

## How they walk about, once the area has set it up (null for one who stands still).
var wander: Wander = null

## How far they have walked since the area loaded, px (which frame of the walk shows).
var _walked: float = 0.0
var _idling: Idling
var _look: Idling.Look = Idling.Look.REST


func _ready() -> void:
	# Walked every frame, not in the physics step: left out of the physics interpolation (the
	# polish plan's step C), so it moves as smoothly as the screen shows.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_idling = Idling.new(Idling.phase_of(cell()))
	_look = _idling.look()


func _process(delta: float) -> void:
	_idling.tick(delta)
	if _idling.look() != _look:
		_look = _idling.look()
		queue_redraw()


## Sets up their walk: `cells` is their patch (the area works it out), `rng` its random numbers.
func set_up_wander(cells: Array[Vector2i], rng: RandomNumberGenerator) -> void:
	wander = Wander.new(cell(), cells, rng)
	position = wander.position


## Whether they walk about (once set up).
func wanders() -> bool:
	return wander != null


## Moves them on by `delta` (see Wander.step()). Returns whether the cells they hold changed.
func walk(delta: float, blocked: Callable, hold: bool) -> bool:
	if wander == null or not present:
		return false
	var facing: Vector2i = wander.facing
	var changed: bool = wander.step(delta, blocked, hold)
	if position != wander.position:
		_walked += position.distance_to(wander.position)
		position = wander.position
		queue_redraw()
	elif facing != wander.facing:
		queue_redraw()
	return changed


## The cells nobody else may enter: theirs, and while they step the next too.
func held_cells() -> Array[Vector2i]:
	if wander == null:
		return [cell()]
	return wander.held_cells()


## Turns them to whoever speaks to them from `at`.
func face_toward(at: Vector2i) -> void:
	if wander != null:
		wander.face_toward(at)
		queue_redraw()


## The cell they stand in, or are leaving while they step.
func cell() -> Vector2i:
	if wander != null:
		return wander.cell()
	return super()


## How far up the picture is drawn this moment: a small hop at each half of a step, for a figure
## with no walking pictures.
func hop() -> float:
	if wander == null or not wander.is_walking() or WALKERS.has(figure):
		return 0.0
	var gone: float = position.distance_to(Vector2(wander.cell() * GridBody.TILE))
	return HOP if fmod(gone, HOP_EVERY) >= HOP_EVERY * 0.5 else 0.0


## The frame of the sheet showing now: this villager's figure, resting, breathing out or blinking.
func frame() -> StringName:
	var own: StringName = figure if FIGURES.has(figure) else FIGURES[0]
	return StringName(String(own) + str(LOOKS[_look]))


## The frame of WALK_SHEET showing now, and whether it is mirrored (facing right), or -1 when
## the front picture of SHEET shows (standing facing the viewer, or a figure with no walking
## pictures).
func walk_frame() -> Vector2i:
	if wander == null:
		return Vector2i(-1, 0)
	return Villager.walk_frame_of(figure, wander.facing, wander.is_walking(), _walked)


## Which frame of WALK_SHEET a `figure` facing `facing` shows, walking or standing, having walked
## `walked` px: (frame, 1 if mirrored), or (-1, 0) for the front picture of SHEET.
static func walk_frame_of(who: StringName, facing: Vector2i, walking: bool, walked: float) -> Vector2i:
	var row: String = "down" if facing == Vector2i.DOWN else ("up" if facing == Vector2i.UP else "side")
	if not WALKERS.has(who) or (row == "down" and not walking):
		return Vector2i(-1, 0)
	var name: String = "%s_%s" % [who, row]
	if walking:
		name += "_%d" % (int(walked / STRIDE) % WALK_STEPS + 1)
	return Vector2i(int(WALK_FRAMES[StringName(name)]), 1 if facing == Vector2i.RIGHT else 0)


static func _walk_frames() -> Dictionary:
	var out: Dictionary = {}
	var index: int = 0
	for who: StringName in WALKERS:
		for row: String in ["down", "up", "side"]:
			for step: int in WALK_STEPS:
				out[StringName("%s_%s_%d" % [who, row, step + 1])] = index
				index += 1
		for row: String in ["up", "side"]:
			out[StringName("%s_%s" % [who, row])] = index
			index += 1
	return out


## Sends them home, or brings them back.
## Sent home, one who walks about is back where the scene stands them when they come.
func set_present(here: bool) -> void:
	present = here
	visible = here
	if not here and wander != null:
		wander.reset()
		position = wander.position


## Gone home, they are nowhere to be talked to.
## Stepping, they are in both cells.
func covers(at: Vector2i) -> bool:
	return present and held_cells().has(at)


func display_name() -> String:
	var data: Dictionary = dialogue()
	var nodes: Variant = data.get("nodes", {})
	var start: Variant = (nodes as Dictionary).get(str(data.get("start", "")), {}) if typeof(nodes) == TYPE_DICTIONARY else {}
	var speaker: String = str((start as Dictionary).get("speaker", "")) if typeof(start) == TYPE_DICTIONARY else ""
	var shown: String = DialogueRunner.speaker_name_of(data, speaker)
	return shown if not shown.is_empty() else String(name)


func prompt() -> String:
	return "Talk to %s" % display_name()


func _draw() -> void:
	SoftShadow.draw(self, Vector2(8, FEET_Y - 1.0), Vector2(6, 2.5), 1.1)
	var walking: Vector2i = walk_frame()
	if walking.x >= 0:
		SpriteSheet.draw(self, WALK_SHEET, walking.x, WALK_SIZE, Vector2(8 - WALK_SIZE.x / 2, FEET_Y - WALK_SIZE.y + 1), walking.y == 1)
		return
	SpriteSheet.draw(self, SHEET, FRAMES[frame()], SIZE, Vector2(0, FEET_Y - SIZE.y + 1 - hop()))
