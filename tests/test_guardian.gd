extends "res://tests/chapter_case.gd"
## The guardian's room in the real game scene: waking it, the fight, falling,
## the hint, and the seal it guards.

const Brain := preload("res://scripts/enemies/guardian_brain.gd")
const State := Brain.State
const AT_THE_GUARDIAN := IN_THE_SHRINE + ["seen:shrine_inscription", "seen:shrine_watching_hall_1", "seen:shrine_watching_hall_2"]
const FIGHTING := AT_THE_GUARDIAN + ["seen:shrine_guardian_wakes"]
const HEALED := FIGHTING + ["seen:shrine_guardian_hint", "healed:siltikalun:guardian", "seen:shrine_guardian_falls"]


func _look(game: Node, direction: Vector2) -> void:
	game.ulun.look.hold = direction.normalized()
	game.ulun.look.direction = direction.normalized()


func _wait_for_scene(game: Node, frames: int) -> String:
	for i in frames:
		if game.runner.is_playing():
			return game.runner.current_scene
		await tree.physics_frame
	return ""


func _in_the_room(flags: Array) -> Node:
	var game := await _game("siltikalun@guardian", flags)
	_stand_on(game, Vector2i(52, 14))
	_look(game, Vector2.RIGHT)
	await _frames(70) # the cone turns gold
	return game


func _guardian(game: Node) -> Node:
	return game.guardian_fight.guardian


## Plays like somebody who has understood: stare until it comes away from the
## wall, then keep the light on one spot of a side wall, walk round behind it,
## and strike once the grinding stops. Returns how many strikes landed.
func _fight(game: Node, frames: int) -> int:
	var guardian := _guardian(game)
	var brain: RefCounted = guardian.brain
	var wall := Vector2.INF
	for i in frames:
		if brain.state == State.HEALED or game.runner.is_playing():
			break
		var at: Vector2 = game.ulun.ground_position()
		var to: Vector2 = guardian.ground_position() - at
		var goal := at
		if wall == Vector2.INF:
			_look(game, to)
			if to.length() < 3.0:
				goal = at - to.normalized() if at.x < 54.0 else at
			if brain.state == State.WATCHING and guardian.position.x > 46.0 and to.length() < 5.0:
				wall = _wall_that_turns_it(at, guardian.ground_position())
		elif brain.is_crack_open() and brain.is_behind(at) and to.length() < 1.7:
			_look(game, to)
			await _frames(2)
			game.ulun._swing()
			wall = Vector2.INF
		else:
			_look(game, wall - at)
			if brain.is_crack_open():
				# Round it, not through it.
				var behind: Vector2 = -brain.facing * 1.5
				var turn := clampf((-to).angle_to(behind), -0.5, 0.5)
				goal = guardian.ground_position() + (-to).normalized().rotated(turn) * 1.5
		var step: Vector2 = (goal - at).limit_length(4.0 / 60.0)
		game.ulun.global_position += Vector3(step.x, 0, step.y)
		await tree.physics_frame
	return brain.strikes


## A spot of wall he can light past the guardian that turns its back to him
## the most; INF when there is none.
func _wall_that_turns_it(at: Vector2, guardian: Vector2) -> Vector2:
	var best := Vector2.INF
	var most := deg_to_rad(60)
	for x in range(44, 56):
		for wall in [Vector2(x, 5.0), Vector2(x, 16.0)]:
			var turned := absf((wall - guardian).angle_to(at - guardian))
			if absf((wall - at).angle_to(guardian - at)) > deg_to_rad(48) and wall.distance_to(at) < 7.5 and turned > most:
				most = turned
				best = wall
	return best


