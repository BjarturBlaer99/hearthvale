extends SceneTree
## The sword plan's step 1 (2026-12-01), for the user's review: the hero on open ground east of
## the farmhouse holding each sword in every facing and attack, caught in the game's own window
## FILM_EVERY seconds apart as the stroke goes. One picture per sword and attack, a row a facing
## (down, up, left, right): slash, heavy, spin (its first two pictures the charge, held back and
## charged), lunge. Kept with the fitting script (Godot ignores art/); a one-off, run by path:
##   godot --path . -s <abs path>/sword_stills.gd -- <output_dir>
## Nothing is saved: no day ends, no slot is written.

const CELL: Vector2i = Vector2i(34, 12)
const FACINGS: Array[Vector2] = [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]
const SWORDS: Array[StringName] = [&"wooden_sword", &"iron_sword"]
const ATTACKS: Array[String] = ["slash", "heavy", "spin", "lunge"]
const PICTURES: int = 7
const CROP: int = 72
const ZOOM: int = 3
const NOON: float = 720.0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if args.size() > 0 else "user://sword_stills"
	DirAccess.make_dir_recursive_absolute(out_dir)
	var game_state: Node = root.get_node("GameState")
	for sword: StringName in SWORDS:
		for attack: String in ATTACKS:
			var rows: Array = []
			for facing: Vector2 in FACINGS:
				game_state.call(&"clear")
				game_state.call(&"new_game")
				game_state.call(&"set_time", NOON)
				root.get_node("Quests").call(&"refresh")
				game_state.call(&"add_item", sword, 1)
				var scene: Node = (load("res://world/areas/homestead/homestead.tscn") as PackedScene).instantiate()
				root.add_child(scene)
				var player: Node2D = scene.get(&"player")
				(player.get(&"motor") as PlayerMotor).place(CELL)
				player.call(&"face", facing)
				player.get_node("Camera2D").call(&"make_current")
				await _frames(30)
				rows.append(await _stroke(player, attack, facing))
				scene.queue_free()
				await _frames(2)
			_save(rows, out_dir.path_join("hold_%s_%s.png" % ["wood" if sword == &"wooden_sword" else "iron", attack]))
	quit()


## Presses the sword's button as a player would for `attack`, and takes PICTURES pictures
## through its stroke.
func _stroke(player: Node2D, attack: String, facing: Vector2) -> Array[Image]:
	var pictures: Array[Image] = []
	var move: StringName = &"move_up"
	if facing.x != 0.0:
		move = &"move_right" if facing.x > 0.0 else &"move_left"
	elif facing.y > 0.0:
		move = &"move_down"
	var every: float = 0.05
	match attack:
		"slash":
			player.call(&"swing")
			every = 0.045
		"heavy":
			player.call(&"swing")
			await create_timer(0.2).timeout
			player.call(&"swing")
			await create_timer(0.12).timeout
			every = 0.065
		"spin":
			Input.action_press(&"attack")
			await create_timer(0.6).timeout
			pictures.append(_picture(player))
			await create_timer(0.42).timeout
			pictures.append(_picture(player))
			Input.action_release(&"attack")
			every = 0.09
		"lunge":
			Input.action_press(&"sprint")
			Input.action_press(move)
			await _frames(8)
			player.call(&"swing")
			Input.action_release(move)
			Input.action_release(&"sprint")
			every = 0.055
	while pictures.size() < PICTURES:
		await create_timer(every).timeout
		pictures.append(_picture(player))
	Input.action_release(&"attack")
	await create_timer(0.6).timeout
	return pictures


func _picture(player: Node2D) -> Image:
	var image: Image = root.get_texture().get_image()
	var scale: int = maxi(1, image.get_width() / 640)
	var size: int = CROP * scale
	var corner: Vector2i = Vector2i(player.get_global_transform_with_canvas().origin * scale) - Vector2i(size / 2, size * 5 / 8)
	corner.x = clampi(corner.x, 0, image.get_width() - size)
	corner.y = clampi(corner.y, 0, image.get_height() - size)
	var part: Image = image.get_region(Rect2i(corner, Vector2i(size, size)))
	part.resize(CROP * ZOOM, CROP * ZOOM, Image.INTERPOLATE_NEAREST)
	part.convert(Image.FORMAT_RGBA8)
	return part


func _save(rows: Array, path: String) -> void:
	var side: int = CROP * ZOOM
	var grid: Image = Image.create(PICTURES * (side + 4), rows.size() * (side + 4), false, Image.FORMAT_RGBA8)
	grid.fill(Color(0.1, 0.1, 0.1))
	for r: int in rows.size():
		var row: Array = rows[r]
		for c: int in row.size():
			grid.blit_rect(row[c], Rect2i(Vector2i.ZERO, Vector2i(side, side)), Vector2i(c * (side + 4), r * (side + 4)))
	grid.save_png(path)


func _frames(count: int) -> void:
	for i: int in count:
		await process_frame
