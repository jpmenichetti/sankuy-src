extends Node3D
## 🗡️ Nilpauyki leaning by the door. While it stands there the cone comes out of
## its eye instead of from Ulun: the vision system follows it like it follows
## him. `turn` swings its eye from one direction to another.

const HeldSword := preload("res://scripts/player/held_sword.gd")

## Where its eye looks, on the ground.
var direction := Vector2.UP

var _sword: Node3D
var _from := Vector2.UP
var _to := Vector2.UP
## 1 shows the front of the blade, -1 its back.
var _side := 1.0


func _ready() -> void:
	name = "LeaningSword"
	_sword = HeldSword.new()
	add_child(_sword)


func look_direction() -> Vector3:
	return Vector3(direction.x, 0.0, direction.y)


func show_glow(strength: float) -> void:
	_sword.eye_glow_goal = strength


func aim(from: Vector2, to: Vector2) -> void:
	_from = from.normalized()
	_to = to.normalized()
	direction = _from


## `share` of the way from the first direction of `aim` to the second.
func turn(share: float, show_back := false) -> void:
	direction = Vector2.from_angle(lerp_angle(_from.angle(), _to.angle(), share))
	if show_back:
		_side = cos(share * PI)


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var look: Resource = ConfigStore.sword_look
	var lean := deg_to_rad(ConfigStore.home.sword_lean_degrees)
	# Its point is on the floor, so the grip is a blade's length up.
	_sword.global_position = global_position + Vector3.UP * look.picture_height_tiles * look.grip_fraction * cos(lean) + camera.global_basis.z * 0.3
	var side := _side if absf(_side) > 0.05 else 0.05
	# Past edge-on it is the picture of its back, not the front seen mirrored.
	if _sword.show_back(_side < 0.0):
		side = absf(side)
	_sword.global_basis = camera.global_basis.rotated(camera.global_basis.z, PI - lean) * Basis.from_scale(Vector3(side, 1, 1))
