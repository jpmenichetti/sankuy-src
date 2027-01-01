extends Control
## The first screen: Continue, New game, Settings, Quit. It is the only thing that starts
## a game that saves: it hands the game scene the save file, and what is in it
## when Continue is chosen.

const MenuList := preload("res://scripts/ui/menu_list.gd")
const TitleList := preload("res://scripts/ui/title_list.gd")
const SavePlace := preload("res://scripts/ui/save_place.gd")
const DriftingAsh := preload("res://scripts/ui/drifting_ash.gd")
const LandingLayout := preload("res://scripts/ui/landing_layout.gd")
const LandingPicture := preload("res://scripts/ui/landing_picture.gd")
const LandingSight := preload("res://scripts/ui/landing_sight.gd")
const Music := preload("res://scripts/audio/music.gd")
const TitleEye := preload("res://scripts/ui/title_eye.gd")
const ClosingEye := preload("res://scripts/ui/closing_eye.gd")
const FirstScale := preload("res://scripts/story/first_scale.gd")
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
## "Sankuy" and the line under it.
var _heading: VBoxContainer
## The black the screen fades in from, or null once it has gone.
var _fade: ColorRect
var _faded := 0.0
var _layout: RefCounted
var _picture: LandingPicture
var _sight: LandingSight
var _music: Music
## The eye in the name, or null when config turns it off.
var _eye: TitleEye
## The black taking the screen away, or null.
var _closing: ClosingEye
## What to do once it is black.
var _then := Callable()


func _ready() -> void:
	_cfg = ConfigStore.title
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
	back.color = _cfg.background
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	var armed: bool = "has_sword" in _save.get("flags", [])
	_build_valley(armed)
	_heading = _build_heading()
	_main_box = TitleList.build(self, _cfg, _layout.options, "", [["continue", "Continue"], ["new", "New game"], ["settings", "Settings"], ["quit", "Quit"]], choose, _buttons)
	_confirm_box = TitleList.build(self, _cfg, _layout.options, "Start over? Your saved game will be lost.", [["keep", "Keep my game"], ["over", "Start over"]], choose, _buttons)
	for id in _buttons:
		_buttons[id].set_light(_cfg.glow_gold if armed else _cfg.glow_pale, _cfg.words_gold if armed else _cfg.words_pale)
	if _save.is_empty():
		_buttons["continue"].lock()
	else:
		_show_place(_buttons["continue"])
	_show_main("new" if _save.is_empty() else "continue")
	_start_music(armed)
	_start_fade()
	if asked["choose"] != "":
		choose.call_deferred(asked["choose"])
		if asked["choose"] == "new" and not _save.is_empty():
			choose.call_deferred("over")


func _process(delta: float) -> void:
	if _sight == null:
		return
	_picture.step(delta)
	_aim(delta)
	if _closing != null:
		_music.level = 1.0 - _closing.amount()
		if _closing.step(delta):
			_act()
			return
	if _fade == null:
		return
	_faded += delta
	if _faded >= _cfg.fade_seconds:
		_end_fade()
	else:
		_fade.color.a = 1.0 - _faded / _cfg.fade_seconds


## A button pressed during the fade only ends it, and one pressed while the
## screen closes skips to the end. This has to happen here, before the focused
## choice hears the press.
func _input(event: InputEvent) -> void:
	if _sight != null and event.is_pressed():
		_sight.awake = true
	var button := event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton
	if _closing != null:
		# The stick must not move the selection either, and a wheel turn is
		# not a press.
		get_viewport().set_input_as_handled()
		var wheel: bool = event is InputEventMouseButton and event.button_index >= MOUSE_BUTTON_WHEEL_UP and event.button_index <= MOUSE_BUTTON_WHEEL_RIGHT
		if button and not wheel and event.is_pressed() and not event.is_echo():
			# What was chosen happens on the next frame, so the game it starts
			# doesn't take this press for its own (a sword swing).
			_closing.finish()
		return
	if _fade == null or not button:
		return
	if event.is_pressed():
		get_viewport().set_input_as_handled()
		if not event.is_echo():
			_end_fade()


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
				_leave(_cfg.continue_seconds, false, _start.bind(_store, _save))
		"new":
			if _save.is_empty():
				_leave(_cfg.close_seconds, true, _start.bind(_store, {}))
			else:
				_main_box.visible = false
				_confirm_box.visible = true
				_buttons["keep"].grab_focus()
		"over":
			_leave(_cfg.close_seconds, true, _start.bind(_store, {}))
		"keep":
			_show_main("new")
		"settings":
			_open_settings()
		"quit":
			_leave(_cfg.close_seconds, true, quit)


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


