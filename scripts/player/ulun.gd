extends CharacterBody3D
## Ulun, the player. Walks with the move actions (relative to the screen) and
## looks independently with the right stick or the mouse. His picture follows
## where he looks, not where he walks. The sword swings where he looks.

const LookInput := preload("res://scripts/player/look_input.gd")
const Facing := preload("res://scripts/player/facing.gd")
const LightCard := preload("res://systems/vision/light_card.gd")
const PlayerConfig := preload("res://scripts/config/player_config.gd")
const Sword := preload("res://scripts/combat/sword.gd")
const Health := preload("res://scripts/combat/health.gd")
const HeldSword := preload("res://scripts/player/held_sword.gd")
const RestingPlace := preload("res://scripts/props/resting_place.gd")
const LeaningSword := preload("res://scripts/props/leaning_sword.gd")
const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")

const CHARACTER_DIR := "res://assets/characters/"
const VIEWS := ["front", "back", "side", "front_side", "back_side"]
## A view whose picture hasn't been drawn yet shows this one instead.
const STAND_IN := {"front_side": "side", "back_side": "side"}
const WALK_FRAMES := 4
const SWING_FRAMES := 4
## Animations of the views drawn holding the sword start with this.
const ARMED := "armed_"
## Walking slower than this (tiles per second) counts as standing still.
const MOVING_SPEED := 0.1
## How close (tiles) he must get to a spot on a walk for it to count.
const WALK_REACHED := 0.15
## Draws the swing's arc after the dimming quad, so it stays bright.
const ARC_RENDER_PRIORITY := 10

## Emitted once when the last heart is lost.
signal died

@export var config: PlayerConfig
## Where Ulun's footsteps and swings are heard. Set by the game scene.
var noise_bus: Node
## Hearing values (footstep interval and loudness). Defaults to the store's.
var deer_config: Resource
## Sword, hearts and knockback values. Defaults to the store's.
var combat_config: Resource
var health: RefCounted
var sword: RefCounted
## Off while dead or while a scene plays: no walking, looking or swinging.
var controls_enabled := true
## How far his picture is lowered (negative), for walking down steps.
var visual_drop := 0.0
## True from the moment he goes to a seat until he is back from it.
var at_seat := false
## True while he sits with his eyes closed.
var resting := false
## Set while something else moves him on his feet, so that he walks.
var stepping := false
## True while he lies in bed: the bed shows him, not his own picture.
var lying := false
## True while the sword stands somewhere instead of being in his hand.
var hands_empty := false
## Emitted when a walk started with walk_along() reaches its last spot.
signal walk_finished
## Asked before every swing; when it says no, the attack button does nothing.
## The game sets it from the story. Unset, Ulun can always attack.
var can_attack: Callable

## Where Ulun looks now, as a unit vector on the ground.
var look: LookInput
var facing: Facing
## True while the gamepad aims and the mouse cursor is hidden.
var cursor_hidden := false

@onready var _sprite: AnimatedSprite3D = $Sprite
@onready var _shape: CollisionShape3D = $Collision
## Sounds are heard from where Ulun stands, turned like the screen, so a sound
## to his right on screen comes from the right speaker.
var _listener: AudioListener3D

var _bob_time := 0.0
var _moving := false
var _walk: Array[Vector3] = []
var _yaw := 0.0
var _swing_elapsed := 0.0
## The sword in his hand (shown while he can attack).
var held_sword: Node3D
## The sword leaning beside him while he sits.
var resting_sword: Node3D
var _step_time := 0.0
var _knock := Vector3.ZERO
var _knock_left := 0.0
var _swing_left := 0.0
var _blink_time := 0.0
var _arc: MeshInstance3D
var _voice: AudioStreamPlayer
## His steps, apart from the voice so they don't cut a swing or a cry short.
var _feet: AudioStreamPlayer


