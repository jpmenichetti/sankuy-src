extends Control
## The first screen: Continue, New game, Settings, Quit. It is the only thing that starts
## a game that saves: it hands the game scene the save file, and what is in it
## when Continue is chosen.

const MenuList := preload("res://scripts/ui/menu_list.gd")
const SettingsScreen := preload("res://scripts/ui/settings_screen.gd")
const SaveStore := preload("res://scripts/save/save_store.gd")
const Screenshot := preload("res://scripts/autoload/screenshot.gd")
const Store := preload("res://scripts/autoload/config_store.gd")
const TextTheme := preload("res://scripts/ui/text_theme.gd")
const GAME := "res://scenes/game.tscn"

## The game scene was built and is now the current scene.
signal started(game: Node)

## The save file. Tests point it at their own.
var save_path := SaveStore.DEFAULT_PATH
## Closes the game. Tests put their own step here.
var quit: Callable = func() -> void: get_tree().quit()

var _cfg: Resource
var _save := {}
## One store for the whole screen: if reading couldn't set a damaged save
## aside, the game it starts must not write over it either.
var _store: SaveStore
var _buttons := {}
var _main_box: Control
var _confirm_box: Control
## The Settings screen while it is open, or null.
var settings: SettingsScreen
var _leaving := false


func _ready() -> void:
	_cfg = ConfigStore.menu
	var args := OS.get_cmdline_user_args()
	var asked := {"save": "", "choose": ""}
	if ConfigStore.debug.dev_tools_enabled:
		if Screenshot.wants_game(args):
			# A picture or a test of the game: straight in, saving nothing.
			_leaving = true
			_start.call_deferred(null, {})
			return
		asked = Screenshot.parse_title(args)
		if asked["save"] != "":
			save_path = asked["save"]
	_store = SaveStore.new(save_path, Store.exported_app_levels_dir())
	_save = _store.read()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	TextTheme.apply_to_layer_control(self, ConfigStore.text)
	var back := ColorRect.new()
	back.color = _cfg.title_background
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	var heading := Label.new()
	heading.text = ProjectSettings.get_setting("application/config/name")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", _cfg.game_name_size)
	heading.add_theme_color_override("font_color", _cfg.highlight_color)
	heading.anchor_right = 1.0
	heading.anchor_top = _cfg.game_name_height
	heading.anchor_bottom = _cfg.game_name_height
	add_child(heading)
	_main_box = MenuList.build(self, _cfg, "", [["continue", "Continue"], ["new", "New game"], ["settings", "Settings"], ["quit", "Quit"]], choose, _buttons)
	_confirm_box = MenuList.build(self, _cfg, "Start over? Your saved game will be lost.", [["keep", "Keep my game"], ["over", "Start over"]], choose, _buttons)
	for box: Control in [_main_box, _confirm_box]:
		box.anchor_top = _cfg.title_list_height
		box.anchor_bottom = _cfg.title_list_height
	if _save.is_empty():
		_buttons["continue"].disabled = true
		_buttons["continue"].focus_mode = Control.FOCUS_NONE
	_show_main("new" if _save.is_empty() else "continue")
	if asked["choose"] != "":
		choose.call_deferred(asked["choose"])
		if asked["choose"] == "new" and not _save.is_empty():
			choose.call_deferred("over")


## The id of the item that has the focus right now, or "".
func focused_item() -> String:
	var focus := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	for id in _buttons:
		if _buttons[id] == focus:
			return id
	return ""


## Whether an item can be chosen.
func can_choose(id: String) -> bool:
	return not _buttons[id].disabled


## What pressing an item does. Also how the buttons and tests act. The old save
## stays on disk until the new game first writes over it.
func choose(id: String) -> void:
	if _leaving:
		return
	match id:
		"continue":
			if not _save.is_empty():
				_leaving = true
				_start(_store, _save)
		"new":
			if _save.is_empty():
				_leaving = true
				_start(_store, {})
			else:
				_main_box.visible = false
				_confirm_box.visible = true
				_buttons["keep"].grab_focus()
		"over":
			_leaving = true
			_start(_store, {})
		"keep":
			_show_main("new")
		"settings":
			_open_settings()
		"quit":
			quit.call()


func _unhandled_input(event: InputEvent) -> void:
	if _leaving:
		return
	var back := event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu_back")
	if back and settings != null:
		_close_settings()
		get_viewport().set_input_as_handled()
	elif back and _confirm_box.visible:
		_show_main("new")
		get_viewport().set_input_as_handled()
	elif MenuList.stand_in(event):
		get_viewport().set_input_as_handled()


func _open_settings() -> void:
	_main_box.visible = false
	settings = SettingsScreen.new()
	settings.back_requested.connect(_close_settings)
	add_child(settings)
	settings.focus_first()


func _close_settings() -> void:
	settings.queue_free()
	settings = null
	_show_main("settings")


func _show_main(focus_id: String) -> void:
	_confirm_box.visible = false
	_main_box.visible = true
	_buttons[focus_id].grab_focus()


## Builds the game and makes it the current scene, so the ending can replace it
## with this screen again.
func _start(store: SaveStore, resume: Dictionary) -> void:
	var game: Node = load(GAME).instantiate()
	game.save_store = store
	game.resume = resume
	var tree := get_tree()
	tree.root.add_child(game)
	tree.current_scene = game
	started.emit(game)
	queue_free()
