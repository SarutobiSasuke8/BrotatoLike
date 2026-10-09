extends Node2D

const PLAYER_SCENE  = preload("res://scenes/player/Player.tscn")
const ENEMY_SCENE   = preload("res://scenes/enemies/Enemy.tscn")
const CHARGER_SCENE = preload("res://scenes/enemies/Charger.tscn")

const WAVE_DURATION       := 60.0
const BASE_SPAWN_INTERVAL := 2.0
const WAVE_CAP            := 20   # surviving this many waves triggers the win screen

var player:      Node2D = null
var wave_timer:  float  = 0.0
var spawn_timer: float  = 0.0
var in_shop:     bool   = false

var _hud:   HUD
var _shop:  Shop
var _pause: PauseMenu

func _ready() -> void:
	GameState.reset()
	_setup_background()

	_hud = HUD.new()
	add_child(_hud)

	_pause = PauseMenu.new()
	add_child(_pause)

	player = PLAYER_SCENE.instantiate()
	player.died.connect(_on_player_died)
	add_child(player)
	player.global_position = get_viewport_rect().size / 2

	AudioManager.play_music("arena")
	_start_wave()

func _process(delta: float) -> void:
	if in_shop:
		return

	wave_timer  -= delta
	spawn_timer -= delta

	_hud.set_timer(wave_timer)

	if spawn_timer <= 0.0:
		_spawn_enemy()
		spawn_timer = max(0.3, BASE_SPAWN_INTERVAL - GameState.wave * 0.1)

	if wave_timer <= 0.0:
		_end_wave()

# ── Wave flow ────────────────────────────────────────────────────────────────

func _start_wave() -> void:
	in_shop = false
	wave_timer  = WAVE_DURATION
	spawn_timer = 1.5
	_hud.set_wave(GameState.wave)

func _end_wave() -> void:
	wave_timer = INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()
	GameState.wave += 1

	if GameState.wave > WAVE_CAP:
		_show_win()
	else:
		_open_shop()

# ── Enemy spawning ───────────────────────────────────────────────────────────

func _spawn_enemy() -> void:
	var vp   := get_viewport_rect().size
	var side := randi() % 4
	var spawn_pos: Vector2 = [
		Vector2(randf_range(0.0, vp.x), -50.0),
		Vector2(randf_range(0.0, vp.x), vp.y + 50.0),
		Vector2(-50.0, randf_range(0.0, vp.y)),
		Vector2(vp.x + 50.0, randf_range(0.0, vp.y)),
	][side]

	# Charger unlocks at wave 3, Brute at wave 5.
	var roll := randf()
	var wave := GameState.wave

	if wave >= 3 and roll < 0.12:
		var charger := CHARGER_SCENE.instantiate()
		charger.global_position = spawn_pos
		add_child(charger)
		charger.setup_for_wave(wave)
		return

	var enemy = ENEMY_SCENE.instantiate()
	enemy.global_position = spawn_pos
	add_child(enemy)

	var type := "normal"
	if wave >= 5 and roll < 0.20:
		type = "brute"
	elif roll < 0.40:
		type = "speeder"
	elif roll < 0.55:
		type = "tank"
	enemy.setup_type(type, wave)

# ── Shop ─────────────────────────────────────────────────────────────────────

func _open_shop() -> void:
	in_shop = true
	_shop = Shop.new()
	_shop.shop_closed.connect(_on_shop_closed)
	add_child(_shop)
	_shop.open(player)

func _on_shop_closed() -> void:
	_shop = null  # Shop calls queue_free() on itself before emitting
	_start_wave()

# ── Run end (win / death) ────────────────────────────────────────────────────

func _end_run() -> void:
	in_shop = true        # halt wave processing
	_pause.enabled = false  # end screens own input now
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()

func _show_win() -> void:
	_end_run()
	var win := WinScreen.new()
	add_child(win)
	win.show_screen()

func _on_player_died() -> void:
	_end_run()
	var game_over := GameOver.new()
	add_child(game_over)
	game_over.show_screen()

# ── Background ───────────────────────────────────────────────────────────────

func _setup_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.10, 0.10, 0.13)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	move_child(bg, 0)