## Asked at each step what is underfoot (see level/floor_kind.gd); unset, grass.
var floor_under: Callable
## True while he may look around with the stick although his controls are off.
var aim_enabled := false
## Seconds he still stands before a walk of his own starts.
var _walk_wait := 0.0


func _ready() -> void:
	if config == null:
		config = ConfigStore.player
	if deer_config == null:
		deer_config = ConfigStore.deer
	if combat_config == null:
		combat_config = ConfigStore.combat
	health = Health.new(combat_config)
	health.died.connect(func() -> void:
		controls_enabled = false
		died.emit())
	sword = Sword.new(combat_config)
	_voice = AudioStreamPlayer.new()
	_voice.name = "Voice"
	_voice.bus = &"Sounds"
	add_child(_voice)
	_feet = AudioStreamPlayer.new()
	_feet.name = "Feet"
	_feet.bus = &"Sounds"
	add_child(_feet)
	_build_arc()
	held_sword = HeldSword.new()
	add_child(held_sword)
	resting_sword = LeaningSword.new()
	resting_sword.visible = false
	add_child(resting_sword)
	resting_sword.name = "RestingSword"
	look = LookInput.new(config)
	facing = Facing.new(config)
	collision_layer = 0
	collision_mask = 1 << (ConfigStore.level.solid_layer - 1)
	_build_sprite()
	add_to_group(LightCard.GROUP)
	_listener = AudioListener3D.new()
	_listener.name = "Listener"
	add_child(_listener)
	_listener.make_current()
	_apply_config()
	config.changed.connect(_apply_config)


## Where Ulun looks, as a 3D unit vector on the ground.
func look_direction() -> Vector3:
	return Vector3(look.direction.x, 0.0, look.direction.y)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		look.on_mouse_motion(event.relative.length())
	elif event is InputEventMouseButton and event.pressed:
		look.on_mouse_click()
	elif event is InputEventKey and event.pressed and not event.echo:
		look.on_keyboard()


func _physics_process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var right := Vector3.RIGHT
	var back := Vector3.BACK
	var yaw := 0.0
	if camera:
		right = _flat(camera.global_basis.x)
		back = _flat(camera.global_basis.z)
		yaw = atan2(-right.z, right.x)
	_yaw = yaw
	_listener.global_basis = Basis(right, Vector3.UP, back)

	health.tick(delta)
	var remembered_swing: bool = sword.tick(delta)
	var input := Vector2.ZERO
	if controls_enabled and _knock_left <= 0.0:
		input = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = (right * input.x + back * input.y) * config.move_speed
	var walking := _step_walk()
	if walking:
		velocity = _walk_velocity()
	if _knock_left > 0.0:
		_knock_left -= delta
		velocity += _knock
	move_and_slide()
	_moving = (input.length() > 0.0 or walking) and velocity.length() > MOVING_SPEED
	_update_footsteps(delta)

	if controls_enabled and ((Input.is_action_just_pressed("attack") and _may_attack() and sword.press()) or remembered_swing):
		_swing()
	var stick := Input.get_vector("look_left", "look_right", "look_up", "look_down", 0.0) if controls_enabled or aim_enabled else Vector2.ZERO
	var previous_device := look.device
	look.update(stick, yaw, _cursor_on_ground(camera), Vector2(global_position.x, global_position.z), delta)
	if look.device != previous_device:
		_show_cursor(look.device == LookInput.Device.MOUSE)
	facing.update(look.direction, yaw)
	_update_sprite(delta)


## Makes Ulun look toward `point` (and keep doing so) until stop_looking().
func look_toward(point: Vector3) -> void:
	var offset := Vector2(point.x - global_position.x, point.z - global_position.z)
	if offset.length() > 0.001:
		look.hold = offset.normalized()


func stop_looking() -> void:
	look.hold = null


## Walks Ulun through `spots` in order by himself, after `wait` seconds of
## standing, then emits walk_finished.
func walk_along(spots: Array[Vector3], wait := 0.0) -> void:
	_walk = spots.duplicate()
	_walk_wait = wait
	if _walk.is_empty():
		walk_finished.emit()


