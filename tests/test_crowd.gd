extends "res://tests/test_case.gd"
## The village crowd: where they start, how they walk, how they are recolored
## and what they say.

const Placement := preload("res://scripts/npc/crowd_placement.gd")
const Walker := preload("res://scripts/npc/crowd_walker.gd")
const Recolor := preload("res://scripts/npc/crowd_recolor.gd")
const Grid := preload("res://scripts/level/level_grid.gd")
const Companion := preload("res://scripts/level/map_companion.gd")


func _config() -> NpcConfig:
	var config := NpcConfig.new()
	config.pause_chance = 0.0
	return config


func test_placement_never_puts_two_of_the_same_design_side_by_side() -> void:
	var entries: Array = []
	for i in 5:
		var route: Array[Vector2i] = []
		for x in 14:
			route.append(Vector2i(3 + x, 4))
		entries.append({"design": "adult", "route": route})
	for seed_value in 200:
		var starts := Placement.choose_starts(entries, seed_value)
		var cells: Array[Vector2i] = []
		for i in starts.size():
			cells.append(entries[i]["route"][starts[i]])
		for i in cells.size():
			for j in range(i + 1, cells.size()):
				var close: bool = absi(cells[i].x - cells[j].x) <= 1 and absi(cells[i].y - cells[j].y) <= 1
				assert_false(close, "seed %d: %s and %s are side by side" % [seed_value, cells[i], cells[j]])


func test_a_walker_follows_its_route_and_turns_back_at_the_end() -> void:
	var grid := Grid.parse("........\n........", "w.txt")
	var route: Array[Vector2i] = [Vector2i(1, 0), Vector2i(4, 0)]
	var walker := Walker.new(grid, route, 0, 1)
	var config := _config()
	var far := Vector2(100, 100)
	var went_right := false
	var came_back := false
	for i in 600:
		walker.step(0.1, far, config)
		if walker.position.x > 3.9:
			went_right = true
		if went_right and walker.position.x < 2.0:
			came_back = true
	assert_true(went_right and came_back, "there and back again")
	assert_eq(floori(walker.position.y), 0, "stays on its row")


func test_a_walker_stops_while_ulun_is_close_and_goes_on_when_he_leaves() -> void:
	var grid := Grid.parse("..........\n..........", "w.txt")
	var route: Array[Vector2i] = [Vector2i(1, 0), Vector2i(8, 0)]
	var walker := Walker.new(grid, route, 0, 1)
	var config := _config()
	var near := Vector2(walker.position.x + 2.0, 1.5)
	for i in 20:
		walker.step(0.1, near, config)
	var held := walker.position
	for i in 20:
		walker.step(0.1, near, config)
	assert_eq(walker.position, held, "stands still while he is close")
	assert_true(walker.standing, "reports standing")
	for i in 20:
		walker.step(0.1, Vector2(100, 100), config)
	assert_true(walker.position.x > held.x, "walks on")


func test_a_walker_never_enters_a_blocked_cell() -> void:
	var grid := Grid.parse("........\n.##.....\n........", "w.txt")
	var route: Array[Vector2i] = [Vector2i(0, 1), Vector2i(5, 1)]
	var walker := Walker.new(grid, route, 0, 3)
	var config := _config()
	for i in 500:
		walker.step(0.1, Vector2(100, 100), config)
		var cell := Vector2i(floori(walker.position.x), floori(walker.position.y))
		assert_true(grid.tile_at(cell.x, cell.y) != "#", "not in the wall at %s" % cell)


func test_in_a_one_tile_corridor_a_walker_steps_back_to_let_ulun_by() -> void:
	var grid := Grid.parse("#####\n.....\n#####", "w.txt")
	var aside := Walker.sidestep(grid, Vector2i(2, 1), Vector2i(3, 1))
	assert_eq(aside, Vector2i(1, 1), "back along the corridor, away from him")
	var open := Grid.parse(".....\n.....\n.....", "w.txt")
	assert_true(Walker.sidestep(open, Vector2i(2, 1), Vector2i(2, 2)) != Vector2i(2, 2), "never onto his cell")


