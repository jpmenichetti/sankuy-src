extends "res://tests/test_case.gd"
## Ulun and deer together with real physics: swings, hits, charges that land,
## and healing.

const ULUN_SCENE := "res://scenes/ulun.tscn"
const DEER_SCENE := "res://scenes/deer.tscn"
const Brain := preload("res://scripts/enemies/deer_brain.gd")
const S := Brain.State
const NoiseBus := preload("res://scripts/combat/noise_bus.gd")
const Grid := preload("res://scripts/level/level_grid.gd")
const GAME := "res://scenes/game.tscn"

var _world: Node3D
var _bus: Node
var _ulun: CharacterBody3D
var _look := Vector3.RIGHT
var _noises := []


func test_a_swing_makes_one_swing_noise_where_ulun_stands() -> void:
	await _setup()
	_noises.clear()
	await _swing()
	var swings := _noises.filter(func(n: Array) -> bool: return n[2] == _ulun and is_equal_approx(n[1], ConfigStore.deer.swing_loudness))
	assert_eq(swings.size(), 1, "one swing noise")
	if swings.size() == 1:
		assert_almost(swings[0][0].distance_to(_ulun.ground_position()), 0.0, 0.01, "at Ulun")
	_cleanup()


func test_one_swing_hits_every_deer_in_the_arc() -> void:
	await _setup()
	var left := _deer(_ahead(1.0, -20.0))
	var right := _deer(_ahead(1.0, 20.0))
	var behind := _deer(_ahead(1.0, 180.0))
	await _frames(2)
	await _swing()
	assert_eq(left.brain.hits, 1, "the deer ahead-left is hit")
	assert_eq(right.brain.hits, 1, "the deer ahead-right is hit")
	assert_eq(behind.brain.hits, 0, "the deer behind is not")
	_cleanup()


func test_a_rock_between_ulun_and_a_deer_stops_the_swing() -> void:
	await _setup()
	var deer := _deer(_ahead(1.2))
	var rock := StaticBody3D.new()
	rock.collision_layer = 1 << (ConfigStore.level.blocks_sight_layer - 1)
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(0.3, 1.0, 0.3)
	rock.add_child(shape)
	_world.add_child(rock)
	rock.global_position = _ahead(0.6) + Vector3(0, 0.5, 0)
	await _frames(2)
	await _swing()
	assert_eq(deer.brain.hits, 0, "not hit through the rock")
	_cleanup()


func test_a_charge_that_reaches_ulun_costs_a_heart_and_pushes_him_away() -> void:
	await _setup()
	var deer := _deer(_ahead(4.0))
	await _frames(2)
	var start := _ulun.global_position
	_bus.make_noise(_ulun.ground_position(), 1.0, null)
	var frames := 0
	while _ulun.health.hearts == ConfigStore.combat.max_hearts and frames < 120:
		await tree.physics_frame
		frames += 1
	assert_eq(_ulun.health.hearts, ConfigStore.combat.max_hearts - ConfigStore.combat.charge_damage, "one heart lost")
	await _frames(int(ConfigStore.combat.knockback_seconds * 60) + 2)
	var pushed := (_ulun.global_position - start).dot(-_look)
	assert_true(pushed > 0.5, "pushed away from the deer (%.2f tiles)" % pushed)
	assert_eq(deer.brain.state, S.LISTENING, "the deer's charge ended on Ulun")
	_cleanup()


func test_enough_swings_on_a_dazed_deer_heal_it() -> void:
	await _setup()
	var deer := _deer(_ahead(1.0))
	await _frames(2)
	deer.brain.state = S.DAZED
	deer.brain._timer = 10.0
	for i in deer.config.hits_to_heal:
		await _swing()
		await _frames(int(ConfigStore.combat.swing_cooldown_seconds * 60) + 2)
	assert_false(deer.is_in_group("enemies"), "healed")
	_cleanup()


func test_the_game_opens_the_clearing_with_three_deer_and_full_hearts() -> void:
	var game := await _game()
	assert_eq(game.level_name, "test_clearing", "the clearing opens by name")
	assert_eq(tree.get_nodes_in_group("enemies").size(), 3, "three deer")
	assert_eq(game.hearts_hud.full_count(), ConfigStore.combat.max_hearts, "every heart full")
	assert_eq(game.hearts_hud.empty_count(), 0, "none empty")
	await _stop(game)


