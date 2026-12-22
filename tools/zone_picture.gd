extends SceneTree
## Pictures of the zones for the documents (the wasteland pivot, N6): each map with a zone, whole,
## at noon in a new game, with its zone tinted. The game never shows a zone on the screen; this
## is how a reader sees where the ground can be dug (and, from N7, built on).
## Needs a window:
##   godot --path . -s res://tools/zone_picture.gd -- <output_dir>
## It writes zone_<area>.png for each map in data/rules/zones.json, or only for the maps named
## after the folder; with the word "plain" it also writes map_<area>.png, the same picture with
## no tint (N8: the whole of the Ploughlands). It saves nothing and plays
## nothing. A -s script compiles before the autoloads exist, so GameState is looked up at
## runtime and the area is never named by its class.

## The tint over a cell of the zone, and the line round the zone's edge.
const TINT: Color = Color(0.25, 0.85, 0.45, 0.38)
const EDGE: Color = Color(0.05, 0.35, 0.15, 0.9)
const CELL: int = 16
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]


## Draws the tint over the zone's cells, in the map's own space.
class Tint extends Node2D:
	var zone: RefCounted

	func _draw() -> void:
		for cell: Vector2i in zone.call(&"cells"):
			var at: Vector2 = Vector2(cell * CELL)
			draw_rect(Rect2(at, Vector2(CELL, CELL)), TINT)
			for side: Vector2i in SIDES:
				if zone.call(&"has", cell + side):
					continue
				match side:
					Vector2i.UP:
						draw_rect(Rect2(at.x, at.y, CELL, 1.0), EDGE)
					Vector2i.DOWN:
						draw_rect(Rect2(at.x, at.y + CELL - 1.0, CELL, 1.0), EDGE)
					Vector2i.LEFT:
						draw_rect(Rect2(at.x, at.y, 1.0, CELL), EDGE)
					Vector2i.RIGHT:
						draw_rect(Rect2(at.x + CELL - 1.0, at.y, 1.0, CELL), EDGE)


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("tools/zone_picture: give a folder to write to.")
		quit(1)
		return
	var out_dir: String = args[0]
	DirAccess.make_dir_recursive_absolute(out_dir)
	var game_state: Node = root.get_node("GameState")
	var plain: bool = args.has("plain")
	var only: Array[StringName] = []
	for i: int in range(1, args.size()):
		if args[i] != "plain":
			only.append(StringName(args[i]))
	for area_id: StringName in (game_state.call(&"zone_rules") as RefCounted).call(&"areas"):
		if not only.is_empty() and not only.has(area_id):
			continue
		game_state.call(&"clear")
		game_state.call(&"new_game")
		(game_state.call(&"mine") as RefCounted).set(&"number", 1)
		game_state.call(&"set_time", float((game_state.call(&"day_clock") as RefCounted).call(&"in_day", "12:00")))
		root.get_node("Quests").call(&"refresh")
		var scene: Node = (load("res://world/areas/%s/%s.tscn" % [area_id, area_id]) as PackedScene).instantiate()
		scene.set(&"travel", func(_path: String) -> void: pass)
		root.add_child(scene)
		await _frames(3)
		# The whole map in the window: the camera let off its limits and drawn back, the hero put
		# at the way in, the HUD and the look over the screen taken off.
		var size: Vector2i = (scene.get(&"grid") as RefCounted).get(&"size")
		var pixels: Vector2 = Vector2(size * CELL)
		var player: Node2D = scene.get(&"player")
		var camera: Camera2D = root.get_viewport().get_camera_2d()
		var view: Vector2 = Vector2(root.get_visible_rect().size)
		var zoom: float = minf(view.x / pixels.x, view.y / pixels.y)
		if camera != null:
			camera.limit_left = -10000
			camera.limit_top = -10000
			camera.limit_right = 10000
			camera.limit_bottom = 10000
			camera.top_level = true
			camera.position_smoothing_enabled = false
			camera.global_position = pixels / 2.0
			camera.zoom = Vector2(zoom, zoom)
			camera.reset_physics_interpolation()
		var hud: Node = scene.get(&"hud")
		if hud is CanvasLayer:
			(hud as CanvasLayer).visible = false
		var look: Node = scene.get(&"screen_effects")
		if look is CanvasLayer:
			(look as CanvasLayer).visible = false
		elif look is CanvasItem:
			(look as CanvasItem).visible = false
		# The mist (the Old Wood's) is laid for the game's own view and would lie askew here.
		var mist: Node = scene.get(&"mist")
		if mist is CanvasItem:
			(mist as CanvasItem).visible = false
		if plain:
			await _frames(6)
			var whole: String = out_dir.path_join("map_%s.png" % area_id)
			print("tools/zone_picture: %s (%s)" % [whole, error_string(root.get_texture().get_image().save_png(whole))])
		var tint: Tint = Tint.new()
		tint.zone = scene.get(&"zone")
		tint.z_index = 100
		scene.add_child(tint)
		await _frames(6)
		var path: String = out_dir.path_join("zone_%s.png" % area_id)
		var picture: Image = root.get_texture().get_image()
		print("tools/zone_picture: %s (%s), %d cells of the zone, %s" % [path, error_string(picture.save_png(path)), int((scene.get(&"zone") as RefCounted).call(&"count")), str(player.position)])
		scene.queue_free()
		await _frames(2)
	quit()


func _frames(count: int) -> void:
	for i: int in count:
		await process_frame
