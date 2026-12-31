extends "res://tests/chapter_case.gd"
## Siltikalun in the real game scene: the two-eyed door, the writing, the
## offering room and the watching hall.

const Statue := preload("res://scripts/props/watching_statue.gd")
const DoorPuzzle := preload("res://scripts/story/door_puzzle.gd")
const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
const Chest := preload("res://scripts/props/chest.gd")
const Pose := Statue.Pose

const SEES_BOTH := Vector2i(47, 11)
const BUTTON := Vector2i(48, 12)
const PILLAR := Vector2i(50, 8)
const IN_THE_HALL := IN_THE_SHRINE + ["seen:shrine_inscription"]


func _look(game: Node, direction: Vector2) -> void:
	game.ulun.look.hold = direction.normalized()
	game.ulun.look.direction = direction.normalized()


func _look_at(game: Node, at: Vector2) -> void:
	_look(game, at - game.ulun.ground_position())


func _wait_for_scene(game: Node, frames: int) -> String:
	for i in frames:
		if game.runner.is_playing():
			return game.runner.current_scene
		await tree.physics_frame
	return ""


## The names of the sounds the game plays from now on, in order.
func _hear(game: Node) -> Array:
	var heard := []
	game.child_entered_tree.connect(func(node: Node) -> void:
		if node is AudioStreamPlayer:
			for sound: String in Sounds.NAMES:
				if node.stream == Sounds.stream(sound):
					heard.append(sound))
	return heard


func _statues(game: Node) -> Array:
	return game.shrine_rooms.hall.statues


func _poses(game: Node) -> Array:
	return _statues(game).map(func(statue: Node) -> int: return statue.pose)


func _lower_pillar(game: Node) -> void:
	game.door_puzzle.pillar.lower(0.0)
	game.grid.occupied.erase(PILLAR)


## Places from which the cone could light both eyes, over every spot of every
## cell Ulun can walk to.
func _places_that_see_both(game: Node) -> Array:
	var puzzle: Node = game.door_puzzle
	var out := []
	var visibility: RefCounted = game.vision.visibility
	var space: float = game.ulun.config.body_radius
	for cell in _reachable(game.grid, game.companion.arrivals["from_shrine"]):
		for part in [Vector2(space, space), Vector2(1 - space, space), Vector2(0.5, 0.5), Vector2(space, 1 - space), Vector2(1 - space, 1 - space)]:
			var at: Vector2 = Vector2(cell) + part
			var to: Array = puzzle.eyes.map(func(eye: Node) -> Vector2: return eye.sight_point() - at)
			if to.any(func(way: Vector2) -> bool: return way.length() > visibility.range_tiles) or absf(to[0].angle_to(to[1])) > visibility.half_angle * 2.0:
				continue
			visibility.origin = at
			if puzzle.eyes.all(func(eye: Node) -> bool: return visibility.reaches(eye.sight_point())):
				out.append(at)
	return out


func test_the_pillar_hides_an_eye_and_pushing_it_does_nothing() -> void:
	var game := await _game("wood", AT_THE_DOOR)
	var pillar: Node3D = game.door_puzzle.pillar
	assert_false(game.grid.is_open_floor(PILLAR), "it stands on its cell")
	_stand_on(game, PILLAR + Vector2i.LEFT)
	# Right and down on the screen is along the wall, into it.
	Input.action_press("move_right")
	Input.action_press("move_down")
	await _frames(120)
	Input.action_release("move_right")
	Input.action_release("move_down")
	assert_eq(Vector2(pillar.position.x, pillar.position.z), Vector2(PILLAR) + Vector2(0.5, 0.5), "it hasn't moved")
	game.set_physics_process(false)
	game.vision.set_physics_process(false)
	assert_eq(_places_that_see_both(game), [], "and while it stands, no place shows both eyes")
	await _stop(game)


