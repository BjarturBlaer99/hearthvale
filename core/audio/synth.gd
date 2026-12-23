class_name Synth
extends RefCounted
## Makes sounds from numbers (docs/TECH_DESIGN.md §13): oscillators, noise, envelopes, mixing
## and a note sequencer. Pure. Samples are floats from -1 to 1, RATE per second, mono.
## tools/audio/make_audio.gd uses it to bake the game's sound effects and music to WAV files.
##
## Notes are written "C4:2": a note name (C, C#, Db ... B), an octave, and a length in eighth
## notes; "R:2" is a rest. Drum tracks use K (kick), S (snare) and H (hi-hat) instead of notes.
##
## The wasteland's tunes (N11) are made by loop_song(): its instruments are a plucked string and
## a soft reed, which may play chords ("D3+F3+A3:8"), and three more drum hits, T (a low thud),
## C (cloth, a soft brush) and I (iron knocked, far off). What still rings at the end of the
## song goes on into its beginning, so it loops without a seam.

const RATE: int = 22050
const WAVES: Array[StringName] = [&"square", &"triangle", &"sine", &"saw", &"noise"]
## Semitones above C for each note name.
const SEMITONES: Dictionary = {
	"C": 0, "C#": 1, "Db": 1, "D": 2, "D#": 3, "Eb": 3, "E": 4, "F": 5, "F#": 6, "Gb": 6,
	"G": 7, "G#": 8, "Ab": 8, "A": 9, "A#": 10, "Bb": 10, "B": 11,
}
## A track whose notes are drum hits.
const DRUMS: StringName = &"drums"
## A plucked string and a soft reed: the instruments of loop_song().
const PLUCK: StringName = &"pluck"
const REED: StringName = &"reed"
## The reed's overtones: how loud each is, from the note itself up.
const REED_PARTS: Array[float] = [1.0, 0.42, 0.24, 0.10, 0.05]
## Knocked iron: its overtones as a bar's are, none a whole multiple, and how loud each is.
const IRON_PARTS: Dictionary = {1.0: 0.5, 2.76: 0.32, 5.4: 0.14}


## One sound: `wave` sliding from `from_hz` to `to_hz` over `seconds`, at `volume`, faded in over
## `attack` and out over `release` seconds. `duty` is how much of a square wave is high. Noise
## picks a new random level each time its phase wraps, so its pitch sets how bright it sounds;
## `seed` makes it the same every time.
static func tone(wave: StringName, from_hz: float, to_hz: float, seconds: float, volume: float = 0.5,
		attack: float = 0.005, release: float = 0.05, duty: float = 0.5, seed: int = 1) -> PackedFloat32Array:
	var count: int = maxi(int(seconds * RATE), 0)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed
	var phase: float = 0.0
	var held: float = rng.randf_range(-1.0, 1.0)
	for i: int in count:
		var hz: float = lerpf(from_hz, to_hz, float(i) / maxf(count, 1))
		var next: float = phase + hz / RATE
		if next >= 1.0:
			next -= floorf(next)
			held = rng.randf_range(-1.0, 1.0)
		phase = next
		var sample: float
		match wave:
			&"square":
				sample = 1.0 if phase < duty else -1.0
			&"triangle":
				sample = 1.0 - 4.0 * absf(phase - 0.5)
			&"sine":
				sample = sin(phase * TAU)
			&"saw":
				sample = 2.0 * phase - 1.0
			_:
				sample = held
		out[i] = sample * volume * envelope(i, count, attack, release)
	return out


## The gain of sample `index` of `count`: rising over `attack` seconds, falling over `release`.
static func envelope(index: int, count: int, attack: float, release: float) -> float:
	var rise: float = minf(1.0, index / maxf(attack * RATE, 1.0))
	var fall: float = minf(1.0, (count - index) / maxf(release * RATE, 1.0))
	return clampf(minf(rise, fall), 0.0, 1.0)


static func silence(seconds: float) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(maxi(int(seconds * RATE), 0))
	return out


## `base` with `part` added in, starting `at` seconds in (it grows to fit).
static func mix(base: PackedFloat32Array, part: PackedFloat32Array, at: float = 0.0) -> PackedFloat32Array:
	var out: PackedFloat32Array = base.duplicate()
	var start: int = int(at * RATE)
	if out.size() < start + part.size():
		out.resize(start + part.size())
	for i: int in part.size():
		out[start + i] += part[i]
	return out


