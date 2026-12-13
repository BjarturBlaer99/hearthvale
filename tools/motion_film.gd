extends SceneTree
## How smoothly the world scrolls while the hero walks (the polish plan's step C, P8). Needs a window:
##   godot --path . -s res://tools/motion_film.gd -- <output_dir> [rate=120|75] [interp=on|off] [name=<prefix>]
##   godot --path . --fixed-fps 75 -s res://tools/motion_film.gd -- <output_dir> rate=75 fixed
## In the village at noon the hero walks north up the longest clear column where the camera
## scrolls, for two seconds. Every picture drawn records where the camera put the world (the viewport's
## canvas transform, after the camera's own interpolation) and how many physics steps came before
## it. Then the same walk is filmed: sixteen pictures in a row, each the same crop of the screen's
## middle (the camera keeps him there, so the world is seen to scroll), laid out in a grid of two
## columns, with a thin line across at a fixed place on the screen.
## rate=120: vsync on (this laptop's screen is 120 Hz). rate=75: vsync off and the frame rate held
## to 75 (Engine.max_fps), standing in for a 75 Hz screen when none is plugged in.
## With Godot's own --fixed-fps <rate> (before the -s) and "fixed" after the --, game time steps exactly 1/rate a picture
## whatever the real time, so the film is what a screen of that rate shows even though reading each
## picture back is slow; the numbers are then against game time.
## interp: physics interpolation on or off for the run (default: as project.godot says).
## glow: the same walk at 22:00, the lamps lit (the shaders plan's step 3): every picture also
## records how far the glow's emitters the screen's shader drew with lie from where the camera put
## their lamps in that picture (game px; 0 is the bloom on its lamp).
## Writes <prefix>_numbers.json, <prefix>_numbers.txt and <prefix>_film.png. Saves nothing: the game
## is pointed at slot 958, emptied at the end. A -s script compiles before the autoloads exist, so
## GameState is looked up at runtime.

const AREA: String = "res://world/areas/village/village.tscn"
const START: Vector2i = Vector2i(27, 26)
const WALK_FRAMES_SECONDS: float = 2.0
const FILM_FRAMES: int = 16
## The crop of the screen's middle, in window pixels (three to a game pixel).
const CROP: Vector2i = Vector2i(600, 420)

var _out_dir: String = ""
var _prefix: String = "film"
var _ticks: int = 0
var _recording: bool = false
var _filming: bool = false
var _rows: Array[Dictionary] = []
var _film: Array[Image] = []
var _player: Node2D = null
var _fixed: bool = false
var _rate: int = 120
var _glow: bool = false
var _area: Node = null


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("tools/motion_film: give an output folder: -- <output_dir> [rate=120|75] [interp=on|off] [name=<prefix>]")
		quit(1)
		return
	_out_dir = args[0]
	# The engine keeps --fixed-fps to itself: the run says so with "fixed" too.
	_fixed = args.has("fixed")
	DirAccess.make_dir_recursive_absolute(_out_dir)
	var rate: int = 120
	for arg: String in args.slice(1):
		if arg.begins_with("rate="):
			rate = int(arg.trim_prefix("rate="))
		elif arg == "interp=on":
			physics_interpolation = true
		elif arg == "interp=off":
			physics_interpolation = false
		elif arg.begins_with("name="):
			_prefix = arg.trim_prefix("name=")
		elif arg == "glow":
			_glow = true
	_rate = rate
	if rate >= 120:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		Engine.max_fps = 0
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = rate
	var saves: Node = root.get_node("SaveSystem")
	saves.set(&"current_slot", 958)
	physics_frame.connect(func() -> void: _ticks += 1)
	RenderingServer.frame_post_draw.connect(_on_post_draw)
	_set_up()
	var area: Node = (load(AREA) as PackedScene).instantiate()
	root.add_child(area)
	current_scene = area
	area.set(&"travel", func(_to: String) -> void: pass)
	_area = area
	_player = area.get(&"player")
	for i: int in 30:
		await process_frame
	var lane: Array[Vector2i] = _lane(area)
	var south: Vector2i = lane[1]
	# Walking: two seconds, every picture recorded.
	await _place(south)
	_recording = true
	var began: int = _now()
	while _now() - began < int(WALK_FRAMES_SECONDS * 1000000.0):
		Input.action_press(&"move_up")
		await process_frame
	_recording = false
	Input.action_release(&"move_up")
	# Filmed: back to the lane's south end, half a second's walk, then sixteen pictures in a row.
	await _place(south)
	began = _now()
	while _now() - began < 500000:
		Input.action_press(&"move_up")
		await process_frame
	_filming = true
	while _film.size() < FILM_FRAMES:
		Input.action_press(&"move_up")
		await process_frame
	_filming = false
	Input.action_release(&"move_up")
	_write(rate, lane)
	saves.call(&"erase_slot", 958)
	quit(0)


