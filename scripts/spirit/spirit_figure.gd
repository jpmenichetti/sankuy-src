extends Node3D
## Kalunuyki's see-through figure, which only the player sees. The game tells it
## about each dialog line; it rises from the sword on his first line that shows
## him, floats behind Ulun's shoulder turned the way Ulun is, and fades out when
## the scenes end. It is only a picture: no body, no shadow, in no group, so
## walking, sight, the sword and enemies never know about it.
##
## Pictures: assets/characters/kalunuyki_spirit_<view>.png, facing right. A
## missing view uses the closest one there is, and a plain pale-blue shape
## stands in until the front picture exists. The armored kalunuyki_front.png and
## kalunuyki_side.png are for Act 3 and are never used here.

const Place := preload("res://scripts/spirit/spirit_place.gd")
const SHADER := preload("res://scripts/spirit/spirit.gdshader")
const CHARACTER_DIR := "res://assets/characters/"
const SLUG := "kalunuyki_spirit"
const SPEAKER := "Kalunuyki"
const VIEWS := ["front", "side", "front_side", "back_side", "back"]
## What to show for a view that hasn't been drawn, best first.
const INSTEAD := {
	"front": [], "side": ["front_side", "front"], "front_side": ["side", "front"],
	"back_side": ["side", "back", "front"], "back": ["back_side", "side", "front"],
}
## Drawn after the dimming (priority 0), so the cone never changes him.
const RENDER_PRIORITY := 11

var config: Resource
var ulun: CharacterBody3D
## Whether the grid cell is open floor: is_open(Vector2i) -> bool.
var is_open: Callable = func(_cell: Vector2i) -> bool: return true
## Whether he may show at all right now (Ulun holds the sword).
var may_show: Callable = func() -> bool: return true
## Who he must not cover: people() -> [{spot: Vector2, height: float}].
var people: Callable = func() -> Array: return []
## Where his pictures are read from. Tests point it elsewhere.
var character_dir := CHARACTER_DIR
var uses_pictures := false

var _mesh: MeshInstance3D
var _material: ShaderMaterial
var _pictures := {}
## True from his first line that shows him until the scenes end.
var _present := false
var _faint := false
var _afraid := false
var _opacity := 0.0
## 0 at the sword, 1 at his spot.
var _risen := 0.0
## His spot, measured from Ulun.
var _offset := Vector2.ZERO
## The shoulder he prefers: 1 right, -1 left, 0 not picked yet.
var _side := 0.0
var _time := 0.0


func _ready() -> void:
	if config == null:
		config = ConfigStore.spirit
	name = "Spirit"
	top_level = true
	# Placed every frame from Ulun's drawn position, so it needs no smoothing.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_load_pictures()
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.render_priority = RENDER_PRIORITY
	var quad := QuadMesh.new()
	quad.center_offset = Vector3(0.0, 0.5, 0.0) # feet on the origin
	quad.material = _material
	_mesh = MeshInstance3D.new()
	_mesh.name = "Picture"
	_mesh.mesh = quad
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mesh.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(_mesh)
	visible = false
	config.changed.connect(_on_config_changed)


## A dialog line appeared: who says it, and its `@spirit` mark.
func on_line(speaker: String, mark: String) -> void:
	_faint = speaker == SPEAKER and mark == "faint"
	_afraid = speaker == SPEAKER and mark == "afraid"
	if speaker != SPEAKER or mark == "voice" or _present:
		return
	_present = true
	if _opacity <= 0.0:
		_risen = 0.0
		_side = 0.0
		_offset = _wanted_spot() - _ulun_spot()


## The scenes ended: he fades away.
func on_scenes_finished(_scene_id: String = "") -> void:
	_present = false
	_faint = false
	_afraid = false


## Gone at once (the map is changing).
func vanish() -> void:
	on_scenes_finished()
	_opacity = 0.0
	visible = false


## True while he is part of the scene, from the frame his first line shows.
func is_showing() -> bool:
	return _present and config.show == "figure" and may_show.call()


## True on a line marked `@spirit faint`.
func is_faint() -> bool:
	return _faint


## True on a line marked `@spirit afraid`.
func is_afraid() -> bool:
	return _afraid


## How much of him and of the eye's light is left at this moment: 1, or less
## while he is afraid.
func flicker() -> float:
	if not _afraid:
		return 1.0
	var beat: float = _time * TAU / config.flicker_seconds
	var wave := 0.5 + 0.5 * sin(beat) * sin(beat * 0.37 + 1.0) + 0.25 * sin(beat * 2.7)
	return lerpf(config.flicker_low, 1.0, clampf(wave, 0.0, 1.0))


## How solid he is right now.
func shown_opacity() -> float:
	return _opacity * flicker()


func height() -> float:
	return config.height_share * ConfigStore.player.sprite_height_tiles


## The spot he floats over (or is drifting to), as (x, z).
func spot() -> Vector2:
	return _ulun_spot() + _offset


## The top of his head at his spot, leaving out the slow float.
func head_point() -> Vector3:
	var at := spot()
	return Vector3(at.x, ulun.global_position.y + config.lift_tiles + height(), at.y)


