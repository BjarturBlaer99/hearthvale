extends SceneTree
## Measures how the game runs in its heaviest places (the polish plan, 2026-11-30). Needs a window:
##   godot --path . -s res://tools/perf.gd -- <output_dir> [spot ...] [quick] [deps]
## Each spot is a scenario of tools/playtest.gd at an hour. For each:
## - the time to load the area (the scene read, made, readied, and its first picture drawn),
##   the first time and again once its pictures are cached;
## - frames drawn as fast as the machine can (vsync off): frame time, the engine's process and
##   physics time, draw calls, things drawn, nodes, lights, and which nodes redraw (_draw) every frame;
## - the same with one part at a time hidden or stopped, to see what each part costs.
## Also the start-up: the engine to this script, and the title screen to its first picture; the
## wait from the title's "New game" to the village's first picture after a second and a half at
## the menu (the title reads the village ahead, step A2); and "farm_strokes" (step A3): the farm
## worked, a change every 20 frames (tilling, watering, a weed cut, a fence set down and taken
## up), each frame's time and the worst.
## Writes perf.json, perf.txt and a picture of each spot (<spot>.png) to the folder. It saves
## nothing: the scenarios' state is never written to any slot. A -s script compiles before the
## autoloads exist, so GameState is looked up at runtime.

const PLAYTEST: String = "res://tools/playtest.gd"
const TITLE_SCENE: String = "res://ui/title_screen.tscn"
## What fills a zone with things for a scenario that says "fill" (N7).
const CAMP_FILL: String = "res://tools/camp_fill.gd"
## The places measured: [name, playtest scenario, hour or ""].
const SPOTS: Array = [
	["village_noon", "village", "12:00"],
	["village_night", "village", "22:00"],
	["homestead_built", "built", "12:00"],
	["homestead_built_night", "built", "21:00"],
	["homestead_animals", "animals", "12:00"],
	["willowmere_night", "marsh", "22:30"],
	["north_fields", "shield", "12:00"],
	["old_wood", "gate", "12:00"],
	["old_wood_500", "crowd", "12:00"],
	["old_wood_500_night", "crowd", "22:00"],
	["old_wood_fires", "fires", "22:00"],
	["ploughlands", "ploughlands", "12:00"],
	["ploughlands_night", "ploughlands", "22:00"],
	["ploughlands_full", "plough_full", "12:00"],
	["ploughlands_full_night", "plough_full", "22:00"],
	["ploughlands_fires", "plough_fires", "22:00"],
	["quarry_deep", "deep", "12:00"],
	["keep", "keep", ""],
	["crypt", "crypt", ""],
	["home", "home", "21:00"],
]
## Frames to settle after a load, and frames sampled standing and walking.
const SETTLE: int = 30
const STAND: int = 240
const WALK: int = 240
## Frames for each part hidden or stopped.
const ABLATE: int = 150
## The parts hidden one at a time (by script, or class with none): what draws the world.
const HIDDEN_PARTS: Array[String] = ["height_shading", "scenery", "wall_relief", "water_surface", "reflections",
	"mist", "ground_detail", "petals", "window_glow", "placed_things", "placed_row", "placed_shadows", "placed_thing", "placed_buildings", "animal", "critter",
	"breakable", "villager", "rock", "enemy", "area_hud", "TileMapLayer", "farm_plot", "item_bar", "screen_effects"]

