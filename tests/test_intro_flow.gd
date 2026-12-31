extends "res://tests/test_case.gd"
## The opening of the story in the real game scene: the farm, the village and
## the people in them.

const GAME := "res://scenes/game.tscn"
const Grid := preload("res://scripts/level/level_grid.gd")
const Loader := preload("res://scripts/level/map_loader.gd")
const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")

var _saved_fade := 0.0
var _tremors := 0


## Opens the game. By default the opening and Ulun's walk are skipped, so the
## first scene is already playing.
func _game(map_name: String = "", skip_walk := true) -> Node:
	MessageOverlay.clear_all()
	_saved_fade = ConfigStore.level.map_fade_seconds
	ConfigStore.level.map_fade_seconds = 0.05
	var game: Node = load(GAME).instantiate()
	game.level_name = map_name
	tree.root.add_child(game)
	await tree.physics_frame
	await tree.physics_frame
	if skip_walk:
		game.ulun.finish_walk()
	return game


func _stop(game: Node) -> void:
	ConfigStore.level.map_fade_seconds = _saved_fade
	Input.action_release("look_right")
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func _wait(seconds: float) -> void:
	for i in roundi(seconds * Engine.physics_ticks_per_second):
		await tree.physics_frame


## Reads a scene to its end with the Interact button.
func _read_through(game: Node) -> void:
	var guard := 0
	while game.runner.is_playing() and guard < 200:
		game.runner.interact()
		guard += 1


func _villager(id: String) -> Node:
	for villager in tree.get_nodes_in_group("npcs"):
		if villager.id == id:
			return villager
	return null


## Stands Ulun one tile from the villager, looking at him or her, and presses Interact.
func _talk_to(game: Node, id: String) -> void:
	var villager: Node = _villager(id)
	Input.action_press("look_right")
	await _wait(0.6)
	var look: Vector3 = game.ulun.look_direction()
	game.ulun.teleport(villager.global_position - look * 1.0)
	await _wait(0.1)
	assert_true(game.talk_target == villager, "%s can be talked to" % id)
	await tree.process_frame
	assert_true(game.talk_prompt.visible, "the Talk prompt shows over %s" % id)
	assert_eq(game.talk_prompt.button_letter(), "A", "with the gamepad button, since the test looks with the stick")
	var press := InputEventAction.new()
	press.action = "interact"
	press.pressed = true
	Input.parse_input_event(press)
	await tree.process_frame
	await tree.process_frame


## The farm once Ulun has had Ñay's talk, which opens the way to the village.
func _after_nay(game: Node) -> void:
	_read_through(game)
	game.story.set_flag("seen:farm_nay_intro")


func test_the_farm_and_village_files_are_valid_with_no_messages() -> void:
	for map_name in ["farm", "village"]:
		var loaded := Loader.load_map(map_name)
		assert_eq(loaded["messages"], [] as Array[String], "%s has no messages" % map_name)
	assert_eq(Loader.load_map("farm")["companion"].start_scene, "farm_ulun_morning", "the farm starts with Ulun's morning")
	assert_eq(Loader.load_map("village")["companion"].start_scene, "", "the village has no opening scene")


func test_the_game_opens_at_his_door_looking_away_from_nay() -> void:
	var game := await _game("", false)
	assert_eq(game.level_name, "farm", "the farm opens by default")
	var start_spot: Vector3 = Grid.world_position(game.grid.start_cell())
	assert_true(game.ulun.global_position.distance_to(start_spot) < 1.5, "he starts in the doorway")
	assert_true(game.vision.openness < 0.5 and game.vision.blackout > 0.5, "the screen is black and the eye shut")
	assert_false(game.ulun.controls_enabled, "he can't be steered meanwhile")
	assert_false(game.runner.is_playing(), "no line yet")
	await _wait(0.3)
	var held: Vector3 = Grid.world_position(game.companion.start_look) - game.ulun.global_position
	var looking := Vector2(game.ulun.look_direction().x, game.ulun.look_direction().z)
	assert_true(looking.dot(Vector2(held.x, held.z).normalized()) > 0.95, "toward start_look, whatever the pointer does")
	for i in 600:
		if game.runner.is_playing():
			break
		await tree.physics_frame
	assert_eq(game.runner.current_scene, "farm_ulun_morning", "his morning plays once he steps out")
	assert_eq(game.vision.openness, 1.0, "the cone is open")
	assert_eq(game.vision.blackout, 0.0, "and the world is there")
	assert_true(game.ulun.global_position.distance_to(start_spot) < 0.5, "he stands on P")
	var nay: Node = _villager("Ñay")
	var toward := Vector2(nay.global_position.x - game.ulun.global_position.x, nay.global_position.z - game.ulun.global_position.z).normalized()
	var look := Vector2(game.ulun.look_direction().x, game.ulun.look_direction().z)
	assert_true(look.dot(toward) < 0.5, "he looks away from Ñay")
	assert_eq(game.people.presence_of(nay), 0.0, "and she is only heard")
	while game.runner.is_playing():
		assert_false(game.story.has("met:Ñay"), "so no icon flies in from her")
		game.runner.interact()
	assert_false(game.runner.is_playing(), "the scene ended")
	await tree.physics_frame
	assert_false(game.runner.is_playing(), "no talk starts by itself after it")
	assert_true(game.ulun.controls_enabled, "he can move")
	assert_false(game.can_attack(), "no sword on the farm")
	assert_eq(MessageOverlay.lines().size(), 0, "no messages")
	await _stop(game)


