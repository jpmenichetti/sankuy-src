extends "res://tests/chapter_case.gd"
## The sealed chamber in the real game scene: the look that clears the scale,
## the two pictures, and the way out at dusk.

const FullPicture := preload("res://scripts/ui/full_picture.gd")
const Runner := preload("res://scripts/dialog/dialog_runner.gd")
const IN_THE_CHAMBER := IN_THE_SHRINE + ["seen:shrine_inscription", "seen:shrine_watching_hall_1", "seen:shrine_watching_hall_2", "seen:shrine_guardian_wakes", "seen:shrine_guardian_hint", "healed:siltikalun:guardian", "seen:shrine_guardian_falls", "seen:shrine_seal_opens", "carving:siltikalun:41,10"]


func _chamber(flags: Array = IN_THE_CHAMBER) -> Node:
	var game := await _game("siltikalun@scale", flags)
	_stand_on(game, Vector2i(39, 9))
	return game


func _picture(game: Node) -> Node:
	for node in game.get_node("Hud").get_children():
		if node is FullPicture and not node.is_queued_for_deletion():
			return node
	return null


func _aim(game: Node, direction: Vector2) -> void:
	game.ulun.look.hold = direction.normalized()
	game.ulun.look.direction = direction.normalized()


func _at_the_scale(game: Node) -> Vector2:
	return game.first_scale.basin.ground_position() - game.ulun.ground_position()


## Reads on until the scene waits for something to happen.
func _read_to_the_event(game: Node) -> void:
	for i in 400:
		if game.runner.state == Runner.State.EVENT or not game.runner.is_playing():
			return
		game.runner.interact()
		await tree.physics_frame


func _wait_until(condition: Callable, frames: int) -> bool:
	for i in frames:
		if condition.call():
			return true
		await tree.physics_frame
	return condition.call()


func test_only_a_steady_look_clears_the_scale() -> void:
	var game := await _chamber()
	await _frames(5)
	assert_eq(game.runner.current_scene, "shrine_scale", "the scene starts by itself")
	assert_almost(game._water_grey, 1.0, 0.001, "the water is grey")
	await _read_to_the_event(game)
	_aim(game, -_at_the_scale(game))
	await _frames(240)
	assert_almost(game._water_grey, 1.0, 0.001, "looking away does nothing")
	_aim(game, _at_the_scale(game))
	await _frames(90)
	_aim(game, -_at_the_scale(game))
	await _frames(120)
	assert_almost(game._water_grey, 1.0, 0.001, "nor does a short look")
	assert_true(_picture(game) == null, "and nothing is shown")
	_aim(game, _at_the_scale(game))
	assert_true(await _wait_until(func() -> bool: return game._water_grey == 0.0, 260), "a full look does")
	assert_true(await _wait_until(func() -> bool: return _picture(game) != null, 200), "then he sees the valley")
	var state: int = game.runner.state
	assert_eq(state, Runner.State.EVENT, "the next line waits for the picture")
	_picture(game).time = 1000.0
	await _wait_until(func() -> bool: return _picture(game) == null, 10)
	await _frames(3)
	assert_true(game.runner.state != Runner.State.EVENT, "and then comes")
	await _stop(game)


func test_skipping_anywhere_ends_the_same() -> void:
	for reads in [0, 1, 2]: # at the first line, while looking, at the picture
		var game := await _chamber()
		await _frames(5)
		if reads > 0:
			await _read_to_the_event(game)
		if reads > 1:
			_aim(game, _at_the_scale(game))
			await _wait_until(func() -> bool: return _picture(game) != null, 500)
		game.runner.skip()
		await _wait_until(func() -> bool: return not game.runner.is_playing(), 60)
		var case := "skipped at %d" % reads
		assert_true(game.story.seen("shrine_scale"), case + ": remembered")
		assert_true(_picture(game) == null, case + ": no picture is left")
		await _wait_until(func() -> bool: return game._water_grey == 0.0, 5)
		assert_almost(game._water_grey, 0.0, 0.001, case + ": the water is clear")
		assert_almost(game.vision.cone_angle(), 110.0, 0.001, case + ": the cone is wider")
		await _stop(game)


func test_the_memory_follows_and_leads_outside() -> void:
	var game := await _chamber(IN_THE_CHAMBER + ["seen:shrine_scale"])
	assert_almost(game._water_grey, 0.0, 0.001, "the water stays clear")
	assert_true(await _wait_until(func() -> bool: return game.runner.is_playing(), 260), "the memory comes by itself")
	assert_eq(game.runner.current_scene, "shrine_first_memory")
	assert_true(await _wait_until(func() -> bool: return _picture(game) != null, 30), "with its picture")
	game.runner.skip()
	assert_true(await _wait_until(func() -> bool: return game.level_name == "wood", 120), "then he is in the wood")
	assert_true(_picture(game) == null, "with no picture left")
	assert_true(game.story.seen("shrine_first_memory"))
	await _stop(game)


func test_afterwards_the_chamber_is_quiet() -> void:
	var game := await _chamber(IN_THE_CHAMBER + ["seen:shrine_scale", "seen:shrine_first_memory"])
	await _frames(200)
	assert_false(game.runner.is_playing(), "nothing plays again")
	assert_false(game.world.is_held(), "and he can walk")
	await _stop(game)