var _out_dir: String = ""
var _quick: bool = false
var _report: Dictionary = {}
var _text: PackedStringArray = []
## What each CanvasItem's `draw` signal counted this sample: script name -> draws.
var _draws: Dictionary = {}
var _watched: Dictionary = {}
## When this frame's processing began, and its drawing (usec), and what each took (ms).
var _process_began: int = 0
var _draw_began: int = 0
var _last_process_ms: float = 0.0
var _last_draw_ms: float = 0.0
## Packed scenes kept, so the second load of each area is the cached one.
var _kept: Array = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var boot_msec: int = Time.get_ticks_msec()
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("tools/perf: give an output folder: -- <output_dir> [spot ...] [quick]")
		quit(1)
		return
	_out_dir = args[0]
	DirAccess.make_dir_recursive_absolute(_out_dir)
	_quick = args.has("quick")
	var wanted: PackedStringArray = []
	for arg: String in args.slice(1):
		if arg != "quick" and arg != "deps":
			wanted.append(arg)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	_report["machine"] = {
		"godot": Engine.get_version_info()["string"],
		"renderer": RenderingServer.get_current_rendering_method(),
		"adapter": RenderingServer.get_video_adapter_name(),
		"vendor": RenderingServer.get_video_adapter_vendor(),
		"cpu": OS.get_processor_name(),
		"window": DisplayServer.window_get_size(),
	}
	_line("tools/perf: %s, %s on %s (%s), window %s" % [_report["machine"]["godot"], _report["machine"]["renderer"],
		_report["machine"]["adapter"], _report["machine"]["cpu"], str(_report["machine"]["window"])])
	# The start-up: the engine up to this script, then the title screen to its first picture.
	var saves: Node = root.get_node("SaveSystem")
	# The title reads slot 1 for its "Continue": point the game at a slot nobody uses, read-only.
	saves.set(&"current_slot", 957)
	RenderingServer.frame_pre_draw.connect(_on_pre_draw)
	RenderingServer.frame_post_draw.connect(_on_post_draw)
	process_frame.connect(_on_process_frame)
	var title: Dictionary = await _load_scene(TITLE_SCENE)
	# The game's data read again (the autoload reads it all at start-up), to see its share.
	var t0: int = Time.get_ticks_usec()
	root.get_node("DataRegistry").call(&"load_all")
	var data_ms: float = (Time.get_ticks_usec() - t0) / 1000.0
	_report["startup"] = {"engine_to_script_msec": boot_msec, "title": title, "data_registry_reload_ms": data_ms}
	_line("start-up: engine to script %d ms (the game's data read again: %.0f ms); title read %.0f, made %.0f, ready %.0f, first picture %.0f ms" % [boot_msec,
		data_ms, title["read_ms"], title["make_ms"], title["ready_ms"], title["first_frame_ms"]])
	if args.has("deps"):
		await _cold_reads("res://world/areas/village/village.tscn")
	var title_sample: Dictionary = await _sample(STAND, false)
	_report["title"] = title_sample
	_line("  title: %s" % _summary(title_sample))
	if not args.has("deps"):
		await _title_to_area()
	var scenarios: Dictionary = (load(PLAYTEST) as GDScript).get_script_constant_map()["SCENARIOS"]
	_report["spots"] = {}
	for spot: Array in SPOTS:
		if not wanted.is_empty() and not wanted.has(spot[0]):
			continue
		await _measure_spot(spot[0], scenarios[spot[1]], spot[2])
		if scenarios[spot[1]].has("fill"):
			await _measure_building(spot[0], scenarios[spot[1]])
	if wanted.is_empty() or wanted.has("farm_strokes"):
		await _farm_strokes(scenarios["farm"])
	# Loading each area again, its pictures cached (as when he walks back the way he came).
	_report["warm_loads"] = {}
	_line("")
	_line("Loads again, cached:")
	for spot: Array in SPOTS:
		if not wanted.is_empty() and not wanted.has(spot[0]):
			continue
		var scenario: Dictionary = scenarios[spot[1]]
		await _prepare(scenario, spot[2])
		var path: String = "res://world/areas/%s/%s.tscn" % [scenario["area"], scenario["area"]]
		var warm: Dictionary = await _load_scene(path)
		_report["warm_loads"][spot[0]] = warm
		_line("  %-22s read %5.0f  made %5.0f  ready %5.0f  first picture %5.0f ms" % [spot[0], warm["read_ms"], warm["make_ms"],
			warm["ready_ms"], warm["first_frame_ms"]])
	var json: FileAccess = FileAccess.open(_out_dir.path_join("perf.json"), FileAccess.WRITE)
	json.store_string(JSON.stringify(_report, "  "))
	json.close()
	var text: FileAccess = FileAccess.open(_out_dir.path_join("perf.txt"), FileAccess.WRITE)
	text.store_string("\n".join(_text) + "\n")
	text.close()
	saves.call(&"erase_slot", 957)
	_line("tools/perf: written to %s" % _out_dir)
	quit(0)


## "New game" chosen on the title after a second and a half at the menu (the title reads the
## village ahead meanwhile): the time from the choice to the village's first picture.
func _title_to_area() -> void:
	var title: Node = current_scene
	var waited: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - waited < 1500:
		await process_frame
	var village: String = "res://world/areas/village/village.tscn"
	root.get_node("GameState").call(&"new_game")
	root.get_node("Quests").call(&"refresh")
	var t0: int = Time.get_ticks_usec()
	var packed: PackedScene = title.call(&"scene_at", village)
	var t1: int = Time.get_ticks_usec()
	var node: Node = packed.instantiate()
	root.remove_child(title)
	title.queue_free()
	root.add_child(node)
	current_scene = node
	var t2: int = Time.get_ticks_usec()
	await process_frame
	await process_frame
	var t3: int = Time.get_ticks_usec()
	_kept.append(packed)
	_report["title_to_area"] = {"read_ms": (t1 - t0) / 1000.0, "made_and_ready_ms": (t2 - t1) / 1000.0,
		"first_frame_ms": (t3 - t2) / 1000.0, "total_ms": (t3 - t0) / 1000.0}
	_line("title to the village (New game after 1.5 s at the menu): %.0f ms (read %.0f, made and ready %.0f, first picture %.0f)" % [
		(t3 - t0) / 1000.0, (t1 - t0) / 1000.0, (t2 - t1) / 1000.0, (t3 - t2) / 1000.0])


