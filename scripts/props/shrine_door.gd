extends StaticBody3D
## The shrine's door: a tall slab of dark stone between two posts, set in front
## of the wall tiles it covers, facing down on the map (toward the camera). Closed
## for now. Behind it, `add_body` puts the stepped stone building it belongs to.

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
	_add_block(Vector3(wide - post * 2.0, tall * 0.9, 0.7), Vector3(0.0, tall * 0.45, 0.35), level.shrine_door_color, level)
	# The seam between its two halves.
	_add_block(Vector3(0.06, tall * 0.88, 0.02), Vector3(0.0, tall * 0.44, 0.71), level.shrine_door_color.darkened(0.7), level)
	for side in [-1.0, 1.0]:
		_add_block(Vector3(post, tall, 1.6), Vector3(side * (wide - post) / 2.0, tall / 2.0, 0.0), level.wall_color, level)
	_add_block(Vector3(wide + 0.3, tall * 0.2, 1.8), Vector3(0.0, tall, 0.0), level.wall_color, level)


## The building over the wall tiles `low` to `high`: a high base, and steps that
## draw back from the front and the left. Its other two sides are the map's
## edge, so they stay straight. Only the look; the wall tiles do the blocking.
func add_body(low: Vector2i, high: Vector2i, level: Resource) -> void:
	# A little outside the wall tiles, so their faces never show through.
	var left := low.x - 0.04
	var right := high.x + 1.04
	var back := low.y - 0.04
	var front := high.y + 1.04
	var bottom := 0.0
	var tall: float = level.shrine_body_height
	for i in level.shrine_steps + 1:
		if right - left < 1.0 or front - back < 1.0:
			break
		var size := Vector3(right - left, tall, front - back)
		var middle := Vector3((left + right) / 2.0, bottom + tall / 2.0, (back + front) / 2.0)
		var color: Color = level.wall_color.darkened(0.06 * i)
		_add_block(size, middle - position, color, level)
		# A rim that juts out over the front and the left.
		_add_block(Vector3(size.x + 0.12, 0.22, size.z + 0.12), middle - position + Vector3(-0.06, tall / 2.0, 0.06), color.lightened(0.08), level)
		bottom += tall
		tall = level.shrine_step_height
		left += level.shrine_step_inset
		front -= level.shrine_step_inset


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
