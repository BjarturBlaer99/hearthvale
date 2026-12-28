class_name Hulk
extends Node2D
## A great hulk (the wasteland pivot, N8): dead ironwork of the old engines, taller and wider
## than a cell, standing where the scene puts it: at the top-left corner of the bottom-left cell
## of its footprint (HulkArt). It is sorted by depth with the hero, who walks behind it, as he
## does behind a dead watch engine. It only shows: the cells under it are solid by the map, and
## what is searched there is a Searchable of the kind "hulk" on one of them. It never moves.

@export var look: StringName = &"great_gear":
	set(value):
		look = value
		_texture = null
		queue_redraw()

## Its picture, kept while it stands (a picture nobody holds is let go before it is drawn).
var _texture: Texture2D


## The bottom-left cell of its footprint.
func cell() -> Vector2i:
	return GridBody.cell_of(position + Vector2(0.5, 0.5))


## Every cell it stands on.
func cells() -> Array[Vector2i]:
	return HulkArt.cells(look, cell())


func _draw() -> void:
	if not HulkArt.is_look(look):
		return
	if _texture == null:
		_texture = load(HulkArt.texture_path(look))
	var region: Rect2 = HulkArt.region(look)
	draw_texture_rect_region(_texture, Rect2(HulkArt.draw_offset(look), region.size), region)
