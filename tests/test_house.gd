extends "res://tests/chapter_case.gd"
## The way home and the last image: dusk after the memory, Kalnal and the deer
## at the river, the green rows, Ulun's house, and the sword's eye to the wall.

const Villager := preload("res://scripts/npc/villager.gd")
const DrinkingDeer := preload("res://scripts/props/drinking_deer.gd")
const RestingPlace := preload("res://scripts/props/resting_place.gd")
const House := preload("res://scripts/props/house.gd")
const Companion := preload("res://scripts/level/map_companion.gd")
const Grid := preload("res://scripts/level/level_grid.gd")
const MEMORY := "seen:shrine_first_memory"
const NAY := "seen:village_nay_first_scale"
const YALAN := "seen:village_yalan_first_scale"
const AFTER_MEMORY := IN_THE_SHRINE + ["seen:shrine_scale", MEMORY]
const LAST_NIGHT := AFTER_MEMORY + ["seen:river_kalnal_return", NAY, YALAN]


func _wait_until(condition: Callable, frames: int) -> bool:
	for i in frames:
		if condition.call():
			return true
		await tree.physics_frame
	return condition.call()


func _bed(game: Node) -> Node:
	for node in game.level_root.get_children():
		if node is RestingPlace and node.kind == "bed":
			return node
	return null


func test_dusk_falls_on_every_map_after_the_memory() -> void:
	for row in [["wood", "overcast"], ["river", "morning"], ["village", "morning"], ["farm", "morning"], ["house", "morning"]]:
		var loaded := Loader.load_map(row[0])
		assert_eq(loaded["messages"], [] as Array[String], row[0])
		var companion: RefCounted = loaded["companion"]
		assert_eq(companion.preset_for(_story(IN_THE_SHRINE + ["seen:shrine_scale"])), row[1], row[0] + " before")
		assert_eq(companion.preset_for(_story(AFTER_MEMORY)), "dusk", row[0] + " after")


func test_the_house_is_at_night_only_after_both_talks() -> void:
	var companion: RefCounted = Loader.load_map("house")["companion"]
	assert_eq(companion.preset_for(_story(AFTER_MEMORY + [NAY])), "dusk", "only Ñay")
	assert_eq(companion.preset_for(_story(AFTER_MEMORY + [YALAN])), "dusk", "only Yalan")
	assert_eq(companion.preset_for(_story(AFTER_MEMORY + [YALAN, NAY])), "night", "both")


func test_two_whole_rows_are_green_after_the_memory() -> void:
	var loaded := Loader.load_map("farm")
	assert_eq(loaded["companion"].green_row_cells(loaded["grid"], _story(IN_THE_SHRINE)).size(), 0, "grey before")
	var rows := {}
	for cell in loaded["companion"].green_row_cells(loaded["grid"], _story(AFTER_MEMORY)):
		rows[cell.y] = rows.get(cell.y, 0) + 1
	assert_eq(rows.size(), 2, "two rows")
	for y in rows:
		var grey := 0
		for x in range(21, 40):
			grey += int(loaded["grid"].tile_at(x, y) == "%")
		assert_eq(rows[y], grey, "whole")


func test_nobody_gets_home_without_meeting_kalnal() -> void:
	var loaded := Loader.load_map("river")
	var companion: RefCounted = loaded["companion"]
	var trigger: Dictionary = companion.triggers.filter(func(entry: Dictionary) -> bool: return entry["scene"] == "river_kalnal_return")[0]
	var area := Rect2i(trigger["min"], trigger["max"] - trigger["min"] + Vector2i.ONE)
	var start: Vector2i = companion.arrivals["from_wood"]
	var home: Vector2i = companion.arrivals["from_village"]
	assert_true(_reachable(loaded["grid"], start).has(home), "there is a way")
	assert_false(_reachable(loaded["grid"], start, area.has_point).has(home), "only past him")


