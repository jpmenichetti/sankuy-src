extends Node3D
## How a deer looks: its picture (side or front, poisoned or healed), or a few
## grey blocks while the art is missing. Also draws the faint, detail-less
## shape a hidden deer shows in the fog.
##
## Reveal states come from the enemy reveal pass: shown, fog or hidden.

const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")
const CHARACTER_DIR := "res://assets/characters/"
## Drawn after the dimming quad (which has priority 0), so fog shapes stay
## faint instead of disappearing under it.
const FOG_RENDER_PRIORITY := 10
const POISONED_COLOR := Color(0.55, 0.53, 0.52)
const HEALED_COLOR := Color(0.62, 0.36, 0.2)

static var _blurred := {}
static var _figure_heights := {}

var config: Resource
var reveal_state: int = EnemyReveal.SHOWN

var _textures := {}
var _sprite: Sprite3D
var _fog: Sprite3D
var _blocks: Node3D
var _block_material: StandardMaterial3D
var _fog_material: StandardMaterial3D
var _healed := false
var _heal_time := -1.0
var _pose_time := 0.0
var _pose := ""
var _opacity := 0.25


func setup(deer_config: Resource) -> void:
	config = deer_config
	for key in ["poisoned_side", "poisoned_front", "healed_side"]:
		var path := CHARACTER_DIR + "deer_%s.png" % key
		if ResourceLoader.exists(path):
			_textures[key] = load(path)
	if _textures.has("poisoned_side"):
		_build_sprites()
	else:
		_build_blocks()


## Called every physics frame with the way the deer faces and its state.
## `pose` is "warning", "dazed" or "" and only changes the squash.
func update(facing: Vector2, pose: String, delta: float) -> void:
	_pose_time = _pose_time + delta if pose == _pose else 0.0
	_pose = pose
	var squash := Vector3.ONE
	if pose == "warning":
		var crouch: float = config.warning_squash
		squash = Vector3(1.0 + crouch * 0.6, 1.0 - crouch, 1.0) # head down, ready to charge
	elif pose == "dazed":
		var wobble: float = sin(_pose_time * TAU * 2.0) * config.dazed_wobble
		squash = Vector3(1.0 + wobble, 1.0 - wobble, 1.0)
	if _heal_time >= 0.0:
		_heal_time += delta
		var t := clampf(_heal_time / maxf(config.heal_seconds, 0.001), 0.0, 1.0)
		squash *= 1.0 + config.heal_pop * sin(PI * t) # a little pop as the grey burns off
		if _block_material:
			_block_material.albedo_color = POISONED_COLOR.lerp(HEALED_COLOR, t)
	if _sprite:
		_show_view(facing)
		_sprite.scale = squash
		_fog.scale = squash
	elif _blocks:
		_blocks.rotation.y = atan2(-facing.y, facing.x)
		_blocks.scale = squash


## Shown, drawn as a fog shape with the given opacity, or hidden.
func set_reveal(state: int, opacity: float) -> void:
	reveal_state = state
	_opacity = opacity
	if _sprite:
		_sprite.visible = state == EnemyReveal.SHOWN
		_fog.visible = state == EnemyReveal.FOG
		_fog.modulate = Color(ConfigStore.vision.fog_shape_color, opacity)
	elif _blocks:
		_blocks.visible = state != EnemyReveal.HIDDEN
		_fog_material.albedo_color = Color(ConfigStore.vision.fog_shape_color, opacity)
		for mesh in _blocks.get_children():
			mesh.material_override = _fog_material if state == EnemyReveal.FOG else null


## Starts the grey burning off.
func heal() -> void:
	_healed = true
	_heal_time = 0.0
	if _sprite and _textures.has("healed_side"):
		_set_texture(_textures["healed_side"])


func _show_view(facing: Vector2) -> void:
	var camera := get_viewport().get_camera_3d()
	var right := Vector3.RIGHT
	var back := Vector3.BACK
	if camera:
		right = Vector3(camera.global_basis.x.x, 0, camera.global_basis.x.z).normalized()
		back = Vector3(camera.global_basis.z.x, 0, camera.global_basis.z.z).normalized()
	var f := Vector3(facing.x, 0, facing.y)
	var across := f.dot(right)
	var toward_camera := f.dot(back)
	var key := "healed_side" if _healed and _textures.has("healed_side") else "poisoned_side"
	if not _healed and toward_camera > 0.75 and _textures.has("poisoned_front"):
		key = "poisoned_front"
	_set_texture(_textures[key])
	if key != "poisoned_front":
		_sprite.flip_h = across < 0.0
		_fog.flip_h = _sprite.flip_h


func _set_texture(texture: Texture2D) -> void:
	if _sprite.texture == texture:
		return
	_sprite.texture = texture
	_fog.texture = _blurred_copy(texture, ConfigStore.vision.fog_shape_blur)
	# Sized by the figure, not the canvas, so every view stands the same height.
	_sprite.pixel_size = config.sprite_height_tiles / _figure_height(texture)
	_fog.pixel_size = _sprite.pixel_size
	_sprite.offset = Vector2(0.0, texture.get_height() / 2.0) # hooves on the origin
	_fog.offset = _sprite.offset


func _build_sprites() -> void:
	_sprite = _new_sprite()
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_fog = _new_sprite()
	_fog.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	_fog.transparent = true
	_fog.render_priority = FOG_RENDER_PRIORITY
	_fog.visible = false
	_set_texture(_textures["poisoned_side"])


func _new_sprite() -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.shaded = false
	sprite.centered = true
	add_child(sprite)
	return sprite


## Height in pixels of the drawn figure inside its canvas, measured once.
static func _figure_height(texture: Texture2D) -> float:
	if not _figure_heights.has(texture):
		var image := texture.get_image()
		if image.is_compressed():
			image.decompress()
		_figure_heights[texture] = float(maxi(image.get_used_rect().size.y, 1))
	return _figure_heights[texture]


## A soft copy of a picture for the fog shape, made once per picture and
## blur amount.
static func _blurred_copy(texture: Texture2D, blur: int) -> Texture2D:
	var key := [texture, blur]
	if _blurred.has(key):
		return _blurred[key]
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	var w := image.get_width()
	var h := image.get_height()
	image.resize(maxi(w / blur, 1), maxi(h / blur, 1), Image.INTERPOLATE_BILINEAR)
	image.resize(w, h, Image.INTERPOLATE_BILINEAR)
	var copy := ImageTexture.create_from_image(image)
	_blurred[key] = copy
	return copy


func _build_blocks() -> void:
	_blocks = Node3D.new()
	add_child(_blocks)
	_block_material = StandardMaterial3D.new()
	_block_material.albedo_color = POISONED_COLOR
	_fog_material = StandardMaterial3D.new()
	_fog_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_fog_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_fog_material.render_priority = FOG_RENDER_PRIORITY
	var h: float = config.body_height
	# Body, neck and head, then four legs; the deer faces +x.
	_block(Vector3(0.8, 0.35, 0.32), Vector3(0.0, h * 0.62, 0.0))
	_block(Vector3(0.16, 0.35, 0.16), Vector3(0.36, h * 0.85, 0.0))
	_block(Vector3(0.3, 0.2, 0.22), Vector3(0.48, h * 1.0, 0.0))
	for x in [-0.3, 0.3]:
		for z in [-0.1, 0.1]:
			_block(Vector3(0.09, h * 0.45, 0.09), Vector3(x, h * 0.225, z))


func _block(size: Vector3, at: Vector3) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _block_material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	_blocks.add_child(node)
