class_name RunHistory
extends CanvasLayer

## Scrollable list of past runs recorded by SaveSystem.
## Opened from the main menu; closes on button press or Escape.

const PANEL_WIDTH    := 640.0
const LIST_HEIGHT    := 340.0
const ROWS_FONT_SIZE := 16

func _ready() -> void:
	_build()

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.0, 0.85)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(PANEL_WIDTH, 0)
	center.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 28)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "RUN HISTORY"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	vbox.add_child(HSeparator.new())

	if SaveSystem.run_history.is_empty():
		var empty := Label.new()
		empty.text = "No runs recorded yet — go survive something!"
		empty.add_theme_font_size_override("font_size", 18)
		empty.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(empty)
	else:
		vbox.add_child(_make_best_label())
		vbox.add_child(_make_run_list())

	vbox.add_child(HSeparator.new())

	var close_btn := Button.new()
	close_btn.text = "Close"
	close_btn.add_theme_font_size_override("font_size", 20)
	close_btn.pressed.connect(_close)
	vbox.add_child(close_btn)

func _make_best_label() -> Label:
	var best_wave := 0
	var wins := 0
	for run in SaveSystem.run_history:
		best_wave = maxi(best_wave, int(run.get("wave", 0)))
		if str(run.get("outcome", "")) == "win":
			wins += 1
	var best := Label.new()
	best.text = "Best: Wave %d   |   Runs: %d   |   Wins: %d" % [
		best_wave, SaveSystem.run_history.size(), wins
	]
	best.add_theme_font_size_override("font_size", 17)
	best.add_theme_color_override("font_color", Color(1.0, 0.78, 0.20))
	best.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return best

func _make_run_list() -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, LIST_HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)

	# Newest first
	for i in range(SaveSystem.run_history.size() - 1, -1, -1):
		list.add_child(_make_row(SaveSystem.run_history[i]))
	return scroll

func _make_row(run: Dictionary) -> Label:
	var won := str(run.get("outcome", "")) == "win"
	var row := Label.new()
	row.text = "%s  Wave %d   Lv %d   %d gold   %d kills   —  %s    %s" % [
		"★" if won else "☠",
		int(run.get("wave", 0)),
		int(run.get("level", 1)),
		int(run.get("gold", 0)),
		int(run.get("kills", 0)),
		str(run.get("character", "Unknown")),
		str(run.get("timestamp", "")).replace("T", "  "),
	]
	row.add_theme_font_size_override("font_size", ROWS_FONT_SIZE)
	row.add_theme_color_override(
		"font_color",
		Color(1.0, 0.85, 0.30) if won else Color(0.85, 0.85, 0.85)
	)
	return row

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()

func _close() -> void:
	queue_free()
