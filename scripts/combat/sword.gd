extends RefCounted
## The sword's reach and rhythm: which ground spots a swing covers, and how
## soon Ulun can swing again. Pure logic.

var config: Resource
var _cooldown := 0.0


func _init(combat_config: Resource) -> void:
	config = combat_config


func tick(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


## Starts a swing if the last one has finished. Returns true when it did.
func try_swing() -> bool:
	if _cooldown > 0.0:
		return false
	_cooldown = config.swing_cooldown_seconds
	return true


## True when `spot` is within `reach` of `origin` and inside an arc of
## `arc_degrees` centered on the `look` direction. All points are (x, z).
static func in_arc(origin: Vector2, look: Vector2, spot: Vector2, reach: float, arc_degrees: float) -> bool:
	var offset := spot - origin
	if offset.length() > reach:
		return false
	if offset.length() < 0.001:
		return true
	return absf(look.angle_to(offset)) <= deg_to_rad(arc_degrees) / 2.0