## The view shown for a view name, given the pictures there are.
func picture_for(view: String) -> String:
	for candidate in [view] + INSTEAD[view]:
		if _pictures.has(candidate):
			return candidate
	return "front"


func _process(delta: float) -> void:
	var goal := 0.0
	if is_showing():
		goal = config.faint_opacity if _faint else config.opacity
	var fading_in := goal > _opacity
	var seconds: float = config.fade_in_seconds if fading_in else config.fade_out_seconds
	_opacity = move_toward(_opacity, goal, config.opacity * delta / seconds) if seconds > 0.0 else goal
	visible = _opacity > 0.0
	if not visible:
		return
	_time += delta
	_risen = move_toward(_risen, 1.0, delta / config.fade_in_seconds) if config.fade_in_seconds > 0.0 else 1.0
	var wanted := _wanted_spot() - _ulun_spot()
	_offset = _offset.lerp(wanted, 1.0 - exp(-delta * 3.0 / config.move_seconds)) if config.move_seconds > 0.0 else wanted
	_draw()


func _draw() -> void:
	var view: String = picture_for(ulun.facing.view)
	var picture: Texture2D = _pictures[view]
	var risen := smoothstep(0.0, 1.0, _risen)
	var at := spot()
	var bob: float = sin(_time * TAU / config.float_seconds) * config.float_tiles
	var home := Vector3(at.x, _ulun_at().y + config.lift_tiles + config.float_tiles + bob, at.y)
	global_position = _sword_spot().lerp(home, risen)
	var tall := height() * lerpf(0.35, 1.0, risen)
	var across: float = ConfigStore.character_widths.scale_for(SLUG, view)
	scale = Vector3(tall * picture.get_width() / float(picture.get_height()) * across, tall, 1.0)
	_material.set_shader_parameter("picture", picture)
	_material.set_shader_parameter("flipped", ulun.facing.flipped)
	_material.set_shader_parameter("opacity", shown_opacity())
	_material.set_shader_parameter("mist_share", config.mist_share)
	_material.set_shader_parameter("mist_speed", config.mist_speed)


## Ulun where he is drawn this frame, between two physics steps.
func _ulun_at() -> Vector3:
	return ulun.get_global_transform_interpolated().origin


func _ulun_spot() -> Vector2:
	var at := _ulun_at()
	return Vector2(at.x, at.z)


## The sword's grip, moved along the line of sight until it is just behind
## Ulun, so he never rises in front of him.
func _sword_spot() -> Vector3:
	var grip: Vector3 = ulun.held_sword.global_position
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return grip
	var toward := camera.global_basis.z
	var flat := Vector3(toward.x, 0.0, toward.z)
	var ahead := (grip - _ulun_at()).dot(flat.normalized())
	return grip - toward * maxf(0.0, ahead + 0.05) / maxf(flat.length(), 0.01)


func _wanted_spot() -> Vector2:
	var view := _view()
	_side = Place.far_side(ulun.look.direction, view["yaw"], config, _side)
	return Place.pick(_ulun_spot(), _side, view, height(), config, is_open, people.call())


## The camera's angles and the screen's edges, for the spot picker.
func _view() -> Dictionary:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return {"yaw": 0.0, "pitch": PI / 4.0, "screen": Rect2()}
	var right := camera.global_basis.x
	var view := {"yaw": atan2(-right.z, right.x), "pitch": asin(clampf(camera.global_basis.z.y, -1.0, 1.0))}
	var feet := camera.unproject_position(_ulun_at())
	var tile := camera.unproject_position(_ulun_at() + right).distance_to(feet)
	var area := get_viewport().get_visible_rect()
	if tile > 0.0:
		view["screen"] = Rect2(Place.on_screen(_ulun_spot(), view) + (area.position - feet) / tile, area.size / tile)
	return view


func _on_config_changed() -> void:
	if not uses_pictures:
		_pictures = {"front": _stand_in()} # its color may be new


func _load_pictures() -> void:
	for view in VIEWS:
		var path := character_dir.path_join("%s_%s.png" % [SLUG, view])
		if ResourceLoader.exists(path):
			_pictures[view] = load(path)
	uses_pictures = _pictures.has("front")
	if not uses_pictures:
		_pictures = {"front": _stand_in()}


## A round head over a robe that narrows toward the bottom.
func _stand_in() -> Texture2D:
	var size := 128
	var image := Image.create_empty(size, size, true, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var at := Vector2(x + 0.5, y + 0.5) / size
			var head := at.distance_to(Vector2(0.5, 0.2)) - 0.17
			var half := 0.2 * sqrt(clampf((at.y - 0.3) / 0.2, 0.0, 1.0)) * (1.0 - 0.6 * clampf((at.y - 0.5) / 0.5, 0.0, 1.0))
			var robe := absf(at.x - 0.5) - half if at.y > 0.3 else 1.0
			var inside := minf(head, robe)
			var color: Color = config.stand_in_color.darkened(0.35 if inside > -0.02 else 0.0)
			image.set_pixel(x, y, Color(color, clampf(0.5 - inside * size, 0.0, 1.0)))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
