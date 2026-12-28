extends RefCounted
## Hands for the scripts that play: they press the game's own keys, find a way over the ground, and
## answer people. Nothing here changes the game but through what a player can press.

const STEP := 8.0
## The grid lies a pixel off the round numbers the floors are drawn with, so no step is on an edge.
const OFF := Vector2(1, 1)

var tree: SceneTree
var main: Node
var faults: Array[String] = []
var hearts: int = 0
var dodge: float = 0.0


func _init(t: SceneTree, m: Node) -> void:
	tree = t
	main = m


func say(text: String) -> void:
	var st: RefCounted = main.st
	print("  day %d %s  hp %d/%d  energy %d  water %d  | %s" % [st.day, st.hour_text(), st.hp, st.hp_max, int(st.energy), int(st.thirst), text])


func fault(text: String) -> void:
	faults.append(text)
	say("FAULT: " + text)


func check(what: bool, text: String) -> void:
	if what:
		say("ok  " + text)
	else:
		fault(text)


func frames(n: int = 1) -> void:
	for i: int in n:
		await tree.process_frame


func wait(t: float) -> void:
	await tree.create_timer(t).timeout


func tap(action: String) -> void:
	for down: bool in [true, false]:
		var e: InputEventAction = InputEventAction.new()
		e.action = action
		e.pressed = down
		tree.root.push_input(e)
		if down:
			await frames(2)
	await frames(1)


func key(k: Key) -> void:
	var e: InputEventKey = InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = true
	tree.root.push_input(e)
	await frames(2)


func click(at: Vector2, button: MouseButton = MOUSE_BUTTON_LEFT, down: bool = true, up: bool = true) -> void:
	for d: bool in [true, false]:
		if (d and not down) or (not d and not up):
			continue
		var e: InputEventMouseButton = InputEventMouseButton.new()
		e.button_index = button
		e.pressed = d
		e.position = at
		e.global_position = at
		tree.root.push_input(e, true)
		await frames(1)


func point(at: Vector2) -> void:
	var e: InputEventMouseMotion = InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	tree.root.push_input(e, true)
	await frames(1)


func let_go() -> void:
	for a: String in ["left", "right", "up", "down", "run", "block"]:
		Input.action_release(a)


func lean(dir: Vector2) -> void:
	for p: Array in [["left", -dir.x], ["right", dir.x], ["up", -dir.y], ["down", dir.y]]:
		if p[1] > 0.12:
			Input.action_press(p[0], p[1])
		else:
			Input.action_release(p[0])


func hero() -> Node2D:
	return main.zone.hero


func settled(limit: float = 8.0) -> void:
	var t: float = 0.0
	while t < limit and (main.fading or main.zone == null or hero().doing != 0):
		await frames(1)
		t += tree.root.get_process_delta_time()


## The way over the ground from one place to another, in steps of eight pixels.
func way(from: Vector2, to: Vector2, near: float) -> PackedVector2Array:
	var z: Node = main.zone
	var start: Vector2i = Vector2i(((from - OFF) / STEP).round())
	var goal: Vector2i = Vector2i(((to - OFF) / STEP).round())
	if not z.can_stand(Vector2(start) * STEP + OFF):
		var best: float = INF
		for x: int in range(-2, 3):
			for y: int in range(-2, 3):
				var p: Vector2 = Vector2(Vector2i(((from - OFF) / STEP).round()) + Vector2i(x, y)) * STEP + OFF
				if p.distance_to(from) < best and z.can_stand(p):
					best = p.distance_to(from)
					start = Vector2i(((p - OFF) / STEP).round())
	var open: Array = [[0.0, start]]
	var came: Dictionary = {start: start}
	var cost: Dictionary = {start: 0.0}
	var free: Dictionary = {}
	while not open.is_empty():
		var best: int = 0
		for i: int in open.size():
			if open[i][0] < open[best][0]:
				best = i
		var c: Vector2i = open[best][1]
		open.remove_at(best)
		if Vector2(c - goal).length() * STEP <= near:
			var out: PackedVector2Array = [Vector2(c) * STEP + OFF]
			while came[c] != c:
				c = came[c]
				out.append(Vector2(c) * STEP + OFF)
			out.reverse()
			return out
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = c + d
			if not free.has(n):
				free[n] = z.can_stand(Vector2(n) * STEP + OFF, Vector2(7, 3))
			if not free[n]:
				continue
			var g: float = cost[c] + 1.0
			if g < cost.get(n, INF):
				cost[n] = g
				came[n] = c
				open.append([g + Vector2(n - goal).length() * 1.05, n])
	return PackedVector2Array()