## The village scenario of tools/playtest.gd at noon, without its things to carry.
func _set_up() -> void:
	var game_state: Node = root.get_node("GameState")
	game_state.call(&"new_game")
	game_state.call(&"set_time", float((game_state.call(&"day_clock") as DayClock).in_day("22:00" if _glow else "12:00")))
	root.get_node("Quests").call(&"refresh")
	game_state.call(&"update_player", &"village", START)


## Microseconds: real time, or game time in a --fixed-fps run: the physics steps taken and how far
## into the next one this picture is.
func _now() -> int:
	if _fixed:
		return int(round((float(_ticks) + Engine.get_physics_interpolation_fraction()) * 1000000.0 / 60.0))
	return Time.get_ticks_usec()


## The longest run of a column, near the start, that he can walk north along while the camera
## scrolls (each cell at least half a view from the top and the bottom): [north end, south end].
func _lane(area: Node) -> Array[Vector2i]:
	var terrain: TerrainQuery = area.get(&"terrain")
	var size: Vector2i = (area.get(&"grid") as HeightGrid).size
	var half_view: int = int(180.0 / 16.0) + 1
	var best: Array[Vector2i] = [START, START]
	for x: int in range(maxi(1, START.x - 20), mini(size.x - 1, START.x + 20)):
		var run_start: int = -1
		for y: int in range(half_view, size.y - half_view + 1):
			var open: bool = y < size.y - half_view and terrain.check_move(Vector2i(x, y + 1), Vector2i(x, y)).is_allowed() \
				and not terrain.is_occupied(Vector2i(x, y)) and not terrain.is_occupied(Vector2i(x, y + 1))
			if open and run_start < 0:
				run_start = y
			elif not open and run_start >= 0:
				if y - run_start > best[1].y - best[0].y:
					best = [Vector2i(x, run_start), Vector2i(x, y)]
				run_start = -1
	return best


## Puts him at `cell` (as a respawn does) and lets the camera settle.
func _place(cell: Vector2i) -> void:
	var motor: PlayerMotor = _player.get(&"motor")
	motor.place(cell)
	_player.call(&"sync_from_motor")
	_player.reset_physics_interpolation()
	for i: int in 20:
		await process_frame


func _on_post_draw() -> void:
	if not (_recording or _filming):
		return
	var row: Dictionary = {"usec": _now(), "ticks": _ticks,
		"world_y": -root.canvas_transform.origin.y, "fraction": Engine.get_physics_interpolation_fraction()}
	if _glow:
		row.merge(_glow_offsets())
	if _recording:
		_rows.append(row)
	if _filming and _film.size() < FILM_FRAMES:
		# The same place of the screen in every picture (the camera keeps him in the middle), so
		# the world is seen to scroll past the line.
		var picture: Image = root.get_texture().get_image()
		var corner: Vector2i = picture.get_size() / 2 - CROP / 2
		var crop: Image = picture.get_region(Rect2i(corner, CROP))
		_film.append(crop)
		_rows.append(row.merged({"film": true}))


