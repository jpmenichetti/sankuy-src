extends Node
## Decides, every frame, how each enemy is drawn from what Ulun can see.
## An enemy is drawn when any of its body points is in true line of sight.
## Otherwise it is hidden, or shown as a faint shape in the fog while it moves.
##
## It knows enemies only through a small interface, so any enemy type works:
## nodes in the "enemies" group with sight_points(from), speed() and
## set_reveal(state).

## Drawn normally.
const SHOWN := 0
## Drawn as a faint, detail-less shape in the fog.
const FOG := 1
## Not drawn at all.
const HIDDEN := 2

## The vision system whose scans to follow. Set before adding to the tree.
var vision_system: Node
var config: Resource

var _time := 0.0
var _last_seen := {}


func _ready() -> void:
	if config == null:
		config = ConfigStore.vision
	if vision_system:
		vision_system.visibility_updated.connect(func(visibility: RefCounted) -> void: apply(visibility, _time))


func _physics_process(delta: float) -> void:
	_time += delta


## Tells every enemy how to be drawn, given what is visible at time `now`
## (in seconds).
func apply(visibility: RefCounted, now: float) -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.set_reveal(_state_for(enemy, visibility, now))


## The middle of a round body and its two edges, sideways to the line from
## `from`. Checking all three means a body half behind a tree still shows.
static func body_points(center: Vector2, radius: float, from: Vector2) -> Array[Vector2]:
	var side := (center - from).orthogonal().normalized() * radius
	return [center, center + side, center - side]


func _state_for(enemy: Node, visibility: RefCounted, now: float) -> int:
	var id := enemy.get_instance_id()
	for point in enemy.sight_points(visibility.origin):
		if visibility.is_point_visible(point):
			_last_seen[id] = now
			return SHOWN
	if _last_seen.has(id) and now - _last_seen[id] < config.reveal_linger_seconds:
		return SHOWN
	if not config.fog_shapes_only_when_moving or enemy.speed() > config.fog_shape_min_speed:
		return FOG
	return HIDDEN
