extends Node3D
## Works out what the target can see each physics frame and publishes it.
## It reads only a position and a look direction from the node it is given
## (anything with look_direction()), so it knows nothing about Ulun.
##
## Also owns the cone's color, which fades between pale and gold.

const Visibility := preload("res://systems/vision/visibility.gd")
const RayFan := preload("res://systems/vision/ray_fan.gd")
const PhysicsCaster := preload("res://systems/vision/physics_caster.gd")
const LightCard := preload("res://systems/vision/light_card.gd")
const PeopleReveal := preload("res://systems/vision/people_reveal.gd")

## Emitted after every scan with the new Visibility.
signal visibility_updated(visibility: RefCounted)

var target: Node3D
var vision: Resource
## The dimming shader's material. When set, every scan pushes its values.
var post_material: ShaderMaterial
var visibility: RefCounted = Visibility.new()
## The cone's tint right now, between the pale and gold colors.
var cone_color := Color.WHITE

var _gold := false
## A map's time-of-day preset can replace the dimming and the cone's reach.
## Below zero means "use vision.tres".
var _dimming_override := -1.0
var _range_override := -1.0
var _paleness := 0.0
var _far_sight := false
## Switched by the dev key, to compare with the cone's reach.
var _far_sight_allowed := true
## A blur strength tried with the dev key; below zero uses the config's.
var _blur_preview := -1
## Narrows the cone below its width, down to nothing at 0.
var width_share := 1.0
## How many scales widen the cone (each by the config's step).
var scales := 0
## The same, but growing slowly after a new scale.
var _shown_scales := 0.0
## 1 = the whole cone, 0 = closed like an eye: only the circle around the target.
var openness := 1.0
## 1 = the world outside the cone is black (the game's opening), 0 = as usual.
var blackout := 0.0
## 0 = pale, 1 = gold.
var _mix := 0.0
var _caster: Object
var _caster_height := 0.0
var _caster_layer := 0
var _fan_mesh: MeshInstance3D
var _padded := PackedFloat32Array()
var _card_feet := PackedVector4Array()
var _card_walls := PackedVector4Array()


func _ready() -> void:
	if vision == null:
		vision = ConfigStore.vision
	cone_color = vision.pale_color


## Switches the cone toward gold (true) or pale (false) over the configured
## transition time.
func set_gold(on: bool) -> void:
	_gold = on


## True once the cone has finished turning gold.
func is_gold() -> bool:
	return _gold and _mix >= 0.999


## Replaces the dimming and the cone's reach, and pales the unseen world,
## until clear_overrides().
func set_overrides(dimming: float, cone_range: float, paleness := 0.0, far_sight := false) -> void:
	_dimming_override = dimming
	_range_override = cone_range
	_paleness = paleness
	_far_sight = far_sight


func clear_overrides() -> void:
	_dimming_override = -1.0
	_range_override = -1.0
	_paleness = 0.0
	_far_sight = false


## Switches far sight off and on, and returns whether it is allowed now.
func toggle_far_sight() -> bool:
	_far_sight_allowed = not _far_sight_allowed
	return _far_sight_allowed


## How wide the cone is when fully open, in degrees.
func cone_angle() -> float:
	return vision.cone_angle_degrees + scales * vision.cone_degrees_per_scale


## Drops the slow growth: the cone is as wide as it should be at once.
func settle_width() -> void:
	_shown_scales = scales


## How wide the cone is at this moment, in degrees.
func shown_angle() -> float:
	return vision.cone_angle_degrees + _shown_scales * vision.cone_degrees_per_scale


## The dimming outside the cone right now.
func current_dimming() -> float:
	return vision.dimming if _dimming_override < 0.0 else _dimming_override


const BLUR_NAMES: Array[String] = ["soft", "medium", "strong"]


## The blur strength in use: 0 soft, 1 medium, 2 strong.
func blur_strength() -> int:
	return vision.blur_strength if _blur_preview < 0 else _blur_preview


## Tries the next blur strength and returns its name.
func cycle_blur() -> String:
	_blur_preview = (blur_strength() + 1) % BLUR_NAMES.size()
	_push_uniforms()
	return BLUR_NAMES[_blur_preview]


## The screen mip level the unseen world is blurred to.
func blur_level() -> float:
	return [vision.blur_soft_level, vision.blur_medium_level, vision.blur_strong_level][blur_strength()]


