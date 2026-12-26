extends RefCounted
## What one actor can see right now: the cone's numbers plus, for each ray of
## the fan, how far it travelled before an obstacle stopped it. Pure data and
## math. `is_point_visible` answers from the raw hit distances, so it is true
## line of sight (the dimming shader adds a display margin on top of it).

## Where the actor stands, as (x, z).
var origin := Vector2.ZERO
## Direction of the cone's centre, in radians on the (x, z) plane.
var facing := 0.0
## Half of the cone's width, in radians.
var half_angle := PI / 4.0
var range_tiles := 8.0
var near_radius := 1.0
## Extra distance the shader lights past a hit (display only).
var wall_bleed := 0.0
## One distance per ray, from the cone's first edge to its last. A ray that
## hit nothing holds the full range.
var distances := PackedFloat32Array()


func ray_count() -> int:
	return distances.size()


## The angle of ray i, in radians.
func ray_angle(i: int) -> float:
	var n := distances.size()
	if n <= 1:
		return facing
	return facing - half_angle + (2.0 * half_angle) * float(i) / float(n - 1)


## True when the ground point (x, z) is inside the clear area.
func is_point_visible(point: Vector2) -> bool:
	var offset := point - origin
	var d := offset.length()
	if d <= near_radius:
		return true
	if d > range_tiles or distances.is_empty():
		return false
	var a := wrapf(offset.angle() - facing, -PI, PI)
	if absf(a) > half_angle:
		return false
	return d <= _distance_at(a)


## The ray distance at an angle off the centre line (-half..half), blended
## between the two nearest rays.
func _distance_at(a: float) -> float:
	var n := distances.size()
	if n == 1:
		return distances[0]
	var t := (a + half_angle) / (2.0 * half_angle) * float(n - 1)
	var i := clampi(int(floor(t)), 0, n - 2)
	return lerpf(distances[i], distances[i + 1], clampf(t - float(i), 0.0, 1.0))


## The ground point the dimming shader uses to decide how lit a surface point
## is. Floor points use themselves. A point on a solid (higher than
## `solid_height`) uses the middle of its tile, so a whole face is lit or
## dimmed together; a side face is first pushed `nudge` tiles into the solid
## (against `normal`, which faces the camera) so a point on the tile's edge
## lands in the right tile. The shader does the same math.
static func lit_point(world: Vector3, normal: Vector3, solid_height: float, nudge: float, snap := true) -> Vector2:
	var ground := Vector2(world.x, world.z)
	if world.y <= solid_height:
		return ground
	var inside := ground
	if absf(normal.y) < 0.5:
		inside -= (Vector2(normal.x, normal.z) + Vector2(0.0001, 0.0001)).normalized() * nudge
	if not snap:
		return inside
	return Vector2(floorf(inside.x) + 0.5, floorf(inside.y) + 0.5)