func cancel_walk() -> void:
	_walk.clear()
	stop_looking()


func is_walking() -> bool:
	return not _walk.is_empty()


## Drops the rest of a walk and stands at its end.
func finish_walk() -> void:
	if _walk.is_empty():
		return
	teleport(_walk[_walk.size() - 1])
	_walk.clear()
	walk_finished.emit()


## Drops spots he has reached. True while there is still somewhere to go.
func _step_walk() -> bool:
	if _walk_wait > 0.0 and not _walk.is_empty():
		_walk_wait -= get_physics_process_delta_time()
		return false
	while not _walk.is_empty() and Vector2(_walk[0].x - global_position.x, _walk[0].z - global_position.z).length() < WALK_REACHED:
		_walk.remove_at(0)
		if _walk.is_empty():
			walk_finished.emit()
	return not _walk.is_empty()


func _walk_velocity() -> Vector3:
	var toward := _flat(_walk[0] - global_position).normalized()
	look_toward(global_position + toward)
	return toward * config.move_speed


## Ulun's picture, which the dimming never darkens.
func card() -> Dictionary:
	var out := LightCard.from_sprite(_sprite)
	if not out.is_empty():
		out["lit"] = true
	return out


## Where Ulun stands, as (x, z) on the ground.
func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


## A charging deer at `from` reached Ulun. Costs hearts and pushes him away,
## unless he was hit a moment ago.
func take_charge(from: Vector3) -> void:
	if not health.take(combat_config.charge_damage):
		return
	push_back_from(from)
	_play("ulun_hurt")


## Pushes him away from `from` without hurting him.
func push_back_from(from: Vector3) -> void:
	var away := Vector3(global_position.x - from.x, 0.0, global_position.z - from.z).normalized()
	if away == Vector3.ZERO:
		away = -look_direction()
	_knock = away * combat_config.knockback_tiles / combat_config.knockback_seconds
	_knock_left = combat_config.knockback_seconds


## Moves Ulun to `at` (a new map's arrival spot) without touching his hearts.
func teleport(at: Vector3) -> void:
	global_position = at
	velocity = Vector3.ZERO
	_knock_left = 0.0
	reset_physics_interpolation()


## Puts Ulun back at `at` with full hearts and working controls.
func restart_at(at: Vector3) -> void:
	global_position = at
	velocity = Vector3.ZERO
	_knock_left = 0.0
	health.reset()
	controls_enabled = true
	reset_physics_interpolation()


func _may_attack() -> bool:
	return not can_attack.is_valid() or can_attack.call()


## Swings the sword in the look direction: every enemy inside the arc, with
## nothing blocking sight in between, takes a hit. The swing makes a noise.
func _swing() -> void:
	_swing_left = combat_config.swing_show_seconds
	_swing_elapsed = 0.0
	_play("sword_swing")
	held_sword.start_sweep(_screen_look())
	_show_arc()
	if noise_bus:
		noise_bus.make_noise(ground_position(), deer_config.swing_loudness, self)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var spot: Vector2 = enemy.ground_position()
		if Sword.in_arc(ground_position(), look.direction, spot, combat_config.swing_range_tiles, combat_config.swing_arc_degrees) \
				and _clear_line_to(spot):
			enemy.receive_hit(global_position)


## True when no wall, tree or rock stands between Ulun and the ground spot.
func _clear_line_to(spot: Vector2) -> bool:
	var height: float = ConfigStore.vision.sight_height
	var query := PhysicsRayQueryParameters3D.create(
		Vector3(global_position.x, height, global_position.z), Vector3(spot.x, height, spot.y),
		1 << (ConfigStore.level.blocks_sight_layer - 1))
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _play(sound_name: String) -> void:
	_voice.stream = Sounds.stream(sound_name)
	_voice.volume_db = Sounds.volume_db(sound_name, ConfigStore.sound)
	_voice.play()


func _build_arc() -> void:
	_arc = MeshInstance3D.new()
	_arc.name = "SwingArc"
	_arc.mesh = ImmediateMesh.new()
	_arc.top_level = true
	_arc.visible = false
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = combat_config.swing_arc_color
	material.render_priority = ARC_RENDER_PRIORITY
	_arc.material_override = material
	add_child(_arc)


## Where Ulun looks on the screen (x right, y down).
func _screen_look() -> Vector2:
	var right := Vector2(cos(_yaw), -sin(_yaw))
	var back := Vector2(sin(_yaw), cos(_yaw))
	return Vector2(look.direction.dot(right), look.direction.dot(back))


## A flat crescent on the ground showing where the swing reaches. It grows
## with the sweep (`progress` 0..1) and is drawn in the gold trail color.
func _show_arc(progress := 1.0) -> void:
	var trail: Color = ConfigStore.sword_look.trail_color
	var fade: float = ConfigStore.sword_look.trail_fade_seconds
	if fade > 0.0 and _swing_left < fade:
		trail.a *= clampf(_swing_left / fade, 0.0, 1.0)
	_arc.material_override.albedo_color = trail
	var mesh: ImmediateMesh = _arc.mesh
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var center := global_position + Vector3(0, 0.08, 0)
	var half := deg_to_rad(combat_config.swing_arc_degrees) / 2.0
	var base := look.direction.angle()
	var sweep_end := -half + 2.0 * half * clampf(progress, 0.0, 1.0)
	var reach: float = combat_config.swing_range_tiles
	var inner: float = combat_config.swing_arc_inner_fraction
	var steps := 16
	for i in steps:
		var a0 := base - half + (sweep_end + half) * i / steps
		var a1 := base - half + (sweep_end + half) * (i + 1) / steps
		var inner0 := center + Vector3(cos(a0), 0, sin(a0)) * reach * inner
		var inner1 := center + Vector3(cos(a1), 0, sin(a1)) * reach * inner
		var outer0 := center + Vector3(cos(a0), 0, sin(a0)) * reach
		var outer1 := center + Vector3(cos(a1), 0, sin(a1)) * reach
		for v in [inner0, outer0, outer1, inner0, outer1, inner1]:
			mesh.surface_add_vertex(v)
	mesh.surface_end()
	_arc.visible = true


## A footstep every interval while walking, heard by the player and by enemies;
## standing still is silent.
func _update_footsteps(delta: float) -> void:
	if not _moving:
		_step_time = 0.0
		return
	_step_time += delta
	if _step_time >= deer_config.footstep_noise_interval:
		_step_time -= deer_config.footstep_noise_interval
		var sound: String = "step_" + (floor_under.call(ground_position()) if floor_under.is_valid() else "grass")
		_feet.stream = Sounds.stream(sound)
		_feet.volume_db = Sounds.volume_db(sound, ConfigStore.sound)
		_feet.play()
		if noise_bus:
			noise_bus.make_noise(ground_position(), deer_config.footstep_loudness, self)


## The cursor's spot on the plane at sight height, as (x, z), or null.
func _cursor_on_ground(camera: Camera3D) -> Variant:
	if camera == null or look.device != LookInput.Device.MOUSE:
		return null
	var mouse := get_viewport().get_mouse_position()
	var hit = Plane(Vector3.UP, ConfigStore.vision.sight_height).intersects_ray(
		camera.project_ray_origin(mouse), camera.project_ray_normal(mouse))
	if hit == null:
		return null
	return Vector2(hit.x, hit.z)


func _show_cursor(visible_cursor: bool) -> void:
	cursor_hidden = not visible_cursor
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible_cursor else Input.MOUSE_MODE_HIDDEN


