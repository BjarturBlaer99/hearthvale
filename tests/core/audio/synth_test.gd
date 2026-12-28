extends GdUnitTestSuite
## Synth: tones last as long as asked and stay within their volume, fading in and out; notes
## have the right pitch; sequences and songs last their written length and never clip; noise
## is the same every time; PCM16 holds two bytes a sample.

const RATE: int = Synth.RATE


func test_a_tone_lasts_its_length_stays_within_its_volume_and_fades_at_both_ends() -> void:
	for wave: StringName in Synth.WAVES:
		var samples: PackedFloat32Array = Synth.tone(wave, 440.0, 440.0, 0.5, 0.4, 0.01, 0.05)
		assert_int(samples.size()).is_equal(RATE / 2)
		assert_float(Synth.loudest(samples)).override_failure_message("%s within its volume" % wave).is_less_equal(0.4001)
		assert_float(absf(samples[0])).override_failure_message("%s fades in" % wave).is_less(0.01)
		assert_float(absf(samples[samples.size() - 1])).override_failure_message("%s fades out" % wave).is_less(0.01)
	assert_float(Synth.loudest(Synth.tone(&"square", 440.0, 440.0, 0.2, 0.4))).override_failure_message("a square reaches its volume").is_equal_approx(0.4, 0.001)


func test_noise_is_the_same_every_time_for_a_seed() -> void:
	var a: PackedFloat32Array = Synth.tone(&"noise", 9000.0, 9000.0, 0.1, 0.5, 0.0, 0.0, 0.5, 7)
	var b: PackedFloat32Array = Synth.tone(&"noise", 9000.0, 9000.0, 0.1, 0.5, 0.0, 0.0, 0.5, 7)
	var c: PackedFloat32Array = Synth.tone(&"noise", 9000.0, 9000.0, 0.1, 0.5, 0.0, 0.0, 0.5, 8)
	assert_bool(a == b).is_true()
	assert_bool(a == c).override_failure_message("another seed, another noise").is_false()


func test_notes_have_their_pitch() -> void:
	assert_float(Synth.note_hz("A4")).is_equal_approx(440.0, 0.001)
	assert_float(Synth.note_hz("C4")).is_equal_approx(261.626, 0.01)
	assert_float(Synth.note_hz("F#5")).is_equal_approx(739.989, 0.01)
	assert_float(Synth.note_hz("Bb1")).is_equal_approx(Synth.note_hz("A#1"), 0.0001)
	assert_float(Synth.note_hz("R")).is_equal(0.0)
	assert_float(Synth.note_hz("H9")).is_equal(0.0)


func test_a_sequence_lasts_its_written_length() -> void:
	var notes: String = "C4:2 E4:2 R:2 G4:2 K:0"
	assert_int(Synth.eighths(notes)).is_equal(8)
	# At 120 bpm an eighth is a quarter of a second: eight of them, two seconds.
	assert_int(Synth.sequence("C4:2 E4:2 R:2 G4:2", 120.0, &"square", 0.3).size()).is_equal(RATE * 2)
	assert_int(Synth.sequence("K:2 S:2 H:2 S:2", 120.0, Synth.DRUMS, 0.3).size()).is_equal(RATE * 2)


func test_a_song_mixes_its_tracks_and_never_clips() -> void:
	var tracks: Array = [
		{"wave": "square", "volume": 0.9, "notes": "C4:4 G4:4"},
		{"wave": "triangle", "volume": 0.9, "notes": "C3:8"},
		{"wave": "drums", "volume": 0.9, "notes": "K:2 S:2 K:2 S:2"},
	]
	var samples: PackedFloat32Array = Synth.song(tracks, 120.0)
	assert_int(samples.size()).is_equal(RATE * 2)
	assert_float(Synth.loudest(samples)).override_failure_message("kept under the peak").is_less_equal(0.9001)


