extends RefCounted
## A centered list of choices, shared by the pause menu and the title screen,
## with the gamepad stand-ins every menu needs.

## The game's own controls and the menu actions they also stand for. Godot's
## built-in menu controls have no gamepad face buttons on this Mac build (only
## the d-pad and left stick), so interact (cross) accepts, and menu_back
## (circle) goes back. Events the built-in controls already answer are left to them.
const STAND_INS := {
	"move_up": "ui_up",
	"move_down": "ui_down",
	"move_left": "ui_left",
	"move_right": "ui_right",
	"interact": "ui_accept",
}


## A hidden, centered panel added to `parent`. `items` are [id, words] pairs;
## pressing one calls `choose` with its id, and each button goes into
## `buttons` under it. No heading when `title` is "".
static func build(parent: Control, config: Resource, title: String, items: Array, choose: Callable, buttons: Dictionary) -> Control:
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.custom_minimum_size.x = config.list_width
	var style := StyleBoxFlat.new()
	style.bg_color = config.panel_color
	style.border_color = config.border_color
	style.set_border_width_all(config.panel_border_width)
	style.set_corner_radius_all(config.panel_corner_radius)
	style.set_content_margin_all(config.panel_padding)
	panel.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", config.row_spacing)
	panel.add_child(column)
	if title != "":
		var heading := Label.new()
		heading.text = title
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		heading.add_theme_font_size_override("font_size", config.title_size)
		heading.add_theme_color_override("font_color", config.highlight_color)
		column.add_child(heading)
	for item in items:
		var button := Button.new()
		button.text = item[1]
		button.flat = true
		button.add_theme_font_size_override("font_size", config.item_size)
		button.add_theme_color_override("font_color", config.text_color)
		button.add_theme_color_override("font_focus_color", config.highlight_color)
		button.add_theme_color_override("font_hover_color", config.highlight_color)
		button.add_theme_color_override("font_disabled_color", config.disabled_color)
		button.pressed.connect(choose.bind(item[0]))
		button.mouse_entered.connect(func() -> void:
			if not button.disabled:
				button.grab_focus())
		column.add_child(button)
		buttons[item[0]] = button
	parent.add_child(panel)
	panel.visible = false
	return panel


## Turns a game control into the menu action it stands for, fed into the normal
## focus handling as if it was pressed and let go. True when it did.
static func stand_in(event: InputEvent) -> bool:
	for game_action in STAND_INS:
		var menu_action: String = STAND_INS[game_action]
		if event.is_action_pressed(game_action) and not event.is_action(menu_action):
			_send(menu_action, true)
			_send(menu_action, false)
			return true
	return false


static func _send(action: String, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)
