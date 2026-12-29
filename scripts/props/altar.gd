extends StaticBody3D
## The altar with the dull sword lying on it. Blocks walking, not sight. It
## can be talked to like a villager: close, and looking at it. Pressing
## Interact plays the scene from the map's companion file, while its
## conditions pass.

const DarkPictures := preload("res://scripts/level/dark_pictures.gd")
const SWORD_PICTURE := "res://assets/characters/nilpauyki_dormant.png"

## A name for the dialog box and the prompt code that treat it like a villager.
var id := "Altar"
## {scene, when, unless}, from the companion file.
var entry: Dictionary = {}
var talking := false

var _sword: Node3D


## Builds the stone block and the sword on top. `layers` is the solid bit.
func setup(cell: Vector2i, layers: int, material: Material, picture_path := SWORD_PICTURE) -> void:
	name = "Altar"
	collision_layer = layers
	collision_mask = 0
	position = Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)
	var size := Vector3(0.9, 0.5, 0.9)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position.y = size.y / 2.0
	add_child(shape)
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var block := MeshInstance3D.new()
	block.mesh = mesh
	block.position.y = size.y / 2.0
	add_child(block)
	for step in [Vector2(1.7, 0.08), Vector2(1.3, 0.17)]:
		var tread := BoxMesh.new()
		tread.size = Vector3(step.x, step.y, step.x)
		tread.material = material
		var tread_node := MeshInstance3D.new()
		tread_node.name = "Step"
		tread_node.mesh = tread
		tread_node.position.y = step.y / 2.0
		add_child(tread_node)
	_sword = _build_sword(size.y, picture_path)
	add_child(_sword)
	add_to_group("npcs")
	add_to_group(DarkPictures.GROUP)


func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


func head_height() -> float:
	return 1.1


## The altar's scene while its conditions pass, or "".
func current_scene(story: RefCounted) -> String:
	if entry.is_empty() or not story.passes(entry["when"], entry["unless"]):
		return ""
	return entry["scene"]


## Nothing to turn; the altar only keeps the flag the game reads.
func face(_target: Vector3) -> void:
	talking = true


func stop_facing() -> void:
	talking = false


## Shows or hides the sword lying on the altar.
func set_sword_present(on: bool) -> void:
	_sword.visible = on


func sword_present() -> bool:
	return _sword.visible


func uses_picture() -> bool:
	return _sword is Sprite3D


## The sword is a picture; the altar under it takes the room's light.
func show_light(amount: float) -> void:
	if _sword is Sprite3D:
		_sword.modulate = Color(amount, amount, amount)


func brightness() -> float:
	return (_sword as Sprite3D).modulate.r if _sword is Sprite3D else 1.0


func _build_sword(altar_height: float, picture_path: String) -> Node3D:
	if ResourceLoader.exists(picture_path):
		var texture: Texture2D = load(picture_path)
		var sprite := Sprite3D.new()
		sprite.name = "DormantSword"
		sprite.texture = texture
		sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sprite.shaded = false
		sprite.pixel_size = 0.8 / float(texture.get_height())
		sprite.offset = Vector2(0.0, texture.get_height() / 2.0)
		sprite.position.y = altar_height
		return sprite
	# No picture yet: a thin grey blade lying across the altar.
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.12, 0.05, 0.7)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.55, 0.55, 0.58)
	mesh.material = material
	var blade := MeshInstance3D.new()
	blade.name = "DormantSword"
	blade.mesh = mesh
	blade.position.y = altar_height + 0.03
	return blade