func _write(rate: int, lane: Array[Vector2i]) -> void:
	var walk: Array[Dictionary] = []
	for row: Dictionary in _rows:
		if not row.has("film"):
			walk.append(row)
	# Leave out the first frames (the first step from standing).
	walk = walk.slice(10)
	var steps: Array[float] = []
	var repeats: int = 0
	var dts: Array[float] = []
	for i: int in range(1, walk.size()):
		var step: float = float(walk[i]["world_y"]) - float(walk[i - 1]["world_y"])
		steps.append(step)
		dts.append((int(walk[i]["usec"]) - int(walk[i - 1]["usec"])) / 1000.0)
		if absf(step) < 0.0001:
			repeats += 1
	# How far each picture's world is from a steady scroll through the same time (a straight line
	# fitted to where the world is against when the picture was drawn), in game pixels.
	var n: float = float(walk.size())
	var mean_t: float = 0.0
	var mean_x: float = 0.0
	for row: Dictionary in walk:
		mean_t += float(row["usec"]) / n
		mean_x += float(row["world_y"]) / n
	var stt: float = 0.0
	var stx: float = 0.0
	for row: Dictionary in walk:
		stt += pow(float(row["usec"]) - mean_t, 2.0)
		stx += (float(row["usec"]) - mean_t) * (float(row["world_y"]) - mean_x)
	var slope: float = stx / maxf(stt, 1.0)
	var errors: Array[float] = []
	for row: Dictionary in walk:
		errors.append(absf(float(row["world_y"]) - (mean_x + slope * (float(row["usec"]) - mean_t))))
	var rms: float = 0.0
	for e: float in errors:
		rms += e * e / maxf(float(errors.size()), 1.0)
	rms = sqrt(rms)
	var distinct: Dictionary = {}
	for row: Dictionary in walk:
		distinct[snappedf(float(row["world_y"]), 0.001)] = true
	var seconds: float = (int(walk[-1]["usec"]) - int(walk[0]["usec"])) / 1000000.0
	var film_dts: Array[float] = []
	var film_steps: Array[float] = []
	var film_rows: Array[Dictionary] = []
	for row: Dictionary in _rows:
		if row.has("film"):
			film_rows.append(row)
	for i: int in range(1, film_rows.size()):
		film_dts.append((int(film_rows[i]["usec"]) - int(film_rows[i - 1]["usec"])) / 1000.0)
		film_steps.append(float(film_rows[i]["world_y"]) - float(film_rows[i - 1]["world_y"]))
	var summary: Dictionary = {
		"rate": rate, "fixed_fps": _fixed, "vsync": DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED, "max_fps": Engine.max_fps,
		"physics_interpolation": physics_interpolation, "physics_jitter_fix": Engine.physics_jitter_fix,
		"lane": [lane[0], lane[1]], "pictures": walk.size(), "seconds": seconds,
		"pictures_a_second": float(walk.size() - 1) / maxf(seconds, 0.001),
		"physics_steps_a_second": float(int(walk[-1]["ticks"]) - int(walk[0]["ticks"])) / maxf(seconds, 0.001),
		"repeated_pictures": repeats, "repeated_share": float(repeats) / maxf(float(steps.size()), 1.0),
		"distinct_places_a_second": float(distinct.size()) / maxf(seconds, 0.001),
		"scroll_px_a_second": -slope * 1000000.0,
		"off_steady_rms_px": rms, "off_steady_max_px": errors.max(),
		"step_px_min": steps.min(), "step_px_max": steps.max(),
		"frame_ms_min": dts.min(), "frame_ms_max": dts.max(),
		"film_frame_ms": film_dts, "film_step_px": film_steps,
	}
	if _glow:
		var counts: Array[int] = []
		var worst: float = 0.0
		for row: Dictionary in walk:
			counts.append(int(row.get("emitters", 0)))
			worst = maxf(worst, float(row.get("emitter_off_px", 0.0)))
		summary["emitters_min"] = counts.min()
		summary["emitters_max"] = counts.max()
		summary["emitter_off_px_max"] = worst
	var json: FileAccess = FileAccess.open(_out_dir.path_join("%s_numbers.json" % _prefix), FileAccess.WRITE)
	json.store_string(JSON.stringify({"summary": summary, "rows": _rows}, "  "))
	json.close()
	var lines: PackedStringArray = []
	lines.append("%s: %d Hz (%s%s), physics interpolation %s, jitter fix %.2f" % [_prefix, rate,
		"vsync" if summary["vsync"] else "max_fps %d" % Engine.max_fps, ", game time fixed at 1/%d s a picture" % rate if _fixed else "", "on" if physics_interpolation else "off", Engine.physics_jitter_fix])
	lines.append("  %d pictures in %.2f s (%.1f a second), %.1f physics steps a second" % [walk.size(), seconds,
		summary["pictures_a_second"], summary["physics_steps_a_second"]])
	lines.append("  pictures with the world where it was the picture before: %d of %d (%.0f%%)" % [repeats, steps.size(),
		100.0 * float(summary["repeated_share"])])
	lines.append("  different places a second: %.1f; scroll %.1f game px a second" % [summary["distinct_places_a_second"], summary["scroll_px_a_second"]])
	lines.append("  off a steady scroll: %.3f game px RMS, %.3f at most (x3 for the screen's pixels)" % [rms, summary["off_steady_max_px"]])
	lines.append("  a picture's step: %.3f to %.3f game px; frame time %.2f to %.2f ms" % [summary["step_px_min"], summary["step_px_max"], summary["frame_ms_min"], summary["frame_ms_max"]])
	lines.append("  the film's steps (game px): %s" % ", ".join(film_steps.map(func(s: float) -> String: return "%.2f" % s)))
	lines.append("  the film's frame times (ms): %s" % ", ".join(film_dts.map(func(s: float) -> String: return "%.1f" % s)))
	if _glow:
		lines.append("  the glow: %d to %d emitters a picture; the furthest from its lamp: %.3f game px" % [summary["emitters_min"], summary["emitters_max"], summary["emitter_off_px_max"]])
	var text: FileAccess = FileAccess.open(_out_dir.path_join("%s_numbers.txt" % _prefix), FileAccess.WRITE)
	text.store_string("\n".join(lines) + "\n")
	text.close()
	print("\n".join(lines))
	_write_film()