## The farm worked: the hero on the homestead, and a change of the farm every 20 frames (a cell
## of the plot tilled, then watered; a weed cut; a fence set down and taken up again), each
## frame timed. A change used to put the ground's details together again whole (14 ms).
func _farm_strokes(scenario: Dictionary) -> void:
	_set_up(scenario, "12:00")
	var game_state: Node = root.get_node("GameState")
	game_state.call(&"add_item", &"fence", 5)
	await _load_scene("res://world/areas/homestead/homestead.tscn")
	var area: Node = current_scene
	area.set(&"travel", func(_to: String) -> void: pass)
	for i: int in SETTLE:
		await process_frame
	var weeds: Array = []
	for child: Node in (area.get(&"interactables") as Node).get_children():
		# By name, not class: a -s script compiles before the autoloads Breakable uses exist.
		if child.get(&"breakable_id") == &"weeds" and child.get(&"broken") == false:
			weeds.append(child)
	var plot_cells: Array[Vector2i] = []
	for y: int in 3:
		for x: int in 6:
			plot_cells.append(Vector2i(x, y))
	var changes: Array[Callable] = []
	for i: int in 6:
		var cell: Vector2i = plot_cells[i]
		changes.append(func() -> void: game_state.call(&"till_soil", cell))
		changes.append(func() -> void: game_state.call(&"water_soil", cell))
		if i < weeds.size():
			var weed: Node = weeds[i]
			changes.append(func() -> void: weed.call(&"smash"))
		var at: Vector2i = Vector2i(32 + i, 11)
		changes.append(func() -> void: game_state.call(&"set_down", &"homestead", at, &"fence"))
		changes.append(func() -> void: game_state.call(&"take_up", &"homestead", at, &"standing"))
	var deltas: Array[float] = []
	var at_change: Array[float] = []
	var last: int = Time.get_ticks_usec()
	for frame: int in changes.size() * 20:
		if frame % 20 == 0:
			(changes[frame / 20] as Callable).call()
		await process_frame
		var now: int = Time.get_ticks_usec()
		deltas.append((now - last) / 1000.0)
		if frame % 20 <= 1:
			at_change.append((now - last) / 1000.0)
		last = now
	var hitches: Dictionary = {}
	for i: int in deltas.size():
		if deltas[i] > 25.0:
			hitches[str(i)] = snappedf(deltas[i], 0.1)
	var update_ms: float = -1.0
	var details: Object = area.get(&"ground_detail")
	if details != null:
		var t: int = Time.get_ticks_usec()
		for i: int in 20:
			game_state.call(&"set_down", &"homestead", Vector2i(37, 12), &"fence")
			details.call(&"update_changed")
			game_state.call(&"take_up", &"homestead", Vector2i(37, 12), &"standing")
			details.call(&"update_changed")
		update_ms = (Time.get_ticks_usec() - t) / 40000.0
	_report["farm_strokes"] = {"changes": changes.size(), "frame_ms_median": _quantile(deltas, 0.5),
		"frame_ms_p95": _quantile(deltas, 0.95), "frame_ms_max": deltas.max(), "after_a_change_ms_max": at_change.max(),
		"hitches_over_25ms": hitches, "ground_detail_update_ms": update_ms}
	_line("")
	_line("farm_strokes: %d changes, frame %.2f ms median (p95 %.2f, worst %.2f; worst just after a change %.2f), frames over 25 ms: %s; the ground's details after one change: %.3f ms" % [
		changes.size(), _quantile(deltas, 0.5), _quantile(deltas, 0.95), deltas.max(), at_change.max(), JSON.stringify(hitches), update_ms])


## The state a playtest scenario starts with (as tools/playtest.gd sets it up), at `hour`.
func _set_up(scenario: Dictionary, hour: String) -> void:
	var game_state: Node = root.get_node("GameState")
	game_state.call(&"new_game")
	for item: Array in scenario["items"]:
		game_state.call(&"add_item", item[0], item[1])
	for day: int in int(scenario.get("day", 1)) - 1:
		game_state.call(&"start_next_day")
	for flag: StringName in scenario["flags"]:
		game_state.call(&"set_flag", flag, true)
	for patch: Rect2i in scenario.get("cleared", []):
		for x: int in range(patch.position.x, patch.end.x):
			for y: int in range(patch.position.y, patch.end.y):
				game_state.call(&"clear_debris", scenario["area"], Vector2i(x, y))
	var standing: Dictionary = scenario.get("standing", {})
	for building: StringName in standing:
		var kit: StringName = StringName("%s_kit" % building)
		game_state.call(&"add_item", kit, 1)
		game_state.call(&"set_down_kit", scenario["area"], standing[building], kit)
	if not standing.is_empty():
		game_state.call(&"start_next_day")
		game_state.set(&"morning_news", PackedStringArray())
	var homestead: RefCounted = game_state.call(&"homestead")
	for pen: Array in scenario.get("pens", []):
		var ground: Rect2i = pen[0]
		var ring: Rect2i = ground.grow(1)
		for x: int in range(ring.position.x, ring.end.x):
			for y: int in range(ring.position.y, ring.end.y):
				var at: Vector2i = Vector2i(x, y)
				if ground.has_point(at) or game_state.call(&"building_covering", scenario["area"], at) != &"":
					continue
				homestead.call(&"set_down", at, &"standing", &"gate" if at == pen[1] else &"fence")
	for kind: StringName in scenario.get("animals", []):
		homestead.call(&"add_animal", kind)
	if scenario.has("hay"):
		homestead.set(&"hay", int(scenario["hay"]))
	(game_state.get(&"flag_days") as Dictionary).clear()
	for flag: StringName in scenario.get("today", []):
		game_state.call(&"set_flag", flag, true)
	if hour != "":
		game_state.call(&"set_time", float((game_state.call(&"day_clock") as DayClock).in_day(hour)))
	# The quest's first news would sit on the screen: begin it beforehand.
	root.get_node("Quests").call(&"refresh")
	game_state.call(&"update_player", scenario["area"], scenario["cell"])


