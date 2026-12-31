extends "res://tests/chapter_case.gd"
## The game saves itself at quiet moments and can start again from a save.
## Uses its own file, never the player's save.

const SaveStore := preload("res://scripts/save/save_store.gd")
const Chest := preload("res://scripts/props/chest.gd")
const Resting := preload("res://scripts/props/resting_place.gd")
const FILE := "user://test_save_game.json"

const HERD := ["healed:wood:leader", "healed:wood:second", "healed:wood:third"]
## The story in the grey wood with its first deer healed, before the herd.
const BEFORE_HERD := IN_THE_WOOD + ["visited:wood", "seen:wood_first_deer", "healed:wood:stag", "seen:wood_deer_healed", "seen:wood_chest", "seen:wood_chest_opened"]
const LAST_NIGHT := ["has_sword", "ruins_collapsed", "seen:village_kalnal_after", "seen:shrine_first_memory", "seen:village_yalan_first_scale", "seen:village_nay_first_scale", "visited:farm", "visited:house"]


func _saving(map_name: String, flags: Array) -> Node:
	DirAccess.remove_absolute(FILE)
	# Left behind only if the failed-write test stopped half way.
	DirAccess.remove_absolute(FILE + ".tmp")
	var game := await _game(map_name, flags)
	game.save_store = SaveStore.new(FILE)
	await _settle()
	return game


## A new game scene started from what is on disk, as Continue does.
func _continue() -> Node:
	MessageOverlay.clear_all()
	_saved_fade = ConfigStore.level.map_fade_seconds
	ConfigStore.level.map_fade_seconds = 0.05
	var game: Node = load(GAME).instantiate()
	game.resume = SaveStore.new(FILE).read()
	game.save_store = SaveStore.new(FILE)
	tree.root.add_child(game)
	await _settle()
	return game


## The save is written on a drawn frame, which physics frames don't promise.
func _settle() -> void:
	await _frames(4)
	for i in 2:
		await tree.process_frame


func _save() -> Dictionary:
	return SaveStore.new(FILE).read()


func _cell(game: Node) -> Vector2i:
	return Vector2i(game.ulun.ground_position().floor())


func test_a_map_change_saves_the_new_map_and_entrance() -> void:
	var game := await _saving("village@from_farm", AFTER_INTRO)
	assert_eq(_save().get("map"), "village")
	game.travel("river", "from_village")
	await _frames(30)
	await _settle()
	var save := _save()
	assert_eq(save.get("map"), "river")
	assert_eq(save.get("spot"), game.companion.arrivals["from_village"])
	assert_true("visited:river" in save.get("flags", []), "with the fog lifted")
	await _stop(game)


func test_continue_puts_back_the_map_the_story_and_the_hearts() -> void:
	var game := await _saving("village@from_farm", AFTER_INTRO + ["met:Yalan", "chest:wood_path"])
	game.ulun.health.restore(2)
	game.travel("river", "from_village")
	await _frames(30)
	await _settle()
	var flags: Array = game.story.all_flags()
	await _stop(game)
	game = await _continue()
	assert_eq(game.level_name, "river")
	assert_eq(_cell(game), game.companion.arrivals["from_village"])
	# A lesson may be ticked off meanwhile; everything saved must still be there.
	assert_true(flags.all(game.story.has), "the same story, so the same map, library and names")
	assert_eq(game.ulun.health.max_hearts, ConfigStore.combat.max_hearts + ConfigStore.combat.hearts_per_chest)
	assert_eq(game.ulun.health.hearts, 2)
	assert_true(game.can_attack(), "with the sword")
	await _stop(game)


func test_an_opened_chest_is_saved_and_stays_open() -> void:
	var game := await _saving("wood@from_river", BEFORE_HERD)
	var chest: Node = tree.get_nodes_in_group(Chest.GROUP).filter(func(node: Node) -> bool: return node is Chest)[0]
	_stand_on(game, Vector2i(chest.ground_position().floor()) + Vector2i.LEFT)
	Engine.time_scale = 4.0
	game._open_chest(chest)
	await _frames(80)
	await _settle()
	Engine.time_scale = 1.0
	assert_true("chest:wood_path" in _save().get("flags", []), "written")
	await _stop(game)
	game = await _continue()
	chest = tree.get_nodes_in_group(Chest.GROUP).filter(func(node: Node) -> bool: return node is Chest)[0]
	assert_true(chest.opened, "still open")
	assert_eq(game.ulun.health.max_hearts, ConfigStore.combat.max_hearts + ConfigStore.combat.hearts_per_chest)
	await _stop(game)


func test_resting_saves_full_hearts_and_the_resting_place() -> void:
	var game := await _saving("house@door", AFTER_INTRO + ["seen:first_rest"])
	game.ulun.health.take(1)
	var bed: Node = tree.get_nodes_in_group(Resting.GROUP)[0]
	_stand_on(game, Vector2i(3, 3))
	Engine.time_scale = 4.0
	game._use(bed)
	await _frames(120)
	await _settle()
	Engine.time_scale = 1.0
	var save := _save()
	assert_eq(save.get("spot"), Vector2i(3, 3), "beside the bed")
	assert_eq(save.get("hearts"), game.ulun.health.max_hearts)
	await _stop(game)
	game = await _continue()
	assert_eq(_cell(game), Vector2i(3, 3))
	await _stop(game)


