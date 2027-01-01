extends RefCounted
## Roofs of layered thatch: overlapping rows with ragged lower edges and patches
## of older and newer straw. A gable roof has a thick ridge along x that sags a
## little and a front at each end in planks or plaster; a roof sloping on all
## four sides can carry a small gable over the door. Picture only.

const THATCH_TEXTURE := "res://assets/textures/thatch.png"
const PLASTER_TEXTURE := "res://assets/textures/plaster.png"
const WOOD_TEXTURE := "res://assets/textures/wood.png"
const ROWS := 5
## Width of one tuft of the ragged edge, in tiles.
const TUFT := 0.24
const RIDGE_PIECES := 12


## Builds a gable roof under `roof`, whose origin is the middle of the wall
## tops. `size` is the roof's footprint (x, z) with its overhang, `overhang` how
## far it passes the walls, `rise` the ridge height and `front` what fills the
## two end triangles: "planks" or "plaster".
static func build(roof: Node3D, size: Vector2, overhang: float, rise: float, config: Resource, rng: RandomNumberGenerator, front := "planks") -> void:
	var half_x := size.x / 2.0
	var half_z := size.y / 2.0
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0, 1.0]:
		var normal := Vector3(0.0, half_z, side * rise).normalized()
		_layered_face(tool, normal, [Vector3(-half_x, 0.0, side * half_z), Vector3(half_x, 0.0, side * half_z),
				Vector3(half_x, rise, 0.0), Vector3(-half_x, rise, 0.0)], rng)
	_add_slopes(roof, tool, config)
	_add_ridge(roof, half_x, rise, config, rng)
	var wall_x := half_x - overhang
	var wall_z := half_z - overhang
	for end in [-1.0, 1.0]:
		var front_node := Node3D.new()
		front_node.name = "Front"
		front_node.position.x = end * (wall_x - 0.03)
		roof.add_child(front_node)
		_add_front(front_node, end, wall_z, rise * (1.0 - wall_z / half_z), rise * wall_z / half_z, config, rng, front)


## Builds a roof sloping on all four sides: to a point, or to a ridge `ridge`
## tiles long along x. With `gable`, a small one sits over the door, `door_x`
## from the middle along the south side.
static func build_hip(roof: Node3D, size: Vector2, overhang: float, rise: float, door_x: float, config: Resource, rng: RandomNumberGenerator, front := "planks", ridge := 0.0, gable := true) -> void:
	var half := Vector3(size.x / 2.0, 0.0, size.y / 2.0)
	var left := Vector3(-ridge / 2.0, rise, 0.0)
	var right := Vector3(ridge / 2.0, rise, 0.0)
	# For each side, what stands above its first and its second bottom corner.
	var tops := [[left, right], [right, right], [right, left], [left, left]]
	var corners := [Vector3(-half.x, 0, half.z), Vector3(half.x, 0, half.z), Vector3(half.x, 0, -half.z), Vector3(-half.x, 0, -half.z)]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		var a: Vector3 = corners[i]
		var b: Vector3 = corners[(i + 1) % 4]
		var normal := (b - a).cross((tops[i][0] as Vector3) - a).normalized()
		if normal.y < 0.0:
			normal = -normal
		_layered_face(tool, normal, [a, b, tops[i][1], tops[i][0]], rng)
	if not gable:
		_add_slopes(roof, tool, config)
		_add_ridge(roof, ridge / 2.0, rise, config, rng)
		return
	# The small gable: two little slopes running back into the big one.
	var width := minf(1.5, size.x * 0.45)
	var tall := rise * 0.66
	var front_z := half.z - 0.06
	var back_z := maxf(half.z * (1.0 - tall / rise) - 0.25, 0.0)
	var tip := Vector3(door_x, tall, front_z + 0.03)
	var back := Vector3(door_x, tall, back_z)
	for side in [-1.0, 1.0]:
		var eave := Vector3(door_x + side * (width / 2.0 + 0.12), 0.02, front_z + 0.03)
		var normal := Vector3(side * tall, width / 2.0, 0.0).normalized()
		_layered_face(tool, normal, [eave, Vector3(eave.x, eave.y, back_z), back, tip], rng)
	_add_slopes(roof, tool, config)
	var front_node := Node3D.new()
	front_node.name = "Front"
	front_node.position = Vector3(door_x, 0.0, front_z)
	front_node.rotation.y = -PI / 2.0
	roof.add_child(front_node)
	_add_front(front_node, 1.0, width / 2.0, 0.0, tall * 0.94, config, rng, front)
	var cap := MeshInstance3D.new()
	cap.name = "Ridge"
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.03
	mesh.bottom_radius = 0.2
	mesh.height = 0.22
	mesh.radial_segments = 7
	cap.mesh = mesh
	cap.material_override = _ridge_material(config)
	cap.position.y = rise
	roof.add_child(cap)


