extends Node3D
## 🗡️ Nilpauyki in Ulun's hand. A flat picture that always faces the camera
## (copied from the camera every frame, so it can roll in the screen plane),
## with its pivot at the grip. Ulun says where his hand is; the pure `pose()`
## works out the roll and the sweep's reach, and this node only applies them.
##
## Hits never depend on this: the swing's hit test happens on the button press
## (see Ulun._swing), so the sweep is only the picture.

const SwordLookConfig := preload("res://scripts/config/sword_look_config.gd")
const GLOW_SHADER := preload("res://scripts/spirit/eye_glow.gdshader")
## Like the spirit, the glow is drawn after the dimming (priority 0).
const GLOW_RENDER_PRIORITY := 11
const PICTURE := "res://assets/characters/nilpauyki_awake.png"
const BACK := "res://assets/characters/nilpauyki_back.png"

var config: Resource
## The picture to use. Tests point it at a missing file.
var picture_path := PICTURE
## Its back, which has no eye. Tests point it at a missing file.
var back_path := BACK
## Its back is toward the camera: no eye, no glow.
var showing_back := false
## The side last asked for, or null, and whether there was a picture to swap.
var _asked_back: Variant = null
var _swapped := false
## The camera whose orientation the sword copies. Set by Ulun each frame.
var camera: Camera3D
## Seconds into the swing (sweep, then follow-through), or -1 when there is none.
var swing_time := -1.0
## Where the sweep points on screen (x right, y down).
var sweep_look := Vector2.RIGHT

## How strongly the eye should glow; it fades there. 0 = no glow.
var eye_glow_goal := 0.0

var _eye_glow := 0.0
var _eye: MeshInstance3D
## Where the eye glow sits on the separate sword.
var _eye_home := Vector3.ZERO
## True while Ulun's own picture shows the sword, and this one only glows.
var drawn_in_hand := false
## True while that picture shows the sword's back.
var drawn_from_behind := false
var _picture: Node3D
var uses_picture := false
## The pose last applied, for tests and screenshots.
var last_pose: Dictionary = {}


## The pose for a facing view. `view` is one of front, back, side, front_side,
## back_side; `flipped` mirrors a left-facing view; `hand_swing` is how far the
## hand is from its standing place, in tiles to the right (before mirroring);
## `time` is seconds into a swing or -1; `look_screen` is where Ulun looks on
## screen (x right, y down).
## Returns {reach: Vector2 (screen tiles from the hand, x right, y up),
## roll: float (degrees, clockwise)}.
static func pose(cfg: Resource, view: String, flipped: bool, hand_swing: float, time: float, look_screen: Vector2) -> Dictionary:
	var rest: float = cfg.get(view + "_roll") + cfg.walk_roll_per_tile * hand_swing
	if flipped:
		rest = -rest
	if time < 0.0 or time >= swing_seconds(cfg):
		return {"reach": Vector2.ZERO, "roll": rest}
	# The sweep follows the look direction, so it needs no mirroring.
	var center := 90.0 - rad_to_deg(atan2(-look_screen.y, look_screen.x))
	var half: float = cfg.sweep_arc_degrees / 2.0
	if time < cfg.sweep_seconds:
		var sweep: float = time / cfg.sweep_seconds
		var eased := 1.0 - pow(1.0 - sweep, cfg.sweep_ease)
		var direction := Vector2(look_screen.x, -look_screen.y).normalized()
		return {"reach": direction * cfg.sweep_reach_tiles * sin(PI * sweep), "roll": lerpf(center - half, center + half, eased)}
	var follow: float = (time - cfg.sweep_seconds) / cfg.follow_seconds
	var carried: float = center + half + cfg.follow_degrees * sin(minf(follow * 2.0, 1.0) * PI / 2.0)
	var home := smoothstep(0.5, 1.0, follow)
	return {"reach": Vector2.ZERO, "roll": rad_to_deg(lerp_angle(deg_to_rad(carried), deg_to_rad(rest), home))}


## How long a whole swing lasts, follow-through included.
static func swing_seconds(cfg: Resource) -> float:
	return cfg.sweep_seconds + cfg.follow_seconds


## How far Ulun leans at `time` into a swing, in degrees, clockwise on screen.
static func lean(cfg: Resource, time: float, look_screen: Vector2) -> float:
	if time < 0.0 or time >= swing_seconds(cfg):
		return 0.0
	var side := 1.0 if look_screen.x >= 0.0 else -1.0
	return side * cfg.lean_degrees * sin(PI * time / swing_seconds(cfg))


func _ready() -> void:
	if config == null:
		config = ConfigStore.sword_look
	name = "HeldSword"
	top_level = true
	_build_eye()
	_build_picture()
	config.changed.connect(_build_picture)


