extends Node3D
## How the stone guardian looks: its body, and its sword arm and shield as
## pictures of their own, so the arm can turn at the shoulder. Everything stands
## on one upright card that is turned to the camera by hand, because a billboard
## can't be tipped. Blocks of stone stand in while the pictures are missing, and
## their arm turns the same way.

const Brain := preload("res://scripts/enemies/guardian_brain.gd")
const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")
const Facing := preload("res://scripts/player/facing.gd")
const LightCard := preload("res://systems/vision/light_card.gd")
const DeerVisuals := preload("res://scripts/enemies/deer_visuals.gd")
const CRACK_SHADER := preload("res://scripts/props/crack_glow.gdshader")
const CHARACTER_DIR := "res://assets/characters/"
const VIEWS := ["front", "front_side", "side", "back_side", "back"]
## How far apart the layers are, in tiles toward the camera.
const LAYER := 0.005

## A new picture of it getting up or going down has swapped in.
signal stepped
## A foot of its walking pictures has come down.
signal trod

var config: Resource
var view := "front"
var flipped := false
## Where the arm points (see config/guardian.tres), before mirroring.
var arm_degrees := 0.0
## How far the body leans toward the side of its free arm, before mirroring.
var lean_degrees := 0.0
## From 0 (at its side) to 1 (in front of it).
var shield_raise := 0.0
## How bright a dark room lets its stone be (0 to 1). Its shape in the fog and
## its cracks keep their own light.
var light := 1.0
var uses_pictures := false
var reveal_state: int = EnemyReveal.SHOWN
## On its knees, or on the way there, before the fight and after it.
var kneeling := false
## The grey has burnt off: its cracks are dark.
var healed := false
## It has put its shield down and holds out its empty hand.
var hand_out := false

var _bodies := {}
## The four walking pictures of each view that has them, by the body's key.
var _walks := {}
## The walking pictures in use now, or empty while it stands.
var _walk: Array = []
var _stones := {}
var _card: Node3D
var _arm: Node3D
var _body: Sprite3D
var _stone: Sprite3D
var _shield: Node3D
var _forearm: Node3D
var _fog: Sprite3D
var _flash: Sprite3D
var _crack: MeshInstance3D
var _facing_view: Facing
## "stand", "rise" (halfway), "kneel_shut" (hands closed) or "kneel".
var _pose := "stand"
## The poses still to pass through, as [pose, seconds, trembles].
var _steps: Array = []
var _step_left := 0.0
var _trembling := false
var _moving := false
var _time := 0.0
var _since_swap := 1000.0
var _dust_texture: Texture2D
var _glow := 0.0
var _flash_left := 0.0
var _rock := 0.0
var _fade := 1.0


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
	_facing_view = Facing.new(config)
	_card = Node3D.new()
	_card.name = "Card"
	add_child(_card)
	for shown in VIEWS:
		var body := _load(picture_dir + "guardian_body_%s.png" % shown)
		if body:
			_bodies[shown] = body
	for extra: String in VIEWS.map(func(shown: String) -> String: return "healed_" + shown) + ["kneel", "healed_kneel", "healed_kneel_shut", "rise", "healed_rise"]:
		var picture := _load(picture_dir + "guardian_%s.png" % extra)
		if picture:
			_bodies[extra] = picture
	for shown: String in VIEWS:
		for healing: String in ["", "healed_"]:
			var frames: Array = []
			for i in 4:
				var frame := _load(picture_dir + "guardian_%swalk_%s_%d.png" % [healing, shown, i])
				if frame != null:
					frames.append(frame)
			if frames.size() == 4:
				set_walk(healing + shown, frames)
	var arm := _load(picture_dir + "guardian_arm.png")
	_crack = MeshInstance3D.new()
	_crack.name = "Crack"
	_crack.mesh = QuadMesh.new()
	_crack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var glow := ShaderMaterial.new()
	glow.shader = CRACK_SHADER
	_crack.material_override = glow
	_card.add_child(_crack)
	uses_pictures = _bodies.has("front") and arm != null
	if uses_pictures:
		_build_pictures(arm, _load(picture_dir + "guardian_shield.png"))
	else:
		_build_blocks()
	refresh()


func _process(_delta: float) -> void:
	refresh()