func test_nothing_is_saved_in_the_middle_of_a_scene() -> void:
	var game := await _saving("village@from_farm", AFTER_INTRO)
	assert_true(game.runner.play("village_yalan_after"), "a scene")
	game.story.set_flag("test:during")
	await _settle()
	assert_false("test:during" in _save()["flags"], "not yet")
	await _read(game)
	await _settle()
	assert_true("test:during" in _save()["flags"], "once it is over")
	await _stop(game)


func test_a_fight_not_won_starts_again() -> void:
	var game := await _saving("wood@before_clearing", BEFORE_HERD)
	game.story.set_flag("healed:wood:leader")
	await _settle()
	assert_false("healed:wood:leader" in _save()["flags"])
	await _stop(game)
	game = await _continue()
	assert_false(game.story.has("healed:wood:leader"), "poisoned again")
	assert_eq(game.deer_root.get_child_count(), 3, "all three")
	await _stop(game)


func test_a_fight_won_stays_won() -> void:
	var game := await _saving("wood@before_clearing", BEFORE_HERD + HERD)
	assert_true(HERD.all(func(flag: String) -> bool: return flag in _save()["flags"]))
	await _stop(game)
	game = await _continue()
	assert_eq(game.deer_root.get_child_count(), 0)
	await _stop(game)


func test_the_last_scene_leaves_the_save_from_before_it() -> void:
	var game := await _saving("farm@from_house", LAST_NIGHT)
	var before := FileAccess.get_file_as_string(FILE)
	game.load_map("house", "door")
	await _frames(10)
	await _settle()
	assert_eq(game.runner.current_scene, "house_sword_to_wall")
	game.runner.skip()
	await _frames(10)
	await _settle()
	game.runner.stop()
	game.world.set_held("night", false)
	await _settle()
	assert_eq(FileAccess.get_file_as_string(FILE), before)
	await _stop(game)


func test_fallen_slabs_are_still_there() -> void:
	var game := await _saving("ruins@from_farm", AFTER_INTRO + ["seen:ruins_entrance", "seen:ruins_statues"])
	assert_eq(_save().get("map"), "ruins")
	await _stop(game)
	game = await _continue()
	var slabs := tree.get_nodes_in_group("rubble")
	assert_eq(slabs.size(), game.companion.rubble.size())
	assert_true(slabs.size() > 0, "there are some")
	await _stop(game)


func test_a_test_key_stops_saving() -> void:
	var keys := {"F8": DevKeys.next_part, "F7": DevKeys.toggle_sword, "F6": DevKeys.next_map, "G": DevKeys.toggle_gold}
	for key: String in keys:
		var game := await _saving("village@from_farm", AFTER_INTRO)
		var before := FileAccess.get_file_as_string(FILE)
		keys[key].call()
		await _frames(10)
		await _settle()
		game.story.set_flag("test:after")
		await _settle()
		assert_eq(game.save_store, null, key)
		assert_eq(FileAccess.get_file_as_string(FILE), before, key)
		if DevKeys.gold_preview:
			DevKeys.toggle_gold()
		await _stop(game)


func test_full_hearts_after_a_fall_are_saved() -> void:
	var game := await _saving("village@from_farm", AFTER_INTRO)
	game.ulun.health.take(2)
	game.travel("river", "from_village")
	await _frames(30)
	await _settle()
	assert_true(_save()["hearts"] < game.ulun.health.max_hearts, "saved hurt")
	game.restart_room()
	await _settle()
	assert_eq(_save()["hearts"], game.ulun.health.max_hearts)
	await _stop(game)


func test_continue_keeps_where_he_returns_after_a_fall() -> void:
	var game := await _saving("wood@from_river", BEFORE_HERD)
	var back: Vector2i = game.companion.arrivals["before_clearing"]
	game._return_cell = back
	await _settle()
	await _stop(game)
	game = await _continue()
	game.restart_room()
	assert_eq(_cell(game), back)
	await _stop(game)


func test_a_failed_write_is_tried_again() -> void:
	var wait: float = ConfigStore.level.save_retry_seconds
	ConfigStore.level.save_retry_seconds = 0.05
	var game := await _saving("village@from_farm", AFTER_INTRO)
	# A folder where the second file goes makes every write fail.
	DirAccess.make_dir_absolute(FILE + ".tmp")
	game.story.set_flag("test:late")
	await _settle()
	assert_false("test:late" in _save()["flags"], "could not be written")
	DirAccess.remove_absolute(FILE + ".tmp")
	await tree.create_timer(0.1).timeout
	await _settle()
	assert_true("test:late" in _save()["flags"], "written on the next try")
	ConfigStore.level.save_retry_seconds = wait
	await _stop(game)


func test_a_game_without_a_store_never_writes() -> void:
	DirAccess.remove_absolute(FILE)
	var game := await _game("village@from_farm", AFTER_INTRO)
	game.travel("river", "from_village")
	await _frames(30)
	await _settle()
	assert_false(FileAccess.file_exists(FILE))
	assert_eq(game.save_store, null)
	await _stop(game)


func test_a_saved_spot_in_a_wall_starts_at_the_start() -> void:
	SaveStore.new(FILE).write({"map": "village", "spot": Vector2i(0, 0), "hearts": 9, "flags": AFTER_INTRO})
	var game := await _continue()
	assert_eq(_cell(game), game.grid.start_cell())
	assert_eq(game.ulun.health.hearts, game.ulun.health.max_hearts, "no more than he can have")
	await _stop(game)
