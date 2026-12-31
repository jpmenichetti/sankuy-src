extends RefCounted
## What a poisoned deer does, as pure rules with no nodes. The deer's body
## tells it what happened (a noise, a crash, touching Ulun, a sword hit) and
## moves the way each tick says.
##
## The deer is blind: it reacts only to noises. Hearing one, it snorts and
## lowers its head (warning), then charges in a straight line at the spot.
## Running into something dazes it. After a charge it listens, and if it hears
## nothing for a while it loses Ulun and calms down. Enough sword hits heal it,
## and it runs away.
##
## A deer that has crashed learns: for the rest of that hunt, when something
## stands between it and the noise, it walks around it before charging. It
## forgets once it calms down.
##
## A deer of a herd (herd.gd) can also stand asleep, hearing nothing, or circle
## Ulun outside his cone, and it asks the herd before each charge. Once healed
## it goes where the herd sends it instead of running off.

const NoiseBus := preload("res://scripts/combat/noise_bus.gd")

## How many random spots a calm deer tries before it waits and tries later.
const WANDER_PICKS := 6

enum State { CALM, WARNING, CHARGING, DAZED, LISTENING, HURT, HEALED, GOING_AROUND, ASLEEP, CIRCLING }

var config: Resource
## Knows the ground: is_clear(from, to) and way_around(from, to). Without it
## the deer always charges straight.
var terrain: RefCounted
var state: State = State.CALM
## Where the deer started; it wanders near here.
var spawn := Vector2.ZERO
## Where the deer stands now, as (x, z). The body keeps this up to date.
var position := Vector2.ZERO
## The direction the deer faces, as a unit vector.
var facing := Vector2.RIGHT
## The spot it heard last, which it will charge at.
var target := Vector2.ZERO
var charge_direction := Vector2.RIGHT
## Sword hits taken so far.
var hits := 0

var _rng: RandomNumberGenerator
var _timer := 0.0
var _charge_left := 0.0
var _quiet := 0.0
var _push := Vector2.ZERO
var _hit_from := Vector2.ZERO
var _wander_to: Variant = null
var _leg_left := 0.0
var _done := false
## True after a crash, until the deer calms down.
var _wary := false
var _way := PackedVector2Array()
var _events: Array[String] = []
## Asked as may_charge.call() -> bool when a warning ends; while it says no,
## the deer goes on snorting. Not set for a deer on its own.
var may_charge := Callable()
## Where Ulun stands and looks (a unit vector), for circling him.
var prey := Vector2.ZERO
var prey_look := Vector2.RIGHT
## The cone, for staying out of it: how far it reaches and half its angle.
var cone_range := 8.0
var cone_half_angle := deg_to_rad(45.0)
## Settings of the herd (herd_config.gd). Only needed for circling and errands.
var herd_config: Resource
## Seconds a healed deer looks at Ulun before it runs.
var look_first := 0.0
## +1 or -1: which way round it circles.
var _turn := 1
var _blocked := 0.0
## Where a healed deer of a herd goes, or null to run off on its own.
var _errand: Variant = null
var _errand_way := PackedVector2Array()
var _errand_speed := 0.0
var _errand_left := 0.0


func _init(deer_config: Resource, start: Vector2, rng: RandomNumberGenerator) -> void:
	config = deer_config
	spawn = start
	position = start
	_rng = rng
	_timer = _pause()


## A noise at `at`. Returns true when the deer heard it and reacted.
func hear(at: Vector2, loudness: float) -> bool:
	if not state in [State.CALM, State.WARNING, State.LISTENING, State.GOING_AROUND]:
		return false
	if not NoiseBus.can_hear(position.distance_to(at), loudness, config.hearing_range_tiles):
		return false
	target = at
	_quiet = 0.0
	if state == State.GOING_AROUND:
		_go_around()
	elif state != State.WARNING:
		_warn()
	_face(at)
	return true


