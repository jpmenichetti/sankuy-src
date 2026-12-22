extends CharacterBody3D
## Placeholder farmer: walks on the ground plane with the move actions,
## relative to the active camera so "right" on screen is right in the world.

const PlayerConfig := preload("res://scripts/config/player_config.gd")

@export var config: PlayerConfig


func _physics_process(_delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var right := Vector3.RIGHT
	var back := Vector3.BACK
	var camera := get_viewport().get_camera_3d()
	if camera:
		right = _flat(camera.global_basis.x)
		back = _flat(camera.global_basis.z)
	velocity = (right * input.x + back * input.y) * config.move_speed
	move_and_slide()


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z).normalized()
