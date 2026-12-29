extends "res://tests/test_case.gd"
## Resting places in the real game scene.

const GAME := "res://scenes/game.tscn"
const Grid := preload("res://scripts/level/level_grid.gd")
const Companion := preload("res://scripts/level/map_companion.gd")
const RestingPlace := preload("res://scripts/props/resting_place.gd")
const FIXTURE := "user://rest_fixture"
const PLACES := '{"resting_places": [{"at": [2, 4], "kind": "stone"}, {"at": [2, 20], "kind": "bench"}, {"at": [2, 14], "kind": "bed"}]%s}'
const EMPTY := "######################\n#P...................#\n#....................#\n######################\n"
const DEER := "######################\n#P.......E...........#\n#....................#\n######################\n"


func _game(text := EMPTY, more := "") -> Node:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FIXTURE))
	for pair in [["r.txt", text], ["r.json", PLACES % more]]:
		var handle := FileAccess.open(FIXTURE.path_join(pair[0]), FileAccess.WRITE)
		handle.store_string(pair[1])
		handle.close()
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	game.level_name = "r"
	game.levels_dir = ProjectSettings.globalize_path(FIXTURE)
	tree.root.add_child(game)
	await _frames(2)
	assert_eq(MessageOverlay.lines().size(), 0, "no messages: %s" % str(MessageOverlay.lines()))
	await _stand_by(game, 3)
	return game


func _stand_by(game: Node, column: int) -> void:
	game.ulun.teleport(Grid.world_position(Vector2i(column - 1, 1)))
	game.ulun.look.hold = Vector2.RIGHT
	await _frames(40)


func _stop(game: Node) -> void:
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func _frames(count: int) -> void:
	for i in count:
		await tree.physics_frame


## Presses Interact and takes the rest over from real time.
func _sit(game: Node) -> void:
	game._use(game.talk_target)
	game._using.set_process(false)


func _advance(game: Node, seconds: float) -> void:
	for i in ceili(seconds / 0.05):
		if is_instance_valid(game._using) and not game._using.is_queued_for_deletion():
			game._using.advance(0.05)


func test_resting_fills_the_hearts_every_time() -> void:
	var game := await _game()
	for turn in 2:
		await _stand_by(game, 3)
		game.ulun.health.hearts = 1
		assert_true(game.talk_target is RestingPlace, "the stone can be used")
		assert_eq(game.talk_target.prompt, "Rest", "and says so")
		_sit(game)
		assert_true(game.world.is_held_by("rest") and not game.ulun.controls_enabled, "the world stands still")
		_advance(game, 0.1)
		assert_true(game.ulun.stepping and not game.ulun.resting, "he walks over")
		_advance(game, ConfigStore.rest.sit_end)
		assert_true(game.ulun.resting, "he sits")
		_advance(game, ConfigStore.rest.close_end)
		assert_true(game.vision.openness <= 0.01, "the cone is closed")
		assert_true(game.world.is_held(), "still held")
		_advance(game, 5.0)
		assert_eq(game.ulun.health.hearts, ConfigStore.combat.max_hearts, "all his hearts")
		assert_almost(game.vision.openness, 1.0, 0.001, "the cone is open")
		assert_false(game.world.is_held(), "the world goes on")
		await _frames(3)
		assert_false(game.ulun.resting, "he stands")
		assert_true(game.ulun._sprite.animation != "rest", "with his usual picture")
	assert_false(game.story.seen("first_rest"), "a rest without the sword doesn't use the scene up")
	await _stop(game)


func test_the_first_rest_with_the_sword_plays_its_scene_once_with_closed_eyes() -> void:
	var game := await _game()
	game.story.set_flag("has_sword")
	_sit(game)
	_advance(game, 5.0)
	assert_eq(game.runner.current_scene, "first_rest", "the voice asks")
	assert_true(game.vision.openness <= 0.01, "his eyes stay closed")
	while game.runner.is_playing():
		game.runner.interact()
		await tree.process_frame
	assert_true(game.world.is_held() and not game.ulun.controls_enabled, "the rest goes on after it")
	_advance(game, 5.0)
	assert_false(game.world.is_held(), "and ends")
	await _stand_by(game, 19)
	assert_true(game.talk_target is RestingPlace, "setup: at the bench")
	_sit(game)
	_advance(game, 5.0)
	assert_false(game.runner.is_playing(), "not again, at another place either")
	assert_almost(game.vision.openness, 1.0, 0.001, "open again")
	await _stop(game)