## Advances the rules by `delta` seconds and returns the velocity the body
## should move at, as (x, z) in tiles per second.
func tick(delta: float) -> Vector2:
	match state:
		State.CALM:
			return _wander(delta)
		State.WARNING:
			_timer -= delta
			if _timer <= 0.0:
				_start_charge()
			return Vector2.ZERO
		State.CIRCLING:
			return _circle(delta)
		State.CHARGING:
			_charge_left -= config.charge_speed * delta
			if _charge_left <= 0.0:
				_listen()
				return Vector2.ZERO
			return charge_direction * config.charge_speed
		State.DAZED:
			_timer -= delta
			if _timer <= 0.0:
				_listen()
			return Vector2.ZERO
		State.LISTENING:
			_quiet += delta
			if _quiet >= config.lose_seconds:
				state = State.CALM
				_wary = false
				_wander_to = null
				_timer = _pause()
			return Vector2.ZERO
		State.GOING_AROUND:
			return _follow_way(delta)
		State.HURT:
			_timer -= delta
			if _timer <= 0.0:
				target = _hit_from
				_face(target)
				_warn()
				return Vector2.ZERO
			return _push * config.hurt_knockback_speed
		State.HEALED:
			if look_first > 0.0:
				look_first -= delta
				return Vector2.ZERO
			if herd_config != null:
				return _run_errand(delta)
			_timer += delta
			facing = _push
			if _timer >= config.flee_seconds and not _done:
				_done = true
				_events.append("done")
			return _push * config.flee_speed
	return Vector2.ZERO


## The body ran head-on into something during a charge.
func crashed() -> void:
	if state != State.CHARGING:
		return
	state = State.DAZED
	_timer = config.dazed_seconds
	_wary = true
	_events.append("crash")


## The body reached Ulun. Returns true when that counts as a charge hitting
## him (only once per charge).
func touched_ulun() -> bool:
	if state != State.CHARGING:
		return false
	_listen()
	return true


## A sword hit from a swing at `from`. Every hit counts toward healing.
func hit(from: Vector2) -> void:
	if state == State.HEALED:
		return
	hits += 1
	_events.append("hit")
	var away := (position - from).normalized()
	if away == Vector2.ZERO:
		away = -facing
	if hits >= config.hits_to_heal:
		state = State.HEALED
		_push = away
		_timer = 0.0
		facing = away if look_first <= 0.0 else -away
		_events.append("healed")
	elif state != State.DAZED:
		state = State.HURT
		_timer = config.hurt_seconds
		_push = away
		_hit_from = from


## Stands still and hears nothing until something wakes it.
func sleep() -> void:
	state = State.ASLEEP


## Starts circling Ulun outside his cone.
func circle() -> void:
	state = State.CIRCLING
	_blocked = 0.0


## True while it is after Ulun: the music drops, so its steps are clear.
func is_hunting() -> bool:
	return not state in [State.CALM, State.ASLEEP, State.HEALED]


## Wakes or stops circling and hunts whatever made a noise at `at`.
func join_hunt(at: Vector2) -> void:
	if not state in [State.ASLEEP, State.CIRCLING]:
		return
	target = at
	_face(at)
	_warn()


## True while it is still waiting to be woken, or circling.
func is_waiting() -> bool:
	return state in [State.ASLEEP, State.CIRCLING]


## Healed before the room was opened: it stands here from the start.
func start_healed() -> void:
	hits = config.hits_to_heal
	state = State.HEALED
	look_first = 0.0


## Sends a healed deer to `spot`. It arrives within the herd's time limit, or
## has_arrived() says so anyway and the body puts it there.
func go_to(spot: Vector2, speed: float) -> void:
	_errand = spot
	_errand_speed = speed
	_errand_left = herd_config.errand_seconds
	_errand_way = terrain.way_around(position, spot) if terrain else PackedVector2Array([spot])
	if _errand_way.is_empty():
		_errand_way = PackedVector2Array([spot])


func has_arrived() -> bool:
	return _errand == null


## The spot it should have reached by now but hasn't, or null.
func overdue_spot() -> Variant:
	return _errand if _errand != null and _errand_left <= 0.0 else null


## The body was put on the overdue spot.
func placed() -> void:
	_errand = null


func face_toward(at: Vector2) -> void:
	_face(at)


func _run_errand(delta: float) -> Vector2:
	if _errand == null:
		return Vector2.ZERO
	_errand_left -= delta
	if _errand_way.is_empty():
		_errand = null
		return Vector2.ZERO
	var to := _errand_way[0] - position
	if to.length() <= maxf(_errand_speed * delta, 0.15):
		_errand_way.remove_at(0)
		return to / maxf(delta, 0.001) if _errand_way.is_empty() else Vector2.ZERO
	facing = to.normalized()
	return facing * _errand_speed


