extends StaticBody3D
## A heart chest. It blocks walking, not sight. Interact opens it once, and an
## open chest stays open. This is only the chest and its pictures; what happens
## while it opens is in chest_opening.gd.

const DarkPictures := preload("res://scripts/level/dark_pictures.gd")
const LightCard := preload("res://systems/vision/light_card.gd")
const PICTURES := "res://assets/characters/chest_open_%d.png"
const FRAMES := 4
## Everything Interact works on that isn't a villager.
const GROUP := "usables"

## Its name in the map's companion file. The story remembers `chest:<id>`.
var id := ""
var prompt := "Open"
## True from the moment it starts opening.
var opened := false
## Which picture shows: 0 closed to 3 open and empty.
var frame := 0

var _sprite: AnimatedSprite3D
var _lid: Node3D


func setup(cell: Vector2i, chest_id: String, layers: int, pictures := PICTURES) -> void:
	name = "Chest"
	id = chest_id
	collision_layer = layers
	collision_mask = 0
	position = Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)
	var box := BoxShape3D.new()
	box.size = Vector3(0.9, 0.6, 0.9)
	var shape := CollisionShape3D.new()
	shape.shape = box
	shape.position.y = box.size.y / 2.0
	add_child(shape)
	if range(FRAMES).all(func(i: int) -> bool: return ResourceLoader.exists(pictures % i)):
		_build_sprite(pictures)
	else:
		_build_placeholder()
	add_to_group(GROUP)
	add_to_group(LightCard.GROUP)
	add_to_group(DarkPictures.GROUP)


## The story flag that remembers this chest is open.
static func flag(chest_id: String) -> String:
	return "chest:" + chest_id


func can_use() -> bool:
	return not opened and is_visible_in_tree()


## Open and empty, with no animation.
func show_open() -> void:
	opened = true
	show_frame(FRAMES - 1)


func show_frame(index: int) -> void:
	frame = index
	if _sprite:
		_sprite.frame = index
	else:
		_lid.rotation.x = -deg_to_rad(100.0) * index / (FRAMES - 1)


## Pushes the picture `shake` tiles to the side and stretches it by `stretch`.
func pose(shake: float, stretch: float) -> void:
	if _sprite:
		_sprite.offset.x = shake / _sprite.pixel_size
		_sprite.scale = Vector3(1.0 - stretch * 0.5, 1.0 + stretch, 1.0)
	else:
		_lid.position.x = shake


func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


func head_height() -> float:
	return ConfigStore.chest.height_tiles


func show_light(amount: float) -> void:
	if _sprite:
		_sprite.modulate = Color(amount, amount, amount)


func brightness() -> float:
	return _sprite.modulate.r if _sprite else 1.0


func uses_picture() -> bool:
	return _sprite != null


func card() -> Dictionary:
	return LightCard.from_sprite(_sprite) if _sprite else {}


func _build_sprite(pictures: String) -> void:
	var frames := SpriteFrames.new()
	for i in FRAMES:
		frames.add_frame("default", load(pictures % i))
	var height := frames.get_frame_texture("default", 0).get_height()
	_sprite = AnimatedSprite3D.new()
	_sprite.name = "Sprite"
	_sprite.sprite_frames = frames
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.shaded = false
	_sprite.pixel_size = ConfigStore.chest.height_tiles / float(height)
	_sprite.offset = Vector2(0.0, height / 2.0) # feet on the origin
	add_child(_sprite)


## A stone box with a lid on a hinge at the back.
func _build_placeholder() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = ConfigStore.chest.placeholder_color
	_add_box(self, Vector3(0.8, 0.45, 0.6), Vector3(0, 0.225, 0), material)
	_lid = Node3D.new()
	_lid.name = "Lid"
	_lid.position = Vector3(0, 0.45, -0.3)
	add_child(_lid)
	_add_box(_lid, Vector3(0.84, 0.2, 0.64), Vector3(0, 0.1, 0.3), material)


func _add_box(parent: Node3D, size: Vector3, at: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	parent.add_child(node)