## Reads, makes and shows a scene as the game's travel does (the new one read before the old one
## goes), and times each part up to its first picture.
func _load_scene(path: String) -> Dictionary:
	var t0: int = Time.get_ticks_usec()
	var packed: PackedScene = load(path)
	var t1: int = Time.get_ticks_usec()
	var node: Node = packed.instantiate()
	var t2: int = Time.get_ticks_usec()
	var old: Node = current_scene
	if old != null:
		root.remove_child(old)
		old.queue_free()
	root.add_child(node)
	current_scene = node
	var t3: int = Time.get_ticks_usec()
	await process_frame
	await process_frame
	var t4: int = Time.get_ticks_usec()
	_kept.append(packed)
	return {"read_ms": (t1 - t0) / 1000.0, "make_ms": (t2 - t1) / 1000.0, "ready_ms": (t3 - t2) / 1000.0,
		"first_frame_ms": (t4 - t3) / 1000.0, "total_ms": (t4 - t0) / 1000.0}


## A scenario set up, and its zone filled where it says so (N7: "fill", so many things set down
## through GameState, each where build mode would let it be): the area is loaded once to ask it,
## which is no part of any measure.
func _prepare(scenario: Dictionary, hour: String) -> void:
	_set_up(scenario, hour)
	if not scenario.has("fill"):
		return
	await _load_scene("res://world/areas/%s/%s.tscn" % [scenario["area"], scenario["area"]])
	await process_frame
	var set_down: int = (load(CAMP_FILL) as GDScript).call(&"fill", root.get_node("GameState"), current_scene, int(scenario["fill"]), bool(scenario.get("lit", false)))
	_report["filled"] = set_down
	root.get_node("GameState").call(&"update_player", scenario["area"], scenario["cell"])


## What one thing set down and taken up costs on a full map (N7): the time from the call to its
## end (the save's change, the pictures and the terrain told), each made forty times on a free
## cell of the zone, and the frame after each.
func _measure_building(spot_name: String, scenario: Dictionary) -> void:
	var game_state: Node = root.get_node("GameState")
	var area: Node = current_scene
	var build: Node = area.get(&"build")
	var zone: RefCounted = area.get(&"zone")
	var size: Vector2i = (area.get(&"grid") as RefCounted).get(&"size")
	var free: Vector2i = Vector2i(-1, -1)
	for y: int in size.y:
		for x: int in size.x:
			var at: Vector2i = Vector2i(x, y)
			if free.x < 0 and bool(zone.call(&"has", at)) and Placement.why_not({"type": "placeable", "stats": {"layer": "standing"}}, build.call(&"site_at", at)) == "":
				free = at
	if free.x < 0:
		return
	var downs: Array[float] = []
	var ups: Array[float] = []
	var frames: Array[float] = []
	game_state.call(&"add_item", &"fence", 1)
	for i: int in 40:
		var t0: int = Time.get_ticks_usec()
		game_state.call(&"set_down", scenario["area"], free, &"fence")
		var t1: int = Time.get_ticks_usec()
		await process_frame
		var t2: int = Time.get_ticks_usec()
		game_state.call(&"take_up", scenario["area"], free, &"standing")
		var t3: int = Time.get_ticks_usec()
		await process_frame
		downs.append((t1 - t0) / 1000.0)
		frames.append((t2 - t1) / 1000.0)
		ups.append((t3 - t2) / 1000.0)
	downs.sort()
	ups.sort()
	frames.sort()
	var entry: Dictionary = {"set_down_ms_median": downs[20], "set_down_ms_max": downs[39], "take_up_ms_median": ups[20],
		"take_up_ms_max": ups[39], "frame_after_ms_median": frames[20], "frame_after_ms_max": frames[39]}
	(_report["spots"][spot_name] as Dictionary)["building"] = entry
	_line("  one thing set down: %.2f ms (worst %.2f); taken up: %.2f ms (worst %.2f); the frame after: %.2f ms (worst %.2f)" % [
		entry["set_down_ms_median"], entry["set_down_ms_max"], entry["take_up_ms_median"], entry["take_up_ms_max"],
		entry["frame_after_ms_median"], entry["frame_after_ms_max"]])


