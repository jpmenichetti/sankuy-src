extends "res://tests/test_case.gd"
## The watching statues' rule: never a change in the cone.

const WatchingHall := preload("res://scripts/props/watching_hall.gd")
const Statue := preload("res://scripts/props/watching_statue.gd")
const Pose := Statue.Pose


class Stub:
	var pose := 0
	var flipped := false
	var changes := 0

	func take_pose(new_pose: int, left: bool) -> void:
		pose = new_pose
		flipped = left
		changes += 1


func _hall() -> RefCounted:
	return WatchingHall.new([Stub.new(), Stub.new()], 0.25)


func test_a_statue_in_the_cone_never_changes() -> void:
	var hall := _hall()
	for pose in [Pose.RAISED, Pose.LIFTED]:
		hall.wanted = pose
		for i in 600:
			hall.tick([true, false], [i % 2 == 0, false], 1.0 / 60.0)
		assert_eq(hall.statues[0].pose, Pose.BOWED, "watched")
		assert_eq(hall.statues[1].pose, pose, "not watched")
	assert_eq(hall.statues[0].changes, 0, "not even its side")


func test_it_changes_only_after_a_moment_out_of_the_cone() -> void:
	var hall := _hall()
	hall.wanted = Pose.RAISED
	assert_eq(hall.tick([false, true], [false, false], 0.2), 0, "too soon")
	hall.tick([true, true], [false, false], 0.01)
	assert_eq(hall.tick([false, true], [false, false], 0.2), 0, "a glance starts it over")
	assert_eq(hall.tick([false, true], [true, false], 0.1), 1, "now")
	assert_true(hall.statues[0].flipped, "toward the sword")


func test_bowed_statues_stay_as_they_are() -> void:
	var hall := _hall()
	for i in 60:
		assert_eq(hall.tick([false, false], [true, true], 0.1), 0)
	assert_eq(hall.statues[0].changes, 0)


func test_a_missing_picture_is_built_from_blocks_with_the_same_poses() -> void:
	var statue := Statue.new()
	statue.setup(Vector2i(1, 1), ConfigStore.puzzle, 1, ["res://none.png"])
	assert_false(statue.uses_picture(), "a stand-in")
	assert_eq(statue.card(), {}, "with no picture to light")
	for pose in [Pose.RAISED, Pose.LIFTED]:
		statue.take_pose(pose, true)
		assert_true(statue.flipped, "it can face left")
	statue.show_light(0.2)
	statue.free()


func test_the_real_pictures_light_and_flip() -> void:
	var statue := Statue.new()
	statue.setup(Vector2i(1, 1), ConfigStore.puzzle, 1)
	assert_true(statue.uses_picture(), "the pictures are there")
	statue.show_light(0.3)
	assert_almost(statue.brightness(), 0.3, 0.001, "as dark as the room")
	statue.free()
