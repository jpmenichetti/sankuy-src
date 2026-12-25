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


## Swaps the plain block's picture for another (the worn look of old ruins).
func set_visual(node: Node3D) -> void:
	if _mesh != null:
		_mesh.queue_free()
	_mesh = null
	add_child(node)


## Trembles in place for `seconds` (moving up to `tiles` sideways), then calls
## `done`. Nothing moves when either is zero.
func shake(seconds: float, tiles: float, done: Callable) -> void:
	if seconds <= 0.0 or tiles <= 0.0 or not is_inside_tree():
		done.call()
		return
	var home := position
	var tween := create_tween()
	var steps := maxi(2, int(seconds / 0.05))
	for i in steps:
		var jitter := Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)) * tiles
		tween.tween_property(self, "position", home + jitter, seconds / steps)
	tween.tween_property(self, "position", home, 0.02)
	tween.tween_callback(done)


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
