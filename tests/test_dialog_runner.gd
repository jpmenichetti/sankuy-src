extends "res://tests/test_case.gd"
## The dialog runner with a fake box and a fake event handler, so the rules
## are checked without any UI.

const StoreScript := preload("res://scripts/dialog/dialog_store.gd")
const Runner := preload("res://scripts/dialog/dialog_runner.gd")
const Story := preload("res://scripts/story/story_flags.gd")
const FIXTURE := "user://runner_fixture"
const TERMS := '{"terms": [{"id": "Ulun", "name": "Ulun", "icon": "🌱", "speaks": true}, {"id": "Ñay", "name": "Ñay", "icon": "🌸", "speaks": true}]}'


class FakeBox extends Control:
	signal line_finished
	signal advance_requested
	signal choice_picked(index: int)
	var shown: Array[String] = []
	var finished := true
	var box_hidden := true
	var options: Array = []
	var highlight_index := 0
	var type_slowly := true

	func show_line(speaker: Dictionary, pieces: Array[Dictionary]) -> void:
		box_hidden = false
		var text := ""
		for piece in pieces:
			text += piece["text"] if piece["kind"] == "text" else piece["name"]
		shown.append("%s: %s" % [speaker.get("name", "?"), text])
		finished = not type_slowly
		options = []

	func is_finished() -> bool:
		return finished

	func finish() -> void:
		if not finished:
			finished = true
			line_finished.emit()

	func hide_box() -> void:
		box_hidden = true

	func show_choice(labels: Array[Array]) -> void:
		box_hidden = false
		options = labels
		highlight_index = 0

	func highlighted() -> int:
		return highlight_index

	func move_highlight(step: int) -> void:
		highlight_index = posmod(highlight_index + step, options.size())


var _events: Array = []
var _messages: Array[String] = []
var _pending_done: Callable
var _known_events: Array[String] = []


func _setup(scenes: String) -> Dictionary:
	var dir := ProjectSettings.globalize_path(FIXTURE)
	DirAccess.make_dir_recursive_absolute(dir)
	for file in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file))
	_write("terms.json", TERMS)
	_write("test.txt", scenes)
	var store := StoreScript.new()
	store.load_from(dir)
	var box := FakeBox.new()
	var story := Story.new()
	_events = []
	_messages = []
	_known_events = []
	var runner := Runner.new(store, box, story, _handle)
	runner.messages = func(text: String) -> void: _messages.append(text)
	return {"store": store, "box": box, "story": story, "runner": runner}


func _handle(event_name: String, args: Array, done: Callable) -> bool:
	if not event_name in _known_events:
		return false
	_events.append([event_name, args])
	_pending_done = done
	return true


func _write(file: String, text: String) -> void:
	var handle := FileAccess.open(FIXTURE.path_join(file), FileAccess.WRITE)
	handle.store_string(text)
	handle.close()


func _cleanup(world: Dictionary) -> void:
	world["store"].free()
	world["box"].free()


func test_a_two_line_scene_plays_with_interact_finishing_then_advancing() -> void:
	var world := _setup("[a]\nULUN: One.\nÑAY: Two.\n")
	var runner: RefCounted = world["runner"]
	var box: FakeBox = world["box"]
	assert_true(runner.play("a"), "starts")
	assert_eq(box.shown, ["Ulun: One."] as Array[String], "line 1 shows")
	runner.interact()
	assert_true(box.finished, "interact while typing finishes the line")
	assert_eq(box.shown.size(), 1, "and doesn't move on")
	runner.interact()
	assert_eq(box.shown, ["Ulun: One.", "Ñay: Two."] as Array[String], "the next interact shows line 2")
	assert_true(runner.is_playing(), "still playing")
	runner.interact()
	runner.interact()
	assert_false(runner.is_playing(), "done")
	assert_true(world["story"].seen("a"), "recorded as seen")
	assert_true(box.box_hidden, "box is box_hidden")
	_cleanup(world)


func test_notes_are_skipped_without_a_pause() -> void:
	var world := _setup("[a]\n# just a note\nULUN: One.\n# another note\n")
	var runner: RefCounted = world["runner"]
	runner.play("a")
	assert_eq(world["box"].shown.size(), 1, "the line shows at once")
	runner.interact()
	runner.interact()
	assert_false(runner.is_playing(), "the trailing note doesn't hold the scene open")
	_cleanup(world)


