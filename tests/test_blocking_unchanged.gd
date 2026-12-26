extends "res://tests/test_case.gd"
## What blocks walking and sight on every map, compared with the list saved in
## tests/blocking.json. A look change must leave it untouched. After a
## change that is meant to move something that blocks, save the list again:
##   tools/dev.sh test --write-blocking

const Grid := preload("res://scripts/level/level_grid.gd")
const Builder := preload("res://scripts/level/level_builder.gd")
const MapLoader := preload("res://scripts/level/map_loader.gd")
const StoryFlags := preload("res://scripts/story/story_flags.gd")

const FIXTURE := "res://tests/blocking.json"
const MAPS := ["farm", "village", "ruins", "test_clearing", "test_field"]
const VILLAGER_SCENE := "res://scenes/villager.tscn"


func test_every_map_blocks_the_same_as_before() -> void:
	var now := _snapshot()
	if OS.get_cmdline_user_args().has("--write-blocking"):
		var file := FileAccess.open(FIXTURE, FileAccess.WRITE)
		file.store_string(JSON.stringify(now, "\t", true) + "\n")
		return
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not saved is Dictionary:
		fail("no saved list in %s; run: tools/dev.sh test --write-blocking" % FIXTURE)
		return
	for key in saved:
		if not now.has(key):
			fail("%s is gone" % key)
	for key in now:
		if not saved.has(key):
			fail("%s is not in the saved list" % key)
			continue
		for difference in _differences(saved[key], now[key]):
			fail("%s: %s" % [key, difference])


func test_removing_a_rock_is_reported_with_its_cell() -> void:
	var before := _bodies(Grid.parse("PR.\n..."), {}, null)
	var after := _bodies(Grid.parse("P..\n..."), {}, null)
	var differences := _differences(before, after)
	assert_eq(differences.size(), 1, "one body gone")
	assert_true(not differences.is_empty() and differences[0].begins_with("gone: cell 2,1 "), "names column 2, line 1: %s" % str(differences))


func test_the_sample_looks_do_not_change_what_blocks() -> void:
	var loaded := MapLoader.load_map("samples")
	var grid: RefCounted = loaded["grid"]
	var companion: RefCounted = loaded["companion"]
	var level: Resource = ConfigStore.level
	# The sample stones stand at the tall height on purpose; level that here.
	var rock_height: float = level.rock_height
	level.rock_height = level.ring_rock_height
	companion.samples = true
	var with_looks := _bodies(grid, {}, companion)
	companion.samples = false
	var without := _bodies(grid, {}, companion)
	level.rock_height = rock_height
	assert_false(with_looks.is_empty(), "the sample map was built")
	assert_eq(_differences(without, with_looks), [] as Array[String])


## Lines in one list and not the other, counting repeats.
func _differences(before: Array, after: Array) -> Array[String]:
	var count := {}
	for line in before:
		count[line] = count.get(line, 0) + 1
	for line in after:
		count[line] = count.get(line, 0) - 1
	var out: Array[String] = []
	for line in count:
		if count[line] > 0:
			out.append("gone: %s" % line)
		elif count[line] < 0:
			out.append("new: %s" % line)
	return out


## One list per map and story state: before anything, with the story far enough
## to show its exits and steps, and with everything closed or caved in.
func _snapshot() -> Dictionary:
	var out := {}
	for map_name in MAPS:
		var loaded := MapLoader.load_map(map_name)
		var grid: RefCounted = loaded["grid"]
		var companion: RefCounted = loaded["companion"]
		var shown: Array[String] = []
		var closed: Array[String] = []
		var entries: Array = companion.exits.duplicate()
		if not companion.stairs_hole.is_empty():
			entries.append(companion.stairs_hole)
		for entry in entries:
			shown.append_array(entry["when"])
			closed.append_array(entry["when"])
			closed.append_array(entry["unless"])
			closed.append_array(entry.get("collapsed", []))
		var states := {"start": [], "shown": shown, "closed": closed}
		for state in states:
			var story := StoryFlags.new()
			for flag in states[state]:
				story.set_flag(flag)
			out["%s (%s)" % [map_name, state]] = _bodies(grid, MapLoader.exit_overrides(companion, story), companion)
		out["%s (people and rubble)" % map_name] = _placed_by_the_game(companion)
	out["villager body"] = _villager_body()
	return out


func _bodies(grid: RefCounted, overrides: Dictionary, companion: RefCounted) -> Array:
	var parent := Node3D.new()
	tree.root.add_child(parent)
	var root := Builder.build(grid, parent, ConfigStore.level, ConfigStore.vision, overrides, companion)
	var out := _shape_lines(root)
	parent.free()
	out.sort()
	return out


func _shape_lines(root: Node) -> Array:
	var out := []
	for node in root.find_children("*", "CollisionShape3D", true, false):
		var body := node.get_parent() as CollisionObject3D
		var at: Vector3 = node.global_position
		var size := ""
		var shape: Shape3D = node.shape
		if shape is BoxShape3D:
			size = "box %.3f %.3f %.3f" % [shape.size.x, shape.size.y, shape.size.z]
		elif shape is CylinderShape3D:
			size = "cylinder %.3f %.3f" % [shape.radius, shape.height]
		elif shape is CapsuleShape3D:
			size = "capsule %.3f %.3f" % [shape.radius, shape.height]
		elif shape is SphereShape3D:
			size = "sphere %.3f" % shape.radius
		else:
			size = shape.get_class()
		var turn: float = node.global_rotation.y
		out.append("cell %d,%d | at %.3f %.3f %.3f turned %.3f | %s | layers %d%s" % [
			floori(at.x) + 1, floori(at.z) + 1, at.x, at.y, at.z, turn, size,
			body.collision_layer, " | off" if node.disabled else ""])
	return out


func _placed_by_the_game(companion: RefCounted) -> Array:
	var out := []
	for entry in companion.npcs:
		out.append("villager %s at %s" % [entry["id"], str(entry["cell"])])
	for entry in companion.crowd:
		out.append("crowd %s %s %s scale %.3f" % [entry["design"], entry["mode"], str(entry["route"]), entry["scale"]])
	var height := maxf(ConfigStore.level.rock_height, ConfigStore.vision.sight_height + 0.1)
	for cell in companion.rubble:
		out.append("rubble at %s size %.3f %.3f" % [str(cell), ConfigStore.level.rock_size, height])
	out.sort()
	return out


func _villager_body() -> Array:
	var villager: Node3D = load(VILLAGER_SCENE).instantiate()
	var parent := Node3D.new()
	tree.root.add_child(parent)
	parent.add_child(villager)
	var out := _shape_lines(villager)
	parent.free()
	out.sort()
	return out
