extends StaticBody3D
## A villager: a small body that blocks walking (not sight), with a front and
## a side picture. It stands with a slow idle bob, turns its side picture
## toward Ulun while it talks. The game shows a "Talk" prompt over it when Ulun
## is close enough and looking at it. Never in the "enemies" group, so the dimming
## treats it like terrain: dimmed outside the cone, never hidden.
##
## Pictures are found by name from the ID: "Ñay" uses nay_front.png,
## nay_side.png, nay_front_side.png, nay_back_side.png and nay_back.png in
## assets/characters/, all facing right (mirrored in code for the left). While
## talking, the villager shows the view that looks toward Ulun. A view that
## hasn't been drawn yet shows the side picture instead, and every picture is
## used as soon as it exists. With no picture at all, a colored capsule with
## the name above it stands in.

const Terms := preload("res://scripts/dialog/terms.gd")
const Facing := preload("res://scripts/player/facing.gd")
const LightCard := preload("res://systems/vision/light_card.gd")
const CrowdRecolor := preload("res://scripts/npc/crowd_recolor.gd")
const PeopleReveal := preload("res://systems/vision/people_reveal.gd")
const ErrandWalker := preload("res://scripts/npc/errand_walker.gd")
const CHARACTER_DIR := "res://assets/characters/"
const VIEWS := ["front", "side", "front_side", "back_side", "back"]

## An errand (see `walk_to`) has ended.
signal arrived

## Who this is: a name ID from dialog/terms.json.
var id := ""
## The scenes to play, first match wins: [{scene, when, unless}].
var scenes: Array[Dictionary] = []
var config: Resource
## Where the pictures are read from. Tests point it elsewhere.
var character_dir := CHARACTER_DIR
var talking := false
## Pictures are named from this instead of the ID when it is set (the crowd's
## "villager_adult" and "villager_child" have no name).
var picture_slug := ""
## The green and blue to put in place of the picture's two key colors, or empty.
var palette: Array[Color] = []
## How tall this villager is next to the usual one (children are smaller).
var height_scale := 1.0
## Who this villager walks like, or null when it stays where it is: a
## CrowdWalker or an ErrandWalker, and the node it keeps its distance from.
var walker: RefCounted
var keep_away_from: Node3D
## The view looking toward Ulun while talking ("front", "side", "front_side",
## "back_side" or "back"), whether or not it has been drawn yet.
var wanted_view := "front"

## True once it sits on an edge (see `sit`).
var sitting := false

## How far the sitting picture hangs below the floor, and how far it is drawn
## toward the camera so the edge does not cut into its legs.
var _legs := 0.0
var _lift := 0.0
var _sit_height := 0.0

var _sprite: AnimatedSprite3D
var _stand_in: MeshInstance3D
## What this villager's pictures are named from.
var _slug := ""
var _time := 0.0
var _base_scale := Vector3.ONE


func _ready() -> void:
	if config == null:
		config = ConfigStore.npc
	add_to_group("npcs")
	add_to_group(LightCard.GROUP)
	add_to_group(PeopleReveal.GROUP)
	collision_layer = 1 << (ConfigStore.level.solid_layer - 1)
	collision_mask = 0
	_build_shape()
	_build_look()
	config.changed.connect(_apply_config)
	_apply_config()


func _physics_process(delta: float) -> void:
	if walker == null or talking:
		return
	var from := Vector2(keep_away_from.global_position.x, keep_away_from.global_position.z) if keep_away_from else Vector2(-100, -100)
	walker.step(delta, from, config)
	position = Vector3(walker.position.x, position.y, walker.position.y)
	if walker is ErrandWalker and walker.is_done:
		walker = null
		if _sprite:
			_play_standing()
		arrived.emit()
		return
	if _sprite == null:
		return
	var turned := Facing.view_toward(walker.direction, _camera_yaw())
	if walker.standing:
		# A paused walker keeps the way it was facing, not the straight-on picture.
		var still: String = turned["view"]
		if not _sprite.sprite_frames.has_animation(still):
			still = "front"
		if _sprite.animation != still:
			_sprite.play(still)
		_sprite.flip_h = turned["flipped"] if still != "front" else false
		return
	var toward_camera: bool = turned["view"] in ["front", "front_side", "side"]
	var walk_view := "walk_front_side" if toward_camera else "walk_back_side"
	if _sprite.sprite_frames.has_animation(walk_view):
		if _sprite.animation != walk_view:
			_sprite.play(walk_view)
		elif not _sprite.is_playing():
			_sprite.play(walk_view)
		_sprite.flip_h = turned["flipped"]
	else:
		# No walking pictures: the still one that looks that way, and a hop.
		var view: String = turned["view"]
		_sprite.play(view if _sprite.sprite_frames.has_animation(view) else _stand_in_view(view))
		_sprite.flip_h = turned["flipped"]


