extends RefCounted
## Casts the fan of sight rays. The caster does the actual ray test, so the
## game uses physics and the tests use a plain grid.
##
## A caster is any object with
##   cast(from: Vector2, direction: Vector2, max_distance: float) -> float
## that returns the distance to the first obstacle, or -1.0 for none.

const Visibility := preload("res://systems/vision/visibility.gd")


## Fills `visibility` for an actor at `origin` looking along `facing`.
## `range_override` replaces the config's range when it is above zero (a map's
## time-of-day preset).
static func scan(caster: Object, visibility: RefCounted, origin: Vector2, facing: float, config: Resource, range_override := -1.0) -> void:
	var cone_range: float = config.cone_range_tiles if range_override <= 0.0 else range_override
	var n: int = clampi(config.ray_count, 3, config.MAX_RAYS)
	visibility.origin = origin
	visibility.caster = caster
	visibility.facing = facing
	visibility.half_angle = deg_to_rad(config.cone_angle_degrees) / 2.0
	visibility.range_tiles = cone_range
	visibility.near_radius = config.near_radius_tiles
	visibility.wall_bleed = config.wall_bleed_tiles
	var out: PackedFloat32Array = visibility.distances
	out.resize(n)
	for i in n:
		var direction := Vector2.from_angle(visibility.ray_angle(i))
		var hit: float = caster.cast(origin, direction, cone_range)
		out[i] = cone_range if hit < 0.0 else hit
	visibility.distances = out
