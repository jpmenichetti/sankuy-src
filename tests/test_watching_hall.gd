extends "res://tests/test_case.gd"
## The watching statues' rule: never a change in the cone.

const WatchingHall := preload("res://scripts/props/watching_hall.gd")
const Statue := preload("res://scripts/props/watching_statue.gd")
const Pose := Statue.Pose


class Stub:
	var pose := 0
	var flipped := false
	var changes := 0
	var frozen := 0

	func move_toward_pose(new_pose: int, left: bool, _delta: float) -> bool:
		changes += int(pose != new_pose or flipped != left)
		pose = new_pose
		flipped = left
		return true

	func freeze() -> void:
		frozen += 1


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


func _real_statue() -> Statue:
	var statue := Statue.new()
	statue.setup(Vector2i(1, 1), ConfigStore.puzzle, 1)
	return statue


func test_it_goes_through_the_pictures_between_two_poses() -> void:
	var statue := _real_statue()
	var steps := [statue.step]
	for i in 100:
		var there := statue.move_toward_pose(Pose.LIFTED, true, ConfigStore.puzzle.statue_step_seconds / 2.0)
		if steps[-1] != statue.step:
			steps.append(statue.step)
		if there:
			break
	assert_eq(steps, [0, 1, 2, 3, 4, 5, 6, 7], "one after the other")
	assert_eq(statue.pose, Pose.LIFTED)
	assert_true(statue.flipped)
	statue.free()


func test_caught_halfway_it_stops_and_later_goes_on() -> void:
	var statue := _real_statue()
	var hall := WatchingHall.new([statue], 0.0)
	hall.wanted = Pose.RAISED
	assert_eq(hall.tick([false], [false], ConfigStore.puzzle.statue_step_seconds * 1.2), 1, "it begins")
	assert_eq(statue.step, 1)
	for i in 60:
		assert_eq(hall.tick([true], [true], 0.1), 0)
	assert_eq(statue.step, 1, "still halfway, in the light")
	assert_eq(statue.pose, Pose.BOWED, "the last pose it reached")
	for i in 60:
		hall.tick([false], [false], 0.1)
	assert_eq(statue.pose, Pose.RAISED)
	statue.free()


func test_to_face_the_other_way_it_first_looks_straight_ahead() -> void:
	var statue := _real_statue()
	statue.take_pose(Pose.RAISED, false)
	var lowest := statue.step
	var seconds := 0.0
	while not statue.move_toward_pose(Pose.RAISED, true, 0.02) and seconds < 10.0:
		seconds += 0.02
		lowest = mini(lowest, statue.step)
	assert_eq(lowest, 0)
	assert_true(statue.flipped)
	assert_true(seconds <= statue.longest_move_seconds(), "no longer than it says")
	statue.free()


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