## Round behind Ulun from one edge of the cone to the other and back. When the
## cone turns onto it, it hurries out by the nearest side.
func _circle(delta: float) -> Vector2:
	var from_prey := position - prey
	var distance := maxf(from_prey.length(), 0.01)
	var outward := from_prey / distance
	var off := prey_look.angle_to(outward)
	var edge: float = cone_half_angle + deg_to_rad(herd_config.circle_margin_degrees)
	var in_cone := absf(off) < edge and distance < cone_range + 1.0
	var speed: float = herd_config.circle_speed
	if in_cone:
		_turn = 1 if off >= 0.0 else -1
		speed = herd_config.circle_hurry_speed
	elif absf(off) < edge + deg_to_rad(5.0) and signf(off) != _turn:
		_turn = -_turn # back round the other way
	var round_him := outward.orthogonal() * -1.0 * _turn
	var pull: float = clampf(herd_config.circle_radius_tiles - distance, -1.0, 1.0)
	_blocked -= delta
	for lean: float in [pull, 1.0, -1.0]:
		var way: Vector2 = (round_him + outward * lean * 0.8).normalized()
		if terrain == null or terrain.is_clear(position, position + way * 0.9):
			facing = way
			return way * speed
	# Trees on this side: try the other way round, but not every tick.
	if _blocked <= 0.0 and not in_cone:
		_turn = -_turn
		_blocked = 1.0
	return Vector2.ZERO


## True once a healed deer has run for the flee time and can leave.
func is_done() -> bool:
	return _done


## The one-shot things that happened since the last call ("warning",
## "crash", "hit", "healed", "done"), for sounds and noises.
func take_events() -> Array[String]:
	var out := _events
	_events = []
	return out


func _warn() -> void:
	state = State.WARNING
	_timer = config.warning_seconds
	_events.append("warning")


func _start_charge() -> void:
	if terrain and (_wary or config.always_go_around) and not terrain.is_clear(position, target):
		_go_around()
		return
	if may_charge.is_valid() and not may_charge.call():
		return
	var to_target := target - position
	charge_direction = to_target.normalized() if to_target.length() > 0.001 else facing
	facing = charge_direction
	_charge_left = minf(to_target.length() + config.charge_overshoot_tiles, config.max_charge_tiles)
	state = State.CHARGING


## Asks the terrain for a way toward the target that bends around obstacles.
func _go_around() -> void:
	_way = terrain.way_around(position, target)
	if _way.is_empty():
		_listen()
		return
	if state != State.GOING_AROUND:
		_timer = config.max_go_around_seconds
	state = State.GOING_AROUND


## Walks the way around until the run to the target is clear, then snorts and
## charges as usual.
func _follow_way(delta: float) -> Vector2:
	_timer -= delta
	if terrain.is_clear(position, target):
		_face(target)
		_warn()
		return Vector2.ZERO
	if _timer <= 0.0 or _way.is_empty():
		_listen()
		return Vector2.ZERO
	var to := _way[0] - position
	if to.length() <= maxf(config.go_around_speed * delta, 0.1):
		_way.remove_at(0)
		return Vector2.ZERO
	facing = to.normalized()
	return facing * config.go_around_speed


func _listen() -> void:
	state = State.LISTENING
	_quiet = 0.0


func _face(at: Vector2) -> void:
	var to := at - position
	if to.length() > 0.001:
		facing = to.normalized()


## A calm deer walks to a spot near where it started, pauses, and picks
## another. It only picks spots it can walk to in a straight line, and gives
## up a walk that takes too long, so it never stands pushing against a tree.
func _wander(delta: float) -> Vector2:
	if _wander_to == null:
		_timer -= delta
		if _timer > 0.0:
			return Vector2.ZERO
		_wander_to = _reachable_wander_spot()
		_leg_left = config.wander_give_up_seconds
		if _wander_to == null:
			_timer = _pause() # nowhere to go from here right now; try again later
			return Vector2.ZERO
	var to: Vector2 = _wander_to - position
	var step: float = config.wander_speed * delta
	_leg_left -= delta
	if to.length() <= maxf(step, 0.05) or _leg_left <= 0.0:
		_wander_to = null
		_timer = _pause()
		return Vector2.ZERO
	facing = to.normalized()
	return facing * config.wander_speed


## A random spot within the wander radius that the deer can walk straight
## to, or null when the few it tried were all blocked.
func _reachable_wander_spot() -> Variant:
	for i in WANDER_PICKS:
		var angle := _rng.randf() * TAU
		var radius: float = sqrt(_rng.randf()) * config.wander_radius_tiles
		var spot: Vector2 = spawn + Vector2.from_angle(angle) * radius
		if terrain == null or terrain.is_clear(position, spot):
			return spot
	return null


func _pause() -> float:
	return _rng.randf_range(config.wander_pause_min, maxf(config.wander_pause_min, config.wander_pause_max))
