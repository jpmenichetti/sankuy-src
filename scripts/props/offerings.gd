extends RefCounted
## What people left in the shrine: neat rows of clay bowls and a clay lamb, the
## wreck of a fight, and what children drew on the wall in chalk.

const DRAWINGS := "res://assets/illustrations/child_drawings.png"
const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
const CHALK_SHADER := preload("res://scripts/props/chalk.gdshader")
const SCRAPES_SHADER := preload("res://scripts/props/scrapes.gdshader")
const Wall := preload("res://scripts/props/ancient_wall.gd")
const CLAY := Color(0.72, 0.43, 0.3)
const BRONZE := Color(0.72, 0.5, 0.22)
## The chalk on the wall, and the part of its picture that has any.
const DRAWING_SIZE := Vector2(4.0, 0.88)
const DRAWING_SHOWN := Vector2(0.16, 0.82)
## How high the wall behind it is at least, so no face is lost.
const DRAWING_TOP := 0.92
## The wall tiles it covers, counted from the one behind the spot.
const DRAWING_WALLS := [-2, -1, 0, 1]


## Builds `kind` under `root`, which stands on its cell. Returns the size of
## what blocks walking, or zero when nothing does.
static func build(root: Node3D, kind: String, level: Resource) -> Vector3:
	match kind:
		"toys":
			_toys(root)
			return Vector3(2.2, 0.5, 0.8)
		"struggle":
			_struggle(root)
		"drawings":
			_drawings(root, level)
	return Vector3.ZERO


static func _toys(root: Node3D) -> void:
	var rng := Wall.rng_for(Vector2i(root.position.x, root.position.z), 5)
	_box(root, Vector3(2.2, 0.08, 0.8), Vector3(0, 0.04, -0.05), Color(0.42, 0.4, 0.38))
	for row in 2:
		for i in 5:
			if row == 0 and i == 2:
				continue # The lamb's place.
			_bowl(root, Vector3(-0.88 + i * 0.44, 0.08, -0.25 + row * 0.4), 0.15, CLAY.lerp(Color(0.85, 0.65, 0.45), rng.randf() * 0.6))
	# A small clay lamb.
	var wool := Color(0.93, 0.88, 0.78)
	_ball(root, Vector3(0.19, 0.14, 0.13), Vector3(0, 0.26, -0.25), wool)
	_ball(root, Vector3(0.09, 0.09, 0.08), Vector3(0.19, 0.36, -0.2), CLAY.darkened(0.3))
	for x: float in [-0.1, 0.1]:
		for z: float in [-0.06, 0.06]:
			_box(root, Vector3(0.05, 0.14, 0.05), Vector3(x, 0.13, -0.25 + z), CLAY.darkened(0.3))


static func _struggle(root: Node3D) -> void:
	var rng := Wall.rng_for(Vector2i(root.position.x, root.position.z), 6)
	for i in 26:
		var at := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.2, 1.7)
		var shard := _box(root, Vector3(rng.randf_range(0.08, 0.22), 0.04, rng.randf_range(0.06, 0.16)), Vector3(at.x, 0.03, at.y), CLAY.darkened(rng.randf() * 0.35))
		shard.rotation = Vector3(rng.randf_range(-0.3, 0.3), rng.randf() * TAU, rng.randf_range(-0.3, 0.3))
	_bowl(root, Vector3(-0.7, 0.0, 0.5), 0.17, CLAY).rotation.z = 1.4
	# A torn piece of bronze armor, half buried.
	var plate := _ball(root, Vector3(0.34, 0.12, 0.24), Vector3(0.15, 0.04, 0.1), BRONZE)
	plate.rotation = Vector3(0.25, 0.6, 0.2)
	_box(root, Vector3(0.34, 0.05, 0.07), Vector3(0.2, 0.13, 0.12), BRONZE.darkened(0.35)).rotation = Vector3(0.2, 0.6, 0.1)
	# Something heavy was dragged toward the way in; the water has washed the
	# marks away where it crosses.
	_scrape(root, Vector2(-0.3, 0.1), Vector2(-2.7, -1.6), 0.95, 1.0)
	_scrape(root, Vector2(-0.9, 0.35), Vector2(-2.5, -1.15), 0.6, 4.0)
	_scrape(root, Vector2(-3.5, -1.85), Vector2(-8.0, -2.05), 1.0, 2.0)
	_scrape(root, Vector2(-4.1, -1.45), Vector2(-6.4, -1.95), 0.55, 6.0)
	# Cuts of a blade in the wall beside the way out.
	for cut in [[2.98, 0.48, 0.85, 0.62], [3.08, 0.36, 0.7, 0.5], [2.9, 0.42, 0.55, -0.5]]:
		var slash := _strip(root, Vector2(cut[2], 0.3), cut[0], true)
		slash.position = Vector3(cut[0], cut[1], -6.485)
		slash.rotation.z = cut[3]


