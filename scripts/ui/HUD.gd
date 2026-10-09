class_name HUD
extends CanvasLayer

var _health_label: Label
var _wave_label:   Label
var _gold_label:   Label
var _timer_label:  Label
var _level_label:  Label
var _kills_label:  Label
var _xp_bar:       ProgressBar

func _ready() -> void:
	_build()
	GameState.health_changed.connect(_on_health_changed)
	GameState.gold_changed.connect(_on_gold_changed)
	GameState.xp_changed.connect(_on_xp_changed)
	GameState.kills_changed.connect(_on_kills_changed)

func _build() -> void:
	var bar := HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.add_theme_constant_override("separation", 30)
	add_child(bar)

	_health_label = _make_label("HP: 100/100")
	_wave_label   = _make_label("Wave 1")
	_gold_label   = _make_label("Gold: 0")
	_timer_label  = _make_label("⏱ 60")
	_level_label  = _make_label("Lv 1")
	_kills_label  = _make_label("Kills: 0")

	for lbl in [_health_label, _wave_label, _gold_label, _timer_label, _level_label, _kills_label]:
		bar.add_child(lbl)

	_xp_bar = ProgressBar.new()
	_xp_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_xp_bar.offset_top = -18
	_xp_bar.min_value = 0.0
	_xp_bar.max_value = 1.0
	_xp_bar.value = 0.0
	_xp_bar.show_percentage = false
	add_child(_xp_bar)

# ── Public API (called by Game.gd each frame / on wave start) ────────────────

func set_wave(wave: int) -> void:
	_wave_label.text = "Wave %d" % wave

func set_timer(seconds: float) -> void:
	_timer_label.text = "⏱ %d" % max(0, ceili(seconds))

# ── Signal handlers ──────────────────────────────────────────────────────────

func _on_health_changed(current: int, maximum: int) -> void:
	_health_label.text = "HP: %d/%d" % [current, maximum]
	var pct := float(current) / float(maximum)
	var col := Color.RED if pct < 0.3 else (Color(1.0, 0.65, 0.0) if pct < 0.6 else Color.WHITE)
	_health_label.add_theme_color_override("font_color", col)

func _on_gold_changed(amount: int) -> void:
	_gold_label.text = "Gold: %d" % amount

func _on_xp_changed(current: int, next: int) -> void:
	_level_label.text = "Lv %d" % GameState.player_level
	_xp_bar.value = float(current) / float(next)

func _on_kills_changed(total: int) -> void:
	_kills_label.text = "Kills: %d" % total

# ── Helpers ──────────────────────────────────────────────────────────────────

func _make_label(txt: String) -> Label:
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_color_override("font_shadow_color", Color.BLACK)
	lbl.add_theme_constant_override("shadow_offset_x", 2)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return lbl
