extends Node3D
## Small things on the grass: flat pebbles, clover and leaves, and upright
## tufts and flowers that sway and lean away from Ulun. They come in small
## groups with plain ground between, seeded by cell, and never on paths, soil,
## water or anything built. Picture only.

const Wall := preload("res://scripts/props/ancient_wall.gd")
const Crops := preload("res://scripts/props/crops.gd")
const Ground := preload("res://scripts/props/ground.gd")
const PICTURES := "res://assets/ui"
const GROUP := "ground_details"
const FLAT := ["pebbles_a", "pebbles_b", "clover", "leaves"]
const UPRIGHT := ["tuft_green", "tuft_dry", "flower_white", "flower_violet"]
## Tiles that are open grass.
const GRASS := [".", "N"]
## Tiles with a tree, where leaves fall.
const TREES := ["T", "Y", "y"]
## Height above the floor of the flat pictures.
const FLAT_HEIGHT := 0.02
## Share of an imported picture left empty under the object.
const PICTURE_PADDING := 16.0 / 256.0

var _materials: Array[ShaderMaterial] = []


## The details on `cell`: [{kind, at (x, z), size, turn}], or none. The same
## cell always gives the same ones. `about` says what the place is like:
## `density` (a share of the usual amount), `dry` (0 to 1) and `flowers` (1 is
## the usual).
static func details_for(cell: Vector2i, tile: String, config: Resource, about: Dictionary = {}) -> Array:
	var under_tree := tile in TREES
	if not (tile in GRASS or under_tree):
		return []
	var rng := Wall.rng_for(cell, 80)
	var density: float = about.get("density", 1.0)
	var chance: float = config.leaves_under_trees_chance if under_tree else config.detail_group_chance
	if rng.randf() >= chance * density:
		return []
	var out: Array = []
	var middle := Vector2(cell) + Vector2(rng.randf_range(0.3, 0.7), rng.randf_range(0.3, 0.7))
	var kind := "leaves" if under_tree else _pick(rng, about, config)
	for i in rng.randi_range(config.details_per_group_min, config.details_per_group_max):
		var base: float = config.flat_detail_size if kind in FLAT else config.upright_detail_size
		out.append({
			"kind": kind,
			"at": middle + Vector2(rng.randf_range(-0.3, 0.3), rng.randf_range(-0.3, 0.3)),
			"size": base * rng.randf_range(0.75, 1.2),
			"turn": rng.randf() * TAU,
		})
	return out


## Which kind of detail grows: more dry tufts and pebbles on dry ground, more
## green on the rest, and flowers as the map says.
static func _pick(rng: RandomNumberGenerator, about: Dictionary, config: Resource) -> String:
	var dry: float = about.get("dry", 0.0)
	var flowers: float = about.get("flowers", 1.0)
	# The order matters: the seeded pick walks it.
	var weights := {
		"pebbles_a": config.pebble_weight + dry, "pebbles_b": config.pebble_weight + dry,
		"clover": 0.0 if about.get("dead", false) else config.clover_weight * (1.0 - dry * 0.8), "leaves": 0.0 if about.get("dead", false) else config.loose_leaves_weight,
		"tuft_green": config.green_tuft_weight * (1.0 - dry), "tuft_dry": config.dry_tuft_weight + config.dry_tuft_dry_gain * dry,
		"flower_white": config.flower_weight * flowers * (1.0 - dry * 0.8), "flower_violet": config.flower_weight * flowers * (1.0 - dry * 0.8),
	}
	var total := 0.0
	for kind: String in weights:
		total += weights[kind]
	var at := rng.randf() * total
	for kind: String in weights:
		at -= weights[kind]
		if at <= 0.0:
			return kind
	return "pebbles_a"