## Follows the rules for `delta` seconds: where it faces, its arm, its shield,
## its open back. `speed` is how fast it walks.
func follow(brain: RefCounted, speed: float, delta: float) -> void:
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	_facing_view.update(brain.facing, atan2(-camera.global_basis.x.z, camera.global_basis.x.x) if camera else 0.0)
	view = _facing_view.view
	flipped = _facing_view.flipped
	healed = brain.state == Brain.State.HEALED
	var pose := {"arm": config.rest_degrees, "lean": 0.0}
	if brain.state == Brain.State.WARNING:
		pose = swing_pose(config, brain.time, brain.warning_length())
	elif brain.state == Brain.State.SWINGING:
		pose = swing_pose(config, brain.time + 0.0001, 0.0)
	var swinging: bool = brain.state in [Brain.State.WARNING, Brain.State.SWINGING]
	arm_degrees = pose["arm"] if swinging else move_toward(arm_degrees, pose["arm"], 400.0 * delta)
	var walking := speed > 0.05
	var key := ("healed_" if healed else "") + _picture_key()
	_walk = _walks.get(key, []) if walking and uses_pictures else []
	var before := _rock
	_rock = _rock + delta / config.step_seconds if walking else 0.0
	# A foot comes down once every step; the four pictures hold two steps.
	if not _walk.is_empty() and floori(_rock) != floori(before):
		trod.emit()
	lean_degrees = pose["lean"] + (sin(_rock * PI) * config.walk_rock_degrees if _walk.is_empty() else 0.0)
	shield_raise = move_toward(shield_raise, 1.0 if brain.is_shielded() else 0.0, delta / maxf(config.shield_seconds, 0.001))
	_advance(delta)
	_glow = move_toward(_glow, 1.0 if brain.is_crack_open() else 0.0, delta * 6.0)
	_flash_left = maxf(_flash_left - delta, 0.0)
	_fade = move_toward(_fade, 1.0 if reveal_state == EnemyReveal.SHOWN else 0.0, delta / maxf(ConfigStore.vision.reveal_fade_seconds, 0.001))


## Gives a view (or "healed_" and a view) its four walking pictures. From the
## front the forearm with the shield is cut away, as on the standing body.
func set_walk(key: String, frames: Array) -> void:
	_walks[key] = frames.map(_without_forearm) if key in ["front", "healed_front"] else frames.duplicate()


## True while its walking pictures are showing: their feet make the sound.
func walks() -> bool:
	return not _walk.is_empty()


## Gets up: it trembles, pushes itself halfway, then stands.
func stand_up() -> void:
	kneeling = false
	var step: float = config.rise_step_seconds
	_move([["kneel", step, true], ["rise", step, false], ["stand", step, false]])


## Goes to its knees, slower; the hand it holds out opens last.
func go_down() -> void:
	kneeling = true
	var step: float = config.kneel_step_seconds
	_move([["stand", step, false], ["rise", step, false], ["kneel_shut", step, false]])


func is_moving() -> bool:
	return _moving


## On its feet and done getting there.
func is_up() -> bool:
	return not kneeling and not _moving


## Holds one of the poses, for tools/arm_sheet.gd.
func show_pose(pose: String) -> void:
	_pose = pose


## On its knees or up at once.
func settle() -> void:
	_steps.clear()
	_moving = false
	_trembling = false
	_pose = "kneel" if kneeling else "stand"
	_since_swap = 1000.0
	_fade = 1.0 if reveal_state == EnemyReveal.SHOWN else 0.0


func _move(steps: Array) -> void:
	_steps = steps
	_moving = true
	_next_step()


func _next_step() -> void:
	var step: Array = _steps.pop_front()
	_pose = step[0]
	_step_left = step[1]
	_trembling = step[2]
	_since_swap = 0.0
	if not kneeling:
		_puff()
	stepped.emit()


func _advance(delta: float) -> void:
	_time += delta
	_since_swap += delta
	if not _moving:
		return
	_step_left -= delta
	if _step_left > 0.0:
		return
	if not _steps.is_empty():
		_next_step()
		return
	var last := _pose
	settle()
	if _pose != last:
		_since_swap = 0.0
		stepped.emit()


## Dust falls from it.
func _puff() -> void:
	if not is_inside_tree() or reveal_state != EnemyReveal.SHOWN:
		return
	if _dust_texture == null:
		var fade := Gradient.new()
		fade.set_color(0, config.dust_color)
		fade.set_color(1, Color(config.dust_color, 0.0))
		var disc := GradientTexture2D.new()
		disc.gradient = fade
		disc.fill = GradientTexture2D.FILL_RADIAL
		disc.fill_from = Vector2(0.5, 0.5)
		disc.fill_to = Vector2(0.5, 0.0)
		disc.width = 64
		disc.height = 64
		_dust_texture = disc
	for i in config.dust_puffs:
		var puff := Sprite3D.new()
		puff.name = "Dust"
		puff.texture = _dust_texture
		puff.shaded = false
		# A blended puff would be painted over by the dimming.
		puff.alpha_cut = SpriteBase3D.ALPHA_CUT_HASH
		puff.pixel_size = config.dust_tiles / 64.0
		var across: float = (i + 0.5) / config.dust_puffs - 0.5
		var high: float = config.height_tiles * (0.4 + 0.35 * fposmod(i * 0.37, 1.0))
		puff.position = Vector3(across * config.card_half_width_tiles * 1.4, high, LAYER * 8.0)
		_card.add_child(puff)
		var fall := puff.create_tween().set_parallel()
		fall.tween_property(puff, "position:y", high * 0.3, config.dust_seconds).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		fall.tween_property(puff, "modulate:a", 0.0, config.dust_seconds).set_ease(Tween.EASE_IN)
		fall.chain().tween_callback(puff.queue_free)