func test_an_awake_enemy_near_him_keeps_him_from_resting() -> void:
	var game := await _game(DEER)
	var deer: Node = tree.get_nodes_in_group("enemies")[0]
	assert_true(game.talk_target == null, "no prompt")
	game.ulun.health.take(1)
	for i in deer.config.hits_to_heal:
		deer.receive_hit(deer.global_position + Vector3(-1, 0, 0))
	await _frames(3)
	assert_true(game.talk_target is RestingPlace, "with only a healed one there is")
	await _stop(game)


func test_changing_map_in_the_middle_opens_his_eyes() -> void:
	var game := await _game()
	_sit(game)
	_advance(game, 1.4)
	game.load_map("r")
	assert_almost(game.vision.openness, 1.0, 0.001, "open")
	assert_false(game.ulun.resting or game.world.is_held(), "standing, and free")
	await _stop(game)


func test_without_a_sitting_picture_the_front_one_is_lowered() -> void:
	var game := await _game()
	if game.ulun._sprite.sprite_frames.has_animation("rest"):
		game.ulun._sprite.sprite_frames.remove_animation("rest")
	game.ulun.resting = true
	game.ulun._update_sprite(0.1)
	assert_eq(String(game.ulun._sprite.animation), "front", "the front picture")
	var toward: Vector3 = game.ulun.get_viewport().get_camera_3d().global_basis.z
	var lift: Vector3 = toward * ConfigStore.rest.seat_lift_tiles
	var lowered: Vector3 = game.ulun._sprite.position - lift
	assert_almost(lowered.y, -ConfigStore.rest.lowered_tiles, 0.001, "lowered")
	assert_almost(Vector2(lowered.x, lowered.z).length(), 0.0, 0.001, "and otherwise only nearer the camera")
	assert_true(lift.length() > 0.5, "so the seat does not cut into him")
	game.ulun.resting = false
	game.ulun._update_sprite(0.1)
	assert_almost(game.ulun._sprite.position.length(), 0.0, 0.001, "and back")
	await _stop(game)


func test_he_is_drawn_over_a_seat_he_stands_in_front_of() -> void:
	var game := await _game()
	var place: Node = game.get_tree().get_first_node_in_group(RestingPlace.GROUP)
	var toward := Vector2(1.0, 1.0)
	assert_true(place.is_in_front(place.ground_position() + Vector2(0.0, 0.9), toward), "before it")
	assert_false(place.is_in_front(place.ground_position() + Vector2(0.0, -0.9), toward), "behind it")
	await _stop(game)


func test_he_stays_nearer_the_camera_until_he_is_back_from_the_seat() -> void:
	var game := await _game()
	_sit(game)
	assert_true(game.ulun.at_seat, "on the way")
	_advance(game, ConfigStore.rest.close_end)
	_advance(game, ConfigStore.rest.finish - ConfigStore.rest.close_end + 0.05)
	assert_true(game.ulun.at_seat and not game.ulun.resting, "standing up, still on the seat")
	_advance(game, ConfigStore.rest.stand_seconds + ConfigStore.rest.sit_end)
	await _frames(2)
	assert_false(game.ulun.at_seat, "back")
	await _stop(game)


func test_the_sword_leans_beside_him_only_while_he_sits_with_it() -> void:
	var game := await _game()
	game.story.set_flag("has_sword")
	var ulun: Node3D = game.ulun
	ulun.resting = true
	ulun._update_sprite(0.1)
	assert_true(ulun.resting_sword.visible and not ulun.held_sword.visible, "beside him, not in his hand")
	assert_true(game.vision.target == ulun, "the cone stays his")
	var to_right: float = (ulun.resting_sword.global_position - ulun.global_position).dot(ulun.get_viewport().get_camera_3d().global_basis.x)
	assert_true(to_right > 0.3, "to one side of him")
	ulun.resting = false
	ulun._update_sprite(0.1)
	ulun._update_held_sword()
	assert_true(ulun.held_sword.visible and not ulun.resting_sword.visible, "back in his hand")
	ulun.hands_empty = true
	ulun.resting = true
	ulun._update_sprite(0.1)
	assert_false(ulun.resting_sword.visible, "it is already leaning by the door")
	ulun.hands_empty = false
	game.story.clear_flag("has_sword")
	ulun._update_sprite(0.1)
	assert_false(ulun.resting_sword.visible, "not before he finds it")
	await _stop(game)


