extends "res://tests/test_case.gd"
## The stone guardian's rules, played by simulated players in an empty room.

const Brain := preload("res://scripts/enemies/guardian_brain.gd")
const S := Brain.State
const FRAME := 1.0 / 60.0
const ROOM := Rect2(0, 0, 13, 11)
const SWORD_REACH := 1.9
const SPEED := 4.0
const HALF_CONE := deg_to_rad(45.0)

var cfg: Resource
var brain: RefCounted
var ulun: Vector2
var look: Vector2
var hurt := 0


func _start(at := Vector2(6.5, 9.0)) -> void:
	cfg = ConfigStore.guardian
	brain = Brain.new(cfg, Vector2(6.5, 5.0), Vector2.DOWN)
	brain.room = ROOM.grow(-0.6)
	ulun = at
	look = (brain.position - at).normalized()
	hurt = 0
	brain.wake()


## Where the middle of the cone meets a wall, or the end of its reach.
func _lit_spot() -> Vector2:
	var far := 8.0
	for axis in 2:
		if absf(look[axis]) > 0.0001:
			var edge: float = ROOM.end[axis] if look[axis] > 0.0 else ROOM.position[axis]
			far = minf(far, (edge - ulun[axis]) / look[axis])
	return ulun + look * far


func _frame() -> void:
	var to: Vector2 = brain.position - ulun
	var wide := asin(clampf(cfg.light_radius / maxf(to.length(), 0.01), 0.0, 1.0))
	brain.lit = absf(look.angle_to(to)) <= HALF_CONE + wide
	brain.lit_spot = _lit_spot()
	brain.prey = ulun
	brain.position += brain.tick(FRAME) * FRAME
	if "blow" in brain.take_events() and brain.blow_reaches():
		hurt += 1


func _go(to: Vector2) -> void:
	ulun = ulun.move_toward(to, SPEED * FRAME).clamp(ROOM.position + Vector2.ONE * 0.3, ROOM.end - Vector2.ONE * 0.3)


func _face_guardian() -> void:
	look = (brain.position - ulun).normalized()


func _strike() -> bool:
	return ulun.distance_to(brain.position) <= SWORD_REACH and brain.hit(ulun)


func test_circling_it_while_staring_never_lands_a_strike() -> void:
	_start(Vector2(6.5, 6.6))
	for i in 60 * 30:
		var out := ulun - Vector2(brain.position)
		_go(brain.position + out.normalized().rotated(0.25) * 1.5)
		_face_guardian()
		_frame()
		if i % 15 == 0:
			_strike()
	assert_eq(brain.strikes, 0)
	assert_true(brain.glances > 20, "they glance off")


## Looks away at a wall, waits until it is still, looks back after `delay`,
## goes round behind it and strikes. Returns the seconds the whole fight took.
func _win(delay: float) -> float:
	var frames := 0
	var waited := 0.0
	while brain.is_fighting() and frames < 60 * 90:
		frames += 1
		var to: Vector2 = brain.position - ulun
		if brain.is_crack_open():
			waited += FRAME
			if waited >= delay:
				# Round behind it, looking at it.
				_go(brain.position - brain.facing * 1.2)
				_face_guardian()
				if brain.is_behind(ulun):
					_strike()
		else:
			waited = 0.0
			# Past it, along the longer way, with it just outside the cone.
			var sides := [to.rotated(deg_to_rad(54.0)).normalized(), to.rotated(deg_to_rad(-54.0)).normalized()]
			var best: Vector2 = sides[0]
			var far := -1.0
			for side: Vector2 in sides:
				look = side
				if ulun.distance_to(_lit_spot()) > far:
					far = ulun.distance_to(_lit_spot())
					best = side
			look = best
			if to.length() > 2.6:
				_go(brain.position)
		_frame()
	return frames * FRAME


func test_looking_away_waiting_for_silence_and_striking_its_back_wins() -> void:
	_start()
	var seconds := _win(0.0)
	assert_eq(brain.state, S.HEALED, "after %.1f s with %d strikes" % [seconds, brain.strikes])
	assert_eq(brain.strikes, 3)
	assert_eq(hurt, 0, "without a scratch")


func test_a_player_with_human_delays_still_wins() -> void:
	_start()
	var seconds := _win(0.4)
	assert_eq(brain.state, S.HEALED, "after %.1f s with %d strikes" % [seconds, brain.strikes])
	assert_true(seconds < 60.0, "in %.1f s" % seconds)


## A guardian that faces a lit spot to its right, with its crack open.
func _opened() -> void:
	_start()
	brain.lit = false
	brain.lit_spot = Vector2(13, 5)
	brain.prey = ulun
	for i in 200:
		brain.tick(FRAME)
	assert_eq(brain.state, S.CRACK_OPEN)
	brain.take_events()


func test_a_strike_from_the_front_or_the_side_glances_off_the_open_crack() -> void:
	_opened()
	assert_false(brain.hit(Vector2(8, 5)), "front")
	assert_false(brain.hit(Vector2(6.5, 6.5)), "side")
	assert_eq(brain.take_events(), ["glance", "glance"] as Array[String])
	assert_true(brain.hit(Vector2(5, 5)), "back")
	assert_eq(brain.strikes, 1)


func _tick(seconds: float) -> void:
	for i in ceili(seconds / FRAME):
		brain.tick(FRAME)


func test_once_turned_it_stays_wherever_the_light_goes() -> void:
	_opened()
	var held: Vector2 = brain.facing
	for spot in [Vector2(6.5, 11), Vector2(0, 5), Vector2(6.5, 0)]:
		brain.lit_spot = spot
		_tick(1.0)
		assert_true(brain.is_crack_open(), "open with the light at %s" % spot)
		assert_eq(brain.facing, held)
		assert_false(brain.is_grinding())


func test_ulun_walking_all_around_it_does_not_turn_it() -> void:
	_opened()
	var held: Vector2 = brain.facing
	for i in 120:
		brain.prey = brain.position + Vector2.from_angle(TAU * i / 120.0) * 1.5
		brain.tick(FRAME)
	assert_eq(brain.facing, held)
	assert_true(brain.is_crack_open())


## Seconds after the light leaves at which the spot moves from east to south;
## returns where it ends up facing.
func _faces_after_the_spot_moves_at(moment: float) -> Vector2:
	_start()
	brain.lit = false
	brain.lit_spot = Vector2(13, 5)
	brain.prey = ulun
	_tick(moment)
	brain.lit_spot = Vector2(6.5, 11)
	_tick(3.0)
	assert_eq(brain.state, S.CRACK_OPEN)
	return brain.facing


func test_it_picks_the_spot_a_moment_after_the_light_leaves() -> void:
	assert_true(_faces_after_the_spot_moves_at(0.2).angle_to(Vector2.DOWN) < 0.1, "still choosing")
	assert_true(absf(_faces_after_the_spot_moves_at(0.5).angle_to(Vector2.RIGHT)) < 0.1, "already chosen")


func test_light_that_comes_and_goes_makes_it_turn_once_to_the_new_spot() -> void:
	_opened()
	brain.lit = true
	_tick(0.2)
	brain.lit = false
	brain.lit_spot = Vector2(0, 5)
	_tick(3.0)
	assert_eq(brain.state, S.CRACK_OPEN)
	assert_true(absf(brain.facing.angle_to(Vector2.LEFT)) < 0.1, "faces %s" % brain.facing)


func test_it_notices_the_light_after_its_reaction_time() -> void:
	_opened()
	brain.lit = true
	var seconds := 0.0
	while brain.is_crack_open() and seconds < 5.0:
		brain.tick(FRAME)
		seconds += FRAME
	assert_almost(seconds, cfg.reaction_seconds[0], 0.05)


func test_standing_still_and_staring_gets_hurt_only_after_the_whole_warning() -> void:
	_start()
	var warned := -1.0
	var seconds := 0.0
	while hurt == 0 and seconds < 20.0:
		_face_guardian()
		var before: int = brain.state
		_frame()
		seconds += FRAME
		if brain.state == S.WARNING and before != S.WARNING:
			warned = seconds
	assert_eq(hurt, 1)
	assert_true(warned > 0.0 and seconds - warned >= cfg.warning_seconds[0], "warned %.2f s before" % (seconds - warned))


func test_it_gets_faster_with_each_strike() -> void:
	for field in ["reaction_seconds", "warning_seconds"]:
		assert_true(ConfigStore.guardian.at_stage(field, 0) > ConfigStore.guardian.at_stage(field, 1) and ConfigStore.guardian.at_stage(field, 1) > ConfigStore.guardian.at_stage(field, 2), field)
	assert_true(ConfigStore.guardian.at_stage("turn_degrees_per_second", 0) < ConfigStore.guardian.at_stage("turn_degrees_per_second", 2))


func test_it_never_leaves_its_room() -> void:
	_start()
	ulun = Vector2(6.5, 40)
	for i in 60 * 20:
		_face_guardian()
		_frame()
	assert_true(brain.room.grow(0.01).has_point(brain.position), "at %s" % brain.position)
