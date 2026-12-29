extends "res://tests/test_case.gd"
## Front pictures are drawn narrower, by one number per character, so nobody
## seems to grow when turning to the front. Heights never change.

const VillagerScene := preload("res://scenes/villager.tscn")
const Widths := preload("res://scripts/config/character_widths_config.gd")
const LightCard := preload("res://systems/vision/light_card.gd")
const ULUN_SCENE := "res://scenes/ulun.tscn"

var _world: Node3D
var _saved := {}


func test_the_project_file_holds_the_approved_starting_numbers() -> void:
	var widths: Resource = ConfigStore.character_widths
	var wanted := {"ulun": 6.0, "nay": 5.0, "yalan": 7.0, "kalnal": 3.5, "villager_adult": 3.5, "villager_child": 4.0, "kalunuyki_spirit": 0.0}
	for id in wanted:
		assert_almost(widths.scale_for(id, "front"), 1.0 - wanted[id] / 100.0, 0.0001, id)


func test_only_front_pictures_are_narrowed_and_ulun_also_at_the_back() -> void:
	var widths := Widths.new()
	widths.ulun = 10.0
	widths.nay = 10.0
	for view in ["front", "walk_front", "back", "walk_back"]:
		assert_almost(widths.scale_for("ulun", view), 0.9, 0.0001, "ulun " + view)
	for view in ["side", "front_side", "back_side", "walk_side", "walk_front_side", "walk_back_side"]:
		assert_eq(widths.scale_for("ulun", view), 1.0, "ulun " + view)
		assert_eq(widths.scale_for("nay", view), 1.0, "nay " + view)
	assert_almost(widths.scale_for("nay", "front"), 0.9, 0.0001, "nay front")
	assert_eq(widths.scale_for("somebody_new", "front"), 1.0, "a name with no number is drawn as it is")


func test_a_swing_picture_is_as_wide_as_the_standing_one() -> void:
	var widths := Widths.new()
	widths.ulun = 10.0
	for view in ["front", "back"]:
		assert_eq(widths.scale_for("ulun", "swing_" + view), widths.scale_for("ulun", view), view)


func test_a_number_that_is_too_big_is_clamped_and_reported() -> void:
	var widths := Widths.new()
	widths.kalnal = 40.0
	var report := widths.clamp_values()
	assert_eq(widths.kalnal, 15.0, "clamped")
	assert_eq(report.size(), 1, "one line")
	assert_true(report[0].contains("kalnal"), "names the character")


func test_ulun_is_narrower_at_the_front_and_back_standing_and_walking_but_as_tall() -> void:
	_save()
	ConfigStore.character_widths.ulun = 10.0
	var ulun := await _ulun()
	var sprite: AnimatedSprite3D = ulun.get_node("Sprite")
	ulun.hands_empty = true # the pictures without the sword
	for view in ["front", "back", "side", "front_side", "back_side"]:
		var across := 0.9 if view in ["front", "back"] else 1.0
		for moving in [false, true]:
			ulun.facing.view = view
			ulun._moving = moving
			ulun._update_sprite(0.0)
			assert_eq(sprite.animation, StringName(("walk_" if moving else "") + view), "the picture shown")
			assert_almost(sprite.scale.x, across, 0.0001, "%s moving=%s" % [view, moving])
			assert_almost(sprite.scale.y, 1.0, 0.0001, "as tall")
	_cleanup()


