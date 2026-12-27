extends RefCounted
## Turns a LevelGrid into 3D nodes: floor, walls, trees, rocks, water, crop
## rows, fences and wells.
## Walls, trees and rocks block walking and sight; water, fences and wells
## block walking only; crops are walkable. Neighbouring wall and water tiles in
## a row merge into one body. Villager and exit tiles are floor: the game
## places the villagers and the exits.

const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
const PATH_TEXTURE := Ground.PATH_TEXTURE
const WOOD_TEXTURE := "res://assets/textures/wood.png"
## Tiles drawn as plain floor.
const FLOOR_LIKE := [".", "T", "Y", "y", "X", "Q", "R", "N", "-", "O", "A", "G", "D", "*", "b", "g", "s", "w"]
const HiddenArea := preload("res://scripts/props/hidden_area.gd")
const AncientWall := preload("res://scripts/props/ancient_wall.gd")
const RuinDressing := preload("res://scripts/props/ruin_dressing.gd")
const Ground := preload("res://scripts/props/ground.gd")
const GroundDetails := preload("res://scripts/props/ground_details.gd")
const StandingStone := preload("res://scripts/props/standing_stone.gd")
const RUIN_FLOOR_TEXTURE := "res://assets/textures/ruin_floor.png"
const Water := preload("res://scripts/props/water.gd")
const Rock := preload("res://scripts/props/rock.gd")
const StairsHole := preload("res://scripts/props/stairs_hole.gd")
const CollapsedHole := preload("res://scripts/props/collapsed_hole.gd")
const TreeProp := preload("res://scripts/props/tree.gd")
const VillageProps := preload("res://scripts/props/village_props.gd")
const Well := preload("res://scripts/props/well.gd")
const House := preload("res://scripts/props/house.gd")
const Crops := preload("res://scripts/props/crops.gd")
const StairsBlockage := preload("res://scripts/props/stairs_blockage.gd")
const SealedWall := preload("res://scripts/props/sealed_wall.gd")
const ShrineDoor := preload("res://scripts/props/shrine_door.gd")
const HouseInterior := preload("res://scripts/props/house_interior.gd")
const ScaleBasin := preload("res://scripts/props/scale_basin.gd")
const GreatSeal := preload("res://scripts/props/great_seal.gd")
const Chest := preload("res://scripts/props/chest.gd")
const RestingPlace := preload("res://scripts/props/resting_place.gd")
const Altar := preload("res://scripts/props/altar.gd")
const BrokenGuardian := preload("res://scripts/props/broken_guardian.gd")
const SunCarving := preload("res://scripts/props/sun_carving.gd")
const HiddenWriting := preload("res://scripts/props/hidden_writing.gd")
const ExamineSpot := preload("res://scripts/props/examine_spot.gd")
const Offerings := preload("res://scripts/props/offerings.gd")
const WatchingStatue := preload("res://scripts/props/watching_statue.gd")
const FallenPillar := preload("res://scripts/props/fallen_pillar.gd")
const FloorButton := preload("res://scripts/props/floor_button.gd")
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
	_add_barrier(root, grid, level)
	var houses: Array = companion.buildings if companion != null else []
	if not houses.is_empty():
		main_overrides = main_overrides.duplicate()
		for house in houses:
			for cell in _rect_cells(house["min"], house["max"]):
				main_overrides[cell] = NOTHING
	var ancient: bool = companion != null and companion.is_ancient()
	var greens := _vine_greens(areas)
	_fill(root, grid, level, vision, main_overrides, companion, ancient, greens)
	var indoors: bool = companion != null and companion.is_house()
	if indoors:
		var room := HouseInterior.new()
		room.setup(grid, companion.furniture, ConfigStore.home, 1 << (level.solid_layer - 1))
		root.add_child(room)
	elif not ancient:
		GroundDetails.build(root, grid, main_overrides, companion, level, ConfigStore.ground)
	var wall_layers: int = (1 << (level.solid_layer - 1)) | (1 << (level.blocks_sight_layer - 1))
	for house in houses:
		var built := House.new()
		built.setup(house["min"], house["max"], house["variant"], level, vision.sight_height, wall_layers)
		root.add_child(built)
	var tucked := _hidden_cells(areas)
	for cell in grid.chests:
		if tucked.has(cell):
			continue # Its hidden section has it.
		root.add_child(_new_chest(cell, companion, level))
	if companion != null and not companion.shrine_door.is_empty():
		var door := ShrineDoor.new()
		door.setup(companion.shrine_door["min"], companion.shrine_door["max"], level, wall_layers)
		var behind: Dictionary = companion.shrine_door["body"]
		if not behind.is_empty():
			door.add_body(behind["min"], behind["max"], level)
		root.add_child(door)
	if companion != null and not companion.writing.is_empty():
		var writing := HiddenWriting.new()
		writing.setup(companion.writing["min"], companion.writing["max"], ConfigStore.puzzle, level)
		root.add_child(writing)
	if companion != null and not companion.seal.is_empty():
		_add_seal(root, companion.seal, level, vision, wall_layers)
	if companion != null and not companion.scale_basin.is_empty():
		var basin := ScaleBasin.new()
		basin.setup(companion.scale_basin["cell"], ConfigStore.pictures, level, 1 << (level.solid_layer - 1))
		root.add_child(basin)
	for entry in companion.examine if companion != null else []:
		var spot := ExamineSpot.new()
		spot.setup(entry["cell"], entry["kind"], entry["scene"], level, 1 << (level.solid_layer - 1))
		root.add_child(spot)
	for cell in companion.watching_hall.get("statues", []) if companion != null else []:
		var statue := WatchingStatue.new()
		statue.setup(cell, ConfigStore.puzzle, 1 << (level.solid_layer - 1))
		root.add_child(statue)
	if companion != null and not companion.fallen_pillar.is_empty():
		var pillar := FallenPillar.new()
		pillar.setup(companion.fallen_pillar["cell"], ConfigStore.puzzle, wall_layers)
		root.add_child(pillar)
		var button := FloorButton.new()
		button.setup(companion.fallen_pillar["button"], ConfigStore.puzzle)
		root.add_child(button)
	if companion != null and not companion.wall_carving.is_empty():
		_add_wall_carving(root, companion.wall_carving, level)
	for entry in companion.resting_places if companion != null else []:
		var place := RestingPlace.new()
		place.setup(entry["cell"], entry["kind"], ConfigStore.rest, 1 << (level.solid_layer - 1))
		root.add_child(place)
	for area in areas:
		_add_hidden_area(root, grid, level, vision, overrides, area, ancient, greens, companion)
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


