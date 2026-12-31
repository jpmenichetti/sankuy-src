extends "res://tests/test_case.gd"
## People blur outside the cone, vanish far away or behind walls, and are
## sharp while they talk.

const PeopleReveal := preload("res://systems/vision/people_reveal.gd")
const PersonPicture := preload("res://systems/vision/person_picture.gd")
const VisionSystem := preload("res://systems/vision/vision_system.gd")
const DrinkingDeer := preload("res://scripts/props/drinking_deer.gd")
const DeerScene := preload("res://scenes/deer.tscn")
const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")
const Visibility := preload("res://systems/vision/visibility.gd")
const RayFan := preload("res://systems/vision/ray_fan.gd")
const Grid := preload("res://scripts/level/level_grid.gd")
const GridCaster := preload("res://tests/grid_caster.gd")


class Person extends Node3D:
	var id := ""
	var talking := false
	var share := -1.0
	var sprite: Sprite3D

	func ground_position() -> Vector2:
		return Vector2(position.x, position.z)

	func person_sprite() -> SpriteBase3D:
		return sprite

	func set_presence(value: float) -> void:
		share = value


class Sight extends Node:
	var visibility: RefCounted
	var vision: Resource
	var cone_color := Color.WHITE

	func cone_values(seen: RefCounted, config: Resource) -> Dictionary:
		return VisionSystem.cone_values(seen, config)

	func outside_dimming() -> float:
		return 0.25


## Ulun at (10.5, 0.5) looking east along a row of 40 tiles, with a wall at
## column 16 of the second row.
func _setup() -> Array:
	var grid := Grid.parse("%sP%s\n%s#%s\n" % [".".repeat(10), ".".repeat(29), ".".repeat(16), ".".repeat(23)], "t")
	var sight := Sight.new()
	sight.vision = ConfigStore.vision
	sight.visibility = Visibility.new()
	RayFan.scan(GridCaster.new(grid), sight.visibility, Vector2(10.5, 0.5), 0.0, ConfigStore.vision)
	var reveal: Node = PeopleReveal.new()
	reveal.vision_system = sight
	# Most tests are about the soft pictures, with nothing remembered.
	reveal.config = ConfigStore.vision.duplicate()
	reveal.config.people_memory_seconds = 0.0
	reveal.set_process(false)
	tree.root.add_child(sight)
	tree.root.add_child(reveal)
	return [reveal, sight]


func _person(at: Vector2) -> Person:
	var person := Person.new()
	person.position = Vector3(at.x, 0.0, at.y)
	person.add_to_group(PeopleReveal.GROUP)
	tree.root.add_child(person)
	return person


func _free(nodes: Array) -> void:
	for node in nodes:
		node.free()


func test_a_person_fades_with_distance_and_vanishes_far_away() -> void:
	var made := _setup()
	var near := _person(Vector2(15.5, 0.5))
	var behind := _person(Vector2(3.5, 0.5))
	var edge := _person(Vector2(21.5, 0.5))
	var far := _person(Vector2(30.5, 0.5))
	made[0].apply(0.0)
	assert_eq(near.share, 1.0, "near")
	assert_eq(behind.share, 1.0, "behind Ulun still shows, softly")
	assert_almost(edge.share, 0.5, 0.01, "halfway between full and gone")
	assert_eq(far.share, 0.0, "far away is not drawn")
	_free([near, behind, edge, far] + made)


func test_walls_hide_a_person_and_the_change_takes_the_fade_time() -> void:
	var made := _setup()
	# Seen from (10.5, 0.5), the wall at (16, 1) covers this spot.
	var person := _person(Vector2(19.5, 2.0))
	made[0].apply(0.0)
	assert_eq(person.share, 0.0, "hidden behind the wall")
	person.position = Vector3(15.5, 0.0, 0.5)
	made[0].apply(ConfigStore.vision.reveal_fade_seconds / 2.0)
	assert_almost(person.share, 0.5, 0.01, "halfway after half the time")
	made[0].apply(ConfigStore.vision.reveal_fade_seconds)
	assert_eq(person.share, 1.0, "then fully there")
	_free([person] + made)


