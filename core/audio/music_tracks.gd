class_name MusicTracks
extends RefCounted
## Which track each tune plays (the music plan, 2026-12-01; docs/progress/music-pack-plan.md),
## read from data (data/rules/music.json). Pure. The music is xDeviruchi's "16-Bit Fantasy &
## Adventure"; its files are kept on the player's computer only, in `folder`, never in git
## (the licence forbids uploading them). Each tune names:
##   track       the pack's file in `folder`
##   loop_start  where the loop begins, in samples at `rate` (an intro before it plays once)
##   loop_length how long the loop is, in samples (0: the whole file loops from loop_start)
##   gain_db     how much louder or quieter it plays, levelled to the baked tunes
##   baked       the tune tools/audio/make_audio.gd bakes, played when the pack's file is
##               missing (the tune's own id if it names none)
##   plays       "baked": the baked tune plays though the pack's file is here (the wasteland's
##               own tunes, N11); left out, the pack's plays where it is

## The credit the pack's licence asks for, shown on the title and the ending.
const CREDIT: String = "Music by Marllon Silva (xDeviruchi)"
const DEFAULT_RATE: int = 44100
## What `plays` says for a tune whose baked tune is the one to hear.
const BAKED: String = "baked"
## How far a track may be turned up or down.
const GAIN_RANGE: float = 24.0

## Where the pack's files are (a res:// folder).
var folder: String = ""
## The samples a second the loop points are counted in.
var rate: int = DEFAULT_RATE

var _tunes: Dictionary = {}


func _init(rules: Dictionary = {}) -> void:
	folder = str(rules.get("folder", ""))
	rate = maxi(int(rules.get("rate", DEFAULT_RATE)), 1)
	var tunes: Variant = rules.get("tunes", {})
	if typeof(tunes) == TYPE_DICTIONARY:
		for id: Variant in tunes:
			if typeof(tunes[id]) == TYPE_DICTIONARY:
				_tunes[StringName(str(id))] = tunes[id]


## Every tune the data names, sorted by name.
func tunes() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in _tunes:
		out.append(id)
	out.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return out


func has_tune(id: StringName) -> bool:
	return _tunes.has(id)


## The pack's file for tune `id` ("" if the data names none).
func path_of(id: StringName) -> String:
	var track: String = str(_entry(id).get("track", ""))
	if track == "" or folder == "":
		return ""
	return folder.path_join(track)


## The baked tune played when the pack's file is missing.
func baked_of(id: StringName) -> StringName:
	return StringName(str(_entry(id).get("baked", String(id))))


## Whether the baked tune plays even where the pack's file is.
func plays_baked(id: StringName) -> bool:
	return str(_entry(id).get("plays", "")) == BAKED


## Where the loop begins, in seconds (0 for a tune that loops whole).
func loop_start_seconds(id: StringName) -> float:
	return float(loop_start(id)) / rate


func loop_start(id: StringName) -> int:
	return maxi(int(_entry(id).get("loop_start", 0)), 0)


func loop_length(id: StringName) -> int:
	return maxi(int(_entry(id).get("loop_length", 0)), 0)


## Where the loop ends, in samples from the file's start (0: at the file's end).
func loop_end(id: StringName) -> int:
	var length: int = loop_length(id)
	return 0 if length == 0 else loop_start(id) + length


func gain_db(id: StringName) -> float:
	return clampf(float(_entry(id).get("gain_db", 0.0)), -GAIN_RANGE, GAIN_RANGE)


func _entry(id: StringName) -> Dictionary:
	return _tunes.get(id, {})


## What is wrong with `rules` as the music's rules, in words: nothing, if they can be used.
static func problems(rules: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	if typeof(rules.get("folder")) != TYPE_STRING or not str(rules["folder"]).begins_with("res://"):
		out.append("'folder' must be a res:// folder.")
	if rules.has("rate") and (not _is_number(rules["rate"]) or int(rules["rate"]) <= 0):
		out.append("'rate' must be samples a second, above 0.")
	var tunes: Variant = rules.get("tunes")
	if typeof(tunes) != TYPE_DICTIONARY or (tunes as Dictionary).is_empty():
		out.append("'tunes' must name at least one tune.")
		return out
	for id: Variant in tunes:
		var tune: Variant = tunes[id]
		if typeof(tune) != TYPE_DICTIONARY:
			out.append("tune '%s' must be an object." % id)
			continue
		var track: Variant = (tune as Dictionary).get("track")
		if typeof(track) != TYPE_STRING or not str(track).ends_with(".ogg"):
			out.append("tune '%s' needs a 'track', an .ogg file." % id)
		for number: String in ["loop_start", "loop_length"]:
			var value: Variant = (tune as Dictionary).get(number, 0)
			if typeof(value) != TYPE_INT and not (typeof(value) == TYPE_FLOAT and float(value) == floorf(float(value))):
				out.append("tune '%s': '%s' must be a whole number of samples." % [id, number])
			elif int(value) < 0:
				out.append("tune '%s': '%s' must not be below 0." % [id, number])
		var gain: Variant = (tune as Dictionary).get("gain_db", 0.0)
		if not _is_number(gain) or absf(float(gain)) > GAIN_RANGE:
			out.append("tune '%s': 'gain_db' must be decibels from -%d to %d." % [id, int(GAIN_RANGE), int(GAIN_RANGE)])
		if (tune as Dictionary).has("baked") and typeof(tune["baked"]) != TYPE_STRING:
			out.append("tune '%s': 'baked' must be a tune's id." % id)
		if (tune as Dictionary).has("plays") and str(tune["plays"]) != BAKED:
			out.append("tune '%s': 'plays' can only say 'baked'." % id)
	return out


static func _is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT
