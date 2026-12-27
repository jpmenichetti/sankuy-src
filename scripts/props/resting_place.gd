extends Node3D
## A place where Ulun can close his eyes and get his hearts back: a flat stone
## on a patch that is still green, a mossy stone bench, or a bed. He can walk
## over it. This is only the thing itself; the rest is in player/rest.gd.

const Chest := preload("res://scripts/props/chest.gd")
const Rock := preload("res://scripts/props/ancient_wall.gd")
const VillageProps := preload("res://scripts/props/village_props.gd")
const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
const WOOD_TEXTURE := "res://assets/textures/wood.png"

var prompt := "Rest"
var kind := ""
## Asked before the prompt shows: false while an enemy is near.
var allowed: Callable
## How high the seat is, in tiles.
var seat := 0.0


func setup(cell: Vector2i, place_kind: String, config: Resource, level: Resource) -> void:
	name = "RestingPlace"
	kind = place_kind
	position = Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)
	var stone := _material(config.stone_color, STONE_TEXTURE)
	var green := _material(config.green_color, "")
	match kind:
		"stone":
			seat = 0.26
			_add_disc(config.green_radius_tiles, 0.02, green, 24)
			_add_disc(0.55, seat, stone, 9)
			_add_disc(0.45, seat + 0.03, _material(config.stone_color, ""), 8)
			_add_tufts(cell, config, level)
		"bench":
			seat = 0.35
			_add_box(Vector3(1.0, seat, 0.55), Vector3(0, seat / 2.0, 0), stone)
			_add_box(Vector3(0.5, 0.04, 0.4), Vector3(-0.2, seat + 0.02, 0.05), green)
			_add_box(Vector3(0.35, 0.03, 0.02), Vector3(0.25, seat * 0.7, 0.28), green)
		"bed":
			seat = 0.3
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


## Tufts of green grass around the stone, the same every time for one cell.
func _add_tufts(cell: Vector2i, config: Resource, level: Resource) -> void:
	var rng := Rock.rng_for(cell, 71)
	for i in 7:
		var tuft := VillageProps.tall_grass(cell + Vector2i(i, 0), level)
		var around: Vector2 = Vector2.from_angle(TAU * (i + rng.randf() * 0.6) / 7.0) * config.green_radius_tiles * rng.randf_range(0.65, 0.9)
		tuft.position = Vector3(around.x, 0.0, around.y)
		tuft.scale = Vector3.ONE * rng.randf_range(0.45, 0.7)
		add_child(tuft)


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


static func _material(color: Color, texture_path: String) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	if texture_path != "" and ResourceLoader.exists(texture_path):
		# The picture gives the grain and the color tints it, a little lighter.
		material.albedo_texture = load(texture_path)
		material.albedo_color = color.lightened(0.2)
		material.uv1_triplanar = true
		material.uv1_world_triplanar = true
	return material