func _measure_spot(spot_name: String, scenario: Dictionary, hour: String) -> void:
	await _prepare(scenario, hour)
	var path: String = "res://world/areas/%s/%s.tscn" % [scenario["area"], scenario["area"]]
	var load_times: Dictionary = await _load_scene(path)
	var area: Node = current_scene
	# Leaving by an exit would change the scene under the measure: stay put.
	if area.get(&"travel") != null:
		area.set(&"travel", func(_to: String) -> void: pass)
	for i: int in SETTLE:
		await process_frame
	var entry: Dictionary = {"scenario": scenario["area"], "hour": hour, "load": load_times}
	entry["counts"] = _counts(area)
	_watch_draws()
	entry["standing"] = await _sample(STAND, false)
	entry["redraws_per_frame"] = _draws_per_frame(STAND)
	if not _quick:
		entry["walking"] = await _sample(WALK, true)
		entry["walking_redraws_per_frame"] = _draws_per_frame(WALK)
	var picture: Image = root.get_texture().get_image()
	picture.save_png(_out_dir.path_join("%s.png" % spot_name))
	if scenario.has("cross"):
		entry["crossing"] = await _cross(area, scenario["cross"][0], scenario["cross"][1])
	if not _quick:
		entry["ablations"] = await _ablate(area, float(entry["standing"]["frame_ms_median"]))
	entry["frame_parts"] = _frame_parts(area)
	entry["ready_parts"] = _ready_parts(area)
	_report["spots"][spot_name] = entry
	_line("")
	_line("%s (%s %s): load %.0f ms (read %.0f, made %.0f, ready %.0f, first picture %.0f)" % [spot_name, scenario["area"], hour,
		load_times["total_ms"], load_times["read_ms"], load_times["make_ms"], load_times["ready_ms"], load_times["first_frame_ms"]])
	_line("  counts: %s" % JSON.stringify(entry["counts"]))
	_line("  standing: %s" % _summary(entry["standing"]))
	if entry.has("walking"):
		_line("  walking:  %s" % _summary(entry["walking"]))
	if entry.has("crossing"):
		_line("  the camera crossing the map: frame %.3f ms median (p95 %.3f, worst %.2f)" % [entry["crossing"]["frame_ms_median"],
			entry["crossing"]["frame_ms_p95"], entry["crossing"]["frame_ms_max"]])
	_line("  redraws per frame, standing: %s" % JSON.stringify(entry["redraws_per_frame"]))
	_line("  its _ready again, in parts (ms): %s" % JSON.stringify(entry["ready_parts"]))
	_line("  the area's _process, in parts (ms a frame): %s" % JSON.stringify(entry["frame_parts"]))
	if entry.has("ablations"):
		var parts: Array = entry["ablations"]
		parts.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["saves_ms"]) > float(b["saves_ms"]))
		for part: Dictionary in parts.slice(0, 12):
			_line("  without %-40s saves %6.3f ms (median %.3f; scripts %.3f, drawing %.3f), draw calls %d" % [part["what"], part["saves_ms"],
				part["frame_ms_median"], part["scripts_ms_median"], part["drawing_ms_median"], part["draw_calls"]])


## The camera taken across the map (N8: a scenario's "cross", from one cell to another): the
## hero is put a little further along the line each frame, far faster than he walks, so every
## part of the map scrolls through the window; each frame's time. He is put back afterwards.
func _cross(area: Node, from: Vector2i, to: Vector2i) -> Dictionary:
	var player: Node = area.get(&"player")
	var motor: RefCounted = player.get(&"motor")
	var home: Vector2i = motor.get(&"cell")
	var deltas: Array[float] = []
	var last: int = Time.get_ticks_usec()
	for i: int in WALK:
		var along: float = float(i) / float(WALK - 1)
		motor.call(&"place", Vector2i((Vector2(from) + Vector2(to - from) * along).round()))
		player.call(&"sync_from_motor")
		await process_frame
		var now: int = Time.get_ticks_usec()
		deltas.append((now - last) / 1000.0)
		last = now
	deltas.remove_at(0)
	motor.call(&"place", home)
	player.call(&"sync_from_motor")
	await process_frame
	return {"frames": WALK, "frame_ms_median": _quantile(deltas, 0.5), "frame_ms_p95": _quantile(deltas, 0.95), "frame_ms_max": deltas.max()}