static func _add_slopes(roof: Node3D, tool: SurfaceTool, config: Resource) -> void:
	var slopes := MeshInstance3D.new()
	slopes.name = "Slopes"
	slopes.mesh = tool.commit()
	slopes.material_override = _material(config.house_thatch_color, THATCH_TEXTURE)
	roof.add_child(slopes)


## One slope as rows of straw with ragged lower edges. `corners` are its bottom
## left and right, then top right and left (the same point twice for a tip).
static func _layered_face(tool: SurfaceTool, normal: Vector3, corners: Array, rng: RandomNumberGenerator) -> void:
	var width: float = (corners[1] as Vector3).distance_to(corners[0])
	var slope := _on_face(corners, 0.5, 0.0).distance_to(_on_face(corners, 0.5, 1.0))
	for row in ROWS:
		# Lower rows first; each one higher lies a little further out.
		var low := float(row) / ROWS
		var high := minf(float(row + 1) / ROWS + 0.07, 1.0)
		var lift := normal * (0.03 + 0.012 * row)
		var row_width := width * (1.0 - low) + (corners[2] as Vector3).distance_to(corners[3]) * low
		var tufts := maxi(int(ceil(row_width / TUFT)), 1)
		var tone := 1.0
		var tone_left := 0
		for i in tufts:
			if tone_left <= 0:
				tone = [0.8, 0.92, 1.0, 1.06, 1.16][rng.randi_range(0, 4)]
				tone_left = rng.randi_range(3, 7)
			tone_left -= 1
			var from := float(i) / tufts
			var to := float(i + 1) / tufts
			var drop := rng.randf_range(-0.01, 0.11) # tiles down the slope
			var bottom := tone * 0.9
			var a := _on_face(corners, from, low) + lift
			var b := _on_face(corners, to, low) + lift
			var point := _on_face(corners, (from + to) / 2.0, low - drop / maxf(slope, 0.1)) + lift
			var c := _on_face(corners, to, high) + lift * 0.5
			var d := _on_face(corners, from, high) + lift * 0.5
			_triangle(tool, normal, [a, b, c], [bottom, bottom, tone])
			_triangle(tool, normal, [a, c, d], [bottom, tone, tone])
			_triangle(tool, normal, [a, point, b], [bottom, bottom * 0.82, bottom])


## The point of a slope `along` (0 left, 1 right) and `up` (0 eaves, 1 top) it.
static func _on_face(corners: Array, along: float, up: float) -> Vector3:
	var bottom: Vector3 = (corners[0] as Vector3).lerp(corners[1], along)
	var top: Vector3 = (corners[3] as Vector3).lerp(corners[2], along)
	return bottom + (top - bottom) * up


## Adds a triangle whose front is the side `normal` points to (Godot's front
## faces run clockwise).
static func _triangle(tool: SurfaceTool, normal: Vector3, points: Array, tones: Array) -> void:
	var turned: bool = (points[1] - points[0]).cross(points[2] - points[0]).dot(normal) > 0.0
	for i in ([0, 2, 1] if turned else [0, 1, 2]):
		tool.set_normal(normal)
		tool.set_color(Color(tones[i], tones[i], tones[i]))
		tool.add_vertex(points[i])


