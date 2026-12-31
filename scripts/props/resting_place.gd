extends StaticBody3D
## A place where Ulun can close his eyes and get his hearts back: a flat stone
## on a patch that is still green (painted by ground.gd), a mossy stone bench, or a bed. It blocks
## walking, not sight. This is only the thing itself; the rest is in player/rest.gd.

const Chest := preload("res://scripts/props/chest.gd")
const LightCard := preload("res://systems/vision/light_card.gd")
const STONE_TEXTURE := "res://assets/textures/stone_wall.png"
## How high it stops Ulun and the deer, whatever it looks like.
const SOLID_HEIGHT := 0.6
const GRASS_TEXTURE := "res://assets/textures/grass.png"
const MOSSY_SHADER := preload("res://scripts/props/mossy_stone.gdshader")
const WOOD_TEXTURE := "res://assets/textures/wood.png"

## The bed is longer than its tile: it reaches onto the one to the right.
const BED_TILES := 1.7
const BED_SHIFT := 0.36
## The ground each kind stands on, which `edge_distance` measures from.
const STONE_RADIUS := 0.5
const BENCH_SIZE := Vector2(1.0, 0.55)
const BED_SIZE := Vector2(BED_TILES, 0.95)
const LINEN := Color(0.84, 0.8, 0.7)
const GROUP := "resting_places"
## Him asleep under the blanket, standing on the bed to face the camera.
const ASLEEP := "res://assets/ui/farmer_sleep.png"
## Without that picture, the upper part of his sitting one is the sleeper's head.
const SLEEPER := "res://assets/characters/farmer_rest.png"
const SLEEPER_SHARE := 0.55

var prompt := "Rest"
var kind := ""
## Asked before the prompt shows: false while an enemy is near.
var allowed: Callable
## How high the seat is, in tiles.
var seat := 0.0
## Tests point it at a missing file.
var asleep_path := ASLEEP
var _sleeper: Node3D


func setup(cell: Vector2i, place_kind: String, config: Resource, layers: int) -> void:
	name = "RestingPlace"
	kind = place_kind
	collision_layer = layers
	collision_mask = 0
	position = Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)
	var stone := _material(config.stone_color, STONE_TEXTURE)
	match kind:
		"stone":
			seat = 0.26
			_add_disc(0.55, seat, stone, 9)
			# One slab: the same picture, much larger, so its joints read as cracks.
			_add_disc(0.45, seat + 0.03, _material(config.stone_color, STONE_TEXTURE, config.slab_texture_scale), 8)
			var round := CylinderShape3D.new()
			round.radius = STONE_RADIUS
			_add_shape(round)
		"bench":
			seat = 0.35
			_add_solid_box(BENCH_SIZE)
			# A thick slab with a worn edge on two blocks.
			var mossy := _mossy(config, seat)
			_add_box(Vector3(1.06, 0.13, 0.6), Vector3(0, seat - 0.065, 0), mossy)
			_add_box(Vector3(1.0, 0.04, 0.54), Vector3(0, seat - 0.15, 0), mossy)
			for side: float in [-1.0, 1.0]:
				_add_box(Vector3(0.24, seat - 0.17, 0.46), Vector3(side * 0.33, (seat - 0.17) / 2.0, 0), mossy)
		"bed":
			seat = 0.3
			_add_solid_box(BED_SIZE, BED_SHIFT)
			var wood := _material(config.wood_color, WOOD_TEXTURE)
			_add_box(Vector3(BED_TILES, 0.16, 0.95), Vector3(BED_SHIFT, seat - 0.08, 0), wood)
			for x: float in [-0.5, 0.5]:
				for z: float in [-0.42, 0.42]:
					_add_box(Vector3(0.1, seat, 0.1), Vector3(BED_SHIFT + x * (BED_TILES - 0.1), seat / 2.0, z), wood)
			_add_box(Vector3(0.08, 0.75, 0.95), Vector3(BED_SHIFT - BED_TILES / 2.0, 0.375, 0), wood)
			_add_box(Vector3(BED_TILES - 0.1, 0.1, 0.85), Vector3(BED_SHIFT, seat + 0.05, 0), _material(LINEN, ""))
			_add_box(Vector3(BED_TILES * 0.66, 0.06, 0.92), Vector3(BED_SHIFT + BED_TILES * 0.16, seat + 0.1, 0), _material(config.blanket_color, ""))
			_add_box(Vector3(0.34, 0.12, 0.62), Vector3(BED_SHIFT - BED_TILES * 0.36, seat + 0.14, 0), _material(LINEN.lightened(0.3), ""))
			_build_sleeper(config)
	add_to_group(Chest.GROUP)
	add_to_group(GROUP)


## Shows or hides him lying in the bed.
func set_sleeper(on: bool) -> void:
	if _sleeper != null:
		_sleeper.visible = on


## The sleeping picture, which the dimming leaves sharp like Ulun on his feet.
func billboard_card() -> Dictionary:
	var asleep: Sprite3D = _sleeper.get_node_or_null("Asleep") if _sleeper != null else null
	if asleep == null or not asleep.is_visible_in_tree():
		return {}
	return {"center": asleep.global_position, "half": asleep.texture.get_size() * asleep.pixel_size / 2.0, "picture": asleep.texture}


