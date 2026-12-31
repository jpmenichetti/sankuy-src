extends RefCounted
## Decides where Ulun looks. Pure logic with no node dependencies.
##
## Two devices can aim: the mouse (the cursor's spot on the ground) and the
## right stick. Whichever had real input last is in control. The look
## direction is a unit vector on the ground (x, z) that turns smoothly toward
## the target and keeps its last value when there is nothing to aim at.

enum Device { MOUSE, GAMEPAD }

var config: Resource
var device: Device = Device.MOUSE
## Where Ulun looks now, as a unit vector on the ground (x, z).
var direction := Vector2.RIGHT

## While set (a ground direction), Ulun looks this way whatever the devices say.
var hold: Variant = null

var _target_angle := 0.0
var _angle := 0.0
var _previous_push := 0.0
var _mouse_moved := 0.0


func _init(player_config: Resource) -> void:
	config = player_config


## Looks along `world` at once, without turning there.
func snap(world: Vector2) -> void:
	_aim(world)
	_angle = _target_angle
	direction = Vector2.from_angle(_angle)


## Call for every mouse motion event with the length of its movement in pixels.
func on_mouse_motion(pixels: float) -> void:
	_mouse_moved += pixels


func on_mouse_click() -> void:
	device = Device.MOUSE


## The keyboard counts as the mouse's side.
func on_keyboard() -> void:
	device = Device.MOUSE


## Turns a screen-space vector (x right, y down) into a ground direction for a
## camera turned by `camera_yaw` radians around the vertical axis.
static func screen_to_world(screen: Vector2, camera_yaw: float) -> Vector2:
	var right := Vector2(cos(camera_yaw), -sin(camera_yaw))
	var back := Vector2(sin(camera_yaw), cos(camera_yaw))
	return right * screen.x + back * screen.y


## Advances one frame. `stick` is the right stick (x right, y down), `cursor`
## is the cursor's spot on the ground (x, z) or null when unknown. Returns the
## look direction.
func update(stick: Vector2, camera_yaw: float, cursor: Variant, player: Vector2, delta: float) -> Vector2:
	var push := stick.length()
	if _mouse_moved > config.mouse_takeover_pixels:
		device = Device.MOUSE
	_mouse_moved = 0.0
	if push > config.look_deadzone:
		device = Device.GAMEPAD
	var falling_fast: bool = _previous_push - push > config.springback_drop
	_previous_push = push

	if hold != null:
		_aim(hold)
	elif device == Device.GAMEPAD:
		if push > config.look_deadzone and not falling_fast:
			_aim(screen_to_world(stick, camera_yaw))
	elif cursor != null:
		var offset: Vector2 = cursor - player
		if offset.length() >= config.mouse_min_radius_tiles and offset.length() > 0.0001:
			_aim(offset)

	_angle = lerp_angle(_angle, _target_angle, 1.0 - exp(-config.turn_speed * delta))
	direction = Vector2.from_angle(_angle)
	return direction


func _aim(world: Vector2) -> void:
	_target_angle = world.angle()