## Pieces one after another.
static func join(parts: Array) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	for part: PackedFloat32Array in parts:
		out.append_array(part)
	return out


## The pitch of a note name like "A4" (440 Hz) or "F#5"; 0 for a rest or anything unreadable.
static func note_hz(note: String) -> float:
	if note.length() < 2:
		return 0.0
	var name: String = note.substr(0, note.length() - 1)
	var octave: String = note.substr(note.length() - 1)
	if not SEMITONES.has(name) or not octave.is_valid_int():
		return 0.0
	var midi: int = 12 * (int(octave) + 1) + int(SEMITONES[name])
	return 440.0 * pow(2.0, (midi - 69) / 12.0)


## How long `notes` lasts, in eighth notes.
static func eighths(notes: String) -> int:
	var total: int = 0
	for token: String in notes.split(" ", false):
		total += int(token.get_slice(":", 1))
	return total


## A line of notes ("C4:2 E4:2 R:4") at `bpm`, played on `wave` (or DRUMS). Each note sounds for
## `legato` of its length.
static func sequence(notes: String, bpm: float, wave: StringName, volume: float, duty: float = 0.5,
		legato: float = 0.9) -> PackedFloat32Array:
	var eighth: float = 60.0 / bpm / 2.0
	var out: PackedFloat32Array = PackedFloat32Array()
	var hit: int = 0
	for token: String in notes.split(" ", false):
		var length: float = int(token.get_slice(":", 1)) * eighth
		var name: String = token.get_slice(":", 0)
		var sound: PackedFloat32Array
		if wave == DRUMS:
			hit += 1
			sound = _drum(name, volume, hit)
		else:
			var hz: float = note_hz(name)
			sound = tone(wave, hz, hz, length * legato, volume, 0.006, minf(0.06, length * 0.4), duty) if hz > 0.0 else PackedFloat32Array()
		var slot: PackedFloat32Array = silence(length)
		for i: int in mini(sound.size(), slot.size()):
			slot[i] = sound[i]
		out.append_array(slot)
	return out


## A song: each track {"wave", "volume", "duty"?, "notes"} played together at `bpm`, then kept
## under `peak`.
static func song(tracks: Array, bpm: float, peak: float = 0.9) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	for track: Dictionary in tracks:
		out = mix(out, sequence(str(track["notes"]), bpm, StringName(str(track["wave"])),
			float(track.get("volume", 0.25)), float(track.get("duty", 0.5))))
	return limit(out, peak)


## A plucked string at `hz`, ringing away over about `ring` seconds (a thousandth of its
## loudness by then). `soft` from 0 to 0.5 is how dull it is. The string is a short burst of
## noise going round a loop as long as the note's wave, a little duller each time round; `seed`
## makes it the same every time.
static func pluck(hz: float, ring: float, volume: float = 0.5, soft: float = 0.4, seed: int = 1) -> PackedFloat32Array:
	var count: int = maxi(int(ring * RATE), 0)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	if hz <= 0.0 or count == 0:
		return out
	soft = clampf(soft, 0.0, 0.5)
	# The duller part of the loop holds the wave back by `soft` of a sample: the rest is the line.
	var line: float = RATE / hz - soft
	var whole: int = maxi(int(line), 1)
	var part: float = clampf(line - whole, 0.0, 1.0)
	var keep: float = pow(10.0, -3.0 / (hz * ring))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed
	var burst: PackedFloat32Array = PackedFloat32Array()
	burst.resize(whole + 1)
	for i: int in burst.size():
		burst[i] = rng.randf_range(-1.0, 1.0)
	# A finger, not a pick: the burst smoothed over a share of the wave, more the duller it is.
	burst = _smoothed(_smoothed(burst, 0.05 + 0.25 * soft), 0.05 + 0.25 * soft)
	var middle: float = 0.0
	for sample: float in burst:
		middle += sample / burst.size()
	var top: float = 0.001
	for i: int in burst.size():
		burst[i] -= middle
		top = maxf(top, absf(burst[i]))
	var before: float = 0.0
	for i: int in count:
		var round_again: float
		if i <= whole:
			round_again = burst[i] / top
			out[i] = round_again
		else:
			round_again = lerpf(out[i - whole], out[i - whole - 1], part)
			out[i] = keep * lerpf(round_again, before, soft)
		before = round_again
	for i: int in count:
		out[i] *= volume * envelope(i, count, 0.004, minf(0.08, ring * 0.3))
	return out


