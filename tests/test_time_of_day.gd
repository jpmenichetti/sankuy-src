extends "res://tests/test_case.gd"
## Each map's light: the preset sets the sun, the ambient light and the cone's
## dimming and reach.

const GAME := "res://scenes/game.tscn"
const RayFan := preload("res://systems/vision/ray_fan.gd")
const Visibility := preload("res://systems/vision/visibility.gd")
const GridCaster := preload("res://tests/grid_caster.gd")


func _game(map_name: String) -> Node:
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	game.level_name = map_name
	tree.root.add_child(game)
	await tree.physics_frame
	await tree.physics_frame
	game.ulun.finish_walk()
	return game


func _stop(game: Node) -> void:
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func test_the_farm_is_lit_by_morning() -> void:
	var game := await _game("farm")
	var morning: Resource = ConfigStore.time_of_day["morning"]
	assert_eq(game.time_of_day, "morning", "the farm names Morning")
	assert_almost(game._sun.light_energy, morning.sun_energy, 0.001, "the sun's energy")
	assert_eq(game._sun.light_color, morning.sun_color, "the sun's color")
	assert_eq(game._environment.ambient_light_color, morning.ambient_color, "the ambient color")
	assert_false(game.carried_light.visible, "no light on Ulun in the morning")
	await _stop(game)


func test_morning_dims_more_than_vision_tres_and_no_preset_keeps_it() -> void:
	var game := await _game("farm")
	assert_almost(game.vision.current_dimming(), 0.6, 0.001, "Morning dims to 60%")
	assert_true(ConfigStore.vision.dimming != 0.6, "vision.tres says something else")
	game.vision.refresh(GridCaster.new(Grid_for("P....")))
	assert_almost(game.vision.visibility.range_tiles, 8.0, 0.001, "Morning's range")
	game.load_map("test_clearing")
	assert_eq(game.time_of_day, "", "the deer clearing has no preset")
	assert_almost(game.vision.current_dimming(), ConfigStore.vision.dimming, 0.001, "vision.tres again")
	await _stop(game)


func Grid_for(text: String) -> RefCounted:
	return load("res://scripts/level/level_grid.gd").parse(text, "t")


func test_a_preset_range_changes_how_far_the_rays_scan() -> void:
	var grid := Grid_for("P..............\n")
	var visibility: RefCounted = Visibility.new()
	RayFan.scan(GridCaster.new(grid), visibility, Vector2(0.5, 0.5), 0.0, ConfigStore.vision, 6.0)
	assert_almost(visibility.range_tiles, 6.0, 0.001, "the preset's range is scanned")
	RayFan.scan(GridCaster.new(grid), visibility, Vector2(0.5, 0.5), 0.0, ConfigStore.vision)
	assert_almost(visibility.range_tiles, ConfigStore.vision.cone_range_tiles, 0.001, "no override uses vision.tres")


func test_interior_dark_turns_the_sun_off_and_the_light_on_ulun_on() -> void:
	var game := await _game("farm")
	game.companion.time_of_day = "interior_dark"
	game._apply_time_of_day()
	assert_almost(game._sun.light_energy, 0.0, 0.001, "no sun")
	assert_false(game._sun.visible, "the sun is hidden")
	assert_true(game.carried_light.visible, "the light on Ulun is on")
	assert_almost(game.vision.current_dimming(), 0.8, 0.001, "80% dimming")
	await _stop(game)


func test_an_unknown_preset_shows_a_message_and_keeps_the_default_light() -> void:
	var game := await _game("farm")
	MessageOverlay.clear_all()
	game.companion.time_of_day = "teatime"
	game._apply_time_of_day()
	var found := false
	for line in MessageOverlay.lines():
		if line.contains("teatime"):
			found = true
	assert_true(found, "the message names the preset")
	assert_almost(game.vision.current_dimming(), ConfigStore.vision.dimming, 0.001, "default dimming")
	await _stop(game)


func test_reloading_a_preset_changes_the_sun_on_the_open_map() -> void:
	var game := await _game("farm")
	var morning: Resource = ConfigStore.time_of_day["morning"]
	var saved: float = morning.sun_energy
	morning.sun_energy = 3.0
	ConfigStore.reloaded.emit({"source": "", "files": {}})
	assert_almost(game._sun.light_energy, 3.0, 0.001, "the sun follows the reloaded preset")
	morning.sun_energy = saved
	await _stop(game)


func test_presets_are_clamped_and_reloaded_like_other_configs() -> void:
	var report: Dictionary = ConfigStore.reload_all()
	assert_true(report["files"].has("time_of_day/morning"), "Morning is in the report")
	assert_true(report["files"]["time_of_day/interior_dark"]["ok"], "Interior dark loaded")
	var preset: Resource = ConfigStore.time_of_day["morning"].duplicate()
	preset.dimming = 4.0
	assert_eq(preset.clamp_values().size(), 1, "a dimming of 4 is clamped")
	assert_eq(preset.dimming, 1.0, "to 1")
