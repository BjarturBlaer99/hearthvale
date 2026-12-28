class_name Thing
extends Node2D
## Something in a zone that he can use, work on or strike. What it does is given to it by its zone.

var id: String = ""
## The word shown when he can use it; empty when he can't.
var word: String = ""
## The ground it fills, from its foot. Empty for what never blocks.
var solid: Rect2 = Rect2()
## Where he must reach to use it, from its foot.
var spot: Rect2 = Rect2(-6, -6, 12, 8)
var on_use: Callable
## Given the item in his hand; answers "" when it did something, "no" when it is not for this, or why not.
var on_tool: Callable
## Given the direction of a blow; answers whether it took it.
var on_blow: Callable
var sprite: Sprite2D
var shadow_half: float = 0.0
var shake: float = 0.0
var hidden_word: Callable
## Used only where nothing else is: a cat at his heels must not come between him and a door.
var shy: bool = false
## How much higher its word stands, for what has light over it.
var high: float = 0.0


func picture(t: Texture2D, foot: Vector2, flip: bool = false) -> Thing:
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.centered = false
		add_child(sprite)
	sprite.texture = t
	sprite.position = -foot
	sprite.flip_h = flip
	return self


func jolt() -> void:
	shake = 0.22


func _process(delta: float) -> void:
	if shake > 0.0:
		shake -= delta
		if sprite != null:
			sprite.offset.x = 0.0 if shake <= 0.0 else (1.0 if int(shake * 40.0) % 2 == 0 else -1.0)


func _draw() -> void:
	if shadow_half > 0.0:
		Art.shadow(self, shadow_half)


func ground() -> Rect2:
	return Rect2(position + solid.position, solid.size)


## How far a point is from where it is used.
func distance_to(p: Vector2) -> float:
	var r: Rect2 = Rect2(position + spot.position, spot.size)
	return p.distance_to(p.clamp(r.position, r.end))


func says() -> String:
	return str(hidden_word.call()) if hidden_word.is_valid() else word
