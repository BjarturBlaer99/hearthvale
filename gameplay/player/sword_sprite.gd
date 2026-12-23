class_name SwordSprite
extends Sprite2D
## The sword in the hero's paw (the sword plan, step 1, 2026-12-01): a frame of SwordArt.SHEET,
## the nearest of its 32 angles to the blade's, its grip laid where the blade is drawn from
## (Sword.blade_pose()). For show only: it hits nothing. PlayerController shows it beside the
## Sword (the HitBox), and puts it behind him when the blade points up.

## The frame shown (on its picture's own sheet), or -1 while no sword is out.
var frame_index: int = -1
## The picture shown last (ItemIcons): which blade.
var shown: StringName = &"sword"


func _init() -> void:
	name = "SwordSprite"
	texture = SwordArt.SHEET
	centered = false
	region_enabled = true
	offset = -Vector2(SwordArt.GRIP)
	visible = false


## Shows the sword `picture` (ItemIcons) pointing nearest `angle`, its grip at `grip` (from his
## feet).
func show_sword(picture: StringName, grip: Vector2, angle: float) -> void:
	frame_index = SwordArt.frame_of(picture, angle)
	# Each blade's own sheet, frame and grip (the scavenged blades' frames are bigger: N9).
	shown = picture
	texture = SwordArt.sheet_of(picture)
	offset = -Vector2(SwordArt.grip_of(picture))
	region_rect = SwordArt.region_for(picture, frame_index)
	position = grip.round()
	visible = true


## Shows what `sword` draws now, or nothing.
func follow(sword: Sword) -> void:
	var pose: Dictionary = sword.blade_pose()
	if pose.is_empty():
		hide_sword()
		return
	show_sword(sword.picture, pose["root"], (pose["along"] as Vector2).angle())


func hide_sword() -> void:
	frame_index = -1
	visible = false