func test_the_healed_deer_drink_and_kalnal_sits_by_the_water() -> void:
	var game := await _game("river@from_wood", AFTER_MEMORY)
	var deer: Array = game.map_root.get_children().filter(func(node: Node) -> bool: return node is DrinkingDeer)
	assert_eq(deer.size(), 3, "three of them")
	for each in deer:
		assert_true(each.shown_key().begins_with("healed_"), "healed: " + each.shown_key())
		assert_false(each.is_in_group("enemies"), "nothing to fight")
	var kalnal: Node = game.npc_root.get_children().filter(func(node: Node) -> bool: return "id" in node and node.id == "Kalnal")[0]
	if kalnal.sit_picture() == null:
		assert_false(kalnal.sitting, "no sitting picture yet: he stands on the bank")
		assert_almost(kalnal.head_height(), ConfigStore.npc.height_tiles, 0.001, "not lowered into it")
		assert_almost(kalnal.get_node("Sprite").position.y, 0.0, ConfigStore.npc.bob_height_tiles + 0.01, "feet on the floor")
	else:
		assert_true(kalnal.sitting, "he sits")
	_stand_on(game, Vector2i(15, 10))
	await _frames(3)
	assert_eq(game.runner.current_scene, "river_kalnal_return", "his scene")
	for i in 200:
		if game.runner.state == game.runner.State.EVENT:
			break
		game.runner.interact()
		await tree.physics_frame
	assert_eq(game.runner.state, game.runner.State.EVENT, "he fills the bucket")
	game.runner.skip()
	assert_true(await _wait_until(func() -> bool: return not game.runner.is_playing(), 30), "and skipping doesn't wait for it")
	await _stop(game)
	game = await _game("river@from_wood", IN_THE_SHRINE)
	assert_false(game.map_root.get_children().any(func(node: Node) -> bool: return node is DrinkingDeer), "no deer before")
	await _stop(game)


func _scene_of(map_name: String, id: String, flags: Array) -> String:
	var companion: RefCounted = Loader.load_map(map_name)["companion"]
	var story := _story(flags)
	for npc in companion.npcs:
		if npc["id"] == id:
			var villager := Villager.new()
			villager.scenes = npc["scenes"]
			var scene: String = villager.current_scene(story)
			villager.free()
			return scene
	return ""


func test_a_second_talk_is_one_short_line() -> void:
	for row in [["river", "Kalnal", "river_kalnal_return", "river_kalnal_again"],
			["farm", "Ñay", "village_nay_first_scale", "village_nay_again"],
			["village", "Yalan", "village_yalan_first_scale", "village_yalan_again"]]:
		assert_eq(_scene_of(row[0], row[1], AFTER_MEMORY), row[2], row[1] + " the first time")
		assert_eq(_scene_of(row[0], row[1], AFTER_MEMORY + ["seen:" + row[2]]), row[3], row[1] + " after that")


func test_the_doorstep_leads_in_and_out_again() -> void:
	var game := await _game("farm", AFTER_INTRO)
	_stand_on(game, Vector2i(8, 8))
	assert_true(await _wait_until(func() -> bool: return game.level_name == "house", 60), "in")
	await _frames(20)
	assert_eq(game.time_of_day, "morning")
	assert_false(game.runner.is_playing(), "nothing happens by day")
	_stand_on(game, Vector2i(4, 6))
	assert_true(await _wait_until(func() -> bool: return game.level_name == "farm", 60), "out")
	await _frames(60)
	assert_eq(game.level_name, "farm", "and he stays out")
	await _stop(game)


func _farm_houses(game: Node) -> Array:
	return game.level_root.get_children().filter(func(node: Node) -> bool: return node is House)


func test_nay_has_a_house_at_the_end_of_the_bean_rows() -> void:
	var loaded := Loader.load_map("farm")
	assert_eq(loaded["messages"], [] as Array[String])
	var buildings: Array = loaded["companion"].buildings
	assert_eq(buildings.size(), 2, "Ulun's and hers")
	assert_eq([buildings[1]["min"], buildings[1]["max"], buildings[1]["variant"]], [Vector2i(40, 1), Vector2i(45, 4), 4])
	assert_eq(loaded["grid"].tile_at(40, 5), ".", "no tree before her window")
	for row in [6, 8]:
		for x in range(40, 46):
			assert_eq(loaded["grid"].tile_at(x, row), "=", "some beans stay green")


