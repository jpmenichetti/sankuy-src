extends RefCounted
## The look of an old wall tile: four blocks of uneven height, now and then
## one with a broken corner, and rubble at the foot. Everything is seeded by
## the cell, so a rebuilt map looks the same. Only the picture is built here;
## the collider stays the plain full-height box, so walking and sight do not
## change.

const SERPENT_PICTURE := "res://assets/ui/serpent_carving.png"
const VINES_PICTURE := "res://assets/ui/vines.png"
const ROOTS_PICTURE := "res://assets/ui/roots.png"


static func rng_for(cell: Vector2i, salt: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = cell.x * 7919 + cell.y * 104729 + salt * 1299709
	return rng


## Three versions of `base` a little lighter and darker, so blocks differ.
static func tinted(base: StandardMaterial3D, range_share: float) -> Array[StandardMaterial3D]:
	var out: Array[StandardMaterial3D] = []
	for factor in [1.0 - range_share, 1.0, 1.0 + range_share]:
		var m := base.duplicate() as StandardMaterial3D
		m.albedo_color = Color(base.albedo_color.r * factor, base.albedo_color.g * factor, base.albedo_color.b * factor, 1.0)
		out.append(m)
	return out


## The block heights of a tile: four values, each at most `height`. Public so
## tests can check that the same cell always gives the same blocks.
static func block_heights(cell: Vector2i, height: float, config: Resource) -> Array[float]:
	var rng := rng_for(cell, 1)
	var out: Array[float] = []
	for i in 4:
		out.append(height * lerpf(config.ruin_block_min_share, 1.0, rng.randf()))
	if rng.randf() < config.ruin_missing_corner_chance:
		out[rng.randi_range(0, 3)] = height * 0.25
	return out


## The picture of the tile's blocks and rubble. `toward` is the direction of
## an open floor neighbour (or Vector2i.ZERO), where the rubble lies. No block is
## lower than `lowest` tiles.
static func make_visual(cell: Vector2i, height: float, config: Resource, materials: Array[StandardMaterial3D], toward: Vector2i, lowest := 0.0) -> Node3D:
	var root := Node3D.new()
	root.name = "Worn"
	var heights := block_heights(cell, height, config)
	var rng := rng_for(cell, 2)
	for i in 4:
		var ix := i % 2
		var iy := i / 2
		var h: float = maxf(heights[i], lowest)
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.5, h, 0.5)
		var block := MeshInstance3D.new()
		block.mesh = mesh
		block.material_override = materials[rng.randi_range(0, materials.size() - 1)]
		block.position = Vector3(-0.25 + ix * 0.5, h / 2.0 - height / 2.0, -0.25 + iy * 0.5)
		root.add_child(block)
	if toward != Vector2i.ZERO and rng.randf() < config.ruin_rubble_chance:
		for k in rng.randi_range(1, 3):
			var size := rng.randf_range(0.1, 0.24)
			var chunk := BoxMesh.new()
			chunk.size = Vector3(size, size * 0.7, size)
			var piece := MeshInstance3D.new()
			piece.mesh = chunk
			piece.material_override = materials[rng.randi_range(0, materials.size() - 1)]
			var along := rng.randf_range(-0.35, 0.35)
			var out := rng.randf_range(0.55, 0.8)
			var side := Vector3(toward.x, 0, toward.y) * out + Vector3(toward.y, 0, toward.x).abs() * along
			piece.position = Vector3(side.x, size * 0.35 - height / 2.0, side.z)
			piece.rotation.y = rng.randf_range(0.0, PI)
			root.add_child(piece)
	return root