func test_the_button_lowers_the_pillar_once_and_for_good() -> void:
	var game := await _game("wood", AT_THE_DOOR)
	var heard := _hear(game)
	_stand_on(game, BUTTON)
	await _frames(3)
	assert_true(game.door_puzzle.button.pressed, "pressed")
	assert_true(game.story.has(DoorPuzzle.pillar_flag("wood")), "remembered at once")
	assert_true(game.camera.is_looking() and not game.ulun.controls_enabled, "the view shows the pillar")
	var seconds: float = ConfigStore.camera.look_shake_seconds + ConfigStore.puzzle.pillar_sink_seconds + 2.0
	await _frames(ceili(seconds * 60.0))
	assert_eq(heard.slice(0, 2), ["stone_scrape", "pillar_sink"], "the button, then the pillar (an eye in the light may follow)")
	assert_false(game.door_puzzle.pillar.visible, "gone into the ground")
	assert_true(game.grid.is_open_floor(PILLAR), "its cell is free")
	game.load_map("wood", "from_shrine")
	await _frames(2)
	assert_true(game.door_puzzle.pillar.down and game.door_puzzle.button.pressed, "still down later")
	assert_true(game.grid.is_open_floor(PILLAR), "and still free")
	game.set_physics_process(false)
	game.vision.set_physics_process(false)
	assert_true(Vector2(BUTTON) + Vector2(0.5, 0.5) in _places_that_see_both(game), "from the button both eyes can be lit")
	await _stop(game)


func test_the_door_opens_with_both_eyes_lit_and_leads_in() -> void:
	var game := await _game("wood", AT_THE_DOOR)
	assert_eq(game._exit_overrides.get(Vector2i(46, 7)), "#", "the mouth is shut")
	_lower_pillar(game)
	_stand_on(game, SEES_BOTH)
	_look(game, Vector2.UP)
	var heard := _hear(game)
	assert_eq(await _wait_for_scene(game, 600), "shrine_door_opens", "it opens")
	assert_eq(heard.count("eye_open"), 2, "each eye is heard opening")
	assert_false(heard.has("eye_shut"))
	assert_true(game.story.has("door:wood:eyes"), "for good")
	assert_false(game.story.seen("shrine_door_one_eye"), "with nothing said about one eye")
	await _read(game)
	game.load_map("wood", "from_shrine")
	assert_true(game.door_puzzle.logic == null, "still open after coming back")
	assert_true(game.door_puzzle.eyes.all(func(eye: Node) -> bool: return eye.is_lit), "with both eyes open")
	_stand_on(game, Vector2i(47, 7))
	await _frames(20)
	assert_eq(game.level_name, "siltikalun", "and it leads in")
	await _stop(game)


func test_the_pale_cone_opens_no_eye() -> void:
	var game := await _game("wood", AT_THE_DOOR.filter(func(flag: String) -> bool: return flag != "has_sword"))
	_lower_pillar(game)
	_stand_on(game, SEES_BOTH)
	_look(game, Vector2.UP)
	await _frames(120)
	assert_false(game.vision.is_gold(), "pale")
	assert_eq(game.door_puzzle.logic.progress, [0.0, 0.0] as Array[float], "nothing stirs")
	await _stop(game)


func test_one_eye_shuts_again_and_the_hint_comes_later_only_once() -> void:
	var saved: float = ConfigStore.puzzle.hint_after_seconds
	ConfigStore.puzzle.hint_after_seconds = 1.0
	var game := await _game("wood", AT_THE_DOOR)
	_stand_on(game, Vector2i(44, 9))
	var heard := _hear(game)
	_look_at(game, game.door_puzzle.eyes[0].sight_point())
	await _frames(150) # the sword's light turns gold first
	assert_eq(game.door_puzzle.logic.open.count(true), 1, "one eye is open")
	_look(game, Vector2.DOWN)
	assert_eq(await _wait_for_scene(game, 120), "shrine_door_one_eye", "it closed again")
	assert_eq(heard, ["eye_open", "eye_shut"], "heard opening, then going out")
	await _read(game)
	assert_eq(await _wait_for_scene(game, 200), "shrine_door_hint", "stuck")
	await _read(game)
	assert_eq(await _wait_for_scene(game, 120), "", "only once")
	ConfigStore.puzzle.hint_after_seconds = saved
	await _stop(game)


