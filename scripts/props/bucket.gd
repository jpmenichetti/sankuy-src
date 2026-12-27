extends Node3D
## Kalnal's bucket on the river bank. `fill` dips it into the water and brings
## it back up to him.

const WOOD_TEXTURE := "res://assets/textures/wood.png"

## Asked every frame: true while the player skips the scene.
var skipped: Callable = func() -> bool: return false
## 0 = beside him, 1 = in the water, and how far up to his mouth.
var _time := -1.0
var _done: Callable
var _rest := Vector3.ZERO
var _toward := Vector3.RIGHT
var _config: Resource


func setup(at: Vector3, toward_water: Vector3, config: Resource) -> void:
	name = "Bucket"
	_config = config
	_rest = at
	_toward = toward_water
	position = at
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.62, 0.45, 0.3)
	if ResourceLoader.exists(WOOD_TEXTURE):
		wood.albedo_texture = load(WOOD_TEXTURE)
	var body := CylinderMesh.new()
	body.top_radius = 0.14
	body.bottom_radius = 0.11
	body.height = 0.22
	_add(body, Vector3(0, 0.11, 0), wood)
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.35, 0.5, 0.58)
	var top := CylinderMesh.new()
	top.top_radius = 0.12
	top.bottom_radius = 0.12
	top.height = 0.01
	_add(top, Vector3(0, 0.222, 0), water)


func fill(done: Callable) -> void:
	_done = done
	_time = 0.0


func _process(delta: float) -> void:
	if _time < 0.0:
		return
	_time += delta
	var share: float = clampf(_time / maxf(_config.bucket_seconds, 0.001), 0.0, 1.0)
	if skipped.call():
		share = 1.0
	var out := sin(clampf(share / 0.55, 0.0, 1.0) * PI)
	var up := sin(clampf((share - 0.55) / 0.45, 0.0, 1.0) * PI)
	position = _rest + _toward * out * _config.bucket_reach_tiles + Vector3(0, up * 0.55 - out * 0.35, 0)
	rotation.z = -out * 0.7
	if share >= 1.0:
		_time = -1.0
		position = _rest
		rotation.z = 0.0
		var done := _done
		_done = Callable()
		done.call()


func _add(mesh: Mesh, at: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	node.material_override = material
	add_child(node)
