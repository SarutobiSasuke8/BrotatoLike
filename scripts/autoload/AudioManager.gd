extends Node

## Autoload singleton for all audio playback.
## Sounds are loaded on first use from res://assets/sounds/{key}.wav/.ogg/.mp3
## Missing files are silently skipped — no crash when placeholders don't exist yet.

const SFX_DIR   := "res://assets/sounds/"
const SFX_EXTS  := [".wav", ".ogg", ".mp3"]
const POOL_SIZE := 8   # concurrent SFX players before oldest is reused

var sfx_volume:   float = 1.0
var music_volume: float = 0.6

var _pool:     Array[AudioStreamPlayer] = []
var _pool_idx: int = 0
var _music:    AudioStreamPlayer
var _cache:    Dictionary = {}   # key -> AudioStream or null (null = confirmed missing)

func _ready() -> void:
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)

	_music = AudioStreamPlayer.new()
	add_child(_music)
	# Loop music by replaying on finish
	_music.finished.connect(func() -> void:
		if _music.stream != null:
			_music.play()
	)

# ── Public API ───────────────────────────────────────────────────────────────

func play_sfx(key: String) -> void:
	var stream := _load(key)
	if stream == null:
		return
	var p := _pool[_pool_idx]
	_pool_idx = (_pool_idx + 1) % POOL_SIZE
	p.stream = stream
	p.volume_db = linear_to_db(sfx_volume)
	p.play()

func play_music(key: String) -> void:
	var stream := _load(key)
	if stream == null:
		return
	if _music.stream == stream and _music.playing:
		return
	_music.stream = stream
	_music.volume_db = linear_to_db(music_volume)
	_music.play()

func stop_music() -> void:
	_music.stream = null
	_music.stop()

func set_sfx_volume(vol: float) -> void:
	sfx_volume = clampf(vol, 0.0, 1.0)
	for p in _pool:
		if p.playing:
			p.volume_db = linear_to_db(sfx_volume)

func set_music_volume(vol: float) -> void:
	music_volume = clampf(vol, 0.0, 1.0)
	_music.volume_db = linear_to_db(music_volume)

# ── Internal ─────────────────────────────────────────────────────────────────

func _load(key: String) -> AudioStream:
	if _cache.has(key):
		return _cache[key]
	for ext in SFX_EXTS:
		var path: String = SFX_DIR + key + ext
		if ResourceLoader.exists(path):
			var stream := ResourceLoader.load(path) as AudioStream
			_cache[key] = stream
			return stream
	_cache[key] = null   # cache the miss — don't hit the filesystem on every call
	return null