func test_a_resting_place_needs_a_known_kind_and_a_floor_tile() -> void:
	for case in [['{"resting_places": [{"at": [1, 2], "kind": "sofa"}]}', "line 1, column 2"], ['{"resting_places": [{"at": [1, 3], "kind": "bed"}]}', "line 1, column 3"]]:
		var companion := Companion.parse(case[0], Grid.parse("P.#", "m.txt"), "m.json")
		assert_eq(companion.messages.size(), 1, case[0])
		assert_true(companion.messages[0].contains(case[1]), companion.messages[0])


func test_the_stone_stops_him_but_he_can_still_rest_from_any_side() -> void:
	var game := await _game()
	var stone := Vector2(3.5, 1.5)
	assert_false(game.grid.is_open_floor(Vector2i(3, 1)), "nobody walks through its tile")
	for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN]:
		game.ulun.teleport(Vector3(stone.x + side.x * 1.2, 0, stone.y + side.y * 1.2))
		await _frames(2)
		var into := KinematicCollision3D.new()
		assert_true(game.ulun.test_move(game.ulun.global_transform, Vector3(-side.x, 0, -side.y), into), "stopped from %s" % side)
		game.ulun.move_and_collide(Vector3(-side.x, 0, -side.y))
		game.ulun.look.hold = -side
		await _frames(40)
		var stood: Vector2 = game.ulun.ground_position()
		assert_true(stood.distance_to(stone) > 0.6, "he stands beside it")
		assert_true(game.talk_target is RestingPlace, "and can rest there")
		_sit(game)
		_advance(game, 10.0)
		_advance(game, 10.0)
		await _frames(3)
		assert_almost(game.ulun.ground_position().distance_to(stood), 0.0, 0.05, "he gets up where he stood")
		assert_true(game.ulun.test_move(game.ulun.global_transform, Vector3(-side.x, 0, -side.y)), "and it is solid again")
	await _stop(game)


func test_the_prompt_shows_beside_it_even_with_his_back_turned() -> void:
	var game := await _game()
	for row in [[Vector2(3.5, 1.5), 0.85], [Vector2(19.5, 1.5), 0.6]]:
		for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN]:
			var from: Vector2 = row[0] + side * (row[1])
			game.ulun.teleport(Vector3(from.x, 0, from.y))
			for look: Vector2 in [-side, side]:
				game.ulun.look.hold = look
				await _frames(30)
				assert_true(game.talk_target is RestingPlace, "at %s facing %s" % [from, look])
	# The bed reaches onto the tile to its right: past that end, and below it.
	for row in [[Vector2(15.4, 1.5), Vector2.RIGHT], [Vector2(14.6, 2.4), Vector2.DOWN]]:
		game.ulun.teleport(Vector3(row[0].x, 0, row[0].y))
		game.ulun.look.hold = row[1]
		await _frames(30)
		assert_true(game.talk_target is RestingPlace and game.talk_target.kind == "bed", "the bed from %s" % row[0])
	game.ulun.teleport(Vector3(10.5, 0, 1.5))
	await _frames(3)
	assert_true(game.talk_target == null, "not from across the room")
	await _stop(game)


func test_someone_he_faces_wins_over_the_resting_place() -> void:
	var game := await _game(EMPTY.replace("#P..................", "#P..N..............."), ', "npcs": [{"at": [2, 5], "id": "Ñay", "scenes": [{"scene": "hello"}]}]')
	game.ulun.teleport(Vector3(3.5, 0, 2.4))
	game.ulun.look.hold = Vector2(1, -1).normalized()
	await _frames(40)
	assert_false(game.talk_target is RestingPlace, "facing her")
	assert_true(game.talk_target != null, "she can be talked to")
	game.ulun.look.hold = Vector2.LEFT
	await _frames(40)
	assert_true(game.talk_target is RestingPlace, "turned away, the stone")
	await _stop(game)


func test_he_never_moves_while_sitting_and_stands_before_stepping_away() -> void:
	var game := await _game()
	var stood: Vector2 = game.ulun.ground_position()
	_sit(game)
	var seats: Array[Vector2] = []
	var stood_up_on_the_spot := false
	for i in 200:
		if not is_instance_valid(game._using) or game._using.is_queued_for_deletion():
			break
		game._using.advance(0.05)
		if game.ulun.resting:
			seats.append(game.ulun.ground_position())
		elif not seats.is_empty() and game.ulun.ground_position().is_equal_approx(seats[0]):
			stood_up_on_the_spot = true
	assert_true(seats.size() > 20, "setup: he sat")
	for at in seats:
		assert_true(at.is_equal_approx(seats[0]), "still while sitting: %s" % at)
	assert_true(stood_up_on_the_spot, "up first")
	assert_almost(game.ulun.ground_position().distance_to(stood), 0.0, 0.05, "then back")
	await _stop(game)