## What the place at `cell` is like for details_for: fewer and drier toward the
## old stones, none on bare earth, fewer where deer are fought.
static func about_cell(cell: Vector2i, grid: RefCounted, companion: RefCounted, worn: Array, config: Resource) -> Dictionary:
	var point := Vector2(cell) + Vector2(0.5, 0.5)
	var density: float = Ground.calm_share(grid, config)
	for patch: Dictionary in worn:
		if point.distance_to(patch["at"]) < patch["radius"] * 0.75:
			density = 0.0
	for spot in Ground.green_spots(companion) if companion != null else []:
		if point.distance_to(spot) < ConfigStore.rest.green_radius_tiles:
			density = 0.0 # It has its own plants.
	var dry: float = companion.ground["dryness"] if companion != null else 0.0
	var flowers: float = companion.ground["flowers"] if companion != null else 1.0
	if companion != null and not companion.grey_ground.is_empty():
		var grey: Dictionary = companion.grey_ground
		var distance: float = Ground.grey_distance(point, grey)
		var share := smoothstep(grey["radius"], grey["radius"] + grey["falloff"] + config.grey_dry_reach_tiles, distance)
		var is_area: bool = grey["half"] != Vector2.ZERO
		density *= maxf(share, config.grey_detail_share) if is_area else share
		dry = minf(dry + (1.0 - share), 1.0)
		if is_area and share < 0.5:
			return {"density": density, "dry": dry, "flowers": 0.0, "dead": true}
	return {"density": density, "dry": dry, "flowers": flowers}


## The plants of a patch that is still green, in a loose ring around the stone.
static func green_details(spot: Vector2, rest: Resource, config: Resource) -> Array:
	var rng := Wall.rng_for(Vector2i(spot.floor()), 71)
	var out: Array = []
	for i in rest.green_plants:
		var kind: String = ["tuft_green", "tuft_green", "clover"][i % 3]
		var base: float = config.flat_detail_size if kind in FLAT else config.upright_detail_size
		out.append({
			"kind": kind,
			"at": spot + Vector2.from_angle(TAU * (i + rng.randf() * 0.9) / rest.green_plants) * rng.randf_range(0.75, rest.green_radius_tiles * 0.8),
			"size": base * rng.randf_range(0.7, 1.1),
			"turn": rng.randf() * TAU,
		})
	return out


static func build(root: Node3D, grid: RefCounted, overrides: Dictionary, companion: RefCounted, level: Resource, config: Resource) -> Node3D:
	var node: Node3D = (load("res://scripts/props/ground_details.gd") as GDScript).new()
	node.name = "GroundDetails"
	node.add_to_group(GROUP)
	root.add_child(node)
	var worn := Ground.worn_patches(grid, overrides, companion, config)
	var by_kind := {}
	for r in grid.height:
		for c in grid.width:
			var cell := Vector2i(c, r)
			var tile: String = overrides.get(cell, grid.tile_at(c, r))
			if not (tile in GRASS or tile in TREES):
				continue
			for detail in details_for(cell, tile, config, about_cell(cell, grid, companion, worn, config)):
				if not by_kind.has(detail["kind"]):
					by_kind[detail["kind"]] = []
				by_kind[detail["kind"]].append(detail)
	for spot in Ground.green_spots(companion) if companion != null else []:
		for detail in green_details(spot, ConfigStore.rest, config):
			by_kind.get_or_add(detail["kind"], []).append(detail)
	for kind in by_kind:
		node._add_batch(kind, by_kind[kind], level)
	return node


## Tells the upright plants where Ulun stands so they lean away.
func update(ulun_at: Vector3) -> void:
	for material in _materials:
		material.set_shader_parameter("ulun", ulun_at)


func _add_batch(kind: String, details: Array, level: Resource) -> void:
	var upright := kind in UPRIGHT
	var path := "%s/ground_%s.png" % [PICTURES, kind]
	var picture: Texture2D = _smoothed(load(path)) if ResourceLoader.exists(path) else _placeholder(kind)
	var quad: PrimitiveMesh
	if upright:
		var card := QuadMesh.new()
		card.size = Vector2.ONE
		card.center_offset = Vector3(0, 0.5 - PICTURE_PADDING, 0)
		quad = card
		var material := Crops.plant_material(level)
		material.set_shader_parameter("picture", picture)
		material.set_shader_parameter("has_picture", true)
		_materials.append(material)
		quad.material = material
	else:
		var plane := PlaneMesh.new()
		plane.size = Vector2.ONE
		quad = plane
		var material := StandardMaterial3D.new()
		material.albedo_texture = picture
		material.roughness = 1.0
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		material.alpha_scissor_threshold = 0.35
		material.vertex_color_use_as_albedo = true
		quad.material = material
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = quad
	multi.instance_count = details.size()
	for i in details.size():
		var detail: Dictionary = details[i]
		var size: float = detail["size"]
		# Upright pictures face the camera, which looks from +x, +z.
		var basis := Basis(Vector3.UP, PI / 4.0 if upright else detail["turn"]).scaled_local(Vector3.ONE * size)
		var at: Vector2 = detail["at"]
		# Later flat ones lie a hair higher, so overlaps don't flicker.
		var y := 0.0 if upright else FLAT_HEIGHT + 0.0005 * (i % 8)
		multi.set_instance_transform(i, Transform3D(basis, Vector3(at.x, y, at.y)))
		multi.set_instance_color(i, Color.WHITE)
	var instance := MultiMeshInstance3D.new()
	instance.name = kind
	instance.multimesh = multi
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


