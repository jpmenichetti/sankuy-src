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
## How far the fan was scanned. Beyond range_tiles only when the ground is
## clear to the horizon; what the story and enemies see still ends at range_tiles.
var drawn_range := 8.0
## Above zero, the rays sit on fixed world angles this far apart, so the far
## shadows stay still while the cone turns. Zero: spread from edge to edge.
var ray_step := 0.0
var near_radius := 1.0
## Extra distance the shader lights past a hit (display only).
var wall_bleed := 0.0
## One distance per ray, from the cone's first edge to its last. A ray that
## hit nothing holds the full range.
var distances := PackedFloat32Array()
## What the fan was scanned with, for single sight lines to characters.
var caster: Object
## Slack for sight lines, in tiles.
const CARD_EPSILON := 0.01


func ray_count() -> int:
	return distances.size()


## The angle of ray i, in radians.
func ray_angle(i: int) -> float:
	var n := distances.size()
	if n <= 1:
		return facing
	if ray_step > 0.0:
		# From the fixed angle at or before the cone's first edge.
		return floorf((facing - half_angle) / ray_step) * ray_step + ray_step * float(i)
	return facing - half_angle + (2.0 * half_angle) * float(i) / float(n - 1)


## True when the ground is drawn clear farther than the cone reaches.
func far_sight() -> bool:
	return drawn_range > range_tiles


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


## Where the middle of the cone lands: on the first wall, or at the end of its reach.
func middle_spot() -> Vector2:
	return origin + Vector2.from_angle(facing) * (minf(_distance_at(0.0), range_tiles) if not distances.is_empty() else range_tiles)


## The ray distance at an angle off the centre line (-half..half), blended
## between the two nearest rays.
func _distance_at(a: float) -> float:
	var n := distances.size()
	if n == 1:
		return distances[0]
	var t := (a + half_angle) / (2.0 * half_angle) * float(n - 1)
	if ray_step > 0.0:
		t = (facing + a - ray_angle(0)) / ray_step
	var i := clampi(int(floor(t)), 0, n - 2)
	return lerpf(distances[i], distances[i + 1], clampf(t - float(i), 0.0, 1.0))


## True when nothing that blocks sight stands between the actor and `point`,
## whichever way the actor looks.
func reaches(point: Vector2) -> bool:
	var offset := point - origin
	var d := offset.length()
	if caster == null or d < CARD_EPSILON:
		return true
	var hit: float = caster.cast(origin, offset / d, d)
	return hit < 0.0 or hit >= d - CARD_EPSILON


## True when the ground point is within the cone's width and reach, walls
## aside.
func in_cone(point: Vector2) -> bool:
	var offset := point - origin
	return offset.length() <= range_tiles and absf(wrapf(offset.angle() - facing, -PI, PI)) <= half_angle


## For a character standing at `feet`: whether walls leave its left edge,
## middle and right edge in sight, as 1 or 0 each. `right` is the screen's
## right on the ground.
func card_walls(feet: Vector2, half_width: float, right: Vector2) -> Vector3:
	return Vector3(
		1.0 if reaches(feet - right * half_width) else 0.0,
		1.0 if reaches(feet) else 0.0,
		1.0 if reaches(feet + right * half_width) else 0.0)


## The ground point seen behind `world` by a camera looking along `view`.
static func ground_behind(world: Vector3, view: Vector3) -> Vector2:
	var t := world.y / maxf(-view.y, 0.001)
	return Vector2(world.x + view.x * t, world.z + view.z * t)


## How lit (0 to 1) a point of a character's card is. Width and reach are
## judged at the ground point behind it, so the cone's edge crosses the body
## where it crosses the ground on screen; walls by the card's three sight
## lines, blended across it; the circle around the actor by the feet. The
## dimming shader does the same math.
func card_amount(world: Vector3, view: Vector3, feet: Vector2, half_width: float, right: Vector2, walls: Vector3, vision: Resource) -> float:
	var near := 1.0 - smoothstep(maxf(near_radius - vision.edge_softness_tiles, 0.0), near_radius, feet.distance_to(origin))
	var offset := ground_behind(world, view) - origin
	var a := absf(wrapf(offset.angle() - facing, -PI, PI))
	var soft_a: float = deg_to_rad(vision.card_angle_softness_degrees)
	var middle_a: float = half_angle - deg_to_rad(vision.angle_softness_degrees) / 2.0
	var in_angle := 1.0 - smoothstep(middle_a - soft_a / 2.0, middle_a + soft_a / 2.0, a)
	var soft_d: float = vision.card_edge_softness_tiles
	var middle_d: float = range_tiles - vision.edge_softness_tiles / 2.0
	var in_range := 1.0 - smoothstep(middle_d - soft_d / 2.0, middle_d + soft_d / 2.0, offset.length())
	var side := clampf((Vector2(world.x, world.z) - feet).dot(right) / maxf(half_width, 0.001), -1.0, 1.0)
	var wall := lerpf(walls.y, walls.x, -side) if side < 0.0 else lerpf(walls.y, walls.z, side)
	return maxf(pow(in_angle * in_range, vision.card_edge_curve) * wall, near)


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
