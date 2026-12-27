extends StaticBody3D
## The shrine's door: a tall slab of dark stone between two posts, set in front
## of the wall tiles it covers, facing down on the map (toward the camera). Closed for now.

const STONE_TEXTURE := "res://assets/textures/stone_wall.png"


func setup(low: Vector2i, high: Vector2i, level: Resource, layers: int) -> void:
	name = "ShrineDoor"
	add_to_group("shrine_doors")
	var wide := float(high.x - low.x + 1)
	var tall: float = level.shrine_door_height
	position = Vector3((low.x + high.x + 1) / 2.0, 0.0, low.y + 0.5)
	collision_layer = layers
	collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(wide, tall, 1.3)
	shape.shape = box
	shape.position.y = tall / 2.0
	add_child(shape)
	var post := wide * 0.16
	_add_block(Vector3(wide - post * 2.0, tall * 0.9, 0.7), Vector3(0.0, tall * 0.45, 0.2), level.shrine_door_color, level)
	# The seam between its two halves.
	_add_block(Vector3(0.06, tall * 0.88, 0.02), Vector3(0.0, tall * 0.44, 0.56), level.shrine_door_color.darkened(0.7), level)
	for side in [-1.0, 1.0]:
		_add_block(Vector3(post, tall, 1.6), Vector3(side * (wide - post) / 2.0, tall / 2.0, 0.0), level.wall_color, level)
	_add_block(Vector3(wide + 0.3, tall * 0.2, 1.8), Vector3(0.0, tall, 0.0), level.wall_color, level)


func _add_block(size: Vector3, at: Vector3, color: Color, level: Resource) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	if ResourceLoader.exists(STONE_TEXTURE):
		material.albedo_texture = load(STONE_TEXTURE)
		material.uv1_triplanar = true
		material.uv1_world_triplanar = true
		material.uv1_scale = Vector3.ONE * level.texture_tiling
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	add_child(node)