func test_the_writing_shows_only_in_gold_light_and_its_lines_fill() -> void:
	var game := await _game("siltikalun@from_wood", IN_THE_SHRINE)
	var wall: Node = game.shrine_rooms.writing
	_stand_on(game, Vector2i(9, 33))
	_look(game, Vector2.DOWN)
	await _frames(40)
	assert_eq(wall.shown_share(), 0.0, "nothing while he looks away")
	assert_false(game.runner.is_playing(), "and nothing said")
	_look(game, Vector2(-0.3, -1))
	assert_eq(await _wait_for_scene(game, 120), "shrine_inscription", "he finds it")
	Engine.time_scale = 4.0
	await _read(game)
	Engine.time_scale = 1.0
	assert_true(game.story.seen("shrine_inscription"), "read to the end")
	assert_eq(wall.fill, PackedFloat32Array([1, 1, 0]), "two lines are filled and the third is not")
	game.load_map("siltikalun", "offerings")
	assert_eq(game.shrine_rooms.writing.fill, PackedFloat32Array([1, 1, 0]), "and stay so")
	await _stop(game)


func test_the_writing_can_be_read_again_from_close_by() -> void:
	var game := await _game("siltikalun@from_wood", IN_THE_SHRINE)
	var wall: Node = game.shrine_rooms.writing
	var stand := func(line: int) -> void:
		var spot: Vector2 = wall.line_point(line)
		game.ulun.teleport(Vector3(spot.x, 0.0, spot.y + 0.7))
		_look(game, Vector2.UP)
	game.set_physics_process(false)
	stand.call(0)
	game._update_talk_target()
	assert_true(game.talk_target == null, "not before he has read it once")
	game.set_physics_process(true)
	game.story.set_flag("seen:shrine_inscription")
	await _frames(90)
	for line in 2:
		stand.call(line)
		await _frames(30)
		assert_true(game.talk_target != null, "now he can")
		assert_eq(game.talk_target.prompt, "Read")
		game._use(game.talk_target)
		assert_eq(game.runner.current_scene, "shrine_inscription_again_%d" % (line + 1), "the line he stands at")
		game.runner.interact()
		game.runner.interact()
		assert_false(game.runner.is_playing(), "and only that one")
	game.set_physics_process(false)
	stand.call(2)
	game._update_talk_target()
	assert_true(game.talk_target != null and game.talk_target.scene == "shrine_inscription_scratched", "the scratched line can be read from close by too")
	game._use(game.talk_target)
	assert_eq(game.runner.current_scene, "shrine_inscription_scratched")
	await _frames(ceili(ConfigStore.puzzle.writing_fill_seconds * 60.0) + 10)
	assert_eq(wall.fill[2], 1.0, "and its eye fills")
	await _read(game)
	stand.call(2)
	game._update_talk_target()
	assert_true(game.talk_target != null and game.talk_target.scene == "shrine_inscription_again_3", "and then to read again")
	await _stop(game)


func test_reading_again_only_repeats_words_from_the_first_time() -> void:
	var lines := func(id: String) -> Array:
		return Dialog.scene(id)["items"].filter(func(item: Dictionary) -> bool: return item["type"] == "line").map(func(item: Dictionary) -> Array: return [item["speaker"], item["text"]])
	var first: Array = lines.call("shrine_inscription") + lines.call("shrine_inscription_scratched")
	for number in [1, 2, 3]:
		var again: Array = lines.call("shrine_inscription_again_%d" % number)
		assert_eq(again.size(), 1, "one line")
		assert_true(first.has(again[0]), str(again))


func test_a_bubble_is_not_drawn_before_it_is_over_the_speaker() -> void:
	var game := await _game("siltikalun@from_wood", IN_THE_HALL)
	var box: Control = game.dialog_box
	game.runner.play("shrine_inscription_again_1")
	assert_true(box.visible)
	assert_eq(box.modulate.a, 0.0, "not at once")
	for i in 5:
		await tree.process_frame
		assert_true(box.modulate.a == 0.0 or box._anchor != Vector2.INF, "only once it knows where")
	assert_eq(box.modulate.a, 1.0, "a moment later")
	await _stop(game)