func test_it_kneels_until_he_comes_near_and_then_gets_up_after_its_scene() -> void:
	var game := await _in_the_room(AT_THE_GUARDIAN)
	var guardian := _guardian(game)
	assert_true(guardian.visuals.kneeling, "on its knees")
	assert_false(guardian.is_in_group("enemies"), "and no enemy yet")
	assert_false(game.runner.is_playing(), "from the far side nothing happens")
	_stand_on(game, Vector2i(48, 12))
	assert_eq(await _wait_for_scene(game, 30), "shrine_guardian_wakes")
	game.runner.skip()
	await _frames(5)
	assert_true(guardian.brain.is_fighting(), "awake, even when the scene is skipped")
	assert_false(guardian.visuals.kneeling, "on its feet")
	assert_true(guardian.is_in_group("enemies"))
	await _stop(game)


func test_looking_away_and_striking_its_back_heals_it() -> void:
	var game := await _in_the_room(FIGHTING)
	_stand_on(game, Vector2i(48, 11))
	await _frames(5)
	var hearts: int = game.ulun.health.hearts
	assert_eq(await _fight(game, 60 * 60), 3, "three strikes")
	assert_eq(game.ulun.health.hearts, hearts, "without a scratch")
	assert_true(game.story.has("healed:siltikalun:guardian"), "remembered")
	assert_true(game.world.is_held(), "everybody stands still a moment")
	assert_eq(await _wait_for_scene(game, 200), "shrine_guardian_falls")
	Engine.time_scale = 4.0
	for i in 2000:
		if not game.runner.is_playing():
			break
		game.runner.interact()
		await tree.physics_frame
	Engine.time_scale = 1.0
	var guardian := _guardian(game)
	assert_true(guardian.visuals.kneeling and guardian.visuals.hand_out, "on its knees with its hand held out")
	assert_eq(Vector2i(guardian.ground_position().floor()), game.companion.guardian["home"], "beside the seal")
	assert_eq(Vector2i(game.ulun.ground_position().floor()), game.companion.guardian["watch"], "with Ulun watching")
	assert_false(guardian.is_in_group("enemies"))
	await _stop(game)


func test_staring_at_it_costs_hearts_after_a_full_warning() -> void:
	var game := await _in_the_room(FIGHTING)
	_stand_on(game, Vector2i(46, 11))
	var guardian := _guardian(game)
	var warned := 0
	var hearts: int = game.ulun.health.hearts
	for i in 600:
		_look(game, guardian.ground_position() - game.ulun.ground_position())
		await tree.physics_frame
		if game.ulun.health.hearts < hearts:
			break
		if guardian.brain.state == State.WARNING:
			warned += 1
	assert_eq(game.ulun.health.hearts, hearts - 1, "hit")
	assert_true(warned >= int(ConfigStore.guardian.warning_seconds[0] * 60) - 2, "after %d frames of warning" % warned)
	assert_true(guardian.position.x > 42.0 and guardian.position.x < 56.0, "still in its room")
	await _stop(game)


func test_falling_or_leaving_starts_the_fight_again_without_the_scene() -> void:
	for way in ["falls", "leaves"]:
		var game := await _in_the_room(FIGHTING)
		_stand_on(game, Vector2i(48, 11))
		await _frames(5)
		var guardian := _guardian(game)
		guardian.brain.state = State.CRACK_OPEN
		guardian.brain.hit(guardian.ground_position() - guardian.brain.facing)
		assert_eq(guardian.brain.strikes, 1)
		if way == "falls":
			game.restart_room()
			assert_eq(Vector2i(game.ulun.ground_position().floor()), Vector2i(52, 15), "he is back at the way in")
		else:
			_stand_on(game, Vector2i(52, 18))
		await _frames(3)
		assert_eq(guardian.brain.strikes, 0, "he %s: it is whole again" % way)
		assert_true(guardian.visuals.kneeling, "and kneels")
		assert_eq(Vector2i(guardian.ground_position().floor()), game.companion.guardian["cell"], "by the seal")
		_stand_on(game, Vector2i(48, 11))
		await _frames(5)
		assert_true(guardian.brain.is_fighting(), "it gets up again")
		assert_false(game.runner.is_playing(), "with nothing said")
		await _stop(game)


