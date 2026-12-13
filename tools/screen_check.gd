extends SceneTree
## Checks the look over the screen (the shaders plan, ScreenEffects) where only a window can: it
## draws a known picture, lays the look over it, reads the screen back and checks the pixels.
## Needs a window (not --headless); saves nothing; exits 0 when every check holds, 1 if not:
##   godot --path . -s res://tools/screen_check.gd
## The picture: a grey world (layer 0), a "HUD" patch on layer 2 in the top left corner. Checked
## at the window sizes 3x and 2x:
## - with the noon's grade (step 2): a white patch stays white and a black one black, and the
##   grey middle is ScreenLook.graded(), within a step of rounding;
## - with no grade, the middle of the world is exactly as drawn;
## - the far corner is the graded grey darker by ScreenLook.vignette_at();
## - the HUD's patch is exactly as drawn (nothing over the HUD);
## - every game pixel is one colour (each block of scale x scale window pixels);
## - with the look turned off the corner is exactly as drawn;
## - the glow (step 3), with no grade: a white "flame" of 3 by 3 game pixels with a glowing light
##   on it spills onto the grey beside it exactly as ScreenLook.spread() and glow_added() say,
##   the flame itself keeps its white, a pixel past the bloom's reach is untouched, the game
##   pixels round it are each one colour, and with no light the same pixels are exactly as drawn.
## A -s script compiles before the autoloads exist: none is named here.

const GREY: Color = Color(0.5, 0.5, 0.5)
const HUD_COLOR: Color = Color(0.2, 0.6, 0.9)
const HUD_RECT: Rect2 = Rect2(0, 0, 40, 20)
## A white and a black patch by the middle (game pixels), where the vignette is none.
const WHITE_AT: Vector2i = Vector2i(300, 170)
const BLACK_AT: Vector2i = Vector2i(330, 170)
## The "flame": a white patch of 3 by 3 game pixels round FLAME_AT, and its light's reach.
const FLAME_AT: Vector2i = Vector2i(200, 100)
const FLAME_LIGHT: float = 24.0
const FLAME_COLOR: Color = Color(1.0, 0.62, 0.26)
## One step of 8-bit rounding, and a little more.
const CLOSE: float = 1.6 / 255.0

var _failures: PackedStringArray = []
var _effects: ScreenEffects
var _look: ScreenLook


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("tools/screen_check: needs a window (run it without --headless).")
		quit(1)
		return
	var text: String = FileAccess.get_file_as_string("res://data/rules/screen.json")
	_look = ScreenLook.new(JSON.parse_string(text) as Dictionary)
	var world: ColorRect = ColorRect.new()
	world.color = GREY
	world.size = ScreenEffects.PICTURE
	root.add_child(world)
	for patch_at: Vector2i in [WHITE_AT, BLACK_AT]:
		var patch_rect: ColorRect = ColorRect.new()
		patch_rect.color = Color.WHITE if patch_at == WHITE_AT else Color.BLACK
		patch_rect.position = Vector2(patch_at) - Vector2(2, 2)
		patch_rect.size = Vector2(5, 5)
		root.add_child(patch_rect)
	var flame: ColorRect = ColorRect.new()
	flame.color = Color.WHITE
	flame.position = Vector2(FLAME_AT) - Vector2(1, 1)
	flame.size = Vector2(3, 3)
	root.add_child(flame)
	var layer: CanvasLayer = ScreenEffects.make(_look, false)
	root.add_child(layer)
	_effects = ScreenEffects.of(layer)
	var hud: CanvasLayer = CanvasLayer.new()
	hud.layer = 2
	var patch: ColorRect = ColorRect.new()
	patch.color = HUD_COLOR
	patch.position = HUD_RECT.position
	patch.size = HUD_RECT.size
	hud.add_child(patch)
	root.add_child(hud)
	for scale: int in [3, 2]:
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(ScreenEffects.PICTURE) * scale
		await _frames(8)
		await _check(scale)
	if _failures.is_empty():
		print("tools/screen_check: every check holds.")
		quit(0)
	else:
		for failure: String in _failures:
			printerr("tools/screen_check: " + failure)
		quit(1)