## Moves the cone color toward its goal. Called every physics frame.
func advance_color(delta: float) -> void:
	var goal := 1.0 if _gold else 0.0
	var step: float = 1.0 if vision.color_transition_seconds <= 0.0 else delta / vision.color_transition_seconds
	_mix = move_toward(_mix, goal, step)
	cone_color = vision.pale_color.lerp(vision.gold_color, _mix)


## Scans from the target's position along its look direction. `caster` may be
## given to scan a different world (tests); otherwise the physics world is used.
func refresh(caster: Object = null) -> void:
	if target == null:
		return
	if caster == null:
		caster = _physics_caster()
	var look: Vector3 = target.look_direction()
	var origin := Vector2(target.global_position.x, target.global_position.z)
	RayFan.scan(caster, visibility, origin, Vector2(look.x, look.z).angle(), vision, _range_override, maxf(shown_angle() * width_share, 1.0), openness, vision.horizon_tiles if _far_sight and _far_sight_allowed else -1.0)
	_push_uniforms()
	visibility_updated.emit(visibility)


## The dimming the world outside the cone is drawn with, the opening's black included.
func outside_dimming() -> float:
	return lerpf(current_dimming(), 1.0, blackout)


## The cone as every shader that draws its edge takes it, so the world and the
## people stay in step.
static func cone_values(seen: RefCounted, config: Resource) -> Dictionary:
	return {
		"player_position": seen.origin,
		"facing": seen.facing,
		"half_angle": seen.half_angle,
		# How far anything standing there is made out, and how far the ground is
		# clear: in daylight's far sight only the ground, trees and walls go on.
		"cone_range": minf(seen.range_tiles, config.recognize_tiles) if seen.far_sight() else seen.range_tiles,
		"ground_range": seen.drawn_range if seen.far_sight() else seen.range_tiles,
		"near_radius": seen.near_radius,
		"edge_softness": config.edge_softness_tiles,
		"angle_softness": deg_to_rad(config.angle_softness_degrees),
		"card_angle_softness": deg_to_rad(config.card_angle_softness_degrees),
		"card_edge_softness": config.card_edge_softness_tiles,
		"card_edge_curve": config.card_edge_curve,
	}


## A node's card. A person's own shaders draw the cone's edge, so the dimming
## leaves it clear.
static func card_of(node: Node) -> Dictionary:
	var card: Dictionary = node.card()
	if not card.is_empty() and node.has_meta(PeopleReveal.LIT_META):
		card["lit"] = true
	return card


func _push_uniforms() -> void:
	if post_material == null:
		return
	var m := post_material
	var cone := cone_values(visibility, vision)
	for key in cone:
		m.set_shader_parameter(key, cone[key])
	m.set_shader_parameter("wall_bleed", visibility.wall_bleed)
	m.set_shader_parameter("dimming", outside_dimming())
	m.set_shader_parameter("desaturation", vision.desaturation)
	m.set_shader_parameter("paleness", _paleness * (1.0 - blackout))
	m.set_shader_parameter("pale_tone", vision.pale_outside_color)
	m.set_shader_parameter("blur_level", blur_level())
	m.set_shader_parameter("blur_near_share", vision.blur_near_share)
	m.set_shader_parameter("blur_near_tiles", vision.blur_near_tiles)
	m.set_shader_parameter("blur_edge_tiles", vision.blur_edge_tiles)
	m.set_shader_parameter("blur_edge_angle", deg_to_rad(vision.blur_edge_degrees))
	m.set_shader_parameter("cone_color", Vector3(cone_color.r, cone_color.g, cone_color.b))
	m.set_shader_parameter("tint_strength", vision.tint_strength)
	m.set_shader_parameter("ray_count", visibility.ray_count())
	m.set_shader_parameter("ray_step", visibility.ray_step)
	m.set_shader_parameter("ray_first", visibility.ray_angle(0) - visibility.facing)
	m.set_shader_parameter("solid_height", vision.solid_height)
	m.set_shader_parameter("face_nudge", vision.face_nudge)
	m.set_shader_parameter("snap_solids", vision.snap_solids)
	_padded.resize(vision.MAX_RAYS)
	for i in visibility.ray_count():
		_padded[i] = visibility.distances[i]
	m.set_shader_parameter("distances", _padded)


