class_name Guest
extends Node2D
## One of them at the feast: behind the table and on their feet, or before it and down on the ground.

var main: Main
var who: String = ""
var sits: bool = false
var clock: float = 0.0
var picture: Sprite2D


static func make(m: Main, name_id: String, at: Vector2, down: bool) -> Guest:
	var g: Guest = Guest.new()
	g.main = m
	g.who = name_id
	g.sits = down
	g.position = at
	g.clock = randf() * 5.0
	g.picture = Sprite2D.new()
	g.picture.centered = false
	g.picture.texture = Art.piece("people/" + name_id, Rect2(0, 0, Person.S, Person.S))
	g.add_child(g.picture)
	return g


func _process(delta: float) -> void:
	clock += delta
	var speaks: bool = main.talk.open and main.talk.who == who and main.talk.busy()
	var pose: String = "sit" if sits else "rest"
	if not sits:
		if speaks:
			pose = "speak" if fmod(clock, 0.3) < 0.15 else "rest"
		elif fmod(clock, 5.2) > 4.2:
			pose = "work_0" if fmod(clock, 0.5) < 0.25 else "work_1"
		elif fmod(clock, 3.7) > 3.55:
			pose = "blink"
		elif fmod(clock, 1.8) > 0.9:
			pose = "breathe"
	var col: int = (Art.info("people")["names"] as Array).find(pose)
	(picture.texture as AtlasTexture).region.position = Vector2(col, 1 if sits else 0) * Person.S
	# whoever speaks with their back to us is seen to do it all the same
	picture.position = Vector2(-28, -50 - (2 if speaks and fmod(clock, 0.36) < 0.18 else 0))


func _draw() -> void:
	Art.shadow(self, 12.0)
