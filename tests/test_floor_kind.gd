extends "res://tests/test_case.gd"
## What Ulun's steps sound like on the game's maps.

const FloorKind := preload("res://scripts/level/floor_kind.gd")
const Ground := preload("res://scripts/props/ground.gd")
const Loader := preload("res://scripts/level/map_loader.gd")


func _kind(map_name: String, cell: Vector2i) -> String:
	var loaded := Loader.load_map(map_name)
	var patches := Ground.worn_patches(loaded["grid"], {}, loaded["companion"], ConfigStore.ground)
	return FloorKind.at(Vector2(cell) + Vector2(0.5, 0.5), loaded["grid"], {}, loaded["companion"], patches)


## The first cell of the map with this tile.
func _first(map_name: String, tile: String) -> Vector2i:
	var grid: RefCounted = Loader.load_map(map_name)["grid"]
	for row in grid.height:
		for column in grid.width:
			if grid.tile_at(column, row) == tile:
				return Vector2i(column, row)
	return Vector2i(-1, -1)


func test_indoors_is_wood_and_the_ruins_and_shrine_are_stone() -> void:
	assert_eq(_kind("house", _first("house", ".")), "wood")
	assert_eq(_kind("ruins", _first("ruins", ".")), "stone")
	assert_eq(_kind("siltikalun", _first("siltikalun", ".")), "stone")


func test_outdoors_goes_by_what_is_underfoot() -> void:
	assert_eq(_kind("farm", _first("farm", "=")), "earth", "a crop row")
	assert_eq(_kind("river", _first("river", "o")), "stone", "a stepping stone")
	var kinds := {}
	var grid: RefCounted = Loader.load_map("village")["grid"]
	for row in grid.height:
		for column in grid.width:
			if grid.tile_at(column, row) == ".":
				kinds[_kind("village", Vector2i(column, row))] = true
	assert_true(kinds.has("grass") and kinds.has("earth"), "grass, and the worn ground: %s" % str(kinds.keys()))


func test_every_kind_has_a_sound_and_a_volume() -> void:
	const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
	for kind: String in FloorKind.KINDS:
		assert_true(Sounds.stream("step_" + kind) != null, kind)
		assert_true(Sounds.volume_db("step_" + kind, ConfigStore.sound) < 0.0, kind)