func _check(scale: int) -> void:
	_effects.set_enabled(true)
	_effects.set_grade(Vector3.ZERO)
	await _frames(3)
	var image: Image = root.get_texture().get_image()
	var picture: Vector2 = ScreenEffects.PICTURE
	var shown_scale: int = image.get_width() / int(picture.x)
	print("tools/screen_check: window %dx%d, %d window pixels to a game pixel." % [image.get_width(), image.get_height(), shown_scale])
	if shown_scale != scale:
		_failures.append("at %dx the window is %dx%d, not %dx the picture." % [scale, image.get_width(), image.get_height(), scale])
		return
	var middle: Color = _game_pixel(image, Vector2i(320, 180), scale)
	_expect_close("at %dx the middle, no grade" % scale, middle, GREY, CLOSE)
	# The noon's grade.
	var shift: Vector3 = _look.grade_at(720.0, true)
	_effects.set_grade(shift)
	await _frames(3)
	image = root.get_texture().get_image()
	var graded: Color = ScreenLook.graded(_game_pixel_drawn(), shift)
	_expect_close("at %dx the middle, noon's grade" % scale, _game_pixel(image, Vector2i(320, 180), scale), graded, CLOSE)
	_expect_close("at %dx white at noon" % scale, _game_pixel(image, WHITE_AT, scale), Color.WHITE, 0.0)
	_expect_close("at %dx black at noon" % scale, _game_pixel(image, BLACK_AT, scale), Color.BLACK, 0.0)
	if graded.r <= GREY.r:
		_failures.append("noon's grade is not warmer.")
	var far: Vector2i = Vector2i(639, 359)
	var shade: float = _look.vignette_at(Vector2(far), picture)
	_expect_close("at %dx the far corner (x%.3f)" % [scale, shade], _game_pixel(image, far, scale), Color(graded.r * shade, graded.g * shade, graded.b * shade), CLOSE)
	if shade >= 0.999:
		_failures.append("at %dx the far corner is not darker at all." % scale)
	_expect_close("at %dx the HUD" % scale, _game_pixel(image, Vector2i(5, 5), scale), HUD_COLOR, CLOSE)
	# Every game pixel one colour, along the bottom row and the right column, where it changes.
	var mixed: int = 0
	for x: int in range(400, 640, 7):
		mixed += 0 if _is_whole(image, Vector2i(x, 357), scale) else 1
	for y: int in range(200, 360, 7):
		mixed += 0 if _is_whole(image, Vector2i(637, y), scale) else 1
	if mixed > 0:
		_failures.append("at %dx %d game pixels are not one colour." % [scale, mixed])
	_effects.set_enabled(false)
	await _frames(3)
	image = root.get_texture().get_image()
	_expect_close("at %dx, the look off, the far corner" % scale, _game_pixel(image, far, scale), GREY, CLOSE)
	_effects.set_enabled(true)
	await _check_glow(scale)


