extends Node
## Plays the game's sound effects and music (docs/TECH_DESIGN.md §13).
## - EventBus.sound(id) plays audio/sfx/<id>.wav on one of a few players on the SFX bus.
## - EventBus.music_requested(id) loops tune `id` on the Music bus. The same tune again doesn't
##   restart; empty stops the music.
## The music is the wasteland's own tunes, baked in code (N11; docs/progress/N11-plan.md), and
## xDeviruchi's "16-Bit Fantasy & Adventure" (docs/progress/music-pack-plan.md) for the rest:
## data/rules/music.json (MusicTracks) names each tune's track, its loop and its gain. The
## pack's files are on the player's computer only, never in git; where one is missing the tune
## the tool bakes plays (audio/music/<baked>.wav, looped whole), so a clone without the pack
## still has music. Volumes follow Settings. The buses are made at start. It keeps playing
## while the game is paused, so menus still sound. The sound effects and the baked tunes are
## baked by tools/audio/make_audio.gd. Headless
## (tests, tools) it keeps track of what would play but plays nothing: nobody can hear it, and a
## sound still playing at quit races the dummy mixer and leaks.

const SFX_DIR: String = "res://audio/sfx"
const MUSIC_DIR: String = "res://audio/music"
## Every sound effect (tools/audio/make_audio.gd bakes the same list; a test checks).
const SFX: Array[StringName] = [
	&"sword", &"hit", &"enemy_die", &"hurt", &"heart", &"coin", &"item_get", &"heart_get", &"door",
	&"solved", &"secret", &"arrow", &"bomb_set", &"bomb", &"crystal", &"push", &"plate", &"clink",
	&"stomp", &"gaze", &"stun", &"boss_die", &"menu_move", &"menu_select", &"pause", &"nope", &"cut",
	&"pot", &"quest", &"torch", &"snuff", &"fall", &"sink", &"whiff", &"eat", &"morning", &"collapse",
	&"hoe", &"pour", &"fill", &"plant", &"harvest", &"skill", &"friend",
	&"wisp_flare", &"wisp_dart",
	&"pick", &"rock_break", &"lift", &"craft", &"furnace",
	&"set_down", &"take_up", &"built",
	&"cluck", &"bleat", &"low",
	&"charger_paw", &"charger_rush", &"charger_crash",
	&"drink", &"search",
]
## Every tune the game asks for (data/rules/music.json names a track for each; a test checks).
const MUSIC: Array[StringName] = [&"village", &"countryside", &"dungeon", &"boss", &"night", &"marsh", &"mine", &"homestead", &"homestead_night", &"ploughlands", &"title", &"ending", &"final_boss"]
## The rules that say which track each tune plays.
const MUSIC_RULES: StringName = &"music"
const MUSIC_BUS: StringName = &"Music"
const SFX_BUS: StringName = &"SFX"
## Sound effects that can overlap.
const VOICES: int = 8

## The tune playing (empty: none).
var current_music: StringName = &""
## The last sound effect played (for tests).
var last_sound: StringName = &""
## Whether the tune playing is the pack's file (false: the baked tune, or none).
var playing_pack: bool = false
## Where the pack's files are looked for ("": the rules' folder). Tests point it elsewhere.
var pack_folder: String = ""

var _voices: Array[AudioStreamPlayer] = []
var _next_voice: int = 0
var _music: AudioStreamPlayer
var _streams: Dictionary = {}
var _silent: bool = false
var _tracks: MusicTracks


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_silent = DisplayServer.get_name() == "headless"
	_make_bus(MUSIC_BUS)
	_make_bus(SFX_BUS)
	for i: int in VOICES:
		var voice: AudioStreamPlayer = AudioStreamPlayer.new()
		voice.bus = SFX_BUS
		add_child(voice)
		_voices.append(voice)
	_music = AudioStreamPlayer.new()
	_music.bus = MUSIC_BUS
	add_child(_music)
	EventBus.sound.connect(play_sfx)
	EventBus.music_requested.connect(play_music)
	EventBus.settings_changed.connect(apply_volumes)
	apply_volumes()


## Plays sound effect `id`. Returns false (with a warning) if there's no such sound.
func play_sfx(id: StringName) -> bool:
	var stream: AudioStream = _stream(SFX_DIR, id)
	if stream == null:
		push_warning("Audio: no sound '%s' in %s." % [id, SFX_DIR])
		return false
	last_sound = id
	if _silent:
		return true
	var voice: AudioStreamPlayer = _voices[_next_voice]
	_next_voice = (_next_voice + 1) % _voices.size()
	voice.stream = stream
	voice.play()
	return true


