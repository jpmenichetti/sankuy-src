extends RefCounted
## Picks which picture of Ulun to show from the way he looks.
##
## The look direction is turned into screen space and sorted into eight
## sectors: right (side), right-down (front_side), down (front), left-down
## (front_side, flipped), left (side, flipped), left-up (back_side, flipped),
## up (back) and right-up (back_side). The view changes only after the
## direction passes a sector boundary by the hysteresis, so the picture
## doesn't flicker near a boundary.

const FRONT := "front"
const BACK := "back"
const SIDE := "side"
const FRONT_SIDE := "front_side"
const BACK_SIDE := "back_side"

## Sector centres as screen angles in degrees (0 = right, 90 = down), with
## the view each one shows and whether it is mirrored.
const SECTORS := [
	{"center": 0.0, "view": SIDE, "flipped": false},
	{"center": 45.0, "view": FRONT_SIDE, "flipped": false},
	{"center": 90.0, "view": FRONT, "flipped": false},
	{"center": 135.0, "view": FRONT_SIDE, "flipped": true},
	{"center": 180.0, "view": SIDE, "flipped": true},
	{"center": -135.0, "view": BACK_SIDE, "flipped": true},
	{"center": -90.0, "view": BACK, "flipped": false},
	{"center": -45.0, "view": BACK_SIDE, "flipped": false},
]
const HALF_SECTOR := 22.5

var config: Resource
## One of the view names above.
var view := FRONT
## True when the picture must be mirrored (looking left on screen).
var flipped := false

var _sector := 2
var _started := false


func _init(player_config: Resource) -> void:
	config = player_config


## The screen angle (0 = right, 90 = down) of a direction on the ground (x, z).
static func screen_angle(direction: Vector2, camera_yaw: float) -> float:
	var right := Vector2(cos(camera_yaw), -sin(camera_yaw))
	var back := Vector2(sin(camera_yaw), cos(camera_yaw))
	return rad_to_deg(atan2(direction.dot(back), direction.dot(right)))


## Which picture shows someone who faces `direction`, with no hysteresis (for
## things that turn once, like a villager turning toward Ulun). Returns
## {"view": String, "flipped": bool}.
static func view_toward(direction: Vector2, camera_yaw: float) -> Dictionary:
	var sector: Dictionary = SECTORS[_nearest_sector(screen_angle(direction, camera_yaw))]
	return {"view": sector["view"], "flipped": sector["flipped"]}


## `direction` is the look direction on the ground (x, z).
func update(direction: Vector2, camera_yaw: float) -> void:
	var angle := screen_angle(direction, camera_yaw)
	var current_center: float = SECTORS[_sector]["center"]
	if not _started or absf(angle_difference_deg(angle, current_center)) > HALF_SECTOR + config.facing_hysteresis_degrees:
		_started = true
		_sector = _nearest_sector(angle)
	view = SECTORS[_sector]["view"]
	flipped = SECTORS[_sector]["flipped"]


static func angle_difference_deg(a: float, b: float) -> float:
	return fposmod(a - b + 180.0, 360.0) - 180.0


static func _nearest_sector(angle: float) -> int:
	var best := 0
	var best_distance := 1000.0
	for i in SECTORS.size():
		var d := absf(angle_difference_deg(angle, SECTORS[i]["center"]))
		if d < best_distance:
			best_distance = d
			best = i
	return best
