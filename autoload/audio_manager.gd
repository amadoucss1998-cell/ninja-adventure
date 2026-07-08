extends Node
## Manages audio buses and a small pooled one-shot SFX player. No audio
## assets ship with this scaffold (see README) — assign AudioStream
## resources to stats/scenes and these calls start producing sound with no
## further code changes.

const SFX_POOL_SIZE := 8

var _sfx_pool: Array[AudioStreamPlayer] = []
var _pool_index := 0
var music_player: AudioStreamPlayer

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	for i in SFX_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_pool.append(p)

func play_sfx(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	var player := _sfx_pool[_pool_index]
	_pool_index = (_pool_index + 1) % _sfx_pool.size()
	player.stream = stream
	player.volume_db = volume_db
	player.play()

func play_music(stream: AudioStream, fade_time: float = 1.0) -> void:
	if stream == null:
		return
	if music_player.playing and music_player.stream == stream:
		return
	var tween := create_tween()
	if music_player.playing:
		tween.tween_property(music_player, "volume_db", -40.0, fade_time * 0.5)
		tween.tween_callback(func():
			music_player.stream = stream
			music_player.volume_db = 0.0
			music_player.play()
		)
	else:
		music_player.stream = stream
		music_player.volume_db = -40.0
		music_player.play()
		tween.tween_property(music_player, "volume_db", 0.0, fade_time)

func stop_music(fade_time: float = 1.0) -> void:
	if not music_player.playing:
		return
	var tween := create_tween()
	tween.tween_property(music_player, "volume_db", -40.0, fade_time)
	tween.tween_callback(music_player.stop)
