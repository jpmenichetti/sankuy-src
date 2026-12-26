extends RefCounted
## A tree built from a trunk and a crown, seeded by its cell so a rebuilt map
## looks the same. Four kinds, written in the map as:
##   T  an ordinary tree      Y  a tall, narrow tree
##   y  a young tree          X  a dry tree: grey, bare, with a few branches
## Every tree stands a little off the middle of its tile, with its own height,
## width, turn, lean and green. Its collider (and sight blocker) is its trunk,
## wherever the trunk stands. The crown can fade (see fadeable.gd) and sways.

const Wall := preload("res://scripts/props/ancient_wall.gd")
const Clumps := preload("res://scripts/props/clump_mesh.gd")
const Fade := preload("res://scripts/props/fadeable.gd")
const CROWN_SHADER := preload("res://scripts/props/tree_crown.gdshader")
const BARK_TEXTURE := "res://assets/textures/bark.png"
const LEAVES_TEXTURE := "res://assets/textures/leaves.png"
const KINDS := ["T", "Y", "y", "X"]


## How the tree on `cell` looks: {offset (x, z in tiles), height (scale),
## width (scale), turn, lean (x, z radians), green (a share around 1)}.
static func look(cell: Vector2i, kind: String, config: Resource) -> Dictionary:
	var rng := Wall.rng_for(cell, 60)
	var kind_height := 1.0
	var kind_width := 1.0
	match kind:
		"Y":
			kind_height = config.tall_tree_scale
			kind_width = 0.75
		"y":
			kind_height = config.young_tree_scale
			kind_width = 0.7
	return {
		"offset": Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * config.tree_offset_max,
		"height": kind_height * (1.0 + rng.randf_range(-1.0, 1.0) * config.tree_height_variation),
		"width": kind_width * (1.0 + rng.randf_range(-1.0, 1.0) * config.tree_width_variation),
		"turn": rng.randf() * TAU,
		"lean": Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * deg_to_rad(config.tree_lean_degrees),
		"green": 1.0 + rng.randf_range(-1.0, 1.0) * config.tree_green_variation,
	}


## Where the trunk (and so the collider) of the tree on `cell` stands, as (x, z).
static func trunk_position(cell: Vector2i, kind: String, config: Resource) -> Vector2:
	return Vector2(cell.x + 0.5, cell.y + 0.5) + look(cell, kind, config)["offset"]


