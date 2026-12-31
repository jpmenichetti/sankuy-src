extends "res://tests/chapter_case.gd"
## The Siltikalun chapter in the real game scene: out of the village, over the
## river and through the grey wood.

const Water := preload("res://scripts/props/water.gd")


func test_the_chapters_maps_have_no_messages() -> void:
	for map_name in ["river", "wood", "siltikalun"]:
		assert_eq(Loader.load_map(map_name)["messages"], [] as Array[String], map_name)


func test_the_village_opens_to_the_east_after_kalnals_scene() -> void:
	var game := await _game("village", ["has_sword", "visited:village"])
	_stand_on(game, Vector2i(36, 11))
	game.ulun.velocity = Vector3.ZERO
	assert_eq(game._exit_overrides.get(Vector2i(37, 11)), "-", "a fence closes the road")
	_stand_on(game, Vector2i(37, 11))
	await _frames(10)
	assert_eq(game.level_name, "village", "and it leads nowhere yet")
	_stand_on(game, Vector2i(30, 11))
	game.story.set_flag("seen:village_kalnal_after")
	assert_false(game._exit_overrides.has(Vector2i(37, 11)), "the fence is gone")
	_stand_on(game, Vector2i(37, 11))
	await _frames(20)
	assert_eq(game.level_name, "river", "the road leads to the river")
	await _stop(game)


func test_nobody_reaches_the_stones_without_hearing_kalnal() -> void:
	var loaded := Loader.load_map("river")
	var grid: RefCounted = loaded["grid"]
	var companion: RefCounted = loaded["companion"]
	var trigger: Dictionary = companion.triggers[0]
	var inside := func(cell: Vector2i) -> bool: return Rect2i(trigger["min"], trigger["max"] - trigger["min"] + Vector2i.ONE).has_point(cell)
	var start: Vector2i = companion.arrivals["from_village"]
	var far: Vector2i = companion.arrivals["from_wood"]
	assert_true(_reachable(grid, start).has(far), "the stones lead across")
	assert_false(_reachable(grid, start, inside).keys().any(func(cell: Vector2i) -> bool: return grid.tile_at(cell.x, cell.y) == "o"), "only through the scene's cells")


func test_kalnal_is_in_the_village_or_at_the_river_and_never_both() -> void:
	for flags in [[], ["has_sword"], AFTER_INTRO, AFTER_INTRO + ["seen:river_kalnal"]]:
		var places := ["village", "river"].filter(func(map_name: String) -> bool:
			return Loader.load_map(map_name)["companion"].npcs.any(func(entry: Dictionary) -> bool:
				return entry["id"] == "Kalnal" and _story(flags).passes(entry["when"], entry["unless"])))
		assert_eq(places.size(), 1, "one place with %s: %s" % [flags, places])


func _kalnal(game: Node) -> Node:
	for villager in game.npc_root.get_children():
		if villager.id == "Kalnal" and not villager.is_queued_for_deletion():
			return villager
	return null


func test_kalnal_leaves_the_well_on_foot_by_the_east_road() -> void:
	var game := await _game("village@from_well", ["has_sword", "ruins_collapsed", "visited:farm", "visited:village"])
	_stand_on(game, Vector2i(18, 14))
	game.runner.play("village_kalnal_after")
	await _frames(2)
	game.runner.skip()
	await _frames(20)
	var kalnal := _kalnal(game)
	assert_true(kalnal != null and kalnal.ground_position().x > 21.0, "he sets off")
	assert_eq(kalnal.shown_picture(), "walk_front_side", "looking where he goes")
	for i in 600:
		await tree.physics_frame
		if _kalnal(game) == null:
			break
	assert_true(_kalnal(game) == null, "and is gone at the end of the road")
	await _stop(game)


func test_kalnal_comes_walking_to_the_crossing_only_the_first_time() -> void:
	var game := await _game("river@from_village", AFTER_INTRO)
	assert_true(_kalnal(game).ground_position().x < 9.0, "a few steps ahead of Ulun")
	for i in 400:
		await tree.physics_frame
		if _kalnal(game).walker == null:
			break
	assert_eq(_kalnal(game).ground_position(), Vector2(16.5, 9.5), "to his place")
	await _stop(game)
	game = await _game("river@from_village", AFTER_INTRO + ["seen:river_kalnal"])
	assert_eq(_kalnal(game).ground_position(), Vector2(16.5, 9.5), "later he is simply there")
	await _stop(game)