## Closes the screen over `seconds` and then does `then`. Nothing else can be
## chosen meanwhile.
func _leave(seconds: float, wedge: bool, then: Callable) -> void:
	_leaving = true
	_then = then
	if seconds <= 0.0:
		_act()
		return
	_closing = ClosingEye.new()
	_closing.seconds = seconds
	_closing.wedge = wedge
	_closing.apex = _picture.head()
	_closing.angle = _sight.angle
	add_child(_closing)


## Does what was chosen, once. The black stays.
func _act() -> void:
	var then := _then
	_then = Callable()
	if then.is_valid():
		then.call()


## The painting, its ash, the cone over both and Ulun over the cone.
func _build_valley(armed: bool) -> void:
	_layout = LandingLayout.load_from()
	for line: String in _layout.problems:
		MessageOverlay.add_persistent(line)
	_picture = LandingPicture.new()
	_picture.config = _cfg
	_picture.layout = _layout
	_picture.flags = _save.get("flags", [])
	_picture.breathing = FirstScale.TAKEN in _picture.flags
	add_child(_picture)
	var ash := DriftingAsh.new()
	ash.config = _cfg
	ash.name = "Ash"
	_picture.add_child(ash)
	# In front of the fields, behind the rise.
	_picture.move_child(ash, _picture.layers["foreground"].get_index())
	_sight = LandingSight.new()
	_sight.config = _cfg
	add_child(_sight)
	_sight.set_armed(armed)
	add_child(_picture.ulun)


## Turns the cone to the selected option. It holds still behind Settings and
## while "Start over?" is asked.
func _aim(delta: float) -> void:
	var id := focused_item()
	var following: bool = settings == null and _main_box.visible and not _leaving
	if following and _layout.targets.has(id) and _buttons.has(id):
		var spot: Vector2 = _buttons[id].get_global_rect().get_center()
		spot += _layout.targets[id] * size
		_sight.apex = _picture.head()
		_sight.follow(id, spot - global_position)
		if _eye != null:
			_eye.look_toward(_buttons[id].get_global_rect().get_center())
	_sight.step(delta, _picture.head(), following)


## The screen's own music: the pipe once the sword is taken up, the drum once
## the first scale is home.
func _start_music(armed: bool) -> void:
	_music = Music.new()
	_music.name = "Music"
	_music.second = armed
	if FirstScale.TAKEN in _save.get("flags", []):
		_music.more = ["landing_hills"] as Array[String]
	_music.piece = "landing"
	add_child(_music)


## The app's name on two lines: the name itself, large, and what follows its colon.
func _build_heading() -> VBoxContainer:
	var heading := VBoxContainer.new()
	heading.add_theme_constant_override("separation", 0)
	heading.anchor_right = 1.0
	heading.anchor_top = _cfg.title_top
	heading.anchor_bottom = _cfg.title_top
	heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lines: PackedStringArray = String(ProjectSettings.get_setting("application/config/name")).split(": ")
	for i in lines.size():
		var line := Label.new()
		line.text = lines[i]
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.add_theme_font_size_override("font_size", _cfg.name_size if i == 0 else _cfg.subtitle_size)
		line.add_theme_color_override("font_color", _cfg.name_color if i == 0 else _cfg.subtitle_color)
		TitleList.Choice.shade(line, _cfg)
		heading.add_child(line)
		if i == 0 and _cfg.eye_enabled and "u" in line.text:
			_eye = TitleEye.new()
			_eye.config = _cfg
			line.add_child(_eye)
	add_child(heading)
	return heading


## "Continue · 🏡 Sankan": where the save is.
func _show_place(button: TitleList.Choice) -> void:
	var place := SavePlace.find(_save["map"], Dialog.terms, Store.exported_app_levels_dir())
	if place["name"] == "":
		return
	button.add_words("·")
	if place["picture"] != "":
		button.add_picture(load(place["picture"]))
	elif place["emoji"] != "":
		button.add_words(place["emoji"])
	button.add_words(place["name"])


func _start_fade() -> void:
	if _cfg.fade_seconds <= 0.0:
		return
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_fade)


func _end_fade() -> void:
	_fade.queue_free()
	_fade = null


func _open_settings() -> void:
	_main_box.visible = false
	_heading.visible = false
	settings = SettingsScreen.new()
	settings.back_requested.connect(_close_settings)
	add_child(settings)
	settings.focus_first()


func _close_settings() -> void:
	settings.queue_free()
	settings = null
	_heading.visible = true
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