func test_a_hit_shows_an_empty_heart() -> void:
	var game := await _game()
	game.ulun.take_charge(game.ulun.global_position + Vector3(1, 0, 0))
	await tree.process_frame
	assert_eq(game.hearts_hud.full_count(), ConfigStore.combat.max_hearts - 1, "one heart fewer")
	assert_eq(game.hearts_hud.empty_count(), 1, "one empty")
	await _stop(game)


func test_dying_restarts_the_room_once_with_every_deer_poisoned_again() -> void:
	var game := await _game()
	var restarts := [0]
	game.room_restarted.connect(func() -> void: restarts[0] += 1)
	var start: Vector3 = Grid.world_position(game.grid.start_cell())
	var first: Node = tree.get_nodes_in_group("enemies")[0]
	for i in first.config.hits_to_heal:
		first.receive_hit(first.global_position + Vector3(1, 0, 0))
	await tree.physics_frame
	assert_eq(tree.get_nodes_in_group("enemies").size(), 2, "setup: one deer healed")
	game.ulun.global_position = start + Vector3(2, 0, 0)
	game.ulun.health.take(ConfigStore.combat.max_hearts)
	assert_false(game.ulun.controls_enabled, "controls stop on death")
	await _seconds(ConfigStore.combat.fade_seconds * 0.5)
	game.ulun.take_charge(game.ulun.global_position + Vector3(1, 0, 0))
	assert_eq(game.ulun.health.hearts, 0, "no damage during the fade")
	assert_eq(restarts[0], 0, "not restarted before the delay")
	await _seconds(ConfigStore.combat.fade_seconds * 2.0 + ConfigStore.combat.respawn_delay_seconds + 0.3)
	assert_eq(restarts[0], 1, "restarted once")
	assert_almost(game.ulun.global_position.distance_to(start), 0.0, 0.01, "Ulun is back on the start")
	assert_eq(game.ulun.health.hearts, ConfigStore.combat.max_hearts, "full hearts")
	assert_true(game.ulun.controls_enabled, "controls work again")
	var deer := tree.get_nodes_in_group("enemies")
	assert_eq(deer.size(), 3, "three deer again, the healed one included")
	for d in deer:
		assert_eq(d.brain.hits, 0, "poisoned and unhurt")
	await _stop(game)


func test_the_m2_field_still_opens_with_no_deer() -> void:
	var game := await _game("test_field")
	assert_eq(tree.get_nodes_in_group("enemies").size(), 0, "no deer")
	assert_eq(MessageOverlay.lines().size(), 0, "no level messages")
	await _stop(game)


# --- helpers ---

func _game(level_name: String = "test_clearing") -> Node:
	MessageOverlay.clear_all()
	var game: Node = load(GAME).instantiate()
	game.level_name = level_name
	tree.root.add_child(game)
	await tree.physics_frame
	await tree.physics_frame
	return game


func _stop(game: Node) -> void:
	game.queue_free()
	await tree.process_frame


func _seconds(seconds: float) -> void:
	for i in roundi(seconds * Engine.physics_ticks_per_second):
		await tree.physics_frame


func _setup() -> void:
	_world = Node3D.new()
	tree.root.add_child(_world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees = Vector3(-35.264, 45, 0)
	camera.position = Vector3(15, 15, 15)
	_world.add_child(camera)
	camera.make_current()
	_bus = NoiseBus.new()
	_world.add_child(_bus)
	_noises = []
	_bus.noise_made.connect(func(at: Vector2, loudness: float, source: Object) -> void: _noises.append([at, loudness, source]))
	_ulun = load(ULUN_SCENE).instantiate()
	_ulun.noise_bus = _bus
	_world.add_child(_ulun)
	_ulun.global_position = Vector3(5, 0, 5)
	Input.action_press("look_right")
	await _frames(40)
	_look = _ulun.look_direction()


func _ahead(distance: float, degrees: float = 0.0) -> Vector3:
	return _ulun.global_position + _look.rotated(Vector3.UP, deg_to_rad(degrees)) * distance


func _deer(at: Vector3) -> CharacterBody3D:
	var deer: CharacterBody3D = load(DEER_SCENE).instantiate()
	deer.config = DeerConfig.new()
	deer.config.wander_speed = 0.0
	deer.noise_bus = _bus
	deer.ulun = _ulun
	deer.position = at
	_world.add_child(deer)
	return deer


func _swing() -> void:
	Input.action_press("attack")
	await tree.physics_frame
	Input.action_release("attack")
	await tree.physics_frame


func _frames(count: int) -> void:
	for i in count:
		await tree.physics_frame


func _cleanup() -> void:
	Input.action_release("look_right")
	Input.action_release("attack")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_world.queue_free()
	_world = null
