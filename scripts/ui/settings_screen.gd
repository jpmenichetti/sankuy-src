extends Control
## The Settings screen of the pause menu and the title screen: the Music and
## Sounds volumes and Back.

const SettingsStore := preload("res://scripts/save/settings_store.gd")
const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
const ROWS := [["music", "Music"], ["sounds", "Sounds"]]

## Back was chosen.
signal back_requested

## The slider of each volume, by "music" and "sounds".
var sliders := {}
var back: Button

var _tick: AudioStreamPlayer


func _ready() -> void:
	var config: Resource = ConfigStore.menu
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	var heading := _label("Settings", config.title_size, config.highlight_color)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	for row in ROWS:
		column.add_child(_row(row[0], row[1], config))
	back = Button.new()
	back.text = "Back"
	back.flat = true
	back.add_theme_font_size_override("font_size", config.item_size)
	back.add_theme_color_override("font_color", config.text_color)
	back.add_theme_color_override("font_focus_color", config.highlight_color)
	back.add_theme_color_override("font_hover_color", config.highlight_color)
	back.pressed.connect(func() -> void: back_requested.emit())
	back.mouse_entered.connect(back.grab_focus)
	column.add_child(back)
	# Up and down walk the three, round and round.
	var order: Array[Control] = [sliders["music"], sliders["sounds"], back]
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
