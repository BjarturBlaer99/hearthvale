class_name ScreenEffects
extends ColorRect
## The look over the whole screen of an area (the shaders plan, docs/progress/shaders-plan.md):
## one rectangle the size of the picture on a canvas layer of its own (LAYER), above the world
## and under the HUD (AreaHud, at layer 2) and build mode's ghost, whose shader reads what the
## world drew (the screen's texture) and lays the look over it. ScreenLook holds its numbers and
## the same sums. For show only: it changes no timing, hit, collision or light the rules read.
##
## - Step 1, the vignette: the corners darken a little, worked once per game pixel, so the
##   output comes in whole pixels like the art (the screen is drawn at the window's size).
## - Step 2, the grade: outdoors each colour is moved by the hour's shift (ScreenLook.grade_at,
##   handed over by the area as the clock moves), most in the middle tones and not at all at
##   white or black (ScreenLook.graded). It is worked on each pixel's own colour, which is
##   already one colour a game pixel.
## - The world's CanvasModulate and lights act on layer 0 only: this layer is neither tinted nor
##   lit. It never takes a click (mouse_filter: ignore).
## - Settings' "Screen effects: Off", or an area where the look does nothing (the crypt), hides
##   it: the screen is then exactly as it was before the plan.
## No autoload is named here, so tool scripts (tools/screen_check.gd) can make one.

## The canvas layer it is drawn on: over the world (0), under the HUD and the ghost (2).
const LAYER: int = 1
## The size of the picture the game draws, in game pixels.
const PICTURE: Vector2 = Vector2(640, 360)
const CODE: String = """
shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform vec2 picture = vec2(640.0, 360.0);
uniform float vignette_from = 0.55;
uniform float vignette_corner = 0.12;
uniform vec3 grade_shift = vec3(0.0);

void fragment() {
	// COLOR holds the rectangle's own white: the world is read from the screen instead.
	vec3 seen = texture(screen, SCREEN_UV).rgb;
	// The grade: most in the middle tones, nothing at white or black.
	float luma = clamp(dot(seen, vec3(0.299, 0.587, 0.114)), 0.0, 1.0);
	seen = clamp(seen + grade_shift * (4.0 * luma * (1.0 - luma)), 0.0, 1.0);
	// The game pixel this window pixel belongs to: the vignette is one value a pixel.
	vec2 half_picture = picture * 0.5;
	vec2 at = floor(UV * picture) + vec2(0.5);
	float share = length(at - half_picture) / length(half_picture);
	float past = clamp((share - vignette_from) / (1.0 - vignette_from), 0.0, 1.0);
	float shade = 1.0 - vignette_corner * smoothstep(0.0, 1.0, past);
	COLOR = vec4(seen * shade, 1.0);
}
"""

## The numbers it draws with, and whether the area is a `dark` one.
var look: ScreenLook
var dark: bool = false
## Whether the player wants it (Settings' "Screen effects").
var enabled: bool = true

static var _shader: Shader


## The look for an area, on its own canvas layer (named "ScreenEffects"): add the layer to the
## area. `dark` is the area's `dark`.
static func make(screen_look: ScreenLook, is_dark: bool, wanted: bool = true) -> CanvasLayer:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "ScreenEffects"
	layer.layer = LAYER
	var rect: ScreenEffects = ScreenEffects.new()
	rect.look = screen_look
	rect.dark = is_dark
	rect.enabled = wanted
	layer.add_child(rect)
	rect.refresh()
	return layer


## The ScreenEffects on a layer `make()` made, or null.
static func of(layer: CanvasLayer) -> ScreenEffects:
	if layer == null:
		return null
	for child: Node in layer.get_children():
		if child is ScreenEffects:
			return child
	return null


func _init() -> void:
	name = "Look"
	color = Color.WHITE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2.ZERO
	size = PICTURE
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
	var made: ShaderMaterial = ShaderMaterial.new()
	made.shader = _shader
	material = made


## Turns it on or off (Settings' "Screen effects").
func set_enabled(now: bool) -> void:
	enabled = now
	refresh()


## Sets the grade's shift for this moment (ScreenLook.grade_at: none indoors or in the dark).
func set_grade(shift: Vector3) -> void:
	var made: ShaderMaterial = material
	if made.get_shader_parameter(&"grade_shift") == shift:
		return
	made.set_shader_parameter(&"grade_shift", shift)


## The grade's shift the shader has now (for tests).
func grade() -> Vector3:
	var shift: Variant = (material as ShaderMaterial).get_shader_parameter(&"grade_shift")
	return shift if shift is Vector3 else Vector3.ZERO


## Hands the numbers to the shader, and shows it only when it is wanted and does something.
func refresh() -> void:
	var made: ShaderMaterial = material
	if look != null:
		made.set_shader_parameter(&"picture", PICTURE)
		made.set_shader_parameter(&"vignette_from", look.vignette_from)
		made.set_shader_parameter(&"vignette_corner", look.corner_for(dark))
	visible = enabled and look != null and not look.does_nothing(dark)


## What the shader's vignette is now (for tests): how much darker the corners are.
func corner() -> float:
	return float((material as ShaderMaterial).get_shader_parameter(&"vignette_corner"))
