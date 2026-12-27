extends RefCounted
## Says once that the player has been stuck: after `limit` seconds near the
## puzzle, counted from when `start` was called. Time spent elsewhere doesn't
## count.

var limit := 45.0
var started := false
var _time := 0.0
var _told := false


func _init(seconds: float) -> void:
	limit = seconds


func start() -> void:
	started = true


## True on the one frame the hint is due.
func tick(near: bool, delta: float) -> bool:
	if not started or _told or not near:
		return false
	_time += delta
	_told = _time >= limit
	return _told