func test_her_lamp_is_out_in_the_morning_and_lit_after_the_memory() -> void:
	for row in [[AFTER_INTRO, false], [AFTER_MEMORY, true]]:
		var game := await _game("farm", row[0])
		var house: Node = _farm_houses(game)[1]
		var window: MeshInstance3D = house.front_windows[0]
		var pane := window.material_override as StandardMaterial3D
		assert_eq(pane.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED, row[1], "lit" if row[1] else "dark")
		await _stop(game)


func test_a_save_from_where_her_house_stands_opens_at_the_start() -> void:
	var game: Node = load(GAME).instantiate()
	game.level_name = "farm"
	# A bean row before the house was built.
	game.resume = {"map": "farm", "spot": Vector2i(42, 2), "hearts": 3, "flags": AFTER_INTRO}
	for flag in AFTER_INTRO:
		game.story.set_flag(flag)
	tree.root.add_child(game)
	await _frames(3)
	assert_eq(game.level_name, "farm")
	assert_eq(Vector2i(game.ulun.ground_position().floor()), game.grid.start_cell(), "not inside the house")
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func test_a_bad_lamp_flag_list_is_named() -> void:
	var companion: RefCounted = Companion.parse('{"buildings": [{"cells": [[1, 1], [1, 1]], "variant": 4, "lit_when": "x"}]}', Grid.parse("#P."), "x.json")
	assert_true(companion.messages.any(func(line: String) -> bool: return line.contains("the building at") and line.contains("lit_when")), str(companion.messages))


func test_resting_in_the_bed_by_day_only_fills_his_hearts() -> void:
	var game := await _game("house@door", AFTER_INTRO + ["seen:first_rest"])
	var asked := [0]
	game.home_night.start_again = func() -> void: asked[0] += 1
	game.ulun.health.take(1)
	_stand_on(game, Vector2i(2, 2))
	game._use(_bed(game))
	await _frames(ceili((ConfigStore.rest.finish + ConfigStore.rest.stand_seconds + ConfigStore.rest.sit_end) * 60.0) + 10)
	assert_eq(game.ulun.health.hearts, game.ulun.health.max_hearts, "full again")
	assert_false(game.world.is_held(), "and up")
	assert_eq(asked[0], 0, "the chapter goes on")
	await _stop(game)


func test_the_last_image_turns_the_eye_and_starts_the_game_again_once() -> void:
	var game := await _game("house@door", LAST_NIGHT)
	var asked := [0]
	game.home_night.start_again = func() -> void: asked[0] += 1
	assert_eq(game.time_of_day, "night")
	await _frames(3)
	assert_eq(game.runner.current_scene, "house_sword_to_wall", "it begins by itself")
	Engine.time_scale = 4.0
	assert_true(await _wait_until(func() -> bool: return game.vision.target == game.home_night.sword, 200), "the light comes from the sword")
	await _frames(2)
	assert_false(game.ulun.held_sword.visible, "which he has put down")
	var lay := false
	# Each new line, with whether he lay and whether the eye was away by then.
	var said: Array = []
	for i in 1500:
		if asked[0] > 0:
			break
		if game.runner.is_playing() and game.runner.state == game.runner.State.READING:
			var line := [game.runner.current_speaker, game.ulun.lying, game.story.has(game.EYE_AWAY_FLAG)]
			if said.is_empty() or said[-1] != line:
				said.append(line)
		if game.ulun.lying and not game.story.has(game.EYE_AWAY_FLAG):
			lay = true
			assert_false(game.vision.lit_billboard().is_empty(), "he is kept sharp asleep")
			assert_true(game.vision.visibility.is_point_visible(_bed(game).ground_position()), "the light falls across the bed")
			assert_true(game.vision.is_gold(), "gold")
		game.runner.interact()
		await tree.physics_frame
	assert_true(lay, "he lay down")
	assert_eq(said, [["Kalunuyki", false, false], ["Ulun", false, false], ["Kalunuyki", true, false], ["Ulun", false, false], ["Kalunuyki", true, true]], "lying under its watch, up to answer, then asleep while the voice calls")
	assert_true(game.ulun.lying, "the last image is him asleep")
	assert_true(game.story.has(game.EYE_AWAY_FLAG), "the eye is turned away")
	assert_false(game.vision.is_gold(), "the light is pale")
	assert_false(game.vision.visibility.is_point_visible(_bed(game).ground_position()), "and the bed is in the dark")
	assert_false(game.vision.lit_billboard().is_empty(), "with him still sharp in it")
	assert_almost(game._fade.color.a, 1.0, 0.001, "black")
	await _frames(60)
	Engine.time_scale = 1.0
	assert_eq(asked[0], 1, "asked for a new game once")
	assert_false(game._can_open_menu(), "with nothing to press meanwhile")
	await _stop(game)