func go(to: Vector2, near: float = 5.0, run: bool = false, limit: float = 40.0) -> bool:
	var zone: Node = main.zone
	var t: float = 0.0
	var path: PackedVector2Array = way(hero().position, to, near)
	if path.is_empty():
		let_go()
		return false
	var i: int = 0
	var stuck: float = 0.0
	var last: Vector2 = hero().position
	while t < limit:
		if main.zone != zone or main.fading or main.talk.open:
			let_go()
			return true
		var p: Vector2 = hero().position
		while i < path.size() and p.distance_to(path[i]) < 6.0:
			i += 1
		if i >= path.size():
			break
		lean((path[i] - p).normalized())
		if run:
			Input.action_press("run")
		else:
			Input.action_release("run")
		await frames(1)
		var d: float = tree.root.get_process_delta_time()
		t += d
		stuck = stuck + d if p.distance_to(last) < 0.05 else 0.0
		last = p
		if stuck > 0.6:
			path = way(p, to, near)
			i = 0
			stuck = 0.0
			if path.is_empty():
				break
	if t >= limit:
		say("he is still at %s (last at %s), %s, on the way to %s by %s; energy left, menu '%s'" % [hero().position, last, hero().face, to, path.slice(maxi(0, i - 1), i + 3), main.menu.kind])
	let_go()
	if near <= 6.0:
		for k: int in 20:
			if main.zone != zone or main.fading or hero().position.distance_to(to) < 1.5:
				break
			lean((to - hero().position).limit_length(1.0) * 0.8)
			await frames(1)
		let_go()
	await frames(1)
	return hero().position.distance_to(to) < near + 14.0


func face(side: String) -> void:
	if hero().face != side:
		Input.action_press(side)
		await frames(1)
		Input.action_release(side)
		await frames(1)


func find(id: String) -> Node:
	var best: Node = null
	for t: Node in main.zone.things:
		if t.id == id and (best == null or t.position.distance_to(hero().position) < best.position.distance_to(hero().position)):
			best = t
	return best


## Walks to where he faces a thing, and turns to it. tool: "" to use it, or what he works it with.
func stand_at(t: Node, tool: String = "") -> bool:
	var h: Node2D = hero()
	var was: Vector2 = h.position
	var looked: String = h.face
	var spots: Array = []
	var g: Rect2 = Rect2(t.position + t.spot.position, t.spot.size)
	for side: String in ["up", "left", "right", "down"]:
		var d: Vector2 = h.SIDES[side]
		for out: float in [12.0, 16.0, 8.0, 20.0, 4.0]:
			for slip: float in [0.0, 6.0, -6.0, 14.0, -14.0]:
				var edge: Vector2 = g.get_center() - d * (g.size * 0.5).dot(d.abs())
				var p: Vector2 = edge - d * out + Vector2(d.y, d.x) * slip
				if not main.zone.can_stand(p):
					continue
				h.position = p
				h.face = side
				if main.zone.in_front(tool) == t:
					spots.append([p, side])
	h.position = was
	h.face = looked
	spots.sort_custom(func(a: Array, b: Array) -> bool: return a[0].distance_to(was) < b[0].distance_to(was))
	# the nearest few on each side: the nearest side of all may be walled off
	var tried: Dictionary = {}
	for s: Array in spots:
		tried[s[1]] = int(tried.get(s[1], 0)) + 1
		if tried[s[1]] > 3:
			continue
		if await go(s[0], 3.0, main.st.energy > 60.0):
			for i: int in 12:
				if hero().position.distance_to(s[0]) < 2.5:
					break
				lean((s[0] - hero().position).normalized() * 0.6)
				await frames(1)
			let_go()
			await face(s[1])
			if main.zone.in_front(tool) == t:
				return true
	return false


func use(id: String) -> bool:
	await settled()
	var t: Node = find(id)
	if t == null:
		fault("there is no '%s' here" % id)
		return false
	return await use_it(t)


func use_it(t: Node) -> bool:
	var id: String = t.id
	for i: int in 4:
		# a hen walks on while he comes
		if await stand_at(t):
			break
	if main.zone.in_front() != t:
		fault("could not stand at '%s' at %s (from %s)" % [id, t.position, hero().position])
		return false
	await tap("use")
	return true


