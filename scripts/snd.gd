extends Node
## 音樂與音效。音檔全部由 tools/make_audio.py 合成。

const SFX := ["swing", "swing2", "hit", "hit2", "heavy", "bow", "fire", "ice", "thunder", "boom",
	"dash", "hurt", "level", "capture", "ui", "roar", "ult", "victory", "defeat", "warn", "wind", "horn"]

var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var _track := ""
var _last := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for s in SFX:
		_streams[s] = load("res://assets/audio/%s.wav" % s)
	for i in 18:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	add_child(_music)


func play(id: String, vol := 1.0, pitch_var := 0.08) -> void:
	var v: float = vol * G.data.sfx
	if v <= 0.01 or not _streams.has(id):
		return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(id, -999)) < 45:
		return
	_last[id] = now
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[id]
	p.volume_db = linear_to_db(v)
	p.pitch_scale = randf_range(1.0 - pitch_var, 1.0 + pitch_var)
	p.play()


func music(id: String) -> void:
	if id == _track:
		return
	_track = id
	if id == "":
		_music.stop()
		return
	var s: AudioStreamOggVorbis = load("res://assets/audio/bgm_%s.ogg" % id)
	s.loop = true
	_music.stream = s
	apply_volume()
	_music.play()


func apply_volume() -> void:
	_music.volume_db = linear_to_db(maxf(0.0001, G.data.music * 0.6))
