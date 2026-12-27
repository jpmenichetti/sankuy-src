extends StaticBody3D
## A stone guard that shows one of three poses, and never a movement between
## them: head bowed, head raised, blade lifted. watching_hall.gd decides when.
## It blocks walking, not sight.

enum Pose { BOWED, RAISED, LIFTED }

const LightCard := preload("res://systems/vision/light_card.gd")
const PICTURES := ["res://assets/characters/statue_bowed.png", "res://assets/characters/statue_raised.png", "res://assets/characters/statue_blade.png"]
const GROUP := "watching_statues"

var pose := Pose.BOWED
## True when it faces left on the screen.
var flipped := false

var _sprite: Sprite3D
var _config: Resource
var _head: Node3D
var _blade: Node3D


func setup(cell: Vector2i, config: Resource, layers: int, pictures: Array = PICTURES) -> void:
	name = "WatchingStatue"
	_config = config
	collision_layer = layers
	collision_mask = 0
	position = Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.75, 0.8, 0.75)
	shape.shape = box
	shape.position.y = 0.4
	add_child(shape)
	add_to_group(GROUP)
	if pictures.all(func(path: String) -> bool: return ResourceLoader.exists(path)):
		_sprite = Sprite3D.new()
		_sprite.name = "Picture"
		_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		_sprite.shaded = false
		_sprite.set_meta("pictures", pictures.map(func(path: String) -> Texture2D: return load(path)))
		add_child(_sprite)
		add_to_group(LightCard.GROUP)
	else:
		_build_blocks()
	take_pose(Pose.BOWED, false)


func take_pose(new_pose: Pose, face_left: bool) -> void:
	pose = new_pose
	flipped = face_left and pose != Pose.BOWED
	var side := -1.0 if flipped else 1.0
	if _sprite == null:
		_head.position.x = 0.0 if pose == Pose.BOWED else 0.08 * side
		_head.position.y = 1.05 if pose == Pose.BOWED else 1.15
		_blade.rotation.z = 0.0 if pose != Pose.LIFTED else PI / 2.0
		_blade.position = Vector3(0, 0.55, 0.28) if pose != Pose.LIFTED else Vector3(0.45 * side, 0.75, 0.28)
		return
	var picture: Texture2D = _sprite.get_meta("pictures")[pose]
	_sprite.texture = picture
	_sprite.flip_h = flipped
	_sprite.pixel_size = _config.statue_height_tiles / float(picture.get_height())
	# The lifted blade makes its picture wider on one side; keep the base still.
	var shift: float = _config.statue_blade_shift * picture.get_width() * side if pose == Pose.LIFTED else 0.0
	_sprite.offset = Vector2(shift, picture.get_height() / 2.0)


## A picture takes no light by itself, so it is told how bright to be (0 to 1).
func show_light(amount: float) -> void:
	if _sprite:
		_sprite.modulate = Color(amount, amount, amount)


func brightness() -> float:
	return _sprite.modulate.r if _sprite else 1.0


func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


func uses_picture() -> bool:
	return _sprite != null


func card() -> Dictionary:
	return LightCard.from_sprite(_sprite) if _sprite else {}


func _build_blocks() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.6, 0.56, 0.52)
	for part in [[Vector3(0.75, 0.2, 0.75), Vector3(0, 0.1, 0)], [Vector3(0.42, 0.65, 0.35), Vector3(0, 0.55, 0)], [Vector3(0.38, 0.32, 0.36), Vector3(0, 1.05, 0)], [Vector3(0.1, 0.75, 0.06), Vector3(0, 0.55, 0.28)]]:
		var mesh := BoxMesh.new()
		mesh.size = part[0]
		mesh.material = material
		var node := MeshInstance3D.new()
		node.mesh = mesh
		node.position = part[1]
		add_child(node)
		if part[1].y > 1.0:
			_head = node
		_blade = node
