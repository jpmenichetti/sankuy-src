extends Node3D
## How the stone guardian looks: its body, and its sword arm and shield as
## pictures of their own, so the arm can turn at the shoulder. Everything stands
## on one upright card that is turned to the camera by hand, because a billboard
## can't be tipped. Blocks of stone stand in while the pictures are missing, and
## their arm turns the same way.

const CHARACTER_DIR := "res://assets/characters/"
const VIEWS := ["front", "front_side", "side", "back_side", "back"]
## How far apart the layers are, in tiles toward the camera.
const LAYER := 0.005

var config: Resource
var view := "front"
var flipped := false
## Where the arm points (see config/guardian.tres), before mirroring.
var arm_degrees := 0.0
## How far the body leans toward the side of its free arm, before mirroring.
var lean_degrees := 0.0
## From 0 (at its side) to 1 (in front of it).
var shield_raise := 0.0
var uses_pictures := false

var _bodies := {}
var _stones := {}
var _card: Node3D
var _arm: Node3D
var _body: Sprite3D
var _stone: Sprite3D
var _shield: Node3D
var _forearm: Node3D


## The arm and the lean at `time` seconds into a warning of `warning` seconds
## and the swing after it. Before and after, it rests.
## Returns {"arm": degrees, "lean": degrees}.
static func swing_pose(cfg: Resource, time: float, warning: float) -> Dictionary:
	if time < 0.0 or time >= attack_seconds(cfg, warning):
		return {"arm": cfg.rest_degrees, "lean": 0.0}
	if time < warning:
		var lift: float = warning * cfg.lift_share
		var up := smoothstep(0.0, 1.0, minf(time / lift, 1.0))
		var shake: float = sin(time * 70.0) * cfg.tremble_degrees if time > lift else 0.0
		return {"arm": lerpf(cfg.rest_degrees, cfg.raised_degrees, up) + shake, "lean": -cfg.lean_back_degrees * up}
	time -= warning
	if time < cfg.swing_seconds:
		# Slow to start and fastest at the end, like something heavy.
		var fall := pow(time / cfg.swing_seconds, 2.0)
		return {"arm": lerpf(cfg.raised_degrees, cfg.down_degrees, fall), "lean": lerpf(-cfg.lean_back_degrees, cfg.lean_in_degrees, fall)}
	time -= cfg.swing_seconds
	var back := smoothstep(0.0, 1.0, clampf((time - cfg.down_seconds) / cfg.return_seconds, 0.0, 1.0))
	return {"arm": lerpf(cfg.down_degrees, cfg.rest_degrees, back), "lean": lerpf(cfg.lean_in_degrees, 0.0, back)}


static func attack_seconds(cfg: Resource, warning: float) -> float:
	return warning + cfg.swing_seconds + cfg.down_seconds + cfg.return_seconds


func setup(guardian_config: Resource, picture_dir := CHARACTER_DIR) -> void:
	config = guardian_config
	arm_degrees = config.rest_degrees
	_card = Node3D.new()
	_card.name = "Card"
	add_child(_card)
	for shown in VIEWS:
		var body := _load(picture_dir + "guardian_body_%s.png" % shown)
		if body:
			_bodies[shown] = body
	var arm := _load(picture_dir + "guardian_arm.png")
	uses_pictures = _bodies.has("front") and arm != null
	if uses_pictures:
		_build_pictures(arm, _load(picture_dir + "guardian_shield.png"))
	else:
		_build_blocks()
	refresh()


func _process(_delta: float) -> void:
	refresh()


## Turns the card to the camera and puts every part in its place.
func refresh() -> void:
	var side := -1.0 if flipped else 1.0
	_card.basis = _facing_basis().rotated(_facing_basis().z, -deg_to_rad(lean_degrees * side))
	var shown := shown_view()
	var shoulder: Vector3 = config.shoulder(shown)
	_arm.position = _spot(Vector2(shoulder.x, shoulder.y), -LAYER if shoulder.z > 0.5 else LAYER)
	# Clockwise on the screen moves a hanging arm to the left, away from the body.
	_arm.rotation.z = -deg_to_rad(arm_degrees) * side
	# The forearm carries the shield, which stays upright.
	var bend: float = deg_to_rad(config.shield_raised_degrees) * shield_raise
	_forearm.position = _spot(config.elbow, LAYER * 3.0)
	_forearm.rotation.z = -bend * side
	_shield.position = _spot(config.elbow + config.shield_on_arm.rotated(bend), LAYER * 4.0)
	if not uses_pictures:
		return
	_body.texture = _bodies[shown]
	_body.flip_h = flipped
	_mirror(_arm.get_child(0), config.arm_pivot)
	_mirror(_forearm.get_child(0), config.elbow)
	_forearm.visible = shown == "front"
	_stone.visible = shoulder.z <= 0.5 and config.shoulder_stone != Vector2.ZERO
	if _stone.visible:
		_stone.texture = _shoulder_stone(shown)
		_stone.flip_h = flipped


## Turns a part's picture over around the point it turns at.
func _mirror(sprite: Sprite3D, pivot: Vector2) -> void:
	var half: float = config.picture_pixels / 2.0
	sprite.flip_h = flipped
	sprite.offset = Vector2((pivot.x - half) if flipped else (half - pivot.x), pivot.y - half)


## The view whose picture is up: the front one until the others are drawn.
func shown_view() -> String:
	return view if _bodies.has(view) or not uses_pictures else "front"


## Where the arm turns, in the world.
func shoulder_point() -> Vector3:
	return _arm.global_position


