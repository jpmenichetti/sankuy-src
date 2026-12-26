extends RefCounted
## Turns a LevelGrid into 3D nodes: floor, walls, trees, rocks, water, crop
## rows, fences and wells.
## Walls, trees and rocks block walking and sight; water, fences and wells
## block walking only; crops are walkable. Neighbouring wall and water tiles in
## a row merge into one body. Villager and exit tiles are floor: the game
## places the villagers and the exits.

const GRASS_TEXTURE := "res://assets/textures/grass.png"
const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
const SOIL_TEXTURE := "res://assets/textures/soil.png"
const PATH_TEXTURE := "res://assets/textures/path.png"
const WOOD_TEXTURE := "res://assets/textures/wood.png"
const BARK_TEXTURE := "res://assets/textures/bark.png"
const LEAVES_TEXTURE := "res://assets/textures/leaves.png"
const CROP_GREEN_TEXTURE := "res://assets/textures/crop_green.png"
const CROP_GREY_TEXTURE := "res://assets/textures/crop_grey.png"
## Tiles drawn as plain floor.
const FLOOR_LIKE := [".", "T", "R", "N", "-", "O", "A", "G", "D", "*", "b", "g", "s", "w"]
const HiddenArea := preload("res://scripts/props/hidden_area.gd")
const AncientWall := preload("res://scripts/props/ancient_wall.gd")
const RuinDressing := preload("res://scripts/props/ruin_dressing.gd")
const RUIN_FLOOR_TEXTURE := "res://assets/textures/ruin_floor.png"
const Rock := preload("res://scripts/props/rock.gd")
const StairsHole := preload("res://scripts/props/stairs_hole.gd")
const GreyGround := preload("res://scripts/props/grey_ground.gd")
const CollapsedHole := preload("res://scripts/props/collapsed_hole.gd")
const VillageProps := preload("res://scripts/props/village_props.gd")
const Well := preload("res://scripts/props/well.gd")
const House := preload("res://scripts/props/house.gd")
const StairsBlockage := preload("res://scripts/props/stairs_blockage.gd")
const SealedWall := preload("res://scripts/props/sealed_wall.gd")
const Altar := preload("res://scripts/props/altar.gd")
const BrokenGuardian := preload("res://scripts/props/broken_guardian.gd")
const SunCarving := preload("res://scripts/props/sun_carving.gd")
const DeerTerrain := preload("res://scripts/enemies/deer_terrain.gd")


## Builds the level under `parent` and returns its root node. `overrides` maps
## a cell (Vector2i) to the tile character to draw there instead of the
## grid's, for exits that are hidden or closed.
## `companion` links carvings to the sealed walls they open and the altar to its scene.
static func build(grid: RefCounted, parent: Node, level: Resource, vision: Resource, overrides: Dictionary = {}, companion: RefCounted = null) -> Node3D:
	var root := Node3D.new()
	root.name = "Level"
	parent.add_child(root)
	var areas: Array = companion.hidden_areas if companion != null else []
	var main_overrides := overrides
	if not areas.is_empty():
		main_overrides = overrides.duplicate()
		for area in areas:
			for section in area["sections"]:
				for cell in _rect_cells(section["min"], section["max"]):
					main_overrides[cell] = NOTHING
	var houses: Array = companion.buildings if companion != null else []
	if not houses.is_empty():
		main_overrides = main_overrides.duplicate()
		for house in houses:
			for cell in _rect_cells(house["min"], house["max"]):
				main_overrides[cell] = NOTHING
	var ancient: bool = companion != null and companion.time_of_day == "interior_dark"
	var greens := _vine_greens(areas)
	_fill(root, grid, level, vision, main_overrides, companion, ancient, greens)
	var wall_layers: int = (1 << (level.solid_layer - 1)) | (1 << (level.blocks_sight_layer - 1))
	for house in houses:
		var built := House.new()
		built.setup(house["min"], house["max"], house["variant"], level, vision.sight_height, wall_layers)
		root.add_child(built)
	for area in areas:
		_add_hidden_area(root, grid, level, vision, overrides, area, ancient, greens)
	if companion != null and not companion.grey_ground.is_empty():
		var hole_rect := Rect2()
		if not companion.stairs_hole.is_empty() and overrides.get(companion.stairs_hole["min"], "") in ["H", "C"]:
			hole_rect = Rect2(Vector2(companion.stairs_hole["min"]), Vector2(companion.stairs_hole["max"] - companion.stairs_hole["min"] + Vector2i.ONE))
		var grey := GreyGround.new()
		grey.setup(companion.grey_ground, level, hole_rect)
		root.add_child(grey)
	if companion != null and not companion.stairs_hole.is_empty():
		var hole: Dictionary = companion.stairs_hole
		if overrides.get(hole["min"], "") == "H":
			var open_hole := StairsHole.new()
			open_hole.setup(hole["min"], hole["max"], level)
			root.add_child(open_hole)
		elif overrides.get(hole["min"], "") == "C":
			var caved := CollapsedHole.new()
			caved.setup(hole["min"], hole["max"], level)
			root.add_child(caved)
	return root


