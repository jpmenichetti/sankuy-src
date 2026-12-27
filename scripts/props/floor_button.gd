extends Node3D
## A round stone set into the floor, with a worn ring carved on it, in a ragged
## patch of bare soil. Stepping on it sinks it. Only the look: the puzzle watches
## where Ulun stands (story/door_puzzle.gd).

const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
const SOIL_TEXTURE := "res://assets/textures/soil.png"
const DISC_HEIGHT := 0.09
const SOIL_POINTS := 22

var cell := Vector2i.ZERO
var pressed := false

var _top: Node3D
var _config: Resource


func setup(at: Vector2i, config: Resource) -> void:
	name = "FloorButton"
	cell = at
	_config = config
	position = Vector3(at.x + 0.5, 0.0, at.y + 0.5)
	var radius: float = config.button_radius_tiles
	_add_soil(radius)
	_top = Node3D.new()
	_top.name = "Top"
	add_child(_top)
	var disc := CylinderMesh.new()
	disc.top_radius = radius * 0.94
	disc.bottom_radius = radius
	disc.height = DISC_HEIGHT
	disc.radial_segments = 14
	disc.material = _material(config.button_color, STONE_TEXTURE, 1.2)
	_add(_top, disc, Vector3(0, DISC_HEIGHT / 2.0, 0))
	# The carved ring and the stud in its middle, darker than the stone.
	var groove := _material(config.button_color.darkened(0.55), STONE_TEXTURE, 2.0)
	var ring := TorusMesh.new()
	ring.inner_radius = radius * 0.5
	ring.outer_radius = radius * 0.68
	ring.rings = 18
	ring.ring_segments = 4
	ring.material = groove
	var ring_node := _add(_top, ring, Vector3(0, DISC_HEIGHT, 0))
	ring_node.scale.y = 0.25
	var stud := CylinderMesh.new()
	stud.top_radius = radius * 0.16
	stud.bottom_radius = radius * 0.2
	stud.height = 0.03
	stud.radial_segments = 8
	stud.material = groove
	_add(_top, stud, Vector3(0, DISC_HEIGHT + 0.012, 0))


## Whether something standing at `point` (on the ground) is on it.
func under(point: Vector2) -> bool:
	return point.distance_to(Vector2(position.x, position.z)) <= _config.button_radius_tiles


## Sinks over `seconds`, or at once with 0. Once down it stays down.
func press(seconds: float) -> void:
	if pressed:
		return
	pressed = true
	var depth: float = -DISC_HEIGHT * 0.75
	if seconds <= 0.0 or not is_inside_tree():
		_top.position.y = depth
		return
	create_tween().tween_property(_top, "position:y", depth, seconds)


## Bare soil with a torn edge, so the button doesn't sit on the grass as a
## perfect shape.
func _add_soil(radius: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = cell.x * 7919 + cell.y * 104729
	var rim: Array[Vector3] = []
	for i in SOIL_POINTS:
		var reach := radius * rng.randf_range(1.3, 1.85)
		var angle := TAU * i / float(SOIL_POINTS)
		rim.append(Vector3(cos(angle) * reach, 0.0, sin(angle) * reach))
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in SOIL_POINTS:
		for point: Vector3 in [Vector3.ZERO, rim[i], rim[(i + 1) % SOIL_POINTS]]:
			tool.set_normal(Vector3.UP)
			tool.set_uv(Vector2(point.x, point.z))
			tool.add_vertex(point)
	var material := _material(_config.button_soil_color, SOIL_TEXTURE, 1.0)
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	tool.set_material(material)
	_add(self, tool.commit(), Vector3(0, 0.012, 0))


func _add(parent: Node3D, mesh: Mesh, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	parent.add_child(node)
	return node


static func _material(color: Color, texture_path: String, scale_by: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	if ResourceLoader.exists(texture_path):
		material.albedo_texture = load(texture_path)
		material.uv1_triplanar = true
		material.uv1_world_triplanar = true
		material.uv1_scale = Vector3.ONE * scale_by
	return material
