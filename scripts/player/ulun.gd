extends CharacterBody3D
## Ulun, the player. Walks with the move actions (relative to the screen) and
## looks independently with the right stick or the mouse. His picture follows
## where he looks, not where he walks.

const LookInput := preload("res://scripts/player/look_input.gd")
const Facing := preload("res://scripts/player/facing.gd")
const PlayerConfig := preload("res://scripts/config/player_config.gd")

const SPRITE_FILES := {
	"front": ["res://assets/characters/farmer_front.png"],
	"back": ["res://assets/characters/farmer_back.png"],
	"side": ["res://assets/characters/farmer_side.png"],
	"walk_side": [
		"res://assets/characters/farmer_walk_side_0.png",
		"res://assets/characters/farmer_walk_side_1.png",
		"res://assets/characters/farmer_walk_side_2.png",
		"res://assets/characters/farmer_walk_side_3.png",
	],
}
## Walking slower than this (tiles per second) counts as standing still.
const MOVING_SPEED := 0.1

@export var config: PlayerConfig

## Where Ulun looks now, as a unit vector on the ground.
var look: LookInput
var facing: Facing
## True while the gamepad aims and the mouse cursor is hidden.
var cursor_hidden := false

@onready var _sprite: AnimatedSprite3D = $Sprite
@onready var _shape: CollisionShape3D = $Collision

var _bob_time := 0.0
var _moving := false


func _ready() -> void:
	if config == null:
		config = ConfigStore.player
	look = LookInput.new(config)
	facing = Facing.new(config)
	collision_layer = 0
	collision_mask = 1 << (ConfigStore.level.solid_layer - 1)
	_build_sprite()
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

	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = (right * input.x + back * input.y) * config.move_speed
	move_and_slide()
	_moving = input.length() > 0.0 and velocity.length() > MOVING_SPEED

	var stick := Input.get_vector("look_left", "look_right", "look_up", "look_down", 0.0)
	var previous_device := look.device
	look.update(stick, yaw, _cursor_on_ground(camera), Vector2(global_position.x, global_position.z), delta)
	if look.device != previous_device:
		_show_cursor(look.device == LookInput.Device.MOUSE)
	facing.update(look.direction, yaw)
	_update_sprite(delta)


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
	var side: bool = facing.view == Facing.SIDE
	_sprite.flip_h = facing.flipped
	var wanted: String = facing.view
	if side and _moving:
		wanted = "walk_side"
	if _sprite.animation != wanted:
		_sprite.play(wanted)
	_sprite.speed_scale = 1.0
	if _moving and not side:
		_bob_time += delta
		_sprite.position.y = absf(sin(_bob_time * TAU * config.bob_hz * 0.5)) * config.bob_amplitude
	else:
		_bob_time = 0.0
		_sprite.position.y = 0.0


func _apply_config() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = config.body_radius
	capsule.height = 1.6
	_shape.shape = capsule
	_shape.position.y = 0.8
	var frames := _sprite.sprite_frames
	if frames:
		frames.set_animation_speed("walk_side", config.walk_fps)
		var texture := frames.get_frame_texture("front", 0)
		_sprite.pixel_size = config.sprite_height_tiles / float(texture.get_height())
		_sprite.offset = Vector2(0.0, texture.get_height() / 2.0) # feet on the origin


func _build_sprite() -> void:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for animation in SPRITE_FILES:
		frames.add_animation(animation)
		frames.set_animation_loop(animation, animation == "walk_side")
		for path in SPRITE_FILES[animation]:
			frames.add_frame(animation, load(path))
	_sprite.sprite_frames = frames
	_sprite.centered = true
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.shaded = false
	_sprite.animation = "front"
	_sprite.play("front")


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z).normalized()
