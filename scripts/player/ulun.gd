extends CharacterBody3D
## Ulun, the player. Walks with the move actions (relative to the screen) and
## looks independently with the right stick or the mouse. His picture follows
## where he looks, not where he walks.

const LookInput := preload("res://scripts/player/look_input.gd")
const Facing := preload("res://scripts/player/facing.gd")
const PlayerConfig := preload("res://scripts/config/player_config.gd")

const CHARACTER_DIR := "res://assets/characters/"
const VIEWS := ["front", "back", "side", "front_side", "back_side"]
## A view whose picture hasn't been drawn yet shows this one instead.
const STAND_IN := {"front_side": "side", "back_side": "side"}
const WALK_FRAMES := 4
## Walking slower than this (tiles per second) counts as standing still.
const MOVING_SPEED := 0.1

@export var config: PlayerConfig
## Where Ulun's footsteps and swings are heard. Set by the game scene.
var noise_bus: Node
## Hearing values (footstep interval and loudness). Defaults to the store's.
var deer_config: Resource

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
var _step_time := 0.0


func _ready() -> void:
	if config == null:
		config = ConfigStore.player
	if deer_config == null:
		deer_config = ConfigStore.deer
	look = LookInput.new(config)
	facing = Facing.new(config)
	collision_layer = 0
	collision_mask = 1 << (ConfigStore.level.solid_layer - 1)
	_build_sprite()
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
	_listener.global_basis = Basis(right, Vector3.UP, back)

	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = (right * input.x + back * input.y) * config.move_speed
	move_and_slide()
	_moving = input.length() > 0.0 and velocity.length() > MOVING_SPEED
	_update_footsteps(delta)

	var stick := Input.get_vector("look_left", "look_right", "look_up", "look_down", 0.0)
	var previous_device := look.device
	look.update(stick, yaw, _cursor_on_ground(camera), Vector2(global_position.x, global_position.z), delta)
	if look.device != previous_device:
		_show_cursor(look.device == LookInput.Device.MOUSE)
	facing.update(look.direction, yaw)
	_update_sprite(delta)


## Where Ulun stands, as (x, z) on the ground.
func ground_position() -> Vector2:
	return Vector2(global_position.x, global_position.z)


## A footstep noise every interval while walking; standing still is silent.
func _update_footsteps(delta: float) -> void:
	if not _moving:
		_step_time = 0.0
		return
	_step_time += delta
	if _step_time >= deer_config.footstep_noise_interval:
		_step_time -= deer_config.footstep_noise_interval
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
	var wanted: String = facing.view
	var walk_cycle := "walk_" + facing.view
	var has_cycle := _moving and _sprite.sprite_frames.has_animation(walk_cycle)
	if has_cycle:
		wanted = walk_cycle
	if _sprite.animation != wanted:
		_sprite.play(wanted)
	# Views without a drawn walk cycle are animated in code: a hop and a squash.
	if _moving and not has_cycle:
		_bob_time += delta
		var hop := absf(sin(_bob_time * PI * config.bob_hz))
		_sprite.position.y = hop * config.bob_amplitude
		_sprite.scale = Vector3(1.0 + hop * config.walk_squash, 1.0 - hop * config.walk_squash, 1.0)
	else:
		_bob_time = 0.0
		_sprite.position.y = 0.0
		_sprite.scale = Vector3.ONE


func _apply_config() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = config.body_radius
	capsule.height = config.body_height
	_shape.shape = capsule
	_shape.position.y = config.body_height / 2.0
	var frames := _sprite.sprite_frames
	if frames:
		for animation in frames.get_animation_names():
			if animation.begins_with("walk_"):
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
	_sprite.sprite_frames = frames
	_sprite.centered = true
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.shaded = false
	_sprite.animation = "front"
	_sprite.play("front")


func _texture(file: String) -> Texture2D:
	var path := CHARACTER_DIR + file
	return load(path) if ResourceLoader.exists(path) else null


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z).normalized()
