class_name GameOver
extends CanvasLayer

func show_screen() -> void:
	_build()
	_record_run()

func _record_run() -> void:
	SaveSystem.append_run({
		"outcome":   "death",
		"wave":      GameState.wave,
		"level":     GameState.player_level,
		"gold":      GameState.gold,
		"kills":     GameState.kills,
		"character": GameState.selected_character.get("name", "Unknown"),
	})

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.0, 0.85)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	center.add_child(vbox)

	var title := Label.new()
	title.text = "YOU DIED"
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", Color.RED)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var info := Label.new()
	info.text = "Wave %d  |  Level %d  |  %d Gold  |  %d Kills" % [
		GameState.wave, GameState.player_level, GameState.gold, GameState.kills
	]
	info.add_theme_font_size_override("font_size", 21)
	info.add_theme_color_override("font_color", Color.WHITE)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(info)

	if not GameState.selected_character.is_empty():
		var char_label := Label.new()
		char_label.text = "Played as: %s" % GameState.selected_character.name
		char_label.add_theme_font_size_override("font_size", 18)
		char_label.add_theme_color_override("font_color", GameState.selected_character.color)
		char_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(char_label)

	vbox.add_child(HSeparator.new())

	var play_again_btn := Button.new()
	play_again_btn.text = "Play Again"
	play_again_btn.add_theme_font_size_override("font_size", 22)
	play_again_btn.custom_minimum_size = Vector2(200, 0)
	play_again_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/ui/CharacterSelect.tscn"))
	vbox.add_child(play_again_btn)

	var menu_btn := Button.new()
	menu_btn.text = "Main Menu"
	menu_btn.add_theme_font_size_override("font_size", 18)
	menu_btn.custom_minimum_size = Vector2(200, 0)
	menu_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn"))
	vbox.add_child(menu_btn)
