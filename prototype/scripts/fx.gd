class_name Fx
extends Node2D
## Short bursts: chips, clods, drops, steam, the trail of a blade, rings. Each is over in half a second.

var bits: Array[Dictionary] = []
var trails: Array[Dictionary] = []


func burst(at: Vector2, colours: Array, n: int = 8, speed: float = 70.0, up: float = 60.0) -> void:
	for i: int in n:
		bits.append({"p": at + Vector2(randf_range(-4, 4), randf_range(-3, 3)), "v": Vector2(randf_range(-speed, speed), randf_range(-up, -up * 0.2)), "t": randf_range(0.25, 0.5),
			"c": Color(colours[randi() % colours.size()]), "s": randi_range(1, 2), "floor": at.y + randf_range(4, 12)})


func trail(centre: Vector2, from: float, to: float, inner: float, outer: float, colour: Color, time: float = 0.12) -> void:
	trails.append({"c": centre, "a": from, "b": to, "i": inner, "o": outer, "col": colour, "t": time, "full": time})


func ring(centre: Vector2, radius: float, colour: Color, time: float = 0.35) -> void:
	trails.append({"c": centre, "ring": radius, "col": colour, "t": time, "full": time})


func _process(delta: float) -> void:
	if bits.is_empty() and trails.is_empty():
		return
	for b: Dictionary in bits:
		b["t"] -= delta
		b["v"].y += 260.0 * delta
		b["p"] += b["v"] * delta
		if b["p"].y > b["floor"]:
			b["p"].y = b["floor"]
			b["v"] = Vector2.ZERO
	for t: Dictionary in trails:
		t["t"] -= delta
	bits = bits.filter(func(b: Dictionary) -> bool: return b["t"] > 0.0)
	trails = trails.filter(func(t: Dictionary) -> bool: return t["t"] > 0.0)
	queue_redraw()


func _draw() -> void:
	for t: Dictionary in trails:
		var left: float = t["t"] / t["full"]
		if t.has("ring"):
			var r: float = float(t["ring"]) * (1.0 - left * 0.8)
			for i: int in 72:
				var a: float = i * TAU / 72.0
				draw_rect(Rect2((t["c"] + Vector2(cos(a) * r, sin(a) * r * 0.45)).round(), Vector2(3, 2)), Color(t["col"], 0.85 * left))
			continue
		var from: float = lerpf(t["b"], t["a"], left)
		if absf(t["b"] - from) <= 6.0:
			continue
		var col: Color = Color(t["col"], 0.75 * left + 0.1)
		var cols: PackedColorArray = [col, col, col, col]
		var n: int = 14
		var last: Array[Vector2] = []
		for i: int in n + 1:
			var part: float = float(i) / n
			var a: float = deg_to_rad(lerpf(from, t["b"], part))
			var on: Vector2 = Vector2(cos(a), sin(a))
			var pair: Array[Vector2] = [t["c"] + on * float(t["o"]), t["c"] + on * lerpf(t["o"], t["i"], part * 0.9)]
			if not last.is_empty():
				draw_primitive([last[0], pair[0], pair[1], last[1]], cols, [])
			last = pair
	for b: Dictionary in bits:
		draw_rect(Rect2((b["p"] as Vector2).round(), Vector2(b["s"], b["s"])), b["c"])
