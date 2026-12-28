extends Node
## Sounds and tunes, all made by the project's own code.

const VOICES := 10

var tune: String = ""
var heard: Array[String] = []
var _voices: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _next: int = 0
var _fade: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i: int in VOICES:
		var v: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(v)
		_voices.append(v)
	_music = AudioStreamPlayer.new()
	add_child(_music)
	Game.settings_changed.connect(_set_levels)


func play(id: String, pitch: float = 1.0) -> void:
	heard.append(id)
	if heard.size() > 60:
		heard.pop_front()
	var p: String = "res://audio/sfx/%s.wav" % id
	if not ResourceLoader.exists(p):
		return
	var v: AudioStreamPlayer = _voices[_next]
	_next = (_next + 1) % VOICES
	v.stream = load(p)
	v.pitch_scale = pitch
	v.volume_db = _db(int(Game.settings["sound"]))
	v.play()


func music(id: String) -> void:
	if id == tune:
		return
	tune = id
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	if _music.playing:
		_fade.tween_property(_music, "volume_db", -50.0, 0.6)
	_fade.tween_callback(_start.bind(id))


func _start(id: String) -> void:
	_music.stop()
	if id == "":
		return
	var s: AudioStreamWAV = load("res://audio/music/%s.wav" % id)
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = int(s.get_length() * s.mix_rate)
	_music.stream = s
	_set_levels()
	_music.play()


func _set_levels() -> void:
	_music.volume_db = _db(int(Game.settings["music"])) - 6.0


func _db(level: int) -> float:
	return -80.0 if level <= 0 else linear_to_db(level / 10.0)