## `burst`, a ring of samples, each the average of those round it over `share` of its length.
static func _smoothed(burst: PackedFloat32Array, share: float) -> PackedFloat32Array:
	var count: int = burst.size()
	var wide: int = clampi(int(count * share), 1, count)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	for i: int in count:
		for j: int in wide:
			out[i] += burst[(i + j) % count] / wide
	return out


## A soft reed at `hz` for `seconds`: two voices a hair apart, swelling in and dying away.
static func reed(hz: float, seconds: float, volume: float = 0.5, attack: float = 0.2, release: float = 0.4) -> PackedFloat32Array:
	var count: int = maxi(int(seconds * RATE), 0)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var total: float = 0.0
	for level: float in REED_PARTS:
		total += level
	for n: int in REED_PARTS.size():
		if hz * (n + 1) >= RATE * 0.45:
			break
		var level: float = REED_PARTS[n] / total * 0.5 * volume
		var one: float = TAU * hz * (n + 1) * 1.0012 / RATE
		var other: float = TAU * hz * (n + 1) * 0.9988 / RATE
		for i: int in count:
			out[i] += level * (sin(one * i) + sin(other * i))
	for i: int in count:
		out[i] *= envelope(i, count, attack, release)
	return out


## Wind for a loop of `count` samples: dull noise that swells and drops `swells` times, its end
## laid over its beginning so it goes round without a seam.
static func wind(count: int, volume: float, swells: int = 3, seed: int = 1) -> PackedFloat32Array:
	var lap: int = mini(RATE, count)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed
	var raw: PackedFloat32Array = PackedFloat32Array()
	raw.resize(count + lap)
	var low: float = 0.0
	var lower: float = 0.0
	var slow: float = 0.0
	for i: int in raw.size():
		low = lerpf(low, rng.randf_range(-1.0, 1.0), 0.09)
		lower = lerpf(lower, low, 0.09)
		slow = lerpf(slow, lower, 0.004)
		raw[i] = lower - slow
	var top: float = maxf(loudest(raw), 0.001)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	for i: int in count:
		var sample: float = raw[i]
		if i < lap:
			var way: float = float(i) / lap
			sample = raw[i] * sqrt(way) + raw[count + i] * sqrt(1.0 - way)
		var swell: float = 0.55 - 0.45 * cos(TAU * swells * i / count)
		out[i] = sample / top * volume * swell
	return out


## `samples` with themselves heard again `after` seconds later, `times` times, each `fade` of
## the one before. What comes after the end is heard at the beginning, as in a loop.
static func echo(samples: PackedFloat32Array, after: float, fade: float, times: int = 3) -> PackedFloat32Array:
	var out: PackedFloat32Array = samples.duplicate()
	var count: int = samples.size()
	var level: float = 1.0
	for time: int in times:
		level *= fade
		var late: int = int(after * RATE) * (time + 1)
		for i: int in count:
			out[(i + late) % count] += samples[i] * level
	return out


## A song that goes round and round, `song` as tools/audio/make_audio.gd writes it: "bpm",
## "tracks" ({"wave", "volume", "notes"} and, for a plucked string, "ring" in seconds and
## "soft"), and, if it has them, "wind" (how loud) with "swells", "echo" (how much of each
## sound comes back, three eighths later) and "level" (how loud the whole is on the average).
## Every sound rings out past its written length, and past the end into the beginning.
static func loop_song(song: Dictionary, peak: float = 0.9) -> PackedFloat32Array:
	var tracks: Array = song["tracks"]
	var eighth: float = 60.0 / float(song["bpm"]) / 2.0
	var length: int = 0
	for track: Dictionary in tracks:
		length = maxi(length, eighths(str(track["notes"])))
	var out: PackedFloat32Array = silence(length * eighth)
	var count: int = out.size()
	var hit: int = 0
	for track: Dictionary in tracks:
		var wave: StringName = StringName(str(track["wave"]))
		var volume: float = float(track.get("volume", 0.25))
		var at: int = 0
		for token: String in str(track["notes"]).split(" ", false):
			var long: int = int(token.get_slice(":", 1))
			for name: String in token.get_slice(":", 0).split("+", false):
				hit += 1
				var sound: PackedFloat32Array = _voice(track, wave, name, long * eighth, volume, hit)
				var start: int = int(at * eighth * RATE)
				for i: int in mini(sound.size(), count):
					out[(start + i) % count] += sound[i]
			at += long
	if song.has("echo"):
		out = echo(out, 3.0 * eighth, float(song["echo"]))
	if song.has("wind"):
		out = mix(out, wind(count, float(song["wind"]), int(song.get("swells", 3)), 7))
	if song.has("level"):
		out = levelled(out, float(song["level"]))
	return rounded(out, peak)


