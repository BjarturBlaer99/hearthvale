extends SceneTree
## How long a frame takes in each zone.  godot --path prototype -s res://tests/speed.gd   (needs a window)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var game: Node = root.get_node("Game")
	game.folder = "user://test_speed"
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await create_timer(0.3).timeout
	game.new_game()
	main._begin(game.state)
	main.title.open = false
	main.st.add("lantern")
	for z: Array in [["bunker", 600.0, Vector2(440, 260)], ["garden", 1290.0, Vector2(396, 300)], ["street", 600.0, Vector2(960, 420)], ["street", 1290.0, Vector2(960, 420)], ["street", 1290.0, Vector2(1500, 420)],
			["bunker", 900.0, Vector2(1100, 296), true], ["garden", 1200.0, Vector2(396, 300), true], ["street", 1290.0, Vector2(400, 420), true]]:
		if z.size() > 3:
			# the whole plan built, and all nine at home
			for f: String in main.st.all_works():
				main.st.flags["built_" + f] = true
			for f: String in ["hazel", "soot", "fern", "dot", "button"]:
				main.st.flags["came_" + f] = true
				main.st.flags["met_" + f] = true
			main.st.flags["sun_wound"] = true
			main.st.quests["main"] = 10
		main.st.minute = z[1]
		main.st.hp = 8
		var t0: int = Time.get_ticks_usec()
		main._build(z[0], "x")
		var loaded: float = (Time.get_ticks_usec() - t0) / 1000.0
		main.zone.hero.position = z[2]
		main.zone.hero.safe = 99.0
		await create_timer(0.5).timeout
		var worst: float = 0.0
		var n: int = 0
		var start: int = Time.get_ticks_usec()
		var last: int = start
		while Time.get_ticks_usec() - start < 1500000:
			await process_frame
			var now: int = Time.get_ticks_usec()
			worst = maxf(worst, (now - last) / 1000.0)
			last = now
			n += 1
		print("%s%s at %d:00  built in %.0f ms  frame %.2f ms (worst %.1f)  draws %d" % ["with nine, " if z.size() > 3 else "", z[0], int(z[1] / 60), loaded, 1500.0 / n, worst, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	quit()