## Sends this villager along `cells`, once. `arrived` comes at the end.
func walk_to(cells: Array[Vector2i], ulun: Node3D) -> void:
	keep_away_from = ulun
	walker = ErrandWalker.new(ground_position(), cells)


## True while it moves with a hop because its walk hasn't been drawn.
func _is_hopping() -> bool:
	return walker != null and not walker.standing and not talking \
		and not (_sprite != null and _sprite.animation.begins_with("walk_"))


func _sync_recolor_picture() -> void:
	var material := _sprite.material_override as ShaderMaterial
	if material != null:
		material.set_shader_parameter("texture_albedo", _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame))


func _play_standing() -> void:
	if _sprite.animation != "front":
		_sprite.play("front")
	_sprite.flip_h = false


func _camera_yaw() -> float:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return 0.0
	var right := Vector2(camera.global_basis.x.x, camera.global_basis.x.z).normalized()
	return atan2(-right.y, right.x)


func _process(delta: float) -> void:
	_time += delta
	var lift := absf(sin(_time * PI * config.bob_hz))
	var hop: float = absf(sin(_time * PI * config.walk_hop_hz)) * config.walk_hop_tiles if _is_hopping() else 0.0
	var node: Node3D = _sprite if _sprite else _stand_in
	node.position = Vector3(0.0, lift * config.bob_height_tiles + hop + _rest_height() - _legs, 0.0)
	var camera := get_viewport().get_camera_3d()
	if sitting and camera:
		node.position += camera.global_basis.z * _lift
	node.scale = _base_scale * Vector3(1.0 + lift * config.bob_squash, 1.0 - lift * config.bob_squash, 1.0)
	if _sprite:
		_sprite.scale.x *= ConfigStore.character_widths.scale_for(_slug, _sprite.animation)


## The picture as the dimming sees it, or {} for the stand-in.
func card() -> Dictionary:
	var out := LightCard.from_sprite(_sprite) if _sprite else {}
	if not out.is_empty() and has_meta(PeopleReveal.LIT_META):
		out["lit"] = true
		out["drawn"] = _sprite.visible
	return out


func person_sprite() -> SpriteBase3D:
	return _sprite


## Not drawn at all, and casting no shadow, when `share` is 0.
func set_presence(share: float) -> void:
	for node in get_children():
		if node is VisualInstance3D:
			node.visible = share > 0.0


## Where the villager stands, as (x, z).
func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


## The first scene whose conditions pass for this story, or "".
func current_scene(story: RefCounted) -> String:
	for entry in scenes:
		if story.passes(entry["when"], entry["unless"]):
			return entry["scene"]
	return ""


## Turns toward `target` while a scene plays: the picture that looks that way,
## flipped when it is to the left on screen.
func face(target: Vector3) -> void:
	talking = true
	var camera := get_viewport().get_camera_3d()
	var yaw := 0.0
	if camera:
		var right := Vector2(camera.global_basis.x.x, camera.global_basis.x.z).normalized()
		yaw = atan2(-right.y, right.x)
	var to_target := Vector2(target.x - global_position.x, target.z - global_position.z)
	var turned := Facing.view_toward(to_target, yaw)
	wanted_view = turned["view"]
	if _sprite == null or sitting:
		return
	_sprite.play(wanted_view if _sprite.sprite_frames.has_animation(wanted_view) else _stand_in_view(wanted_view))
	_sprite.flip_h = turned["flipped"]


func stop_facing() -> void:
	talking = false
	wanted_view = "front"
	if _sprite and not sitting:
		_sprite.play("front")
		_sprite.flip_h = false


## How high the villager's head is above the floor, in tiles.
func head_height() -> float:
	return _sit_height - _legs if sitting else config.height_tiles


## The picture of it sitting on an edge, or null while it isn't drawn.
func sit_picture() -> Texture2D:
	return _picture("%s_sit.png" % _slug)


## Sits on an edge with `picture`, `height_tiles` tall, its legs `legs_tiles`
## below the floor. It keeps this picture while it talks.
func sit(picture: Texture2D, height_tiles: float, legs_tiles: float, lift_tiles: float) -> void:
	if _sprite == null:
		return
	sitting = true
	_sit_height = height_tiles
	_legs = legs_tiles
	_lift = lift_tiles
	var frames := _sprite.sprite_frames
	frames.add_animation("sit")
	frames.set_animation_loop("sit", false)
	frames.add_frame("sit", picture)
	_sprite.play("sit")
	_sprite.flip_h = false
	_sprite.pixel_size = height_tiles / float(picture.get_height())
	_sprite.offset = Vector2(0.0, picture.get_height() / 2.0)


func uses_picture() -> bool:
	return _sprite != null


## The picture showing right now ("front" or "side"), or "" for the stand-in.
func shown_picture() -> String:
	return _sprite.animation if _sprite else ""