## The picture with smaller copies of itself, so it stays whole when drawn
## small instead of breaking into speckles.
static func _smoothed(texture: Texture2D) -> Texture2D:
	var image := texture.get_image()
	if image.has_mipmaps():
		return texture
	if image.is_compressed():
		image.decompress()
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


## A plain drawing used until the picture for `kind` arrives.
static func _placeholder(kind: String) -> Texture2D:
	var side := 64
	var image := Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
	var stone := Color(0.72, 0.63, 0.5)
	var leaf := Color(0.36, 0.52, 0.24)
	var brown := Color(0.55, 0.42, 0.24)
	# Each dot: x, y, half width, half height (0 to 1, y down), color.
	var dots := {
		"pebbles_a": [[0.3, 0.4, 0.11, 0.09, stone], [0.6, 0.3, 0.07, 0.06, stone], [0.65, 0.65, 0.13, 0.1, stone], [0.35, 0.72, 0.06, 0.05, stone]],
		"pebbles_b": [[0.48, 0.48, 0.22, 0.17, stone], [0.77, 0.62, 0.08, 0.07, stone], [0.74, 0.4, 0.05, 0.05, stone]],
		"clover": [[0.35, 0.35, 0.13, 0.13, leaf], [0.55, 0.4, 0.12, 0.12, leaf], [0.45, 0.58, 0.14, 0.13, leaf], [0.68, 0.62, 0.11, 0.11, leaf], [0.28, 0.66, 0.1, 0.1, leaf]],
		"leaves": [[0.28, 0.3, 0.13, 0.07, brown], [0.68, 0.32, 0.07, 0.13, leaf], [0.5, 0.68, 0.14, 0.07, brown], [0.76, 0.72, 0.08, 0.06, brown]],
		"flower_white": [[0.5, 0.75, 0.03, 0.2, leaf], [0.34, 0.8, 0.03, 0.15, leaf], [0.5, 0.5, 0.11, 0.1, Color(0.96, 0.94, 0.84)], [0.34, 0.63, 0.09, 0.08, Color(0.96, 0.94, 0.84)], [0.5, 0.5, 0.03, 0.03, leaf], [0.5, 0.92, 0.22, 0.06, leaf]],
		"flower_violet": [[0.45, 0.75, 0.03, 0.2, leaf], [0.62, 0.8, 0.03, 0.15, leaf], [0.45, 0.52, 0.09, 0.11, Color(0.52, 0.48, 0.8)], [0.62, 0.64, 0.08, 0.1, Color(0.52, 0.48, 0.8)], [0.5, 0.92, 0.22, 0.06, leaf]],
		"tuft_green": [[0.5, 0.75, 0.08, 0.22, leaf], [0.34, 0.82, 0.06, 0.16, leaf], [0.66, 0.82, 0.06, 0.16, leaf]],
		"tuft_dry": [[0.5, 0.75, 0.04, 0.22, brown], [0.34, 0.82, 0.04, 0.16, brown], [0.66, 0.82, 0.04, 0.16, brown]],
	}
	for dot in dots[kind]:
		for y in side:
			for x in side:
				var p := Vector2(x + 0.5, y + 0.5) / side
				var d := Vector2((p.x - dot[0]) / dot[2], (p.y - dot[1]) / dot[3]).length()
				if d <= 1.0:
					var color: Color = dot[4]
					image.set_pixel(x, y, color.darkened(0.25) if d > 0.75 else color)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