## Starts a sweep toward `look_screen`.
func start_sweep(look_screen: Vector2) -> void:
	swing_time = 0.0
	sweep_look = look_screen


## Moves the swing on. Called every frame, whether or not the sword is shown.
func advance(delta: float) -> void:
	if swing_time >= 0.0:
		swing_time += delta
		if swing_time >= swing_seconds(config):
			swing_time = -1.0


func _process(delta: float) -> void:
	var spirit: Resource = ConfigStore.spirit
	var step: float = spirit.glow_strength * delta / spirit.glow_fade_seconds if spirit.glow_fade_seconds > 0.0 else INF
	_eye_glow = move_toward(_eye_glow, eye_glow_goal, step)
	_eye.visible = _eye_glow > 0.0 and not showing_back
	if not _eye.visible:
		return
	(_eye.mesh as QuadMesh).size = Vector2.ONE * spirit.glow_radius_tiles * 2.0
	var material: ShaderMaterial = _eye.material_override
	material.set_shader_parameter("glow_color", spirit.glow_color)
	material.set_shader_parameter("strength", _eye_glow * (spirit.glow_back_share if drawn_from_behind else 1.0))
	material.set_shader_parameter("ring", 1.0 if drawn_from_behind else 0.0)


## Turns it to show its back or its front. False while there is no picture of
## its back, and the front stays.
func show_back(on: bool) -> bool:
	showing_back = on
	if _asked_back != on:
		_asked_back = on
		_swapped = uses_picture and ResourceLoader.exists(back_path)
		if _swapped:
			(_picture as Sprite3D).texture = load(back_path if on else picture_path)
	return _swapped


## Places and turns the sword for this frame, its grip on `hand` (a spot in the
## world, in the plane of Ulun's picture).
func update_pose(hand: Vector3, view: String, flipped: bool, hand_swing: float, behind: bool) -> void:
	last_pose = pose(config, view, flipped, hand_swing, swing_time, sweep_look)
	last_pose["behind"] = behind
	_set_drawn(false)
	if camera == null:
		global_position = hand
		return
	var reach: Vector2 = last_pose["reach"]
	var shift: float = config.depth_shift_tiles * (-1.0 if behind else 1.0)
	global_position = hand + camera.global_basis.x * reach.x + camera.global_basis.y * reach.y + camera.global_basis.z * shift
	# Face the camera, then roll around the line of sight.
	global_basis = camera.global_basis.rotated(camera.global_basis.z, -deg_to_rad(last_pose["roll"]))


## The sword is drawn in Ulun's picture: show none here, and put the eye's glow
## on `eye` (a spot in the world). Seen from behind, the eye is turned away and
## only a soft light shows around the edge of its stone.
func show_drawn(eye: Vector3, from_behind := false) -> void:
	drawn_from_behind = from_behind
	_set_drawn(true)
	last_pose = {}
	global_position = eye
	if camera != null:
		global_basis = camera.global_basis


func _set_drawn(on: bool) -> void:
	drawn_in_hand = on
	drawn_from_behind = drawn_from_behind and on
	_picture.visible = not on
	# A little toward the camera, so that it is over the drawn stone.
	_eye.position = Vector3(0.0, 0.0, 0.02) if on else _eye_home


func _build_eye() -> void:
	_eye = MeshInstance3D.new()
	_eye.name = "EyeGlow"
	_eye.mesh = QuadMesh.new()
	_eye.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = GLOW_SHADER
	material.render_priority = GLOW_RENDER_PRIORITY
	_eye.material_override = material
	_eye.visible = false
	add_child(_eye)


func _build_picture() -> void:
	# A little in front of the blade, on the eye stone.
	_eye_home = Vector3(0.0, (config.grip_fraction - config.eye_fraction) * config.picture_height_tiles, 0.02)
	_eye.position = _eye_home
	drawn_in_hand = false
	if _picture != null:
		_picture.queue_free()
	_asked_back = null # the new picture shows the front
	if ResourceLoader.exists(picture_path):
		var texture: Texture2D = load(picture_path)
		var sprite := Sprite3D.new()
		sprite.texture = texture
		sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sprite.shaded = false
		sprite.pixel_size = config.picture_height_tiles / float(texture.get_height())
		sprite.offset = Vector2(0.0, (config.grip_fraction - 0.5) * texture.get_height())
		_picture = sprite
		uses_picture = true
	else:
		var mesh := QuadMesh.new()
		mesh.size = Vector2(0.12, config.picture_height_tiles)
		var material := StandardMaterial3D.new()
		material.albedo_color = config.stand_in_color
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mesh.material = material
		var quad := MeshInstance3D.new()
		quad.mesh = mesh
		quad.position.y = (config.grip_fraction - 0.5) * config.picture_height_tiles
		_picture = quad
		uses_picture = false
	_picture.name = "Picture"
	add_child(_picture)