func test_set_sets_the_flag_and_moves_on() -> void:
	var world := _setup("[a]\n# [set stairs_open]\nULUN: After.\n")
	world["runner"].play("a")
	assert_true(world["story"].has("stairs_open"), "flag set")
	assert_eq(world["box"].shown.size(), 1, "the next line shows without waiting")
	_cleanup(world)


func test_goto_continues_into_the_other_scene_and_both_are_seen() -> void:
	var world := _setup("[a]\nULUN: First.\n# [goto b]\n[b]\nÑAY: Second.\n")
	var runner: RefCounted = world["runner"]
	runner.play("a")
	runner.interact()
	runner.interact()
	assert_eq(world["box"].shown, ["Ulun: First.", "Ñay: Second."] as Array[String], "goes straight on")
	runner.interact()
	runner.interact()
	assert_false(runner.is_playing(), "done")
	assert_true(world["story"].seen("a") and world["story"].seen("b"), "both seen")
	_cleanup(world)


func test_an_unknown_event_shows_one_message_and_the_scene_continues() -> void:
	var world := _setup("[a]\n# [explode] boom\nULUN: Still here.\n")
	world["runner"].play("a")
	assert_eq(_messages.size(), 1, "one message")
	assert_true(_messages[0].contains("explode"), _messages[0])
	assert_eq(world["box"].shown, ["Ulun: Still here."] as Array[String], "the scene went on")
	_cleanup(world)


func test_a_known_event_holds_the_scene_until_the_game_says_it_is_done() -> void:
	var world := _setup("[a]\nULUN: Before.\n# [shake] rumble\nULUN: After.\n")
	_known_events.append("shake")
	var runner: RefCounted = world["runner"]
	runner.play("a")
	runner.interact()
	runner.interact()
	assert_eq(_events.size(), 1, "the event was handed to the game")
	assert_true(world["box"].box_hidden, "the box is box_hidden meanwhile")
	runner.interact()
	assert_eq(world["box"].shown.size(), 1, "interact doesn't skip an event")
	_pending_done.call()
	assert_eq(world["box"].shown.size(), 2, "the next line shows once the event is done")
	_cleanup(world)


func test_asking_for_a_scene_that_does_not_exist_shows_a_message_and_starts_nothing() -> void:
	var world := _setup("[a]\nULUN: hi\n")
	var started := [0]
	world["runner"].scene_started.connect(func(_id: String) -> void: started[0] += 1)
	assert_false(world["runner"].play("nope"), "not started")
	assert_true(_messages[0].contains("nope"), _messages[0])
	assert_eq(started[0], 0, "nothing started")
	assert_false(world["runner"].is_playing(), "idle")
	_cleanup(world)


func test_starting_a_scene_while_one_plays_is_ignored() -> void:
	var world := _setup("[a]\nULUN: One.\n[b]\nÑAY: Other.\n")
	var runner: RefCounted = world["runner"]
	runner.play("a")
	assert_false(runner.play("b"), "ignored")
	assert_eq(world["box"].shown, ["Ulun: One."] as Array[String], "still the first scene")
	_cleanup(world)


func test_scene_started_and_finished_are_announced() -> void:
	var world := _setup("[a]\nULUN: One.\n")
	var log: Array[String] = []
	world["runner"].scene_started.connect(func(id: String) -> void: log.append("start " + id))
	world["runner"].scene_finished.connect(func(id: String) -> void: log.append("end " + id))
	world["runner"].play("a")
	world["runner"].interact()
	world["runner"].interact()
	assert_eq(log, ["start a", "end a"] as Array[String], "in order")
	_cleanup(world)


func test_a_choice_plays_the_picked_options_scene() -> void:
	var world := _setup("[a]\nULUN: Well?\n> choice: Take it -> b | Leave it -> c\n[b]\nÑAY: Taken.\n[c]\nÑAY: Left.\n")
	var runner: RefCounted = world["runner"]
	var box: FakeBox = world["box"]
	runner.play("a")
	runner.interact()
	runner.interact()
	assert_eq(box.options.size(), 2, "both options show")
	runner.move_choice(1)
	runner.interact()
	assert_eq(box.shown.back(), "Ñay: Left.", "the second option's scene plays")
	assert_true(world["story"].seen("a"), "the scene with the choice is seen")
	_cleanup(world)


