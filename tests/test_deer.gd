extends "res://tests/test_case.gd"
## The deer's body with real physics frames: charging, crashing, sliding
## along walls, alerting other deer, healing and leaving, and spawning in
## the game scene.

const DEER_SCENE := "res://scenes/deer.tscn"
const GAME := "res://scenes/game.tscn"
const Brain := preload("res://scripts/enemies/deer_brain.gd")
const S := Brain.State
const Grid := preload("res://scripts/level/level_grid.gd")
const Builder := preload("res://scripts/level/level_builder.gd")
const LevelConfig := preload("res://scripts/config/level_config.gd")
const VisionConfig := preload("res://scripts/config/vision_config.gd")
const NoiseBus := preload("res://scripts/combat/noise_bus.gd")
const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")
const DeerTerrain := preload("res://scripts/enemies/deer_terrain.gd")

var _world: Node3D
var _bus: Node
var _noises := []


func test_the_clearing_spawns_three_deer_on_the_enemy_layer() -> void:
	var game: Node = load(GAME).instantiate()
	game.level_name = "test_clearing"
	tree.root.add_child(game)
	await tree.physics_frame
	var deer := tree.get_nodes_in_group("enemies")
	assert_eq(deer.size(), 3, "three deer")
	for cell in game.grid.enemies:
		assert_true(deer.any(func(d: Node) -> bool: return d.ground_position().distance_to(Vector2(cell.x + 0.5, cell.y + 0.5)) < 0.3), "a deer stands on %s" % cell)
	for d in deer:
		assert_eq(d.collision_layer, 1 << (ConfigStore.level.enemies_layer - 1), "on the enemies layer")
		assert_eq(d.collision_mask, 1 << (ConfigStore.level.solid_layer - 1), "bumps only into solid things")
		assert_true(d.terrain != null and d.terrain == game.deer_terrain, "knows the level's ground")
		assert_true(d.brain.terrain == game.deer_terrain, "its rules use that ground for going around")
	game.queue_free()
	await tree.process_frame


func test_a_charge_into_a_tree_dazes_the_deer_and_makes_a_crash_noise() -> void:
	_build("..........\n.E..T.....\n..........")
	var deer := _deer(Vector2(1.5, 1.5))
	await _frames(2)
	_bus.make_noise(Vector2(7.5, 1.5), 1.0, null)
	await _seconds_until(func() -> bool: return deer.brain.state == S.DAZED, 2.0)
	assert_eq(deer.brain.state, S.DAZED, "dazed")
	assert_true(deer.global_position.x < 4.5 - 0.3, "stopped in front of the tree (x %.2f)" % deer.global_position.x)
	var voice: AudioStreamPlayer3D = deer.get_node("Voice")
	assert_true(voice.stream == Sounds.stream("deer_crash"), "the crash sound plays")
	assert_almost(voice.unit_size, ConfigStore.sound.deer_crash_full_volume_tiles, 0.001, "loud only within the crash's own range")
	assert_eq(voice.attenuation_model, ConfigStore.sound.fade_model, "fades with the configured model")
	var crash := _noises.filter(func(n: Array) -> bool: return n[2] == deer)
	assert_eq(crash.size(), 1, "one crash noise")
	if crash.size() == 1:
		assert_almost(crash[0][1], deer.config.crash_loudness, 0.001, "crash loudness")
		assert_almost(crash[0][0].distance_to(deer.ground_position()), 0.0, 0.3, "at the deer")
	_cleanup()


func test_a_charge_across_open_floor_runs_past_the_spot_and_stops() -> void:
	_build("..............\n.E............\n..............")
	var deer := _deer(Vector2(1.5, 1.5))
	await _frames(2)
	_bus.make_noise(Vector2(5.5, 1.5), 1.0, null)
	await _seconds_until(func() -> bool: return deer.brain.state == S.LISTENING, 3.0)
	assert_eq(deer.brain.state, S.LISTENING, "listening, not dazed")
	assert_true(deer.global_position.x > 5.5 + 1.0, "ran past the spot (x %.2f)" % deer.global_position.x)
	assert_eq(_noises.filter(func(n: Array) -> bool: return n[2] == deer).size(), 0, "no crash noise")
	_cleanup()


func test_a_charge_along_a_wall_slides_instead_of_crashing() -> void:
	_build("##############\n..............\n..............")
	var deer := _deer(Vector2(1.5, 1.45))
	await _frames(2)
	_bus.make_noise(Vector2(6.5, 1.25), 1.0, null)
	await _seconds_until(func() -> bool: return deer.brain.state != S.WARNING and deer.brain.state != S.CHARGING and deer.brain.state != S.CALM, 3.0)
	assert_eq(deer.brain.state, S.LISTENING, "slid along and stopped, not dazed")
	_cleanup()