func test_the_hint_comes_once_after_three_strikes_on_the_shield_and_it_waits() -> void:
	var game := await _in_the_room(FIGHTING)
	_stand_on(game, Vector2i(48, 11))
	await _frames(5)
	var guardian := _guardian(game)
	await _frames(ceili(ConfigStore.guardian.rise_step_seconds * 3.0 * 60.0))
	for i in 3:
		guardian.receive_hit(game.ulun.global_position)
	assert_eq(await _wait_for_scene(game, 10), "shrine_guardian_hint")
	var before: Array = [guardian.global_position, guardian.brain.state, guardian.brain.time]
	await _frames(60)
	assert_eq([guardian.global_position, guardian.brain.state, guardian.brain.time], before, "it stands still meanwhile")
	await _read(game)
	for i in 4:
		guardian.receive_hit(game.ulun.global_position)
	assert_eq(await _wait_for_scene(game, 30), "", "only once")
	await _stop(game)


func test_the_seal_is_dark_until_its_scene_and_then_opens_to_the_gold_cone() -> void:
	var game := await _in_the_room(HEALED)
	var guardian := _guardian(game)
	assert_true(guardian.visuals.hand_out, "it is still there, its hand held out")
	var carving: Node = tree.get_nodes_in_group("carvings").filter(func(node: Node) -> bool: return game.level_root.is_ancestor_of(node) and not node.needs.is_empty())[0]
	_stand_on(game, Vector2i(48, 10))
	_look(game, carving.sight_point() - game.ulun.ground_position())
	await _frames(90)
	assert_eq(carving.timer.progress, 0.0, "the light does nothing yet")
	_stand_on(game, Vector2i(45, 10))
	assert_eq(await _wait_for_scene(game, 20), "shrine_seal_opens")
	await _read(game)
	for i in 400:
		_look(game, carving.sight_point() - game.ulun.ground_position())
		await tree.physics_frame
		if carving.walls[0].is_open and carving.walls[0].collision_layer == 0:
			break
	assert_eq(carving.walls[0].collision_layer, 0, "the way in is free")
	game.load_map("siltikalun", "guardian")
	await _frames(3)
	var again: Node = tree.get_nodes_in_group("carvings").filter(func(node: Node) -> bool: return game.level_root.is_ancestor_of(node) and not node.needs.is_empty())[0]
	assert_true(again.walls[0].is_open, "and stays so")
	await _stop(game)


func test_it_cannot_strike_or_be_struck_until_it_stands() -> void:
	var game := await _in_the_room(FIGHTING)
	_stand_on(game, Vector2i(48, 11))
	await _frames(5)
	var guardian := _guardian(game)
	assert_true(guardian.brain.is_fighting() and not guardian.visuals.is_up(), "getting up")
	var before: int = guardian.brain.state
	var at: Vector3 = guardian.global_position
	guardian.brain.state = State.CRACK_OPEN
	guardian.receive_hit(Vector3(at.x - guardian.brain.facing.x, at.y, at.z - guardian.brain.facing.y))
	assert_eq(guardian.brain.strikes, 0, "a strike does nothing yet")
	guardian.brain.state = before
	await _frames(30)
	assert_eq(guardian.global_position, at, "and it has not moved")
	await _frames(ceili(ConfigStore.guardian.rise_step_seconds * 3.0 * 60.0))
	assert_true(guardian.visuals.is_up(), "up")
	await _stop(game)


func test_the_seal_gives_no_light_and_shows_only_its_crack() -> void:
	var game := await _in_the_room(HEALED)
	var seal: Node = game.level_root.find_child("GreatSeal", true, false)
	assert_eq(seal.find_children("*", "Light3D", true, false).size(), 0, "no lamp of its own")
	var crack: MeshInstance3D = seal.get_node("Crack")
	assert_true(crack.visible, "the crack is seen")
	assert_eq(crack.material_override.get_shader_parameter("halo"), 0.0, "with no halo on the stone")
	seal.open(0.0)
	assert_false(crack.visible, "and gone once it opens")
	await _stop(game)