func test_a_click_on_an_option_plays_that_scene() -> void:
	var world := _setup("[a]\n> choice: Take it -> b | Leave it -> c\n[b]\nÑAY: Taken.\n[c]\nÑAY: Left.\n")
	world["runner"].play("a")
	world["box"].choice_picked.emit(0)
	assert_eq(world["box"].shown.back(), "Ñay: Taken.", "the first option's scene plays")
	_cleanup(world)


func test_skipping_passes_over_the_lines_but_still_sets_flags_and_records_the_scene() -> void:
	var world := _setup("[a]\nULUN: One.\nÑAY: Two.\n# [set seen_it]\nULUN: Three.\n")
	var runner: RefCounted = world["runner"]
	runner.play("a")
	runner.skip()
	assert_false(runner.is_playing(), "the scene ended")
	assert_true(world["story"].has("seen_it"), "the flag was set on the way")
	assert_true(world["story"].seen("a"), "recorded as seen")
	assert_eq(world["box"].shown.size(), 1, "only the first line was ever shown")
	_cleanup(world)


func test_skipping_waits_for_a_game_event_then_carries_on() -> void:
	var world := _setup("[a]\nULUN: One.\n# [shake] rumble\nULUN: Two.\n")
	_known_events.append("shake")
	var runner: RefCounted = world["runner"]
	runner.play("a")
	runner.skip()
	assert_true(runner.is_playing(), "held by the event")
	_pending_done.call()
	assert_false(runner.is_playing(), "then finished without showing line two")
	assert_eq(world["box"].shown.size(), 1, "line two was skipped")
	_cleanup(world)


func test_the_runner_says_who_is_speaking() -> void:
	var world := _setup("[a]\nÑAY: Hi.\n")
	world["runner"].play("a")
	assert_eq(world["runner"].current_speaker, "Ñay", "the speaker's name ID")
	_cleanup(world)


func test_a_line_with_a_condition_plays_only_when_its_flags_pass() -> void:
	var world := _setup("[a]\nULUN: Always.\nULUN: Only with sword. @when has_sword\nULUN: Only without. @unless has_sword\n")
	var runner: RefCounted = world["runner"]
	var box: FakeBox = world["box"]
	runner.play("a")
	while runner.is_playing():
		runner.interact()
	assert_eq(box.shown, ["Ulun: Always.", "Ulun: Only without."] as Array[String], "the sword line is passed over")
	world["story"].set_flag("has_sword")
	runner.play("a")
	while runner.is_playing():
		runner.interact()
	assert_eq(box.shown.slice(2), ["Ulun: Always.", "Ulun: Only with sword."] as Array[String], "now the other way round")
	_cleanup(world)


func test_a_goto_with_a_condition_is_taken_only_when_its_flags_pass() -> void:
	var world := _setup("[a]\n# [goto b] @when left_it\n# [goto c]\n[b]\nULUN: In b.\n[c]\nULUN: In c.\n")
	var runner: RefCounted = world["runner"]
	runner.play("a")
	assert_eq(world["box"].shown, ["Ulun: In c."] as Array[String], "no flag: goes to c")
	while runner.is_playing():
		runner.interact()
	world["story"].set_flag("left_it")
	runner.play("a")
	assert_eq(world["box"].shown.back(), "Ulun: In b.", "flag set: goes to b")
	_cleanup(world)


func test_each_shown_line_is_announced_once_with_its_speaker_and_mark() -> void:
	var world := _setup("[a]\nULUN: One.\nÑAY: Two. @spirit voice\n# [goto b]\n[b]\nÑAY: Three. @spirit faint\n")
	var seen: Array = []
	world["runner"].line_shown.connect(func(speaker: String, mark: String) -> void: seen.append([speaker, mark]))
	world["runner"].play("a")
	for i in 6:
		world["runner"].interact()
	assert_eq(seen, [["Ulun", ""], ["Ñay", "voice"], ["Ñay", "faint"]], "announced")
	_cleanup(world)


func test_skipped_lines_are_not_announced() -> void:
	var world := _setup("[a]\nULUN: One.\nÑAY: Two.\nÑAY: Three. @spirit faint\n")
	var seen: Array = []
	world["runner"].line_shown.connect(func(speaker: String, _mark: String) -> void: seen.append(speaker))
	world["runner"].play("a")
	world["runner"].skip()
	assert_eq(seen, ["Ulun"], "only the line that was on screen")
	_cleanup(world)