func test_a_crash_alerts_another_deer_in_range() -> void:
	var rows := ["..........", ".E..T....."]
	for i in 10:
		rows.append("..........")
	_build("\n".join(rows))
	var first := _deer(Vector2(1.5, 1.5))
	var second := _deer(Vector2(1.5, 11.5))
	await _frames(2)
	_bus.make_noise(Vector2(6.5, 1.5), 1.0, null)
	assert_eq(second.brain.state, S.CALM, "the second deer is too far to hear the footstep")
	await _seconds_until(func() -> bool: return first.brain.state == S.DAZED, 2.0)
	await _frames(1)
	assert_eq(first.brain.state, S.DAZED, "the first one crashed")
	assert_eq(second.brain.state, S.WARNING, "the crash woke the second one")
	_cleanup()


func test_a_healed_deer_stops_being_an_enemy_and_leaves() -> void:
	_build("..........\n.E........\n..........")
	var deer := _deer(Vector2(1.5, 1.5))
	deer.config.flee_seconds = 0.3
	await _frames(2)
	for i in deer.config.hits_to_heal:
		deer.receive_hit(Vector3(0.5, 0, 1.5))
	await _frames(1)
	assert_false(deer.is_in_group("enemies"), "no longer an enemy")
	var gone: WeakRef = weakref(deer)
	deer = null
	await _seconds_until(func() -> bool: return gone.get_ref() == null, 1.5)
	assert_true(gone.get_ref() == null, "it left the room")
	_cleanup()


func test_every_hit_shows_on_the_deer_and_burns_off_part_of_the_grey() -> void:
	_build("..........\n.E........\n..........")
	var deer := _deer(Vector2(1.5, 1.5))
	deer.config.hits_to_heal = 3
	await _frames(2)
	deer.brain.state = S.DAZED
	deer.brain._timer = 10.0
	assert_almost(deer.visuals.healing_shown(), 0.0, 0.001, "fully grey before any hit")
	deer.receive_hit(Vector3(0.5, 0, 1.5))
	await _frames(1)
	assert_true(deer.visuals.is_flashing(), "a dazed deer flashes when hit")
	assert_true(deer.visuals.ash_bursts() == 1, "a puff of grey ash comes off it")
	assert_true(deer.get_node("Voice").stream == Sounds.stream("deer_hit"), "the hit sound plays")
	var after_one: float = deer.visuals.healing_shown()
	assert_almost(after_one, 1.0 / 3.0, 0.001, "a third of the grey is gone")
	await _frames(int(deer.config.hit_flash_seconds * 60) + 2)
	assert_false(deer.visuals.is_flashing(), "the flash ends")
	deer.receive_hit(Vector3(0.5, 0, 1.5))
	await _frames(1)
	assert_almost(deer.visuals.healing_shown(), 2.0 / 3.0, 0.001, "two thirds after the second hit")
	assert_true(deer.visuals.ash_bursts() == 2, "ash again")
	_cleanup()


func test_a_dazed_deer_shows_stars_over_its_head_only_while_dazed_and_seen() -> void:
	_build("..........\n.E..T.....\n..........")
	var deer := _deer(Vector2(1.5, 1.5))
	await _frames(2)
	assert_false(deer.visuals.daze_marker_shown(), "no stars on a calm deer")
	_bus.make_noise(Vector2(7.5, 1.5), 1.0, null)
	await _seconds_until(func() -> bool: return deer.brain.state == S.DAZED, 2.0)
	await _frames(1)
	assert_true(deer.visuals.daze_marker_shown(), "stars while dazed")
	var stars: Array = deer.visuals.daze_star_positions()
	assert_eq(stars.size(), deer.config.daze_star_count, "the configured number of stars")
	if stars.size() > 0:
		assert_true(stars[0].y > deer.config.sprite_height_tiles, "above the deer's head")
		await _frames(10)
		assert_true(deer.visuals.daze_star_positions()[0].distance_to(stars[0]) > 0.01, "the stars circle")
	deer.set_reveal(EnemyReveal.HIDDEN)
	await _frames(1)
	assert_false(deer.visuals.daze_marker_shown(), "no stars on a hidden deer, so they never give it away")
	deer.set_reveal(EnemyReveal.SHOWN)
	await _seconds_until(func() -> bool: return deer.brain.state != S.DAZED, deer.config.dazed_seconds + 0.5)
	await _frames(1)
	assert_false(deer.visuals.daze_marker_shown(), "the stars go when the daze ends")
	_cleanup()


