class_name SettingsScreen
extends CanvasLayer

signal closed

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.0, 0.85)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(440, 0)
	center.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 28)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "SETTINGS"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	vbox.add_child(HSeparator.new())

	vbox.add_child(_make_slider(
		"SFX Volume",
		float(SaveSystem.settings.sfx_volume),
		func(v: float) -> void: SaveSystem.set_sfx_volume(v)
	))
	vbox.add_child(_make_slider(
		"Music Volume",
		float(SaveSystem.settings.music_volume),
		func(v: float) -> void: SaveSystem.set_music_volume(v)
	))

	var fs_check := CheckBox.new()
	fs_check.text = "Fullscreen"
	fs_check.button_pressed = bool(SaveSystem.settings.fullscreen)
	fs_check.add_theme_font_size_override("font_size", 18)
	fs_check.toggled.connect(func(pressed: bool) -> void: SaveSystem.set_fullscreen(pressed))
	vbox.add_child(fs_check)

	vbox.add_child(HSeparator.new())

	var close_btn := Button.new()
	close_btn.text = "Close"
	close_btn.add_theme_font_size_override("font_size", 20)
	close_btn.pressed.connect(_close)
	vbox.add_child(close_btn)

func _make_slider(label_text: String, value: float, on_change: Callable) -> Control:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 4)

	var hbox := HBoxContainer.new()
	row.add_child(hbox)

	var lbl := Label.new()
	lbl.text = label_text
	lbl.add_theme_font_size_override("font_size", 17)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(lbl)

	var value_lbl := Label.new()
	value_lbl.text = "%d%%" % int(value * 100.0)
	value_lbl.add_theme_font_size_override("font_size", 17)
	hbox.add_child(value_lbl)

	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.custom_minimum_size = Vector2(0, 24)
	slider.value_changed.connect(func(v: float) -> void:
		value_lbl.text = "%d%%" % int(v * 100.0)
		on_change.call(v)
	)
	row.add_child(slider)
	return row

# Escape closes Settings only — handled before the parent PauseMenu's _input
# (children receive _input first), so it doesn't also un-pause the game.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()

func _close() -> void:
	closed.emit()
	queue_free()