## The `limit` cards nearest to `origin`.
static func nearest_cards(cards: Array, origin: Vector2, limit: int) -> Array:
	var sorted := cards.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return origin.distance_squared_to(Vector2(a["feet"].x, a["feet"].z)) < origin.distance_squared_to(Vector2(b["feet"].x, b["feet"].z)))
	return sorted.slice(0, maxi(limit, 0))


## The camera-facing picture to leave sharp and lit, or {} when there is none.
func lit_billboard() -> Dictionary:
	for node in get_tree().get_nodes_in_group(LightCard.BILLBOARD_GROUP):
		var card: Dictionary = node.billboard_card()
		if not card.is_empty():
			return card
	return {}


## Tells the shader where the drawn characters stand, so each is lit in part.
func _push_cards() -> void:
	if post_material == null or not is_inside_tree():
		return
	var billboard := lit_billboard()
	post_material.set_shader_parameter("billboard_center", billboard.get("center", Vector3.ZERO))
	post_material.set_shader_parameter("billboard_half", billboard.get("half", Vector2.ZERO))
	post_material.set_shader_parameter("billboard_picture", billboard.get("picture"))
	var cards: Array = []
	for node in get_tree().get_nodes_in_group(LightCard.GROUP):
		if not node.is_visible_in_tree():
			continue
		var card := card_of(node)
		if card.is_empty() or not card.get("drawn", true):
			continue
		if card.has("sprite"):
			card["feet"] = (card["sprite"] as Node3D).get_global_transform_interpolated().origin
		cards.append(card)
	var kept := nearest_cards(cards, visibility.origin, mini(vision.card_limit, vision.MAX_CARDS))
	_card_feet.resize(vision.MAX_CARDS)
	_card_walls.resize(vision.MAX_CARDS)
	var right := LightCard.screen_right(get_viewport())
	for i in kept.size():
		var feet: Vector3 = kept[i]["feet"]
		var half: float = kept[i]["half_width"]
		_card_feet[i] = Vector4(feet.x, feet.y, feet.z, half)
		# A height below zero marks a card that is always lit.
		if kept[i].get("lit", false):
			_card_walls[i] = Vector4(1.0, 1.0, 1.0, -kept[i]["height"])
		else:
			var walls: Vector3 = visibility.card_walls(Vector2(feet.x, feet.z), half, right)
			_card_walls[i] = Vector4(walls.x, walls.y, walls.z, kept[i]["height"])
	var m := post_material
	m.set_shader_parameter("card_count", kept.size())
	m.set_shader_parameter("card_feet", _card_feet)
	m.set_shader_parameter("card_walls", _card_walls)


## Cards follow the drawn frame, not the physics tick: a fast character is
## drawn between ticks, and its light must be where its picture is.
func _process(_delta: float) -> void:
	_push_cards()


func _physics_process(delta: float) -> void:
	advance_color(delta)
	_shown_scales = move_toward(_shown_scales, scales, delta / vision.cone_widen_seconds)
	refresh()
	_update_fan_drawing()


func _physics_caster() -> Object:
	var space := get_world_3d().direct_space_state
	var layer: int = ConfigStore.level.blocks_sight_layer
	# Rebuilt when the space or the reloaded config changes what the rays use.
	if _caster == null or _caster.space != space or _caster_height != vision.sight_height or _caster_layer != layer:
		_caster = PhysicsCaster.new(space, vision.sight_height, layer)
		_caster_height = vision.sight_height
		_caster_layer = layer
	return _caster


func _update_fan_drawing() -> void:
	if not ConfigStore.debug.show_vision_fan:
		if _fan_mesh:
			_fan_mesh.visible = false
		return
	if _fan_mesh == null:
		_fan_mesh = MeshInstance3D.new()
		_fan_mesh.mesh = ImmediateMesh.new()
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color(1, 0.2, 0.2)
		_fan_mesh.material_override = material
		_fan_mesh.top_level = true
		add_child(_fan_mesh)
	_fan_mesh.visible = true
	var mesh: ImmediateMesh = _fan_mesh.mesh
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	for i in visibility.ray_count():
		var a: float = visibility.ray_angle(i)
		var from := Vector3(visibility.origin.x, vision.sight_height, visibility.origin.y)
		mesh.surface_add_vertex(from)
		mesh.surface_add_vertex(from + Vector3(cos(a), 0, sin(a)) * visibility.distances[i])
	mesh.surface_end()