func test_kalnal_speaks_before_the_crossing_and_the_way_leads_on() -> void:
	var game := await _game("river@from_village", AFTER_INTRO)
	assert_eq(game.companion.time_of_day, "morning", "morning light")
	_stand_on(game, Vector2i(13, 11))
	await _frames(3)
	assert_eq(game.runner.current_scene, "river_kalnal", "his scene")
	game.runner.skip()
	await _frames(3)
	assert_true(game.story.seen("river_kalnal"), "seen")
	# Over the stones on foot, from one bank to the other.
	var way: Array[Vector3] = []
	for cell in [Vector2i(17, 11), Vector2i(18, 11), Vector2i(18, 10), Vector2i(21, 10), Vector2i(21, 11), Vector2i(24, 11)]:
		way.append(Vector3(cell.x + 0.5, 0.0, cell.y + 0.5))
	game.ulun.walk_along(way)
	for i in 600:
		await tree.physics_frame
		if not game.ulun.is_walking():
			break
	assert_true(game.ulun.global_position.x > 24.0, "he gets across: %s" % game.ulun.global_position)
	await _stop(game)


func test_the_water_is_as_grey_as_the_map_says_and_keeps_it() -> void:
	var game := await _game("river", AFTER_INTRO)
	var water: MeshInstance3D = game.level_root.find_children("Water*", "MeshInstance3D", true, false)[0]
	assert_almost(water.mesh.material.get_shader_parameter("grey"), 0.55, 0.001, "half grey")
	Water.set_grey(game.level_root, 0.0)
	assert_almost(water.mesh.material.get_shader_parameter("grey"), 0.0, 0.001, "and it can clear")
	assert_eq(game._ambience.playing.keys(), ["stream_loop"], "the stream is heard")
	assert_false(game._ambience.water.is_empty(), "from where the water is")
	game.load_map("village", "from_river")
	assert_eq(game._ambience.playing.keys(), [], "and stops in the village")
	await _stop(game)


func _deer(game: Node, id: String) -> Node:
	for deer in game.deer_root.get_children():
		if deer.id == id:
			return deer
	return null


func _heal(deer: Node) -> void:
	for i in ConfigStore.deer.hits_to_heal:
		deer.receive_hit(deer.global_position + Vector3(0, 0, 1))


func test_the_wood_can_be_walked_from_the_river_to_the_door_past_the_chest() -> void:
	var loaded := Loader.load_map("wood")
	var grid: RefCounted = loaded["grid"]
	var companion: RefCounted = loaded["companion"]
	var start: Vector2i = companion.arrivals["from_river"]
	var all := _reachable(grid, start)
	assert_true(all.has(companion.arrivals["from_shrine"]), "the door")
	var trigger: Dictionary = companion.triggers[0]
	var without_trigger := _reachable(grid, start, func(cell: Vector2i) -> bool: return Rect2i(trigger["min"], trigger["max"] - trigger["min"] + Vector2i.ONE).has_point(cell))
	assert_false(without_trigger.has(Vector2i(11, 13)), "the stag's scene can't be walked around")
	# The clearing: columns 29 to 43, lines 6 to 21.
	var thick := 0
	for y in range(5, 21):
		for x in range(28, 43):
			var cell := Vector2i(x, y)
			assert_true(all.has(cell) or not grid.is_open_floor(cell), "%s can be reached" % cell)
			if grid.tile_at(x, y) == "Q" and [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].all(func(step: Vector2i) -> bool: return grid.is_open_floor(cell + step)):
				thick += 1
	assert_true(thick >= 4, "%d thick trees stand free" % thick)
	var chest: Vector2i = grid.chests[0]
	var before_clearing := _reachable(grid, start, func(cell: Vector2i) -> bool: return cell.x >= 28)
	assert_true(before_clearing.has(chest + Vector2i.DOWN), "the chest is on this side of the clearing")


func test_the_shrine_fills_the_wood_from_its_door_to_the_edge() -> void:
	var loaded := Loader.load_map("wood")
	var grid: RefCounted = loaded["grid"]
	var companion: RefCounted = loaded["companion"]
	assert_eq(loaded["messages"], [], "no messages")
	var body: Dictionary = companion.shrine_door["body"]
	assert_eq(body["min"].y, 0, "up to the top edge")
	assert_eq(body["max"], Vector2i(grid.width - 1, companion.shrine_door["min"].y), "and the right edge, level with the door")
	for y in range(body["min"].y, body["max"].y + 1):
		for x in range(body["min"].x, body["max"].x + 1):
			assert_true(grid.tile_at(x, y) in ["#", "*", ">"], "no tree stands in the shrine at %d,%d" % [x, y])


