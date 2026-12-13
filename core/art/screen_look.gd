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

const DEFAULTS: Dictionary = {"vignette": {"from": 0.55, "corner": 0.12}}

## How far from the middle the darkening begins, as a share of the half-diagonal (0 to 1).
var vignette_from: float
## How much darker the very corners are (0 none, 1 black).
var vignette_corner: float


func _init(rules: Dictionary = {}) -> void:
	var vignette: Dictionary = rules.get("vignette", DEFAULTS["vignette"]) if rules.get("vignette") is Dictionary else DEFAULTS["vignette"]
	vignette_from = clampf(float(vignette.get("from", DEFAULTS["vignette"]["from"])), 0.0, 0.99)
	vignette_corner = clampf(float(vignette.get("corner", DEFAULTS["vignette"]["corner"])), 0.0, 1.0)


## How much darker the corners are in an area: none in a `dark` one.
func corner_for(dark: bool) -> float:
	return 0.0 if dark else vignette_corner


## Whether the look changes nothing at all in an area (then the screen is left as it is).
func does_nothing(dark: bool) -> bool:
	return corner_for(dark) <= 0.0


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
	return out


static func _is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT
