extends Node3D
## A line of the hidden writing Ulun can read again: once its scene has played,
## he presses Interact in front of it. The writing itself is hidden_writing.gd.

const Chest := preload("res://scripts/props/chest.gd")

var prompt := "Read"
var scene := ""
## Asked before the prompt shows: true once he has read it and the light is right.
var allowed: Callable

var _height := 1.0


func setup(at: Vector2, height: float, scene_id: String, may_read: Callable) -> void:
	name = "ReadSpot"
	position = Vector3(at.x, 0.0, at.y)
	_height = height
	scene = scene_id
	allowed = may_read
	add_to_group(Chest.GROUP)


func can_use() -> bool:
	return allowed.call()


func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


func head_height() -> float:
	return _height
