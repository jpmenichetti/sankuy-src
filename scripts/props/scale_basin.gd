extends StaticBody3D
## The stone basin with the first scale. Grey water spills from it until the
## gold cone has rested on the scale long enough; then the scale is clean, and
## it lights the room until Ulun takes it.

const DarkPictures := preload("res://scripts/level/dark_pictures.gd")
const LightCard := preload("res://systems/vision/light_card.gd")
const Water := preload("res://scripts/props/water.gd")
const SHADER := preload("res://scripts/props/scale_clear.gdshader")
const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
const CLOUDED := "res://assets/ui/scale_clouded.png"
const BRIGHT := "res://assets/ui/scale_bright.png"
const RADIUS := 0.62
const HEIGHT := 0.42

## From 0 (all grey) to 1 (clean).
var clean := 0.0
## The scale is gone from it.
var taken := false
var _shines_by_itself := false

var _picture: MeshInstance3D
var _material: ShaderMaterial
var _light: OmniLight3D
var _config: Resource


func setup(cell: Vector2i, config: Resource, level: Resource, solid_bit: int) -> void:
	name = "ScaleBasin"
	_config = config
	position = Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)
	collision_layer = solid_bit
	collision_mask = 0
	add_to_group(LightCard.GROUP)
	add_to_group(DarkPictures.GROUP)
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = RADIUS * 0.8
	cylinder.height = 1.0
	shape.shape = cylinder
	shape.position.y = 0.5
	add_child(shape)
	var stone := _stone(level)
	var foot := CylinderMesh.new()
	foot.top_radius = RADIUS * 0.7
	foot.bottom_radius = RADIUS * 0.85
	foot.height = HEIGHT
	foot.radial_segments = 10
	_add_mesh(foot, stone, Vector3(0, HEIGHT / 2.0, 0), "Foot")
	var rim := TorusMesh.new()
	rim.inner_radius = RADIUS * 0.72
	rim.outer_radius = RADIUS
	rim.rings = 20
	rim.ring_segments = 8
	_add_mesh(rim, stone, Vector3(0, HEIGHT, 0), "Rim")
	# The water in it, and the thin sheet that runs down its right side.
	var water := Water.material(Vector2i.ONE, func(_cell: Vector2i) -> String: return "~", level)
	var pool := CylinderMesh.new()
	pool.top_radius = RADIUS * 0.8
	pool.bottom_radius = pool.top_radius
	pool.height = 0.02
	pool.material = water
	_add_mesh(pool, null, Vector3(0, HEIGHT + 0.03, 0), "WaterPool")
	var spill := BoxMesh.new()
	spill.size = Vector3(0.03, HEIGHT + 0.08, 0.34)
	spill.material = water
	_add_mesh(spill, null, Vector3(RADIUS + 0.0, HEIGHT / 2.0, 0), "WaterSpill")
	_build_picture()
	_light = OmniLight3D.new()
	_light.light_color = config.scale_color
	_light.omni_range = config.scale_light_tiles
	_light.position.y = 1.4
	add_child(_light)
	set_clean(0.0)


func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


func show_light(amount: float) -> void:
	_material.set_shader_parameter("shade", amount)


func brightness() -> float:
	var shade: Variant = _material.get_shader_parameter("shade")
	return 1.0 if shade == null else shade


## Nothing to hear: he has to look for it.
func scrape() -> void:
	pass


## How much of the look is over, from 0 to 1.
func show_gaze(share: float) -> void:
	set_clean(share)


func set_clean(share: float) -> void:
	clean = clampf(share, 0.0, 1.0)
	_material.set_shader_parameter("clean", clean)
	_light.light_energy = _config.scale_light_energy * clean
	_light.visible = clean > 0.0 and not taken


## Empty, with clear water and no light of its own.
func set_taken() -> void:
	taken = true
	_picture.visible = false
	set_clean(1.0)


## The scale rises from the water in its light and floats to the hand of
## `bearer`, then `done` is called.
func float_to(bearer: Node3D, done: Callable) -> void:
	var up: Vector3 = _picture.position + Vector3.UP * _config.take_rise_tiles
	var hand: Vector3 = to_local(bearer.global_position + Vector3.UP * _config.take_hand_tiles)
	_shines_by_itself = true
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(_picture, "position", up, _config.take_rise_seconds)
	tween.parallel().tween_property(_light, "position", up + Vector3.UP * 0.6, _config.take_rise_seconds)
	tween.tween_property(_picture, "position", hand, _config.take_fly_seconds)
	tween.parallel().tween_property(_light, "position", hand, _config.take_fly_seconds)
	tween.parallel().tween_property(_picture, "scale", Vector3.ONE * _config.take_hand_size, _config.take_fly_seconds)
	tween.tween_interval(_config.take_show_seconds)
	tween.tween_callback(done)


func card() -> Dictionary:
	return {"feet": global_position + Vector3.UP * (HEIGHT + 0.06), "sprite": _picture, "half_width": _config.scale_tiles * 0.5, "height": _config.scale_tiles, "drawn": not taken, "lit": _shines_by_itself}


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera != null:
		_picture.rotation.y = atan2(camera.global_basis.z.x, camera.global_basis.z.z)


func _build_picture() -> void:
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter("clouded", _load(CLOUDED, Color(0.5, 0.49, 0.5)))
	_material.set_shader_parameter("bright", _load(BRIGHT, Color(0.3, 0.7, 0.45)))
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * _config.scale_tiles
	quad.center_offset = Vector3(0, _config.scale_tiles / 2.0, 0)
	_picture = _add_mesh(quad, _material, Vector3(0, HEIGHT + 0.06, 0), "Scale")
	_picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The picture, or a plain rounded shield of one color while it is missing.
static func _load(path: String, color: Color) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var at := Vector2(x - 31.5, y - 24.0) / Vector2(25.0, 22.0 if y < 24 else 38.0)
			image.set_pixel(x, y, color if at.length() < 1.0 else Color.TRANSPARENT)
	return ImageTexture.create_from_image(image)


func _add_mesh(mesh: Mesh, material: Material, at: Vector3, part: String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = part
	node.mesh = mesh
	if material != null:
		node.material_override = material
	node.position = at
	add_child(node)
	return node


static func _stone(level: Resource) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = level.seal_color
	material.roughness = 1.0
	if ResourceLoader.exists(STONE_TEXTURE):
		material.albedo_texture = load(STONE_TEXTURE)
		material.uv1_triplanar = true
		material.uv1_scale = Vector3.ONE * level.texture_tiling * 2.0
	return material
