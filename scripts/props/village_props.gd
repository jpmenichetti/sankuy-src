extends RefCounted
## Small details of the village: bushes, tall grass, stumps and firewood. Each
## is built from a few shapes and seeded by its cell, so a rebuilt map looks the
## same. The colliders (for the ones that block walking) are made by the level
## builder; only the pictures are built here, with their feet at y = 0.

const Wall := preload("res://scripts/props/ancient_wall.gd")
const Clumps := preload("res://scripts/props/clump_mesh.gd")
const TreeProp := preload("res://scripts/props/tree.gd")

# Bush shapes, built once and shared.
static var _bushes := {}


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


## A bush: a few low leaf clumps with a ragged outline.
static func bush(cell: Vector2i, config: Resource) -> Node3D:
	var rng := Wall.rng_for(cell, 31)
	var node := Node3D.new()
	node.name = "BushLook"
	var clumps := _bush_shape(rng.randi_range(0, maxi(config.tree_crown_variants, 1) - 1), config)
	var leaves := _mesh("Clumps", clumps, TreeProp.leaf_material(config.bush_color, 1.0 + rng.randf_range(-0.12, 0.12), config), Vector3.ZERO)
	leaves.rotation.y = rng.randf() * TAU
	node.add_child(leaves)
	return node


static func _bush_shape(index: int, config: Resource) -> ArrayMesh:
	var key := [index, config.leaf_bump, config.leaf_count, config.leaf_size]
	if not _bushes.has(key):
		var rng := Wall.rng_for(Vector2i(index, 0), 35)
		var clumps: Array = []
		var count := rng.randi_range(3, 4)
		var start := rng.randf() * TAU
		for i in count:
			var radius := rng.randf_range(0.18, 0.27)
			var around := Vector2.from_angle(start + TAU * i / count) * rng.randf_range(0.08, 0.2)
			clumps.append({"at": Vector3(around.x, radius * 0.75, around.y), "radius": radius, "squash": 0.85})
		_bushes[key] = Clumps.build(clumps, rng, config.leaf_bump, roundi(config.leaf_count * 0.5), config.leaf_size * 0.8)
	return _bushes[key]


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
