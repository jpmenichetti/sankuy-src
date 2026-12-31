extends RefCounted
## The two pictures of one person: its own sprite, drawn sharp where the cone
## sees it, and a soft copy (a child of it, so it bobs and turns with it) drawn
## over the dimming for the rest.

const SHARP := preload("res://systems/vision/person_sharp.gdshader")
const SOFT := preload("res://systems/vision/person_soft.gdshader")
## Drawn after the dimming (0) and before fog shapes, arcs and the spirit.
const SOFT_PRIORITY := 5
## The height of the soft picture's copy. The shader blurs it, so it only has to
## be small enough to sample smoothly.
const COPY_ROWS := 128
## A recolored picture keeps more, without blending, so its key colors stay pure.
const KEY_COPY_ROWS := 256

static var _copies := {}
static var _shapes := {}

var sprite: SpriteBase3D
var sharp := ShaderMaterial.new()
var soft := ShaderMaterial.new()
var soft_sprite := Sprite3D.new()


func _init(of: SpriteBase3D) -> void:
	sprite = of
	sharp.shader = SHARP
	soft.shader = SOFT
	soft.render_priority = SOFT_PRIORITY
	# A recolored villager keeps its palette in both pictures.
	var recolor := sprite.material_override as ShaderMaterial
	if recolor != null:
		for material in [sharp, soft]:
			material.set_shader_parameter("recolor", true)
			for parameter in ["palette_green", "palette_blue", "tolerance"]:
				material.set_shader_parameter(parameter, recolor.get_shader_parameter(parameter))
	sprite.material_override = sharp
	soft_sprite.name = "Soft"
	soft_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	soft_sprite.shaded = false
	soft_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	soft_sprite.material_override = soft
	sprite.add_child(soft_sprite)


## Follows the sprite's picture of this frame and sets `values` on both.
func update(values: Dictionary) -> void:
	var texture := current_texture(sprite)
	if texture == null:
		return
	sharp.set_shader_parameter("texture_albedo", texture)
	sharp.set_shader_parameter("texture_keys", texture)
	var copy := soft_copy(texture, soft.get_shader_parameter("recolor") == true)
	var grow := float(texture.get_height()) / float(copy.get_height())
	soft_sprite.texture = copy
	soft_sprite.pixel_size = sprite.pixel_size * grow
	soft_sprite.offset = sprite.offset / grow
	soft_sprite.flip_h = sprite.flip_h
	soft_sprite.modulate = sprite.modulate
	soft.set_shader_parameter("texture_albedo", copy)
	soft.set_shader_parameter("texture_keys", copy)
	for key in values:
		sharp.set_shader_parameter(key, values[key])
		soft.set_shader_parameter(key, values[key])


## The picture a sprite shows this frame, or null.
static func current_texture(of: SpriteBase3D) -> Texture2D:
	if of is Sprite3D:
		return of.texture
	if of is AnimatedSprite3D and of.sprite_frames:
		return of.sprite_frames.get_frame_texture(of.animation, of.frame)
	return null


## A small copy of a picture for the soft shader, made once.
static func soft_copy(texture: Texture2D, keyed := false) -> Texture2D:
	var key := [texture, keyed]
	if _copies.has(key):
		return _copies[key]
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	var rows := mini(KEY_COPY_ROWS if keyed else COPY_ROWS, image.get_height())
	var columns := maxi(roundi(float(image.get_width()) * rows / image.get_height()), 1)
	image.resize(columns, rows, Image.INTERPOLATE_NEAREST if keyed else Image.INTERPOLATE_TRILINEAR)
	var copy := ImageTexture.create_from_image(image)
	_copies[key] = copy
	return copy


## The picture blurred past any detail, for the shape left where someone was.
static func shape_copy(texture: Texture2D, detail_rows: int) -> Texture2D:
	var key := [texture, detail_rows]
	if _shapes.has(key):
		return _shapes[key]
	var image := soft_copy(texture).get_image()
	var size := image.get_size()
	var rows := clampi(detail_rows, 1, size.y)
	image.resize(maxi(roundi(float(size.x) * rows / size.y), 1), rows, Image.INTERPOLATE_BILINEAR)
	image.resize(size.x, size.y, Image.INTERPOLATE_BILINEAR)
	var copy := ImageTexture.create_from_image(image)
	_shapes[key] = copy
	return copy