func hold(id: String) -> bool:
	var k: int = main.st.bar.find(id)
	if k < 0 or main.st.count(id) <= 0:
		return false
	if k < 10:
		await key(KEY_0 + (k + 1) % 10)
	for i: int in main.st.bar.size():
		if main.st.in_hand() == id:
			return true
		await click(Vector2(320, 180), MOUSE_BUTTON_WHEEL_DOWN)
	return main.st.in_hand() == id


## Works a thing with a tool: once, or until it is gone.
func work(t: Node, tool: String, times: int = 1) -> bool:
	if not await hold(tool):
		fault("he has no %s to hold" % tool)
		return false
	for i: int in times:
		if not is_instance_valid(t) or t.is_queued_for_deletion() or not t in main.zone.things:
			return true
		if not await stand_at(t, tool):
			return false
		await click(Vector2(320, 180))
		await wait(0.45)
		await settled()
	return true


## Reads what is said, and answers with the first of the wanted answers that is offered, else the last.
func talk(answers: Array = []) -> void:
	var i: int = 0
	await frames(2)
	while main.talk.open and i < 60:
		i += 1
		if main.menu.is_open():
			return
		var full: bool = main.talk.shown >= str(main.talk.lines[main.talk.at_line]).length()
		if full and not main.talk.answers.is_empty():
			var pick: int = main.talk.answers.size() - 1
			for a: String in answers:
				for k: int in main.talk.answers.size():
					if str(main.talk.answers[k]["text"]).begins_with(a):
						pick = k
						answers.erase(a)
						break
				if pick != main.talk.answers.size() - 1:
					break
			await point(main.talk._answer_rect(pick).get_center())
		await tap("yes")
		await frames(3)


func speak(id: String, answers: Array = []) -> void:
	if await use(id):
		await talk(answers)


func tab(n: int) -> void:
	await click(main.menu.tab_rect(n).get_center())


## Chooses a line of the open list by its first words, with the mouse.
func pick(text: String, times: int = 1) -> bool:
	for n: int in times:
		var k: int = -1
		for i: int in main.menu.lines.size():
			if str(main.menu.lines[i]["text"]).contains(text):
				k = i
				break
		if k < 0:
			return false
		while main.menu.cursor != k:
			await tap("down" if main.menu.cursor < k else "up")
		await click(main.menu.row_rect(k).get_center())
	return true


func leave() -> void:
	for i: int in 4:
		if main.menu.is_open():
			await tap("pause")


func gather(limit: float = 6.0) -> void:
	await settled()
	for i: int in 14:
		var near: Node2D = null
		for c: Node in main.zone.sorted.get_children():
			if c is Drop and not c.is_queued_for_deletion() and c.position.distance_to(hero().position) < 90.0 and main.st.room(c.id) > 0 and main.zone.can_stand(c.position):
				if near == null or c.position.distance_to(hero().position) < near.position.distance_to(hero().position):
					near = c
		if near == null:
			return
		await go(near.position, 6.0, false, limit)
		await wait(0.12)


## Fights whatever walks near him until nothing does, or he should not.
func fight(foe: Node2D, limit: float = 40.0) -> bool:
	var t: float = 0.0
	var day: int = main.st.day
	var path: PackedVector2Array = []
	var thought: float = 0.0
	while t < limit and is_instance_valid(foe) and foe.mode not in ["dead", "flee"]:
		if main.st.day != day or main.fading:
			let_go()
			return false
		var d: float = tree.root.get_process_delta_time()
		t += d
		thought -= d
		if foe.kind == "clock" and foe.mode != "wound":
			for f: Node2D in main.zone.foes:
				if f.kind != "clock" and f.mode not in ["dead", "flee"] and f.position.distance_to(hero().position) < 110.0:
					await fight(f, 3.0)
					break
			if not is_instance_valid(foe):
				break
		await _fight_step(foe, path, thought <= 0.0)
		if thought <= 0.0 and is_instance_valid(foe):
			thought = 0.3
			path = way(hero().position, foe.position, 30.0) if hero().position.distance_to(foe.position) > 60.0 else PackedVector2Array()
	let_go()
	if t >= limit and limit > 10.0 and is_instance_valid(foe):
		say("no end to it: the %s at %s is in '%s', he at %s faces %s, doing %d" % [foe.kind, foe.position, foe.mode, hero().position, hero().face, hero().doing])
	return not is_instance_valid(foe) or foe.mode in ["dead", "flee"]


