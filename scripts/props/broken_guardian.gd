extends StaticBody3D
## A broken stone guardian: a card standing on the floor, mirrored so the
## fallen blade points toward the altar. Blocks walking, not sight.
## The picture's blade points right, so a guardian to the left of the altar
## shows as it is and one to the right is flipped.

const DarkPictures := preload("res://scripts/level/dark_pictures.gd")
const PICTURE := "res://assets/characters/guardian_broken.png"
const HEIGHT_TILES := 1.1
const LightCard := preload("res://systems/vision/light_card.gd")

var cell := Vector2i.ZERO
var flipped := false
var uses_picture := false


## True when a guardian at `at` must be flipped to face an altar at `altar`
## (null when there is none).
static func is_flipped(at: Vector2i, altar: Variant) -> bool:
	return altar != null and altar.x < at.x


## The picture as the dimming sees it.
func card() -> Dictionary:
	var sprite := get_node_or_null("Picture") as Sprite3D
	return LightCard.from_sprite(sprite) if sprite else {}


func setup(at: Vector2i, altar: Variant, layers: int, picture_path := PICTURE) -> void:
	cell = at
	name = "Guardian"
	flipped = is_flipped(at, altar)
	collision_layer = layers
	collision_mask = 0
	position = Vector3(at.x + 0.5, 0.0, at.y + 0.5)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.8, 0.8, 0.8)
	shape.shape = box
	shape.position.y = 0.4
	add_child(shape)
	if ResourceLoader.exists(picture_path):
		var texture: Texture2D = load(picture_path)
		var sprite := Sprite3D.new()
		sprite.name = "Picture"
		sprite.texture = texture
		sprite.flip_h = flipped
		sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sprite.shaded = false
		sprite.pixel_size = HEIGHT_TILES / float(texture.get_height())
		sprite.offset = Vector2(0.0, texture.get_height() / 2.0)
		add_child(sprite)
		add_to_group(LightCard.GROUP)
		add_to_group(DarkPictures.GROUP)
		uses_picture = true
		return
	# No picture yet: a few grey blocks, the long one pointing at the altar.
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.5, 0.5, 0.52)
	for part in [[Vector3(0.5, 0.5, 0.5), Vector3(0, 0.25, 0)], [Vector3(0.6, 0.12, 0.16), Vector3(-0.1 if flipped else 0.1, 0.06, 0.38)]]:
		var mesh := BoxMesh.new()
		mesh.size = part[0]
		mesh.material = material
		var block := MeshInstance3D.new()
		block.mesh = mesh
		block.position = part[1]
		add_child(block)


func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


func show_light(amount: float) -> void:
	var sprite: Sprite3D = get_node("Picture")
	sprite.modulate = Color(amount, amount, amount)


func brightness() -> float:
	return (get_node("Picture") as Sprite3D).modulate.r
