extends Control
## The pause menu: Resume, Map, Library, Settings, Quit. Opening freezes the game
## (get_tree().paused); this node keeps running because its process mode is
## "always". It is the only thing that reads input while it is open.
##
## It keeps no story state of its own: the map and library screens work out
## what to show from the story flags each time they open.

## The player confirmed Quit.
signal quit_requested
## Emitted when the menu opens.
signal opened

const MenuList := preload("res://scripts/ui/menu_list.gd")
const SettingsScreen := preload("res://scripts/ui/settings_screen.gd")

enum State { MAIN, SCREEN, CONFIRM }

const ITEMS := [["resume", "Resume"], ["map", "Map"], ["library", "Library"], ["settings", "Settings"], ["quit", "Quit"]]

## The story flags the screens read. Set by the game.
var story: RefCounted
## Builds the screen for "map" or "library": called with that id, returns a
## Control with a `back_requested` signal. Set by the game; tests may swap it.
var screen_factory: Callable = Callable()

var _state := State.MAIN
var _screen_name := ""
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


## "main", "map", "library", "settings" or "confirm".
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
	_enter_main("resume")
	visible = true
	get_tree().paused = true
	opened.emit()


func close() -> void:
	if not visible:
		return
	_drop_screen()
	visible = false
	get_tree().paused = false


## What pressing a list item does. Also how the buttons and tests act.
func choose(id: String) -> void:
	match id:
		"resume":
			close()
		"map", "library", "settings":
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
			if _screen.has_method("step_back") and _screen.step_back():
				return
			_drop_screen()
			_enter_main(_screen_name)
		State.CONFIRM:
			_enter_main("quit")


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu_back"):
		go_back()
		get_viewport().set_input_as_handled()
		return
	if MenuList.stand_in(event):
		get_viewport().set_input_as_handled()


func _enter_main(focus_id: String) -> void:
	_state = State.MAIN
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
	if id == "settings":
		_screen = SettingsScreen.new()
	elif screen_factory.is_valid():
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
	return MenuList.build(self, _cfg, title, items, choose, _buttons)
