extends StaticBody3D
## A stone guard with three poses: head bowed, head raised, blade lifted. It
## grinds from one to the next in small jerks, and only while watching_hall.gd
## lets it: caught in the light halfway, it stops as it is. It blocks walking,
## not sight.

enum Pose { BOWED, RAISED, LIFTED }

const DarkPictures := preload("res://scripts/level/dark_pictures.gd")
const LightCard := preload("res://systems/vision/light_card.gd")
const PICTURES := ["res://assets/characters/statue_bowed.png", "res://assets/characters/statue_raised.png", "res://assets/characters/statue_blade.png"]
## The pictures between them (drawn by tools/make_statue_moves.gd). Without
## them it goes straight from pose to pose.
const MOVES := ["res://assets/characters/statue_move_1.png", "res://assets/characters/statue_move_2.png", "res://assets/characters/statue_move_3.png", "res://assets/characters/statue_move_4.png", "res://assets/characters/statue_move_5.png"]
const GROUP := "watching_statues"

## The last pose it reached.
var pose := Pose.BOWED
## True when it faces left on the screen.
var flipped := false
## The picture it shows now, in the order it goes through them, and the ones
## that are a pose.
var step := 0
var _steps: Array[Texture2D] = []
var _pose_steps := [0, 1, 2]
var _to_next := 0.0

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
		for path: String in pictures:
			_steps.append(load(path))
		if MOVES.all(func(path: String) -> bool: return ResourceLoader.exists(path)):
			var moves: Array = MOVES.map(func(path: String) -> Texture2D: return load(path))
			_steps.assign([_steps[0]] + moves.slice(0, 2) + [_steps[1]] + moves.slice(2) + [_steps[2]])
			_pose_steps = [0, 3, 7]
		add_child(_sprite)
		add_to_group(LightCard.GROUP)
	else:
		_build_blocks()
	take_pose(Pose.BOWED, false)
	add_to_group(DarkPictures.GROUP)


## Stands in `new_pose` at once.
func take_pose(new_pose: Pose, face_left: bool) -> void:
	pose = new_pose
	flipped = face_left and pose != Pose.BOWED
	step = _pose_steps[pose]
	_to_next = 0.0
	_show_step()


## Moves on toward `new_pose` for `delta` seconds. To face the other way it goes
## back to where it looks straight ahead, and turns from there. True once it is there.
func move_toward_pose(new_pose: Pose, face_left: bool, delta: float) -> bool:
	var left := face_left and new_pose != Pose.BOWED
	var target: int = _pose_steps[new_pose]
	if step == target and flipped == left:
		return true
	_to_next += delta
	while _to_next >= _config.statue_step_seconds and not (step == target and flipped == left):
		_to_next -= _config.statue_step_seconds
		if step == 0:
			flipped = left
		step += signi((target if flipped == left else 0) - step)
	var there := step == target and flipped == left
	if there:
		_to_next = 0.0
	if step in _pose_steps:
		pose = _pose_steps.find(step) as Pose
	_show_step()
	# Stone on stone: it shakes a little with every jerk.
	if _sprite and not there:
		_sprite.offset.x += (1.0 if step % 2 == 0 else -1.0) * _config.statue_shake_tiles / _sprite.pixel_size
	return there


## Settles where it is, in the middle of a move.
func freeze() -> void:
	_to_next = 0.0
	_show_step()


## How long the longest move takes: from one side to the other with the blade up.
func longest_move_seconds() -> float:
	return (_pose_steps[Pose.LIFTED] * 2 + 1) * _config.statue_step_seconds


func _show_step() -> void:
	var side := -1.0 if flipped else 1.0
	if _sprite == null:
		_head.position.x = 0.0 if pose == Pose.BOWED else 0.08 * side
		_head.position.y = 1.05 if pose == Pose.BOWED else 1.15
		_blade.rotation.z = 0.0 if pose != Pose.LIFTED else PI / 2.0
		_blade.position = Vector3(0, 0.55, 0.28) if pose != Pose.LIFTED else Vector3(0.45 * side, 0.75, 0.28)
		return
	var picture := _steps[step]
	_sprite.texture = picture
	_sprite.flip_h = flipped
	_sprite.pixel_size = _config.statue_height_tiles / float(picture.get_height())
	# The lifted blade makes its pictures wider on one side; keep the base still.
	var lifting: bool = step > _pose_steps[Pose.RAISED]
	var shift: float = _config.statue_blade_shift * picture.get_width() * side if lifting else 0.0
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
