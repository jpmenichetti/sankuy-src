extends "res://tests/test_case.gd"
## The held world (enemies stand still, Ulun can't be hurt), checkpoints and
## deer that stay healed, in the real game scene with small maps.

const GAME := "res://scenes/game.tscn"
const Grid := preload("res://scripts/level/level_grid.gd")
const WorldHold := preload("res://scripts/story/world_hold.gd")
const Brain := preload("res://scripts/enemies/deer_brain.gd")
const FIXTURE := "user://world_hold_fixture"


func _write(file: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FIXTURE))
	var handle := FileAccess.open(FIXTURE.path_join(file), FileAccess.WRITE)
	handle.store_string(text)
	handle.close()


func _game(text: String, companion: String) -> Node:
	_write("w.txt", text)
	_write("w.json", companion)
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	game.level_name = "w"
	game.levels_dir = ProjectSettings.globalize_path(FIXTURE)
	tree.root.add_child(game)
	await _frames(2)
	assert_eq(MessageOverlay.lines().size(), 0, "no messages: %s" % str(MessageOverlay.lines()))
	return game


func _stop(game: Node) -> void:
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func _frames(count: int) -> void:
	for i in count:
		await tree.physics_frame


func test_the_world_stays_held_until_every_reason_lets_go() -> void:
	var world := WorldHold.new()
	var heard := []
	world.changed.connect(func(held: bool) -> void: heard.append(held))
	world.set_held("scene", true)
	world.set_held("chest", true)
	world.set_held("scene", false)
	assert_true(world.is_held(), "the chest still holds it")
	assert_true(world.is_held_by("chest") and not world.is_held_by("scene"), "and says so")
	world.set_held("scene", false)
	world.set_held("chest", false)
	assert_false(world.is_held(), "nobody holds it")
	assert_eq(heard, [true, false], "told once each way")


func test_a_charging_deer_stops_for_a_scene_and_goes_on_after_it() -> void:
	var game := await _game("############\n#P.....E...#\n############\n", "")
	var deer: Node = tree.get_nodes_in_group("enemies")[0]
	deer.brain.hear(game.ulun.ground_position(), 1.0)
	deer.brain._timer = 0.0
	await _frames(12)
	assert_eq(deer.brain.state, Brain.State.CHARGING, "setup: it charges")
	game.runner.play("farm_nay_intro")
	assert_true(game.runner.is_playing(), "setup: a scene plays")
	await _frames(1)
	var stopped: Vector3 = deer.global_position
	assert_true(stopped.distance_to(game.ulun.global_position) > 1.5, "setup: it hasn't arrived")
	await _frames(60)
	assert_almost(deer.global_position.distance_to(stopped), 0.0, 0.001, "it stands still")
	assert_false(game.ulun.health.take(1), "Ulun can't be hurt")
	assert_eq(game.ulun.health.hearts, ConfigStore.combat.max_hearts, "no heart lost")
	game.runner.skip()
	await _frames(5)
	assert_false(game.runner.is_playing(), "setup: the scene ended")
	assert_eq(deer.brain.state, Brain.State.CHARGING, "it charges on")
	assert_true(deer.global_position.distance_to(stopped) > 0.2, "and moves again")
	assert_false(game.ulun.health.protected, "Ulun can be hurt again")
	await _stop(game)


func test_falling_returns_to_the_last_checkpoint_or_to_the_start() -> void:
	var game := await _game("############\n#P.........#\n############\n",
		'{"checkpoints": [{"cells": [[2, 5], [2, 6]], "return": [2, 4]}, {"cells": [[2, 9], [2, 10]], "return": [2, 8]}]}')
	game.restart_room()
	assert_eq(_cell(game), Vector2i(1, 1), "the start before any checkpoint")
	for step in [[4, 3], [8, 7], [4, 3]]:
		game.ulun.teleport(Grid.world_position(Vector2i(step[0], 1)))
		await _frames(2)
		game.ulun.teleport(Grid.world_position(Vector2i(1, 1)))
		await _frames(2)
		game.restart_room()
		assert_eq(_cell(game), Vector2i(step[1], 1), "the last one entered")
	await _stop(game)


func test_only_a_named_deer_stays_healed_after_a_fall() -> void:
	var game := await _game("############\n#P..E...E.E#\n############\n",
		'{"enemies": [{"at": [2, 5], "id": "first"}, {"at": [2, 9], "id": "second"}]}')
	for deer in tree.get_nodes_in_group("enemies"):
		if deer.id != "second":
			for i in deer.config.hits_to_heal:
				deer.receive_hit(deer.global_position + Vector3(-1, 0, 0))
	await _frames(2)
	assert_true(game.story.has("healed:w:first"), "remembered")
	game.restart_room()
	var ids: Array = tree.get_nodes_in_group("enemies").map(func(d: Node) -> String: return d.id)
	ids.sort()
	assert_eq(ids, ["", "second"], "the first is gone, the nameless one is back")
	game.load_map("w")
	assert_eq(tree.get_nodes_in_group("enemies").filter(func(d: Node) -> bool: return d.id == "first").size(), 0, "also after coming back to the map")
	await _stop(game)


func test_a_villager_is_only_there_while_its_flags_pass() -> void:
	var json := '{"npcs": [{"at": [2, 3], "id": "Ñay", "when": ["here"], "scenes": [{"scene": "farm_nay_intro"}]}]}'
	var game := await _game("#####\n#PN.#\n#####\n", json)
	assert_eq(tree.get_nodes_in_group("npcs").size(), 0, "not there")
	assert_true(game.talk_target == null, "nobody to talk to")
	game.story.set_flag("here")
	game.load_map("w")
	await _frames(2)
	assert_eq(tree.get_nodes_in_group("npcs").size(), 1, "there after the flag")
	await _stop(game)


func _cell(game: Node) -> Vector2i:
	return Vector2i(floori(game.ulun.global_position.x), floori(game.ulun.global_position.z))
