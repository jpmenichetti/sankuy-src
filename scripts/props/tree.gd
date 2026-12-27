extends RefCounted
## A tree built from a trunk and a crown, seeded by its cell so a rebuilt map
## looks the same. Five kinds, written in the map as:
##   T  an ordinary tree      Y  a tall, narrow tree
##   y  a young tree          X  a dry tree: grey, bare, with a few branches
##   Q  an old dry tree with a trunk as wide as a deer
## Every tree stands a little off the middle of its tile, with its own height,
## width, turn, lean and green. Its collider (and sight blocker) is its trunk,
## wherever the trunk stands. The crown can fade (see fadeable.gd) and sways.

const Wall := preload("res://scripts/props/ancient_wall.gd")
const Clumps := preload("res://scripts/props/clump_mesh.gd")
const Fade := preload("res://scripts/props/fadeable.gd")
const CROWN_SHADER := preload("res://scripts/props/tree_crown.gdshader")
const BARK_TEXTURE := "res://assets/textures/bark.png"
const LEAVES_TEXTURE := "res://assets/textures/leaves.png"
const KINDS := ["T", "Y", "y", "X", "Q"]

# Crown shapes and bark materials, built once and shared by every tree.
static var _crowns := {}
static var _barks := {}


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
		"Q":
			kind_height = config.thick_tree_height_scale
			kind_width = config.thick_tree_scale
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
static func build(root: Node3D, cell: Vector2i, kind: String, min_height: float, layers: int, config: Resource) -> StaticBody3D:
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

	var rng := Wall.rng_for(cell, 62)
	var dry := kind in ["X", "Q"]
	var bark := _bark(config.dry_tree_color if dry else config.trunk_color, config)
	# The trunk stands straight over its collider up to the sight height and
	# only bends above it.
	var fork_height := height * (0.62 if dry else float(config.trunk_height_share) * 0.8)
	var straight := Vector3(0.0, minf(min_height - 0.1, fork_height * 0.75), 0.0)
	var fork := Vector3(rng.randf_range(0.07, 0.15) * (1.0 if rng.randf() < 0.5 else -1.0), fork_height, rng.randf_range(-0.1, 0.1))
	var bottom: float = config.trunk_bottom_radius * width
	var top: float = config.trunk_top_radius * width
	_add_limb(visual, "Trunk", Vector3.ZERO, straight, bottom, top, bark)
	_add_limb(visual, "Trunk", straight, fork, top, top * 0.8, bark)
	if dry:
		_add_dry_branches(visual, rng, fork, height, width, bark)
		return body

	var variant := crown_variant(kind, rng.randi_range(0, maxi(config.tree_crown_variants, 1) - 1), config)
	var mesh: ArrayMesh = variant["mesh"]
	var bounds := mesh.get_aabb()
	# The crown sits on the fork, its top at about the tree's height.
	var middle := Vector3(fork.x, maxf(height - bounds.end.y * width * 0.7, fork.y), fork.z)
	for tip: Vector3 in variant["branches"]:
		_add_limb(visual, "Branch", fork, fork.lerp(middle + tip * width, 0.8), 0.06 * width, 0.025 * width, bark)
	var crown_node := MeshInstance3D.new()
	crown_node.name = "Crown"
	crown_node.mesh = mesh
	crown_node.position = middle
	crown_node.scale = Vector3.ONE * width
	crown_node.material_override = leaf_material(config.crown_color, spec["green"], config)
	visual.add_child(crown_node)
	crown_node.set_meta("fade_material", crown_node.material_override)
	# The box the fade test uses: the whole crown however it is turned, with
	# room for the lean and the sway.
	var reach: float = variant["reach"] * width + Vector2(middle.x, middle.z).length() + height * deg_to_rad(config.tree_lean_degrees) + config.tree_sway
	Fade.register(crown_node, AABB(
		Vector3(spot.x - reach, middle.y + bounds.position.y * width - 0.05, spot.y - reach),
		Vector3(reach * 2.0, bounds.size.y * width + 0.1, reach * 2.0)))
	return body


## One of the few crown shapes of a kind: {mesh, branches (ends, from the
## crown's middle), reach (the farthest it goes from the middle, sideways)}.
static func crown_variant(kind: String, index: int, config: Resource) -> Dictionary:
	var key := [kind, index, config.broad_crown_radius, config.tree_radius, config.leaf_bump, config.leaf_count, config.leaf_size]
	if _crowns.has(key):
		return _crowns[key]
	var rng := Wall.rng_for(Vector2i(index, KINDS.find(kind)), 63)
	var clumps: Array = []
	var branches: Array = []
	match kind:
		"Y":
			_stacked_clumps(clumps, rng, config.tree_radius)
		"y":
			_tuft_clumps(clumps, branches, rng, config.tree_radius)
		_:
			_broad_clumps(clumps, branches, rng, config.broad_crown_radius)
	var mesh := Clumps.build(clumps, rng, config.leaf_bump, config.leaf_count, config.leaf_size)
	var reach := 0.0
	for vertex: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		reach = maxf(reach, Vector2(vertex.x, vertex.z).length())
	_crowns[key] = {"mesh": mesh, "branches": branches, "reach": reach}
	return _crowns[key]


