extends SceneTree
## Checks the look over the screen (the shaders plan, ScreenEffects) where only a window can: it
## draws a known picture, lays the look over it, reads the screen back and checks the pixels.
## Needs a window (not --headless); saves nothing; exits 0 when every check holds, 1 if not:
##   godot --path . -s res://tools/screen_check.gd
## The picture: a grey world (layer 0), a "HUD" patch on layer 2 in the top left corner. Checked
## at the window sizes 3x and 2x:
## - the middle of the world is exactly as drawn;
## - the far corner is darker by ScreenLook.vignette_at(), within a step of rounding;
## - the HUD's patch is exactly as drawn (nothing over the HUD);
## - every game pixel is one colour (each block of scale x scale window pixels);
## - with the look turned off the corner is exactly as drawn.
## A -s script compiles before the autoloads exist: none is named here.

const GREY: Color = Color(0.5, 0.5, 0.5)
const HUD_COLOR: Color = Color(0.2, 0.6, 0.9)
const HUD_RECT: Rect2 = Rect2(0, 0, 40, 20)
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
	await _frames(3)
	var image: Image = root.get_texture().get_image()
	var picture: Vector2 = ScreenEffects.PICTURE
	var shown_scale: int = image.get_width() / int(picture.x)
	print("tools/screen_check: window %dx%d, %d window pixels to a game pixel." % [image.get_width(), image.get_height(), shown_scale])
	if shown_scale != scale:
		_failures.append("at %dx the window is %dx%d, not %dx the picture." % [scale, image.get_width(), image.get_height(), scale])
		return
	var middle: Color = _game_pixel(image, Vector2i(320, 180), scale)
	_expect_close("at %dx the middle" % scale, middle, GREY, CLOSE)
	var far: Vector2i = Vector2i(639, 359)
	var shade: float = _look.vignette_at(Vector2(far), picture)
	_expect_close("at %dx the far corner (x%.3f)" % [scale, shade], _game_pixel(image, far, scale), Color(GREY.r * shade, GREY.g * shade, GREY.b * shade), CLOSE)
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
