extends StaticBody3D
## The fallen pillar in front of one of the shrine door's eyes. It blocks
## walking and sight until the floor button sends it into the ground, for good.
## Which cell it closes on the map is the puzzle's to keep (story/door_puzzle.gd),
## because a level built ahead of time must not close it twice.

const STONE_TEXTURE := "res://assets/textures/stone_wall.png"

var cell := Vector2i.ZERO
var down := false

var _config: Resource


func setup(at: Vector2i, config: Resource, layers: int) -> void:
	name = "FallenPillar"
	cell = at
	_config = config
	collision_layer = layers
	collision_mask = 0
	position = Vector3(at.x + 0.5, 0.0, at.y + 0.5)
	var side: float = config.pillar_width_tiles
	var tall: float = config.pillar_height_tiles
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(side, tall, side)
	shape.shape = box
	shape.position.y = tall / 2.0
	add_child(shape)
	_build_look(side, tall)


## Slides into the ground over `seconds`, or is simply gone with 0.
func lower(seconds: float) -> void:
	if down:
		return
	down = true
	collision_layer = 0
	var depth: float = -_config.pillar_height_tiles - 0.1
	if seconds <= 0.0 or not is_inside_tree():
		position.y = depth
		visible = false
		return
	var tween := create_tween()
	tween.tween_property(self, "position:y", depth, seconds).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void: visible = false)


## Two courses of dressed stone with a broken top, lighter than the wall so it
## reads as something that doesn't belong where it is.
func _build_look(side: float, tall: float) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.8, 0.8, 0.78)
	material.roughness = 1.0
	if ResourceLoader.exists(STONE_TEXTURE):
		material.albedo_texture = load(STONE_TEXTURE)
		material.uv1_triplanar = true
		material.uv1_scale = Vector3.ONE * 0.45
	for part in [
		[Vector3(side, tall * 0.5, side), Vector3(0, tall * 0.25, 0), 0.0],
		[Vector3(side * 0.94, tall * 0.4, side * 0.94), Vector3(0.0, tall * 0.7, 0.0), 0.04],
		[Vector3(side * 0.62, tall * 0.14, side * 0.8), Vector3(-side * 0.12, tall * 0.93, 0.02), -0.12],
	]:
		var mesh := BoxMesh.new()
		mesh.size = part[0]
		mesh.material = material
		var node := MeshInstance3D.new()
		node.mesh = mesh
		node.position = part[1]
		node.rotation.y = part[2]
		add_child(node)