func test_mixing_lines_up_and_grows() -> void:
	var base: PackedFloat32Array = Synth.silence(0.1)
	var part: PackedFloat32Array = PackedFloat32Array([0.5, 0.5])
	var out: PackedFloat32Array = Synth.mix(base, part, 0.2)
	assert_int(out.size()).is_equal(int(0.2 * RATE) + 2)
	assert_float(out[int(0.2 * RATE)]).is_equal(0.5)
	assert_int(Synth.join([part, part]).size()).is_equal(4)


func test_pcm16_holds_two_bytes_a_sample_at_full_scale() -> void:
	var pcm: PackedByteArray = Synth.to_pcm16(PackedFloat32Array([1.0, -1.0, 0.0, 2.0]))
	assert_int(pcm.size()).is_equal(8)
	assert_int(pcm.decode_s16(0)).is_equal(32767)
	assert_int(pcm.decode_s16(2)).is_equal(-32767)
	assert_int(pcm.decode_s16(4)).is_equal(0)
	assert_int(pcm.decode_s16(6)).override_failure_message("clipped, not wrapped").is_equal(32767)


func test_a_plucked_string_is_in_tune_and_rings_away() -> void:
	for note: String in ["A1", "D3", "A4", "C6"]:
		var hz: float = Synth.note_hz(note)
		var sound: PackedFloat32Array = Synth.pluck(hz, 2.0, 0.5, 0.4, 3)
		assert_int(sound.size()).is_equal(RATE * 2)
		assert_float(_cents(_pitch(sound, hz), hz)).override_failure_message("%s is in tune" % note).is_between(-5.0, 5.0)
		var first: float = Synth.loudness(sound.slice(0, RATE / 4))
		assert_float(Synth.loudness(sound.slice(RATE + RATE / 2))).override_failure_message("%s has rung away" % note).is_less(first * 0.1)
		assert_float(Synth.loudest(sound)).is_less_equal(0.55)
	assert_array(Array(Synth.pluck(220.0, 0.2, 0.5, 0.4, 3))).override_failure_message("the same every time").is_equal(Array(Synth.pluck(220.0, 0.2, 0.5, 0.4, 3)))
	assert_int(Synth.pluck(0.0, 1.0).size()).is_equal(RATE)


func test_a_reed_swells_in_and_dies_away_in_tune() -> void:
	var sound: PackedFloat32Array = Synth.reed(220.0, 2.0, 0.5, 0.3, 0.5)
	assert_float(_cents(_pitch(sound, 220.0), 220.0)).is_between(-5.0, 5.0)
	assert_float(Synth.loudest(sound.slice(0, 200))).is_less(0.05)
	assert_float(Synth.loudest(sound.slice(sound.size() - 200))).is_less(0.05)
	assert_float(Synth.loudest(sound)).is_between(0.15, 0.5)
	# Both its voices are on the note: the octave is an overtone, well under it.
	var early: PackedFloat32Array = sound.slice(RATE * 7 / 20, RATE * 11 / 20)
	assert_float(_strength(early, 440.0)).is_less(_strength(early, 220.0) * 0.6)


func test_an_echo_and_a_song_go_past_the_end_into_the_beginning() -> void:
	var tick: PackedFloat32Array = Synth.silence(1.0)
	tick[RATE - 100] = 0.8
	var heard: PackedFloat32Array = Synth.echo(tick, 0.25, 0.5, 2)
	assert_int(heard.size()).is_equal(RATE)
	assert_float(heard[RATE - 100]).is_equal_approx(0.8, 0.0001)
	assert_float(heard[int(0.25 * RATE) - 100]).is_equal_approx(0.4, 0.0001)
	assert_float(heard[int(0.25 * RATE) * 2 - 100]).is_equal_approx(0.2, 0.0001)
	# A string plucked at the very end of a song is still ringing as the song begins again.
	var song: PackedFloat32Array = Synth.loop_song({"bpm": 120, "tracks": [
		{"wave": "pluck", "ring": 1.5, "volume": 0.5, "notes": "R:7 A3:1"}]})
	assert_int(song.size()).is_equal(RATE * 2)
	assert_float(Synth.loudness(song.slice(0, RATE / 4))).is_greater(0.02)
	assert_float(Synth.loudness(song.slice(RATE * 3 / 2, RATE * 7 / 4 - 50))).is_less(0.01)
	assert_float(absf(song[0] - song[song.size() - 1])).override_failure_message("no step at the seam").is_less(0.1)


