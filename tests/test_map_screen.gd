extends "res://tests/test_case.gd"
## The fog mask and what the map screen shows for a story.

const FogLayer := preload("res://scripts/ui/fog_layer.gd")
const MapScreen := preload("res://scripts/ui/map_screen.gd")
const ValleyMap := preload("res://scripts/library/valley_map.gd")
const Terms := preload("res://scripts/dialog/terms.gd")
const StoryFlags := preload("res://scripts/story/story_flags.gd")


func _patch(outline: Array, lines: Array = [], width: float = 0.0) -> Dictionary:
	var points := PackedVector2Array()
	for p in outline:
		points.append(p)
	var line_list: Array[PackedVector2Array] = []
	for line in lines:
		var arr := PackedVector2Array()
		for p in line:
			arr.append(p)
		line_list.append(arr)
	return {"outline": points, "lines": line_list, "line_width": width}


func _valley() -> RefCounted:
	return ValleyMap.parse(FileAccess.get_file_as_string("res://library/valley.json"), "valley.json")


func _terms() -> RefCounted:
	return Terms.parse(FileAccess.get_file_as_string("res://dialog/terms.json"))


func _story(flags: Array) -> RefCounted:
	var story := StoryFlags.new()
	for flag in flags:
		story.set_flag(flag)
	return story


func _screen(flags: Array, current: String = "farm") -> Control:
	var screen := MapScreen.new()
	screen.setup(ConfigStore.menu, _valley(), _story(flags), _terms(), current)
	return screen


func test_mask_is_clear_inside_a_patch_and_fogged_outside() -> void:
	var patches: Array[Dictionary] = [_patch([Vector2(0.25, 0.25), Vector2(0.75, 0.25), Vector2(0.75, 0.75), Vector2(0.25, 0.75)])]
	var mask := FogLayer.build_mask(patches, 40, 20)
	assert_eq(mask.get_pixel(20, 10).r, 1.0, "centre is clear")
	assert_eq(mask.get_pixel(1, 1).r, 0.0, "corner stays fogged")
	assert_eq(mask.get_pixel(38, 10).r, 0.0, "outside the right edge stays fogged")


func test_mask_with_no_patches_is_all_fog() -> void:
	var mask := FogLayer.build_mask([] as Array[Dictionary], 16, 8)
	for y in 8:
		for x in 16:
			assert_eq(mask.get_pixel(x, y).r, 0.0)


func test_mask_clears_along_a_line() -> void:
	var patches: Array[Dictionary] = [_patch([], [[Vector2(0.1, 0.5), Vector2(0.9, 0.5)]], 0.1)]
	var mask := FogLayer.build_mask(patches, 100, 50)
	assert_eq(mask.get_pixel(50, 25).r, 1.0, "on the line")
	assert_eq(mask.get_pixel(50, 2).r, 0.0, "away from the line")


func test_new_game_map_shows_nothing_lifted_and_no_places() -> void:
	var screen := _screen([], "no_such_map")
	assert_eq(screen.lifted.size(), 0, "everything fogged")
	assert_eq(screen.place_names.size(), 0, "no names yet")
	assert_eq(screen.marker_at, Vector2(-1, -1), "no marker on a map with no area")
	screen.free()


func test_the_farm_lifts_after_visiting_and_marks_ulun() -> void:
	var screen := _screen(["visited:farm"])
	assert_eq(screen.lifted, ["farm"] as Array[String])
	assert_true(screen.place_names.has("Ulun's farm"), "the farm is named")
	assert_true(screen.marker_at != Vector2(-1, -1), "Ulun's marker is on the farm")
	screen.free()


func test_the_village_is_named_with_its_dialog_name() -> void:
	var screen := _screen(["visited:farm", "visited:village"], "village")
	assert_true(screen.place_names.has("Sankan"), "Sankan from terms.json")
	screen.free()


func test_the_ruins_get_an_icon_but_no_fog_patch_of_their_own() -> void:
	var screen := _screen(["visited:ruins"], "ruins")
	assert_true(screen.place_names.has("Nilpaumpa"), "the stones are named")
	assert_eq(_valley().clear_patches(_story(["visited:ruins"])).size(), 0, "no patch for the ruins")
	screen.free()


func test_a_missing_picture_falls_back_to_a_plain_rectangle() -> void:
	var valley := ValleyMap.parse('{"picture": "no_such_picture", "areas": []}', "valley.json")
	var screen := MapScreen.new()
	screen.setup(ConfigStore.menu, valley, _story([]), _terms(), "farm")
	assert_true(screen.used_fallback, "plain rectangle")
	screen.free()