func test_talking_forces_only_someone_who_is_there_and_the_followed_never_vanishes() -> void:
	var made := _setup()
	var far := _person(Vector2(30.5, 0.5))
	far.id = "Kalnal"
	far.talking = true
	made[0].apply(0.0)
	assert_eq(far.share, 0.0, "a shout from far off shows nobody")
	made[0].followed_id = "Kalnal"
	made[0].apply(1.0)
	assert_eq(far.share, 1.0, "the one being followed stays")
	_free([far] + made)


func test_a_person_has_a_sharp_and_a_soft_picture() -> void:
	var made := _setup()
	var person := _person(Vector2(13.5, 0.5))
	var sprite := Sprite3D.new()
	var image := Image.create_empty(64, 128, false, Image.FORMAT_RGBA8)
	image.fill(Color.RED)
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.flip_h = true
	person.add_child(sprite)
	person.sprite = sprite
	person.talking = true
	made[0].apply(0.0)
	var soft: Sprite3D = sprite.get_node("Soft")
	var sharp := sprite.material_override as ShaderMaterial
	assert_eq(sharp.get_shader_parameter("forced"), true, "a talker is sharp")
	assert_eq((soft.material_override as ShaderMaterial).render_priority, PersonPicture.SOFT_PRIORITY, "over the dimming")
	assert_true(soft.flip_h, "it turns with the picture")
	assert_eq(soft.texture.get_height(), 128, "a small copy")
	assert_almost((soft.material_override as ShaderMaterial).get_shader_parameter("blur_share"), ConfigStore.vision.people_blur_share, 0.0001, "blurred")
	assert_almost(soft.pixel_size * soft.texture.get_height(), sprite.pixel_size * 128.0, 0.001, "the same height")
	_free([person] + made)


func test_villagers_are_people_left_clear_by_the_dimming() -> void:
	MessageOverlay.clear_all()
	var game: Node = load("res://scenes/game.tscn").instantiate()
	game.level_name = "village"
	tree.root.add_child(game)
	await tree.physics_frame
	await tree.process_frame
	await tree.process_frame
	var villagers := tree.get_nodes_in_group(PeopleReveal.GROUP)
	assert_true(villagers.size() > 0, "the village has people")
	for villager in villagers:
		assert_false(villager.is_in_group("enemies"), "never an enemy")
		var card: Dictionary = VisionSystem.card_of(villager)
		if card.is_empty():
			continue
		assert_eq(card.get("lit"), true, "the dimming leaves %s to their own picture" % villager.name)
		assert_eq(card["drawn"], game.people.presence_of(villager) > 0.0, "%s drawn only when there" % villager.name)
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func test_a_healed_deer_is_a_person_until_its_herd_leaves() -> void:
	var deer: Node = DeerScene.instantiate()
	tree.root.add_child(deer)
	assert_false(deer.is_in_group(PeopleReveal.GROUP), "a poisoned deer is an enemy")
	deer.show_healed()
	assert_true(deer.is_in_group(PeopleReveal.GROUP), "healed, it is a person")
	deer.set_presence(0.0)
	assert_eq(deer.visuals.reveal_state, EnemyReveal.HIDDEN, "not there")
	deer.set_presence(1.0)
	assert_eq(deer.visuals.reveal_state, EnemyReveal.SHOWN, "there")
	deer.set_reveal(EnemyReveal.HIDDEN)
	assert_false(deer.is_in_group(PeopleReveal.GROUP), "a herd that left is not brought back")
	deer.free()
	var drinking := DrinkingDeer.new()
	drinking.setup({"cell": Vector2i(1, 1), "faces": Vector2i(2, 1), "look": ""}, 0)
	tree.root.add_child(drinking)
	assert_true(drinking.is_in_group(PeopleReveal.GROUP), "the deer at the water is one too")
	drinking.free()


func test_nobody_inside_a_long_cone_fades_out() -> void:
	var made := _setup()
	made[1].visibility.range_tiles = 14.0
	var person := _person(Vector2(23.5, 0.5))
	made[0].apply(0.0)
	assert_eq(person.share, 1.0, "13 tiles away, within the cone's reach")
	_free([person] + made)