func test_pause_skips_the_opening() -> void:
	var game := await _game("", false)
	var press := InputEventAction.new()
	press.action = "pause"
	press.pressed = true
	game._unhandled_input(press)
	await tree.physics_frame
	assert_true(game.runner.is_playing(), "the scene starts right away")
	assert_eq(game.vision.openness, 1.0, "with the cone open")
	assert_true(game.ulun.global_position.distance_to(Grid.world_position(game.grid.start_cell())) < 0.5, "he is on P")
	await _stop(game)


func test_nay_is_hidden_then_blurry_then_clear_as_he_walks_to_her() -> void:
	var game := await _game()
	_read_through(game)
	var nay: Node = _villager("Ñay")
	assert_eq(game.people.presence_of(nay), 0.0, "hidden from the door")
	game.ulun.teleport(nay.global_position + Vector3(-9.5, 0.0, 0.0))
	game.ulun.look.hold = Vector2.RIGHT
	await _wait(0.5)
	assert_eq(game.people.presence_of(nay), 1.0, "there once he looks her way")
	game.ulun.look.hold = Vector2.LEFT
	await _wait(0.5)
	assert_eq(game.people.presence_of(nay), 0.0, "gone when he looks away")
	assert_true(game.people.memory_of(nay) != null, "but he remembers where she was")
	await _stop(game)


func test_the_way_to_the_village_opens_after_the_talk_and_nay_calls_until_then() -> void:
	var game := await _game()
	_read_through(game)
	var exit_cell := Vector2i(46, 16)
	game.ulun.teleport(Grid.world_position(Vector2i(43, 16)))
	await _wait(0.2)
	assert_eq(game.runner.current_scene, "farm_nay_call", "she calls as he nears the way out")
	_read_through(game)
	await _wait(0.3)
	assert_false(game.runner.is_playing(), "once, while he stays")
	game.ulun.teleport(Grid.world_position(exit_cell))
	await _wait(0.4)
	_read_through(game)
	assert_eq(game.level_name, "farm", "the exit does not take him yet")
	game.ulun.teleport(Grid.world_position(game.grid.start_cell()))
	await _wait(0.2)
	game.ulun.teleport(Grid.world_position(Vector2i(31, 18)))
	await _wait(0.2)
	assert_eq(game.runner.current_scene, "farm_nay_call", "the old stones too")
	_read_through(game)
	game.story.set_flag("seen:farm_nay_intro")
	game.ulun.teleport(Grid.world_position(exit_cell))
	await _wait(0.4)
	assert_eq(game.level_name, "village", "after the talk it does")
	await _stop(game)


func test_talking_turns_ulun_toward_the_villager() -> void:
	var game := await _game()
	_read_through(game)
	var nay: Node = _villager("Ñay")
	game.ulun.teleport(nay.global_position + Vector3(-1.0, 0.0, 1.0))
	game._talk_to(nay)
	await _wait(0.8)
	var toward := Vector2(nay.global_position.x - game.ulun.global_position.x, nay.global_position.z - game.ulun.global_position.z).normalized()
	var look := Vector2(game.ulun.look_direction().x, game.ulun.look_direction().z)
	assert_true(look.dot(toward) > 0.95, "Ulun faces Ñay")
	_read_through(game)
	assert_true(game.ulun.look.hold == null, "he looks freely again afterwards")
	await _stop(game)


