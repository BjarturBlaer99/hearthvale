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
## - Step 3, the glow: the area hands over the lights it shows (set_lights); ScreenLook.emitters()
##   picks the GLOW ones that bloom and puts them on the screen with the world's canvas transform
##   as it is just before the frame is drawn (RenderingServer.frame_pre_draw), so the bloom sits
##   on its lamp while the camera moves. It is worked once per art pixel (a game pixel outdoors,
##   two indoors and underground, where the camera's zoom is 2) from the art pixels' own colours,
##   so it comes in whole pixels like the art. Light spills only from pixels that are bright
##   already, onto those that are not: the crypt's dark stays dark where no flame is near.
## - The world's CanvasModulate and lights act on layer 0 only: this layer is neither tinted nor
##   lit. It never takes a click (mouse_filter: ignore).
## - Settings' "Screen effects: Off", or an area where the look does nothing (the crypt with no
##   light that blooms), hides it: the screen is then exactly as it was before the plan.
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
// The glow: each emitter's place and bloom circle (screen px) and its strength, its colour; the
// art pixel's size (the camera's zoom) and where the art's pixels begin (screen px).
uniform vec4 emitter_at[14];
uniform vec3 emitter_color[14];
uniform int emitter_count = 0;
uniform float art_pixel = 1.0;
uniform vec2 art_origin = vec2(0.0);
uniform float glow_threshold = 0.7;

float over(vec3 c) {
	return clamp((max(c.r, max(c.g, c.b)) - glow_threshold) / (1.0 - glow_threshold), 0.0, 1.0);
}

void fragment() {
	// How far the screen's texture moves for one game pixel (worked before any branch).
	vec2 per_game = vec2(dFdx(SCREEN_UV.x) / dFdx(UV.x), dFdy(SCREEN_UV.y) / dFdy(UV.y)) / picture;
	// COLOR holds the rectangle's own white: the world is read from the screen instead.
	vec3 seen = texture(screen, SCREEN_UV).rgb;
	vec2 game = UV * picture;
	// The glow: inside an emitter's bloom circle, the bright pixels round this art pixel spill
	// into it in the emitter's colour. Worked once per art pixel, from art pixels' own colours.
	if (emitter_count > 0) {
		vec2 art = (floor((game - art_origin) / art_pixel) + vec2(0.5)) * art_pixel + art_origin;
		vec3 tint = vec3(0.0);
		for (int i = 0; i < 14; i++) {
			if (i >= emitter_count) {
				break;
			}
			vec4 e = emitter_at[i];
			float share = length(art - e.xy) / e.z;
			if (share < 1.0) {
				tint += emitter_color[i] * (e.w * (1.0 - smoothstep(0.0, 1.0, share)));
			}
		}
		if (max(tint.r, max(tint.g, tint.b)) > 0.0) {
			vec2 middle = SCREEN_UV + (art - game) * per_game;
			vec2 step = per_game * art_pixel;
			float sum = 0.0;
			for (int y = -1; y <= 1; y++) {
				for (int x = -1; x <= 1; x++) {
					if (x == 0 && y == 0) {
						continue;
					}
					vec2 way = vec2(float(x), float(y));
					sum += 0.5 * over(texture(screen, middle + way * step).rgb);
					sum += 0.25 * over(texture(screen, middle + 2.0 * way * step).rgb);
				}
			}
			// The light falls on what is not bright already.
			seen = clamp(seen + tint * (sum / 6.0 * (1.0 - over(texture(screen, middle).rgb))), 0.0, 1.0);
		}
	}
	// The grade: most in the middle tones, nothing at white or black.
	float luma = clamp(dot(seen, vec3(0.299, 0.587, 0.114)), 0.0, 1.0);
	seen = clamp(seen + grade_shift * (4.0 * luma * (1.0 - luma)), 0.0, 1.0);
	// The game pixel this window pixel belongs to: the vignette is one value a pixel.
	vec2 half_picture = picture * 0.5;
	vec2 at = floor(game) + vec2(0.5);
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
## The lights the area shows now (AreaLighting.light dictionaries), and the emitters last handed to
## the shader (ScreenLook.emitters: screen px).
var lights: Array = []
var shown_emitters: Array = []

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


func _enter_tree() -> void:
	if not RenderingServer.frame_pre_draw.is_connected(_place_emitters):
		RenderingServer.frame_pre_draw.connect(_place_emitters)


func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_place_emitters):
		RenderingServer.frame_pre_draw.disconnect(_place_emitters)


## The lights the area shows this frame (AreaLighting.shown): the glow's emitters are made from
## them, now and again just before the frame is drawn.
func set_lights(now: Array) -> void:
	lights = now
	_place_emitters()


## The world's canvas transform (the camera's), or none outside a tree.
func world_canvas() -> Transform2D:
	return get_viewport().get_canvas_transform() if is_inside_tree() else Transform2D.IDENTITY


func _place_emitters() -> void:
	if look == null:
		return
	var canvas: Transform2D = world_canvas()
	var was_glowing: bool = not shown_emitters.is_empty()
	shown_emitters = look.emitters(lights, canvas) if enabled else []
	var places: PackedVector4Array = PackedVector4Array()
	var colors: PackedVector3Array = PackedVector3Array()
	places.resize(ScreenLook.MAX_EMITTERS)
	colors.resize(ScreenLook.MAX_EMITTERS)
	for i: int in shown_emitters.size():
		var one: Dictionary = shown_emitters[i]
		var at: Vector2 = one["at"]
		places[i] = Vector4(at.x, at.y, maxf(float(one["radius"]), 0.001), float(one["strength"]))
		var shade: Color = one["color"]
		colors[i] = Vector3(shade.r, shade.g, shade.b)
	var made: ShaderMaterial = material
	made.set_shader_parameter(&"emitter_at", places)
	made.set_shader_parameter(&"emitter_color", colors)
	made.set_shader_parameter(&"emitter_count", shown_emitters.size())
	# The art's pixels: the camera's zoom, beginning where the world's own pixels are snapped.
	var zoom: float = maxf(roundf(canvas.get_scale().x), 1.0)
	made.set_shader_parameter(&"art_pixel", zoom)
	made.set_shader_parameter(&"art_origin", Vector2(fposmod(roundf(canvas.origin.x), zoom), fposmod(roundf(canvas.origin.y), zoom)))
	if was_glowing != not shown_emitters.is_empty():
		refresh()


## Turns it on or off (Settings' "Screen effects").
func set_enabled(now: bool) -> void:
	enabled = now
	_place_emitters()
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
		made.set_shader_parameter(&"glow_threshold", look.glow_threshold)
	visible = enabled and look != null and (not look.does_nothing(dark) or not shown_emitters.is_empty())


## What the shader's vignette is now (for tests): how much darker the corners are.
func corner() -> float:
	return float((material as ShaderMaterial).get_shader_parameter(&"vignette_corner"))
