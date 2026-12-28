class_name Bomb
extends Node2D
## A shock charge, set. It goes off by itself.

var zone: Zone
var damage: int = 8
var left: float = 1.9
var sprite: Sprite2D


static func make(z: Zone, at: Vector2, hurt: int) -> Bomb:
	var b: Bomb = Bomb.new()
	b.zone = z
	b.damage = hurt
	b.position = at
	b.sprite = Sprite2D.new()
	b.sprite.texture = Art.icon("bomb")
	b.sprite.position = Vector2(0, -8)
	b.sprite.material = Art.flash_material()
	b.add_child(b.sprite)
	return b


func _process(delta: float) -> void:
	left -= delta
	(sprite.material as ShaderMaterial).set_shader_parameter("flash", 0.7 if fmod(left, 0.3 if left > 0.8 else 0.14) < 0.06 else 0.0)
	if left <= 0.0:
		zone.explode(position, damage)
		queue_free()


func _draw() -> void:
	Art.shadow(self, 8.0)