## Him asleep; while that picture is missing, his head on the pillow and the
## blanket raised over the rest of him.
func _build_sleeper(config: Resource) -> void:
	_sleeper = Node3D.new()
	_sleeper.name = "Sleeper"
	_sleeper.visible = false
	add_child(_sleeper)
	if ResourceLoader.exists(asleep_path):
		var asleep := Sprite3D.new()
		asleep.name = "Asleep"
		asleep.texture = load(asleep_path)
		asleep.pixel_size = config.sleeper_tiles / asleep.texture.get_width()
		asleep.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		asleep.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		asleep.shaded = false
		var toward: Vector3 = Vector3.ONE.normalized() * config.sleeper_lift_tiles
		asleep.position = Vector3(BED_SHIFT - BED_TILES * 0.18, seat + 0.12, 0) + toward
		_sleeper.add_child(asleep)
		add_to_group(LightCard.BILLBOARD_GROUP)
		return
	var hump := CapsuleMesh.new()
	hump.radius = 0.2
	hump.height = BED_TILES * 0.62
	var over := MeshInstance3D.new()
	over.mesh = hump
	over.material_override = _material(config.blanket_color, "")
	over.rotation.z = PI / 2.0
	over.scale = Vector3(0.75, 1.0, 1.35)
	over.position = Vector3(BED_SHIFT + BED_TILES * 0.17, seat + 0.13, 0)
	_sleeper.add_child(over)
	if not ResourceLoader.exists(SLEEPER):
		return
	var picture: Texture2D = load(SLEEPER)
	var head := Sprite3D.new()
	head.name = "Head"
	head.texture = picture
	head.region_enabled = true
	head.region_rect = Rect2(0, 0, picture.get_width(), picture.get_height() * SLEEPER_SHARE)
	head.pixel_size = config.sitting_height_tiles / float(picture.get_height())
	head.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	head.shaded = false
	# Lying on his back: up in the picture is toward the pillow.
	head.basis = Basis(Vector3.FORWARD, Vector3.LEFT, Vector3.UP)
	head.position = Vector3(BED_SHIFT - BED_TILES * 0.33, seat + 0.24, 0)
	_sleeper.add_child(head)


func can_use() -> bool:
	return not allowed.is_valid() or allowed.call()


func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


## How far `point` (on the ground) is from the edge of what is drawn.
func edge_distance(point: Vector2) -> float:
	var from := point - ground_position()
	if kind == "stone":
		return maxf(from.length() - STONE_RADIUS, 0.0)
	var size := BED_SIZE if kind == "bed" else BENCH_SIZE
	from.x -= BED_SHIFT if kind == "bed" else 0.0
	return (from.abs() - size / 2.0).max(Vector2.ZERO).length()


## True when `point` is not behind it, as seen by a camera that lies `toward`
## from it on the ground.
func is_in_front(point: Vector2, toward: Vector2) -> bool:
	var from := point - ground_position()
	if kind == "stone":
		return from.dot(toward) >= 0.0
	var size := BED_SIZE if kind == "bed" else BENCH_SIZE
	from.x -= BED_SHIFT if kind == "bed" else 0.0
	return (from - from.clamp(-size / 2.0, size / 2.0)).dot(toward) >= 0.0


func head_height() -> float:
	return seat + 0.6


func _add_solid_box(size: Vector2, shift := 0.0) -> void:
	var box := BoxShape3D.new()
	box.size = Vector3(size.x, SOLID_HEIGHT, size.y)
	_add_shape(box, shift)


func _add_shape(shape: Shape3D, shift := 0.0) -> void:
	if shape is CylinderShape3D:
		shape.height = SOLID_HEIGHT
	var node := CollisionShape3D.new()
	node.shape = shape
	node.position = Vector3(shift, SOLID_HEIGHT / 2.0, 0)
	add_child(node)


func _add_disc(radius: float, height: float, material: Material, sides: int) -> void:
	if radius <= 0.0:
		return
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.96
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	mesh.material = material
	_add_mesh(mesh, Vector3(0, height / 2.0, 0))


func _add_box(size: Vector3, at: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	_add_mesh(mesh, at)


func _add_mesh(mesh: Mesh, at: Vector3) -> void:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	add_child(node)


## Stone with moss that grows down from the top at `top` tiles.
static func _mossy(config: Resource, top: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = MOSSY_SHADER
	for picture in [["stone", STONE_TEXTURE], ["grass", GRASS_TEXTURE]]:
		if ResourceLoader.exists(picture[1]):
			material.set_shader_parameter(picture[0], load(picture[1]))
	material.set_shader_parameter("stone_color", config.stone_color)
	material.set_shader_parameter("moss_color", config.green_color)
	material.set_shader_parameter("stone_tiling", config.slab_texture_scale)
	material.set_shader_parameter("moss", config.moss_share)
	material.set_shader_parameter("top", top)
	return material


static func _material(color: Color, texture_path: String, texture_scale := 1.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	if texture_path != "" and ResourceLoader.exists(texture_path):
		# The picture gives the grain and the color tints it, a little lighter.
		material.albedo_texture = load(texture_path)
		material.albedo_color = color.lightened(0.2)
		material.uv1_scale = Vector3.ONE * texture_scale
		material.uv1_triplanar = true
		material.uv1_world_triplanar = true
	return material
