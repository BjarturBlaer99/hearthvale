class_name ScreenLook
extends RefCounted
## The look laid over the whole screen of an area (the shaders plan, docs/progress/shaders-plan.md),
## read from data (data/rules/screen.json). Pure: the numbers, and the same sums the screen's
## shader does (ScreenEffects), so tests can hold them. For show only: nothing in play reads it.
##
## The vignette (step 1): the corners of the picture darken, by multiplying, never brightening.
## Nothing within `vignette_from` of the half-diagonal from the middle, then a smooth fall to
## `vignette_corner` darker at the very corners. It is worked once per game pixel (of the 640x360
## picture), so it comes in whole pixels like the art. A `dark` area (the crypt) has none: what
## the rules say is lit looks as lit as they say.
##
## The grade (step 2): outdoors, each colour is moved a little by the hour's `shift` (warm by
## day, cool at night, eased between the rules' times as the day's light is), weighted by how far
## it is from both black and white (`grade_weight()`): most in the middle tones, nothing at pure
## white (noon's white light stays white: "Daylight only") and nothing at black (the dark stays
## dark). Indoors, underground and in a `dark` area there is none: their ambient colours set their
## mood already.

const DEFAULTS: Dictionary = {"vignette": {"from": 0.55, "corner": 0.12}}
## How a colour's brightness is reached from its parts (the shader's own).
const LUMA: Vector3 = Vector3(0.299, 0.587, 0.114)
## The most a grade's shift may move a part (the rules are refused past it).
const MOST_SHIFT: float = 0.1

## How far from the middle the darkening begins, as a share of the half-diagonal (0 to 1).
var vignette_from: float
## How much darker the very corners are (0 none, 1 black).
var vignette_corner: float
## The grade: [minute of the day (since the midnight the day began on), shift (Vector3)], in order.
var grade: Array = []


## `day_starts` is the minute the day begins (DayClock.starts): a time before it is in the small
## hours, after midnight.
func _init(rules: Dictionary = {}, day_starts: int = 360) -> void:
	var vignette: Dictionary = rules.get("vignette", DEFAULTS["vignette"]) if rules.get("vignette") is Dictionary else DEFAULTS["vignette"]
	vignette_from = clampf(float(vignette.get("from", DEFAULTS["vignette"]["from"])), 0.0, 0.99)
	vignette_corner = clampf(float(vignette.get("corner", DEFAULTS["vignette"]["corner"])), 0.0, 1.0)
	if problems_of_grade(rules.get("grade", []), day_starts).is_empty():
		for stop: Dictionary in rules.get("grade", []):
			var at: int = DayClock.parse(str(stop["at"]))
			var shift: Array = stop["shift"]
			grade.append([at + DayClock.DAY if at < day_starts else at, Vector3(float(shift[0]), float(shift[1]), float(shift[2]))])


## The grade's shift at `minute` (since the midnight the day began on) in a place that is
## `outdoors` or not, `dark` or not: none but outdoors, and none in the dark. Between two of the
## rules' times it is between their shifts.
func grade_at(minute: float, outdoors: bool, dark: bool = false) -> Vector3:
	if not outdoors or dark or grade.is_empty():
		return Vector3.ZERO
	if minute <= float(grade[0][0]):
		return grade[0][1]
	for i: int in range(1, grade.size()):
		if minute <= float(grade[i][0]):
			var share: float = (minute - float(grade[i - 1][0])) / maxf(float(grade[i][0]) - float(grade[i - 1][0]), 1.0)
			return (grade[i - 1][1] as Vector3).lerp(grade[i][1], share)
	return grade[-1][1]


## How much of a shift a colour of brightness `luma` takes: 1 in the middle tones, 0 at black
## and at white.
static func grade_weight(luma: float) -> float:
	var l: float = clampf(luma, 0.0, 1.0)
	return 4.0 * l * (1.0 - l)