## Frames drawn as fast as they go: the frame time between pictures, the engine's monitors.
func _sample(frames: int, walk: bool) -> Dictionary:
	var rid: RID = root.get_viewport_rid()
	var deltas: Array[float] = []
	var process: Array[float] = []
	var physics: Array[float] = []
	var gpu: Array[float] = []
	var cpu_render: Array[float] = []
	var calls: Array[float] = []
	var objects: Array[float] = []
	var primitives: Array[float] = []
	var scripts: Array[float] = []
	var drawing: Array[float] = []
	_reset_draws()
	var last: int = Time.get_ticks_usec()
	for i: int in frames:
		if walk:
			var right: bool = (i / 60) % 2 == 0
			Input.action_press(&"move_right" if right else &"move_left")
			Input.action_release(&"move_left" if right else &"move_right")
		await process_frame
		var now: int = Time.get_ticks_usec()
		deltas.append((now - last) / 1000.0)
		last = now
		scripts.append(_last_process_ms)
		drawing.append(_last_draw_ms)
		process.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		physics.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
		cpu_render.append(RenderingServer.viewport_get_measured_render_time_cpu(rid))
		calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		objects.append(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
		primitives.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	if walk:
		Input.action_release(&"move_right")
		Input.action_release(&"move_left")
	deltas.remove_at(0)
	# The worst frames and when they came (frame number: ms), to find a hitch.
	var worst: Dictionary = {}
	for i: int in deltas.size():
		if deltas[i] > 25.0:
			worst[str(i + 1)] = snappedf(deltas[i], 0.1)
	return {
		"frames": frames, "hitches": worst,
		"frame_ms_mean": _mean(deltas), "frame_ms_median": _quantile(deltas, 0.5),
		"frame_ms_p95": _quantile(deltas, 0.95), "frame_ms_max": deltas.max(),
		"fps_median": 1000.0 / maxf(_quantile(deltas, 0.5), 0.001),
		"process_ms_median": _quantile(process, 0.5), "physics_ms_median": _quantile(physics, 0.5),
		"scripts_ms_median": _quantile(scripts, 0.5), "scripts_ms_p95": _quantile(scripts, 0.95),
		"drawing_ms_median": _quantile(drawing, 0.5),
		"gpu_ms_median": _quantile(gpu, 0.5), "render_cpu_ms_median": _quantile(cpu_render, 0.5),
		"draw_calls": _quantile(calls, 0.5), "draw_calls_max": calls.max(),
		"objects": _quantile(objects, 0.5), "primitives": _quantile(primitives, 0.5),
		"static_mem_mb": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		"video_mem_mb": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		"texture_mem_mb": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
	}


## What is in the scene: nodes, what is drawn, lights, who processes every frame.
func _counts(area: Node) -> Dictionary:
	var nodes: int = 0
	var visible_items: int = 0
	var lights_on: int = 0
	var lights_all: int = 0
	var processing: Dictionary = {}
	var physics: Dictionary = {}
	var shaders: Dictionary = {}
	var tile_layers: int = 0
	var areas_2d: int = 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		nodes += 1
		for child: Node in node.get_children():
			stack.append(child)
		if node is CanvasItem and (node as CanvasItem).is_visible_in_tree():
			visible_items += 1
			var material: Material = (node as CanvasItem).material
			if material is ShaderMaterial:
				var key: String = _name_of(node)
				shaders[key] = int(shaders.get(key, 0)) + 1
		if node is PointLight2D:
			lights_all += 1
			if (node as PointLight2D).enabled and (node as PointLight2D).is_visible_in_tree():
				lights_on += 1
		if node is TileMapLayer and (node as TileMapLayer).is_visible_in_tree():
			tile_layers += 1
		if node is Area2D:
			areas_2d += 1
		if node.is_processing():
			var key: String = _name_of(node)
			processing[key] = int(processing.get(key, 0)) + 1
		if node.is_physics_processing():
			var key: String = _name_of(node)
			physics[key] = int(physics.get(key, 0)) + 1
	return {"nodes": nodes, "objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"visible_canvas_items": visible_items, "lights_on": lights_on, "lights_made": lights_all,
		"tile_layers_shown": tile_layers, "area2d": areas_2d, "processing": processing,
		"physics_processing": physics, "shader_materials": shaders}


## Counts every CanvasItem's _draw (its `draw` signal) by script, the HUD's included.
func _watch_draws() -> void:
	_watched.clear()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child: Node in node.get_children():
			stack.append(child)
		if node is CanvasItem and node.get_script() != null:
			var key: String = _name_of(node)
			var counter: Callable = func() -> void: _draws[key] = int(_draws.get(key, 0)) + 1
			(node as CanvasItem).draw.connect(counter)
			_watched[node] = counter


func _reset_draws() -> void:
	_draws.clear()


func _draws_per_frame(frames: int) -> Dictionary:
	var out: Dictionary = {}
	for key: String in _draws:
		var per: float = float(_draws[key]) / float(frames)
		if per >= 0.05:
			out[key] = snappedf(per, 0.01)
	return out


## Each part of the scene hidden (or stopped) in turn, and what the frame saves.
func _ablate(area: Node, baseline: float) -> Array:
	var out: Array = []
	# The parts drawn: every visible CanvasItem grouped by script (or class), hidden together.
	var groups: Dictionary = {}
	var stack: Array[Node] = [area]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child: Node in node.get_children():
			stack.append(child)
		if node is CanvasItem and (node as CanvasItem).visible and node != area and HIDDEN_PARTS.has(_name_of(node)):
			var key: String = _name_of(node)
			if not groups.has(key):
				groups[key] = []
			(groups[key] as Array).append(node)
	for key: String in groups:
		var hidden: Array = []
		for node: CanvasItem in groups[key]:
			if is_instance_valid(node) and node.visible:
				node.visible = false
				hidden.append(node)
		var sample: Dictionary = await _sample(ABLATE, false)
		for node: CanvasItem in hidden:
			if is_instance_valid(node):
				node.visible = true
		out.append(_ablation("hide %s (x%d)" % [key, hidden.size()], sample, baseline))
	# The lights: every PointLight2D hidden.
	var lights: Array = []
	stack = [area]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child: Node in node.get_children():
			stack.append(child)
		if node is PointLight2D:
			lights.append(node)
	if not lights.is_empty():
		for light: PointLight2D in lights:
			light.visible = false
		var sample: Dictionary = await _sample(ABLATE, false)
		for light: PointLight2D in lights:
			light.visible = true
		out.append(_ablation("lights (x%d)" % lights.size(), sample, baseline))
	# Who processes every frame: each script stopped in turn.
	var processing: Dictionary = {}
	stack = [area]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child: Node in node.get_children():
			stack.append(child)
		if node.is_processing() or node.is_physics_processing():
			var key: String = _name_of(node)
			if not processing.has(key):
				processing[key] = []
			(processing[key] as Array).append([node, node.is_processing(), node.is_physics_processing()])
	for key: String in processing:
		for one: Array in processing[key]:
			# Something may have gone since the list was made (a drop walked onto, a monster felled).
			if is_instance_valid(one[0]):
				(one[0] as Node).set_process(false)
				(one[0] as Node).set_physics_process(false)
		var sample: Dictionary = await _sample(ABLATE, false)
		for one: Array in processing[key]:
			if is_instance_valid(one[0]):
				(one[0] as Node).set_process(one[1])
				(one[0] as Node).set_physics_process(one[2])
		out.append(_ablation("stop %s (x%d)" % [key, (processing[key] as Array).size()], sample, baseline))
	return out


func _ablation(what: String, sample: Dictionary, baseline: float) -> Dictionary:
	return {"what": what, "frame_ms_median": sample["frame_ms_median"], "saves_ms": baseline - float(sample["frame_ms_median"]),
		"scripts_ms_median": sample["scripts_ms_median"], "drawing_ms_median": sample["drawing_ms_median"],
		"draw_calls": int(sample["draw_calls"]), "process_ms_median": sample["process_ms_median"]}


func _on_process_frame() -> void:
	_process_began = Time.get_ticks_usec()


func _on_pre_draw() -> void:
	_draw_began = Time.get_ticks_usec()
	if _process_began > 0:
		_last_process_ms = (_draw_began - _process_began) / 1000.0


func _on_post_draw() -> void:
	_last_draw_ms = (Time.get_ticks_usec() - _draw_began) / 1000.0


## Each thing a scene needs, read one at a time with nothing cached: what the first read costs.
func _cold_reads(path: String) -> void:
	_line("")
	_line("Cold reads of %s's parts (each with what it needs):" % path)
	var parts: Array = []
	for dep: String in ResourceLoader.get_dependencies(path):
		var dep_path: String = dep.get_slice("::", 2) if dep.contains("::") else dep
		if dep_path == "" or ResourceLoader.has_cached(dep_path):
			continue
		var t0: int = Time.get_ticks_usec()
		_kept.append(load(dep_path))
		parts.append({"path": dep_path, "ms": (Time.get_ticks_usec() - t0) / 1000.0})
	var t1: int = Time.get_ticks_usec()
	_kept.append(load(path))
	parts.append({"path": path + " (the rest)", "ms": (Time.get_ticks_usec() - t1) / 1000.0})
	parts.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["ms"]) > float(b["ms"]))
	_report["cold_reads"] = parts
	for part: Dictionary in parts:
		_line("  %7.1f ms  %s" % [part["ms"], part["path"]])