func test_the_cone_finding_the_chest_plays_its_scene_once() -> void:
	var game := await _game("wood", IN_THE_WOOD + ["seen:wood_first_deer", "healed:wood:stag", "seen:wood_deer_healed"])
	_stand_on(game, Vector2i(22, 12))
	game.ulun.look.hold = Vector2.DOWN
	await _frames(40)
	assert_false(game.runner.is_playing(), "nothing while he looks away")
	game.ulun.look.hold = Vector2.UP
	await _frames(60)
	assert_eq(game.runner.current_scene, "wood_chest", "he notices it")
	game.runner.skip()
	await _frames(60)
	assert_false(game.runner.is_playing(), "only once")
	assert_false(game.story.has("chest:wood_path"), "opening it is still up to the player")
	await _stop(game)


func test_the_stag_waits_to_be_found_and_then_charges() -> void:
	var game := await _game("wood", IN_THE_WOOD)
	var stag := _deer(game, "stag")
	assert_eq(game.time_of_day, "overcast", "flat light")
	game.ulun.look.hold = Vector2.DOWN
	_stand_on(game, Vector2i(7, 13))
	await _frames(3)
	assert_eq(game.runner.current_scene, "wood_first_deer", "the scene")
	for i in 30:
		game.runner.interact()
		await tree.physics_frame
		if game.runner.state == game.runner.State.EVENT:
			break
	assert_eq(game.runner.state, game.runner.State.EVENT, "it waits")
	assert_true(game.ulun.aim_enabled and not game.ulun.controls_enabled, "Ulun can look but not walk")
	game.ulun.look.hold = Vector2.DOWN
	await _frames(60)
	assert_eq(game.runner.state, game.runner.State.EVENT, "still waiting while the cone is elsewhere")
	game.ulun.look.hold = stag.ground_position() - game.ulun.ground_position()
	await _frames(90)
	assert_true(game.runner.state != game.runner.State.EVENT, "found")
	assert_false(game.ulun.aim_enabled, "back to the scene")
	await _read(game)
	assert_eq(stag.brain.state, stag.Brain.State.WARNING, "it comes for him")
	await _stop(game)


func test_skipping_the_stags_scene_never_hangs() -> void:
	var game := await _game("wood", IN_THE_WOOD)
	_stand_on(game, Vector2i(7, 13))
	await _frames(3)
	game.runner.skip()
	await _frames(5)
	assert_false(game.runner.is_playing(), "over")
	assert_true(_deer(game, "stag").is_awake(), "and the stag is awake")
	await _stop(game)


func test_healing_the_stag_plays_its_scene_once_it_has_bolted() -> void:
	var game := await _game("wood", IN_THE_WOOD + ["seen:wood_first_deer"])
	var stag := _deer(game, "stag")
	_stand_on(game, Vector2i(9, 11))
	await _frames(2)
	_heal(stag)
	await _frames(20)
	assert_true(game.world.is_held(), "Ulun stands and watches")
	assert_true(stag.speed() < 0.1, "it looks at him first")
	await _frames(ceili(ConfigStore.herd.heal_scene_seconds * 60.0))
	assert_eq(game.runner.current_scene, "wood_deer_healed", "then the scene")
	assert_true(stag.speed() > 1.0, "and it is running")
	await _read(game)
	assert_false(game.world.is_held(), "over")
	assert_true(game.story.has("healed:wood:stag"), "healed for good")
	await _stop(game)


