extends Camera3D
## Fixed isometric camera that follows a target gently and leans a little
## toward where the target looks. It never rotates. Moves in physics time, so
## it matches the target when physics interpolation is on.

const CameraConfig := preload("res://scripts/config/camera_config.gd")

@export var config: CameraConfig
## What to follow. If it has a look_direction() method, the camera leans
## toward that direction.
var target: Node3D

var _focus := Vector3.ZERO
var _snapped := false


func _ready() -> void:
	if config == null:
		config = ConfigStore.camera
	projection = Camera3D.PROJECTION_ORTHOGONAL
	config.changed.connect(_apply_config)
	_apply_config()


## Jumps straight to the target on the next frame instead of easing there.
func snap() -> void:
	_snapped = false


## The ground point the camera is aimed at right now.
func focus_point() -> Vector3:
	return _focus


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var wanted := target.global_position
	if target.has_method("look_direction"):
		wanted += target.look_direction() * config.lead_tiles
	if not _snapped:
		_snapped = true
		_focus = wanted
	else:
		_focus = _focus.lerp(wanted, 1.0 - exp(-config.follow_speed * delta))
	global_position = _focus + global_basis.z * config.distance_tiles


func _apply_config() -> void:
	size = config.orthographic_size
	rotation_degrees = Vector3(config.pitch_degrees, config.yaw_degrees, 0.0)