## Loops tune `id` (empty: stops the music): the pack's track if its file is here, else the
## baked tune. The tune already playing carries on. Returns false (with a warning) if there's
## no such tune.
func play_music(id: StringName) -> bool:
	if id == current_music:
		return true
	if id == &"":
		current_music = id
		playing_pack = false
		_music.stop()
		return true
	var stream: AudioStream = music_stream(id)
	if stream == null:
		push_warning("Audio: no tune '%s' in %s." % [id, MUSIC_DIR])
		return false
	current_music = id
	playing_pack = stream is AudioStreamOggVorbis
	if _silent:
		return true
	_music.stream = stream
	_music.volume_db = tracks().gain_db(id) if playing_pack else 0.0
	_music.play()
	return true


## The stream tune `id` plays, set to loop: the pack's file if it is here, else the baked tune
## (null if neither is). A tune the rules say plays baked is the baked one with the pack or
## without it.
func music_stream(id: StringName) -> AudioStream:
	var pack: AudioStreamOggVorbis = null if tracks().plays_baked(id) else pack_stream(id)
	if pack != null:
		return pack
	return baked_stream(tracks().baked_of(id))


## The pack's track for tune `id`, its loop set from the rules (null if its file isn't here).
func pack_stream(id: StringName) -> AudioStreamOggVorbis:
	var path: String = pack_path(id)
	if path == "" or not ResourceLoader.exists(path):
		return null
	var stream: AudioStreamOggVorbis = _load_once(path) as AudioStreamOggVorbis
	if stream == null:
		return null
	stream.loop = true
	stream.loop_offset = tracks().loop_start_seconds(id)
	return stream


## Where the pack's file for tune `id` is ("" if the rules name none).
func pack_path(id: StringName) -> String:
	var path: String = tracks().path_of(id)
	if path == "" or pack_folder == "":
		return path
	return pack_folder.path_join(path.get_file())


## Baked tune `id` (audio/music/<id>.wav), looped whole (null if there is none).
func baked_stream(id: StringName) -> AudioStreamWAV:
	var stream: AudioStreamWAV = _stream(MUSIC_DIR, id) as AudioStreamWAV
	if stream == null:
		return null
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	# By its length, not its bytes: the import packs the samples, so there are fewer bytes.
	stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
	return stream


## Which track each tune plays (data/rules/music.json), read when first asked.
func tracks() -> MusicTracks:
	if _tracks == null:
		_tracks = MusicTracks.new(DataRegistry.get_rules(MUSIC_RULES))
	return _tracks


## Everything stops when the game quits, so no sound is left playing on the audio thread.
func _exit_tree() -> void:
	_music.stop()
	_music.stream = null
	for voice: AudioStreamPlayer in _voices:
		voice.stop()
		voice.stream = null
	_streams.clear()


func is_music_playing() -> bool:
	return _music.playing


## Sets both buses from Settings: a volume of 0 mutes.
func apply_volumes() -> void:
	_set_level(MUSIC_BUS, Settings.data.music_volume)
	_set_level(SFX_BUS, Settings.data.sfx_volume)


## Decibels for a volume `level` of 0..SettingsData.VOLUME_MAX (silence: -80).
static func volume_db(level: int) -> float:
	if level <= 0:
		return -80.0
	return linear_to_db(float(level) / SettingsData.VOLUME_MAX)


func _set_level(bus: StringName, level: int) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index, level <= 0)
	AudioServer.set_bus_volume_db(index, volume_db(level))


func _make_bus(bus: StringName) -> void:
	if AudioServer.get_bus_index(bus) != -1:
		return
	AudioServer.add_bus()
	var index: int = AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus)
	AudioServer.set_bus_send(index, &"Master")


func _stream(directory: String, id: StringName) -> AudioStream:
	var path: String = directory.path_join("%s.wav" % id)
	if not _streams.has(path):
		_streams[path] = load(path) if ResourceLoader.exists(path) else null
	return _streams[path]


func _load_once(path: String) -> AudioStream:
	if not _streams.has(path):
		_streams[path] = load(path) as AudioStream
	return _streams[path]