static func _under_seal(companion: RefCounted, cell: Vector2i) -> bool:
	return companion != null and not companion.seal.is_empty() and Rect2i(companion.seal["min"], companion.seal["max"] - companion.seal["min"] + Vector2i.ONE).has_point(cell)


## The great round seal, with the sun carving in its middle that opens it.
static func _add_seal(root: Node3D, entry: Dictionary, level: Resource, vision: Resource, layers: int) -> void:
	var height := maxf(level.wall_height, vision.sight_height + 0.1)
	var seal := GreatSeal.new()
	seal.setup(entry["min"], entry["max"], level, layers, height)
	root.add_child(seal)
	var carving := SunCarving.new()
	carving.setup((entry["min"] + entry["max"]) / 2, Vector2.RIGHT, height, 0, null, vision.carving_rest_seconds)
	carving.hang_on(seal.middle_height(), level.seal_carving_tiles, GreatSeal.RINGS[2].y + 0.04)
	carving.needs = entry["needs"]
	carving.walls.append(seal)
	carving.add_to_group("carvings")
	seal.carving = carving
	root.add_child(carving)


static func _new_chest(cell: Vector2i, companion: RefCounted, level: Resource) -> Node3D:
	var chest := Chest.new()
	chest.setup(cell, companion.chest_at(cell).get("id", "") if companion != null else "", 1 << (level.solid_layer - 1))
	return chest


