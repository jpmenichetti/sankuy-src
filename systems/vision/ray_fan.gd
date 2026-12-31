extends RefCounted
## Casts the fan of sight rays. The caster does the actual ray test, so the
## game uses physics and the tests use a plain grid.
##
## A caster is any object with
##   cast(from: Vector2, direction: Vector2, max_distance: float) -> float
## that returns the distance to the first obstacle, or -1.0 for none.

const Visibility := preload("res://systems/vision/visibility.gd")
## An openness this small counts as closed (and keeps the cone's math sound).
const CLOSED := 0.01


## Fills `visibility` for an actor at `origin` looking along `facing`.
## `range_override` replaces the config's range when it is above zero (a map's
## time-of-day preset). `angle_override` does the same for the cone's width in
## degrees; a wider cone gets more rays, so its edges stay as fine. `openness`
## (0 to 1) narrows the cone like a closing eye; at 0 only the circle around the
## actor is left. `drawn_override` scans farther than the reach, for far sight.
static func scan(caster: Object, visibility: RefCounted, origin: Vector2, facing: float, config: Resource, range_override := -1.0, angle_override := -1.0, openness := 1.0, drawn_override := -1.0) -> void:
	var cone_range: float = config.cone_range_tiles if range_override <= 0.0 else range_override
	var angle: float = config.cone_angle_degrees if angle_override <= 0.0 else minf(angle_override, 360.0)
	var n: int = clampi(ceili(config.ray_count * angle / config.cone_angle_degrees), 3, config.MAX_RAYS)
	if openness <= CLOSED:
		cone_range = config.near_radius_tiles
	var drawn: float = cone_range if openness <= CLOSED else maxf(drawn_override, cone_range)
	if drawn > cone_range:
		# Long rays spread apart, so use every one there is.
		n = config.MAX_RAYS
	visibility.origin = origin
	visibility.caster = caster
	visibility.facing = facing
	visibility.half_angle = deg_to_rad(angle) / 2.0 * clampf(openness, CLOSED, 1.0)
	visibility.range_tiles = cone_range
	visibility.drawn_range = drawn
	# Two rays spare: the fixed angles overhang the cone at both ends.
	visibility.ray_step = 2.0 * visibility.half_angle / float(n - 2) if drawn > cone_range else 0.0
	visibility.near_radius = config.near_radius_tiles
	visibility.wall_bleed = config.wall_bleed_tiles
	var out: PackedFloat32Array = visibility.distances
	out.resize(n)
	for i in n:
		var direction := Vector2.from_angle(visibility.ray_angle(i))
		var hit: float = caster.cast(origin, direction, drawn)
		out[i] = drawn if hit < 0.0 else hit
	visibility.distances = out
