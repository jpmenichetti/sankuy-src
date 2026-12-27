extends RefCounted
## What people left in the shrine: neat rows of clay bowls and a clay lamb, the
## wreck of a fight, and what children drew on the wall. Built from simple
## shapes; the drawings use their picture once it exists.

const DRAWINGS := "res://assets/textures/child_drawings.png"
const Wall := preload("res://scripts/props/ancient_wall.gd")
const CLAY := Color(0.72, 0.43, 0.3)
const CHALK := Color(0.92, 0.9, 0.82)
const BRONZE := Color(0.72, 0.5, 0.22)
const DRAWING_SIZE := Vector2(3.0, 0.9)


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
	# Long scrapes toward the way in, with a gap where the water crosses.
	for z: float in [-0.12, 0.1, 0.24]:
		_groove(root, Vector2(-0.4, z), Vector2(-2.4, -1.5 + z))
		_groove(root, Vector2(-3.7, -2.0 + z), Vector2(-7.6, -2.0 + z))
	# Cuts of a blade in the wall beside the way out.
	for i in 3:
		var cut := _box(root, Vector3(0.75, 0.05, 0.05), Vector3(2.75, 0.45 + i * 0.17, -6.35), Color(0.1, 0.1, 0.1))
		cut.rotation.z = 0.5 + i * 0.12


static func _drawings(root: Node3D, level: Resource) -> void:
	var quad := QuadMesh.new()
	quad.size = DRAWING_SIZE
	var material := StandardMaterial3D.new()
	material.roughness = 1.0
	material.albedo_color = level.wall_color.lightened(0.35)
	quad.material = material
	var board := Node3D.new()
	board.name = "Drawings"
	board.position = Vector3(0, 0.5, -0.5 + 0.14)
	root.add_child(board)
	var back := MeshInstance3D.new()
	back.mesh = quad
	board.add_child(back)
	if ResourceLoader.exists(DRAWINGS):
		material.albedo_texture = load(DRAWINGS)
		material.albedo_color = Color.WHITE
		return
	# Stand-ins, in thick wobbly lines: the serpent smiling, the empty houses, and
	# the serpent with its eyes scribbled out beside a tall figure.
	_serpent(board, -1.0, CHALK, true)
	for x: float in [-0.25, 0.05, 0.32]:
		_lines(board, [[x - 0.09, -0.12], [x - 0.09, 0.06], [x, 0.17], [x + 0.09, 0.06], [x + 0.09, -0.12]], CHALK)
	for x: float in [-0.2, 0.08, 0.3]:
		_lines(board, [[x - 0.07, -0.3], [x + 0.07, -0.3], [x + 0.07, -0.24], [x - 0.07, -0.24], [x - 0.07, -0.3]], CHALK)
		_lines(board, [[x - 0.05, -0.24], [x - 0.05, -0.17]], CHALK)
		_lines(board, [[x + 0.05, -0.24], [x + 0.05, -0.17]], CHALK)
	_serpent(board, 0.85, CHALK, false)
	var dark := Color(0.16, 0.12, 0.12)
	_lines(board, [[1.36, -0.36], [1.36, 0.22]], dark, 0.05)
	_lines(board, [[1.24, 0.0], [1.36, 0.12], [1.47, -0.02]], dark, 0.035)
	_lines(board, _circle(1.36, 0.3, 0.07), dark, 0.035)


static func _serpent(board: Node3D, x: float, color: Color, smiling: bool) -> void:
	var body := []
	for i in 22:
		var t := i / 21.0
		body.append([x - 0.38 + t * 0.62, -0.22 + sin(t * 9.0) * 0.09])
	_lines(board, body, color, 0.05)
	_lines(board, [[x + 0.24, -0.18], [x + 0.2, 0.05]], color, 0.05)
	_lines(board, _circle(x + 0.12, 0.17, 0.17), color)
	for eye: float in [0.05, 0.19]:
		if smiling:
			_lines(board, _circle(x + eye, 0.21, 0.03), color, 0.022)
		else:
			var scribble := []
			for i in 9:
				scribble.append([x + eye - 0.055 + 0.11 * (i % 2), 0.16 + i * 0.012])
			_lines(board, scribble, Color(0.16, 0.12, 0.12), 0.026)
	var bend := -1.0 if smiling else 0.6
	_lines(board, [[x + 0.04, 0.1], [x + 0.08, 0.1 + 0.03 * bend], [x + 0.16, 0.1 + 0.03 * bend], [x + 0.2, 0.1]], color, 0.024)


static func _circle(x: float, y: float, radius: float) -> Array:
	return range(13).map(func(i: int) -> Array: return [x + cos(TAU * i / 12.0) * radius, y + sin(TAU * i / 12.0) * radius])


static func _lines(board: Node3D, points: Array, color: Color, wide := 0.03) -> void:
	for i in range(1, points.size()):
		var a := Vector2(points[i - 1][0], points[i - 1][1])
		var b := Vector2(points[i][0], points[i][1])
		var line := _box(board, Vector3(a.distance_to(b) + wide * 0.8, wide, 0.012), Vector3((a.x + b.x) / 2.0, (a.y + b.y) / 2.0, 0.01), color)
		line.rotation.z = (b - a).angle()


static func _groove(root: Node3D, from: Vector2, to: Vector2) -> void:
	var line := _box(root, Vector3(from.distance_to(to), 0.012, 0.06), Vector3((from.x + to.x) / 2.0, 0.012, (from.y + to.y) / 2.0), Color(0.17, 0.16, 0.16))
	line.rotation.y = -(to - from).angle()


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