func _update_sprite(delta: float) -> void:
	_sprite.flip_h = facing.flipped
	resting_sword.visible = false
	if lying:
		_sprite.visible = false
		held_sword.visible = false
		return
	if resting:
		_show_resting()
		return
	held_sword.advance(delta)
	var moving: bool = _moving or stepping
	var armed := _is_armed()
	var has_cycle := false
	if armed:
		_show_armed(moving)
	else:
		var wanted: String = facing.view
		var walk_cycle := "walk_" + facing.view
		has_cycle = moving and _sprite.sprite_frames.has_animation(walk_cycle)
		if has_cycle:
			wanted = walk_cycle
		if _sprite.animation != wanted:
			_sprite.play(wanted)
	# Views without a drawn walk cycle are animated in code: a hop and a squash.
	if moving and not has_cycle and not armed:
		_bob_time += delta
		var hop := absf(sin(_bob_time * PI * config.bob_hz))
		_sprite.position = Vector3(0.0, hop * config.bob_amplitude, 0.0)
		_sprite.scale = Vector3(1.0 + hop * config.walk_squash, 1.0 - hop * config.walk_squash, 1.0)
	else:
		_bob_time = 0.0
		_sprite.position = Vector3.ZERO
		_sprite.scale = Vector3.ONE
	_sprite.scale.x *= ConfigStore.character_widths.scale_for("ulun", String(_sprite.animation).trim_prefix(ARMED))
	# The swing's arc, and a short squash where the swing isn't drawn.
	if _swing_left > 0.0:
		_swing_left -= delta
		if not armed:
			var squash: float = combat_config.swing_squash
			_sprite.scale *= Vector3(1.0 + squash, 1.0 - squash, 1.0)
		_swing_elapsed += delta
		if _swing_left <= 0.0:
			_arc.visible = false
		else:
			_show_arc(_swing_elapsed / ConfigStore.sword_look.sweep_seconds)
	_sprite.position.y += visual_drop
	if at_seat or _is_in_front_of_a_seat():
		_sprite.position += _toward_camera() * ConfigStore.rest.seat_lift_tiles
	_lean_into_swing()
	# Blinks while he can't be hurt; pictures can't fade, so it turns on and off.
	if health.is_unhurtable():
		_blink_time += delta
		_sprite.visible = fmod(_blink_time * combat_config.blink_hz, 1.0) < 0.5
	else:
		_blink_time = 0.0
		_sprite.visible = true
	_update_held_sword()


func _has_sword_in_hand() -> bool:
	return _may_attack() and not hands_empty


## True when the view he faces is drawn holding the sword, and he holds it.
func _is_armed() -> bool:
	return _has_sword_in_hand() and _sprite.sprite_frames.has_animation(ARMED + facing.view)


## Standing, walking or swinging, with the sword drawn in his hand.
func _show_armed(moving: bool) -> void:
	var time: float = held_sword.swing_time
	if time >= 0.0:
		var share: float = time / HeldSword.swing_seconds(ConfigStore.sword_look)
		var ends: PackedFloat32Array = ConfigStore.sword_look.drawn_frame_ends
		var frame := 0
		while frame < mini(ends.size(), SWING_FRAMES) - 1 and share >= ends[frame]:
			frame += 1
		_sprite.animation = ARMED + "swing_" + facing.view
		_sprite.frame = frame
		return
	var wanted := ARMED + ("walk_" if moving else "") + facing.view
	if _sprite.animation != wanted:
		_sprite.play(wanted)


## The way to the camera. A picture drawn that way is nearer, so what is beside
## him does not cut into it, and the camera has no perspective, so it stays in
## the same place on screen.
func _toward_camera() -> Vector3:
	var camera := get_viewport().get_camera_3d()
	return camera.global_basis.z if camera else Vector3.ZERO


## True when he is close to a stone, bench or bed, on the camera's side of it.
func _is_in_front_of_a_seat() -> bool:
	var toward := _toward_camera()
	for place in get_tree().get_nodes_in_group(RestingPlace.GROUP):
		if place.edge_distance(ground_position()) <= ConfigStore.rest.front_reach_tiles \
				and place.is_in_front(ground_position(), Vector2(toward.x, toward.z)):
			return true
	return false