func test_recoloring_swaps_the_two_key_colors_and_leaves_the_rest() -> void:
	var green := Color("C0392B")
	var blue := Color("F1C40F")
	assert_eq(Recolor.recolor(Recolor.KEY_GREEN, green, blue, 0.08), green, "the key green becomes the palette green")
	assert_eq(Recolor.recolor(Recolor.KEY_BLUE, green, blue, 0.08), blue, "the key blue becomes the palette blue")
	var skin := Color("E8B48A")
	assert_eq(Recolor.recolor(skin, green, blue, 0.08), skin, "other colors are left alone")
	var darker := Recolor.KEY_GREEN.darkened(0.3)
	var shaded := Recolor.recolor(darker, green, blue, 0.08)
	assert_true(shaded.r < green.r, "shading survives")
	# A deep fold and a pale highlight of the scarf's green change too, so no
	# green blotches are left on a recolored head.
	for shade in [Color("2F6B2C"), Color("6FAE6B"), Color("3B7A38")]:
		var swapped := Recolor.recolor(shade, green, blue, 0.08)
		assert_true(swapped.r > swapped.g, "%s turned red" % shade.to_html())
	var outline := Color("3A2418")
	assert_eq(Recolor.recolor(outline, green, blue, 0.08), outline, "the dark outline is left alone")
	var grey_trousers := Color("8E7B6B")
	assert_eq(Recolor.recolor(grey_trousers, green, blue, 0.08), grey_trousers, "greyish brown is left alone")


func test_the_crowd_entries_are_checked() -> void:
	var grid := Grid.parse("#####\n#...#\n#####", "c.txt")
	var bad := Companion.parse('{"crowd": [{"design": "robot", "mode": "walk", "route": [[2,2],[2,3]], "palette": ["#fff", "#000"]}]}', grid, "c.json")
	assert_true("design" in bad.messages[0], "names the design")
	var wall := Companion.parse('{"crowd": [{"design": "adult", "mode": "stay", "at": [1,1], "palette": ["#ffffff", "#000000"]}]}', grid, "c.json")
	assert_true("cannot be walked on" in wall.messages[0], "names the blocked cell")
	var good := Companion.parse('{"crowd": [{"design": "adult", "mode": "stay", "at": [2,2], "palette": ["#ffffff", "#000000"]}, {"design": "adult", "mode": "walk", "route": [[2,2],[2,4]], "palette": ["#ffffff", "#000000"]}, {"design": "child", "mode": "stay", "at": [2,3], "palette": ["#ffffff", "#000000"]}]}', grid, "c.json")
	assert_eq(good.messages, [] as Array[String], "clean")
	assert_eq([good.crowd[0]["scene"], good.crowd[1]["scene"], good.crowd[2]["scene"]], ["villager_adult_1", "villager_adult_2", "villager_child_1"], "scenes by design and order")


func test_the_real_village_has_five_adults_and_three_children_and_their_lines_exist() -> void:
	var loaded: Dictionary = (load("res://scripts/level/map_loader.gd") as GDScript).load_map("village")
	var crowd: Array = loaded["companion"].crowd
	var adults := crowd.filter(func(m: Dictionary) -> bool: return m["design"] == "adult")
	var children := crowd.filter(func(m: Dictionary) -> bool: return m["design"] == "child")
	assert_eq([adults.size(), children.size()], [5, 3], "five adults and three children")
	var walkers := crowd.filter(func(m: Dictionary) -> bool: return m["mode"] == "walk")
	assert_eq(walkers.size(), 5, "five walk")
	var text := FileAccess.get_file_as_string("res://dialog/village.txt")
	for member in crowd:
		assert_true("[%s]" % member["scene"] in text, "the scene %s is written" % member["scene"])