## `color` graded by `shift` (the shader's own sum): moved by the shift as much as its brightness
## lets it, kept between 0 and 1. Its alpha is kept.
static func graded(color: Color, shift: Vector3) -> Color:
	var weight: float = grade_weight(color.r * LUMA.x + color.g * LUMA.y + color.b * LUMA.z)
	return Color(clampf(color.r + shift.x * weight, 0.0, 1.0), clampf(color.g + shift.y * weight, 0.0, 1.0), clampf(color.b + shift.z * weight, 0.0, 1.0), color.a)


## How much darker the corners are in an area: none in a `dark` one.
func corner_for(dark: bool) -> float:
	return 0.0 if dark else vignette_corner


## Whether the look changes nothing at all in an area (then the screen is left as it is): in a
## dark one there is no vignette and no grade.
func does_nothing(dark: bool) -> bool:
	return corner_for(dark) <= 0.0 and (dark or grade.is_empty())


## What the game pixel `pixel` (whole numbers, 0 to `picture` - 1) of a picture of `picture`
## pixels is multiplied by: 1 in the middle, 1 - `corner` at most. The shader's own sum.
func vignette_at(pixel: Vector2, picture: Vector2, corner: float = -1.0) -> float:
	var dark_corner: float = vignette_corner if corner < 0.0 else corner
	var half: Vector2 = picture * 0.5
	var share: float = (pixel.floor() + Vector2(0.5, 0.5) - half).length() / half.length()
	var past: float = clampf((share - vignette_from) / (1.0 - vignette_from), 0.0, 1.0)
	return 1.0 - dark_corner * smoothstep(0.0, 1.0, past)


## What is wrong with `rules` as the screen's rules, in words: nothing, if they can be used.
static func problems(rules: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	if not rules.get("vignette") is Dictionary:
		out.append("'vignette' must be an object with 'from' and 'corner'.")
		return out
	var vignette: Dictionary = rules["vignette"]
	if not _is_number(vignette.get("from")) or float(vignette["from"]) < 0.0 or float(vignette["from"]) >= 1.0:
		out.append("'vignette.from' must be a share from 0 up to (not including) 1.")
	if not _is_number(vignette.get("corner")) or float(vignette["corner"]) < 0.0 or float(vignette["corner"]) > 1.0:
		out.append("'vignette.corner' must be a share from 0 to 1.")
	out.append_array(problems_of_grade(rules.get("grade", [])))
	return out


## What is wrong with `grade` (the rules' list of shifts by the hour, in the order of a day that
## begins at `day_starts`), in words. Left out, there is no grade.
static func problems_of_grade(grade: Variant, day_starts: int = 360) -> PackedStringArray:
	var out: PackedStringArray = []
	var last: int = -1
	if typeof(grade) != TYPE_ARRAY:
		out.append("'grade' must be a list of shifts, each with an 'at' and a 'shift'.")
		return out
	for stop: Variant in grade:
		var at: int = DayClock.parse(str((stop as Dictionary).get("at", ""))) if typeof(stop) == TYPE_DICTIONARY else -1
		var shift: Variant = (stop as Dictionary).get("shift") if typeof(stop) == TYPE_DICTIONARY else null
		if at < 0 or typeof(shift) != TYPE_ARRAY or (shift as Array).size() != 3:
			out.append("every entry in 'grade' needs an 'at' (a time of day) and a 'shift' of three numbers.")
			continue
		for part: Variant in shift:
			if not _is_number(part) or absf(float(part)) > MOST_SHIFT:
				out.append("the grade at %s: each part of 'shift' must be a number from -%s to %s." % [str(stop["at"]), MOST_SHIFT, MOST_SHIFT])
				break
		var in_this_day: int = at + DayClock.DAY if at < day_starts else at
		if in_this_day <= last:
			out.append("the grade at %s is out of order: list it from the day's start to its end." % str(stop["at"]))
		last = in_this_day
	return out


static func _is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT
