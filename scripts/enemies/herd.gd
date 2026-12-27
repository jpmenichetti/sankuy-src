extends RefCounted
## Decides who of a herd may act, as plain rules with no nodes. Each deer keeps
## its own brain. The first one is awake; the others stand asleep. The first
## crash wakes the second and sets the third circling; the next crash, or the
## first healing, brings the third in. A time limit does the same for a player
## who never causes a crash. Two charges never start together.
##
## Healed ones wait at the edge. When the last is healed they gather, look back
## at Ulun, and leave.

enum Phase { FIGHT, GATHER, LOOK_BACK, LEAVE, GONE }

## The herd has looked back and run off.
signal left

var config: Resource
## The brains, the first to act first.
var members: Array[RefCounted] = []
var phase := Phase.FIGHT
## Where each member waits once healed, where it gathers, and where all leave.
var wait_spots: Array[Vector2] = []
var gather_spots: Array[Vector2] = []
var leave_spot := Vector2.ZERO
## Where Ulun stands. The game keeps it up to date.
var prey := Vector2.ZERO

var _clock := 0.0
var _last_charge := -INF
var _quiet := 0.0
var _healed := {}
var _look_left := 0.0


func _init(herd_config: Resource) -> void:
	config = herd_config


## Adds the next member. One that was healed before (`healed`) is no part of
## the fight.
func add(brain: RefCounted, healed := false) -> void:
	brain.herd_config = config
	brain.may_charge = _may_charge
	members.append(brain)
	if healed:
		_healed[brain] = true
		brain.start_healed()
	elif _fighting().size() > 1:
		brain.sleep()


func tick(delta: float) -> void:
	_clock += delta
	match phase:
		Phase.FIGHT:
			_note_healings()
			if phase != Phase.FIGHT:
				return
			# The clock runs only while somebody is after Ulun.
			if _fighting().any(func(brain: RefCounted) -> bool: return not brain.is_waiting() and brain.state != brain.State.CALM):
				_quiet += delta
			if _quiet >= config.no_crash_seconds:
				_bring_next()
		Phase.GATHER:
			if members.all(func(brain: RefCounted) -> bool: return brain.has_arrived()):
				phase = Phase.LOOK_BACK
				_look_left = config.look_back_seconds
		Phase.LOOK_BACK:
			for brain in members:
				brain.face_toward(prey)
			_look_left -= delta
			if _look_left <= 0.0:
				phase = Phase.LEAVE
				_send(members, func(_i: int) -> Vector2: return leave_spot, config.leave_speed)
		Phase.LEAVE:
			if members.all(func(brain: RefCounted) -> bool: return brain.has_arrived()):
				phase = Phase.GONE
				left.emit()


## One of the herd ran into something.
func crashed() -> void:
	if phase == Phase.FIGHT:
		_bring_next()


## Members that aren't healed yet.
func _fighting() -> Array[RefCounted]:
	return members.filter(func(brain: RefCounted) -> bool: return not _healed.has(brain))


func _note_healings() -> void:
	for i in members.size():
		var brain := members[i]
		if _healed.has(brain) or brain.state != brain.State.HEALED:
			continue
		_healed[brain] = true
		if _fighting().is_empty():
			phase = Phase.GATHER
			_send(members, func(n: int) -> Vector2: return gather_spots[n % gather_spots.size()] if not gather_spots.is_empty() else members[n].position, config.calm_speed)
			return
		if not wait_spots.is_empty():
			brain.go_to(wait_spots[i % wait_spots.size()], config.calm_speed)
		_bring_next()


## The next one that is still waiting joins, and the one after it circles.
func _bring_next() -> void:
	_quiet = 0.0
	var waiting := _fighting().filter(func(brain: RefCounted) -> bool: return brain.is_waiting())
	if waiting.is_empty():
		return
	waiting[0].join_hunt(prey)
	if waiting.size() > 1:
		waiting[1].circle()


func _may_charge() -> bool:
	if _clock - _last_charge < config.charge_gap_seconds:
		return false
	_last_charge = _clock
	return true


func _send(who: Array[RefCounted], spot_of: Callable, speed: float) -> void:
	for i in who.size():
		who[i].go_to(spot_of.call(i), speed)
