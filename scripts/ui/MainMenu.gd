class_name MainMenu
extends CanvasLayer

func _ready() -> void:
	_build()
	AudioManager.play_music("menu")

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.07, 0.10)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 24)
	center.add_child(vbox)

	# Title
	var title := Label.new()
	title.text = "BROTATOLIKE"
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "survive. upgrade. repeat."
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(subtitle)

	vbox.add_child(_spacer(20))

	# Play button
	var play_btn := Button.new()
	play_btn.text = "Play"
	play_btn.add_theme_font_size_override("font_size", 28)
	play_btn.custom_minimum_size = Vector2(220, 0)
	play_btn.pressed.connect(_on_play)
	vbox.add_child(play_btn)

	# Settings button
	var settings_btn := Button.new()
	settings_btn.text = "Settings"
	settings_btn.add_theme_font_size_override("font_size", 22)
	settings_btn.custom_minimum_size = Vector2(220, 0)
	settings_btn.pressed.connect(_open_settings)
	vbox.add_child(settings_btn)

	# Run history button
	var history_btn := Button.new()
	history_btn.text = "Run History"
	history_btn.add_theme_font_size_override("font_size", 22)
	history_btn.custom_minimum_size = Vector2(220, 0)
	history_btn.pressed.connect(_open_history)
	vbox.add_child(history_btn)

	# Quit button
	var quit_btn := Button.new()
	quit_btn.text = "Quit"
	quit_btn.add_theme_font_size_override("font_size", 22)
	quit_btn.custom_minimum_size = Vector2(220, 0)
	quit_btn.pressed.connect(func(): get_tree().quit())
	vbox.add_child(quit_btn)

func _open_settings() -> void:
	var settings := SettingsScreen.new()
	add_child(settings)

func _open_history() -> void:
	var history := RunHistory.new()
	add_child(history)

func _on_play() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/CharacterSelect.tscn")

func _spacer(height: int) -> Control:
	var s := Control.new()
	s.custom_minimum_size = Vector2(0, height)
	return s
