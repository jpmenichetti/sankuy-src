extends StaticBody3D
## A place where Ulun can close his eyes and get his hearts back: a flat stone
## on a patch that is still green (painted by ground.gd), a mossy stone bench, or a bed. It blocks
## walking, not sight. This is only the thing itself; the rest is in player/rest.gd.

const Chest := preload("res://scripts/props/chest.gd")
const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
## How high it stops Ulun and the deer, whatever it looks like.
const SOLID_HEIGHT := 0.6
const GRASS_TEXTURE := "res://assets/textures/grass.png"
const MOSSY_SHADER := preload("res://scripts/props/mossy_stone.gdshader")
const WOOD_TEXTURE := "res://assets/textures/wood.png"

var prompt := "Rest"
var kind := ""
## Asked before the prompt shows: false while an enemy is near.
var allowed: Callable
## How high the seat is, in tiles.
var seat := 0.0


func setup(cell: Vector2i, place_kind: String, config: Resource, layers: int) -> void:
	name = "RestingPlace"
	kind = place_kind
	collision_layer = layers
	collision_mask = 0
	position = Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)
	var stone := _material(config.stone_color, STONE_TEXTURE)
	match kind:
		"stone":
			seat = 0.26
			_add_disc(0.55, seat, stone, 9)
			# One slab: the same picture, much larger, so its joints read as cracks.
			_add_disc(0.45, seat + 0.03, _material(config.stone_color, STONE_TEXTURE, config.slab_texture_scale), 8)
			var round := CylinderShape3D.new()
			round.radius = 0.5
			_add_shape(round)
		"bench":
			seat = 0.35
			_add_solid_box(Vector2(1.0, 0.55))
			# A thick slab with a worn edge on two blocks.
			var mossy := _mossy(config, seat)
			_add_box(Vector3(1.06, 0.13, 0.6), Vector3(0, seat - 0.065, 0), mossy)
			_add_box(Vector3(1.0, 0.04, 0.54), Vector3(0, seat - 0.15, 0), mossy)
			for side: float in [-1.0, 1.0]:
				_add_box(Vector3(0.24, seat - 0.17, 0.46), Vector3(side * 0.33, (seat - 0.17) / 2.0, 0), mossy)
		"bed":
			seat = 0.3
			_add_solid_box(Vector2(0.95, 0.95))
			var wood := _material(config.wood_color, WOOD_TEXTURE)
			_add_box(Vector3(0.95, seat, 0.95), Vector3(0, seat / 2.0, 0), wood)
			_add_box(Vector3(0.85, 0.08, 0.9), Vector3(0.05, seat + 0.04, 0), _material(config.blanket_color, ""))
			_add_box(Vector3(0.3, 0.12, 0.7), Vector3(-0.3, seat + 0.1, 0), _material(Color(0.9, 0.87, 0.8), ""))
	add_to_group(Chest.GROUP)


func can_use() -> bool:
	return not allowed.is_valid() or allowed.call()


func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


func head_height() -> float:
	return seat + 0.6


func _add_solid_box(size: Vector2) -> void:
	var box := BoxShape3D.new()
	box.size = Vector3(size.x, SOLID_HEIGHT, size.y)
	_add_shape(box)


func _add_shape(shape: Shape3D) -> void:
	if shape is CylinderShape3D:
		shape.height = SOLID_HEIGHT
	var node := CollisionShape3D.new()
	node.shape = shape
	node.position.y = SOLID_HEIGHT / 2.0
	add_child(node)


func _add_disc(radius: float, height: float, material: Material, sides: int) -> void:
	if radius <= 0.0:
		return
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.96
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	mesh.material = material
	_add_mesh(mesh, Vector3(0, height / 2.0, 0))


func _add_box(size: Vector3, at: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	_add_mesh(mesh, at)


func _add_mesh(mesh: Mesh, at: Vector3) -> void:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	add_child(node)


## Stone with moss that grows down from the top at `top` tiles.
static func _mossy(config: Resource, top: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = MOSSY_SHADER
	for picture in [["stone", STONE_TEXTURE], ["grass", GRASS_TEXTURE]]:
		if ResourceLoader.exists(picture[1]):
			material.set_shader_parameter(picture[0], load(picture[1]))
	material.set_shader_parameter("stone_color", config.stone_color)
	material.set_shader_parameter("moss_color", config.green_color)
	material.set_shader_parameter("stone_tiling", config.slab_texture_scale)
	material.set_shader_parameter("moss", config.moss_share)
	material.set_shader_parameter("top", top)
	return material


static func _material(color: Color, texture_path: String, texture_scale := 1.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	if texture_path != "" and ResourceLoader.exists(texture_path):
		# The picture gives the grain and the color tints it, a little lighter.
		material.albedo_texture = load(texture_path)
		material.albedo_color = color.lightened(0.2)
		material.uv1_scale = Vector3.ONE * texture_scale
		material.uv1_triplanar = true
		material.uv1_world_triplanar = true
	return material