func test_an_unnamed_villagers_line_belongs_to_the_one_ulun_talks_to() -> void:
	var game := await _game("village")
	var crowd: Array = tree.get_nodes_in_group("npcs").filter(func(n: Node) -> bool: return n.id == "")
	for member: Node in [crowd[2], crowd[5]]:
		game._talking = member
		assert_true(game._speaker_node("") == member, "the one he talks to")
	game._talking = null
	game.ulun.teleport(crowd[4].global_position + Vector3(0.3, 0.0, 0.0))
	assert_true(game._speaker_node("") == crowd[4], "else the nearest of them")
	assert_true(game._speaker_node("ULUN") == game.ulun, "his own lines stay his")
	await _stop(game)


func test_walking_from_the_farm_exit_reaches_the_village_and_back() -> void:
	var game := await _game()
	_after_nay(game)
	await _wait(0.1)
	var exit_cell: Vector2i = game.companion.exits.filter(func(entry: Dictionary) -> bool: return entry["to"] == "village")[0]["cells"][0]
	game.ulun.teleport(Grid.world_position(exit_cell))
	await _wait(0.4)
	assert_eq(game.level_name, "village", "the village is open")
	assert_eq(game.ulun.global_position, Grid.world_position(game.companion.arrivals["from_farm"]), "on the village's arrival")
	var named: Array = tree.get_nodes_in_group("npcs").filter(func(n: Node) -> bool: return n.id != "")
	assert_eq(named.size(), 2, "Yalan and Kalnal are there")
	assert_eq(tree.get_nodes_in_group("npcs").size(), 10, "and the eight villagers of the crowd")
	var back: Vector2i = game.companion.exits[0]["cells"][0]
	game.ulun.teleport(Grid.world_position(back))
	await _wait(0.4)
	assert_eq(game.level_name, "farm", "back on the farm")
	assert_eq(game.ulun.global_position, Grid.world_position(game.companion.arrivals["from_village"]), "on the farm's arrival")
	assert_false(game.runner.is_playing(), "Ñay's opening doesn't replay on a return")
	await _stop(game)


func test_talking_to_yalan_and_kalnal_plays_their_scenes_and_ñay_replays_hers() -> void:
	var game := await _game("village")
	await _talk_to(game, "Yalan")
	assert_eq(game.runner.current_scene, "village_yalan_legend", "Yalan's legend")
	assert_false(game.ulun.controls_enabled, "controls are off while talking")
	_read_through(game)
	assert_true(game.ulun.controls_enabled, "and back after")
	await _talk_to(game, "Kalnal")
	assert_eq(game.runner.current_scene, "village_kalnal_before", "Kalnal before the sword")
	_read_through(game)
	await _stop(game)
	game = await _game("farm")
	_read_through(game)
	await _talk_to(game, "Ñay")
	assert_eq(game.runner.current_scene, "farm_nay_intro", "Ñay replays her scene")
	_read_through(game)
	await _stop(game)


func test_after_the_sword_the_villagers_play_their_after_scenes() -> void:
	var game := await _game("village")
	game.story.set_flag("has_sword")
	await _talk_to(game, "Yalan")
	assert_eq(game.runner.current_scene, "village_yalan_after", "Yalan after")
	_read_through(game)
	await _talk_to(game, "Kalnal")
	assert_eq(game.runner.current_scene, "village_kalnal_after", "Kalnal after")
	_read_through(game)
	await _stop(game)
	game = await _game("farm")
	_read_through(game)
	game.story.set_flag("has_sword")
	await _talk_to(game, "Ñay")
	assert_eq(game.runner.current_scene, "village_nay_after", "Ñay after")
	_read_through(game)
	await _stop(game)


# --- round 2: the tremor, the ruins, the sword, the carving and the well ---

## Plays the current scene (and any it leads on to) to its end, pressing
## Interact each frame and picking option `choice` at a choice.
func _play_out(game: Node, choice := 0, seconds := 25.0) -> void:
	for i in roundi(seconds * 60.0):
		if not game.runner.is_playing():
			return
		if game.runner.state == game.DialogRunner.State.CHOOSING:
			game.dialog_box.highlight(choice)
		game.runner.interact()
		await tree.physics_frame


func _stand_on(game: Node, cell: Vector2i) -> void:
	game.ulun.teleport(Grid.world_position(cell))


