extends RefCounted
## Picks which picture of Ulun to show from the way he looks.
##
## The look direction is turned into screen space and sorted into four
## sectors: right (side view), down (front view), left (side view, flipped)
## and up (back view). The view changes only after the direction passes a
## sector boundary by the hysteresis, so the picture doesn't flicker on a
## diagonal.

const FRONT := "front"
const BACK := "back"
const SIDE := "side"

var config: Resource
## "front", "back" or "side".
var view := FRONT
## True when the side view must be mirrored (looking left on screen).
var flipped := false

## Screen angle (0 = right, 90 = down) of the centre of the current sector.
var _center := 90.0
var _started := false


func _init(player_config: Resource) -> void:
	config = player_config


## `direction` is the look direction on the ground (x, z).
func update(direction: Vector2, camera_yaw: float) -> void:
	var right := Vector2(cos(camera_yaw), -sin(camera_yaw))
	var back := Vector2(sin(camera_yaw), cos(camera_yaw))
	var angle := rad_to_deg(atan2(direction.dot(back), direction.dot(right)))
	if not _started:
		_started = true
		_center = _nearest_center(angle)
	elif absf(angle_difference_deg(angle, _center)) > 45.0 + config.facing_hysteresis_degrees:
		_center = _nearest_center(angle)
	match int(_center):
		0:
			view = SIDE
			flipped = false
		180:
			view = SIDE
			flipped = true
		90:
			view = FRONT
			flipped = false
		_:
			view = BACK
			flipped = false


static func angle_difference_deg(a: float, b: float) -> float:
	return fposmod(a - b + 180.0, 360.0) - 180.0


static func _nearest_center(angle: float) -> float:
	var best := 0.0
	var best_distance := 1000.0
	for center in [0.0, 90.0, 180.0, -90.0]:
		var d := absf(angle_difference_deg(angle, center))
		if d < best_distance:
			best_distance = d
			best = center
	return best