func flash() -> void:
	_flash_left = config.flash_seconds


## Shown, a shape in the fog, or hidden.
func set_reveal(state: int, opacity: float) -> void:
	reveal_state = state
	if _fog:
		_fog.modulate = Color(config.shape_color, opacity)


func crack_glow() -> float:
	return _glow


## The body and its blade as the dimming sees them.
func card() -> Dictionary:
	if _body == null:
		return {}
	return {"feet": global_position, "sprite": self, "half_width": config.card_half_width_tiles, "height": config.card_height_tiles, "drawn": _fade > 0.0}


## Turns the card to the camera and puts every part in its place.
func refresh() -> void:
	var side := -1.0 if flipped else 1.0
	var facing := _facing_basis()
	var squash: float = config.settle_squash * clampf(1.0 - _since_swap / maxf(config.settle_seconds, 0.001), 0.0, 1.0)
	_card.basis = facing.rotated(facing.z, -deg_to_rad(lean_degrees * side)) * Basis.from_scale(Vector3(1.0 + squash, 1.0 - squash, 1.0))
	var whole := _pose_picture()
	var sunk: float = 0.0 if whole != "" or _pose == "stand" else config.kneel_tiles * (0.5 if _pose == "rise" else 1.0)
	var shake: float = sin(_time * config.tremble_speed) * config.tremble_tiles if _trembling else 0.0
	_card.position = facing.x * shake + Vector3(0.0, -sunk, 0.0)
	var away := shown_view() == "back"
	var shoulder := _shoulder()
	_arm.position = _spot(Vector2(shoulder.x, shoulder.y), -LAYER if shoulder.z > 0.5 else LAYER)
	# Clockwise on the screen moves a hanging arm to the left, away from the
	# body; from behind the sword arm is on the other side.
	_arm.rotation.z = deg_to_rad(arm_degrees) * side * (1.0 if away else -1.0)
	# The forearm carries the shield, which stays upright. Healed, it holds out
	# its empty hand.
	var opened := hand_out and not _moving
	var bend: float = deg_to_rad(-config.held_out_degrees if opened else config.shield_raised_degrees * shield_raise)
	var toward := -1.0 if away else 1.0
	var elbow := _seen_from(config.elbow, away)
	_forearm.position = _spot(elbow, LAYER * 3.0)
	_forearm.rotation.z = -bend * side
	_shield.position = _spot(elbow + (config.shield_on_arm.rotated(bend) * Vector2(toward, 1.0)), LAYER * 4.0 * toward)
	_shield.visible = true
	if opened:
		_shield.position = _spot(config.shield_put_down, -LAYER * 2.0)
	_update_crack(away)
	if not uses_pictures:
		_card.visible = reveal_state != EnemyReveal.HIDDEN
		return
	var key := whole if whole != "" else _picture_key()
	if whole == "" and healed and _bodies.has("healed_" + key):
		key = "healed_" + key
	var tall := _pose_height(whole)
	_body.texture = _bodies[key]
	if whole == "" and not _walk.is_empty():
		_body.texture = _walk[floori(_rock * 2.0) % 4]
	_body.flip_h = flipped
	_body.scale = Vector3(tall, tall, 1.0)
	_mirror(_arm.get_child(0), config.arm_pivot)
	_mirror(_forearm.get_child(0), config.elbow)
	_arm.visible = whole == ""
	_forearm.visible = whole == "" and shown_view() == "front"
	_shield.visible = _shield.visible and whole == ""
	_stone.visible = whole == "" and shoulder.z <= 0.5 and config.shoulder_stone != Vector2.ZERO
	if _stone.visible:
		_stone.texture = _shoulder_stone(key)
		_stone.flip_h = flipped
	for sprite in [_fog, _flash]:
		sprite.flip_h = flipped
		sprite.scale = Vector3(tall, tall, 1.0)
	_fog.visible = reveal_state == EnemyReveal.FOG
	_flash.visible = _flash_left > 0.0 and reveal_state == EnemyReveal.SHOWN
	# Their copies of the picture are made only when they are seen.
	if _fog.visible:
		_fog.texture = DeerVisuals._blurred_copy(_body.texture, ConfigStore.vision.fog_shape_blur)
	if _flash.visible:
		_flash.texture = DeerVisuals._white_copy(_body.texture)
		_flash.pixel_size = _tiles_per_pixel() * config.picture_pixels / _flash.texture.get_height()
		_flash.offset.y = _flash.texture.get_height() / 2.0
	for part: Sprite3D in [_body, _stone, _arm.get_child(0), _forearm.get_child(0), _shield]:
		part.modulate = Color(light, light, light, _fade)
		part.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD if _fade >= 1.0 else SpriteBase3D.ALPHA_CUT_HASH
		part.visible = part.visible if part in [_stone, _shield] else true
		if _fade <= 0.0:
			part.visible = false