func test_the_pale_cone_shows_no_writing() -> void:
	var game := await _game("siltikalun@from_wood", ["visited:siltikalun"])
	_stand_on(game, Vector2i(9, 33))
	_look(game, Vector2.UP)
	await _frames(60)
	assert_eq(game.shrine_rooms.writing.shown_share(), 0.0, "plain stone")
	assert_false(game.runner.is_playing(), "nothing said")
	game.story.set_flag("seen:shrine_inscription")
	var spot: Vector2 = game.shrine_rooms.writing.line_point(2)
	game.set_physics_process(false)
	game.ulun.teleport(Vector3(spot.x, 0.0, spot.y + 0.7))
	_look(game, Vector2.UP)
	game._update_talk_target()
	assert_true(game.talk_target == null, "and nothing to read without the gold light")
	await _stop(game)


func test_the_scratched_line_needs_the_cone_held_on_it_and_speaks_once() -> void:
	var game := await _game("siltikalun@from_wood", IN_THE_HALL)
	var spot: Vector2 = game.shrine_rooms.writing.line_point(2)
	_stand_on(game, Vector2i(10, 33))
	_look(game, Vector2.DOWN)
	await _frames(90)
	for i in 4:
		_look_at(game, spot)
		await _frames(20)
		_look(game, Vector2.DOWN)
		await _frames(60)
	assert_false(game.runner.is_playing(), "glances do nothing")
	assert_eq(game.shrine_rooms.writing.fill[2], 0.0, "and the eye has gone dark again")
	# Well off the line still counts.
	var way: Vector2 = spot - game.ulun.ground_position()
	_look(game, way.rotated(deg_to_rad(25.0)))
	await _frames(40)
	var glow: float = game.shrine_rooms.writing.fill[2]
	assert_true(glow > 0.4 and glow < 1.0, "the eye glows as it fills: %s" % glow)
	_look(game, way.rotated(deg_to_rad(40.0)))
	await _frames(20)
	assert_false(game.runner.is_playing(), "not yet")
	assert_true(game.shrine_rooms.writing.fill[2] > 0.4, "looking away loses it slowly")
	_look(game, way.rotated(deg_to_rad(25.0)))
	await _frames(40)
	assert_eq(game.runner.current_scene, "shrine_inscription_scratched", "less than a whole hold more")
	await _read(game)
	_look_at(game, spot)
	assert_eq(await _wait_for_scene(game, 150), "", "once")
	await _stop(game)


func test_each_offering_has_its_scene_in_any_order() -> void:
	var game := await _game("siltikalun@offerings", IN_THE_HALL)
	var spots: Array = tree.get_nodes_in_group(Chest.GROUP).filter(func(node: Node) -> bool: return node.name.begins_with("ExamineSpot") or "kind" in node and node.kind in ["toys", "struggle", "drawings"])
	assert_eq(spots.size(), 3, "three things to look at")
	spots.reverse()
	var reachable := _reachable(game.grid, game.companion.arrivals["offerings"])
	for spot in spots:
		var cell := Vector2i(spot.ground_position().floor())
		var beside: Array = [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT].map(func(step: Vector2i) -> Vector2i: return cell + step).filter(func(at: Vector2i) -> bool: return reachable.has(at))
		assert_false(beside.is_empty(), "%s can be reached" % spot.kind)
		_stand_on(game, beside[0])
		_look_at(game, spot.ground_position())
		await _frames(5)
		game._use(spot)
		assert_eq(game.runner.current_scene, spot.scene, spot.kind)
		await _read(game)
	await _stop(game)