## The glow round the white "flame", with no grade (the world's canvas is the picture's own here).
func _check_glow(scale: int) -> void:
	_effects.set_grade(Vector3.ZERO)
	var flame_light: Dictionary = {"at": Vector2(FLAME_AT) + Vector2(0.5, 0.5), "radius": FLAME_LIGHT, "color": FLAME_COLOR, "kind": &"glow", "strength": 0.4, "flickers": true, "exact": false}
	var spots: Array[Vector2i] = [FLAME_AT + Vector2i(2, 0), FLAME_AT + Vector2i(3, 0), FLAME_AT + Vector2i(-2, -2), FLAME_AT + Vector2i(0, 3)]
	var emitter_radius: float = _look.bloom_radius(FLAME_LIGHT)
	var past: Vector2i = FLAME_AT + Vector2i(ceili(emitter_radius) + 3, 0)
	for with_light: bool in [true, false]:
		_effects.set_lights([flame_light] if with_light else [])
		await _frames(3)
		var image: Image = root.get_texture().get_image()
		var words: String = "with its light" if with_light else "with no light"
		_expect_close("at %dx the flame %s" % [scale, words], _game_pixel(image, FLAME_AT, scale), Color.WHITE, 0.0)
		for spot: Vector2i in spots:
			var wanted: Color = _game_pixel_drawn()
			if with_light:
				var share: float = (Vector2(spot) + Vector2(0.5, 0.5)).distance_to(flame_light["at"]) / emitter_radius
				var added: Color = ScreenLook.glow_added(_spread_at(spot), FLAME_COLOR, _look.glow_strength, share)
				wanted = Color(minf(wanted.r + added.r, 1.0), minf(wanted.g + added.g, 1.0), minf(wanted.b + added.b, 1.0))
			_expect_close("at %dx beside the flame %s, %s" % [scale, words, spot - FLAME_AT], _game_pixel(image, spot, scale), wanted, CLOSE)
			if with_light and _game_pixel(image, spot, scale).r <= _game_pixel_drawn().r + 0.5 / 255.0 and _spread_at(spot) > 0.0:
				_failures.append("at %dx nothing spills at %s." % [scale, spot - FLAME_AT])
		_expect_close("at %dx past the bloom %s" % [scale, words], _game_pixel(image, past, scale), _game_pixel_drawn(), 0.0)
		var mixed: int = 0
		for y: int in range(-5, 6):
			for x: int in range(-5, 6):
				mixed += 0 if _is_whole(image, FLAME_AT + Vector2i(x, y), scale) else 1
		if mixed > 0:
			_failures.append("at %dx %d game pixels round the flame are not one colour." % [scale, mixed])
	_effects.set_lights([])


## The colour the picture has at game pixel `pixel`, as the screen holds it.
func _drawn_at(pixel: Vector2i) -> Color:
	if absi(pixel.x - FLAME_AT.x) <= 1 and absi(pixel.y - FLAME_AT.y) <= 1:
		return Color.WHITE
	return _game_pixel_drawn()


## ScreenLook.spread() at `pixel`, from the picture's known colours.
func _spread_at(pixel: Vector2i) -> float:
	var near: Array = []
	var far: Array = []
	for y: int in range(-1, 2):
		for x: int in range(-1, 2):
			if x == 0 and y == 0:
				continue
			near.append(_drawn_at(pixel + Vector2i(x, y)))
			far.append(_drawn_at(pixel + Vector2i(x, y) * 2))
	return _look.spread(_drawn_at(pixel), near, far)


## The grey as the screen holds it (8 bits a part), which is what the shader grades.
func _game_pixel_drawn() -> Color:
	return Color8(GREY.r8, GREY.g8, GREY.b8)


func _game_pixel(image: Image, pixel: Vector2i, scale: int) -> Color:
	return image.get_pixel(pixel.x * scale + scale / 2, pixel.y * scale + scale / 2)


func _is_whole(image: Image, pixel: Vector2i, scale: int) -> bool:
	var first: Color = image.get_pixel(pixel.x * scale, pixel.y * scale)
	for dy: int in scale:
		for dx: int in scale:
			if not image.get_pixel(pixel.x * scale + dx, pixel.y * scale + dy).is_equal_approx(first):
				return false
	return true


func _expect_close(what: String, got: Color, wanted: Color, within: float) -> void:
	var off: float = maxf(absf(got.r - wanted.r), maxf(absf(got.g - wanted.g), absf(got.b - wanted.b)))
	if off > within:
		_failures.append("%s is %s, not %s." % [what, got.to_html(false), wanted.to_html(false)])
	else:
		print("tools/screen_check: %s holds (%s)." % [what, got.to_html(false)])


func _frames(count: int) -> void:
	for i: int in count:
		await process_frame