## Broad and lopsided: a middle clump with 4 to 6 uneven ones around it.
static func _broad_clumps(clumps: Array, branches: Array, rng: RandomNumberGenerator, reach: float) -> void:
	clumps.append({"at": Vector3.ZERO, "radius": reach * 0.66, "squash": 0.82})
	var count := rng.randi_range(4, 6)
	var start := rng.randf() * TAU
	for i in count:
		var turn := start + TAU * i / count + rng.randf_range(-0.3, 0.3)
		var out := reach * rng.randf_range(0.55, 0.85)
		var at := Vector3(cos(turn) * out, rng.randf_range(-0.32, 0.2) * reach, sin(turn) * out)
		clumps.append({"at": at, "radius": reach * rng.randf_range(0.34, 0.54), "squash": 0.8})
		if i < 3:
			branches.append(at)


## Tall and narrow: flat layers stacked, smaller toward the top.
static func _stacked_clumps(clumps: Array, rng: RandomNumberGenerator, radius: float) -> void:
	var layers := rng.randi_range(4, 5)
	for i in layers:
		var share := float(i) / (layers - 1)
		var size := radius * lerpf(1.05, 0.55, share) * rng.randf_range(0.9, 1.1)
		var at := Vector3(rng.randf_range(-0.09, 0.09), (share - 0.5) * radius * 3.4, rng.randf_range(-0.09, 0.09))
		clumps.append({"at": at, "radius": size, "squash": 0.55})


## Young: one tuft, sometimes a second smaller one to the side.
static func _tuft_clumps(clumps: Array, branches: Array, rng: RandomNumberGenerator, radius: float) -> void:
	clumps.append({"at": Vector3.ZERO, "radius": radius * rng.randf_range(0.8, 0.95), "squash": 0.85})
	if rng.randf() < 0.6:
		var turn := rng.randf() * TAU
		var at := Vector3(cos(turn) * radius, rng.randf_range(-0.7, -0.3) * radius, sin(turn) * radius)
		clumps.append({"at": at, "radius": radius * rng.randf_range(0.45, 0.6), "squash": 0.8})
		branches.append(at)


static func _bark(color: Color, config: Resource) -> StandardMaterial3D:
	var key := [color, config.texture_tiling]
	if not _barks.has(key):
		_barks[key] = _material(color, BARK_TEXTURE, config.texture_tiling * 2.0)
	return _barks[key]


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


## Swaying leaves in `color`, lighter or darker by `green`. Bushes use it too.
static func leaf_material(color: Color, green: float, config: Resource) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = CROWN_SHADER
	m.set_shader_parameter("tint", Color(color.r * green, color.g * green, color.b * green))
	m.set_shader_parameter("has_picture", ResourceLoader.exists(LEAVES_TEXTURE))
	if ResourceLoader.exists(LEAVES_TEXTURE):
		m.set_shader_parameter("leaves", load(LEAVES_TEXTURE))
	m.set_shader_parameter("tiling", 1.0 / maxf(config.texture_tiling * 2.0, 0.1))
	m.set_shader_parameter("sway", config.tree_sway)
	m.set_shader_parameter("sway_speed", config.tree_sway_speed)
	return m


## The bare top of a dry tree: the trunk going on, with a few crooked branches.
static func _add_dry_branches(visual: Node3D, rng: RandomNumberGenerator, fork: Vector3, height: float, width: float, material: Material) -> void:
	_add_limb(visual, "Branch", fork, Vector3(fork.x * 0.4, height, fork.z * 0.4), 0.07 * width, 0.015, material)
	var start := rng.randf() * TAU
	var count := rng.randi_range(3, 4)
	for i in count:
		var turn := start + TAU * i / count + rng.randf_range(-0.4, 0.4)
		var from := Vector3(0.0, height * rng.randf_range(0.4, 0.75), 0.0).lerp(fork, 0.5)
		var elbow := from + Vector3(cos(turn), rng.randf_range(0.5, 1.1), sin(turn)) * 0.2 * width
		var end := elbow + Vector3(cos(turn + 0.6), rng.randf_range(0.8, 1.6), sin(turn + 0.6)) * 0.13 * width
		_add_limb(visual, "Branch", from, elbow, 0.04 * width, 0.025 * width, material)
		_add_limb(visual, "Branch", elbow, end, 0.025 * width, 0.008, material)