## How far the emitters the look's shader drew this picture with lie from where the camera put
## their lights (the lights the area handed it, through the picture's canvas transform).
func _glow_offsets() -> Dictionary:
	var effects: Node = _area.get(&"screen_effects")
	if effects == null:
		return {}
	var look: ScreenLook = effects.get(&"look")
	var wanted: Array = look.emitters(effects.get(&"lights"), root.canvas_transform)
	var made: ShaderMaterial = effects.get(&"material")
	var count: int = int(made.get_shader_parameter(&"emitter_count"))
	var places: PackedVector4Array = made.get_shader_parameter(&"emitter_at")
	var off: float = 0.0 if count == wanted.size() else 999.0
	for i: int in mini(count, wanted.size()):
		off = maxf(off, Vector2(places[i].x, places[i].y).distance_to(wanted[i]["at"]))
	return {"emitters": count, "emitter_off_px": off}


## The sixteen pictures in two columns, top to bottom then the next column, a light line across
## the same place of each.
func _write_film() -> void:
	if _film.is_empty():
		return
	var gap: int = 6
	var rows: int = ceili(_film.size() / 2.0)
	var sheet: Image = Image.create(CROP.x * 2 + gap, rows * (CROP.y + gap) - gap, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.1, 0.1, 0.12))
	for i: int in _film.size():
		var picture: Image = _film[i]
		picture.convert(Image.FORMAT_RGBA8)
		var at: Vector2i = Vector2i((i / rows) * (CROP.x + gap), (i % rows) * (CROP.y + gap))
		sheet.blit_rect(picture, Rect2i(Vector2i.ZERO, CROP), at)
		for x: int in CROP.x:
			sheet.set_pixel(at.x + x, at.y + CROP.y / 2 - 60, Color(1.0, 0.2, 0.6))
	sheet.save_png(_out_dir.path_join("%s_film.png" % _prefix))
