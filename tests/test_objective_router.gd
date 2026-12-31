extends "res://tests/test_case.gd"
## The objective steps: which one is current, which targets are live and where
## the marker goes, including the way out of a map toward another one.

const Router := preload("res://scripts/story/objective_router.gd")
const StoryFlags := preload("res://scripts/story/story_flags.gd")
const MapLoader := preload("res://scripts/level/map_loader.gd")


func _real() -> RefCounted:
	var text := FileAccess.get_file_as_string("res://dialog/objectives.json")
	var terms: RefCounted = Dialog.terms
	return Router.parse(text, "objectives.json", terms)


func _companion_of(name: String) -> Variant:
	return MapLoader.load_map(name)["companion"] if MapLoader.exists(name) else null


func _story(flags: Array) -> RefCounted:
	var story := StoryFlags.new()
	for flag in flags:
		story.set_flag(flag)
	return story


func _points(router: RefCounted, flags: Array, map_name: String) -> Array[Vector2]:
	var story := _story(flags)
	return router.marker_points(router.current_step(story), story, map_name, _companion_of)


func test_the_real_file_is_clean_and_has_the_twelve_steps() -> void:
	var router := _real()
	assert_eq(router.errors, [] as Array[String], "no problems")
	assert_eq(router.steps.size(), 12, "twelve steps")


func test_inside_the_shrine_the_goal_has_no_marker() -> void:
	var router := _real()
	var flags := ["seen:farm_nay_intro", "seen:village_kalnal_after", "seen:river_kalnal", "visited:siltikalun"]
	assert_eq(router.current_step(_story(flags))["id"], "find_the_scale", "the goal")
	for map_name in ["siltikalun", "wood"]:
		assert_eq(_points(router, flags, map_name).size(), 0, "he finds his own way in " + map_name)


func test_the_game_starts_with_talking_to_nay_and_she_is_the_marker() -> void:
	var router := _real()
	var story := _story([])
	assert_eq(router.current_step(story)["id"], "talk_to_nay", "first step")
	var points := _points(router, [], "farm")
	assert_eq(points.size(), 1, "one marker")
	var nay: Vector2i = _companion_of("farm").npcs[0]["cell"]
	assert_eq(points[0], Vector2(nay.x + 0.5, nay.y + 0.5), "on Ñay")


func test_after_nay_the_marker_is_the_village_exit_and_then_each_villager_until_talked_to() -> void:
	var router := _real()
	var on_farm := _points(router, ["seen:farm_nay_intro"], "farm")
	assert_eq(on_farm.size(), 1, "both villagers are through the same exit: one marker")
	var exit_cell: Vector2i = _companion_of("farm").exits.filter(func(entry: Dictionary) -> bool: return entry["to"] == "village")[0]["cells"][0]
	assert_true(on_farm[0].distance_to(Vector2(exit_cell.x + 0.5, exit_cell.y + 0.5)) < 3.0, "on the village exit")
	assert_eq(_points(router, ["seen:farm_nay_intro"], "village").size(), 2, "in the village, Yalan and Kalnal")
	assert_eq(_points(router, ["seen:farm_nay_intro", "seen:village_yalan_legend"], "village").size(), 1, "only Kalnal is left")


func test_a_closed_exit_is_not_chosen_and_collapse_leaves_no_marker() -> void:
	var router := _real()
	var all_three := ["seen:farm_nay_intro", "seen:village_yalan_legend", "seen:village_kalnal_before"]
	assert_eq(router.current_step(_story(all_three))["id"], "check_the_stones", "the stones")
	assert_eq(_points(router, all_three, "village").size(), 1, "from the village the farm exit leads there")
	var story := _story(all_three)
	# The stairs exit is hidden until stairs_open, so no way toward the ruins yet.
	assert_true(router.exit_toward("village", "ruins", story, _companion_of).is_empty(), "no way to the ruins yet")
	story.set_flag("stairs_open")
	assert_eq(router.current_step(story)["id"], "go_down_the_stairs", "the stairs step")
	assert_false(router.exit_toward("village", "ruins", story, _companion_of).is_empty(), "now there is one")
	assert_eq(_points(router, all_three + ["stairs_open"], "farm").size(), 1, "the stairs themselves")
	var collapsed := all_three + ["stairs_open", "visited:ruins", "ruins_collapsed"]
	assert_eq(router.current_step(_story(collapsed))["id"], "find_another_way_out", "another way out")
	assert_eq(_points(router, collapsed, "ruins").size(), 0, "no marker, the text stays")


func test_in_the_ruins_the_altar_is_marked_after_the_statues_scene() -> void:
	var router := _real()
	var flags := ["stairs_open", "visited:ruins", "seen:farm_nay_intro"]
	assert_eq(router.current_step(_story(flags))["id"], "look_around_the_ruins", "look around")
	assert_eq(_points(router, flags, "ruins").size(), 0, "nothing marked at first")
	assert_eq(_points(router, flags + ["seen:ruins_statues"], "ruins").size(), 1, "then the altar")
	assert_eq(_points(router, flags + ["seen:ruins_statues", "has_sword"], "ruins").size(), 0, "not once the sword is drawn")


func test_the_last_step_leads_from_the_farm_to_the_river_and_the_wood() -> void:
	var router := _real()
	var flags := ["seen:farm_nay_intro", "ruins_collapsed", "seen:village_kalnal_after"]
	assert_eq(router.current_step(_story(flags))["id"], "follow_kalnal", "first he follows Kalnal")
	assert_eq(router.current_step(_story(flags + ["seen:river_kalnal"]))["id"], "take_the_sword_to_siltikalun", "then on")
	for seen in [[], ["seen:river_kalnal"]]:
		for way in [["farm", "village"], ["village", "river"]]:
			var gate: Dictionary = _companion_of(way[0]).exits.filter(func(e: Dictionary) -> bool: return e["to"] == way[1])[0]
			assert_eq(_points(router, flags + seen, way[0]), [Vector2(router._exit_cell(gate)) + Vector2(0.5, 0.5)], "%s points to %s" % way)
	assert_eq(_points(router, flags, "river"), [Vector2(16.5, 9.5)], "first Kalnal")
	assert_eq(_points(router, flags + ["seen:river_kalnal"], "river"), [Vector2(35.5, 11.5)], "then the way into the wood")


func test_later_steps_win_and_a_missing_file_gives_no_step() -> void:
	var router := Router.parse('{"steps": [{"id": "a", "text": "A"}, {"id": "b", "when": ["x"], "text": "B"}]}')
	assert_eq(router.current_step(_story([]))["id"], "a", "a")
	assert_eq(router.current_step(_story(["x"]))["id"], "b", "b wins once x is set")
	assert_true(Router.parse('{"steps": []}').current_step(_story([])).is_empty(), "empty")


func test_bad_entries_are_reported_by_file_and_step() -> void:
	var router := Router.parse('{"steps": [{"id": "a", "text": "Go {Nobody}", "targets": [{"map": "m"}]}, {"text": "x"}]}', "o.json", Dialog.terms)
	var text := "\n".join(router.errors)
	assert_true(text.contains("{Nobody}"), text)
	assert_true(text.contains("step \"a\": a target needs"), text)
	assert_true(text.contains("needs an \"id\""), text)
	assert_true("\n".join(Router.parse("{").errors).contains("not valid JSON"), "bad JSON")
