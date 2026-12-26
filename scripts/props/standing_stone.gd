extends RefCounted
## A tall standing stone built in code: tapered, with a chipped top, cracks
## down its faces and patches of moss. Only the picture; the collider is the box
## the level builder gives it. Seeded by its cell.

const Wall := preload("res://scripts/props/ancient_wall.gd")
const Clumps := preload("res://scripts/props/clump_mesh.gd")
const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
const SIDES := 7


## {height, width, lean (x, z radians), turn, tint} for the stone on `cell`.
static func look(cell: Vector2i, height: float, config: Resource) -> Dictionary:
	var rng := Wall.rng_for(cell, 70)
	return {
		"height": height * rng.randf_range(config.stone_height_min, config.stone_height_max),
		"width": config.rock_size * rng.randf_range(config.stone_width_min, config.stone_width_max),
		"lean": Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * deg_to_rad(config.rock_lean_degrees * 0.5),
		"turn": rng.randf_range(-0.4, 0.4),
		"tint": 1.0 + rng.randf_range(-1.0, 1.0) * config.rock_tint_range,
	}


## The stone, standing with its base at y = 0. A `broken` one is a stump that
## reaches just past `stump` tiles, with its fallen top lying beside it (a
## picture only: it blocks nothing).
static func make_visual(cell: Vector2i, height: float, config: Resource, broken := false, stump := 0.7) -> Node3D:
	var l := look(cell, height, config)
	var tall: float = l["height"]
	if broken:
		# The chipped top dips up to a fifth below the height asked for.
		l["height"] = stump / 0.8
	var rng := Wall.rng_for(cell, 71)
	var root := Node3D.new()
	root.name = "RockLook"
	var stone := Node3D.new()
	stone.rotation = Vector3(l["lean"].x, l["turn"], l["lean"].y)
	root.add_child(stone)
	var rings := _rings(rng, l["height"], l["width"])
	var body := MeshInstance3D.new()
	body.name = "Stone"
	body.mesh = _body_mesh(rings)
	body.material_override = _stone_material(config.rock_color, l["tint"])
	stone.add_child(body)
	stone.add_child(_cracks(rng, rings, config))
	var moss_material := StandardMaterial3D.new()
	moss_material.albedo_color = config.moss_color
	moss_material.roughness = 1.0
	moss_material.vertex_color_use_as_albedo = true
	moss_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var patches: Array = []
	for i in 6:
		var around: Vector2 = Vector2.from_angle(TAU * i / 6.0 + rng.randf() * 0.5) * l["width"] * 0.5
		patches.append({"at": Vector3(around.x, 0.02, around.y), "radius": l["width"] * rng.randf_range(0.14, 0.26), "squash": 0.45})
	for i in rng.randi_range(2, 3):
		var row := rng.randi_range(1, rings.size() - 2)
		var side := rng.randi_range(0, 2) # the faces the camera sees
		var at: Vector3 = (rings[row][side] as Vector3).lerp(rings[row][side + 1], rng.randf())
		# Flat against the face, in a few overlapping bits.
		for bit in 3:
			var off := Vector3(rng.randf_range(-0.06, 0.06), rng.randf_range(-0.08, 0.08), rng.randf_range(-0.06, 0.06))
			patches.append({"at": at * Vector3(0.94, 1.0, 0.94) + off, "radius": l["width"] * rng.randf_range(0.07, 0.11), "squash": 0.6})
	var moss := MeshInstance3D.new()
	moss.name = "Moss"
	moss.mesh = Clumps.build(patches, rng, 0.3, 6, 0.04)
	moss.material_override = moss_material
	stone.add_child(moss)
	if broken:
		root.add_child(_fallen(rng, maxf(tall - l["height"], 0.75), l["width"] * 0.75, l["tint"], config))
	return root


