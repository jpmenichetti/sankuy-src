extends RefCounted
## Turns a LevelGrid into 3D nodes: floor, walls, trees, rocks and water.
## Walls, trees and rocks block walking and sight; water blocks walking only.
## Neighbouring wall and water tiles in a row merge into one body.

const GRASS_TEXTURE := "res://assets/textures/grass.png"
const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
## How much of a tile a tree trunk or rock fills (blocking shape and mesh).
const TREE_RADIUS := 0.4
const ROCK_SIZE := 0.9
## Water colliders must overlap Ulun's body vertically.
const WATER_COLLIDER_HEIGHT := 1.0


## Builds the level under `parent` and returns its root node.
static func build(grid: RefCounted, parent: Node, level: Resource, vision: Resource) -> Node3D:
	var root := Node3D.new()
	root.name = "Level"
	parent.add_child(root)
	var min_height: float = vision.sight_height + 0.1
	var solid_bit: int = 1 << (level.solid_layer - 1)
	var sight_bit: int = 1 << (level.blocks_sight_layer - 1)
	var both: int = solid_bit | sight_bit
	var grass := _material(level.floor_color, GRASS_TEXTURE, level.texture_tiling)
	var stone := _material(level.wall_color, STONE_TEXTURE, level.texture_tiling)
	var water := _material(level.water_color, "", 0.0)
	for r in grid.height:
		for run in _runs(grid, r, [".", "T", "R"]):
			_add_flat(root, "Floor", run, r, 0.0, grass)
		for run in _runs(grid, r, ["#"]):
			var h := maxf(level.wall_height, min_height)
			_add_box(root, "Walls", Vector3(run.y, h, 1.0), _center(run, r, h), both, stone)
		for run in _runs(grid, r, ["~"]):
			_add_flat(root, "Water", run, r, -level.water_depth, water)
			_add_body(root, "WaterBlock", _box_shape(Vector3(run.y, WATER_COLLIDER_HEIGHT, 1.0)),
				_center(run, r, WATER_COLLIDER_HEIGHT), solid_bit)
		for c in grid.width:
			match grid.tile_at(c, r):
				"T":
					_add_tree(root, c, r, maxf(level.tree_height, min_height), both, level)
				"R":
					var h := maxf(level.rock_height, min_height)
					_add_box(root, "Rock", Vector3(ROCK_SIZE, h, ROCK_SIZE),
						Vector3(c + 0.5, h / 2.0, r + 0.5), both, _material(level.rock_color, "", 0.0))
	return root


## Runs of consecutive tiles in row r whose character is in `chars`, as
## Vector2i(start column, length).
static func _runs(grid: RefCounted, r: int, chars: Array) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var start := -1
	for c in grid.width + 1:
		var hit: bool = c < grid.width and grid.tile_at(c, r) in chars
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
	shape.radius = TREE_RADIUS
	shape.height = height
	var body := _add_body(root, "Tree", shape, Vector3(c + 0.5, height / 2.0, r + 0.5), layers)
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.15
	trunk.bottom_radius = 0.2
	trunk.height = height * 0.7
	trunk.material = _material(level.trunk_color, "", 0.0)
	var trunk_node := MeshInstance3D.new()
	trunk_node.mesh = trunk
	trunk_node.position.y = -height / 2.0 + trunk.height / 2.0
	body.add_child(trunk_node)
	var crown := SphereMesh.new()
	crown.radius = TREE_RADIUS
	crown.height = TREE_RADIUS * 1.6
	crown.material = _material(level.crown_color, "", 0.0)
	var crown_node := MeshInstance3D.new()
	crown_node.mesh = crown
	crown_node.position.y = height / 2.0 - crown.height / 2.0
	body.add_child(crown_node)
