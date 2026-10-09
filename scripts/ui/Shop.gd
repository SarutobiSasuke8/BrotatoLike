class_name Shop
extends CanvasLayer

signal shop_closed

var _shop_items: Array = []
var _gold_label: Label
var _player_ref: Node2D

# Call this to open the shop. Pass the player node so max_health upgrades
# can immediately heal the player to the new cap.
func open(player: Node2D) -> void:
	_player_ref = player
	_shop_items = []
	_build()

# ── UI construction ──────────────────────────────────────────────────────────

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.0, 0.80)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 28)
	panel.add_child(margin)

	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 14)
	margin.add_child(inner)

	var title := Label.new()
	title.text = "SHOP  —  Wave %d Complete!" % (GameState.wave - 1)
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inner.add_child(title)

	_gold_label = Label.new()
	_gold_label.text = "Gold: %d" % GameState.gold
	_gold_label.add_theme_font_size_override("font_size", 19)
	_gold_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	_gold_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inner.add_child(_gold_label)

	inner.add_child(HSeparator.new())

	var pool := GameState.UPGRADES.duplicate()
	pool.shuffle()
	var offers := pool.slice(0, min(3, pool.size()))

	for upgrade in offers:
		var btn := Button.new()
		btn.text = "%s   [%d gold]" % [upgrade.label, upgrade.cost]
		btn.add_theme_font_size_override("font_size", 17)
		btn.disabled = GameState.gold < upgrade.cost
		_shop_items.append({"btn": btn, "upgrade": upgrade})
		inner.add_child(btn)

	# Connect after the full array is built so each closure captures its own item
	for item in _shop_items:
		var captured := item
		item.btn.pressed.connect(func(): _purchase(captured))

	inner.add_child(HSeparator.new())

	var skip_btn := Button.new()
	skip_btn.text = "Continue to Wave %d  →" % GameState.wave
	skip_btn.add_theme_font_size_override("font_size", 17)
	skip_btn.pressed.connect(_close)
	inner.add_child(skip_btn)

# ── Purchase logic ───────────────────────────────────────────────────────────

func _purchase(item: Dictionary) -> void:
	var upgrade: Dictionary = item.upgrade
	if GameState.gold < upgrade.cost:
		return

	GameState.gold -= upgrade.cost
	GameState.apply_upgrade(upgrade)
	AudioManager.play_sfx("shop_buy")
	GameState.gold_changed.emit(GameState.gold)
	_gold_label.text = "Gold: %d" % GameState.gold

	var btn: Button = item.btn
	btn.disabled = true
	btn.text = "✓  " + btn.text

	# Heal player up to the new max when buying a health upgrade
	if upgrade.stat == "max_health" and is_instance_valid(_player_ref):
		_player_ref.health = min(_player_ref.health + upgrade.value, GameState.stats.max_health)
		GameState.health_changed.emit(_player_ref.health, GameState.stats.max_health)

	for other in _shop_items:
		if not other.btn.disabled:
			other.btn.disabled = GameState.gold < other.upgrade.cost

func _close() -> void:
	shop_closed.emit()
	queue_free()
