extends Control
## The pause menu: Resume, Map, Library, Quit. Opening freezes the game
## (get_tree().paused); this node keeps running because its process mode is
## "always". It is the only thing that reads input while it is open.
##
## It keeps no story state of its own: the map and library screens work out
## what to show from the story flags each time they open.

## The player confirmed Quit.
signal quit_requested
## The menu closed and the game runs again.
signal closed

enum State { MAIN, SCREEN, CONFIRM }

const ITEMS := [["resume", "Resume"], ["map", "Map"], ["library", "Library"], ["quit", "Quit"]]

## The story flags the screens read. Set by the game.
var story: RefCounted
## Builds the screen for "map" or "library": a Control with a `back_requested`
## signal, called with the menu's config. Set by the game; tests may swap it.
var screen_factory: Callable = Callable()

var _state := State.MAIN
var _screen_name := ""
var _opener := "resume"
var _buttons := {}
var _screen: Control
var _main_box: Control
var _confirm_box: Control
var _screen_host: Control
var _cfg: Resource


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_cfg = ConfigStore.menu
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = _cfg.dim_color
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	_main_box = _build_list("Paused", ITEMS)
	_confirm_box = _build_list("Quit the game?", [["no", "No, keep playing"], ["yes", "Yes, quit"]])
	_screen_host = Control.new()
	_screen_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_screen_host)


func is_open() -> bool:
	return visible


## "main", "map", "library" or "confirm".
func state_name() -> String:
	match _state:
		State.SCREEN:
			return _screen_name
		State.CONFIRM:
			return "confirm"
	return "main"


## The id of the list item that has the focus right now, or "".
func focused_item() -> String:
	var focus := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	for id in _buttons:
		if _buttons[id] == focus:
			return id
	return ""


func open() -> void:
	_opener = "resume"
	_enter_main("resume")
	visible = true
	get_tree().paused = true


func close() -> void:
	if not visible:
		return
	_drop_screen()
	visible = false
	get_tree().paused = false
	closed.emit()


## What pressing a list item does. Also how the buttons and tests act.
func choose(id: String) -> void:
	match id:
		"resume":
			close()
		"map", "library":
			_open_screen(id)
		"quit":
			_state = State.CONFIRM
			_main_box.visible = false
			_confirm_box.visible = true
			_buttons["no"].grab_focus()
		"no":
			_enter_main("quit")
		"yes":
			quit_requested.emit()


## One step back: a screen or the Quit question returns to the list (with
## the item that opened it highlighted); the list itself resumes the game.
func go_back() -> void:
	match _state:
		State.MAIN:
			close()
		State.SCREEN:
			_drop_screen()
			_enter_main(_screen_name)
		State.CONFIRM:
			_enter_main("quit")


## The game's own controls (and the menu_* gamepad buttons: d-pad and circle)
## and the menu actions they also stand for, so the gamepad steers the menu
## even where Godot's built-in menu controls aren't bound to it.
const STAND_INS := {
	"move_up": "ui_up",
	"move_down": "ui_down",
	"move_left": "ui_left",
	"move_right": "ui_right",
	"interact": "ui_accept",
	"menu_up": "ui_up",
	"menu_down": "ui_down",
	"menu_left": "ui_left",
	"menu_right": "ui_right",
}


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu_back"):
		go_back()
		get_viewport().set_input_as_handled()
		return
	for game_action in STAND_INS:
		var menu_action: String = STAND_INS[game_action]
		if event.is_action_pressed(game_action) and not event.is_action(menu_action):
			_send(menu_action, true)
			_send(menu_action, false)
			get_viewport().set_input_as_handled()
			return


## Feeds a menu action into the normal focus handling, as if it was pressed
## and let go.
func _send(action: String, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _enter_main(focus_id: String) -> void:
	_state = State.MAIN
	_opener = focus_id
	_main_box.visible = true
	_confirm_box.visible = false
	_screen_host.visible = false
	_buttons[focus_id].grab_focus()


func _open_screen(id: String) -> void:
	_drop_screen()
	_screen_name = id
	_state = State.SCREEN
	_main_box.visible = false
	_screen_host.visible = true
	if screen_factory.is_valid():
		_screen = screen_factory.call(id)
	if _screen == null:
		_screen = _placeholder(id)
	_screen_host.add_child(_screen)
	if _screen.has_signal("back_requested"):
		_screen.back_requested.connect(go_back)
	if _screen.has_method("focus_first"):
		_screen.focus_first()


func _drop_screen() -> void:
	if _screen != null:
		_screen.queue_free()
		_screen = null


func _placeholder(id: String) -> Control:
	var label := Label.new()
	label.text = id.capitalize()
	label.set_anchors_preset(Control.PRESET_CENTER)
	return label


func _build_list(title: String, items: Array) -> Control:
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.custom_minimum_size.x = _cfg.list_width
	var style := StyleBoxFlat.new()
	style.bg_color = _cfg.panel_color
	style.border_color = _cfg.border_color
	style.set_border_width_all(3)
	style.set_corner_radius_all(18)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = title
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", _cfg.title_size)
	heading.add_theme_color_override("font_color", _cfg.highlight_color)
	column.add_child(heading)
	for item in items:
		var button := Button.new()
		button.text = item[1]
		button.flat = true
		button.add_theme_font_size_override("font_size", _cfg.item_size)
		button.add_theme_color_override("font_color", _cfg.text_color)
		button.add_theme_color_override("font_focus_color", _cfg.highlight_color)
		button.add_theme_color_override("font_hover_color", _cfg.highlight_color)
		button.pressed.connect(choose.bind(item[0]))
		button.mouse_entered.connect(button.grab_focus)
		column.add_child(button)
		_buttons[item[0]] = button
	add_child(panel)
	panel.visible = false
	return panel
