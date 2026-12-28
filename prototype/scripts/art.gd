class_name Art
extends RefCounted
## Pictures by name, and the pieces of the sheets.

static var _info: Dictionary = {}
## Kept, or a picture drawn by hand each frame would be let go before it is shown.
static var _kept: Dictionary = {}


static func tex(name: String) -> Texture2D:
	if not _kept.has(name):
		_kept[name] = load("res://art/%s.png" % name)
	return _kept[name]


static func info(name: String) -> Dictionary:
	if not _info.has(name):
		_info[name] = JSON.parse_string(FileAccess.get_file_as_string("res://art/%s.json" % name))
	return _info[name]


static func piece(sheet: String, rect: Rect2) -> AtlasTexture:
	var a: AtlasTexture = AtlasTexture.new()
	a.atlas = tex(sheet)
	a.region = rect
	return a


static func icon_index(id: String) -> int:
	return maxi(0, (info("items")["icons"] as Array).find(id))


static func icon(id: String) -> AtlasTexture:
	return piece("icons", Rect2(icon_index(id) * 26, 0, 26, 26))


static func placed(id: String) -> AtlasTexture:
	return piece("placed", Rect2((info("items")["placed"] as Array).find(id) * 48, 0, 48, 72))


static func prop_foot(name: String) -> Vector2:
	var f: Array = info("props")[name]["foot"]
	return Vector2(f[0], f[1])


## Gives light of its own: neither darkened by the night nor lit by the lamps.
static func bright_material() -> CanvasItemMaterial:
	var m: CanvasItemMaterial = CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return m


## A white flash over a picture, for a blow that lands. bright: it gives light of its own as well.
static func flash_material(bright: bool = false) -> ShaderMaterial:
	var s: Shader = Shader.new()
	s.code = "shader_type canvas_item;\n" + ("render_mode unshaded;\n" if bright else "") + "uniform float flash = 0.0;\nvoid fragment() { COLOR.rgb = mix(COLOR.rgb, vec3(1.0, 0.96, 0.84), flash); }"
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = s
	return m


## A flat oval of shadow under something that stands.
static func shadow(on: CanvasItem, half: float, y: float = 0.0, alpha: float = 0.42) -> void:
	var rows: int = maxi(3, int(half * 0.55))
	for i: int in rows:
		var t: float = (i + 0.5) / rows * 2.0 - 1.0
		var w: float = roundf(half * sqrt(1.0 - t * t))
		on.draw_rect(Rect2(-w, y - rows / 2 + i, w * 2.0, 1), Color(0.02, 0.02, 0.05, alpha))