func test_a_loop_song_plays_chords_at_the_level_it_asks_for() -> void:
	var one: PackedFloat32Array = Synth.loop_song({"bpm": 120, "tracks": [{"wave": "reed", "volume": 0.2, "notes": "A3:8"}]})
	var chord: PackedFloat32Array = Synth.loop_song({"bpm": 120, "tracks": [{"wave": "reed", "volume": 0.2, "notes": "A3+C4+E4:8"}]})
	assert_int(chord.size()).is_equal(one.size())
	assert_float(Synth.loudness(chord)).is_greater(Synth.loudness(one) * 1.5)
	var level: PackedFloat32Array = Synth.loop_song({"bpm": 120, "level": 0.1, "wind": 0.05, "tracks": [{"wave": "reed", "volume": 0.2, "notes": "A3:8"}]})
	assert_float(Synth.loudness(level)).is_equal_approx(0.1, 0.005)


func test_wind_goes_round_without_a_seam_and_hard_strokes_are_eased_under_the_top() -> void:
	var air: PackedFloat32Array = Synth.wind(RATE * 4, 0.3, 2, 5)
	assert_int(air.size()).is_equal(RATE * 4)
	assert_float(Synth.loudest(air)).is_between(0.1, 0.31)
	var most: float = 0.0
	for i: int in range(1, air.size()):
		most = maxf(most, absf(air[i] - air[i - 1]))
	assert_float(absf(air[0] - air[air.size() - 1])).override_failure_message("the seam is a step like any other").is_less_equal(most)
	# And no more than three times the steps on either side of it, whatever the wind.
	for seed: int in range(1, 9):
		air = Synth.wind(RATE * 2, 0.3, 2, seed)
		var near: float = 0.0
		for i: int in range(1, 60):
			near = maxf(near, maxf(absf(air[i] - air[i - 1]), absf(air[air.size() - i] - air[air.size() - i - 1])))
		assert_float(absf(air[0] - air[air.size() - 1])).override_failure_message("the seam of wind %d" % seed).is_less_equal(near * 3.0)
	var eased: PackedFloat32Array = Synth.rounded(PackedFloat32Array([0.3, -0.6, 0.8, -4.0]), 0.9)
	assert_float(eased[0]).is_equal_approx(0.3, 0.0001)
	assert_float(eased[1]).is_equal_approx(-0.6, 0.0001)
	assert_float(eased[2]).is_between(0.7, 0.8)
	assert_float(eased[3]).is_between(-0.9001, -0.85)


## How high `sound` is, near `near`: the step at which it is most like itself.
func _pitch(sound: PackedFloat32Array, near: float) -> float:
	var waves: int = maxi(int(120.0 * near / RATE), 1)
	var from: int = int(RATE / near * waves * 0.95)
	var likes: Array[float] = []
	for lag: int in range(from, int(RATE / near * waves * 1.05) + 2):
		var like: float = 0.0
		for i: int in range(3000, 6000):
			like += sound[i] * sound[i + lag]
		likes.append(like)
	var best: int = clampi(likes.find(likes.max()), 1, likes.size() - 2)
	var bend: float = likes[best - 1] - 2.0 * likes[best] + likes[best + 1]
	var off: float = 0.0 if bend == 0.0 else 0.5 * (likes[best - 1] - likes[best + 1]) / bend
	return RATE * waves / (from + best + off)


func _cents(hz: float, wanted: float) -> float:
	return 1200.0 * log(hz / wanted) / log(2.0)


## How strong a tone of `hz` is in `sound`.
func _strength(sound: PackedFloat32Array, hz: float) -> float:
	var along: float = 0.0
	var across: float = 0.0
	for i: int in sound.size():
		along += sound[i] * cos(TAU * hz * i / RATE)
		across += sound[i] * sin(TAU * hz * i / RATE)
	return 2.0 * sqrt(along * along + across * across) / sound.size()
