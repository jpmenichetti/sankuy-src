extends StaticBody3D
## A wall block that a sun carving opens. Until then it blocks walking and
## sight like any wall. Opening lowers it into the floor over `seconds`, and
## only when it is down does its collision go away.

signal opened

var cell := Vector2i.ZERO
var is_open := false
var _mesh: MeshInstance3D
var _height := 1.0
var _layers := 0


## Builds the block's body and picture. `layers` is the solid and sight bits.
func setup(at: Vector2i, height: float, layers: int, material: Material) -> void:
	cell = at
	name = "SealedWall"
	_height = height
	_layers = layers
	collision_layer = layers
	collision_mask = 0
	position = Vector3(at.x + 0.5, height / 2.0, at.y + 0.5)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, height, 1.0)
	shape.shape = box
	add_child(shape)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.0, height, 1.0)
	mesh.material = material
	_mesh = MeshInstance3D.new()
	_mesh.mesh = mesh
	add_child(_mesh)


## Slides down into the floor. Walking and sight are free once it is down.
func open(seconds: float) -> void:
	if is_open:
		return
	is_open = true
	if seconds <= 0.0 or not is_inside_tree():
		_finish()
		return
	var tween := create_tween()
	tween.tween_property(self, "position:y", position.y - _height - 0.05, seconds)
	tween.tween_callback(_finish)


func _finish() -> void:
	collision_layer = 0
	visible = false
	opened.emit()
