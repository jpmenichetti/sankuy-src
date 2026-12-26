extends RefCounted
## Small details of the village: bushes, tall grass, stumps and firewood. Each
## is built from a few shapes and seeded by its cell, so a rebuilt map looks the
## same. The colliders (for the ones that block walking) are made by the level
## builder; only the pictures are built here, with their feet at y = 0.

const Wall := preload("res://scripts/props/ancient_wall.gd")


static func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	return m


static func _mesh(node_name: String, mesh: Mesh, material: Material, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.material_override = material
	node.position = at
	return node


## A round bush: a few overlapping green blobs.
static func bush(cell: Vector2i, config: Resource) -> Node3D:
	var rng := Wall.rng_for(cell, 31)
	var node := Node3D.new()
	node.name = "BushLook"
	for i in rng.randi_range(3, 4):
		var blob := SphereMesh.new()
		var radius := rng.randf_range(0.22, 0.34)
		blob.radius = radius
		blob.height = radius * 1.6
		var tint: float = 1.0 + rng.randf_range(-0.12, 0.12)
		var color: Color = config.bush_color
		node.add_child(_mesh("Blob", blob, _material(Color(color.r * tint, color.g * tint, color.b * tint)),
			Vector3(rng.randf_range(-0.2, 0.2), radius * 0.7, rng.randf_range(-0.2, 0.2))))
	return node


## A clump of tall grass blades leaning a little (walkable, no collider).
static func tall_grass(cell: Vector2i, config: Resource) -> Node3D:
	var rng := Wall.rng_for(cell, 32)
	var node := Node3D.new()
	node.name = "TallGrassLook"
	for i in rng.randi_range(7, 11):
		var blade := PrismMesh.new()
		var height := rng.randf_range(0.35, 0.65)
		blade.size = Vector3(0.07, height, 0.02)
		var tint: float = 1.0 + rng.randf_range(-0.15, 0.15)
		var color: Color = config.tall_grass_color
		var piece := _mesh("Blade", blade, _material(Color(color.r * tint, color.g * tint, color.b * tint)),
			Vector3(rng.randf_range(-0.38, 0.38), height / 2.0, rng.randf_range(-0.38, 0.38)))
		piece.rotation = Vector3(rng.randf_range(-0.2, 0.2), rng.randf() * PI, rng.randf_range(-0.25, 0.25))
		node.add_child(piece)
	return node


## A cut tree stump with a pale top.
static func stump(cell: Vector2i, config: Resource) -> Node3D:
	var rng := Wall.rng_for(cell, 33)
	var node := Node3D.new()
	node.name = "StumpLook"
	var height := rng.randf_range(0.25, 0.4)
	var radius := rng.randf_range(0.2, 0.28)
	var trunk := CylinderMesh.new()
	trunk.top_radius = radius * 0.9
	trunk.bottom_radius = radius
	trunk.height = height
	node.add_child(_mesh("Trunk", trunk, _material(config.stump_color), Vector3(0, height / 2.0, 0)))
	var top := CylinderMesh.new()
	top.top_radius = radius * 0.85
	top.bottom_radius = radius * 0.85
	top.height = 0.02
	node.add_child(_mesh("Top", top, _material(config.stump_color.lightened(0.35)), Vector3(0, height + 0.005, 0)))
	return node


## A stack of split firewood, two or three layers of logs.
static func firewood(cell: Vector2i, config: Resource) -> Node3D:
	var rng := Wall.rng_for(cell, 34)
	var node := Node3D.new()
	node.name = "FirewoodLook"
	var layers := rng.randi_range(2, 3)
	for layer in layers:
		var logs := 4 - layer
		for i in logs:
			var log := CylinderMesh.new()
			log.top_radius = 0.07
			log.bottom_radius = 0.07
			log.height = 0.6
			var tint: float = 1.0 + rng.randf_range(-0.1, 0.1)
			var color: Color = config.firewood_color
			var piece := _mesh("Log", log, _material(Color(color.r * tint, color.g * tint, color.b * tint)),
				Vector3((float(i) - float(logs - 1) / 2.0) * 0.17, 0.08 + layer * 0.13, rng.randf_range(-0.03, 0.03)))
			piece.rotation = Vector3(PI / 2.0, 0.0, 0.0)
			node.add_child(piece)
	node.rotation.y = 0.0 if (cell.x + cell.y) % 2 == 0 else PI / 2.0
	return node