func test_the_way_through_the_offering_room_passes_the_drawings_last() -> void:
	var loaded := Loader.load_map("siltikalun")
	var grid: RefCounted = loaded["grid"]
	var companion: RefCounted = loaded["companion"]
	var from := _steps_from(grid, companion.arrivals["offerings"])
	var spots := {}
	for entry in companion.examine:
		spots[entry["kind"]] = [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT].map(func(step: Vector2i) -> int: return from.get(entry["cell"] + step, 9999)).min()
	assert_true(spots["toys"] < spots["drawings"] and spots["struggle"] < spots["drawings"], "steps from the way in: %s" % spots)


func _steps_from(grid: RefCounted, start: Vector2i) -> Dictionary:
	var steps := {start: 0}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if not steps.has(cell + step) and grid.is_open_floor(cell + step):
				steps[cell + step] = steps[cell] + 1
				queue.append(cell + step)
	return steps


func test_every_room_can_be_reached_without_the_niche() -> void:
	var loaded := Loader.load_map("siltikalun")
	var companion: RefCounted = loaded["companion"]
	var all := _reachable(loaded["grid"], companion.arrivals["from_wood"])
	for arrival in companion.arrivals:
		assert_true(all.has(companion.arrivals[arrival]), arrival)
	assert_true(all.has(companion.resting_places[0]["cell"] + Vector2i.DOWN), "the bench")
	assert_false(all.has(companion.chests[0]["cell"] + Vector2i.DOWN), "the niche is closed")


func test_heads_rise_behind_him_and_he_sees_it_when_he_looks() -> void:
	var game := await _game("siltikalun@watching_hall", IN_THE_HALL)
	assert_true(_poses(game).all(func(pose: int) -> bool: return pose == Pose.BOWED), "all bowed")
	_stand_on(game, Vector2i(35, 22))
	_look(game, Vector2.RIGHT)
	await _frames(60)
	assert_false(game.runner.is_playing(), "he hasn't seen it")
	for statue in _statues(game):
		var seen: bool = game.shrine_rooms._is_seen(statue)
		assert_eq(statue.pose, Pose.BOWED if seen else Pose.RAISED, "at %s" % statue.ground_position())
		if not seen:
			var right: float = (game.ulun.ground_position() - statue.ground_position()).dot(game.shrine_rooms._screen_right())
			assert_eq(statue.flipped, right < 0.0, "it looks at the sword")
	_look(game, Vector2.LEFT)
	assert_eq(await _wait_for_scene(game, 60), "shrine_watching_hall_1", "they moved")
	await _read(game)
	await _stop(game)


func test_a_statue_half_in_the_cone_counts_as_seen() -> void:
	var game := await _game("siltikalun@watching_hall", IN_THE_HALL)
	_stand_on(game, Vector2i(34, 22))
	var statue: Node = _statues(game)[3]
	# The cone's edge passes between its middle and its side.
	var to: Vector2 = statue.ground_position() - game.ulun.ground_position()
	var found := false
	for degrees in range(0, 180):
		_look(game, to.rotated(deg_to_rad(degrees)))
		await _frames(1)
		game.vision.refresh()
		if not game.vision.visibility.is_point_visible(statue.ground_position()):
			found = game.shrine_rooms._is_seen(statue)
			break
	assert_true(found, "its side is still in the light")
	await _stop(game)


func test_walking_through_without_looking_back_plays_only_the_second_scene() -> void:
	var game := await _game("siltikalun@watching_hall", IN_THE_HALL)
	_stand_on(game, Vector2i(35, 22))
	_look(game, Vector2.RIGHT)
	await _frames(30)
	_stand_on(game, Vector2i(43, 22))
	await _frames(3)
	assert_false(game.ulun.controls_enabled, "he stops")
	game.ulun.look.hold = Vector2.ZERO
	assert_eq(await _wait_for_scene(game, 400), "shrine_watching_hall_2", "he turns round")
	assert_true(game.ulun.look.direction.x < -0.8, "looking back")
	assert_true(_poses(game).all(func(pose: int) -> bool: return pose == Pose.LIFTED), "every blade is up: %s" % [_poses(game)])
	assert_eq(game.ulun.health.hearts, game.ulun.health.max_hearts, "and nobody touches him")
	await _read(game)
	await _frames(2)
	assert_true(game.ulun.controls_enabled, "he goes on")
	_stand_on(game, Vector2i(35, 22))
	assert_eq(await _wait_for_scene(game, 90), "", "the first scene is left out from now on")
	assert_false(game.story.seen("shrine_watching_hall_1"))
	game.load_map("siltikalun", "watching_hall")
	assert_true(_poses(game).all(func(pose: int) -> bool: return pose == Pose.LIFTED), "the blades stay up")
	await _stop(game)