func test_a_fall_starts_the_herds_fight_again_with_all_three_poisoned() -> void:
	var game := await _game("wood", IN_THE_WOOD + ["seen:wood_first_deer", "healed:wood:stag"])
	_stand_on(game, Vector2i(26, 13))
	await _frames(3)
	assert_eq(["leader", "second", "third"].map(func(id: String) -> bool: return _deer(game, id).is_awake()), [true, false, false], "only the leader is awake")
	_heal(_deer(game, "leader"))
	_heal(_deer(game, "second"))
	await _frames(3)
	game.ulun.health.take(1)
	game.restart_room()
	await _frames(3)
	assert_eq(game.ulun.ground_position(), Vector2(24.5, 13.5), "back at the edge of the clearing")
	assert_eq(game.ulun.health.hearts, game.ulun.health.max_hearts, "with full hearts")
	assert_eq(tree.get_nodes_in_group("enemies").map(func(deer: Node) -> String: return deer.id), ["leader", "second", "third"], "all three are back, and the stag whose fight was won is not")
	assert_eq(["leader", "second", "third"].map(func(id: String) -> bool: return _deer(game, id).is_awake()), [true, false, false], "only the leader is awake, as at the start")
	assert_false(game.story.has("healed:wood:leader") or game.story.has("healed:wood:second"), "their healing is forgotten")
	for id in ["leader", "second", "third"]:
		game.story.set_flag("healed:wood:" + id)
	game.restart_room()
	await _frames(3)
	assert_eq(tree.get_nodes_in_group("enemies").size(), 0, "a herd that was all healed stays healed")
	await _stop(game)


func test_the_healed_herd_leaves_and_the_camera_shows_the_door() -> void:
	var game := await _game("wood", IN_THE_WOOD + ["seen:wood_first_deer", "healed:wood:stag"])
	_stand_on(game, Vector2i(36, 13))
	var logic: WeakRef = weakref(game.herds.herds[0]["logic"])
	for id in ["third", "leader", "second"]:
		_heal(_deer(game, id))
	Engine.time_scale = 4.0
	for i in 900:
		await tree.physics_frame
		if game.camera.is_looking():
			break
	Engine.time_scale = 1.0
	assert_true(game.camera.is_looking(), "the camera turns to the door")
	assert_false(game.ulun.controls_enabled, "Ulun waits meanwhile")
	await _frames(ceili(ConfigStore.herd.door_look_seconds * 60.0) + 5)
	assert_true(game.ulun.controls_enabled, "then he goes on")
	assert_eq(game.deer_root.get_child_count(), 0, "the herd is gone")
	assert_true(logic.get_ref() == null, "and nothing of it stays in memory")
	game.load_map("wood", "from_river")
	assert_eq(game.deer_root.get_child_count(), 0, "for good")
	await _stop(game)


func test_a_herd_that_leaves_while_ulun_walks_out_does_not_turn_the_camera() -> void:
	var game := await _game("wood", IN_THE_WOOD + ["seen:wood_first_deer", "healed:wood:stag"])
	game._changing_map = true
	game._on_herd_left(game.companion.herds[0])
	assert_false(game.camera.is_looking(), "the camera stays with him")
	game._changing_map = false
	game._refresh_controls()
	assert_true(game.ulun.controls_enabled, "and nothing holds him on the next map")
	await _stop(game)


## Everything a level is made of, as sorted text, to compare two builds of it.
func _made_of(node: Node, out: Array[String] = []) -> Array[String]:
	for child in node.get_children():
		if child.is_queued_for_deletion():
			continue
		var script: Script = child.get_script()
		var at: Vector3 = child.position if child is Node3D else Vector3.ZERO
		out.append("%s %s %s" % [child.get_class(), script.resource_path if script else "", at.snapped(Vector3.ONE * 0.01)])
		_made_of(child, out)
	out.sort()
	return out


## A map that changes while Ulun is on it is swapped for one built in advance.
## It must be the same as a map loaded with the change already made.
func test_a_change_under_ulun_gives_the_same_level_as_loading_it_changed() -> void:
	for row in [["farm", ["seen:farm_nay_intro"], "stairs_open"], ["wood", AT_THE_DOOR.slice(0, -1), "door:wood:eyes"],
			["village", ["has_sword", "ruins_collapsed"], "seen:village_kalnal_after"], ["ruins", ["has_sword"], "ruins_collapsed"]]:
		var map_name: String = row[0]
		var flags: Array = row[1] + ["visited:" + map_name]
		var game := await _game(map_name, flags)
		var ready: Array = game._prepared.values()
		assert_eq(ready.size(), 1, map_name + " has its change built ahead")
		var before: Node = game.level_root
		game.story.set_flag("seen:nothing_to_do_with_exits")
		assert_eq(game.level_root, before, "another flag changes nothing")
		game.story.set_flag(row[2])
		await _frames(2)
		assert_eq(game.level_root, ready[0], map_name + " swaps in the one built ahead")
		var swapped := _made_of(game.level_root)
		await _stop(game)
		game = await _game(map_name, flags + [row[2]])
		assert_eq(swapped, _made_of(game.level_root), map_name + " is the same either way")
		await _stop(game)