## Walks the whole intro to the carving's opening, taking option `choice`
## (0 = Take it, 1 = Leave it) at the altar. Returns the game, in the ruins.
func _to_the_altar_and_back(choice: int) -> Node:
	var game := await _game()
	_after_nay(game)
	# Before the tremor the stairs are grey crops and can't be used.
	var stairs := Vector2i(33, 19)
	assert_eq(game._exit_overrides.get(stairs, ""), ".", "the stairs are plain ground")
	# Reaching the grey patch by the old stones plays the tremor and opens them,
	# once the village talks are done.
	for flag in ["seen:village_yalan_legend", "seen:village_kalnal_before", "seen:village_both_done"]:
		game.story.set_flag(flag)
	_stand_on(game, Vector2i(31, 18))
	await _wait(0.2)
	assert_eq(game.runner.current_scene, "field_tremor", "the tremor plays")
	await _play_out(game)
	assert_true(game.story.has("stairs_open"), "the stairs are open")
	assert_eq(game._exit_overrides.get(stairs, ""), "H", "and drawn as an open hole")
	# Walking onto them leads into the ruins.
	_stand_on(game, stairs)
	await _wait(0.5)
	assert_eq(game.level_name, "ruins", "in Nilpaumpa")
	assert_eq(game.time_of_day, "interior_dark", "lit by Interior dark")
	await _wait(0.3)
	assert_eq(game.runner.current_scene, "ruins_entrance", "the entrance scene plays as he arrives")
	await _play_out(game)
	_stand_on(game, Vector2i(8, 6))
	await _wait(0.2)
	assert_eq(game.runner.current_scene, "ruins_statues", "the statue scene plays")
	await _play_out(game)
	assert_false(game.can_attack(), "no sword before the altar")
	# On the way down the hall his cone finds the sun carving.
	_stand_on(game, Vector2i(27, 6))
	game.ulun.look.hold = Vector2.UP
	await _wait(0.2)
	assert_eq(game.runner.current_scene, "ruins_sun_seen", "he notices the sun")
	await _play_out(game)
	game.ulun.look.hold = null
	# Interact at the altar starts the choice.
	var altar: Node = null
	for node in tree.get_nodes_in_group("npcs"):
		if node.has_method("set_sword_present"):
			altar = node
	assert_true(altar != null and altar.sword_present(), "the dull sword lies on the altar")
	_stand_on(game, Vector2i(29, 6))
	game.ulun.look.hold = Vector2.RIGHT
	await _wait(0.5)
	assert_true(game.talk_target == altar, "the altar can be talked to")
	game._talk_to(altar)
	await _wait(0.2)
	assert_eq(game.runner.current_scene, "ruins_find_sword", "the choice scene")
	_tremors = 0
	game.camera.shake_finished.connect(func() -> void: _tremors += 1)
	await _play_out(game, choice, 40.0)
	return game


func test_take_it_draws_the_sword_collapses_the_stairs_and_the_carving_opens_the_way_to_the_well() -> void:
	var game := await _to_the_altar_and_back(0)
	assert_true(game.story.has("has_sword"), "the sword is drawn")
	assert_true(game.story.has("ruins_collapsed"), "the ruins collapsed")
	assert_true(game.can_attack(), "he can attack")
	assert_true(game.vision.is_gold(), "the cone is gold")
	assert_true(game.story.seen("ruins_sword_wakes") and game.story.seen("ruins_collapse"), "both scenes played")
	assert_true(game.story.seen("ruins_guide"), "Kalunuyki's answer plays")
	assert_false(game.story.seen("ruins_find_sword_leave"), "not the leave scene")
	assert_eq(_tremors, 1, "exactly one tremor on the Take path")
	await _finish_the_way_out(game)
	await _stop(game)


func test_leave_it_plays_its_lines_and_the_rubble_then_the_same_ending() -> void:
	var game := await _to_the_altar_and_back(1)
	assert_true(game.story.seen("ruins_find_sword_leave"), "the leave scene played")
	var rubble := 0
	for child in game.map_root.get_children():
		if child is StaticBody3D:
			rubble += 1
	assert_eq(rubble, 3, "rubble fell near the stairs")
	assert_true(game.story.has("has_sword") and game.story.has("ruins_collapsed"), "the sword was drawn and the ruins collapsed")
	assert_eq(_tremors, 1, "exactly one tremor on the Leave path")
	assert_true(game.story.seen("ruins_guide"), "Kalunuyki's answer plays after he wakes")
	await _finish_the_way_out(game)
	await _stop(game)


