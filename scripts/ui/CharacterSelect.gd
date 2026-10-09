class_name CharacterSelect
extends CanvasLayer

func _ready() -> void:
	_build()

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.07, 0.10)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_vbox.add_theme_constant_override("separation", 20)
	root_vbox.add_theme_constant_override("margin_left", 60)
	root_vbox.add_theme_constant_override("margin_right", 60)
	root_vbox.add_theme_constant_override("margin_top", 50)
	root_vbox.add_theme_constant_override("margin_bottom", 40)
	add_child(root_vbox)

	var title := Label.new()
	title.text = "Choose Your Character"
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root_vbox.add_child(title)

	var cards_row := HBoxContainer.new()
	cards_row.add_theme_constant_override("separation", 24)
	cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cards_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(cards_row)

	for character in GameState.CHARACTERS:
		cards_row.add_child(_make_card(character))

	# Back button
	var back_btn := Button.new()
	back_btn.text = "← Back"
	back_btn.add_theme_font_size_override("font_size", 18)
	back_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn"))
	root_vbox.add_child(back_btn)

func _make_card(character: Dictionary) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(240, 320)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	# Colour swatch representing the character
	var swatch := ColorRect.new()
	swatch.color = character.color
	swatch.custom_minimum_size = Vector2(0, 80)
	vbox.add_child(swatch)

	var name_label := Label.new()
	name_label.text = character.name
	name_label.add_theme_font_size_override("font_size", 24)
	name_label.add_theme_color_override("font_color", character.color)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(name_label)

	var desc_label := Label.new()
	desc_label.text = character.desc
	desc_label.add_theme_font_size_override("font_size", 14)
	desc_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc_label)

	vbox.add_child(HSeparator.new())

	# Starting weapon
	var weapon_label := Label.new()
	weapon_label.text = "Weapon: %s" % character.get("weapon_name", "Pistol")
	weapon_label.add_theme_font_size_override("font_size", 15)
	weapon_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(weapon_label)

	# Stat tags
	for tag in character.tags:
		var tag_label := Label.new()
		tag_label.text = tag
		tag_label.add_theme_font_size_override("font_size", 15)
		tag_label.add_theme_color_override("font_color", Color.WHITE)
		tag_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(tag_label)

	# Spacer to push button to bottom
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	var select_btn := Button.new()
	select_btn.text = "Select"
	select_btn.add_theme_font_size_override("font_size", 18)
	select_btn.pressed.connect(func(): _select(character))
	vbox.add_child(select_btn)

	return panel

func _select(character: Dictionary) -> void:
	GameState.select_character(character)
	get_tree().change_scene_to_file("res://scenes/game/Game.tscn")