## Sitting with his eyes closed, or his front picture lowered while the sitting
## one is missing.
func _show_resting() -> void:
	var rest: Resource = ConfigStore.rest
	var drawn := _sprite.sprite_frames.has_animation("rest")
	_sprite.play("rest" if drawn else "front")
	_sprite.flip_h = false
	_sprite.visible = true
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.basis = Basis.from_scale(Vector3.ONE * (rest.sitting_height_tiles / config.sprite_height_tiles if drawn else 1.0))
	_sprite.position = _toward_camera() * rest.seat_lift_tiles
	_sprite.position.y += 0.0 if drawn else -rest.lowered_tiles
	_arc.visible = false
	_swing_left = 0.0
	held_sword.visible = false
	_lean_sword_beside()


## The sword he carries stands on the floor beside him while he sits.
func _lean_sword_beside() -> void:
	resting_sword.visible = _has_sword_in_hand()
	var camera := get_viewport().get_camera_3d()
	if not resting_sword.visible or camera == null:
		return
	var right := camera.global_basis.x
	resting_sword.global_position = global_position + Vector3(right.x, 0.0, right.z).normalized() * ConfigStore.rest.sword_beside_tiles + _toward_camera() * ConfigStore.rest.seat_lift_tiles
	resting_sword.show_glow(held_sword.eye_glow_goal)


func _update_held_sword() -> void:
	held_sword.visible = _has_sword_in_hand() and _sprite.visible
	if not held_sword.visible:
		return
	held_sword.camera = get_viewport().get_camera_3d()
	if _is_armed():
		held_sword.show_drawn(eye_spot(), facing.view.begins_with("back"))
		return
	var hands: Resource = ConfigStore.sword_hands
	var hand := carrying_hand()
	var swing: float = (hand.x - hands.hand(facing.view, 0).x) / hands.picture_pixels * config.sprite_height_tiles
	held_sword.update_pose(hand_spot(hand), facing.view, facing.flipped, swing, hand.z > 0.5)


## Where the eye of the drawn sword is in the world; the sword's grip when the
## picture showing has no mark.
func eye_spot() -> Vector3:
	var texture := _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)
	var mark: Variant = ConfigStore.sword_eyes.eye(texture.resource_path.get_file().get_basename())
	if mark == null:
		return hand_spot(carrying_hand())
	return _picture_spot(mark, Vector2(texture.get_size()))


## Where the sword's grip is, on the picture. The drawn fist jumps a long way
## between walking pictures, so the sword follows it only part of the way.
func carrying_hand() -> Vector3:
	var hands: Resource = ConfigStore.sword_hands
	var standing: Vector3 = hands.hand(facing.view, 0)
	return standing.lerp(hands.hand(facing.view, shown_picture()), ConfigStore.sword_look.walk_hand_follow)


## Which of the view's pictures is showing: 0 standing, 1 to 4 walking.
func shown_picture() -> int:
	return 1 + _sprite.frame if _sprite.animation.begins_with("walk_") else 0


## Where a point marked on Ulun's picture (in source pixels) is in the world.
func hand_spot(hand: Vector3) -> Vector3:
	var side: float = ConfigStore.sword_hands.picture_pixels
	return _picture_spot(Vector2(hand.x, hand.y), Vector2(side, side))


## A point of a picture `size` pixels big, standing on his feet and centered.
func _picture_spot(point: Vector2, size: Vector2) -> Vector3:
	var scale_tiles: float = config.sprite_height_tiles / size.y
	var x: float = (point.x - size.x / 2.0) * scale_tiles
	var y: float = (size.y - point.y) * scale_tiles
	if facing.flipped:
		x = -x
	var card := _card_basis(_lean_degrees())
	return global_position + _sprite.position + card * Vector3(x * _sprite.scale.x, y * _sprite.scale.y, 0.0)


