extends "res://tests/test_case.gd"
## Villagers: pictures, who can be talked to, and the scene they play.

const VillagerScene := preload("res://scenes/villager.tscn")
const Story := preload("res://scripts/story/story_flags.gd")
const Villager := preload("res://scripts/npc/villager.gd")

var _nodes: Array[Node] = []


func _villager(id: String, at: Vector3, scenes: Array[Dictionary] = []) -> Villager:
	var villager: Villager = VillagerScene.instantiate()
	villager.id = id
	villager.scenes = scenes
	villager.position = at
	tree.root.add_child(villager)
	_nodes.append(villager)
	return villager


func _cleanup() -> void:
	for node in _nodes:
		node.queue_free()
	_nodes.clear()


func test_a_villager_uses_the_picture_named_from_its_id() -> void:
	var nay := _villager("Ñay", Vector3.ZERO)
	assert_true(nay.uses_picture(), "Ñay has nay_front.png")
	assert_eq(nay.shown_picture(), "front", "front while idle")
	var nobody := _villager("Nobody", Vector3.ZERO)
	assert_false(nobody.uses_picture(), "Nobody has no picture")
	assert_true(nobody.get_node_or_null("StandIn") != null, "a capsule stands in")
	_cleanup()


func test_a_sitting_villager_keeps_its_picture_and_talks_from_lower_down() -> void:
	var kalnal := _villager("Kalnal", Vector3.ZERO)
	var standing: float = kalnal.head_height()
	kalnal.sit(ImageTexture.create_from_image(Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)), 1.25, 0.42, 1.2)
	assert_eq(kalnal.shown_picture(), "sit", "the sitting picture")
	kalnal.face(Vector3(2.0, 0.0, 0.0))
	kalnal.stop_facing()
	assert_eq(kalnal.shown_picture(), "sit", "he does not stand up to talk")
	assert_true(kalnal.head_height() > 0.0 and kalnal.head_height() < standing, "his head is lower, above the floor")
	_cleanup()


func test_a_villager_is_a_solid_npc_and_never_an_enemy() -> void:
	var villager := _villager("Ñay", Vector3.ZERO)
	assert_true(villager.is_in_group("npcs"), "in npcs")
	assert_false(villager.is_in_group("enemies"), "not in enemies")
	assert_eq(villager.collision_layer, 1 << (ConfigStore.level.solid_layer - 1), "solid only")
	_cleanup()


func test_ulun_can_talk_to_a_villager_one_tile_away_that_he_looks_at() -> void:
	var villager := _villager("Ñay", Vector3(5.5, 0, 5.5))
	var cfg: Resource = ConfigStore.npc
	assert_true(Villager.can_talk(Vector2(4.5, 5.5), Vector2.RIGHT, villager.ground_position(), cfg), "close and looking")
	assert_false(Villager.can_talk(Vector2(4.5, 5.5), Vector2.LEFT, villager.ground_position(), cfg), "looking away")
	assert_false(Villager.can_talk(Vector2(2.5, 5.5), Vector2.RIGHT, villager.ground_position(), cfg), "three tiles away")
	_cleanup()


func test_with_two_villagers_in_range_the_one_nearer_the_look_direction_is_picked() -> void:
	var straight := _villager("Ñay", Vector3(5.5, 0, 5.5))
	var aside := _villager("Yalan", Vector3(5.0, 0, 6.3))
	var picked := Villager.pick([aside, straight], Vector2(4.5, 5.5), Vector2.RIGHT, ConfigStore.npc)
	assert_true(picked == straight, "the one straight ahead")
	assert_true(Villager.pick([], Vector2.ZERO, Vector2.RIGHT, ConfigStore.npc) == null, "nobody to pick")
	_cleanup()


func test_the_first_scene_whose_conditions_pass_is_current() -> void:
	var scenes: Array[Dictionary] = [
		{"scene": "after", "when": ["has_sword"], "unless": []},
		{"scene": "before", "when": [], "unless": []},
	]
	var villager := _villager("Ñay", Vector3.ZERO, scenes)
	var story := Story.new()
	assert_eq(villager.current_scene(story), "before", "before the sword")
	story.set_flag("has_sword")
	assert_eq(villager.current_scene(story), "after", "after the sword")
	_cleanup()


func test_a_villager_with_no_matching_scene_has_none() -> void:
	var scenes: Array[Dictionary] = [{"scene": "x", "when": ["never"], "unless": []}]
	assert_eq(_villager("Ñay", Vector3.ZERO, scenes).current_scene(Story.new()), "", "none")
	_cleanup()


func test_a_talking_villager_faces_ulun_with_its_side_picture_flipped_when_he_is_to_the_left() -> void:
	var camera := Camera3D.new()
	camera.rotation_degrees = Vector3(-35.264, 45, 0)
	tree.root.add_child(camera)
	camera.make_current()
	_nodes.append(camera)
	var villager := _villager("Ñay", Vector3(5, 0, 5))
	var right := camera.global_basis.x
	villager.face(villager.global_position + right * 2.0)
	assert_eq(villager.wanted_view, "side", "looks right, so the side view")
	assert_eq(villager.shown_picture(), "side", "the side picture")
	assert_false(villager.is_flipped(), "Ulun is to the right, not flipped")
	villager.face(villager.global_position - right * 2.0)
	assert_true(villager.is_flipped(), "Ulun is to the left, flipped")
	villager.stop_facing()
	assert_eq(villager.shown_picture(), "front", "back to the front picture")
	assert_false(villager.is_flipped(), "unflipped")
	_cleanup()


func test_the_head_is_as_high_as_the_configured_height() -> void:
	var villager := _villager("Ñay", Vector3.ZERO)
	assert_eq(villager.head_height(), ConfigStore.npc.height_tiles, "head height")
	_cleanup()


func test_a_villager_turns_toward_ulun_in_eight_directions_and_uses_the_side_picture_until_a_diagonal_is_drawn() -> void:
	var camera := Camera3D.new()
	camera.rotation_degrees = Vector3(-35.264, 45, 0)
	tree.root.add_child(camera)
	camera.make_current()
	_nodes.append(camera)
	var villager := _villager("Ñay", Vector3(5, 0, 5))
	var right := camera.global_basis.x
	var down := camera.global_basis.z # toward the viewer on the ground
	right.y = 0.0
	down.y = 0.0
	var cases := {
		"front": [down, false], "back": [-down, false],
		"front_side": [right + down, false], "back_side": [right - down, false],
	}
	for expected in cases:
		villager.face(villager.global_position + cases[expected][0].normalized() * 2.0)
		assert_eq(villager.wanted_view, expected, "Ulun is toward the %s" % expected)
		assert_eq(villager.is_flipped(), cases[expected][1] and expected != "back" and expected != "front", "%s flip" % expected)
	villager.face(villager.global_position + (-right + down).normalized() * 2.0)
	assert_eq(villager.wanted_view, "front_side", "down-left is the front diagonal")
	assert_true(villager.is_flipped(), "mirrored for the left")
	var drawn := villager.shown_picture()
	assert_true(drawn == "side" or drawn == "front_side", "side until the diagonal exists, then the diagonal (%s)" % drawn)
	_cleanup()
