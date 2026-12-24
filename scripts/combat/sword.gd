extends RefCounted
## The sword's reach and rhythm: which ground spots a swing covers, and how
## soon Ulun can swing again. A press that comes just before the sword is
## ready is remembered and swings the moment it is, so quick double taps
## don't get lost. Pure logic.

var config: Resource
var _cooldown := 0.0
var _queued := false


func _init(combat_config: Resource) -> void:
	config = combat_config


## Advances time. Returns true when a remembered press swings now.
func tick(delta: float) -> bool:
	_cooldown = maxf(_cooldown - delta, 0.0)
	if _queued and _cooldown <= 0.0:
		_queued = false
		_cooldown = config.swing_cooldown_seconds
		return true
	return false


## The attack button was pressed. Returns true when the sword swings now;
## a press close enough to the end of the cooldown swings later, from tick().
func press() -> bool:
	if _cooldown <= 0.0:
		_cooldown = config.swing_cooldown_seconds
		return true
	if _cooldown <= config.swing_buffer_seconds:
		_queued = true
	return false


## True when `spot` is within `reach` of `origin` and inside an arc of
## `arc_degrees` centered on the `look` direction. All points are (x, z).
static func in_arc(origin: Vector2, look: Vector2, spot: Vector2, reach: float, arc_degrees: float) -> bool:
	var offset := spot - origin
	if offset.length() > reach:
		return false
	if offset.length() < 0.001:
		return true
	return absf(look.angle_to(offset)) <= deg_to_rad(arc_degrees) / 2.0