static func _material(color: Color, texture_path: String, tiling: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	if texture_path != "" and ResourceLoader.exists(texture_path):
		m.albedo_color = Color.WHITE
		m.albedo_texture = load(texture_path)
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * tiling
	return m


## Builds the tree under `root`. `min_height` keeps the trunk blocker taller
## than the sight line; `layers` are the collision layers (walking and sight).
static func build(root: Node3D, cell: Vector2i, kind: String, min_height: float, layers: int, config: Resource, leafy := false) -> StaticBody3D:
	var spec := look(cell, kind, config)
	var height: float = config.tree_height * spec["height"]
	var width: float = spec["width"]
	var blocker := maxf(height, min_height)
	var trunk_radius: float = config.tree_radius * 0.5 * width
	var shape := CylinderShape3D.new()
	shape.radius = maxf(trunk_radius, 0.12)
	shape.height = blocker
	var body := StaticBody3D.new()
	body.name = "Tree"
	body.collision_layer = layers
	body.collision_mask = 0
	var spot: Vector2 = trunk_position(cell, kind, config)
	body.position = Vector3(spot.x, blocker / 2.0, spot.y)
	body.set_meta("kind", kind)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	root.add_child(body)
	var visual := Node3D.new()
	visual.name = "Look"
	visual.position.y = -blocker / 2.0
	visual.rotation = Vector3(spec["lean"].x, spec["turn"], spec["lean"].y)
	body.add_child(visual)
	var dry := kind == "X"
	if leafy and kind == "T":
		_build_broad(visual, cell, spot, height, width, spec, config)
		return body
	var trunk_color: Color = config.dry_tree_color if dry else config.trunk_color
	var trunk := CylinderMesh.new()
	trunk.top_radius = config.trunk_top_radius * width
	trunk.bottom_radius = config.trunk_bottom_radius * width
	trunk.height = height * (1.0 if dry else config.trunk_height_share)
	trunk.material = _material(trunk_color, BARK_TEXTURE, config.texture_tiling * 2.0)
	var trunk_node := MeshInstance3D.new()
	trunk_node.name = "Trunk"
	trunk_node.mesh = trunk
	trunk_node.position.y = trunk.height / 2.0
	visual.add_child(trunk_node)
	if dry:
		_add_branches(visual, cell, height, width, trunk.material)
		return body
	var crown := SphereMesh.new()
	crown.radius = config.tree_radius * width
	crown.height = crown.radius * (3.2 if kind == "Y" else 1.6)
	var crown_node := MeshInstance3D.new()
	crown_node.name = "Crown"
	crown_node.mesh = crown
	crown_node.position.y = height - crown.height / 2.0
	crown_node.material_override = _crown_material(spec["green"], config)
	visual.add_child(crown_node)
	crown_node.set_meta("fade_material", crown_node.material_override)
	var reach := crown.radius + 0.1
	Fade.register(crown_node, AABB(Vector3(spot.x - reach, height - crown.height, spot.y - reach), Vector3(reach * 2.0, crown.height + 0.1, reach * 2.0)))
	return body


## A broad, lopsided tree: a bent trunk with branches into 4 to 7 uneven leaf
## clumps, merged into one crown.
static func _build_broad(visual: Node3D, cell: Vector2i, spot: Vector2, height: float, width: float, spec: Dictionary, config: Resource) -> void:
	var rng := Wall.rng_for(cell, 62)
	var bark := _material(config.trunk_color, BARK_TEXTURE, config.texture_tiling * 2.0)
	var reach: float = config.broad_crown_radius * width
	var fork := Vector3(rng.randf_range(-0.1, 0.1), height * 0.55, rng.randf_range(-0.1, 0.1))
	var knee := Vector3(rng.randf_range(0.06, 0.12) * signf(rng.randf() - 0.5), height * 0.28, rng.randf_range(-0.06, 0.06))
	_add_limb(visual, "Trunk", Vector3.ZERO, knee, config.trunk_bottom_radius * width, config.trunk_top_radius * width, bark)
	_add_limb(visual, "Trunk", knee, fork, config.trunk_top_radius * width, config.trunk_top_radius * width * 0.8, bark)
	var middle := Vector3(fork.x, height + reach * 0.15, fork.z)
	var clumps: Array = [{"at": middle, "radius": reach * 0.66, "squash": 0.82}]
	var count := rng.randi_range(4, 6)
	var start := rng.randf() * TAU
	for i in count:
		var turn := start + TAU * i / count + rng.randf_range(-0.3, 0.3)
		var out := reach * rng.randf_range(0.55, 0.85)
		var at := middle + Vector3(cos(turn) * out, rng.randf_range(-0.32, 0.2) * reach, sin(turn) * out)
		clumps.append({"at": at, "radius": reach * rng.randf_range(0.34, 0.54), "squash": 0.8})
		if i < 3:
			_add_limb(visual, "Branch", fork, fork.lerp(at, 0.8), 0.06 * width, 0.025 * width, bark)
	# The mesh is centred on the crown so the sway grows from its middle.
	for clump in clumps:
		clump["at"] -= middle
	var mesh := Clumps.build(clumps, rng, config.leaf_bump, config.leaf_count, config.leaf_size)
	var crown_node := MeshInstance3D.new()
	crown_node.name = "Crown"
	crown_node.mesh = mesh
	crown_node.position = middle
	crown_node.material_override = _crown_material(spec["green"], config)
	visual.add_child(crown_node)
	crown_node.set_meta("fade_material", crown_node.material_override)
	var bounds := mesh.get_aabb()
	var half := maxf(maxf(-bounds.position.x, bounds.end.x), maxf(-bounds.position.z, bounds.end.z)) + 0.1
	Fade.register(crown_node, AABB(Vector3(spot.x - half, middle.y + bounds.position.y, spot.y - half), Vector3(half * 2.0, bounds.size.y + 0.1, half * 2.0)))


static func _add_limb(visual: Node3D, limb_name: String, from: Vector3, to: Vector3, bottom: float, top: float, material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = from.distance_to(to) + top
	mesh.radial_segments = 8
	mesh.material = material
	var node := MeshInstance3D.new()
	node.name = limb_name
	node.mesh = mesh
	var up := (to - from).normalized()
	var side := up.cross(Vector3.FORWARD).normalized()
	node.transform = Transform3D(Basis(side, up, side.cross(up)), (from + to) / 2.0)
	visual.add_child(node)


static func _crown_material(green: float, config: Resource) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = CROWN_SHADER
	var color: Color = config.crown_color
	m.set_shader_parameter("tint", Color(color.r * green, color.g * green, color.b * green))
	m.set_shader_parameter("has_picture", ResourceLoader.exists(LEAVES_TEXTURE))
	if ResourceLoader.exists(LEAVES_TEXTURE):
		m.set_shader_parameter("leaves", load(LEAVES_TEXTURE))
	m.set_shader_parameter("tiling", 1.0 / maxf(config.texture_tiling * 2.0, 0.1))
	m.set_shader_parameter("sway", config.tree_sway)
	m.set_shader_parameter("sway_speed", config.tree_sway_speed)
	return m


static func _add_branches(visual: Node3D, cell: Vector2i, height: float, width: float, material: Material) -> void:
	var rng := Wall.rng_for(cell, 61)
	for i in rng.randi_range(2, 4):
		var branch := CylinderMesh.new()
		branch.top_radius = 0.01
		branch.bottom_radius = 0.035 * width
		branch.height = rng.randf_range(0.3, 0.5)
		branch.material = material
		var node := MeshInstance3D.new()
		node.name = "Branch"
		node.mesh = branch
		node.position.y = height * rng.randf_range(0.55, 0.9)
		node.rotation = Vector3(rng.randf_range(-0.9, 0.9), rng.randf() * TAU, rng.randf_range(0.6, 1.1))
		visual.add_child(node)