## The parts of the area's _process, each called many times and timed (ms a call).
func _frame_parts(area: Node) -> Dictionary:
	var out: Dictionary = {}
	var calls: Dictionary = {
		"_update_hud": func() -> void: area.call(&"_update_hud"),
		# What the frame does since step A4: the HUD followed, worked out only on a change.
		"_follow_hud": func() -> void: area.call(&"_follow_hud"),
		"_update_light": func() -> void: area.call(&"_update_light"),
		"scene_lights": func() -> void: area.call(&"scene_lights"),
		"glows_now": func() -> void: area.call(&"glows_now"),
		"standing_points": func() -> void: area.call(&"standing_points"),
		"fade_trees": func() -> void: (area.get(&"scenery") as Object).call(&"fade_for", area.call(&"standing_points"), 0.0),
		"walk_villagers": func() -> void: area.call(&"walk_villagers", 0.0),
		"_show_bar": func() -> void: area.call(&"_show_bar"),
		"hand_entries": func() -> void: root.get_node("GameState").call(&"hand_entries"),
		"talkable_in_front": func() -> void: area.call(&"talkable_in_front"),
		"usable_in_front": func() -> void: area.call(&"usable_in_front"),
		"_physics_process": func() -> void: area.call(&"_physics_process", 0.0),
	}
	for key: String in calls:
		if not area.has_method(key) and not ["fade_trees", "hand_entries"].has(key):
			continue
		var call: Callable = calls[key]
		var t: int = Time.get_ticks_usec()
		for i: int in 200:
			call.call()
		out[key] = snappedf((Time.get_ticks_usec() - t) / 200000.0, 0.001)
	# What a change of the farm costs (a till, a watering, a thing cleared): the ground's details
	# put together again.
	var details: Object = area.get(&"ground_detail")
	if details != null:
		var t: int = Time.get_ticks_usec()
		for i: int in 10:
			details.call(&"rebuild")
		out["ground_detail_rebuild"] = snappedf((Time.get_ticks_usec() - t) / 10000.0, 0.001)
	return out


