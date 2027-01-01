extends RefCounted
## The title screen's choices: words with no box around them, and a soft light
## behind the selected one. The pause menu has its own list (menu_list.gd).


## One choice. It is a button with no words of its own: its pieces (words, the
## saved place's icon) sit in a row inside it, so it can hold a picture.
class Choice extends Button:
	var glow: TextureRect
	var _config: Resource
	var _row: HBoxContainer
	var _labels: Array[Label] = []
	var _light: Color
	var _words_color: Color

	func _init(config: Resource) -> void:
		_config = config
		_light = config.glow_pale
		_words_color = config.words_pale
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			add_theme_stylebox_override(state, StyleBoxEmpty.new())
		_row = HBoxContainer.new()
		_row.alignment = BoxContainer.ALIGNMENT_CENTER
		_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_row.add_theme_constant_override("separation", config.piece_spacing)
		_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(_row)
		glow = TextureRect.new()
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glow.texture = _soft_light()
		focus_entered.connect(refresh)
		focus_exited.connect(refresh)
		resized.connect(func() -> void: pivot_offset = size / 2.0)
		mouse_entered.connect(func() -> void:
			if not disabled:
				grab_focus())

	func add_words(words: String) -> void:
		var label := Label.new()
		label.text = words
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", _config.item_size)
		shade(label, _config)
		_row.add_child(label)
		_labels.append(label)
		refresh()

	func add_picture(texture: Texture2D) -> void:
		var picture := TextureRect.new()
		picture.texture = texture
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(_config.icon_size, _config.icon_size)
		picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_row.add_child(picture)
		refresh()

	func set_light(light: Color, words_color: Color) -> void:
		_light = light
		_words_color = words_color
		refresh()

	## Dimmed: it can't be selected or pressed.
	func lock() -> void:
		disabled = true
		focus_mode = Control.FOCUS_NONE
		refresh()

	func refresh() -> void:
		var selected := not disabled and has_focus()
		glow.visible = selected
		glow.modulate = _light
		scale = Vector2.ONE * (_config.selected_scale if selected else 1.0)
		_row.modulate.a = 1.0 if selected or disabled else _config.unselected_alpha
		var color: Color = _config.disabled_color if disabled else (_words_color if selected else _config.text_color)
		for label in _labels:
			label.add_theme_color_override("font_color", color)
		var wide: float = _row.get_combined_minimum_size().x + _config.glow_margin * 2.0
		var tall: float = _config.row_height * _config.glow_height
		glow.size = Vector2(wide, tall)
		glow.position = Vector2(_config.list_width - wide, _config.row_height - tall) / 2.0

	## A soft dark shadow, so words can be read over anything.
	static func shade(label: Label, config: Resource) -> void:
		label.add_theme_color_override("font_shadow_color", config.shadow_color)
		label.add_theme_constant_override("shadow_offset_x", config.shadow_offset)
		label.add_theme_constant_override("shadow_offset_y", config.shadow_offset)
		label.add_theme_constant_override("shadow_outline_size", config.shadow_size)

	static func _soft_light() -> Texture2D:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
		gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0)])
		var texture := GradientTexture2D.new()
		texture.gradient = gradient
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(0.5, 0.5)
		texture.fill_to = Vector2(1.0, 0.5)
		return texture


## A hidden column added to `parent`, its middle at `at` (shares of the screen). `items` are [id, words] pairs;
## pressing one calls `choose` with its id, and each button goes into
## `buttons` under it. No question above them when `question` is "".
static func build(parent: Control, config: Resource, at: Vector2, question: String, items: Array, choose: Callable, buttons: Dictionary) -> Control:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", config.row_spacing)
	column.anchor_left = at.x
	column.anchor_right = at.x
	column.anchor_top = at.y
	column.anchor_bottom = at.y
	column.grow_horizontal = Control.GROW_DIRECTION_BOTH
	column.grow_vertical = Control.GROW_DIRECTION_BOTH
	column.custom_minimum_size.x = config.list_width
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if question != "":
		var heading := Label.new()
		heading.text = question
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		heading.custom_minimum_size.x = config.list_width
		heading.add_theme_font_size_override("font_size", config.question_size)
		heading.add_theme_color_override("font_color", config.name_color)
		Choice.shade(heading, config)
		column.add_child(heading)
	for item in items:
		# A container resets its children's scale, so each button grows inside
		# a plain holder that keeps the row's place.
		var holder := Control.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.custom_minimum_size = Vector2(config.list_width, config.row_height)
		var button := Choice.new(config)
		button.size = holder.custom_minimum_size
		button.pivot_offset = button.size / 2.0
		button.pressed.connect(choose.bind(item[0]))
		holder.add_child(button.glow)
		holder.add_child(button)
		button.add_words(item[1])
		column.add_child(holder)
		buttons[item[0]] = button
	parent.add_child(column)
	column.visible = false
	return column
