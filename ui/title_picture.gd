class_name TitlePicture
extends RefCounted
## Layout of the title screen's painted picture (P1f; PixelLab's since the PixelLab art plan's
## phase G, 2026-11-28; painted anew for the wasteland pivot's N3, 2026-12-22): dusk over the dry
## valley and its last village, a dead digging engine half sunk in the earth, the old keep in
## ruins on its hill and one tree in blossom (ui/title/backdrop.png), shown by TitleBackdrop,
## which draws what moves over it (stars, the keep's window, petals) at the places named here.

const TEXTURE_PATH: String = "res://ui/title/backdrop.png"
## The picture is the size of the screen.
const SIZE: Vector2i = Vector2i(640, 360)
## The sky at the very top, as painted (the tool warms it; so does whoever draws more of it).
const SKY_TOP: Color = Color("835b64")
## Where the land meets the sky, down from the top (px): stars are above it.
const HORIZON: int = 130
## The keep's window: dark in the picture, lit by the screen until the game is finished.
const WINDOW: Rect2i = Rect2i(537, 91, 3, 4)
## The stars that twinkle: painted dim, brightened in turn by the screen.
const STARS: Array[Vector2i] = [
	Vector2i(38, 22), Vector2i(150, 40), Vector2i(171, 14), Vector2i(214, 52), Vector2i(262, 30),
	Vector2i(333, 9), Vector2i(371, 48), Vector2i(418, 37), Vector2i(467, 17), Vector2i(521, 55),
	Vector2i(566, 24), Vector2i(611, 47), Vector2i(300, 58), Vector2i(596, 12),
]
## Where the village's cherry trees stand (their feet), back row first. Since N3 there is one:
## the only tree in blossom in the valley, by the road.
const CHERRY_FEET: Array[Vector2i] = [Vector2i(251, 344)]
## How far above its foot a cherry tree's crown is: where its petals leave from (px).
const CROWN_RISE: int = 26


## The middle of each cherry tree's crown.
static func crowns() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for foot: Vector2i in CHERRY_FEET:
		out.append(foot - Vector2i(0, CROWN_RISE))
	return out