## He leans into a swing only where the swing isn't drawn.
func _lean_degrees() -> float:
	if String(_sprite.animation).begins_with(ARMED):
		return 0.0
	return HeldSword.lean(ConfigStore.sword_look, held_sword.swing_time, held_sword.sweep_look)


## The directions of an upright picture facing the camera, tipped `degrees`
## clockwise about its feet.
func _card_basis(degrees: float) -> Basis:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Basis.IDENTITY
	var back := _flat(camera.global_basis.z)
	return Basis(_flat(camera.global_basis.x), Vector3.UP, back).rotated(back, -deg_to_rad(degrees))


## A billboard can't be tipped, so for the swing his picture stops being one and
## is turned to the camera by hand.
func _lean_into_swing() -> void:
	var degrees := _lean_degrees()
	var size := _sprite.scale
	var mode := BaseMaterial3D.BILLBOARD_FIXED_Y if degrees == 0.0 else BaseMaterial3D.BILLBOARD_DISABLED
	if _sprite.billboard != mode:
		_sprite.billboard = mode
	_sprite.basis = Basis.from_scale(size) if degrees == 0.0 else _card_basis(degrees) * Basis.from_scale(size)


func _apply_config() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = config.body_radius
	capsule.height = config.body_height
	_shape.shape = capsule
	_shape.position.y = config.body_height / 2.0
	var frames := _sprite.sprite_frames
	if frames:
		for animation in frames.get_animation_names():
			if animation.contains("walk_"):
				frames.set_animation_speed(animation, config.walk_fps)
		var texture := frames.get_frame_texture("front", 0)
		_sprite.pixel_size = config.sprite_height_tiles / float(texture.get_height())
		_sprite.offset = Vector2(0.0, texture.get_height() / 2.0) # feet on the origin


func _build_sprite() -> void:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for view in VIEWS:
		var still := _texture("farmer_%s.png" % view)
		if still == null and STAND_IN.has(view):
			still = _texture("farmer_%s.png" % STAND_IN[view])
		frames.add_animation(view)
		frames.set_animation_loop(view, false)
		frames.add_frame(view, still)
		var cycle: Array[Texture2D] = []
		for i in WALK_FRAMES:
			var frame := _texture("farmer_walk_%s_%d.png" % [view, i])
			if frame != null:
				cycle.append(frame)
		if cycle.size() == WALK_FRAMES:
			frames.add_animation("walk_" + view)
			frames.set_animation_loop("walk_" + view, true)
			for frame in cycle:
				frames.add_frame("walk_" + view, frame)
	for view in VIEWS:
		_add_armed(frames, view)
	var sitting := _texture("farmer_rest.png")
	if sitting != null:
		frames.add_animation("rest")
		frames.set_animation_loop("rest", false)
		frames.add_frame("rest", sitting)
	_sprite.sprite_frames = frames
	_sprite.centered = true
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.shaded = false
	_sprite.animation = "front"
	_sprite.play("front")


## The pictures of a view drawn holding the sword, when all of them are there.
## Any other view keeps the separate sword.
func _add_armed(frames: SpriteFrames, view: String) -> void:
	var cycles := {view: [_texture("farmer_sword_%s.png" % view)], "walk_" + view: [], "swing_" + view: []}
	for i in WALK_FRAMES:
		cycles["walk_" + view].append(_texture("farmer_sword_walk_%s_%d.png" % [view, i]))
	for i in SWING_FRAMES:
		cycles["swing_" + view].append(_texture("farmer_sword_swing_%s_%d.png" % [view, i]))
	for cycle: Array in cycles.values():
		if null in cycle:
			return
	for animation: String in cycles:
		frames.add_animation(ARMED + animation)
		frames.set_animation_loop(ARMED + animation, animation.begins_with("walk_"))
		for frame: Texture2D in cycles[animation]:
			frames.add_frame(ARMED + animation, frame)


func _texture(file: String) -> Texture2D:
	var path := CHARACTER_DIR + file
	return load(path) if ResourceLoader.exists(path) else null


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z).normalized()
