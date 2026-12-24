extends StaticBody3D
## A villager: a small body that blocks walking (not sight), with a front and
## a side picture. It stands with a slow idle bob, turns its side picture
## toward Ulun while it talks, and shows a button prompt when Ulun is close
## enough and looking at it. Never in the "enemies" group, so the dimming
## treats it like terrain: dimmed outside the cone, never hidden.
##
## Pictures are found by name from the ID: "Ñay" uses nay_front.png and
## nay_side.png in assets/characters/. With no picture, a colored capsule with
## the name above it stands in.

const Terms := preload("res://scripts/dialog/terms.gd")
const TalkPrompt := preload("res://scripts/ui/talk_prompt.gd")
const CHARACTER_DIR := "res://assets/characters/"

## Who this is: a name ID from dialog/terms.json.
var id := ""
## The scenes to play, first match wins: [{scene, when, unless}].
var scenes: Array[Dictionary] = []
var config: Resource
## Where the pictures are read from. Tests point it elsewhere.
var character_dir := CHARACTER_DIR
var talking := false

var _sprite: AnimatedSprite3D
var _stand_in: MeshInstance3D
var _prompt: Label3D
var _time := 0.0
var _base_scale := Vector3.ONE


func _ready() -> void:
	if config == null:
		config = ConfigStore.npc
	add_to_group("npcs")
	collision_layer = 1 << (ConfigStore.level.solid_layer - 1)
	collision_mask = 0
	_build_shape()
	_build_look()
	_prompt = TalkPrompt.new()
	_prompt.name = "Prompt"
	_prompt.font_size = config.prompt_size * 4
	_prompt.pixel_size = 0.005
	_prompt.position.y = config.prompt_height_tiles
	add_child(_prompt)
	config.changed.connect(_apply_config)
	_apply_config()


func _process(delta: float) -> void:
	_time += delta
	var lift := absf(sin(_time * PI * config.bob_hz))
	var node: Node3D = _sprite if _sprite else _stand_in
	node.position.y = lift * config.bob_height_tiles + _rest_height()
	node.scale = _base_scale * Vector3(1.0 + lift * config.bob_squash, 1.0 - lift * config.bob_squash, 1.0)


## Where the villager stands, as (x, z).
func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


## The first scene whose conditions pass for this story, or "".
func current_scene(story: RefCounted) -> String:
	for entry in scenes:
		if story.passes(entry["when"], entry["unless"]):
			return entry["scene"]
	return ""


## Turns the side picture toward `target` (flipped when it is to the left on
## screen) while a scene plays.
func face(target: Vector3) -> void:
	talking = true
	if _sprite == null:
		return
	_sprite.play("side")
	var camera := get_viewport().get_camera_3d()
	var right := camera.global_basis.x if camera else Vector3.RIGHT
	var to_target := target - global_position
	_sprite.flip_h = to_target.dot(right) < 0.0


func stop_facing() -> void:
	talking = false
	if _sprite:
		_sprite.play("front")
		_sprite.flip_h = false


## Shows or hides the button prompt.
func show_prompt(shown: bool, gamepad: bool) -> void:
	if _prompt:
		_prompt.show_for(shown, gamepad)


func prompt_visible() -> bool:
	return _prompt != null and _prompt.visible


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
	var slug := Terms.slug(id)
	var front := _picture("%s_front.png" % slug)
	if front == null:
		_build_stand_in()
		return
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var side := _picture("%s_side.png" % slug)
	for view in ["front", "side"]:
		frames.add_animation(view)
		frames.set_animation_loop(view, false)
		frames.add_frame(view, front if view == "front" or side == null else side)
	_sprite = AnimatedSprite3D.new()
	_sprite.name = "Sprite"
	_sprite.sprite_frames = frames
	_sprite.centered = true
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.shaded = false
	_sprite.animation = "front"
	add_child(_sprite)
	var texture: Texture2D = front
	_sprite.pixel_size = config.height_tiles / float(texture.get_height())
	_sprite.offset = Vector2(0.0, texture.get_height() / 2.0) # feet on the origin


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
	var label := Label3D.new()
	label.text = id
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = config.height_tiles + 0.3
	label.pixel_size = 0.01
	label.no_depth_test = true
	add_child(label)


func _apply_config() -> void:
	if _sprite and _sprite.sprite_frames:
		var texture: Texture2D = _sprite.sprite_frames.get_frame_texture("front", 0)
		_sprite.pixel_size = config.height_tiles / float(texture.get_height())
	if _stand_in:
		(_stand_in.mesh as CapsuleMesh).height = config.height_tiles
	if _prompt:
		_prompt.position.y = config.prompt_height_tiles
		_prompt.font_size = config.prompt_size * 4


func _picture(file: String) -> Texture2D:
	var path := character_dir.path_join(file)
	return load(path) if ResourceLoader.exists(path) else null
