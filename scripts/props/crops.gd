extends Node3D
## The crop rows of a map: raised soil ridges and, on them, upright plants.
## Beans or squash (chosen by area in the map's companion file), each healthy
## (green, shading to yellowish toward the grey rows) or ash grey. A grey plant
## Ulun walks into breaks up into flakes from the top down and leaves a smudge.
## Everything is seeded by cell, so a rebuilt map looks the same.

const Wall := preload("res://scripts/props/ancient_wall.gd")
const PLANT_SHADER := preload("res://scripts/props/crop_plants.gdshader")
const PICTURE_DIR := "res://assets/ui"
const GROUP := "crops"
const SOIL_TEXTURE := "res://assets/textures/soil.png"
const Ground := preload("res://scripts/props/ground.gd")
const Effects := preload("res://scripts/props/effects.gd")

## Told when Ulun crumbles a grey plant: the spot (x, y, z) where it stood.
signal ashed(at: Vector3)

var _level: Resource

var _materials: Array[ShaderMaterial] = []
# Grey plants: { "multi", "index", "at", "size", "color", "gone", "broken" (0 to 1) }.
var _grey_plants: Array[Dictionary] = []
var _touch_radius := 0.35


## Where the plants of the crop tile on `cell` stand, as (x, z) in tiles:
## two or three, on the tile's two ridges, with seeded gaps and wobble.
static func plants_for(cell: Vector2i, config: Resource) -> Array[Vector2]:
	var rng := Wall.rng_for(cell, 80)
	var low: int = mini(config.crop_plants_min, config.crop_plants_max)
	var high: int = maxi(config.crop_plants_min, config.crop_plants_max)
	var count := rng.randi_range(low, high)
	var spots: Array[Vector2] = []
	var slots := [Vector2(0.2, 0.27), Vector2(0.7, 0.27), Vector2(0.45, 0.73), Vector2(0.9, 0.73), Vector2(0.1, 0.73), Vector2(0.55, 0.27)]
	for i in range(slots.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var kept: Vector2 = slots[i]
		slots[i] = slots[j]
		slots[j] = kept
	for i in mini(count, slots.size()):
		var spot: Vector2 = slots[i] + Vector2(rng.randf_range(-0.07, 0.07), rng.randf_range(-0.03, 0.03))
		spots.append(Vector2(cell.x + spot.x, cell.y + spot.y))
	return spots


## How healthy the crop on a green tile is: 1 far from every grey tile, falling
## to 0 beside one. A grey tile is 0.
static func health(cell: Vector2i, grey_cells: Array, config: Resource) -> float:
	if grey_cells.has(cell):
		return 0.0
	var nearest := INF
	for other: Vector2i in grey_cells:
		nearest = minf(nearest, Vector2(cell - other).length())
	if nearest == INF:
		return 1.0
	return clampf((nearest - 1.0) / maxf(config.crop_fade_tiles, 0.1), 0.0, 1.0)


## The tint a plant of that health gets: white when healthy, yellowish as it
## fails. (A grey plant has its own grey picture, so it is not tinted.)
static func tint(health_value: float, config: Resource) -> Color:
	return (config.crop_yellow_color as Color).lerp(Color.WHITE, health_value)


static func picture_path(kind: String, grey: bool, dir: String = PICTURE_DIR) -> String:
	return "%s/crop_%s_%s.png" % [dir, kind, "grey" if grey else "green"]


## Builds the crop rows for `cells` ({ cell: { "grey": bool, "kind": "beans" } })
## under `root`. `pictures_dir` is where the plant pictures live; a missing
## picture draws a flat-colored stand-in.
static func build(root: Node3D, cells: Dictionary, level: Resource, pictures_dir: String = PICTURE_DIR) -> Node3D:
	var crops: Node3D = (load("res://scripts/props/crops.gd") as GDScript).new()
	crops.name = "Crops"
	crops._touch_radius = level.crop_touch_radius
	crops._level = level
	crops.add_to_group(GROUP)
	root.add_child(crops)
	var grey_cells: Array = []
	for cell: Vector2i in cells:
		if cells[cell]["grey"]:
			grey_cells.append(cell)
	crops._add_ridges(cells, level)
	# One batch of plants for each kind and state.
	var batches := {}
	for cell: Vector2i in cells:
		var info: Dictionary = cells[cell]
		var key: String = "%s_%s" % [info["kind"], "grey" if info["grey"] else "green"]
		if not batches.has(key):
			batches[key] = {"kind": info["kind"], "grey": info["grey"], "plants": []}
		var color := Color.WHITE if info["grey"] else tint(health(cell, grey_cells, level), level)
		var rng := Wall.rng_for(cell, 81)
		for spot in plants_for(cell, level):
			var size: float = level.crop_plant_size * rng.randf_range(0.85, 1.15)
			batches[key]["plants"].append({"at": spot, "size": size, "color": color})
	for key in batches:
		crops._add_batch(batches[key], level, pictures_dir)
	return crops


## How far a ridge at `z` (0 to 1 down the tile) must stop short of the field's
## end on `side` (-1 left, 1 right) to stay on the soil where the end is rounded.
static func ridge_inset(cells: Dictionary, cell: Vector2i, side: int, z: float, level: Resource, ground: Resource) -> float:
	var toward := -1 if z < 0.5 else 1
	if cells.has(cell + Vector2i(side, 0)) or cells.has(cell + Vector2i(0, toward)):
		return 0.0
	var radius: float = ground.corner_radius
	var from_edge := minf(z, 1.0 - z)
	if from_edge >= radius:
		return 0.0
	var curve := radius - sqrt(radius * radius - pow(radius - from_edge, 2.0))
	return curve + level.ridge_radius * 0.5 + ground.edge_waviness * 0.5


## A material for upright plants that sway and lean away from Ulun.
static func plant_material(level: Resource) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = PLANT_SHADER
	material.set_shader_parameter("sway", level.crop_sway)
	material.set_shader_parameter("sway_speed", level.crop_sway_speed)
	material.set_shader_parameter("push_radius", level.crop_push_radius)
	material.set_shader_parameter("push_strength", level.crop_push_strength)
	return material


func _add_ridges(cells: Dictionary, level: Resource) -> void:
	for grey in [false, true]:
		var ridges: Array[Transform3D] = []
		for cell: Vector2i in cells:
			if cells[cell]["grey"] != grey:
				continue
			var rng := Wall.rng_for(cell, 82)
			var left: bool = cells.has(cell + Vector2i.LEFT)
			var right: bool = cells.has(cell + Vector2i.RIGHT)
			for z: float in [0.27, 0.73]:
				var start := cell.x + (0.0 if left else maxf(rng.randf_range(0.08, 0.22), ridge_inset(cells, cell, -1, z, level, ConfigStore.ground)))
				var end := cell.x + 1.0 + (0.04 if right else -maxf(rng.randf_range(0.08, 0.22), ridge_inset(cells, cell, 1, z, level, ConfigStore.ground)))
				var length := end - start
				var basis := Basis(Vector3(0, 0, 1), PI / 2.0).scaled_local(Vector3(level.ridge_height / level.ridge_radius, length / (level.ridge_radius * 2.0 + 0.001), 1.0))
				ridges.append(Transform3D(basis, Vector3((start + end) / 2.0, 0.0, cell.y + z)))
		if ridges.is_empty():
			continue
		var mesh := CapsuleMesh.new()
		mesh.radius = level.ridge_radius
		mesh.height = level.ridge_radius * 2.0 + 0.001
		mesh.radial_segments = 10
		mesh.rings = 3
		var material := StandardMaterial3D.new()
		var color: Color = level.soil_color
		if grey:
			color = color.lerp(level.crop_grey_color, 0.45)
		material.albedo_color = color
		if ResourceLoader.exists(SOIL_TEXTURE):
			material.albedo_color = Color.WHITE.lerp(color, 0.6)
			material.albedo_texture = load(SOIL_TEXTURE)
			material.uv1_triplanar = true
			material.uv1_world_triplanar = true
			material.uv1_scale = Vector3.ONE * level.texture_tiling
		material.roughness = 1.0
		mesh.material = material
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = mesh
		multi.instance_count = ridges.size()
		for i in ridges.size():
			multi.set_instance_transform(i, ridges[i])
		var node := MultiMeshInstance3D.new()
		node.name = "GreyRidges" if grey else "Ridges"
		node.multimesh = multi
		add_child(node)


func _add_batch(batch: Dictionary, level: Resource, pictures_dir: String) -> void:
	var plants: Array = batch["plants"]
	var path := picture_path(batch["kind"], batch["grey"], pictures_dir)
	var material := plant_material(level)
	if ResourceLoader.exists(path):
		material.set_shader_parameter("picture", load(path))
		material.set_shader_parameter("has_picture", true)
	else:
		var stand_in: Color = level.crop_grey_color if batch["grey"] else level.crop_green_color
		material.set_shader_parameter("stand_in", stand_in)
	_materials.append(material)
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	quad.center_offset = Vector3(0, 0.5, 0)
	quad.material = material
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	# How broken up each plant is.
	multi.use_custom_data = true
	multi.mesh = quad
	multi.instance_count = plants.size()
	for i in plants.size():
		var plant: Dictionary = plants[i]
		var at: Vector2 = plant["at"]
		# The quad faces +z; turn it toward the camera, which looks from +x, +z.
		var basis := Basis(Vector3.UP, PI / 4.0).scaled_local(Vector3(plant["size"], plant["size"], plant["size"]))
		multi.set_instance_transform(i, Transform3D(basis, Vector3(at.x, 0.02, at.y)))
		multi.set_instance_color(i, plant["color"])
		if batch["grey"]:
			_grey_plants.append({"multi": multi, "index": i, "at": at, "size": plant["size"], "color": plant["color"], "gone": false, "broken": 0.0})
	var node := MultiMeshInstance3D.new()
	node.name = "%s_%s" % [batch["kind"], "grey" if batch["grey"] else "green"]
	node.multimesh = multi
	add_child(node)


## Tells the plants where Ulun stands so they lean away, starts breaking up any
## grey plant he walks into and moves the ones already breaking on by `delta`
## seconds. Returns the spots of the plants touched just now.
func update(ulun_at: Vector3, delta := 0.0) -> Array[Vector3]:
	for material in _materials:
		material.set_shader_parameter("ulun", ulun_at)
	var crumbled: Array[Vector3] = []
	for plant in _grey_plants:
		var multi: MultiMesh = plant["multi"]
		if plant["gone"]:
			if plant["broken"] < 1.0:
				plant["broken"] = minf(plant["broken"] + delta / maxf(_level.crumble_seconds, 0.01), 1.0)
				multi.set_instance_custom_data(plant["index"], Color(plant["broken"], 0, 0, 0))
				if plant["broken"] >= 1.0:
					var color: Color = plant["color"]
					color.a = 0.0
					multi.set_instance_color(plant["index"], color)
			continue
		var at: Vector2 = plant["at"]
		if Vector2(ulun_at.x, ulun_at.z).distance_to(at) <= _touch_radius:
			plant["gone"] = true
			var spot := Vector3(at.x, 0.05, at.y)
			add_child(Effects.smudge(spot, _level))
			Effects.flakes(self, spot, plant["size"], _level)
			crumbled.append(spot)
			ashed.emit(spot)
	return crumbled


## How many grey plants are still standing.
func standing_grey_plants() -> int:
	var count := 0
	for plant in _grey_plants:
		if not plant["gone"]:
			count += 1
	return count
