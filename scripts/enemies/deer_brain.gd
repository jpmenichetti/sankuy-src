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

const NoiseBus := preload("res://scripts/combat/noise_bus.gd")

## How many random spots a calm deer tries before it waits and tries later.
const WANDER_PICKS := 6

enum State { CALM, WARNING, CHARGING, DAZED, LISTENING, HURT, HEALED, GOING_AROUND }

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
			_timer += delta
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
	_events.append("contact")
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
		facing = away
		_events.append("healed")
	elif state != State.DAZED:
		state = State.HURT
		_timer = config.hurt_seconds
		_push = away
		_hit_from = from


## True once a healed deer has run for the flee time and can leave.
func is_done() -> bool:
	return _done


## The one-shot things that happened since the last call ("warning",
## "crash", "contact", "hit", "healed", "done"), for sounds and noises.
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
