extends "res://tests/test_case.gd"
## The sword in Ulun's hand: its pose for each view, the walk sway and the
## sweep, and what Ulun shows with and without it.

const HeldSword := preload("res://scripts/player/held_sword.gd")
const SwordLookConfig := preload("res://scripts/config/sword_look_config.gd")
const ULUN_SCENE := "res://scenes/ulun.tscn"
const PlayerConfig := preload("res://scripts/config/player_config.gd")

var _world: Node3D


func _cfg() -> Resource:
	return SwordLookConfig.new()


func test_the_resting_roll_is_the_views_own_roll() -> void:
	var cfg := _cfg()
	var pose := HeldSword.pose(cfg, "side", false, -1.0, -1.0, Vector2.RIGHT)
	assert_almost(pose["roll"], cfg.side_roll, 0.001, "standing still")
	assert_eq(pose["offset"], cfg.side_offset, "and its own offset")


func test_the_back_views_hold_the_sword_behind_and_the_front_views_in_front() -> void:
	var cfg := _cfg()
	assert_true(HeldSword.pose(cfg, "back", false, -1.0, -1.0, Vector2.UP)["behind"], "back is behind")
	assert_true(HeldSword.pose(cfg, "back_side", false, -1.0, -1.0, Vector2.UP)["behind"], "back-side is behind")
	assert_false(HeldSword.pose(cfg, "front", false, -1.0, -1.0, Vector2.UP)["behind"], "front is in front")


func test_a_flipped_view_mirrors_the_offset_and_the_roll() -> void:
	var cfg := _cfg()
	var right := HeldSword.pose(cfg, "side", false, -1.0, -1.0, Vector2.RIGHT)
	var left := HeldSword.pose(cfg, "side", true, -1.0, -1.0, Vector2.LEFT)
	assert_almost(left["offset"].x, -right["offset"].x, 0.0001, "offset mirrored")
	assert_almost(left["offset"].y, right["offset"].y, 0.0001, "same height")
	assert_almost(left["roll"], -right["roll"], 0.0001, "roll mirrored")


func test_walking_sways_within_the_amount_and_repeats_with_the_cycle() -> void:
	var cfg := _cfg()
	var rest: float = cfg.side_roll
	var highest := -999.0
	var lowest := 999.0
	for i in 40:
		var roll: float = HeldSword.pose(cfg, "side", false, i / 40.0, -1.0, Vector2.RIGHT)["roll"]
		highest = maxf(highest, roll)
		lowest = minf(lowest, roll)
	assert_true(highest <= rest + cfg.sway_roll_degrees + 0.01 and lowest >= rest - cfg.sway_roll_degrees - 0.01, "stays within the sway")
	assert_true(highest - lowest > cfg.sway_roll_degrees, "and really moves")
	assert_almost(HeldSword.pose(cfg, "side", false, 0.0, -1.0, Vector2.RIGHT)["roll"], HeldSword.pose(cfg, "side", false, 1.0, -1.0, Vector2.RIGHT)["roll"], 0.001, "repeats with the cycle")


func test_a_swing_toward_screen_right_sweeps_across_right() -> void:
	var cfg := _cfg()
	var start: float = HeldSword.pose(cfg, "side", false, -1.0, 0.0, Vector2.RIGHT)["roll"]
	var middle: float = HeldSword.pose(cfg, "side", false, -1.0, 0.5, Vector2.RIGHT)["roll"]
	var end: float = HeldSword.pose(cfg, "side", false, -1.0, 0.999, Vector2.RIGHT)["roll"]
	assert_almost(start, 90.0 - cfg.sweep_arc_degrees / 2.0, 0.01, "starts on one side of 'right'")
	assert_true(end > 90.0 + cfg.sweep_arc_degrees / 2.0 - 2.0, "ends on the other side")
	assert_true(start < 90.0 and middle > start and middle < end and end > 90.0, "passes across right (90 degrees)")
	var up: float = HeldSword.pose(cfg, "side", false, -1.0, 0.0, Vector2.UP)["roll"]
	assert_almost(up, 0.0 - cfg.sweep_arc_degrees / 2.0, 0.01, "looking up the sweep is centred on 'up'")


func test_the_sword_shows_only_when_he_can_attack_and_ends_at_rest_after_a_swing() -> void:
	var ulun := await _spawn()
	ulun.can_attack = func() -> bool: return false
	await _frames(3)
	assert_false(ulun.held_sword.visible, "no sword in hand without the sword")
	ulun.can_attack = func() -> bool: return true
	await _frames(3)
	assert_true(ulun.held_sword.visible, "shown with it")
	var rest: float = ulun.held_sword.last_pose["roll"]
	ulun.held_sword.start_sweep(Vector2.RIGHT)
	await _frames(4)
	assert_true(absf(ulun.held_sword.last_pose["roll"] - rest) > 5.0, "mid-sweep it has moved off its rest")
	await _frames(roundi((ConfigStore.sword_look.sweep_seconds + 0.2) * 60.0))
	assert_almost(ulun.held_sword.last_pose["roll"], rest, 0.5, "back at rest after the sweep time")
	_cleanup()


func test_the_sword_goes_behind_ulun_looking_away_and_in_front_looking_toward_the_camera() -> void:
	var ulun := await _spawn()
	var camera := _world.get_viewport().get_camera_3d()
	var toward := Vector2(camera.global_basis.z.x, camera.global_basis.z.z).normalized()
	ulun.look.hold = -toward
	await _frames(30)
	assert_eq(ulun.facing.view, "back", "he looks away from the camera")
	var behind: float = camera.global_basis.z.dot(ulun.held_sword.global_position - ulun.global_position)
	assert_true(behind < -0.1, "farther from the camera than Ulun (%s)" % behind)
	ulun.look.hold = toward
	await _frames(30)
	assert_eq(ulun.facing.view, "front", "now toward it")
	var front: float = camera.global_basis.z.dot(ulun.held_sword.global_position - ulun.global_position)
	assert_true(front > 0.1, "nearer the camera than Ulun (%s)" % front)
	_cleanup()


func test_a_missing_picture_falls_back_to_a_plain_blade_with_no_error() -> void:
	var sword: Node3D = HeldSword.new()
	sword.config = _cfg()
	sword.picture_path = "res://assets/characters/no_such_sword.png"
	tree.root.add_child(sword)
	assert_false(sword.uses_picture, "no picture")
	assert_true(sword.get_node("Picture") is MeshInstance3D, "a plain quad stands in")
	sword.queue_free()
	await tree.process_frame


func _spawn() -> CharacterBody3D:
	_world = Node3D.new()
	tree.root.add_child(_world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees = Vector3(-35.264, 45, 0)
	camera.position = Vector3(15, 15, 15)
	_world.add_child(camera)
	camera.make_current()
	var ulun: CharacterBody3D = load(ULUN_SCENE).instantiate()
	ulun.config = PlayerConfig.new()
	_world.add_child(ulun)
	await _frames(2)
	return ulun


func _frames(count: int) -> void:
	for i in count:
		await tree.physics_frame


func _cleanup() -> void:
	if _world:
		_world.queue_free()
		_world = null