## The top that broke off, lying on the ground on the side the camera sees.
static func _fallen(rng: RandomNumberGenerator, length: float, width: float, tint: float, config: Resource) -> Node3D:
	var piece := MeshInstance3D.new()
	piece.name = "Fallen"
	piece.mesh = _body_mesh(_rings(rng, length, width))
	piece.material_override = _stone_material(config.rock_color, tint)
	# On its side, its middle a little off the stump toward the camera.
	var turn := PI / 4.0 + rng.randf_range(-0.5, 0.5)
	var along := Vector3(cos(turn), 0.0, -sin(turn))
	var basis := Basis(Vector3.UP.cross(along).normalized(), PI / 2.0)
	basis = Basis(Vector3.UP, rng.randf_range(-0.2, 0.2)) * basis
	var middle := Vector3(0.52, width * 0.4, 0.52)
	piece.transform = Transform3D(basis, middle - basis * Vector3(0.0, length / 2.0, 0.0))
	return piece


## Rings of points from the foot to the chipped top, narrowing as they go.
static func _rings(rng: RandomNumberGenerator, height: float, width: float) -> Array:
	var rings: Array = []
	var shares := [0.0, 0.3, 0.6, 0.85, 1.0]
	var chip := rng.randf() * TAU
	for i in shares.size():
		var share: float = shares[i]
		var ring: Array = []
		var narrow := lerpf(1.0, 0.62, share)
		for s in SIDES:
			var turn := TAU * (float(s) + rng.randf_range(-0.18, 0.18)) / SIDES
			var flat := Vector2(cos(turn) * width * 0.56, sin(turn) * width * 0.42) * narrow * rng.randf_range(0.9, 1.08)
			var y := height * share
			if i == shares.size() - 1:
				y -= height * (0.07 * (1.0 + cos(turn - chip)) + rng.randf_range(0.0, 0.05))
			ring.append(Vector3(flat.x, y, flat.y))
		rings.append(ring)
	return rings


static func _body_mesh(rings: Array) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1) # flat faces
	for i in rings.size() - 1:
		for s in SIDES:
			var t := (s + 1) % SIDES
			for v in [rings[i][s], rings[i + 1][t], rings[i + 1][s], rings[i][s], rings[i][t], rings[i + 1][t]]:
				tool.add_vertex(v)
	var top: Array = rings[rings.size() - 1]
	var middle := Vector3.ZERO
	for p in top:
		middle += p / float(SIDES)
	for s in SIDES:
		for v in [middle, top[s], top[(s + 1) % SIDES]]:
			tool.add_vertex(v)
	tool.generate_normals()
	return tool.commit()


## Thin dark zigzags running down from the top on two of its sides.
static func _cracks(rng: RandomNumberGenerator, rings: Array, config: Resource) -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [rng.randi_range(0, 1), rng.randi_range(2, 3)]:
		var at := rng.randf_range(0.3, 0.7)
		var points: Array = []
		for i in range(rings.size() - 1, rng.randi_range(0, 2), -1):
			var a: Vector3 = rings[i][side]
			var b: Vector3 = rings[i][(side + 1) % SIDES]
			var p := a.lerp(b, clampf(at + rng.randf_range(-0.2, 0.2), 0.1, 0.9))
			points.append(p + Vector3(p.x, 0.0, p.z).normalized() * 0.022)
		for i in points.size() - 1:
			var across: Vector3 = (points[i + 1] - points[i]).cross(Vector3(points[i].x, 0.0, points[i].z)).normalized()
			var thick := 0.022 * (1.0 - float(i) / points.size())
			var next := 0.022 * (1.0 - float(i + 1) / points.size())
			for v in [points[i] - across * thick, points[i] + across * thick, points[i + 1] + across * next,
					points[i] - across * thick, points[i + 1] + across * next, points[i + 1] - across * next]:
				tool.add_vertex(v)
	var node := MeshInstance3D.new()
	node.name = "Cracks"
	node.mesh = tool.commit()
	var material := StandardMaterial3D.new()
	material.albedo_color = config.rock_color.darkened(0.6)
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	node.material_override = material
	return node


static func _stone_material(color: Color, tint: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(color.r * tint, color.g * tint, color.b * tint)
	m.roughness = 1.0
	if ResourceLoader.exists(STONE_TEXTURE):
		m.albedo_color = m.albedo_color.lerp(Color.WHITE, 0.75)
		m.albedo_texture = load(STONE_TEXTURE)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * 0.22 # large, so no cobbles show
	return m