func test_the_swing_squash_and_the_hop_come_on_top_of_the_narrowing() -> void:
	_save()
	ConfigStore.character_widths.ulun = 10.0
	var ulun := await _ulun()
	var sprite: AnimatedSprite3D = ulun.get_node("Sprite")
	ulun.hands_empty = true
	ulun.facing.view = "front"
	ulun._moving = false
	ulun._swing_left = 0.1
	ulun._update_sprite(0.01)
	var squash: float = ulun.combat_config.swing_squash
	assert_almost(sprite.scale.x, 0.9 * (1.0 + squash), 0.0001, "swing")
	assert_almost(sprite.scale.y, 1.0 - squash, 0.0001, "swing height")
	ulun._swing_left = 0.0
	ulun._moving = true
	sprite.sprite_frames.remove_animation("walk_front") # as if the art were missing
	ulun._bob_time = 0.0
	ulun._update_sprite(0.5 / ulun.config.bob_hz) # the top of a hop
	assert_almost(sprite.scale.x, 0.9 * (1.0 + ulun.config.walk_squash), 0.001, "hop")
	_cleanup()


func test_every_villager_uses_their_own_number_at_the_front_only() -> void:
	_save()
	var widths: Resource = ConfigStore.character_widths
	var ids := {"nay": 2.0, "yalan": 4.0, "kalnal": 6.0, "villager_adult": 8.0, "villager_child": 10.0}
	_world = Node3D.new()
	tree.root.add_child(_world)
	for slug in ids:
		widths.set(slug, ids[slug])
		var villager: Node = VillagerScene.instantiate()
		if slug.begins_with("villager_"):
			villager.picture_slug = slug
		else:
			villager.id = {"nay": "Ñay", "yalan": "Yalan", "kalnal": "Kalnal"}[slug]
		_world.add_child(villager)
		villager.set_process(false)
		var sprite: AnimatedSprite3D = villager.get_node("Sprite")
		villager._time = 0.0
		villager._process(0.0)
		assert_almost(sprite.scale.x, 1.0 - ids[slug] / 100.0, 0.0001, slug)
		assert_almost(sprite.scale.y, 1.0, 0.0001, "%s is as tall" % slug)
		sprite.play("front_side")
		villager._process(0.0)
		assert_almost(sprite.scale.x, 1.0, 0.0001, "%s on the diagonal" % slug)
	_cleanup()


func test_a_changed_number_shows_on_a_villager_already_standing() -> void:
	_save()
	_world = Node3D.new()
	tree.root.add_child(_world)
	var villager: Node = VillagerScene.instantiate()
	villager.id = "Ñay"
	_world.add_child(villager)
	villager.set_process(false)
	villager._process(0.0)
	var before: float = LightCard.from_sprite(villager.get_node("Sprite"))["half_width"]
	ConfigStore.character_widths.nay = 15.0
	villager._time = 0.0
	villager._process(0.0)
	var after: float = LightCard.from_sprite(villager.get_node("Sprite"))["half_width"]
	assert_almost(after / before, 0.85 / 0.95, 0.001, "her light card narrows with her picture")
	_cleanup()


func test_reloading_the_file_brings_its_number_back() -> void:
	_save()
	ConfigStore.character_widths.nay = 15.0
	ConfigStore.reload_all()
	assert_almost(ConfigStore.character_widths.nay, 5.0, 0.0001, "read from the file again")
	_cleanup()


func test_the_deer_has_no_number() -> void:
	for id in ["deer", "deer_poisoned", "deer_healed", "deer_walk"]:
		assert_eq(ConfigStore.character_widths.scale_for(id, "front"), 1.0, id)


func _ulun() -> CharacterBody3D:
	_world = Node3D.new()
	tree.root.add_child(_world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees = Vector3(-35.264, 45, 0)
	camera.position = Vector3(15, 15, 15)
	_world.add_child(camera)
	camera.make_current()
	var ulun: CharacterBody3D = load(ULUN_SCENE).instantiate()
	_world.add_child(ulun)
	await tree.physics_frame
	ulun.set_physics_process(false)
	return ulun


func _save() -> void:
	for id in Widths.IDS:
		_saved[id] = ConfigStore.character_widths.get(id)


func _cleanup() -> void:
	for id in _saved:
		ConfigStore.character_widths.set(id, _saved[id])
	_saved.clear()
	if _world:
		_world.queue_free()
		_world = null
