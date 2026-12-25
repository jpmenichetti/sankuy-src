extends RefCounted
## The fallen slabs that block the ruins' stairs: pieces of different sizes,
## each tipped a little, piled on a cell. Used for the cells that fall at
## runtime and for the blocked stairs when the ruins are built after the fall.

const Wall := preload("res://scripts/props/ancient_wall.gd")


## One entry per slab for `cell`: {size, offset, tilt, shade}. The same cell
## always gives the same slabs, and cells differ from each other.
static func slab_specs(cell: Vector2i, config: Resource) -> Array[Dictionary]:
	var rng := Wall.rng_for(cell, 4177)
	var out: Array[Dictionary] = []
	var count := rng.randi_range(2, 4)
	for i in count:
		var width := rng.randf_range(0.3, 0.9)
		var depth := rng.randf_range(0.3, 0.9)
		var height := rng.randf_range(0.25, 0.7) * (1.0 + float(i) * 0.4)
		out.append({
			"size": Vector3(width, height, depth),
			"offset": Vector2(rng.randf_range(-0.2, 0.2), rng.randf_range(-0.2, 0.2)),
			"tilt": Vector3(rng.randf_range(-0.25, 0.25), rng.randf() * PI, rng.randf_range(-0.25, 0.25)),
			"shade": rng.randf_range(-0.08, 0.08),
		})
	return out


## The look of the pile on `cell`, with its feet at y = 0 and `height` tall at
## the highest (so it fills the sight line). The node is centred on the cell.
static func make_visual(cell: Vector2i, height: float, config: Resource) -> Node3D:
	var node := Node3D.new()
	node.name = "Blockage"
	var specs := slab_specs(cell, config)
	var stack := 0.0
	for spec in specs:
		var size: Vector3 = spec["size"]
		var material := StandardMaterial3D.new()
		material.albedo_color = config.rock_color.lightened(spec["shade"]) if spec["shade"] > 0.0 else config.rock_color.darkened(-spec["shade"])
		material.roughness = 1.0
		var mesh := BoxMesh.new()
		mesh.size = size
		var slab := MeshInstance3D.new()
		slab.mesh = mesh
		slab.material_override = material
		slab.position = Vector3(spec["offset"].x, size.y / 2.0 + stack, spec["offset"].y)
		slab.rotation = spec["tilt"]
		node.add_child(slab)
		stack += size.y * 0.55
	# A tall back slab so the pile reaches the sight height.
	var back := MeshInstance3D.new()
	var back_mesh := BoxMesh.new()
	back_mesh.size = Vector3(0.9, height, 0.45)
	back.mesh = back_mesh
	back.material_override = node.get_child(0).material_override
	back.position = Vector3(0.0, height / 2.0, -0.2)
	node.add_child(back)
	return node