## The parts of an area's _ready done again on the loaded area, each timed (a second time, so
## a little cheaper than the first; the area is thrown away after).
func _ready_parts(area: Node) -> Dictionary:
	var out: Dictionary = {}
	var t: int = Time.get_ticks_usec()
	var grid: Variant = HeightGridBuilder.from_layer(area.get(&"height_layer"))
	out["height_grid"] = (Time.get_ticks_usec() - t) / 1000.0
	var shading: Variant = area.get(&"_shading")
	if shading != null:
		t = Time.get_ticks_usec()
		shading.call(&"show_grid", grid, area.get(&"height_layer"))
		out["height_shading"] = (Time.get_ticks_usec() - t) / 1000.0
	for part: String in ["spawn_markers", "_set_up_villagers", "_add_ambience", "_add_building", "_add_ground_detail",
			"_add_animals", "_update_light", "_refresh_doors", "_play_tune"]:
		if not area.has_method(part):
			continue
		t = Time.get_ticks_usec()
		area.call(part)
		out[part] = (Time.get_ticks_usec() - t) / 1000.0
	t = Time.get_ticks_usec()
	area.call(&"update_room", true)
	out["update_room"] = (Time.get_ticks_usec() - t) / 1000.0
	# _add_ambience's own parts, each made again on its own (and thrown away).
	var height: TileMapLayer = area.get(&"height_layer")
	var decor: TileMapLayer = area.get_node_or_null(^"Decor") as TileMapLayer
	var size: Vector2i = (area.get(&"grid") as Object).get(&"size")
	t = Time.get_ticks_usec()
	var glows: Variant = Ambience.tile_glows([height, decor])
	out["ambience/tile_glows"] = (Time.get_ticks_usec() - t) / 1000.0
	t = Time.get_ticks_usec()
	var scenery: Scenery = Scenery.new()
	area.add_child(scenery)
	scenery.build(decor)
	out["ambience/scenery_trees"] = (Time.get_ticks_usec() - t) / 1000.0
	t = Time.get_ticks_usec()
	scenery.build_stone(height)
	out["ambience/scenery_stone"] = (Time.get_ticks_usec() - t) / 1000.0
	t = Time.get_ticks_usec()
	var relief: Node = WallRelief.make(height, size, area.get(&"room_size"))
	out["ambience/wall_relief"] = (Time.get_ticks_usec() - t) / 1000.0
	t = Time.get_ticks_usec()
	var water: Node = WaterSurface.make(height, size)
	out["ambience/water_surface"] = (Time.get_ticks_usec() - t) / 1000.0
	t = Time.get_ticks_usec()
	var windows: Node = WindowGlow.make(height)
	out["ambience/window_glow"] = (Time.get_ticks_usec() - t) / 1000.0
	for made: Variant in [relief, water, windows]:
		if made != null:
			(made as Node).free()
	if glows == null:
		out["ambience/tile_glows"] = -1.0
	return out


## A node's script file (without .gd) or, with no script, its class.
func _name_of(node: Node) -> String:
	var script: Script = node.get_script()
	if script != null and script.resource_path != "":
		return script.resource_path.get_file().get_basename()
	return node.get_class()


func _summary(sample: Dictionary) -> String:
	return "frame %.3f ms median (mean %.3f, p95 %.3f, max %.2f; %.0f fps), scripts %.3f (p95 %.3f), drawing %.3f, gpu %.3f, render cpu %.3f ms, draw calls %d (max %d), objects %d, primitives %d, video mem %.1f MB" % [
		sample["frame_ms_median"], sample["frame_ms_mean"], sample["frame_ms_p95"], sample["frame_ms_max"], sample["fps_median"],
		sample["scripts_ms_median"], sample["scripts_ms_p95"], sample["drawing_ms_median"], sample["gpu_ms_median"], sample["render_cpu_ms_median"],
		sample["draw_calls"], sample["draw_calls_max"], sample["objects"], sample["primitives"], sample["video_mem_mb"]]


func _line(text: String) -> void:
	print(text)
	_text.append(text)


static func _mean(values: Array[float]) -> float:
	var total: float = 0.0
	for value: float in values:
		total += value
	return total / maxf(values.size(), 1)


static func _quantile(values: Array[float], q: float) -> float:
	if values.is_empty():
		return 0.0
	var sorted: Array[float] = values.duplicate()
	sorted.sort()
	return sorted[clampi(int(round(q * (sorted.size() - 1))), 0, sorted.size() - 1)]