func test_skipping_the_last_image_ends_the_same_way() -> void:
	for wait in [3, 120]:
		var game := await _game("house@door", LAST_NIGHT)
		var asked := [0]
		game.home_night.start_again = func() -> void: asked[0] += 1
		await _frames(wait)
		game.runner.skip()
		assert_true(await _wait_until(func() -> bool: return not game.runner.is_playing(), 20), "over at once")
		assert_true(game.story.has(game.EYE_AWAY_FLAG), "the eye is turned away")
		assert_true(game.ulun.lying, "he is in bed")
		assert_almost(game.ulun.ground_position().distance_to(Vector2(game.companion.night["bedside"]) + Vector2(0.5, 0.5)), 0.0, 0.3, "at its side")
		await _frames(2)
		assert_true(game.home_night.sword != null and game.home_night.sword._sword.showing_back, "its back to the room")
		assert_false(game.vision.is_gold(), "and the cone pale")
		assert_eq(game.vision.width_share, 1.0, "at its full width")
		Engine.time_scale = 4.0
		assert_true(await _wait_until(func() -> bool: return asked[0] == 1, 200), "and the game starts again")
		Engine.time_scale = 1.0
		await _stop(game)


func test_opening_another_map_puts_everything_back() -> void:
	var game := await _game("house@door", LAST_NIGHT)
	await _frames(120)
	game.runner.stop()
	game.load_map("farm", "from_house")
	await _frames(3)
	assert_eq(game.vision.target, game.ulun, "the light is his again")
	assert_false(game.ulun.lying, "standing")
	assert_true(game.ulun.held_sword.visible, "the sword in his hand")
	assert_almost(game.camera.size, ConfigStore.camera.orthographic_size, 0.001, "the camera as far as ever")
	await _stop(game)


func test_a_new_game_starts_clean() -> void:
	var game := await _game("house@door", LAST_NIGHT)
	await _stop(game)
	game = await _game("", [])
	assert_eq(game.level_name, ConfigStore.level.start_level, "at the start")
	assert_false(game.story.all_flags().any(func(flag: String) -> bool: return flag.begins_with("seen:")), "with nothing remembered")
	await _stop(game)


func test_mistakes_in_the_new_fields_are_named() -> void:
	for row in [
		['{"furniture": [{"at": [1, 2], "kind": "sofa"}]}', "furniture at line 1, column 2"],
		['{"night": {"scene": "a", "stand": [1, 1], "sword": [1, 2], "bedside": [1, 2]}}', "needs a \"scene\", and a bed"],
		['{"drinking_deer": [{"at": [1, 2], "faces": [1, 2]}]}', "drinking deer at line 1, column 2"],
		['{"closer": 9}', "\"closer\" must be"],
	]:
		var companion: RefCounted = Companion.parse(row[0], Grid.parse("P..\n..."), "x.json")
		assert_true(companion.messages.any(func(line: String) -> bool: return line.contains(row[1])), "%s: %s" % [row[1], companion.messages])


