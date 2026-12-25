extends Node3D
## 🗡️ Nilpauyki in Ulun's hand. A flat picture that always faces the camera
## (copied from the camera every frame, so it can roll in the screen plane),
## with its pivot at the grip. The pose for a view, a walk phase or a sweep is
## worked out by the pure `pose()`; this node only applies it.
##
## Hits never depend on this: the swing's hit test happens on the button press
## (see Ulun._swing), so the sweep is only the picture.

const SwordLookConfig := preload("res://scripts/config/sword_look_config.gd")
const PICTURE := "res://assets/characters/nilpauyki_awake.png"

var config: Resource
## The picture to use. Tests point it at a missing file.
var picture_path := PICTURE
## The camera whose orientation the sword copies. Set by Ulun each frame.
var camera: Camera3D
## Seconds into the sweep, or -1 when there is none.
var sweep_time := -1.0
## Where the sweep points on screen (x right, y down).
var sweep_look := Vector2.RIGHT

var _picture: Node3D
var uses_picture := false
## The pose last applied, for tests and screenshots.
var last_pose: Dictionary = {}


## The pose for a facing view. `view` is one of front, back, side, front_side,
## back_side; `flipped` mirrors a left-facing view; `walk_phase` is 0..1 along
## a walk cycle or -1 when standing; `sweep` is 0..1 through a swing or -1 when
## not swinging; `look_screen` is where Ulun looks on screen (x right, y down).
## Returns {offset: Vector2 (screen tiles, x right, y up), roll: float (degrees,
## clockwise), behind: bool}.
static func pose(cfg: Resource, view: String, flipped: bool, walk_phase: float, sweep: float, look_screen: Vector2) -> Dictionary:
	var offset: Vector2 = cfg.get(view + "_offset")
	var roll: float = cfg.get(view + "_roll")
	var behind: bool = cfg.get(view + "_behind")
	if walk_phase >= 0.0:
		roll += cfg.sway_roll_degrees * sin(walk_phase * TAU)
		offset.y += absf(sin(walk_phase * TAU)) * cfg.sway_bob_tiles
	if sweep >= 0.0 and sweep < 1.0:
		var math_angle := rad_to_deg(atan2(-look_screen.y, look_screen.x))
		var center := 90.0 - math_angle
		var half: float = cfg.sweep_arc_degrees / 2.0
		var eased := 1.0 - pow(1.0 - sweep, cfg.sweep_ease)
		roll = lerpf(center - half, center + half, eased)
		var direction := Vector2(look_screen.x, -look_screen.y).normalized()
		offset += direction * cfg.sweep_reach_tiles * sin(PI * sweep)
		# Mirror handling: the sweep already follows the look direction.
		return {"offset": offset, "roll": roll, "behind": behind}
	if flipped:
		offset.x = -offset.x
		roll = -roll
	return {"offset": offset, "roll": roll, "behind": behind}


func _ready() -> void:
	if config == null:
		config = ConfigStore.sword_look
	name = "HeldSword"
	top_level = true
	_build_picture()
	config.changed.connect(_build_picture)


## Starts a sweep toward `look_screen`.
func start_sweep(look_screen: Vector2) -> void:
	sweep_time = 0.0
	sweep_look = look_screen


## Places and turns the sword for this frame. `anchor` is where Ulun's feet
## are, `lift` his hop, and `walk_phase` the phase of his walk (-1 standing).
func update_pose(anchor: Vector3, lift: float, view: String, flipped: bool, walk_phase: float, delta: float) -> void:
	var sweep := -1.0
	if sweep_time >= 0.0:
		sweep_time += delta
		sweep = sweep_time / config.sweep_seconds
		if sweep >= 1.0:
			sweep_time = -1.0
			sweep = -1.0
	last_pose = pose(config, view, flipped, walk_phase, sweep, sweep_look)
	if camera == null:
		global_position = anchor
		return
	var right := camera.global_basis.x
	var up := camera.global_basis.y
	var toward_camera := camera.global_basis.z
	var shift: float = config.depth_shift_tiles * (-1.0 if last_pose["behind"] else 1.0)
	var offset: Vector2 = last_pose["offset"]
	global_position = anchor + right * offset.x + up * (offset.y + lift) + toward_camera * shift
	# Face the camera, then roll around the line of sight.
	global_basis = camera.global_basis.rotated(camera.global_basis.z, -deg_to_rad(last_pose["roll"]))


func _build_picture() -> void:
	if _picture != null:
		_picture.queue_free()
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