## Every cell of every hidden section.
static func _hidden_cells(areas: Array) -> Dictionary:
	var out := {}
	for area in areas:
		for section in area["sections"]:
			for cell in _rect_cells(section["min"], section["max"]):
				out[cell] = true
	return out


## An invisible wall just outside the map on all four sides, so nobody can slip
## out between two edge trees.
static func _add_barrier(root: Node3D, grid: RefCounted, level: Resource) -> void:
	var solid_bit: int = 1 << (level.solid_layer - 1)
	var w := float(grid.width)
	var h := float(grid.height)
	var thick := 1.0
	var height := 3.0
	for spec in [
		[Vector3(w / 2.0, height / 2.0, -thick / 2.0), Vector3(w + 2.0 * thick, height, thick)],
		[Vector3(w / 2.0, height / 2.0, h + thick / 2.0), Vector3(w + 2.0 * thick, height, thick)],
		[Vector3(-thick / 2.0, height / 2.0, h / 2.0), Vector3(thick, height, h + 2.0 * thick)],
		[Vector3(w + thick / 2.0, height / 2.0, h / 2.0), Vector3(thick, height, h + 2.0 * thick)],
	]:
		var body := _add_body(root, "Barrier", _box_shape(spec[1]), spec[0], solid_bit)
		body.set_meta("barrier", true)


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
static func _add_hidden_area(root: Node3D, grid: RefCounted, level: Resource, vision: Resource, overrides: Dictionary, area: Dictionary, ancient: bool, greens: Dictionary, companion: RefCounted) -> void:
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
		for cell in grid.chests:
			if Rect2i(section["min"], section["max"] - section["min"] + Vector2i.ONE).has_point(cell):
				part.add_child(_new_chest(cell, companion, level))
		node.add_section(part, section["enter_min"], section["enter_max"], section["at_once"])