## How loud `samples` are on the average (the root of the mean square).
static func loudness(samples: PackedFloat32Array) -> float:
	var total: float = 0.0
	for sample: float in samples:
		total += sample * sample
	return sqrt(total / maxi(samples.size(), 1))


## `samples` turned up or down as one to be `level` loud on the average.
static func levelled(samples: PackedFloat32Array, level: float) -> PackedFloat32Array:
	var now: float = loudness(samples)
	var out: PackedFloat32Array = samples.duplicate()
	if now <= 0.0:
		return out
	for i: int in out.size():
		out[i] *= level / now
	return out


static func _voice(track: Dictionary, wave: StringName, name: String, seconds: float, volume: float, hit: int) -> PackedFloat32Array:
	if wave == DRUMS:
		return _drum(name, volume, hit)
	var hz: float = note_hz(name)
	if hz <= 0.0:
		return PackedFloat32Array()
	if wave == PLUCK:
		return pluck(hz, float(track.get("ring", 2.0)), volume, float(track.get("soft", 0.4)), hit)
	if wave == REED:
		var swell: float = minf(0.25, seconds * 0.3)
		return reed(hz, seconds + 0.35, volume, swell, 0.5)
	return tone(wave, hz, hz, seconds * 0.9, volume, 0.006, minf(0.06, seconds * 0.4), float(track.get("duty", 0.5)))


## `samples` with whatever is louder than two thirds of `peak` eased in under it, so a few hard
## strokes don't hold the whole tune down as limit() would.
static func rounded(samples: PackedFloat32Array, peak: float = 0.9) -> PackedFloat32Array:
	var knee: float = peak * 2.0 / 3.0
	var room: float = peak - knee
	var out: PackedFloat32Array = samples.duplicate()
	for i: int in out.size():
		var level: float = absf(out[i])
		if level > knee:
			out[i] = signf(out[i]) * (knee + room * tanh((level - knee) / room))
	return out


## The loudest sample's level.
static func loudest(samples: PackedFloat32Array) -> float:
	var top: float = 0.0
	for sample: float in samples:
		top = maxf(top, absf(sample))
	return top


## `samples` scaled down, if need be, so nothing is louder than `peak`.
static func limit(samples: PackedFloat32Array, peak: float = 0.9) -> PackedFloat32Array:
	var top: float = loudest(samples)
	if top <= peak or top == 0.0:
		return samples
	var out: PackedFloat32Array = samples.duplicate()
	var scale: float = peak / top
	for i: int in out.size():
		out[i] *= scale
	return out


## 16-bit little-endian PCM, as a WAV file holds it.
static func to_pcm16(samples: PackedFloat32Array) -> PackedByteArray:
	var out: PackedByteArray = PackedByteArray()
	out.resize(samples.size() * 2)
	for i: int in samples.size():
		out.encode_s16(i * 2, int(round(clampf(samples[i], -1.0, 1.0) * 32767.0)))
	return out


static func _drum(name: String, volume: float, hit: int) -> PackedFloat32Array:
	match name:
		"K":
			return tone(&"sine", 150.0, 45.0, 0.14, volume * 1.6, 0.002, 0.08)
		"S":
			return tone(&"noise", 9000.0, 6000.0, 0.11, volume, 0.002, 0.08, 0.5, hit)
		"H":
			return tone(&"noise", 20000.0, 20000.0, 0.035, volume * 0.5, 0.001, 0.03, 0.5, hit)
		"T":
			return tone(&"sine", 96.0, 52.0, 0.22, volume * 1.4, 0.006, 0.16)
		"C":
			return tone(&"noise", 5200.0, 3600.0, 0.09, volume * 0.45, 0.02, 0.06, 0.5, hit)
		"I":
			var iron: PackedFloat32Array = silence(1.1)
			for part: float in IRON_PARTS:
				iron = mix(iron, tone(&"sine", 262.0 * part, 262.0 * part, 1.1 / sqrt(part), volume * float(IRON_PARTS[part]), 0.002, 1.0 / sqrt(part)))
			return iron
	return PackedFloat32Array()
