extends Control
## The first two lessons, one at a time near the bottom of the screen: looking,
## then moving. Each leaves once it has been done, and the story remembers it.

const LookInput := preload("res://scripts/player/look_input.gd")

const LOOK_FLAG := "hint:look"
const MOVE_FLAG := "hint:move"
const TEXTS := {
	LOOK_FLAG: ["Move the mouse to look around", "Right stick: look around"],
	MOVE_FLAG: ["W A S D to walk", "Left stick: walk"],
}

var config: Resource
var story: RefCounted
var ulun: Node3D
## Set once the opening is over; before that nothing shows.
var active := false
## True while a scene, the menu or a map change has the screen.
var busy := Callable()

var _label := Label.new()
var _turned := 0.0
var _walked := 0.0
var _last_look: Variant = null
var _last_spot: Variant = null


func _ready() -> void:
	if config == null:
		config = ConfigStore.level
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_label.add_theme_constant_override("outline_size", 8)
	_label.modulate.a = 0.0
	add_child(_label)


## The flag of the lesson to teach now, or "" when there is none.
func current() -> String:
	if not active:
		return ""
	for flag in [LOOK_FLAG, MOVE_FLAG]:
		if not story.has(flag):
			return flag
	return ""


func _process(delta: float) -> void:
	advance(delta)


## Counts what Ulun has done toward the lesson showing, and fades its text.
func advance(delta: float) -> void:
	var flag := current()
	var held: bool = busy.is_valid() and busy.call()
	if flag == "" or held:
		_last_look = null
		_last_spot = null
	else:
		var look: Vector3 = ulun.look_direction()
		var aim := Vector2(look.x, look.z)
		var spot := Vector2(ulun.global_position.x, ulun.global_position.z)
		if flag == LOOK_FLAG and _last_look != null:
			_turned += absf((_last_look as Vector2).angle_to(aim))
		if flag == MOVE_FLAG and _last_spot != null:
			_walked += spot.distance_to(_last_spot)
		_last_look = aim
		_last_spot = spot
		if _turned >= deg_to_rad(config.hint_look_degrees) and flag == LOOK_FLAG:
			story.set_flag(LOOK_FLAG)
		if _walked >= config.hint_move_tiles and flag == MOVE_FLAG:
			story.set_flag(MOVE_FLAG)
	var showing := current() != "" and not held
	if showing:
		var gamepad: bool = ulun.look.device == LookInput.Device.GAMEPAD
		_label.text = TEXTS[current()][1 if gamepad else 0]
		_label.add_theme_font_size_override("font_size", config.hint_text_size)
		_label.position = Vector2(0.0, size.y - config.hint_text_size * 4.0)
		_label.size = Vector2(size.x, config.hint_text_size * 1.6)
	var step: float = 1.0 if config.hint_fade_seconds <= 0.0 else delta / config.hint_fade_seconds
	_label.modulate.a = move_toward(_label.modulate.a, 1.0 if showing else 0.0, step)


## The text on screen, or "" when none shows.
func shown_text() -> String:
	return _label.text if _label.modulate.a > 0.0 else ""
