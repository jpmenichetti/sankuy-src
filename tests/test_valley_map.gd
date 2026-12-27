extends "res://tests/test_case.gd"
## The valley map's areas: what is clear, which icons show, which area holds a
## game map, and the messages for mistakes.

const Valley := preload("res://scripts/library/valley_map.gd")
const StoryFlags := preload("res://scripts/story/story_flags.gd")


func _real() -> RefCounted:
	return Valley.parse(FileAccess.get_file_as_string("res://library/valley.json"), "valley.json")


func _story(flags: Array) -> RefCounted:
	var story := StoryFlags.new()
	for flag in flags:
		story.set_flag(flag)
	return story


func test_the_real_file_is_clean_and_has_the_planned_areas() -> void:
	var map := _real()
	assert_eq(map.errors, [], "no problems")
	assert_eq(map.picture, "valley_map", "the picture")
	for id in ["farm", "village", "ruins", "hills", "streams", "river", "grey_wood", "siltikalun"]:
		assert_false(map.area(id).is_empty(), "area %s exists" % id)


func test_with_only_the_farm_visited_only_the_farm_is_lifted() -> void:
	var map := _real()
	assert_eq(map.lifted_ids(_story(["visited:farm"])), ["farm"], "just the farm")
	assert_eq(map.lifted_ids(_story([])), [], "a story with nothing visited lifts nothing")


func test_the_village_lifts_after_it_is_visited_and_the_hills_and_streams_do_not() -> void:
	var map := _real()
	var lifted = map.lifted_ids(_story(["visited:farm", "visited:village", "visited:ruins", "has_sword"]))
	assert_eq(lifted, ["farm", "village", "ruins"], "farm, village and ruins")
	assert_false("hills" in lifted or "streams" in lifted, "hills and streams stay fogged")


func test_the_first_scale_lifts_the_hills_and_the_streams_together() -> void:
	var map := _real()
	var lifted = map.lifted_ids(_story(["seen:shrine_scale"]))
	assert_eq(lifted, ["hills", "streams"], "the hills and the three streams")
	assert_eq(map.area("streams")["lines"].size(), 3, "three streams")


func test_the_river_the_wood_and_the_shrine_each_lift_on_their_own_visit() -> void:
	var map := _real()
	var visited: Array = []
	var expected: Array = []
	for place in [["river", "river"], ["wood", "grey_wood"], ["siltikalun", "siltikalun"]]:
		assert_eq(map.lifted_ids(_story(visited)), expected, "before %s" % place[0])
		visited.append("visited:" + place[0])
		expected.append(place[1])
		assert_eq(map.lifted_ids(_story(visited)), expected, "after %s" % place[0])
		var area: Dictionary = map.area_for_map(place[0])
		assert_eq(area["id"], place[1], "%s is in its area" % place[0])
		assert_true(Geometry2D.is_point_in_polygon(area["marker"], PackedVector2Array(area["outline"])), "the marker is inside it")


func test_the_ruins_have_no_fog_patch_of_their_own() -> void:
	var map := _real()
	var patches = map.clear_patches(_story(["visited:farm", "visited:ruins"]))
	assert_eq(patches.map(func(p: Dictionary) -> String: return p["id"]), ["farm"], "only the farm clears fog")


func test_game_maps_resolve_to_their_areas_and_a_test_map_has_none() -> void:
	var map := _real()
	assert_eq(map.area_for_map("farm")["id"], "farm", "farm")
	assert_eq(map.area_for_map("village")["id"], "village", "village")
	assert_eq(map.area_for_map("ruins")["id"], "ruins", "ruins")
	assert_true(map.area_for_map("test_clearing").is_empty(), "no area for a test map")
	assert_true(map.area_for_map("ruins")["marker"] is Vector2, "the ruins have a marker spot")


func test_siltikalun_shows_faint_when_named_and_full_when_visited() -> void:
	var map := _real()
	var none = map.places(_story(["visited:farm"]))
	assert_false(none.any(func(p: Dictionary) -> bool: return p["term"] == "Siltikalun"), "not shown before it is named")
	for flag in ["seen:village_yalan_legend", "seen:ruins_call_to_shrine"]:
		var named = map.places(_story([flag])).filter(func(p: Dictionary) -> bool: return p["term"] == "Siltikalun")
		assert_eq(named.size(), 1, "%s names it" % flag)
		assert_false(named[0]["visited"], "faint, not visited")
	var visited = map.places(_story(["visited:siltikalun"])).filter(func(p: Dictionary) -> bool: return p["term"] == "Siltikalun")
	assert_true(visited[0]["visited"], "visited once its fog lifts")


func test_the_farm_and_the_village_have_their_own_labels() -> void:
	var map := _real()
	var shown = map.places(_story(["visited:farm", "visited:village", "visited:ruins"]))
	assert_true(shown.any(func(p: Dictionary) -> bool: return p["label"] == "Ulun's farm"), "the farm label")
	assert_true(shown.any(func(p: Dictionary) -> bool: return p["term"] == "Sankan"), "the village is Sankan")
	assert_true(shown.any(func(p: Dictionary) -> bool: return p["term"] == "Nilpaumpa"), "the ruins icon")


func test_a_damaged_file_reports_problems_and_keeps_the_good_areas() -> void:
	var text := '{"areas": [{"id": "ok", "lifts_when": ["a"], "outline": [[0,0],[1,0],[1,1]]}, {"id": "thin", "outline": [[0,0],[1,1]]}, {"id": "off", "outline": [[0,0],[2,0],[1,1]]}, {"id": "ok"}, {"name": "no id"}, {"id": "odd", "color": "red"}]}'
	var map := Valley.parse(text, "valley.json")
	var joined := "\n".join(map.errors)
	assert_true(joined.contains("area \"thin\": an outline needs at least 3 points"), "short outline: " + joined)
	assert_true(joined.contains("area \"off\""), "point outside the picture")
	assert_true(joined.contains("\"ok\" is listed twice"), "duplicate id")
	assert_true(joined.contains("every area needs an \"id\""), "missing id")
	assert_true(joined.contains("unknown field \"color\""), "unknown field")
	assert_false(map.area("ok").is_empty(), "the good area stays")


func test_text_that_is_not_json_is_reported() -> void:
	var map := Valley.parse("{ nope", "valley.json")
	assert_true("\n".join(map.errors).contains("valley.json: not valid JSON"), "invalid JSON")
	assert_eq(map.areas.size(), 0, "no areas")
