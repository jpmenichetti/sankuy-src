extends "res://tests/test_case.gd"
## The crop rows: how many plants, which plant, how green, and what Ulun does
## to them.

const Crops := preload("res://scripts/props/crops.gd")
const Grid := preload("res://scripts/level/level_grid.gd")
const Builder := preload("res://scripts/level/level_builder.gd")
const Effects := preload("res://scripts/props/effects.gd")
const Companion := preload("res://scripts/level/map_companion.gd")
const LevelConfig := preload("res://scripts/config/level_config.gd")
const VisionConfig := preload("res://scripts/config/vision_config.gd")


func _cells(text: String, kinds := {}) -> Dictionary:
	var out := {}
	var rows := text.split("\n")
	for r in rows.size():
		for c in rows[r].length():
			var ch := rows[r][c]
			if ch == "=" or ch == "%":
				out[Vector2i(c, r)] = {"grey": ch == "%", "kind": kinds.get(Vector2i(c, r), "beans")}
	return out


func _build(cells: Dictionary, dir := Crops.PICTURE_DIR) -> Node3D:
	var parent := Node3D.new()
	tree.root.add_child(parent)
	return Crops.build(parent, cells, LevelConfig.new(), dir)


func _free(crops: Node3D) -> void:
	crops.get_parent().queue_free()


func test_each_crop_tile_gets_two_or_three_plants_the_same_every_time() -> void:
	var config := LevelConfig.new()
	for x in 30:
		var cell := Vector2i(x, 3)
		var first := Crops.plants_for(cell, config)
		assert_true(first.size() >= 2 and first.size() <= 3, "2 or 3 plants at %s, got %d" % [cell, first.size()])
		assert_eq(first, Crops.plants_for(cell, config), "same plants at %s" % cell)
		for spot in first:
			assert_true(spot.x >= cell.x and spot.x <= cell.x + 1.0 and spot.y >= cell.y and spot.y <= cell.y + 1.0, "inside the tile")


func test_health_falls_steadily_toward_the_grey_rows() -> void:
	var config := LevelConfig.new()
	var grey: Array = [Vector2i(10, 0)]
	for x in range(1, 10):
		assert_true(Crops.health(Vector2i(x, 0), grey, config) <= Crops.health(Vector2i(x - 1, 0), grey, config), "never recovers toward the stones at %d" % x)
	assert_true(Crops.health(Vector2i(0, 0), grey, config) > Crops.health(Vector2i(9, 0), grey, config), "healthier far away")
	assert_eq(Crops.health(Vector2i(9, 0), grey, config), 0.0, "right beside a grey row")
	assert_eq(Crops.health(Vector2i(10, 0), grey, config), 0.0, "a grey tile is 0")
	assert_eq(Crops.health(Vector2i(0, 0), [], config), 1.0, "no grey rows at all")
	assert_true(Crops.tint(1.0, config).b > Crops.tint(0.0, config).b, "a healthy plant is less yellow")


func test_beans_and_squash_each_get_their_own_plants() -> void:
	var cells := _cells("==\n==", {Vector2i(0, 1): "squash", Vector2i(1, 1): "squash"})
	var crops := _build(cells)
	assert_true(crops.get_node_or_null("beans_green") != null, "beans")
	assert_true(crops.get_node_or_null("squash_green") != null, "squash")
	assert_true(crops.get_node_or_null("beans_grey") == null, "no grey ones here")
	_free(crops)


func test_a_grey_plant_ulun_touches_crumbles_once_and_a_green_one_does_not() -> void:
	var crops := _build(_cells("=%"))
	var before: int = crops.standing_grey_plants()
	assert_true(before >= 2, "grey plants stand")
	# Standing in the green tile touches nothing.
	assert_eq(crops.update(Vector3(0.5, 0.0, 0.5)).size(), 0, "green plants stay")
	assert_eq(crops.standing_grey_plants(), before, "none crumbled")
	var puffs: Array[Vector3] = []
	crops.ashed.connect(func(at: Vector3) -> void: puffs.append(at))
	var first: Vector2 = Crops.plants_for(Vector2i(1, 0), LevelConfig.new())[0]
	var crumbled: Array = crops.update(Vector3(first.x, 0.0, first.y))
	assert_true(crumbled.size() >= 1, "touched plant crumbles")
	assert_eq(puffs.size(), crumbled.size(), "one puff each")
	assert_true(crops.standing_grey_plants() < before, "fewer stand")
	assert_eq(crops.update(Vector3(first.x, 0.0, first.y)).size(), 0, "no second puff")
	_free(crops)


