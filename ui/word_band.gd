class_name WordBand
extends ColorRect
## A dark band behind a Label's words (the UI plan's U1, 2026-12-04), so that words lying over the
## world can be read over a yellow thatch or bright grass. It is the label's child, drawn behind
## it (show_behind_parent), so it shows, hides and fades with its words. It has no frame. Where
## it lies is TextBand's (pure); this only measures the words. The HUD calls fit() when the
## words change.

## The HUD's dark, about 60% opaque.
const COLOR: Color = Color(0.04, 0.03, 0.06, 0.6)


func _ready() -> void:
	show_behind_parent = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = COLOR
	var label: Label = get_parent() as Label
	if label != null:
		label.resized.connect(fit)
	fit()


## Gives `label` a band of its own (once), fitted to its words now. Returns the band.
static func behind(label: Label) -> WordBand:
	var band: WordBand = label.get_node_or_null(^"Band") as WordBand
	if band == null:
		band = WordBand.new()
		band.name = "Band"
		label.add_child(band)
	band.fit()
	return band


## Lies behind the words its label shows now: as wide as the longest line, as tall as the lines,
## and out of sight when there are none.
func fit() -> void:
	var label: Label = get_parent() as Label
	if label == null:
		return
	var lines: PackedStringArray = label.text.split("\n", false)
	var widest: float = 0.0
	for line: String in lines:
		widest = maxf(widest, words_width(label, line))
	var high: float = float(label.get_line_height() + label.get_theme_constant(&"line_spacing"))
	var rect: Rect2
	match label.horizontal_alignment:
		HORIZONTAL_ALIGNMENT_CENTER:
			rect = TextBand.rect_for(widest, lines.size(), label.size.x / 2.0, 0.0, high)
		HORIZONTAL_ALIGNMENT_RIGHT:
			rect = TextBand.rect_from(widest, lines.size(), label.size.x - ceilf(widest), 0.0, high)
		_:
			rect = TextBand.rect_from(widest, lines.size(), 0.0, 0.0, high)
	visible = rect.has_area()
	position = rect.position
	size = rect.size


## The band's place on the screen (for tests): an empty rectangle while it is out of sight.
func screen_rect() -> Rect2:
	return get_global_rect() if is_visible_in_tree() else Rect2()


## How wide `words` are in `label`'s own face (px), with room for the shadow under them.
static func words_width(label: Label, words: String) -> float:
	var face: Font = label.get_theme_font(&"font")
	return ceilf(face.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, label.get_theme_font_size(&"font_size")).x) + 1.0
