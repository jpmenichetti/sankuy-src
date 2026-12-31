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


func test_morning_dims_less_than_vision_tres_and_no_preset_keeps_it() -> void:
	var game := await _game("farm")
	assert_almost(game.vision.current_dimming(), 0.25, 0.001, "Morning dims to 25%")
	assert_true(ConfigStore.vision.dimming != 0.25, "vision.tres says something else")
	game.vision.refresh(GridCaster.new(Grid_for("P....")))
	assert_almost(game.vision.visibility.range_tiles, 14.0, 0.001, "Morning's range")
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


func test_the_chapters_presets_have_the_specs_dimming_and_reach() -> void:
	for row in [["overcast", 0.35, 14.0], ["dusk", 0.35, 12.0], ["night", 0.85, 6.0]]:
		var preset: Resource = ConfigStore.time_of_day[row[0]]
		assert_almost(preset.dimming, row[1], 0.001, row[0] + " dimming")
		assert_almost(preset.cone_range_tiles, row[2], 0.001, row[0] + " reach")
		assert_true(ConfigStore.reload_all()["files"]["time_of_day/" + row[0]]["ok"], row[0] + " loads")


func test_daylight_presets_see_to_the_horizon_and_the_key_switches_it_off() -> void:
	for row in [["morning", true], ["overcast", true], ["dusk", true], ["night", false], ["interior_dark", false]]:
		assert_eq(ConfigStore.time_of_day[row[0]].far_sight, row[1], row[0])
	var game := await _game("farm")
	game.companion.time_of_day = "morning"
	game._apply_time_of_day()
	game.vision.refresh()
	assert_true(game.vision.visibility.far_sight(), "morning")
	game._toggle_far_sight()
	game.vision.refresh()
	assert_false(game.vision.visibility.far_sight(), "switched off")
	game._toggle_far_sight()
	game.vision.refresh()
	assert_true(game.vision.visibility.far_sight(), "and on again")
	await _stop(game)


func test_the_story_widens_the_cone_and_turns_it_pale() -> void:
	var game := await _game("farm")
	game.story.set_flag("has_sword")
	game.vision.advance_color(10.0)
	assert_true(game.vision.is_gold(), "gold with the sword")
	assert_almost(game.vision.cone_angle(), 90.0, 0.001, "the starting width")
	game.story.set_flag("took:siltikalun:scale")
	assert_almost(game.vision.cone_angle(), 110.0, 0.001, "wider with the first scale")
	assert_almost(game.vision.shown_angle(), 90.0, 0.5, "but slowly")
	for i in ceili(ConfigStore.vision.cone_widen_seconds * 60.0) + 5:
		await tree.physics_frame
	assert_almost(game.vision.shown_angle(), 110.0, 0.001, "until it is there")
	game.companion.time_of_day = "night"
	game._apply_time_of_day()
	game.vision.refresh()
	assert_almost(game.vision.visibility.range_tiles, 6.0, 0.001, "shorter at night")
	assert_almost(rad_to_deg(game.vision.visibility.half_angle), 55.0, 0.001, "but not narrower")
	game.story.set_flag("sword_eye_away")
	assert_false(game.vision.is_gold(), "not gold with its eye turned away")
	game.vision.advance_color(10.0)
	assert_eq(game.vision.cone_color, ConfigStore.vision.pale_color, "it fades to pale")
	await _stop(game)


func test_each_preset_pales_the_unseen_world_and_dark_ones_do_not() -> void:
	var game := await _game("farm")
	for name in ["morning", "overcast", "dusk", "night", "interior_dark"]:
		var preset: Resource = ConfigStore.time_of_day[name]
		game.companion.time_of_day = name
		game._apply_time_of_day()
		game.vision.refresh()
		assert_almost(game.vision.post_material.get_shader_parameter("paleness"), preset.paleness, 0.001, name + " paleness")
		assert_almost(game.vision.post_material.get_shader_parameter("dimming"), preset.dimming, 0.001, name + " dimming")
		if name in ["night", "interior_dark"]:
			assert_eq(preset.paleness, 0.0, name + " stays dark")
		else:
			assert_true(preset.paleness > 0.0, name + " pales")
	await _stop(game)


func test_the_blur_key_cycles_the_strengths_only_with_dev_tools() -> void:
	var game := await _game("farm")
	var material: ShaderMaterial = game.vision.post_material
	var tools: bool = ConfigStore.debug.dev_tools_enabled
	ConfigStore.debug.dev_tools_enabled = false
	assert_false(DevKeys.next_blur(), "ignored with dev tools off")
	assert_eq(game.vision.blur_strength(), 1, "medium")
	ConfigStore.debug.dev_tools_enabled = true
	var seen: Array = [material.get_shader_parameter("blur_level")]
	for i in 3:
		assert_true(DevKeys.next_blur(), "cycles with dev tools on")
		seen.append(material.get_shader_parameter("blur_level"))
	var config: Resource = ConfigStore.vision
	assert_eq(seen, [config.blur_medium_level, config.blur_strong_level, config.blur_soft_level, config.blur_medium_level], "medium, strong, soft, medium")
	ConfigStore.debug.dev_tools_enabled = tools
	await _stop(game)
