extends GdUnitTestSuite
## The wasteland's own tunes (N11, docs/progress/N11-plan.md section 1): seven songs made in
## code and played with xDeviruchi's pack or without it. Nobody can hear them here, so what
## can be measured is: their length, the seam where they go round, how loud they are beside
## each other, that nothing clips and that none falls silent.

const AudioTool: GDScript = preload("res://tools/audio/make_audio.gd")
const Steps: GDScript = preload("res://tests/support/area_steps.gd")

const NEW: Array[StringName] = [&"title", &"village", &"homestead", &"homestead_night", &"countryside", &"ploughlands", &"night"]
## The average loudness each was written for: near that of the tune it takes the place of.
const LEVELS: Dictionary = {
	&"title": 0.20, &"village": 0.225, &"homestead": 0.205, &"homestead_night": 0.12,
	&"countryside": 0.215, &"ploughlands": 0.18, &"night": 0.16,
}

var _area: Node


func before_test() -> void:
	GameState.clear()
	GameState.new_game()


func after_test() -> void:
	if is_instance_valid(_area):
		_area.free()
	_area = null
	Audio.play_music(&"")
	GameState.clear()


func test_the_seven_are_the_ones_that_play_baked_and_the_pack_keeps_the_rest() -> void:
	for id: StringName in Audio.MUSIC:
		assert_bool(Audio.tracks().plays_baked(id)).override_failure_message(String(id)).is_equal(NEW.has(id))
		if NEW.has(id):
			assert_that(Audio.tracks().baked_of(id)).override_failure_message("%s has a song of its own" % id).is_equal(id)
			assert_str(Audio.tracks().path_of(id)).override_failure_message("the pack's track stays named, for whoever wants it back").ends_with(".ogg")


func test_each_is_a_whole_song_with_its_parts_the_same_length() -> void:
	var songs: Dictionary = AudioTool.get_script_constant_map()["SONGS"]
	for id: StringName in NEW:
		var song: Dictionary = songs[String(id)]
		assert_bool(bool(song.get("loops", false))).override_failure_message("%s rings round" % id).is_true()
		assert_int(int(song["bars"])).override_failure_message("%s has twelve bars at least" % id).is_greater_equal(12)
		for track: Dictionary in song["tracks"]:
			assert_int(Synth.eighths(str(track["notes"]))).override_failure_message("%s, %s" % [id, track["wave"]]).is_equal(int(song["bars"]) * 8)
			for token: String in str(track["notes"]).split(" ", false):
				for note: String in token.get_slice(":", 0).split("+"):
					var known: bool = note in ["R", "K", "S", "H", "T", "C", "I"] if str(track["wave"]) == "drums" else note == "R" or Synth.note_hz(note) > 0.0
					assert_bool(known).override_failure_message("%s: '%s' is a note" % [id, token]).is_true()


func test_the_hearth_phrase_opens_the_title_the_village_and_the_steading() -> void:
	var songs: Dictionary = AudioTool.get_script_constant_map()["SONGS"]
	for id: String in ["title", "village", "homestead"]:
		var notes: PackedStringArray = str(songs[id]["tracks"][0]["notes"]).split(" ", false)
		var pitches: Array[float] = []
		for i: int in 5:
			pitches.append(Synth.note_hz(notes[i].get_slice(":", 0)))
		assert_bool(pitches[0] < pitches[1] and pitches[1] < pitches[2] and pitches[2] < pitches[3]).override_failure_message("%s: four notes rising" % id).is_true()
		assert_float(pitches[4]).override_failure_message("%s: and a step back" % id).is_equal(pitches[2])


func test_what_is_baked_is_as_long_as_written_and_loops_whole() -> void:
	var songs: Dictionary = AudioTool.get_script_constant_map()["SONGS"]
	for id: String in songs:
		var seconds: float = int(songs[id]["bars"]) * 4 * 60.0 / float(songs[id]["bpm"])
		var stream: AudioStreamWAV = Audio.baked_stream(StringName(id))
		assert_float(stream.get_length()).override_failure_message("%s is baked as it is written" % id).is_equal_approx(seconds, 0.02)
		assert_int(stream.loop_mode).is_equal(AudioStreamWAV.LOOP_FORWARD)
		# The import packs the samples: counted by their bytes, the loop once ended a fifth in.
		assert_float(float(stream.loop_end) / stream.mix_rate).override_failure_message("%s loops at its end, not before" % id).is_equal_approx(seconds, 0.02)


func test_none_clips_falls_silent_or_jumps_where_it_goes_round() -> void:
	for id: StringName in NEW:
		var samples: PackedFloat32Array = _samples(id)
		assert_float(Synth.loudest(samples)).override_failure_message("%s stays under the top" % id).is_less_equal(0.91)
		assert_float(Synth.loudness(samples)).override_failure_message("%s is as loud as it was written" % id).is_between(LEVELS[id] * 0.93, LEVELS[id] * 1.03)
		var middle: float = 0.0
		var step: float = 0.0
		var quiet: int = 0
		var longest: int = 0
		for i: int in samples.size():
			middle += samples[i]
			step = maxf(step, absf(samples[i] - samples[i - 1])) if i > 0 else step
			quiet = quiet + 1 if absf(samples[i]) < 0.004 else 0
			longest = maxi(longest, quiet)
		assert_float(absf(middle / samples.size())).override_failure_message("%s leans to neither side" % id).is_less(0.005)
		assert_float(absf(samples[0] - samples[samples.size() - 1])).override_failure_message("%s goes round without a jump" % id).is_less(step * 0.25)
		assert_int(longest).override_failure_message("%s never falls silent for a second" % id).is_less(Synth.RATE)


func test_the_nights_are_the_quiet_ones() -> void:
	var loud: Dictionary = {}
	for id: StringName in NEW:
		loud[id] = Synth.loudness(_samples(id))
	assert_float(loud[&"homestead_night"]).is_less(loud[&"night"])
	assert_float(loud[&"night"]).is_less(loud[&"ploughlands"])
	assert_float(loud[&"ploughlands"]).is_less(loud[&"countryside"])
	assert_float(loud[&"homestead_night"]).is_less(loud[&"homestead"])


func test_the_ploughlands_play_their_own_tune_by_day_and_the_games_after_dark() -> void:
	GameState.set_time(float(GameState.day_clock().in_day("12:00")))
	_area = Steps.load_area("res://world/areas/ploughlands/ploughlands.tscn", _area)
	assert_that(Audio.current_music).is_equal(&"ploughlands")
	GameState.set_time(float(GameState.day_clock().in_day("21:00")))
	assert_that(Audio.current_music).is_equal(&"night")


## The samples of audio/music/<id>.wav as they were baked, from -1 to 1.
func _samples(id: StringName) -> PackedFloat32Array:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes("res://audio/music/%s.wav" % id)
	var at: int = 12
	while bytes.slice(at, at + 4).get_string_from_ascii() != "data":
		at += 8 + bytes.decode_u32(at + 4)
	@warning_ignore("integer_division")
	var count: int = bytes.decode_u32(at + 4) / 2
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	for i: int in count:
		out[i] = bytes.decode_s16(at + 8 + i * 2) / 32767.0
	return out