static func _add_ridge(roof: Node3D, half_x: float, rise: float, config: Resource, rng: RandomNumberGenerator) -> void:
	var material := _ridge_material(config)
	for i in RIDGE_PIECES:
		var share := (float(i) + 0.5) / RIDGE_PIECES
		var piece := MeshInstance3D.new()
		piece.name = "Ridge"
		var mesh := CylinderMesh.new()
		mesh.top_radius = rng.randf_range(0.11, 0.14)
		mesh.bottom_radius = rng.randf_range(0.11, 0.14)
		mesh.height = half_x * 2.0 / RIDGE_PIECES + 0.05
		mesh.radial_segments = 7
		mesh.rings = 1
		piece.mesh = mesh
		piece.material_override = material
		var sag := sin(share * PI) * 0.09
		piece.position = Vector3(-half_x + share * half_x * 2.0, rise + 0.05 - sag, 0.0)
		piece.rotation = Vector3(0.0, 0.0, PI / 2.0 - cos(share * PI) * 0.09 * PI / (half_x * 2.0))
		roof.add_child(piece)


## The triangle under one end of a roof, facing `end` along x: `wall_z` half
## wide, `eave` high at its corners and `eave + peak` in the middle. Planks, or
## plaster crossed by wooden beams; with a beam along the bottom.
static func _add_front(node: Node3D, end: float, wall_z: float, eave: float, peak: float, config: Resource, rng: RandomNumberGenerator, front: String) -> void:
	var planks := front == "planks"
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var normal := Vector3(end, 0.0, 0.0)
	var boards := maxi(int(ceil(wall_z * 2.0 / 0.22)), 2) if planks else 2
	for i in boards:
		var a := -wall_z + wall_z * 2.0 * i / boards
		var b := -wall_z + wall_z * 2.0 * (i + 1) / boards
		var tone := (0.82 if i % 2 == 0 else 1.05) * rng.randf_range(0.94, 1.06) if planks else 1.0
		var top_a := eave + peak * (1.0 - absf(a) / wall_z)
		var top_b := eave + peak * (1.0 - absf(b) / wall_z)
		_triangle(tool, normal, [Vector3(0, 0, a), Vector3(0, 0, b), Vector3(0, top_b, b)], [tone, tone, tone])
		_triangle(tool, normal, [Vector3(0, 0, a), Vector3(0, top_b, b), Vector3(0, top_a, a)], [tone, tone, tone])
	var fill := MeshInstance3D.new()
	fill.name = "Planks" if planks else "Plaster"
	fill.mesh = tool.commit()
	if planks:
		fill.material_override = _material(config.house_beam_color.lightened(0.45), WOOD_TEXTURE)
	else:
		fill.material_override = _material(config.house_plaster_color, PLASTER_TEXTURE)
	node.add_child(fill)
	var wood := _material(config.house_beam_color, WOOD_TEXTURE)
	var out := end * 0.03
	_beam(node, Vector3(out, 0.04, -wall_z), Vector3(out, 0.04, wall_z), wood)
	if not planks:
		var top := Vector3(out, eave + peak * 0.92, 0.0)
		_beam(node, Vector3(out, 0.0, 0.0), top, wood)
		for side in [-1.0, 1.0]:
			_beam(node, Vector3(out, 0.04, side * wall_z * 0.6), Vector3(out, eave + peak * 0.45, 0.0), wood)


## A square wooden beam from `from` to `to`.
static func _beam(node: Node3D, from: Vector3, to: Vector3, material: Material) -> void:
	var beam := MeshInstance3D.new()
	beam.name = "Beam"
	var box := BoxMesh.new()
	box.size = Vector3(0.08, from.distance_to(to), 0.08)
	beam.mesh = box
	beam.material_override = material
	var up := (to - from).normalized()
	var side := Vector3.RIGHT
	beam.transform = Transform3D(Basis(side, up, side.cross(up)), (from + to) / 2.0)
	node.add_child(beam)


## A rough material, with its picture when there is one: `whiten` is how far the
## color is lifted toward white so the picture shows, `scale` how often the
## picture repeats per tile.
static func textured_material(color: Color, texture_path: String, whiten: float, scale: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	if texture_path != "" and ResourceLoader.exists(texture_path):
		m.albedo_color = color.lerp(Color.WHITE, whiten)
		m.albedo_texture = load(texture_path)
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * scale
	return m


## The darker straw along the top of a roof.
static func _ridge_material(config: Resource) -> StandardMaterial3D:
	return _material(config.house_thatch_color.darkened(0.18), THATCH_TEXTURE)


## The roof's own material: both faces drawn, shaded by each vertex's tone.
static func _material(color: Color, texture_path: String) -> StandardMaterial3D:
	var m := textured_material(color, texture_path, 0.6, 0.7)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	return m
