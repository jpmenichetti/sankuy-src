extends RefCounted
## A scene asks the player to find something with the gold cone. Plain rules:
## it is over once the cone has rested on the target. After a time limit Ulun
## should turn to it by himself, and shortly after that it is over even if
## something hides it, so a scene can never hang.

var config: Resource
## True once Ulun should turn toward the target by himself.
var turn_to_it := false
var is_over := false

## How much of the rest is over, from 0 to 1.
var share := 0.0

var _time := 0.0
var _rested := 0.0


func _init(look_config: Resource) -> void:
	config = look_config


## `seen` is whether the cone is on the target now; `skipped`, whether the
## player is skipping the scene. Returns true once it is over.
func tick(delta: float, seen: bool, skipped: bool) -> bool:
	_time += delta
	_rested = _rested + delta if seen else 0.0
	share = clampf(_rested / maxf(config.look_rest_seconds, 0.001), 0.0, 1.0)
	turn_to_it = _time >= config.look_limit_seconds
	is_over = is_over or skipped or _rested >= config.look_rest_seconds and seen \
		or _time >= config.look_limit_seconds + config.look_rest_seconds + 2.0
	return is_over
