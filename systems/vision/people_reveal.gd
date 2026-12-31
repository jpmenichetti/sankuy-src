extends Node
## Decides, every frame, how much of each person Ulun has: sharp inside the
## cone, a soft picture outside it, and nothing far away or behind a wall.
## Enemies have their own pass (enemy_reveal.gd); a healed deer is a person.
##
## It knows people only through a small interface: nodes in GROUP with
## ground_position(), person_sprite() (null for a stand-in) and
## set_presence(share). `talking` and `id` are read when they have them.

const GROUP := "people"
## A card that carries this meta is left clear by the dimming, because the
## person's own shaders draw the cone's edge across it.
const LIT_META := "people_lit"

const LightCard := preload("res://systems/vision/light_card.gd")
const PersonPicture := preload("res://systems/vision/person_picture.gd")

## The vision system whose scans to follow.
var vision_system: Node
var config: Resource
## Returns who is speaking now, or null.
var speaker_of := Callable()
## The ID of the villager Ulun is told to follow, who never vanishes.
var followed_id := ""

var _pictures := {}
var _presence := {}


func _ready() -> void:
	if config == null:
		config = ConfigStore.vision


func _process(delta: float) -> void:
	apply(delta)


## How present that person is: 0 not drawn, 1 fully (sharp or soft).
func presence_of(person: Node) -> float:
	return _presence.get(person.get_instance_id(), 0.0)


func apply(delta: float) -> void:
	if vision_system == null:
		return
	var visibility: RefCounted = vision_system.visibility
	var speaker: Node = speaker_of.call() if speaker_of.is_valid() else null
	var right := LightCard.screen_right(get_viewport())
	var seen := {}
	for person in get_tree().get_nodes_in_group(GROUP):
		if person.is_queued_for_deletion():
			continue
		var key: int = person.get_instance_id()
		seen[key] = true
		person.set_meta(LIT_META, true)
		var sprite: SpriteBase3D = person.person_sprite()
		var ground: Vector2 = person.ground_position()
		var half: float = config.people_half_width_tiles
		var target := _in_reach(visibility, ground, half, right)
		# Talking forces a person sharp, but only one who is there to be seen:
		# a shout from far off shows nobody.
		var forced: bool = target > 0.0 and (person == speaker or person.get("talking") == true)
		if forced or (followed_id != "" and person.get("id") == followed_id):
			target = 1.0
		var presence := target
		if _presence.has(key) and config.reveal_fade_seconds > 0.0:
			presence = move_toward(_presence[key], target, delta / config.reveal_fade_seconds)
		_presence[key] = presence
		person.set_presence(presence)
		if sprite == null:
			continue
		var picture: RefCounted = _pictures.get(key)
		if picture == null or picture.sprite != sprite:
			picture = PersonPicture.new(sprite)
			_pictures[key] = picture
		picture.update(_values(visibility, ground, half, right, presence, forced), config.people_soft_pixels)
	for key in _presence.keys():
		if not seen.has(key):
			_presence.erase(key)
			_pictures.erase(key)


func _in_reach(visibility: RefCounted, ground: Vector2, half: float, right: Vector2) -> float:
	var away: float = visibility.origin.distance_to(ground)
	var share := 1.0 - smoothstep(config.people_full_tiles, maxf(config.people_gone_tiles, config.people_full_tiles + 0.001), away)
	if share <= 0.0:
		return 0.0
	for side in [0.0, -1.0, 1.0]:
		if visibility.reaches(ground + right * half * side):
			return share
	return 0.0


func _values(visibility: RefCounted, ground: Vector2, half: float, right: Vector2, presence: float, forced: bool) -> Dictionary:
	var vision: Resource = vision_system.vision
	return {
		"player_position": visibility.origin,
		"facing": visibility.facing,
		"half_angle": visibility.half_angle,
		"cone_range": visibility.range_tiles,
		"near_radius": visibility.near_radius,
		"edge_softness": vision.edge_softness_tiles,
		"angle_softness": deg_to_rad(vision.angle_softness_degrees),
		"card_angle_softness": deg_to_rad(vision.card_angle_softness_degrees),
		"card_edge_softness": vision.card_edge_softness_tiles,
		"card_edge_curve": vision.card_edge_curve,
		"feet": ground,
		"half_width": half,
		"walls": visibility.card_walls(ground, half, right),
		"presence": presence,
		"forced": forced,
		"opacity": config.people_soft_opacity,
		"paleness": config.people_paleness,
		"pale_tone": config.pale_outside_color,
		"dimming": vision_system.current_dimming(),
	}
