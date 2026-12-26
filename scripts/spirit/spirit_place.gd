extends RefCounted
## Picks the spot where Kalunuyki's spirit floats next to Ulun. Pure math, no
## nodes. Spots are (x, z) on the ground.
##
## In order: over the shoulder on the side Ulun isn't looking to, over the other
## shoulder, then the open tile next to Ulun on the side away from the camera
## (which doesn't depend on where he looks, so a narrow passage always has
## one). A spot is passed over when he would float in a wall, off the screen or
## in front of someone. No spot is ever nearer the camera than Ulun.

const NEIGHBORS := [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]


## `side` is the preferred shoulder (see far_side). `view` is {yaw, pitch (radians, both positive), screen: Rect2 in screen
## tiles (see on_screen), or an empty Rect2 to skip that check}. `is_open` is
## called with a Vector2i cell. `people` are the ones he must not cover:
## [{spot: Vector2, height: float}]. `height` is his own.
static func pick(ulun: Vector2, side: float, view: Dictionary, height: float, cfg: Resource, is_open: Callable, people: Array) -> Vector2:
	var spots := candidates(ulun, side, view["yaw"], cfg, is_open)
	for spot in spots:
		if _has_floor(spot, view["yaw"], cfg, is_open) and _is_on_screen(spot, view, height, cfg) and not _covers(spot, view, height, cfg, people):
			return spot
	for spot in spots:
		if not _covers(spot, view, height, cfg, people):
			return spot
	return spots[0]


static func candidates(ulun: Vector2, side: float, yaw: float, cfg: Resource, is_open: Callable) -> Array[Vector2]:
	var right := _right(yaw)
	var away := -_toward_camera(yaw)
	var out: Array[Vector2] = []
	for sign_of in [side, -side]:
		out.append(ulun + right * sign_of * cfg.shoulder_tiles + away * cfg.behind_tiles)
	var cell := Vector2i(ulun.floor())
	var best := Vector2.INF
	var farthest := 0.05
	for step in NEIGHBORS:
		var center := Vector2(cell + step) + Vector2(0.5, 0.5)
		var distance := (center - ulun).dot(away)
		# A corner between two walls isn't reachable, so it isn't next to him.
		var joined: bool = step.x == 0 or step.y == 0 or is_open.call(cell + Vector2i(step.x, 0)) or is_open.call(cell + Vector2i(0, step.y))
		if joined and is_open.call(cell + step) and distance > farthest:
			farthest = distance
			best = center
	if best != Vector2.INF:
		out.append(best)
	return out


## A ground spot as it appears on screen, in tiles: x right, y down.
static func on_screen(spot: Vector2, view: Dictionary) -> Vector2:
	return Vector2(spot.dot(_right(view["yaw"])), spot.dot(_toward_camera(view["yaw"])) * sin(view["pitch"]))


## How far a spot is toward the camera; more is nearer.
static func nearness(spot: Vector2, yaw: float) -> float:
	return spot.dot(_toward_camera(yaw))


static func _right(yaw: float) -> Vector2:
	return Vector2(cos(yaw), -sin(yaw))


static func _toward_camera(yaw: float) -> Vector2:
	return Vector2(sin(yaw), cos(yaw))


## 1 for the right of the screen, -1 for the left: the side Ulun isn't looking
## to. Looking nearly straight at or away from the camera it stays `last` (so he
## doesn't flick between shoulders), or with no last side (0) it is the side
## Ulun's sword isn't on.
static func far_side(look: Vector2, yaw: float, cfg: Resource, last := 0.0) -> float:
	var across := look.dot(_right(yaw))
	if absf(across) > cfg.straight_look * maxf(look.length(), 0.001):
		return -signf(across)
	if last != 0.0:
		return last
	return 1.0 if look.dot(_toward_camera(yaw)) >= 0.0 else -1.0


## His picture is as wide as a small person, so its edges need floor too.
static func _has_floor(spot: Vector2, yaw: float, cfg: Resource, is_open: Callable) -> bool:
	for across in [-1.0, 0.0, 1.0]:
		if not is_open.call(Vector2i((spot + _right(yaw) * across * cfg.half_width_tiles).floor())):
			return false
	return true


static func _picture(spot: Vector2, view: Dictionary, height: float, cfg: Resource) -> Rect2:
	var foot := on_screen(spot, view)
	var tall: float = height * cos(view["pitch"])
	return Rect2(foot.x - cfg.half_width_tiles, foot.y - tall, cfg.half_width_tiles * 2.0, tall)


static func _is_on_screen(spot: Vector2, view: Dictionary, height: float, cfg: Resource) -> bool:
	var screen: Rect2 = view.get("screen", Rect2())
	return not screen.has_area() or screen.encloses(_picture(spot, view, height, cfg))


static func _covers(spot: Vector2, view: Dictionary, height: float, cfg: Resource, people: Array) -> bool:
	var his := _picture(spot, view, height, cfg)
	return people.any(func(person: Dictionary) -> bool:
		return his.intersects(_picture(person["spot"], view, person["height"], cfg)))