func test_leaving_a_map_frees_the_level_built_ahead() -> void:
	var game := await _game("farm", ["visited:farm"])
	var ready: Node = game._prepared.values()[0]
	game.load_map("village")
	await _frames(2)
	assert_false(is_instance_valid(ready), "freed")
	await _stop(game)


func test_the_carving_he_speaks_of_is_lit_as_he_arrives() -> void:
	var game := await _game("ruins@from_farm", [])
	await _frames(30)
	assert_eq(game.runner.current_scene, "ruins_entrance", "he speaks on arriving")
	assert_true(game.level_root.has_node("WallCarving"), "a large serpent on the wall")
	var carving: Node3D = game.level_root.get_node("WallCarving")
	var face := Vector2(carving.position.x, carving.position.z + 0.3)
	assert_true(game.vision.visibility.is_point_visible(face), "inside the cone")
	assert_true(face.distance_to(game.ulun.ground_position()) < ConfigStore.vision.cone_range_tiles, "and in range")
	await _stop(game)


func test_he_speaks_of_the_sun_once_and_only_before_the_sword() -> void:
	var game := await _game("ruins@from_farm", ["seen:ruins_entrance", "seen:ruins_statues"])
	_stand_on(game, Vector2i(27, 6))
	game.ulun.look.hold = Vector2.UP
	await _frames(10)
	assert_eq(game.runner.current_scene, "ruins_sun_seen", "the cone found it")
	await _read(game)
	await _frames(10)
	assert_false(game.runner.is_playing(), "only once")
	await _stop(game)
	game = await _game("ruins@from_farm", ["has_sword", "seen:ruins_entrance", "seen:ruins_statues"])
	_stand_on(game, Vector2i(27, 6))
	game.ulun.look.hold = Vector2.UP
	await _frames(10)
	assert_true(game.runner.current_scene != "ruins_sun_seen", "with the sword it opens the way instead")
	await _stop(game)


func test_the_statues_are_spoken_of_halfway_along_the_hidden_corridor() -> void:
	var companion: RefCounted = Loader.load_map("ruins")["companion"]
	var story := _story(["has_sword", "carving:ruins:27,3", "seen:ruins_entrance"])
	for x in range(27, 31):
		assert_true(Loader.trigger_under(companion, Vector2i(x, 10), story).is_empty(), "silent by the secret door, column %d" % x)
	for row in [10, 11]:
		assert_eq(Loader.trigger_under(companion, Vector2i(16, row), story).get("scene", ""), "ruins_statues_after", "row %d" % row)


func _goal(game: Node) -> String:
	return game.dialog_store.objectives.current_step(game.story)["id"]


func _marks(game: Node) -> Array:
	var router: RefCounted = game.dialog_store.objectives
	return router.marker_points(router.current_step(game.story), game.story, game.level_name, game._companion_of, game._villager_spot)


func test_after_the_well_the_goal_is_to_follow_kalnal_wherever_he_is() -> void:
	var flags := ["has_sword", "ruins_collapsed", "visited:farm", "visited:village", "seen:village_both_done", "seen:village_yalan_legend", "seen:village_kalnal_before"]
	var game := await _game("village@from_well", flags)
	game.runner.play("village_kalnal_after")
	await _read(game)
	assert_eq(_goal(game), "follow_kalnal")
	await _frames(20)
	var kalnal := _kalnal(game)
	assert_eq(_marks(game), [kalnal.ground_position()], "the marker is on him as he walks")
	for i in 1200:
		if _kalnal(game) == null:
			break
		await tree.physics_frame
	assert_eq(_marks(game), [Vector2(37.5, 12.5)], "then on the way he took")
	await _stop(game)
	game = await _game("river@from_village", AFTER_INTRO)
	await _frames(5)
	assert_eq(_goal(game), "follow_kalnal")
	assert_eq(_marks(game), [_kalnal(game).ground_position()], "on him at the river, walking in")
	game.story.set_flag("seen:river_kalnal")
	assert_eq(_goal(game), "take_the_sword_to_siltikalun", "the older goal returns")
	await _stop(game)
