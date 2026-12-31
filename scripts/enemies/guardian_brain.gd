extends RefCounted
## The stone guardian's rules. It turns toward whatever the gold cone lights:
## while the light is on it, it faces Ulun behind its shield and comes for him;
## when the light leaves it, it turns once to where the light landed, the crack
## in its back opens once it has finished turning, and it holds that way until
## the light touches it again. A strike counts only on the open crack,
## from behind. Pure logic: it is told where everyone is and what is lit, and
## says where it faces, how it moves and what happens.

enum State { KNEELING, WATCHING, WARNING, SWINGING, TURNING_AWAY, CRACK_OPEN, NOTICING, TURNING_BACK, STRUCK, HEALED }

var config: Resource
var state := State.KNEELING
var position := Vector2.ZERO
## Where it faces, on the ground.
var facing := Vector2.DOWN
## Where Ulun is.
var prey := Vector2.ZERO
## True while the gold cone is on it.
var lit := false
## Where the middle of the cone lands.
var lit_spot := Vector2.ZERO
## The floor it may walk on.
var room := Rect2(-INF, -INF, INF, INF)
var strikes := 0
## Strikes that glanced off, and seconds in the fight, since the last that counted.
var glances := 0
var since_strike := 0.0
## Seconds into the state.
var time := 0.0

var _unlit := 0.0
## Where it turns once the light has left, and whether that is settled.
var _spot := Vector2.ZERO
var _spot_chosen := false
var _rest := 0.0
var _step := 0.0
var _events: Array[String] = []


func _init(guardian_config: Resource, at: Vector2, toward: Vector2) -> void:
	config = guardian_config
	position = at
	facing = toward.normalized()


## It stands up and the fight begins.
func wake() -> void:
	if state == State.KNEELING:
		_rest = config.attack_rest_seconds
		_enter(State.WATCHING)


func is_fighting() -> bool:
	return not state in [State.KNEELING, State.HEALED]


func is_crack_open() -> bool:
	return state in [State.CRACK_OPEN, State.NOTICING]


## Stone grinds on stone for exactly as long as it turns.
func is_grinding() -> bool:
	return state in [State.TURNING_AWAY, State.TURNING_BACK]


## Its shield is up while it faces the light.
func is_shielded() -> bool:
	return state in [State.WATCHING, State.TURNING_BACK]


func warning_length() -> float:
	return config.at_stage("warning_seconds", strikes)


## What happened since the last call: "wake", "step", "warning", "swing",
## "blow", "crack", "hit", "glance" and "healed".
func take_events() -> Array[String]:
	var out := _events
	_events = []
	return out


## True when `from` is far enough round from where it faces.
func is_behind(from: Vector2) -> bool:
	return absf(rad_to_deg(facing.angle_to(from - position))) >= config.behind_degrees


## A sword strike from `from`. True when it counted.
func hit(from: Vector2) -> bool:
	if not is_fighting() or state == State.STRUCK:
		return false
	if not (is_crack_open() and is_behind(from)):
		glances += 1
		_events.append("glance")
		return false
	strikes += 1
	glances = 0
	since_strike = 0.0
	_events.append("hit")
	if strikes >= config.strikes_to_heal:
		_enter(State.HEALED)
		_events.append("healed")
	else:
		_enter(State.STRUCK)
	return true


## True when a blow that lands now reaches Ulun.
func blow_reaches() -> bool:
	var to := prey - position
	return to.length() <= config.blow_tiles and absf(rad_to_deg(facing.angle_to(to))) <= config.blow_degrees / 2.0


## Moves on by `delta` seconds. Returns how fast it walks, and where to.
func tick(delta: float) -> Vector2:
	if not is_fighting():
		return Vector2.ZERO
	time += delta
	since_strike += delta
	_rest = maxf(_rest - delta, 0.0)
	_unlit = 0.0 if lit else _unlit + delta
	if lit:
		_spot_chosen = false
	elif not _spot_chosen:
		_spot = lit_spot
		_spot_chosen = _unlit >= config.choose_spot_seconds
	var left: bool = _unlit >= config.lose_seconds
	match state:
		State.WATCHING:
			if left:
				_enter(State.TURNING_AWAY)
			else:
				_turn_to(prey, delta)
				if position.distance_to(prey) > config.attack_tiles:
					return _walk(delta)
				if _rest <= 0.0:
					_enter(State.WARNING)
					_events.append("warning")
		State.WARNING:
			if left:
				_enter(State.TURNING_AWAY)
			elif time >= warning_length():
				_enter(State.SWINGING)
				_events.append("swing")
			elif time < warning_length() * config.lift_share:
				_turn_to(prey, delta)
		State.SWINGING:
			if time >= config.swing_seconds and time - delta < config.swing_seconds:
				_events.append("blow")
			if time >= config.swing_seconds + config.down_seconds + config.return_seconds:
				_rest = config.attack_rest_seconds
				_enter(State.WATCHING)
		State.TURNING_AWAY:
			if lit:
				_enter(State.TURNING_BACK)
			elif _turn_to(_spot, delta) and _spot_chosen:
				_enter(State.CRACK_OPEN)
				_events.append("crack")
		State.CRACK_OPEN:
			if lit:
				_enter(State.NOTICING)
		State.NOTICING:
			if left:
				_enter(State.TURNING_AWAY)
			elif time >= config.at_stage("reaction_seconds", strikes):
				_enter(State.TURNING_BACK)
		State.TURNING_BACK:
			if left:
				_enter(State.TURNING_AWAY)
			elif _turn_to(prey, delta):
				_enter(State.WATCHING)
		State.STRUCK:
			if time >= config.struck_seconds:
				_rest = config.attack_rest_seconds
				_enter(State.TURNING_BACK)
	return Vector2.ZERO


func _enter(next: State) -> void:
	state = next
	time = 0.0


func _degrees_to(spot: Vector2) -> float:
	return absf(rad_to_deg(facing.angle_to(spot - position)))


## Turns toward `spot`; true once it faces it.
func _turn_to(spot: Vector2, delta: float) -> bool:
	var to := spot - position
	if to.length() < 0.05:
		return true
	var off := facing.angle_to(to)
	var most: float = deg_to_rad(config.at_stage("turn_degrees_per_second", strikes)) * delta
	facing = facing.rotated(clampf(off, -most, most))
	return _degrees_to(spot) <= config.facing_slack_degrees


func _walk(delta: float) -> Vector2:
	var next: Vector2 = (position + (prey - position).normalized() * config.at_stage("walk_speed", strikes) * delta).clamp(room.position, room.end)
	var move: Vector2 = (next - position) / delta
	if move.length() < 0.05:
		return Vector2.ZERO
	_step += delta
	if _step >= config.step_seconds:
		_step -= config.step_seconds
		_events.append("step")
	return move