func is_flipped() -> bool:
	return _sprite != null and _sprite.flip_h


## True when a villager at `spot` can be talked to by someone standing at
## `from` looking along `look`: close enough and within the talk angle.
static func can_talk(from: Vector2, look: Vector2, spot: Vector2, cfg: Resource) -> bool:
	var to_spot := spot - from
	if to_spot.length() > cfg.talk_range_tiles:
		return false
	if to_spot.length() < 0.001:
		return true
	return absf(rad_to_deg(look.angle_to(to_spot))) <= cfg.talk_angle_degrees


## Of the villagers in range, the one nearest to where `look` points, or null.
static func pick(villagers: Array, from: Vector2, look: Vector2, cfg: Resource) -> Node:
	var best: Node = null
	var best_angle := INF
	var best_distance := INF
	for villager in villagers:
		var spot: Vector2 = villager.ground_position()
		if not can_talk(from, look, spot, cfg):
			continue
		var to_spot := spot - from
		var angle := absf(look.angle_to(to_spot)) if to_spot.length() > 0.001 else 0.0
		if angle < best_angle - 0.0001 or (absf(angle - best_angle) <= 0.0001 and to_spot.length() < best_distance):
			best = villager
			best_angle = angle
			best_distance = to_spot.length()
	return best


func _rest_height() -> float:
	return config.height_tiles / 2.0 if _stand_in else 0.0


func _build_shape() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.0
	var collision: CollisionShape3D = $Collision
	collision.shape = capsule
	collision.position.y = 0.5


func _build_look() -> void:
	_slug = picture_slug if picture_slug != "" else Terms.slug(id)
	var front := _picture("%s_front.png" % _slug)
	if front == null:
		_build_stand_in()
		return
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for view in VIEWS:
		var picture: Texture2D = front if view == "front" else _picture("%s_%s.png" % [_slug, view])
		if picture == null:
			continue
		frames.add_animation(view)
		frames.set_animation_loop(view, false)
		frames.add_frame(view, picture)
	for walk_view in ["walk_front_side", "walk_back_side"]:
		var walk_frames: Array[Texture2D] = []
		for i in 4:
			var frame := _picture("%s_%s_%d.png" % [_slug, walk_view, i])
			if frame != null:
				walk_frames.append(frame)
		if walk_frames.size() == 4:
			frames.add_animation(walk_view)
			frames.set_animation_loop(walk_view, true)
			frames.set_animation_speed(walk_view, config.walk_fps)
			for frame in walk_frames:
				frames.add_frame(walk_view, frame)
	_sprite = AnimatedSprite3D.new()
	_sprite.name = "Sprite"
	_sprite.sprite_frames = frames
	if palette.size() == 2:
		# A sprite does not hand its picture to its own shader, so do it by hand.
		_sprite.material_override = CrowdRecolor.make_material(palette[0], palette[1], config.recolor_tolerance)
		_sprite.frame_changed.connect(_sync_recolor_picture)
		_sprite.animation_changed.connect(_sync_recolor_picture)
	_sprite.centered = true
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.shaded = false
	_sprite.animation = "front"
	add_child(_sprite)
	var texture: Texture2D = front
	_sprite.pixel_size = config.height_tiles * height_scale / float(texture.get_height())
	_sprite.offset = Vector2(0.0, texture.get_height() / 2.0) # feet on the origin
	if palette.size() == 2:
		_sync_recolor_picture.call_deferred()


## The view shown while `view` hasn't been drawn: the side picture, or the
## front one when there is no side picture either.
func _stand_in_view(_view: String) -> String:
	return "side" if _sprite.sprite_frames.has_animation("side") else "front"


func _build_stand_in() -> void:
	_stand_in = MeshInstance3D.new()
	_stand_in.name = "StandIn"
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.3
	mesh.height = config.height_tiles
	var material := StandardMaterial3D.new()
	material.albedo_color = config.stand_in_color
	mesh.material = material
	_stand_in.mesh = mesh
	_stand_in.position.y = config.height_tiles / 2.0
	add_child(_stand_in)
	if id == "":
		return # the crowd has no names
	var label := Label3D.new()
	label.text = id
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = config.height_tiles + 0.3
	label.pixel_size = 0.01
	label.no_depth_test = true
	add_child(label)


func _apply_config() -> void:
	if _sprite and _sprite.sprite_frames and not sitting:
		var texture: Texture2D = _sprite.sprite_frames.get_frame_texture("front", 0)
		_sprite.pixel_size = config.height_tiles * height_scale / float(texture.get_height())
	if _stand_in:
		(_stand_in.mesh as CapsuleMesh).height = config.height_tiles


func _picture(file: String) -> Texture2D:
	var path := character_dir.path_join(file)
	return load(path) if ResourceLoader.exists(path) else null