func test_far_sight_shows_whoever_he_looks_toward_and_sharp_only_up_close() -> void:
	var made := _setup()
	var seen: RefCounted = made[1].visibility
	RayFan.scan(seen.caster, seen, seen.origin, 0.0, ConfigStore.vision, 14.0, -1.0, 1.0, 40.0)
	var ahead := _person(Vector2(34.5, 0.5))
	ahead.talking = true
	var behind := _person(Vector2(0.5, 0.5))
	made[0].apply(0.0)
	assert_eq(ahead.share, 1.0, "24 tiles ahead is there")
	assert_eq(behind.share, 1.0, "10 tiles behind, as before")
	var values: Dictionary = VisionSystem.cone_values(seen, ConfigStore.vision)
	assert_eq(values["cone_range"], ConfigStore.vision.recognize_tiles, "people and things made out only up close")
	assert_eq(values["ground_range"], 40.0, "the ground is clear far off")
	assert_false(seen.is_point_visible(Vector2(34.5, 0.5)), "the story and enemies still end at the reach")
	_free([ahead, behind] + made)


func test_with_memory_on_a_talker_and_a_followed_person_are_there_unseen() -> void:
	var made := _setup()
	made[0].config.people_memory_seconds = 3.0
	var talker := _person(Vector2(5.5, 0.5))
	var followed := _person(Vector2(4.5, 0.5))
	var other := _person(Vector2(6.5, 0.5))
	talker.talking = true
	followed.id = "kalnal"
	made[0].followed_id = "kalnal"
	made[0].apply(0.0)
	assert_eq(talker.share, 1.0, "talking behind him")
	assert_eq(followed.share, 1.0, "the one he follows")
	assert_eq(other.share, 0.0, "anyone else behind him is not")
	_free([talker, followed, other] + made)


func test_with_memory_on_far_sight_shows_whoever_he_looks_toward() -> void:
	var made := _setup()
	made[0].config.people_memory_seconds = 3.0
	var seen: RefCounted = made[1].visibility
	RayFan.scan(seen.caster, seen, seen.origin, 0.0, ConfigStore.vision, 14.0, -1.0, 1.0, 40.0)
	var ahead := _person(Vector2(34.5, 0.5))
	made[0].apply(0.0)
	assert_eq(ahead.share, 1.0, "24 tiles ahead is there")
	_free([ahead] + made)


func test_someone_he_loses_sight_of_leaves_a_shape_that_fades() -> void:
	var made := _setup()
	made[0].config.people_memory_seconds = 3.0
	var seen: RefCounted = made[1].visibility
	var person := _person(Vector2(15.5, 0.5))
	var sprite := Sprite3D.new()
	var image := Image.create_empty(64, 128, false, Image.FORMAT_RGBA8)
	image.fill(Color.RED)
	sprite.texture = ImageTexture.create_from_image(image)
	person.add_child(sprite)
	person.sprite = sprite
	var never := _person(Vector2(5.5, 0.5))
	made[0].apply(0.0)
	assert_eq(person.share, 1.0, "in the cone")
	assert_eq(never.share, 0.0, "nobody behind him")
	assert_true(made[0].memory_of(person) == null, "no shape while he looks")
	seen.facing = PI
	made[0].apply(1.0)
	var shape: Sprite3D = made[0].memory_of(person)
	assert_true(shape != null, "a shape is left")
	assert_eq(person.share, 0.0, "and the person is gone")
	person.position = Vector3(12.5, 0.0, 0.5)
	made[0].apply(1.0)
	assert_almost(shape.global_position.x, 15.5, 0.01, "it stays where he saw them")
	assert_true(shape.modulate.a < ConfigStore.vision.people_memory_opacity, "fading")
	made[0].apply(1.5)
	assert_true(made[0].memory_of(person) == null, "then gone")
	_free([person, never] + made)


func test_looking_at_an_empty_spot_ends_the_shape() -> void:
	var made := _setup()
	made[0].config.people_memory_seconds = 3.0
	var seen: RefCounted = made[1].visibility
	var person := _person(Vector2(15.5, 0.5))
	var sprite := Sprite3D.new()
	sprite.texture = ImageTexture.create_from_image(Image.create_empty(64, 128, false, Image.FORMAT_RGBA8))
	person.add_child(sprite)
	person.sprite = sprite
	made[0].apply(0.0)
	seen.facing = PI
	made[0].apply(0.1)
	assert_true(made[0].memory_of(person) != null, "a shape")
	person.position = Vector3(30.5, 0.0, 5.0)
	seen.facing = 0.0
	made[0].apply(0.1)
	assert_true(made[0].memory_of(person) == null, "he looks and finds it empty")
	_free([person] + made)
