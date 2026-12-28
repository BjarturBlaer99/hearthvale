class_name Person
extends Thing
## Somebody to talk to. They breathe, blink, and lift a hand as they speak.

var who: String = ""
var clock: float = 0.0
var speaking: bool = false


static func make(z: Zone, name_id: String, at: Vector2) -> Person:
	var p: Person = Person.new()
	p.who = name_id
	p.id = name_id
	p.position = at
	p.word = "Talk"
	p.clock = randf() * 3.0
	p.shadow_half = 11.0
	p.picture(Art.piece("people/" + name_id, Rect2(0, 0, 48, 56)), Vector2(24, 52))
	z.sorted.add_child(p)
	z.things.append(p)
	z.fill(p, Rect2(-9, -5, 18, 8))
	p.on_use = func() -> void: z.main.talk_to(p)
	return p


func _process(delta: float) -> void:
	super(delta)
	clock += delta
	var k: int = 0
	if speaking:
		k = 3 if fmod(clock, 0.36) < 0.2 else 0
	elif fmod(clock, 3.7) > 3.55:
		k = 2
	elif fmod(clock, 1.8) > 0.9:
		k = 1
	(sprite.texture as AtlasTexture).region.position.x = k * 48