## From the collapse to Kalnal at the well.
func _finish_the_way_out(game: Node) -> void:
	assert_eq(game._exit_overrides.get(Vector2i(1, 6), ""), "R", "the ruins' stairs are rubble")
	# The sealed wall stays shut until the gold cone rests on the carving.
	var carving: Node = tree.get_nodes_in_group("carvings")[0]
	assert_false(carving.timer.is_open, "the carving hasn't opened yet")
	assert_true(carving.walls[0].collision_layer != 0, "and its wall blocks")
	var heard := []
	game.child_entered_tree.connect(func(node: Node) -> void:
		if node is AudioStreamPlayer:
			for sound: String in ["eye_open", "rumble"]:
				if node.stream == Sounds.stream(sound):
					heard.append(sound))
	_stand_on(game, Vector2i(27, 6))
	game.ulun.look.hold = Vector2.UP
	await _wait(1.8)
	assert_true(carving.timer.is_open, "looking at the carving with the gold cone opens it")
	assert_true(game.camera.is_looking() and not game.ulun.controls_enabled, "the camera shows the wall and Ulun waits")
	var area: Node = tree.get_nodes_in_group("hidden_areas")[0]
	assert_false(area.revealed, "the corridor is still hidden")
	await _wait(ConfigStore.camera.look_hold_seconds + 0.3)
	assert_eq(game.runner.current_scene, "ruins_sun_carving", "its scene plays once the cue is over")
	assert_eq(heard, ["eye_open", "rumble"], "the carving is heard waking, then the ground")
	await _play_out(game)
	assert_eq(carving.walls[0].collision_layer, 0, "the wall no longer blocks")
	assert_true(area.revealed, "the corridor is uncovered")
	game.ulun.look.hold = null
	_stand_on(game, Vector2i(16, 10))
	await _wait(0.2)
	assert_eq(game.runner.current_scene, "ruins_statues_after", "the statues-after scene")
	await _play_out(game)
	_stand_on(game, Vector2i(4, 13))
	await _wait(0.2)
	assert_eq(game.runner.current_scene, "ruins_call_to_shrine", "the call to the shrine")
	await _play_out(game)
	_stand_on(game, Vector2i(4, 15))
	await _wait(0.2)
	assert_eq(game.runner.current_scene, "ruins_passage_end", "the end of the passage")
	await _play_out(game)
	_stand_on(game, Vector2i(4, 17))
	await _wait(0.5)
	assert_eq(game.level_name, "village", "out of the well, in the village")
	await _wait(0.4)
	assert_eq(game.runner.current_scene, "village_kalnal_after", "Kalnal's reaction plays")
	await _play_out(game)
	# Afterwards everyone says their "after the sword" scene.
	assert_eq(_villager("Kalnal").current_scene(game.story), "village_kalnal_after", "Kalnal")
	assert_eq(_villager("Yalan").current_scene(game.story), "village_yalan_after", "Yalan")
	assert_true(game.story.has("has_sword"), "he still has the sword")


func test_the_pale_cone_does_not_open_the_carving_before_the_sword() -> void:
	var game := await _game("ruins")
	await _play_out(game)
	var carving: Node = tree.get_nodes_in_group("carvings")[0]
	_stand_on(game, Vector2i(27, 6))
	game.ulun.look.hold = Vector2.UP
	await _wait(1.5)
	assert_false(carving.timer.is_open, "the wall stays shut with the pale cone")
	await _stop(game)


func test_the_old_stones_say_it_is_too_early_until_all_three_talks_are_done() -> void:
	var game := await _game()
	_after_nay(game)
	game.story.set_flag("seen:village_yalan_legend")
	_stand_on(game, Vector2i(31, 18))
	await _wait(0.2)
	assert_eq(game.runner.current_scene, "field_too_early", "too early with Kalnal still to talk to")
	await _play_out(game)
	assert_false(game.story.has("stairs_open"), "no tremor")
	assert_false(game.story.seen("field_tremor"), "the tremor did not play")
	await _stop(game)


func test_the_second_village_talk_plays_both_done_in_either_order() -> void:
	for first in ["village_kalnal_before", "village_yalan_legend"]:
		var second := "village_yalan_legend" if first == "village_kalnal_before" else "village_kalnal_before"
		var game := await _game()
		_read_through(game)
		game.runner.play(first)
		await _play_out(game)
		assert_false(game.story.seen("village_both_done"), "not after only %s" % first)
		game.runner.play(second)
		await _play_out(game)
		assert_true(game.story.seen("village_both_done"), "after %s then %s" % [first, second])
		await _stop(game)