## Draws the tiles of the grid (as changed by `overrides`) under `root`.
static func _fill(root: Node3D, grid: RefCounted, level: Resource, vision: Resource, overrides: Dictionary, companion: RefCounted, ancient := false, greens := {}, every_wall := false) -> void:
	var min_height: float = vision.sight_height + 0.1
	var solid_bit: int = 1 << (level.solid_layer - 1)
	var sight_bit: int = 1 << (level.blocks_sight_layer - 1)
	var both: int = solid_bit | sight_bit
	var stone := _material(level.ruin_wall_color if ancient else level.wall_color, STONE_TEXTURE, level.texture_tiling)
	var worn: Array[StandardMaterial3D] = []
	var detailed := {}
	var bare := _bare_walls(companion)
	if ancient:
		worn = AncientWall.tinted(stone, level.ruin_tint_range)
		detailed = _worn_cells(grid, overrides, every_wall)
	var size := Vector2i(grid.width, grid.height)
	var tile_of := func(cell: Vector2i) -> String: return _tile(grid, overrides, cell.x, cell.y)
	var water := Water.material(size, tile_of, level)
	var banks := Water.bank_sides(size, tile_of, level)
	if banks != null:
		root.add_child(banks)
	var crop_kinds := {}
	if companion != null:
		for area in companion.crop_areas:
			for cell in _rect_cells(area["min"], area["max"]):
				crop_kinds[cell] = area["kind"]
	# The ruins keep their slab floor; everywhere else one surface draws grass,
	# paths and soil from the map's painted shapes.
	var floor_tiles: Array = FLOOR_LIKE + ([] if ancient else [">", ":", "=", "%"])
	var ground: Material
	if ancient:
		ground = _material(level.ruin_floor_color, RUIN_FLOOR_TEXTURE, level.texture_tiling)
	elif companion != null and companion.is_house():
		ground = HouseInterior.floor_material(ConfigStore.home)
	else:
		ground = Ground.material(grid, overrides, companion, level, ConfigStore.ground)
	var broken := _broken_stones(grid, overrides, companion)
	var crop_cells := {}
	var path := _material(level.path_color, PATH_TEXTURE, level.texture_tiling) if ancient else null
	for r in grid.height:
		for run in _runs(grid, r, overrides, floor_tiles):
			_add_flat(root, "Floor", run, r, 0.0, ground)
		if ancient:
			for run in _runs(grid, r, overrides, [">"]):
				_add_flat(root, "Path", run, r, 0.01, path)
		for run in _runs(grid, r, overrides, ["#"], detailed):
			var h := maxf(level.wall_height, min_height)
			if companion != null and companion.is_house():
				_add_body(root, "Walls", _box_shape(Vector3(run.y, h, 1.0)), _center(run, r, h), both)
			else:
				_add_box(root, "Walls", Vector3(run.y, h, 1.0), _center(run, r, h), both, stone)
		for run in _runs(grid, r, overrides, Water.WET):
			_add_flat(root, "Water", run, r, -level.water_depth, water)
		for run in _runs(grid, r, overrides, ["~"]):
			_add_body(root, "WaterBlock", _box_shape(Vector3(run.y, level.water_collider_height, 1.0)),
				_center(run, r, level.water_collider_height), solid_bit)
		for c in grid.width:
			if ancient and _tile(grid, overrides, c, r) == ".":
				var wall_side := _side_where(grid, overrides, c, r, ["#"])
				if wall_side != Vector2i.ZERO and not bare.has(Vector2i(c, r) + wall_side):
					var column := RuinDressing.fallen_column(Vector2i(c, r), wall_side, level, worn[1])
					if column != null:
						root.add_child(column)
			match _tile(grid, overrides, c, r):
				"=", "%":
					crop_cells[Vector2i(c, r)] = {"grey": _tile(grid, overrides, c, r) == "%", "kind": crop_kinds.get(Vector2i(c, r), "beans")}
				"o":
					var stone_look := Water.stepping_stone(Vector2i(c, r), level)
					stone_look.position += Vector3(c + 0.5, 0.0, r + 0.5)
					root.add_child(stone_look)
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
						_add_worn_wall(root, grid, overrides, Vector2i(c, r), maxf(level.wall_height, min_height), both, worn, level, greens.get(Vector2i(c, r), 0.0), not bare.has(Vector2i(c, r)))
				"D" when _under_seal(companion, Vector2i(c, r)):
					pass # The great seal fills it.
				"D":
					var sealed := SealedWall.new()
					sealed.setup(Vector2i(c, r), maxf(level.wall_height, min_height), both, stone)
					if ancient:
						sealed.set_visual(AncientWall.make_visual(Vector2i(c, r), maxf(level.wall_height, min_height), level, worn, Vector2i.ZERO))
					sealed.add_to_group("sealed_walls")
					root.add_child(sealed)
				"*":
					_add_carving(root, grid, overrides, c, r, maxf(level.wall_height, min_height), both, stone, companion)
				"T", "Y", "y", "X", "Q":
					TreeProp.build(root, Vector2i(c, r), _tile(grid, overrides, c, r), min_height, both, level)
				"R":
					var ring: bool = companion != null and companion.in_ring(Vector2i(c, r))
					var h := maxf(level.ring_rock_height if ring else level.rock_height, min_height)
					var rock := _add_body(root, "Rock", _box_shape(Vector3(level.rock_size, h, level.rock_size)),
						Vector3(c + 0.5, h / 2.0, r + 0.5), both)
					var look: Node3D
					if ancient:
						look = StairsBlockage.make_visual(Vector2i(c, r), h, level)
					elif ring:
						look = StandingStone.make_visual(Vector2i(c, r), h, level, broken.has(Vector2i(c, r)), min_height + 0.05)
					else:
						look = Rock.make_visual(Vector2i(c, r), h, level)
					look.position.y = -h / 2.0
					rock.add_child(look)
					rock.set_meta("ring", ring)
	if not crop_cells.is_empty():
		Crops.build(root, crop_cells, level)
	_link_carvings(root)


