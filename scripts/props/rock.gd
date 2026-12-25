extends RefCounted
## A rock built from a few squashed, leaning shapes, seeded by its cell so a
## rebuilt map looks the same. Only the picture is built here; the collider is
## the plain box the level builder gives it, and the picture stays inside the
## tile. The stones of the field's ring are taller and have moss at the foot.

const Wall := preload("res://scripts/props/ancient_wall.gd")


## The size and lean of the rock in `cell`: {size, lean, turn, tint}. Public so
## tests can check that the same cell always gives the same rock.
static func look(cell: Vector2i, config: Resource) -> Dictionary:
	var rng := Wall.rng_for(cell, 5)
	return {
		"size": config.rock_size * (1.0 - rng.randf() * config.rock_size_variation),
		"lean": Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * deg_to_rad(config.rock_lean_degrees),
		"turn": rng.randf_range(-0.35, 0.35),
		"tint": 1.0 + rng.randf_range(-1.0, 1.0) * config.rock_tint_range,
	}


static func _material(color: Color, tint: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(color.r * tint, color.g * tint, color.b * tint, 1.0)
	m.roughness = 1.0
	return m


## The rock's picture, centred on the tile's middle with its base at y = 0
## relative to the returned node. `height` is the collider's height; the
## picture reaches about that high so what you see is what blocks.
static func make_visual(cell: Vector2i, height: float, config: Resource, ring: bool) -> Node3D:
	var root := Node3D.new()
	root.name = "RockLook"
	var rng := Wall.rng_for(cell, 6)
	var l := look(cell, config)
	var material := _material(config.rock_color, l["tint"])
	if ring:
		var width: float = l["size"] * 0.62
		var stone := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(width, height, width * 0.8)
		stone.mesh = box
		stone.material_override = material
		stone.position.y = height / 2.0
		stone.rotation = Vector3(l["lean"].x * 0.5, l["turn"], l["lean"].y * 0.5)
		root.add_child(stone)
		var moss := MeshInstance3D.new()
		moss.name = "Moss"
		var blob := SphereMesh.new()
		blob.radius = width * 0.75
		blob.height = 0.16
		moss.mesh = blob
		moss.material_override = _material(config.moss_color, l["tint"])
		moss.position.y = 0.04
		root.add_child(moss)
		return root
	var main := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = l["size"] * 0.42
	sphere.height = height * 1.7
	main.mesh = sphere
	main.material_override = material
	main.scale = Vector3(1.0, 1.0, 0.85)
	main.position.y = height * 0.38
	main.rotation = Vector3(l["lean"].x, l["turn"], l["lean"].y)
	root.add_child(main)
	for k in rng.randi_range(1, 2):
		var small := MeshInstance3D.new()
		var chunk := BoxMesh.new()
		var s: float = l["size"] * rng.randf_range(0.22, 0.34)
		chunk.size = Vector3(s, s * rng.randf_range(0.6, 1.0), s)
		small.mesh = chunk
		small.material_override = material
		var at: Vector2 = Vector2.from_angle(rng.randf() * TAU) * float(l["size"]) * 0.3
		small.position = Vector3(at.x, chunk.size.y / 2.0, at.y)
		small.rotation.y = rng.randf() * PI
		root.add_child(small)
	return root