## Which side of it is seen: a view with a picture of its own, else "front" or
## "back".
func shown_view() -> String:
	if not uses_pictures:
		return "front"
	return "back" if view in ["back", "back_side"] else "front"


## The picture of its body for this view.
func _picture_key() -> String:
	return view if _bodies.has(view) else shown_view()


## The picture of the whole guardian halfway or on its knees, once it is drawn,
## or "".
func _pose_picture() -> String:
	if _pose == "stand":
		return ""
	var key := _pose
	if key == "kneel_shut" and not healed:
		key = "kneel"
	if healed:
		key = "healed_" + key
	return key if _bodies.has(key) else ""


## The share of its standing height that a whole-pose picture is drawn at.
func _pose_height(whole: String) -> float:
	if whole == "":
		return 1.0
	return config.rising_height if _pose == "rise" else config.kneeling_height


## The shoulder (x, y, behind) on the picture that is up.
func _shoulder() -> Vector3:
	return config.shoulder(_picture_key() if uses_pictures else "front")


## A point of the front picture, on the other side when it is seen from behind.
func _seen_from(point: Vector2, away: bool) -> Vector2:
	return Vector2(config.picture_pixels - point.x if away else point.x, point.y)


## The open crack shines through the dark. From the front only its light shows,
## round the edge of the body.
func _update_crack(away: bool) -> void:
	_crack.visible = _glow > 0.0
	if not _crack.visible:
		return
	_crack.position = _spot(config.crack_spot, LAYER * 5.0 if away else -0.3)
	(_crack.mesh as QuadMesh).size = Vector2(0.6 if away else 1.1, 1.0) * config.crack_glow_tiles
	_crack.material_override.render_priority = DeerVisuals.FOG_RENDER_PRIORITY + (1 if away else -1)
	_crack.material_override.set_shader_parameter("line_width", 0.08 if away else 0.0)
	_crack.material_override.set_shader_parameter("glow_color", config.crack_color)
	_crack.material_override.set_shader_parameter("strength", _glow * config.crack_strength * (0.85 + 0.15 * sin(Time.get_ticks_msec() * 0.008)))


## Turns a part's picture over around the point it turns at.
func _mirror(sprite: Sprite3D, pivot: Vector2) -> void:
	var half: float = config.picture_pixels / 2.0
	sprite.flip_h = flipped
	sprite.offset = Vector2((pivot.x - half) if flipped else (half - pivot.x), pivot.y - half)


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
	_fog = _overlay("Fog", DeerVisuals.FOG_RENDER_PRIORITY)
	_fog.offset = Vector2(0.0, half)
	_flash = _overlay("Flash", DeerVisuals.FOG_RENDER_PRIORITY + 1)
	_flash.modulate = Color(1, 1, 1, 0.8)
	var cut := _cut(_bodies["front"], _forearm_area(), _in_forearm)
	_bodies["front"] = cut[1]
	if _bodies.has("healed_front"):
		_bodies["healed_front"] = _without_forearm(_bodies["healed_front"])
	_forearm = Node3D.new()
	_forearm.name = "Forearm"
	_card.add_child(_forearm)
	_sprite("Picture", cut[0], _forearm)
	_shield = _sprite("Shield", shield, _card)
	_shield.pixel_size *= config.shield_size


func _without_forearm(texture: Texture2D) -> Texture2D:
	return _cut(texture, _forearm_area(), _in_forearm)[1]


func _forearm_area() -> Rect2i:
	var area := Rect2(config.forearm[0], Vector2.ZERO)
	for point: Vector2 in config.forearm:
		area = area.expand(point)
	return Rect2i(area)


func _in_forearm(at: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(at, config.forearm)


## A soft picture drawn over the dimming.
func _overlay(part: String, priority: int) -> Sprite3D:
	var sprite := _sprite(part, null, _card)
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	sprite.transparent = true
	sprite.render_priority = priority
	sprite.position.z = LAYER * 6.0
	sprite.visible = false
	return sprite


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
		var shoulder: Vector3 = config.shoulder(shown.trim_prefix("healed_"))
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