## From the well to the new game without opening a chest. The puzzles and
## fights have their own tests, so here their result is just set.
func test_the_whole_chapter_in_one_run() -> void:
	var game := await _game("village@from_well", ["has_sword", "ruins_collapsed", "visited:farm", "visited:village", "seen:farm_nay_intro"])
	var asked := [0]
	game.home_night.start_again = func() -> void: asked[0] += 1
	var way := [
		["village", Vector2i(18, 14), "village_kalnal_after"], ["village", Vector2i(37, 11), ""],
		["river", Vector2i(13, 11), "river_kalnal"], ["river", Vector2i(35, 11), ""],
		["wood", Vector2i(7, 13), "wood_first_deer"], ["wood", "healed:wood:stag", ""],
		["wood", "healed:wood:leader", ""], ["wood", "healed:wood:second", ""], ["wood", "healed:wood:third", ""],
		["wood", Vector2i(47, 11), "shrine_arrival"], ["wood", "door:wood:eyes", ""], ["wood", Vector2i(46, 7), ""],
		["siltikalun", "seen:shrine_guardian_wakes", ""], ["siltikalun", "seen:shrine_guardian_falls", ""],
		["siltikalun", "healed:siltikalun:guardian", ""], ["siltikalun", "seen:shrine_seal_opens", ""],
		["siltikalun", Vector2i(39, 9), "shrine_scale"], ["siltikalun", "", "shrine_scale_taken"], ["siltikalun", "", "shrine_first_memory"],
		["wood", Vector2i(0, 13), ""], ["river", Vector2i(15, 11), "river_kalnal_return"], ["river", Vector2i(0, 10), ""],
		["village", "Yalan", "village_yalan_first_scale"], ["village", Vector2i(1, 11), ""],
		["farm", "Ñay", "village_nay_first_scale"], ["farm", Vector2i(8, 8), ""],
		["house", "", "house_sword_to_wall"],
	]
	for step in way:
		var map: String = step[0]
		if not await _wait_until(func() -> bool: return game.level_name == map and not game._changing_map, 200):
			fail("expected to be on %s for %s, but on %s" % [map, step, game.level_name])
			break
		if step[1] is Vector2i:
			_stand_on(game, step[1])
		elif step[1] in ["Yalan", "Ñay"]:
			game._talk_to(game.npc_root.get_children().filter(func(node: Node) -> bool: return "id" in node and node.id == step[1])[0])
		elif step[1] != "":
			game.story.set_flag(step[1])
		if step[2] != "":
			var scene: String = step[2]
			if not await _wait_until(func() -> bool: return game.runner.current_scene == scene, 900):
				fail("%s did not play; %s is playing on %s" % [scene, game.runner.current_scene, game.level_name])
				break
			game.runner.skip()
			await _wait_until(func() -> bool: return not game.runner.is_playing(), 60)
		await _frames(3)
	assert_true(await _wait_until(func() -> bool: return asked[0] == 1, 600), "a new game")
	assert_false(game.story.all_flags().any(func(flag: String) -> bool: return flag.begins_with("chest:")), "no chest was needed")
	await _stop(game)


func test_lying_down_shows_him_asleep_in_the_bed_with_or_without_the_picture() -> void:
	for path: String in [RestingPlace.ASLEEP, "res://assets/ui/nothing.png"]:
		var bed: StaticBody3D = RestingPlace.new()
		bed.asleep_path = path
		bed.setup(Vector2i.ZERO, "bed", ConfigStore.rest, 1)
		tree.root.add_child(bed)
		var sleeper: Node3D = bed.get_node("Sleeper")
		assert_false(sleeper.visible, "empty until he lies down")
		bed.set_sleeper(true)
		assert_true(sleeper.visible)
		assert_eq(sleeper.has_node("Asleep"), path == RestingPlace.ASLEEP, "the picture, or the stand-in")
		if path == RestingPlace.ASLEEP:
			var card: Dictionary = bed.billboard_card()
			assert_eq(card["center"], (sleeper.get_node("Asleep") as Node3D).global_position, "sharp where he is drawn")
			assert_almost(card["half"].x * 2.0, ConfigStore.rest.sleeper_tiles, 0.001, "as wide as the picture")
		bed.set_sleeper(false)
		assert_false(sleeper.visible, "and empty again")
		assert_eq(bed.billboard_card(), {}, "nothing to keep sharp")
		bed.queue_free()