func test_the_sword_on_the_altar_brightens_under_the_cone_and_goes_dark_again() -> void:
	var game := await _game("ruins", ["seen:ruins_sword_wakes"])
	var altar: Node = game.get_tree().get_nodes_in_group("dark_pictures").filter(func(node: Node) -> bool: return "id" in node and node.id == "Altar")[0]
	var at: Vector2 = altar.ground_position()
	# A small lamp, so two steps away is already far from it.
	game.carried_light.omni_range = 2.0
	game.ulun.teleport(Vector3(at.x - 2.0, 0.0, at.y))
	_look(game, Vector2.RIGHT)
	await _frames(60)
	assert_true(altar.brightness() >= ConfigStore.vision.dark_picture_seen - 0.001, "clear in the cone: %s" % altar.brightness())
	_look(game, Vector2.LEFT)
	await _frames(2)
	assert_true(altar.brightness() > 0.3, "it fades, not jumps")
	await _frames(60)
	assert_true(altar.brightness() < 0.2, "dark with the cone gone: %s" % altar.brightness())
	game.carried_light.visible = false
	# The light on pictures is set in _process, which physics frames can outrun.
	await tree.process_frame
	await tree.process_frame
	assert_eq(altar.brightness(), 1.0, "as drawn outside a dark room")
	await _stop(game)


func test_statues_out_of_the_light_are_dark() -> void:
	var game := await _game("siltikalun@from_wood", IN_THE_HALL)
	await _frames(90)
	assert_true(_statues(game).all(func(statue: Node) -> bool: return statue.brightness() < 0.15), "not seen from another room")
	await _stop(game)


func test_the_carving_behind_him_opens_the_niche_with_the_chest() -> void:
	var game := await _game("siltikalun@watching_hall", IN_THE_HALL + ["seen:shrine_watching_hall_1", "seen:shrine_watching_hall_2"])
	var chest: Node = tree.get_nodes_in_group(Chest.GROUP).filter(func(node: Node) -> bool: return node is Chest)[0]
	assert_false(chest.can_use(), "hidden")
	var carving: Node = tree.get_nodes_in_group("carvings").filter(func(node: Node) -> bool: return game.level_root.is_ancestor_of(node))[0]
	# Wherever he turned round, the carving is just outside the cone.
	for y in range(20, 25):
		_stand_on(game, Vector2i(43, y))
		var from: Vector2 = game.ulun.ground_position()
		var back := Vector2(game.companion.watching_hall["back"]) + Vector2(0.5, 0.5) - from
		var turn: float = absf(rad_to_deg(back.angle_to(carving.sight_point() - from)))
		var edge: float = rad_to_deg(game.vision.visibility.half_angle)
		assert_true(turn > edge + 1.0 and turn < edge + 25.0, "a small turn more shows it from line %d: %.0f degrees" % [y + 1, turn])
	_stand_on(game, Vector2i(43, 22))
	_look_at(game, carving.sight_point())
	for i in 300:
		await tree.physics_frame
		if chest.can_use():
			break
	assert_true(chest.can_use(), "the niche is open")
	assert_true(carving.walls.all(func(wall: Node) -> bool: return wall.is_open), "with nothing in the way")
	assert_true(_reachable(game.grid, Vector2i(43, 22)).has(Vector2i(39, 18)), "from the hall")
	var before: int = game.ulun.health.max_hearts
	game._use(chest)
	await _frames(240)
	assert_true(game.story.has("chest:shrine_niche"), "opened")
	assert_true(game.ulun.health.max_hearts > before, "with its heart")
	await _stop(game)