## The chalk on the wall behind the spot (its face is half a tile away).
static func _drawings(root: Node3D, level: Resource) -> void:
	if not ResourceLoader.exists(DRAWINGS):
		return
	var material := ShaderMaterial.new()
	material.shader = CHALK_SHADER
	material.set_shader_parameter("drawing", load(DRAWINGS))
	if ResourceLoader.exists(STONE_TEXTURE):
		material.set_shader_parameter("stone", load(STONE_TEXTURE))
	material.set_shader_parameter("stone_tiling", level.texture_tiling)
	material.set_shader_parameter("size", DRAWING_SIZE)
	material.set_shader_parameter("shown", DRAWING_SHOWN)
	var quad := QuadMesh.new()
	quad.size = DRAWING_SIZE
	quad.material = material
	var chalk := MeshInstance3D.new()
	chalk.name = "Drawings"
	chalk.mesh = quad
	chalk.position = Vector3(-0.5, DRAWING_SIZE.y / 2.0 + 0.03, -0.5 + 0.012)
	root.add_child(chalk)


## A trail of scratches on the floor from one spot to another.
static func _scrape(root: Node3D, from: Vector2, to: Vector2, wide: float, salt: float) -> void:
	var strip := _strip(root, Vector2(from.distance_to(to), wide), salt, false)
	var middle := (from + to) / 2.0
	strip.position = Vector3(middle.x, 0.018 + salt * 0.0005, middle.y)
	strip.rotation = Vector3(-PI / 2.0, -(to - from).angle(), 0.0)


static func _strip(root: Node3D, size: Vector2, salt: float, blade: bool) -> MeshInstance3D:
	var material := ShaderMaterial.new()
	material.shader = SCRAPES_SHADER
	material.set_shader_parameter("long", size.x)
	material.set_shader_parameter("wide", size.y)
	material.set_shader_parameter("blade", 1.0 if blade else 0.0)
	material.set_shader_parameter("seed", salt)
	var quad := QuadMesh.new()
	quad.size = size
	quad.material = material
	var node := MeshInstance3D.new()
	node.mesh = quad
	root.add_child(node)
	return node


static func _bowl(root: Node3D, at: Vector3, radius: float, color: Color) -> Node3D:
	var bowl := Node3D.new()
	bowl.position = at
	root.add_child(bowl)
	for part in [[radius, radius * 0.55, radius * 0.8, color, radius * 0.4], [radius * 0.8, radius * 0.8, 0.01, color.darkened(0.6), radius * 0.8 + 0.003]]:
		var mesh := CylinderMesh.new()
		mesh.top_radius = part[0]
		mesh.bottom_radius = part[1]
		mesh.height = part[2]
		mesh.radial_segments = 12
		_node(bowl, mesh, Vector3(0, part[4], 0), part[3])
	return bowl


static func _ball(root: Node3D, half: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 14
	mesh.rings = 7
	var node := _node(root, mesh, at, color)
	node.scale = half * 2.0
	return node


static func _box(root: Node3D, size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _node(root, mesh, at, color)


static func _node(root: Node3D, mesh: PrimitiveMesh, at: Vector3, color: Color) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	root.add_child(node)
	return node
