extends Camera3D
## Fixed isometric camera that follows a target gently and leans a little
## toward where the target looks. It never rotates. Moves in physics time, so
## it matches the target when physics interpolation is on.

const CameraConfig := preload("res://scripts/config/camera_config.gd")

@export var config: CameraConfig
## What to follow. If it has a look_direction() method, the camera leans
## toward that direction.
## How much closer than usual it is on this map: 2 shows half as much.
var closer := 1.0:
	set(value):
		closer = value
		if is_node_ready():
			_apply_config()
var target: Node3D

## Emitted when a shake ends.
signal shake_finished
## Emitted when a look-at cue ends and the camera heads back to its target.
signal look_finished

var _focus := Vector3.ZERO
var _snapped := false
var _shake_left := 0.0
var _offset := Vector3.ZERO
var _shake_total := 0.0
var _shake_tiles := 0.0
var _look_left := 0.0
var _look_point := Vector3.ZERO
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	if config == null:
		config = ConfigStore.camera
	projection = Camera3D.PROJECTION_ORTHOGONAL
	config.changed.connect(_apply_config)
	_apply_config()


## Jumps straight to the target on the next frame instead of easing there.
func snap() -> void:
	_snapped = false


## Shakes the picture, by default as a tremor does (config.camera). The focus
## point is not moved, so sight and the cone stay steady.
func shake(seconds: float = -1.0, tiles: float = -1.0) -> void:
	_shake_total = config.shake_seconds if seconds < 0.0 else seconds
	_shake_tiles = config.shake_tiles if tiles < 0.0 else tiles
	_shake_left = _shake_total
	if _shake_total <= 0.0:
		shake_finished.emit()


## Moves the picture to `point` (ground), holds there for `seconds` (the
## camera config's look_hold_seconds when negative), then eases back to the
## target and emits `look_finished`.
func look_at_point(point: Vector3, seconds: float = -1.0) -> void:
	_look_point = point
	_look_left = config.look_hold_seconds if seconds < 0.0 else seconds
	if _look_left <= 0.0:
		_look_left = 0.0
		look_finished.emit()


func is_looking() -> bool:
	return _look_left > 0.0


func is_shaking() -> bool:
	return _shake_left > 0.0


## How far the picture is moved from its follow position right now.
func shake_offset() -> Vector3:
	return _offset


## The ground point the camera is aimed at right now.
func focus_point() -> Vector3:
	return _focus


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var wanted := target.global_position
	if target.has_method("look_direction"):
		wanted += target.look_direction() * config.lead_tiles
	if _look_left > 0.0:
		wanted = _look_point
		_look_left -= delta
		if _look_left <= 0.0:
			_look_left = 0.0
			look_finished.emit()
	if not _snapped:
		_snapped = true
		_focus = wanted
	else:
		_focus = _focus.lerp(wanted, 1.0 - exp(-config.follow_speed * delta))
	_offset = Vector3.ZERO
	if _shake_left > 0.0:
		_shake_left -= delta
		var strength := _shake_tiles * clampf(_shake_left / _shake_total, 0.0, 1.0)
		_offset = (global_basis.x * _rng.randf_range(-1.0, 1.0) + global_basis.y * _rng.randf_range(-1.0, 1.0)) * strength
		if _shake_left <= 0.0:
			_shake_left = 0.0
			_offset = Vector3.ZERO
			shake_finished.emit()
	global_position = _focus + global_basis.z * config.distance_tiles + _offset


func _apply_config() -> void:
	size = config.orthographic_size / closer
	rotation_degrees = Vector3(config.pitch_degrees, config.yaw_degrees, 0.0)