## Where a point marked on the arm's own picture is, in the world.
func arm_point(pixel: Vector2) -> Vector3:
	var from: Vector2 = (pixel - config.arm_pivot) * config.arm_scale * _tiles_per_pixel()
	return _arm.global_transform * Vector3(-from.x if flipped else from.x, -from.y, 0.0)


## Where a point marked on the body's picture is, in the world.
func body_point(pixel: Vector2) -> Vector3:
	return _card.global_transform * _spot(pixel, 0.0)


func _tiles_per_pixel() -> float:
	return config.height_tiles / config.picture_pixels


func _spot(pixel: Vector2, toward_camera: float) -> Vector3:
	var x: float = (pixel.x - config.picture_pixels / 2.0) * _tiles_per_pixel()
	return Vector3(-x if flipped else x, (config.picture_pixels - pixel.y) * _tiles_per_pixel(), toward_camera)


## Upright and facing the camera.
func _facing_basis() -> Basis:
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	if camera == null:
		return Basis.IDENTITY
	var back := Vector3(camera.global_basis.z.x, 0.0, camera.global_basis.z.z).normalized()
	return Basis(Vector3.UP.cross(back), Vector3.UP, back)


func _load(path: String) -> Texture2D:
	return load(path) if ResourceLoader.exists(path) else null


func _build_pictures(arm: Texture2D, shield: Texture2D) -> void:
	var half: float = config.picture_pixels / 2.0
	_body = _sprite("Body", _bodies["front"], _card)
	_body.offset = Vector2(0.0, half)
	_arm = Node3D.new()
	_arm.name = "Arm"
	_card.add_child(_arm)
	_sprite("Picture", arm, _arm).pixel_size *= config.arm_scale
	_stone = _sprite("ShoulderStone", null, _card)
	_stone.offset = Vector2(0.0, half)
	_stone.position.z = LAYER * 2.0
	var line: PackedVector2Array = config.forearm
	var area := Rect2(line[0], Vector2.ZERO)
	for point in line:
		area = area.expand(point)
	var cut := _cut(_bodies["front"], Rect2i(area), func(at: Vector2) -> bool: return Geometry2D.is_point_in_polygon(at, line))
	_bodies["front"] = cut[1]
	_forearm = Node3D.new()
	_forearm.name = "Forearm"
	_card.add_child(_forearm)
	_sprite("Picture", cut[0], _forearm)
	_shield = _sprite("Shield", shield, _card)
	_shield.pixel_size *= config.shield_size


func _sprite(part: String, texture: Texture2D, parent: Node3D) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.name = part
	sprite.texture = texture
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.shaded = false
	sprite.pixel_size = _tiles_per_pixel()
	parent.add_child(sprite)
	return sprite


## The body's picture with everything but the shoulder stone cut away, made once
## per view.
func _shoulder_stone(shown: String) -> Texture2D:
	if not _stones.has(shown):
		var shoulder: Vector3 = config.shoulder(shown)
		var middle := Vector2(shoulder.x, shoulder.y)
		var half: Vector2 = config.shoulder_stone
		_stones[shown] = _cut(_bodies[shown], Rect2i(middle - half, half * 2.0), func(at: Vector2) -> bool: return ((at - middle) / half).length() <= 1.0)[0]
	return _stones[shown]


## Splits a picture in two: what `inside` accepts within `area`, and the rest.
func _cut(texture: Texture2D, area: Rect2i, inside: Callable) -> Array[Texture2D]:
	var rest := texture.get_image()
	if rest.is_compressed():
		rest.decompress()
	rest.convert(Image.FORMAT_RGBA8)
	var part := Image.create(rest.get_width(), rest.get_height(), false, Image.FORMAT_RGBA8)
	area = area.intersection(Rect2i(Vector2i.ZERO, rest.get_size()))
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			if inside.call(Vector2(x, y)):
				part.set_pixel(x, y, rest.get_pixel(x, y))
				rest.set_pixel(x, y, Color.TRANSPARENT)
	var pictures: Array[Texture2D] = []
	for image: Image in [part, rest]:
		image.generate_mipmaps()
		pictures.append(ImageTexture.create_from_image(image))
	return pictures


func _build_blocks() -> void:
	var tall: float = config.height_tiles
	_block(Vector3(0.38, 0.34, 0.3) * tall, Vector3(0, 0.53, 0) * tall, _card)
	_block(Vector3(0.3, 0.26, 0.28) * tall, Vector3(0, 0.84, 0) * tall, _card)
	for x in [-0.12, 0.12]:
		_block(Vector3(0.15, 0.36, 0.2) * tall, Vector3(x, 0.18, 0) * tall, _card)
	_arm = Node3D.new()
	_arm.name = "Arm"
	_card.add_child(_arm)
	_block(Vector3(0.12, 0.34, 0.14) * tall, Vector3(0, -0.15, 0.1) * tall, _arm)
	_block(Vector3(0.1, 0.4, 0.05) * tall, Vector3(0, -0.5, 0.1) * tall, _arm)
	_forearm = _block(Vector3(0.11, 0.3, 0.12) * tall, Vector3(0, -0.13, 0.1) * tall, _card)
	_shield = _block(Vector3(0.4, 0.4, 0.06) * tall, Vector3.ZERO, _card)
	_shield.get_child(0).position.z = 0.2 * tall


func _block(size: Vector3, at: Vector3, parent: Node3D) -> Node3D:
	var holder := Node3D.new()
	parent.add_child(holder)
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.6, 0.56, 0.52)
	mesh.material = material
	node.mesh = mesh
	node.position = at
	holder.add_child(node)
	return holder
