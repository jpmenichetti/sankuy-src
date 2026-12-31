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


const EVERYTHING := ["visited:farm", "visited:village", "visited:river", "visited:wood", "visited:siltikalun", "visited:ruins", "seen:shrine_scale"]
const BEFORE_THE_VISION := ["visited:farm", "visited:village", "visited:river", "visited:wood", "visited:siltikalun"]
## The painted hills, traced on the map picture, in its pixels (1536 x 1024).
const PAINTED_HILLS: Array[Vector2] = [Vector2(0, 500), Vector2(110, 355), Vector2(330, 270), Vector2(600, 230), Vector2(850, 305), Vector2(1015, 428),
	Vector2(1000, 436), Vector2(900, 418), Vector2(780, 383), Vector2(650, 363), Vector2(520, 340), Vector2(400, 345), Vector2(300, 372), Vector2(220, 395),
	Vector2(170, 438), Vector2(118, 500), Vector2(108, 560), Vector2(104, 640), Vector2(120, 690), Vector2(180, 730), Vector2(260, 758), Vector2(400, 768),
	Vector2(520, 743), Vector2(640, 728), Vector2(760, 722), Vector2(880, 688), Vector2(960, 645), Vector2(1008, 640),
	Vector2(1000, 668), Vector2(860, 760), Vector2(640, 855), Vector2(520, 895), Vector2(260, 848), Vector2(60, 790), Vector2(0, 760)]


func _mask(flags: Array) -> Image:
	return FogLayer.build_mask(_valley().clear_patches(_story(flags)), 768, 512)


## True at a spot of the map picture (in its pixels) the clouds leave open.
func _open(mask: Image, spot: Vector2) -> bool:
	return mask.get_pixelv(Vector2i(spot * 0.5).clamp(Vector2i.ZERO, mask.get_size() - Vector2i.ONE)).r > 0.5


func _streams() -> Array:
	return _valley().area("streams")["lines"]


func test_before_the_vision_no_hill_or_stream_is_uncovered() -> void:
	var mask := _mask(BEFORE_THE_VISION)
	var hills := PackedVector2Array(PAINTED_HILLS)
	var shown := 0
	for y in range(0, 1024, 4):
		for x in range(0, 1536, 4):
			if Geometry2D.is_point_in_polygon(Vector2(x, y), hills) and _open(mask, Vector2(x, y)):
				shown += 1
	assert_eq(shown, 0, "spots of the hills in the open")
	for line in _streams():
		# The last stretch is where the stream pours into the river he has seen.
		for i in line.size() - 2:
			for step in 20:
				var spot: Vector2 = line[i].lerp(line[i + 1], step / 20.0) * Vector2(1536, 1024)
				assert_false(_open(mask, spot), "stream at %s" % spot)


func test_open_neighbours_join_without_a_strip() -> void:
	var mask := _mask(BEFORE_THE_VISION)
	for spot in [Vector2(540, 560), Vector2(1030, 550), Vector2(1165, 600)]:
		for dy in [-40, 0, 40]:
			assert_true(_open(mask, spot + Vector2(0, dy)), "open at %s" % (spot + Vector2(0, dy)))


func test_after_the_vision_the_streams_stay_whole() -> void:
	var mask := _mask(EVERYTHING)
	var reach: float = ConfigStore.menu.cloud_ragged * 1536.0
	for line in _streams():
		for i in line.size() - 1:
			for step in 10:
				var spot: Vector2 = line[i].lerp(line[i + 1], step / 10.0) * Vector2(1536, 1024)
				for side in [Vector2.ZERO, Vector2(reach, 0), Vector2(-reach, 0), Vector2(0, reach), Vector2(0, -reach)]:
					assert_true(_open(mask, spot + side * 0.8), "%s beside %s" % [side, spot])


func test_a_siltikalun_only_named_is_still_under_cloud() -> void:
	var mask := _mask(["visited:farm", "visited:wood", "seen:village_yalan_legend"])
	assert_false(_open(mask, Vector2(1410, 450)), "the shrine is hidden")
	assert_true(_open(mask, Vector2(1220, 600)), "the wood is not")


func test_the_clouds_drift_while_the_menu_pauses_the_game() -> void:
	var holder := Node.new()
	holder.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child(holder)
	var screen := _screen(["visited:farm"])
	holder.add_child(screen)
	tree.paused = true
	await tree.process_frame
	await tree.process_frame
	var fog: Node = screen.find_children("*", "TextureRect", true, false).filter(func(node: Node) -> bool: return node is FogLayer)[0]
	assert_true(fog.drifted > 0.0, "drifted %s" % fog.drifted)
	tree.paused = false
	holder.queue_free()


func test_every_place_has_its_picture() -> void:
	var screen := _screen(EVERYTHING)
	assert_eq(screen.place_names.size(), 4)
	assert_eq(screen.find_children("*", "Label", true, false).filter(func(label: Label) -> bool: return label.text in ["📍", "🏡", "☀️", "🏛️"]).size(), 0, "no emoji left")
	screen.free()


func test_no_icon_or_name_leaves_the_picture_or_covers_another() -> void:
	for window in [Vector2(1280, 720), Vector2(1600, 1000)]:
		for current in ["farm", "village", "ruins", "siltikalun"]:
			var screen := _screen(EVERYTHING, current)
			tree.root.add_child(screen)
			screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
			screen.size = window
			await tree.process_frame
			screen._layout()
			var canvas := Rect2(Vector2.ZERO, screen._canvas.size)
			var rects: Array = screen._pins.map(func(pin: Dictionary) -> Rect2: return Rect2(pin["node"].position, pin["node"].size.max(pin["node"].get_combined_minimum_size())))
			for i in rects.size():
				assert_true(canvas.encloses(rects[i]), "%s %s: pin %d inside, %s" % [window, current, i, rects[i]])
				for j in range(i + 1, rects.size()):
					assert_false(rects[i].intersects(rects[j]), "%s %s: %d and %d apart, %s %s" % [window, current, i, j, rects[i], rects[j]])
			screen.queue_free()