func test_after_crashing_into_a_tree_the_deer_goes_around_it_instead_of_crashing_again() -> void:
	var level := "..........\n..........\n.E..T..P..\n..........\n.........."
	_build(level)
	var deer := _deer(Vector2(1.5, 2.5))
	deer.terrain = DeerTerrain.new(Grid.parse(level), deer.config.body_radius, ConfigStore.level.solid_layer)
	await _frames(1)
	deer.brain.terrain = deer.terrain
	var spot := Vector2(7.5, 2.5) # behind the tree, in line
	_bus.make_noise(spot, 1.0, null)
	await _seconds_until(func() -> bool: return deer.brain.state == S.DAZED, 2.0)
	assert_eq(deer.brain.state, S.DAZED, "the first charge hits the tree, as before")
	await _seconds_until(func() -> bool: return deer.brain.state == S.LISTENING, deer.config.dazed_seconds + 0.5)
	_bus.make_noise(spot, 1.0, null)
	var went_around := [false]
	await _seconds_until(func() -> bool:
		went_around[0] = went_around[0] or deer.brain.state == S.GOING_AROUND
		return deer.brain.state == S.CHARGING, 6.0)
	assert_true(went_around[0], "it walked around the tree")
	assert_eq(deer.brain.state, S.CHARGING, "then charged once the way was clear")
	await _seconds_until(func() -> bool: return deer.brain.state != S.CHARGING, 3.0)
	var crashes := _noises.filter(func(n: Array) -> bool: return n[2] == deer)
	assert_eq(crashes.size(), 1, "no second crash into the tree")
	assert_true(deer.ground_position().distance_to(spot) < 3.0, "it reached the noise's spot (%.2f away)" % deer.ground_position().distance_to(spot))
	_cleanup()


func test_a_moving_deer_steps_and_a_still_one_does_not() -> void:
	_build("..........\n.E........\n..........")
	var deer := _deer(Vector2(1.5, 1.5))
	await _frames(2)
	var still_pictures := {}
	var still_high := 0.0
	for i in 30:
		await tree.physics_frame
		still_high = maxf(still_high, deer.visuals.step_height())
		still_pictures[deer.visuals.shown_texture()] = true
	assert_eq(still_high, 0.0, "no hopping while standing")
	assert_eq(still_pictures.size(), 1, "one still picture while standing")
	deer.brain.state = S.CHARGING
	deer.brain.charge_direction = Vector2.RIGHT
	deer.brain._charge_left = 6.0
	var high := 0.0
	var tallest := 0.0
	var pictures := {}
	for i in 30:
		await tree.physics_frame
		high = maxf(high, deer.visuals.step_height())
		tallest = maxf(tallest, deer.visuals.shown_figure_height())
		pictures[deer.visuals.shown_texture()] = true
	if deer.visuals.has_walk_sheet():
		assert_true(pictures.size() >= 3, "the drawn walk plays while the deer runs (%d pictures)" % pictures.size())
		assert_almost(tallest, deer.config.sprite_height_tiles, deer.config.sprite_height_tiles * 0.03, "the walk stands as tall as the still picture")
	else:
		assert_true(high > deer.config.step_bob_height * 0.5, "the picture hops while the deer runs (peak %.3f)" % high)
	_cleanup()


# --- helpers ---

func _build(text: String) -> void:
	_world = Node3D.new()
	tree.root.add_child(_world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees = Vector3(-35.264, 45, 0)
	camera.position = Vector3(15, 15, 15)
	_world.add_child(camera)
	camera.make_current()
	Builder.build(Grid.parse(text), _world, ConfigStore.level, VisionConfig.new())
	_bus = NoiseBus.new()
	_world.add_child(_bus)
	_noises = []
	_bus.noise_made.connect(func(at: Vector2, loudness: float, source: Object) -> void: _noises.append([at, loudness, source]))


func _deer(at: Vector2) -> CharacterBody3D:
	var deer: CharacterBody3D = load(DEER_SCENE).instantiate()
	deer.config = DeerConfig.new()
	deer.config.wander_speed = 0.0 # keep still until a test makes noise
	deer.noise_bus = _bus
	deer.position = Vector3(at.x, 0, at.y)
	_world.add_child(deer)
	return deer


func _frames(count: int) -> void:
	for i in count:
		await tree.physics_frame


func _seconds_until(done: Callable, limit: float) -> void:
	var frames := 0
	while frames < limit * Engine.physics_ticks_per_second and not done.call():
		await tree.physics_frame
		frames += 1


func _cleanup() -> void:
	_world.queue_free()
	_world = null
