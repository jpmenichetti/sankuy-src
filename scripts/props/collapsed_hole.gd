extends Node3D
## What is left of the hidden stairs in the field once the ruins have fallen in:
## a shallow, caved-in pit with jagged edges, broken slabs and earth, snapped
## roots and a cracked, tipped stone or two. It blocks walking but not sight,
## so Ulun can see across it.

var rect_min := Vector2i.ZERO
var rect_max := Vector2i.ZERO
var pit_depth := 0.35


## Builds the collapsed hole over the cells from `low` to `high` (inclusive).
func setup(low: Vector2i, high: Vector2i, config: Resource) -> void:
	name = "CollapsedHole"
	add_to_group("collapsed_hole")
	rect_min = low
	rect_max = high
	pit_depth = config.collapsed_depth
	var width := float(high.x - low.x + 1)
	var length := float(high.y - low.y + 1)
	var x0 := float(low.x)
	var z0 := float(low.y)
	var soil := _material(config.soil_edge_color)
	var stone := _material(config.hole_wall_color)
	var slab := _material(config.hole_step_color.darkened(0.15))
	var root_material := _material(Color(0.35, 0.24, 0.15))
	var rng := RandomNumberGenerator.new()
	rng.seed = low.x * 6007 + low.y * 7919
	# A dark floor of earth sunk below the ground.
	_box("Bottom", Vector3(x0 + width / 2.0, -pit_depth, z0 + length / 2.0), Vector3(width, 0.1, length), soil.duplicate())
	# Heaped earth and broken slabs fill the pit, higher toward the middle.
	for k in int(width * length * 3.0):
		var size := rng.randf_range(0.25, 0.7)
		var piece := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(size, size * rng.randf_range(0.3, 0.8), size * rng.randf_range(0.6, 1.2))
		piece.mesh = mesh
		piece.material_override = slab if rng.randf() < 0.5 else (soil if rng.randf() < 0.6 else stone)
		piece.position = Vector3(x0 + rng.randf() * width, -pit_depth + mesh.size.y / 2.0 + rng.randf() * pit_depth * 0.8, z0 + rng.randf() * length)
		piece.rotation = Vector3(rng.randf_range(-0.5, 0.5), rng.randf() * PI, rng.randf_range(-0.5, 0.5))
		add_child(piece)
	# A ragged rim of torn soil and stone around the edge.
	for k in int((width + length) * 5.0):
		var side := rng.randi() % 4
		var along := rng.randf()
		var point := Vector3.ZERO
		match side:
			0: point = Vector3(x0 + along * width, 0.0, z0 - rng.randf() * 0.25)
			1: point = Vector3(x0 + along * width, 0.0, z0 + length + rng.randf() * 0.25)
			2: point = Vector3(x0 - rng.randf() * 0.25, 0.0, z0 + along * length)
			_: point = Vector3(x0 + width + rng.randf() * 0.25, 0.0, z0 + along * length)
		var chunk := MeshInstance3D.new()
		var chunk_mesh := BoxMesh.new()
		var s := rng.randf_range(0.15, 0.4)
		chunk_mesh.size = Vector3(s, s * rng.randf_range(0.3, 0.8), s * rng.randf_range(0.6, 1.3))
		chunk.mesh = chunk_mesh
		chunk.material_override = soil if rng.randf() < 0.6 else stone
		chunk.position = point + Vector3(0, chunk_mesh.size.y / 2.0, 0)
		chunk.rotation = Vector3(rng.randf_range(-0.3, 0.3), rng.randf() * PI, rng.randf_range(-0.3, 0.3))
		add_child(chunk)
	# Snapped roots sticking out of the earth.
	for k in 4:
		var root_mesh := CylinderMesh.new()
		root_mesh.top_radius = 0.02
		root_mesh.bottom_radius = 0.05
		root_mesh.height = rng.randf_range(0.4, 0.8)
		var root := MeshInstance3D.new()
		root.mesh = root_mesh
		root.material_override = root_material
		root.position = Vector3(x0 + 0.3 + rng.randf() * (width - 0.6), 0.1, z0 + 0.3 + rng.randf() * (length - 0.6))
		root.rotation = Vector3(rng.randf_range(-1.0, 1.0), rng.randf() * PI, rng.randf_range(-1.0, 1.0))
		add_child(root)
	# One or two stones of the ring tipped over the edge, cracked in two.
	for k in 2:
		var half := MeshInstance3D.new()
		var half_mesh := BoxMesh.new()
		half_mesh.size = Vector3(0.35, 0.8, 0.3)
		half.mesh = half_mesh
		half.material_override = stone
		var corner := Vector3(x0 + (0.0 if k == 0 else width), 0.2, z0 + length * (0.2 if k == 0 else 0.8))
		half.position = corner
		half.rotation = Vector3(0.0, rng.randf() * PI, 1.0 if k == 0 else -1.1)
		add_child(half)
	_add_blocker(config, Vector2(width, length), Vector3(x0 + width / 2.0, 0.0, z0 + length / 2.0))


## A walking-only collider over the hole: Ulun cannot enter it, but the sight
## layer stays clear so he sees over it.
func _add_blocker(config: Resource, size: Vector2, at: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "Blocker"
	body.collision_layer = 1 << (config.solid_layer - 1)
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(size.x, 1.0, size.y)
	shape.shape = box
	body.add_child(shape)
	body.position = at + Vector3(0, 0.5, 0)
	add_child(body)


func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	return m


func _box(box_name: String, at: Vector3, size: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	node.name = box_name
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = material
	node.position = at
	add_child(node)