func _fight_step(foe: Node2D, path: PackedVector2Array, _new: bool) -> void:
	var h: Node2D = hero()
	var to: Vector2 = foe.position - h.position
	if main.st.hp < hearts and foe.kind in ["clock", "ram"]:
		say("hit by the %s: '%s' (%.2f s), wave %d, he was %s from it, facing %s, shield %s" % [foe.kind, foe.mode, foe.time, int(foe.wave), -to.round(), h.face, h.blocking])
	hearts = main.st.hp
	var danger: bool = foe.mode in ["wind", "bite", "rush", "dive", "stomp_up"] and to.length() < (340.0 if foe.kind == "ram" else 130.0)
	if h.doing != 0:
		if h.doing == 1 and foe.kind != "clock":
			lean(Vector2.ZERO)
		await frames(1)
		return
	match foe.kind:
		"ram":
			if foe.mode in ["daze", "skid"]:
				Input.action_release("block")
				await _close_and_hit(foe, to, path)
			elif danger and absf(to.y) < 30.0:
				await _turn_to(to)
				Input.action_press("block")
				lean(Vector2.ZERO)
				await frames(1)
			else:
				Input.action_release("block")
				# stand level with it, so that it comes
				lean(Vector2(0, signf(to.y)) if absf(to.y) > 8.0 else (Vector2(to.x, 0).normalized() if absf(to.x) > 150.0 else Vector2.ZERO))
				await frames(1)
		"clock":
			var far: float = Vector2(to.x, to.y / 0.45).length()
			Input.action_release("block")
			if foe.mode == "gaze":
				# run on, up or down the street, until the light has burned
				if foe.time < 0.1 or dodge == 0.0:
					dodge = 1.0 if h.position.y < 400.0 else -1.0
				lean(Vector2(0, dodge))
				Input.action_press("run")
				await frames(1)
			elif foe.wave > 0.0 and foe.wave < far + 10.0 and far < 200.0:
				await _turn_to(to)
				lean(Vector2.ZERO)
				Input.action_press("block")
				await frames(1)
			elif foe.mode == "stomp_up":
				lean(Vector2(-signf(to.x), 0))
				Input.action_press("run")
				await frames(1)
			elif foe.mode == "wound":
				Input.action_press("run")
				await _close_and_hit(foe, to, path)
			else:
				# keep off, and level with it, until its spring runs down
				Input.action_release("run")
				var side: float = -1.0 if h.position.x < foe.position.x else 1.0
				if main.zone.extent.x - h.position.x < 90.0 or h.position.x < 90.0:
					side = -side
				var want: Vector2 = Vector2(foe.position.x + 150.0 * side, clampf(foe.position.y + 20.0, 300.0, 540.0)) - h.position
				lean(want.normalized() if want.length() > 10.0 else Vector2.ZERO)
				await frames(1)
		_:
			if danger and main.st.count("shield") > 0:
				await _turn_to(to)
				Input.action_press("block")
				lean(Vector2.ZERO)
				await frames(1)
			else:
				Input.action_release("block")
				await _close_and_hit(foe, to, path)


func _turn_to(to: Vector2) -> void:
	var side: String = ("right" if to.x > 0.0 else "left") if absf(to.x) > absf(to.y) else ("down" if to.y > 0.0 else "up")
	if hero().face != side:
		Input.action_release("block")
		await face(side)


func _close_and_hit(foe: Node2D, to: Vector2, path: PackedVector2Array) -> void:
	var r: Rect2 = foe.body()
	var c: Vector2 = hero().position + Vector2(0, -16)
	if c.distance_to(c.clamp(r.position, r.end)) < 34.0:
		lean(Vector2.ZERO)
		await _turn_to(c.clamp(r.position, r.end) - c if not r.has_point(c) else to)
		await tap("attack")
		if not is_instance_valid(foe):
			return
	else:
		var aim: Vector2 = to
		var on: int = 0
		for i: int in path.size():
			if path[i].distance_to(hero().position) < path[on].distance_to(hero().position):
				on = i
		if not path.is_empty() and on < path.size() - 1:
			aim = path[mini(on + 2, path.size() - 1)] - hero().position
		lean(aim.normalized())
		await frames(1)