## How green the vines are on each cell: a section's "green" for every cell
## in it and the ring of walls around it (the most when sections touch).
static func _vine_greens(areas: Array) -> Dictionary:
	var out := {}
	for area in areas:
		for section in area["sections"]:
			for cell in _rect_cells(section["min"] - Vector2i.ONE, section["max"] + Vector2i.ONE):
				out[cell] = maxf(out.get(cell, 0.0), section["green"])
	return out


## A tile that draws nothing: the cell is left to something else.
const NOTHING := " "


static func _rect_cells(low: Vector2i, high: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(low.y, high.y + 1):
		for x in range(low.x, high.x + 1):
			out.append(Vector2i(x, y))
	return out


## The cover (solid stone over every section's cells) and one node per
## section holding the real map there. The section and cover nodes are built
## the same way as the rest of the level.
static func _add_hidden_area(root: Node3D, grid: RefCounted, level: Resource, vision: Resource, overrides: Dictionary, area: Dictionary, ancient: bool, greens: Dictionary) -> void:
	var union := {}
	for section in area["sections"]:
		for cell in _rect_cells(section["min"], section["max"]):
			union[cell] = true
	var cover_overrides := overrides.duplicate()
	for r in grid.height:
		for c in grid.width:
			cover_overrides[Vector2i(c, r)] = "#" if union.has(Vector2i(c, r)) else NOTHING
	var cover := Node3D.new()
	cover.name = "Cover"
	_fill(cover, grid, level, vision, cover_overrides, null, ancient, greens, true)
	var node := HiddenArea.new()
	node.setup(area["reveal"], cover)
	root.add_child(node)
	for section in area["sections"]:
		var section_overrides := overrides.duplicate()
		for r in grid.height:
			for c in grid.width:
				if not (c >= section["min"].x and c <= section["max"].x and r >= section["min"].y and r <= section["max"].y):
					section_overrides[Vector2i(c, r)] = NOTHING
		var part := Node3D.new()
		part.name = "Section"
		_fill(part, grid, level, vision, section_overrides, null, ancient, greens)
		node.add_section(part, section["enter_min"], section["enter_max"])


## Draws the tiles of the grid (as changed by `overrides`) under `root`.
static func _fill(root: Node3D, grid: RefCounted, level: Resource, vision: Resource, overrides: Dictionary, companion: RefCounted, ancient := false, greens := {}, every_wall := false) -> void:
	var min_height: float = vision.sight_height + 0.1
	var solid_bit: int = 1 << (level.solid_layer - 1)
	var sight_bit: int = 1 << (level.blocks_sight_layer - 1)
	var both: int = solid_bit | sight_bit
	var grass := _material(level.ruin_floor_color, RUIN_FLOOR_TEXTURE, level.texture_tiling) if ancient else _material(level.floor_color, GRASS_TEXTURE, level.texture_tiling)
	var stone := _material(level.ruin_wall_color if ancient else level.wall_color, STONE_TEXTURE, level.texture_tiling)
	var worn: Array[StandardMaterial3D] = []
	var detailed := {}
	if ancient:
		worn = AncientWall.tinted(stone, level.ruin_tint_range)
		detailed = _worn_cells(grid, overrides, every_wall)
	var water := _material(level.water_color, "", 0.0)
	var path := _material(level.path_color, PATH_TEXTURE, level.texture_tiling)
	var trail := _material(level.trail_color, SOIL_TEXTURE, level.texture_tiling)
	# Crop rows: a picture with the plants painted on it, else bare soil with
	# small 3D plant blocks on top.
	var painted_crops := ResourceLoader.exists(CROP_GREEN_TEXTURE) and ResourceLoader.exists(CROP_GREY_TEXTURE)
	var soil := _material(level.soil_color, SOIL_TEXTURE, level.texture_tiling)
	var crop_green := _material(level.soil_color, CROP_GREEN_TEXTURE, level.crop_tiling)
	var crop_grey := _material(level.soil_color, CROP_GREY_TEXTURE, level.crop_tiling)
	var plants := {}
	for r in grid.height:
		for run in _runs(grid, r, overrides, FLOOR_LIKE):
			_add_flat(root, "Floor", run, r, 0.0, grass)
		for run in _runs(grid, r, overrides, [">"]):
			_add_flat(root, "Path", run, r, 0.01, path)
		for run in _runs(grid, r, overrides, [":"]):
			_add_flat(root, "Trail", run, r, 0.012, trail)
		for run in _runs(grid, r, overrides, ["="]):
			_add_flat(root, "Soil", run, r, 0.0, crop_green if painted_crops else soil)
		for run in _runs(grid, r, overrides, ["%"]):
			_add_flat(root, "Soil", run, r, 0.0, crop_grey if painted_crops else soil)
		for run in _runs(grid, r, overrides, ["#"], detailed):
			var h := maxf(level.wall_height, min_height)
			_add_box(root, "Walls", Vector3(run.y, h, 1.0), _center(run, r, h), both, stone)
		for run in _runs(grid, r, overrides, ["~"]):
			_add_flat(root, "Water", run, r, -level.water_depth, water)
			_add_body(root, "WaterBlock", _box_shape(Vector3(run.y, level.water_collider_height, 1.0)),
				_center(run, r, level.water_collider_height), solid_bit)
		for c in grid.width:
			if ancient and _tile(grid, overrides, c, r) == ".":
				var wall_side := _side_where(grid, overrides, c, r, ["#"])
				if wall_side != Vector2i.ZERO:
					var column := RuinDressing.fallen_column(Vector2i(c, r), wall_side, level, worn[1])
					if column != null:
						root.add_child(column)
			match _tile(grid, overrides, c, r):
				"=", "%":
					if not painted_crops:
						_add_plants(plants, _tile(grid, overrides, c, r), c, r, level)
				"-":
					_add_fence(root, grid, overrides, c, r, level)
				"O":
					_add_well(root, c, r, solid_bit, level, stone)
				"b", "s", "w":
					_add_detail(root, _tile(grid, overrides, c, r), c, r, solid_bit, level)
				"g":
					var grass_look := VillageProps.tall_grass(Vector2i(c, r), level)
					grass_look.position = Vector3(c + 0.5, 0.0, r + 0.5)
					root.add_child(grass_look)
				"A":
					_add_altar(root, c, r, solid_bit, stone, companion)
				"G":
					_add_guardian(root, grid, c, r, solid_bit)
				"#":
					if detailed.has(Vector2i(c, r)):
						_add_worn_wall(root, grid, overrides, Vector2i(c, r), maxf(level.wall_height, min_height), both, worn, level, greens.get(Vector2i(c, r), 0.0))
				"D":
					var sealed := SealedWall.new()
					sealed.setup(Vector2i(c, r), maxf(level.wall_height, min_height), both, stone)
					if ancient:
						sealed.set_visual(AncientWall.make_visual(Vector2i(c, r), maxf(level.wall_height, min_height), level, worn, Vector2i.ZERO))
					sealed.add_to_group("sealed_walls")
					root.add_child(sealed)
				"*":
					_add_carving(root, grid, overrides, c, r, maxf(level.wall_height, min_height), both, stone, companion)
				"T":
					_add_tree(root, c, r, maxf(level.tree_height, min_height), both, level)
				"R":
					var ring: bool = companion != null and companion.in_ring(Vector2i(c, r))
					var h := maxf(level.ring_rock_height if ring else level.rock_height, min_height)
					var rock := _add_body(root, "Rock", _box_shape(Vector3(level.rock_size, h, level.rock_size)),
						Vector3(c + 0.5, h / 2.0, r + 0.5), both)
					var look := StairsBlockage.make_visual(Vector2i(c, r), h, level) if ancient else Rock.make_visual(Vector2i(c, r), h, level, ring)
					look.position.y = -h / 2.0
					rock.add_child(look)
					rock.set_meta("ring", ring)
	_add_plant_meshes(root, plants, level)
	_link_carvings(root)


## The tile drawn at a cell: the override when there is one.
static func _tile(grid: RefCounted, overrides: Dictionary, c: int, r: int) -> String:
	return overrides.get(Vector2i(c, r), grid.tile_at(c, r))


## Wall tiles that get the worn look: those with open floor beside them (or
## all of them when `every_wall`).
static func _worn_cells(grid: RefCounted, overrides: Dictionary, every_wall: bool) -> Dictionary:
	var out := {}
	for r in grid.height:
		for c in grid.width:
			if _tile(grid, overrides, c, r) == "#" and (every_wall or _side_where(grid, overrides, c, r, OPEN) != Vector2i.ZERO):
				out[Vector2i(c, r)] = true
	return out


## Tiles that count as open floor beside a wall.
const OPEN := ["P", ".", "T", "R", "N", "-", "O", "A", "G", "D", "*", ">", " ", "=", "%", ":", "b", "g", "s", "w"]


## The first of the four directions whose neighbour's tile is in `chars`, or zero.
static func _side_where(grid: RefCounted, overrides: Dictionary, c: int, r: int, chars: Array) -> Vector2i:
	for step in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
		if _tile(grid, overrides, c + step.x, r + step.y) in chars:
			return step
	return Vector2i.ZERO


## A wall tile in the worn look: the same full box for walking and sight, with
## uneven blocks, rubble, panels, roots and vines on the sides that face the floor.
static func _add_worn_wall(root: Node3D, grid: RefCounted, overrides: Dictionary, cell: Vector2i, height: float, layers: int, worn: Array[StandardMaterial3D], level: Resource, green: float) -> void:
	var body := _add_body(root, "Walls", _box_shape(Vector3(1.0, height, 1.0)), Vector3(cell.x + 0.5, height / 2.0, cell.y + 0.5), layers)
	body.add_child(AncientWall.make_visual(cell, height, level, worn, _side_where(grid, overrides, cell.x, cell.y, OPEN)))
	for step in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
		if _tile(grid, overrides, cell.x + step.x, cell.y + step.y) in OPEN:
			RuinDressing.dress_face(body, cell, step, height, level, green)


## Runs of consecutive tiles in row r whose character is in `chars`, as
## Vector2i(start column, length).
static func _runs(grid: RefCounted, r: int, overrides: Dictionary, chars: Array, skip: Dictionary = {}) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var start := -1
	for c in grid.width + 1:
		var hit: bool = c < grid.width and _tile(grid, overrides, c, r) in chars and not skip.has(Vector2i(c, r))
		if hit and start < 0:
			start = c
		elif not hit and start >= 0:
			out.append(Vector2i(start, c - start))
			start = -1
	return out


static func _center(run: Vector2i, r: int, height: float) -> Vector3:
	return Vector3(run.x + run.y / 2.0, height / 2.0, r + 0.5)


static func _material(color: Color, texture_path: String, tiling: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	if texture_path != "" and ResourceLoader.exists(texture_path):
		m.albedo_color = Color.WHITE # the image supplies the color
		m.albedo_texture = load(texture_path)
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * tiling
	return m


static func _box_shape(size: Vector3) -> BoxShape3D:
	var s := BoxShape3D.new()
	s.size = size
	return s


static func _add_flat(root: Node3D, kind: String, run: Vector2i, r: int, y: float, material: Material) -> void:
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(run.y, 1.0)
	mesh.material = material
	var node := MeshInstance3D.new()
	node.name = kind
	node.mesh = mesh
	node.position = Vector3(run.x + run.y / 2.0, y, r + 0.5)
	root.add_child(node)


static func _add_body(root: Node3D, kind: String, shape: Shape3D, at: Vector3, layers: int) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = kind
	body.collision_layer = layers
	body.collision_mask = 0
	body.position = at
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	root.add_child(body)
	return body


static func _add_box(root: Node3D, kind: String, size: Vector3, at: Vector3, layers: int, material: Material) -> void:
	var body := _add_body(root, kind, _box_shape(size), at, layers)
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	body.add_child(node)


static func _add_tree(root: Node3D, c: int, r: int, height: float, layers: int, level: Resource) -> void:
	var shape := CylinderShape3D.new()
	shape.radius = level.tree_radius
	shape.height = height
	var body := _add_body(root, "Tree", shape, Vector3(c + 0.5, height / 2.0, r + 0.5), layers)
	var trunk := CylinderMesh.new()
	trunk.top_radius = level.trunk_top_radius
	trunk.bottom_radius = level.trunk_bottom_radius
	trunk.height = height * level.trunk_height_share
	trunk.material = _material(level.trunk_color, BARK_TEXTURE, level.texture_tiling * 2.0)
	var trunk_node := MeshInstance3D.new()
	trunk_node.mesh = trunk
	trunk_node.position.y = -height / 2.0 + trunk.height / 2.0
	body.add_child(trunk_node)
	var crown := SphereMesh.new()
	crown.radius = level.tree_radius
	crown.height = level.tree_radius * 1.6
	crown.material = _material(level.crown_color, LEAVES_TEXTURE, level.texture_tiling * 2.0)
	var crown_node := MeshInstance3D.new()
	crown_node.mesh = crown
	crown_node.position.y = height / 2.0 - crown.height / 2.0
	body.add_child(crown_node)


static func _add_altar(root: Node3D, c: int, r: int, solid_bit: int, stone: Material, companion: RefCounted) -> void:
	var altar := Altar.new()
	altar.setup(Vector2i(c, r), solid_bit, stone)
	if companion != null and not companion.altar.is_empty() and companion.altar["cell"] == Vector2i(c, r):
		altar.entry = companion.altar
	root.add_child(altar)


static func _add_guardian(root: Node3D, grid: RefCounted, c: int, r: int, solid_bit: int) -> void:
	var altar: Variant = grid.altars[0] if not grid.altars.is_empty() else null
	var guardian := BrokenGuardian.new()
	guardian.setup(Vector2i(c, r), altar, solid_bit)
	root.add_child(guardian)


static func _add_carving(root: Node3D, grid: RefCounted, overrides: Dictionary, c: int, r: int, height: float, layers: int, stone: Material, companion: RefCounted) -> void:
	var carving := SunCarving.new()
	carving.setup(Vector2i(c, r), _floor_side(grid, overrides, c, r), height, layers, stone, ConfigStore.vision.carving_rest_seconds)
	carving.add_to_group("carvings")
	if companion != null:
		var entry: Dictionary = companion.carving_at(Vector2i(c, r))
		if not entry.is_empty():
			carving.scene = entry["scene"]
			carving.set_meta("opens", entry["opens"])
			carving.set_meta("entry", entry)
	root.add_child(carving)


## The direction (on the ground) from a wall tile toward the neighbour that is
## floor, so a carving's face looks into the room. Down when none is.
static func _floor_side(grid: RefCounted, overrides: Dictionary, c: int, r: int) -> Vector2:
	for step in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
		var tile := _tile(grid, overrides, c + step.x, r + step.y)
		if not tile in DeerTerrain.BLOCKING:
			return Vector2(step.x, step.y)
	return Vector2.DOWN


static func _link_carvings(root: Node3D) -> void:
	var by_cell := {}
	for wall in root.get_children():
		if wall is SealedWall:
			by_cell[wall.cell] = wall
	for carving in root.get_children():
		if carving is SunCarving and carving.has_meta("opens"):
			for cell in carving.get_meta("opens"):
				if by_cell.has(cell):
					carving.walls.append(by_cell[cell])


## Remembers where the plants of a crop tile stand; `_add_plant_meshes` draws
## each color as one batch.
static func _add_plants(plants: Dictionary, tile: String, c: int, r: int, level: Resource) -> void:
	if not plants.has(tile):
		plants[tile] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = c * 7919 + r * 104729
	var count: int = level.plants_per_tile
	for i in count:
		# A loose grid of plants with a little wobble, the same every time.
		var column := i % 3
		var row: int = floori(i / 3.0)
		var rows: int = maxi(1, ceili(count / 3.0))
		var x := c + (column + 0.5) / 3.0 + rng.randf_range(-0.05, 0.05)
		var z := r + (row + 0.5) / rows + rng.randf_range(-0.05, 0.05)
		plants[tile].append(Vector3(x, 0.0, z))


static func _add_plant_meshes(root: Node3D, plants: Dictionary, level: Resource) -> void:
	for tile in plants:
		var color: Color = level.crop_green_color if tile == "=" else level.crop_grey_color
		var mesh := BoxMesh.new()
		mesh.size = Vector3(level.plant_width, level.plant_height, level.plant_width)
		mesh.material = _material(color, "", 0.0)
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = mesh
		multi.instance_count = plants[tile].size()
		for i in plants[tile].size():
			var at: Vector3 = plants[tile][i]
			at.y = level.plant_height / 2.0
			multi.set_instance_transform(i, Transform3D(Basis(), at))
		var node := MultiMeshInstance3D.new()
		node.name = "GreenPlants" if tile == "=" else "GreyPlants"
		node.multimesh = multi
		root.add_child(node)


## A low post-and-rail fence. It blocks walking on the whole tile and runs
## along the neighbouring fence tiles.
static func _add_fence(root: Node3D, grid: RefCounted, overrides: Dictionary, c: int, r: int, level: Resource) -> void:
	var solid_bit: int = 1 << (level.solid_layer - 1)
	var h: float = level.fence_height
	var body := _add_body(root, "Fence", _box_shape(Vector3(1.0, h, 1.0)), Vector3(c + 0.5, h / 2.0, r + 0.5), solid_bit)
	var along_x: bool = _tile(grid, overrides, c - 1, r) == "-" or _tile(grid, overrides, c + 1, r) == "-"
	var along_z: bool = _tile(grid, overrides, c, r - 1) == "-" or _tile(grid, overrides, c, r + 1) == "-"
	var material := _material(level.fence_color, WOOD_TEXTURE, level.texture_tiling * 4.0)
	var length := 1.0
	for rail_y in [h * 0.35, h * 0.75]:
		var rail := MeshInstance3D.new()
		var rail_mesh := BoxMesh.new()
		rail_mesh.size = Vector3(length, 0.06, 0.06) if not (along_z and not along_x) else Vector3(0.06, 0.06, length)
		rail_mesh.material = material
		rail.mesh = rail_mesh
		rail.position.y = rail_y - h / 2.0
		body.add_child(rail)
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.1, h, 0.1)
	post_mesh.material = material
	var post := MeshInstance3D.new()
	post.mesh = post_mesh
	body.add_child(post)


## A low round stone well with dark water inside, grey stains, a small roof,
## a rope and a bucket.
static func _add_well(root: Node3D, c: int, r: int, solid_bit: int, level: Resource, stone: Material) -> void:
	var h: float = level.well_height
	var shape := CylinderShape3D.new()
	shape.radius = level.well_radius
	shape.height = h
	var body := _add_body(root, "Well", shape, Vector3(c + 0.5, h / 2.0, r + 0.5), solid_bit)
	var ring := CylinderMesh.new()
	ring.top_radius = level.well_radius
	ring.bottom_radius = level.well_radius
	ring.height = h
	ring.material = _material(level.well_color, STONE_TEXTURE, level.texture_tiling)
	var ring_node := MeshInstance3D.new()
	ring_node.mesh = ring
	body.add_child(ring_node)
	Well.decorate(body, Vector3(c + 0.5, h / 2.0, r + 0.5), level, stone)


## A bush, stump or stack of firewood: low, blocks walking but not sight.
static func _add_detail(root: Node3D, tile: String, c: int, r: int, solid_bit: int, level: Resource) -> void:
	var h: float = level.detail_height
	var shape := _box_shape(Vector3(0.7, h, 0.7))
	var body := _add_body(root, "Detail", shape, Vector3(c + 0.5, h / 2.0, r + 0.5), solid_bit)
	body.set_meta("detail", tile)
	var look: Node3D
	match tile:
		"b":
			look = VillageProps.bush(Vector2i(c, r), level)
		"s":
			look = VillageProps.stump(Vector2i(c, r), level)
		_:
			look = VillageProps.firewood(Vector2i(c, r), level)
	look.position.y = -h / 2.0
	body.add_child(look)