## Which stones of the ring are broken: one, or two when the ring is big. The
## same ones every time, picked by their order on the map.
static func _broken_stones(grid: RefCounted, overrides: Dictionary, companion: RefCounted) -> Dictionary:
	var ring: Array[Vector2i] = []
	if companion != null:
		for r in grid.height:
			for c in grid.width:
				if _tile(grid, overrides, c, r) == "R" and companion.in_ring(Vector2i(c, r)):
					ring.append(Vector2i(c, r))
	var out := {}
	if not ring.is_empty():
		out[ring[ring.size() / 5]] = true
	if ring.size() >= 8:
		out[ring[ring.size() * 4 / 5]] = true
	return out


## The wall tiles children drew on: nothing hangs there or lies in front of them.
static func _bare_walls(companion: RefCounted) -> Dictionary:
	var out := {}
	for entry in companion.examine if companion != null else []:
		if entry["kind"] == "drawings":
			for x: int in Offerings.DRAWING_WALLS:
				out[entry["cell"] + Vector2i(x, -1)] = true
	var carved: Dictionary = companion.wall_carving if companion != null else {}
	if not carved.is_empty():
		var half: int = ceili(carved["width"] / 2.0 - 0.5)
		for x in range(-half, half + 1):
			out[carved["cell"] + Vector2i(x, 0)] = true
	return out


## A large serpent cut into the south face of a wall, the face the camera sees.
## The picture is square with the carved slab across its middle, so the quad is
## as tall as it is wide.
static func _add_wall_carving(root: Node3D, entry: Dictionary, level: Resource) -> void:
	var panel := MeshInstance3D.new()
	panel.name = "WallCarving"
	var mesh := QuadMesh.new()
	mesh.size = Vector2.ONE * entry["width"]
	panel.mesh = mesh
	var has_art := ResourceLoader.exists(AncientWall.SERPENT_PICTURE)
	var material := StandardMaterial3D.new()
	material.albedo_color = level.wall_carving_tint if has_art else level.ruin_wall_color.darkened(0.35)
	if has_art:
		material.albedo_texture = load(AncientWall.SERPENT_PICTURE)
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	else:
		mesh.size.y = 0.7
	panel.material_override = material
	var cell: Vector2i = entry["cell"]
	panel.position = Vector3(cell.x + 0.5, level.wall_height * 0.5, cell.y + 1.02)
	root.add_child(panel)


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
const OPEN := ["P", ".", "T", "Y", "y", "X", "Q", "R", "N", "-", "O", "A", "G", "D", "*", ">", " ", "=", "%", ":", "b", "g", "s", "w", "o"]


## The first of the four directions whose neighbour's tile is in `chars`, or zero.
static func _side_where(grid: RefCounted, overrides: Dictionary, c: int, r: int, chars: Array) -> Vector2i:
	for step in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
		if _tile(grid, overrides, c + step.x, r + step.y) in chars:
			return step
	return Vector2i.ZERO


## A wall tile in the worn look: the same full box for walking and sight, with
## uneven blocks, rubble, panels, roots and vines on the sides that face the floor.
## One that isn't `dressed` is whole and has nothing on it or in front of it.
static func _add_worn_wall(root: Node3D, grid: RefCounted, overrides: Dictionary, cell: Vector2i, height: float, layers: int, worn: Array[StandardMaterial3D], level: Resource, green: float, dressed := true) -> void:
	var body := _add_body(root, "Walls", _box_shape(Vector3(1.0, height, 1.0)), Vector3(cell.x + 0.5, height / 2.0, cell.y + 0.5), layers)
	var rubble := _side_where(grid, overrides, cell.x, cell.y, OPEN) if dressed else Vector2i.ZERO
	body.add_child(AncientWall.make_visual(cell, height, level, worn, rubble, 0.0 if dressed else Offerings.DRAWING_TOP))
	for step in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
		if dressed and _tile(grid, overrides, cell.x + step.x, cell.y + step.y) in OPEN:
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
			carving.link = entry["link"]
			if carving.link != "":
				carving.mount(ConfigStore.puzzle.eye_height_tiles, ConfigStore.puzzle.eye_size_tiles, ShrineDoor.EYES_OUT)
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