func test_a_missing_picture_builds_a_stand_in_without_an_error() -> void:
	var crops := _build(_cells("=%"), "res://assets/does_not_exist")
	assert_true(crops.get_node_or_null("beans_green") != null, "stand-in plants")
	assert_true(crops.get_node_or_null("beans_grey") != null, "stand-in grey plants")
	_free(crops)


func test_the_farm_has_beans_on_the_north_rows_and_squash_on_the_south() -> void:
	var grid := Grid.load_level("farm")
	var companion := Companion.parse(FileAccess.get_file_as_string("res://levels/farm.json"), grid, "farm.json")
	var parent := Node3D.new()
	tree.root.add_child(parent)
	var root := Builder.build(grid, parent, LevelConfig.new(), VisionConfig.new(), {}, companion)
	var crops := root.get_node_or_null("Crops")
	assert_true(crops != null, "the farm has crops")
	if crops != null:
		for name in ["beans_green", "beans_grey", "squash_green", "squash_grey"]:
			assert_true(crops.get_node_or_null(name) != null, name)
	parent.queue_free()


func test_a_touched_grey_plant_breaks_up_over_time_and_leaves_one_smudge() -> void:
	var crops := _build(_cells("=%"))
	var level := LevelConfig.new()
	var first: Vector2 = Crops.plants_for(Vector2i(1, 0), level)[0]
	var at := Vector3(first.x, 0.0, first.y)
	var touched: int = crops.update(at).size()
	# Headless Godot keeps no instance colors, so the plants' own record is read.
	var broken := func(share: float) -> int:
		return crops._grey_plants.filter(func(p: Dictionary) -> bool: return p["broken"] >= share).size()
	crops.update(at, level.crumble_seconds * 0.5)
	assert_eq(broken.call(0.4), touched, "breaking half way")
	assert_eq(broken.call(1.0), 0, "not gone yet")
	crops.update(at, level.crumble_seconds)
	assert_eq(broken.call(1.0), touched, "gone after the time")
	var smudges := crops.get_children().filter(func(n: Node) -> bool: return String(n.name).contains("Smudge"))
	assert_eq(smudges.size(), touched, "one smudge each")
	_free(crops)


func test_no_effect_uses_a_sphere_and_each_frees_itself() -> void:
	var level := LevelConfig.new()
	level.dust_seconds = 0.2
	level.flake_seconds = 0.2
	level.crumble_seconds = 0.1
	var parent := Node3D.new()
	tree.root.add_child(parent)
	var made: Array = [
		Effects.dust(parent, Vector3.ZERO, 0.0, level),
		Effects.chips(parent, Vector3.ZERO, 0.0, level, Color.GRAY),
		Effects.flakes(parent, Vector3.ZERO, 0.5, level),
	]
	for particles: CPUParticles3D in made:
		assert_false(particles.mesh is SphereMesh, String(particles.name))
	await tree.create_timer(1.2).timeout
	assert_eq(parent.get_child_count(), 0, "all freed")
	parent.free()


func test_no_effect_is_blended_because_the_dimming_would_hide_it() -> void:
	var level := LevelConfig.new()
	var parent := Node3D.new()
	tree.root.add_child(parent)
	var materials: Array = [
		(Effects.dust(parent, Vector3.ZERO, 0.0, level).mesh as PrimitiveMesh).material,
		Effects.chips(parent, Vector3.ZERO, 0.0, level, Color.GRAY).mesh.surface_get_material(0),
		Effects.flakes(parent, Vector3.ZERO, 0.5, level).mesh.surface_get_material(0),
	]
	var mark := Effects.smudge(Vector3.ZERO, level)
	materials.append((mark.mesh as PrimitiveMesh).material)
	for material: BaseMaterial3D in materials:
		assert_true(material.transparency != BaseMaterial3D.TRANSPARENCY_ALPHA, "blended material")
	mark.free()
	parent.free()
