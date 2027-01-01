extends Control
## The Settings screen of the pause menu and the title screen: the Music and
## Sounds volumes, a page that shows the controls, and Back.

const SettingsStore := preload("res://scripts/save/settings_store.gd")
const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
const ROWS := [["music", "Music"], ["sounds", "Sounds"]]
## What the controls page shows: [action, gamepad, keyboard and mouse]. The
## bindings are those of project.godot; PlayStation names come first, with the
## Xbox ones in brackets.
const CONTROLS := [
	["", "Gamepad", "Keyboard + mouse"],
	["Move", "Left stick", "W A S D"],
	["Look around", "Right stick", "Mouse"],
	["Swing the sword", "R2 or Square (RT or X)", "Left click"],
	["Talk, open, rest", "Cross (A)", "E"],
	["Menu", "Options (Start)", "Esc"],
	["Go back", "Circle (B)", "Esc"],
	["Next line", "Cross (A)", "E or click"],
	["Skip a scene", "Options (Start)", "Esc"],
]

## Back was chosen.
signal back_requested

## The slider of each volume, by "music" and "sounds".
var sliders := {}
var back: Button
## Opens the controls page, and the page's own way back.
var controls_button: Button
var controls_back: Button

var _volumes: Control
var _controls: Control
var _tick: AudioStreamPlayer


func _ready() -> void:
	var config: Resource = ConfigStore.menu
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column := _panel("Settings", config)
	_volumes = column.get_parent()
	for row in ROWS:
		column.add_child(_row(row[0], row[1], config))
	controls_button = _button("Controls", config)
	controls_button.pressed.connect(_show_controls.bind(true))
	column.add_child(controls_button)
	back = _button("Back", config)
	back.pressed.connect(func() -> void: back_requested.emit())
	column.add_child(back)
	_build_controls(config)
	# Up and down walk the four, round and round.
	var order: Array[Control] = [sliders["music"], sliders["sounds"], controls_button, back]
	for i in order.size():
		var above := order[i].get_path_to(order[i - 1])
		var below := order[i].get_path_to(order[(i + 1) % order.size()])
		order[i].focus_neighbor_top = above
		order[i].focus_previous = above
		order[i].focus_neighbor_bottom = below
		order[i].focus_next = below
	# A click of the Sounds volume, to hear how loud it is.
	_tick = AudioStreamPlayer.new()
	_tick.bus = &"Sounds"
	_tick.stream = Sounds.stream("text_tick")
	_tick.volume_db = ConfigStore.sound.master_volume_db + ConfigStore.dialog.tick_volume_db
	_tick.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_tick)


func focus_first() -> void:
	sliders["music"].grab_focus()


## One step back inside the screen: closes the controls page and returns true,
## or returns false when the menu should close Settings.
func step_back() -> bool:
	if not _controls.visible:
		return false
	_show_controls(false)
	return true


func _show_controls(on: bool) -> void:
	_volumes.visible = not on
	_controls.visible = on
	(controls_back if on else controls_button).grab_focus()


func _build_controls(config: Resource) -> void:
	var column := _panel("Controls", config)
	_controls = column.get_parent()
	_controls.visible = false
	var table := GridContainer.new()
	table.columns = 3
	table.add_theme_constant_override("h_separation", config.panel_padding * 2)
	table.add_theme_constant_override("v_separation", config.row_spacing)
	column.add_child(table)
	for i in CONTROLS.size():
		for j in 3:
			var color: Color = config.highlight_color if i == 0 or j == 0 else config.text_color
			table.add_child(_label(CONTROLS[i][j], config.text_size, color))
	controls_back = _button("Back", config)
	controls_back.pressed.connect(_show_controls.bind(false))
	column.add_child(controls_back)
	# The only thing to choose here, so up and down stay on it.
	var itself := controls_back.get_path_to(controls_back)
	controls_back.focus_neighbor_top = itself
	controls_back.focus_neighbor_bottom = itself
	controls_back.focus_previous = itself
	controls_back.focus_next = itself


## A centered panel with a heading; returns the column inside it.
func _panel(title: String, config: Resource) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.custom_minimum_size.x = config.settings_width
	var style := StyleBoxFlat.new()
	style.bg_color = config.panel_color
	style.border_color = config.border_color
	style.set_border_width_all(config.panel_border_width)
	style.set_corner_radius_all(config.panel_corner_radius)
	style.set_content_margin_all(config.panel_padding)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", config.row_spacing)
	panel.add_child(column)
	var heading := _label(title, config.title_size, config.highlight_color)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	return column


static func _button(words: String, config: Resource) -> Button:
	var button := Button.new()
	button.text = words
	button.flat = true
	button.add_theme_font_size_override("font_size", config.item_size)
	button.add_theme_color_override("font_color", config.text_color)
	button.add_theme_color_override("font_focus_color", config.highlight_color)
	button.add_theme_color_override("font_hover_color", config.highlight_color)
	button.mouse_entered.connect(button.grab_focus)
	return button


func _row(kind: String, words: String, config: Resource) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", config.panel_padding)
	var label := _label(words, config.item_size, config.text_color)
	label.custom_minimum_size.x = config.settings_label_width
	row.add_child(label)
	var slider := HSlider.new()
	slider.max_value = SettingsStore.MOST
	slider.step = 1
	slider.value = AudioSettings.level(kind)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(slider)
	var number := _label(str(int(slider.value)), config.item_size, config.text_color)
	number.custom_minimum_size.x = config.item_size * 1.5
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(number)
	var light := func(on: bool) -> void:
		var color: Color = config.highlight_color if on else config.text_color
		label.add_theme_color_override("font_color", color)
		number.add_theme_color_override("font_color", color)
	slider.focus_entered.connect(light.bind(true))
	slider.focus_exited.connect(light.bind(false))
	slider.mouse_entered.connect(slider.grab_focus)
	slider.value_changed.connect(func(value: float) -> void:
		AudioSettings.set_level(kind, int(value))
		number.text = str(int(value))
		if kind == "sounds":
			_tick.play())
	sliders[kind] = slider
	return row


static func _label(words: String, size_of: int, color: Color) -> Label:
	var label := Label.new()
	label.text = words
	label.add_theme_font_size_override("font_size", size_of)
	label.add_theme_color_override("font_color", color)
	return label
