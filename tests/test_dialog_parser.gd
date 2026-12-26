extends "res://tests/test_case.gd"
## Dialog files cut into scenes, lines, choices, events and notes.

const Parser := preload("res://scripts/dialog/dialog_parser.gd")


func test_a_scene_with_two_lines_keeps_them_in_order() -> void:
	var parsed := Parser.parse("[a]\nULUN: Hello.\nÑAY: Hi, {Ulun}.\n", "x.txt")
	assert_eq(parsed.errors, [] as Array[String], "no errors")
	var items: Array = parsed.scenes["a"]["items"]
	assert_eq(items.size(), 2, "two items")
	assert_eq(items[0]["speaker"], "ULUN", "first speaker")
	assert_eq(items[0]["text"], "Hello.", "first text")
	assert_eq(items[1]["speaker"], "ÑAY", "second speaker keeps its accent")
	assert_eq(items[1]["text"], "Hi, {Ulun}.", "tags stay in the text for the box")
	assert_eq(items[1]["line"], 3, "line number is kept")


func test_a_choice_names_the_scene_each_option_plays() -> void:
	var parsed := Parser.parse("[a]\n> choice: Take it -> b | Leave it -> c\n", "x.txt")
	assert_eq(parsed.errors, [] as Array[String], "no errors")
	var choice: Dictionary = parsed.scenes["a"]["items"][0]
	assert_eq(choice["type"], "choice", "a choice")
	assert_eq(choice["options"].size(), 2, "two options")
	assert_eq(choice["options"][0], {"label": "Take it", "scene": "b"}, "first option")
	assert_eq(choice["options"][1], {"label": "Leave it", "scene": "c"}, "second option")


func test_a_tagged_direction_is_an_event_and_never_a_line() -> void:
	var parsed := Parser.parse("[a]\n# [shake] the ground shakes\n# just a note\n", "x.txt")
	var items: Array = parsed.scenes["a"]["items"]
	assert_eq(items[0]["type"], "event", "tagged is an event")
	assert_eq(items[0]["name"], "shake", "event name")
	assert_eq(items[0]["note"], "the ground shakes", "the prose stays for the reader")
	assert_eq(items[1]["type"], "note", "untagged is a note")
	assert_eq(items[1]["text"], "just a note", "note text")


func test_goto_carries_its_argument() -> void:
	var parsed := Parser.parse("[a]\n# [goto b]\n# [set stairs_open] opens\n", "x.txt")
	var items: Array = parsed.scenes["a"]["items"]
	assert_eq(items[0]["name"], "goto", "goto")
	assert_eq(items[0]["args"], ["b"] as Array[String], "its argument")
	assert_eq(items[1]["args"], ["stairs_open"] as Array[String], "set's flag")


func test_a_note_that_mentions_a_scene_in_brackets_later_is_still_a_note() -> void:
	var parsed := Parser.parse("[a]\n# Ulun turns back; continues to [ruins_sword_wakes]\n", "x.txt")
	assert_eq(parsed.scenes["a"]["items"][0]["type"], "note", "a note")


func test_a_line_before_any_scene_is_an_error_with_its_number() -> void:
	var parsed := Parser.parse("ULUN: lost\n[a]\nULUN: ok\n", "x.txt")
	assert_eq(parsed.errors.size(), 1, "one error")
	assert_true(parsed.errors[0].contains("x.txt:1"), parsed.errors[0])


func test_a_choice_option_without_an_arrow_names_the_line() -> void:
	var parsed := Parser.parse("[a]\nULUN: hi\n> choice: Take it | Leave it\n", "x.txt")
	assert_true(parsed.errors.size() >= 1, "errors")
	assert_true(parsed.errors[0].contains("x.txt:3"), parsed.errors[0])
	assert_true(parsed.errors[0].contains("Take it"), "names the option")


func test_a_line_that_is_not_a_speaker_line_is_an_error() -> void:
	var parsed := Parser.parse("[a]\nthis is just text\n", "x.txt")
	assert_true(parsed.errors[0].contains("x.txt:2"), parsed.errors[0])


func test_a_scene_defined_twice_in_a_file_is_an_error() -> void:
	var parsed := Parser.parse("[a]\nULUN: one\n[a]\nULUN: two\n", "x.txt")
	assert_true(parsed.errors[0].contains("x.txt:3"), parsed.errors[0])
	assert_eq(parsed.scenes["a"]["items"][0]["text"], "one", "the first one is kept")


func test_blank_lines_and_windows_line_endings_are_fine() -> void:
	var parsed := Parser.parse("[a]\r\n\r\nULUN: hi\r\n\r\n", "x.txt")
	assert_eq(parsed.errors, [] as Array[String], "no errors")
	assert_eq(parsed.scenes["a"]["items"][0]["text"], "hi", "no stray carriage return")


func test_a_line_can_carry_when_and_unless_flags_that_are_not_part_of_its_text() -> void:
	var parsed := Parser.parse("[a]\nULUN: Hello. @when has_sword,seen:x @unless left_it\n", "x.txt")
	assert_eq(parsed.errors, [] as Array[String], "no errors")
	var item: Dictionary = parsed.scenes["a"]["items"][0]
	assert_eq(item["text"], "Hello.", "the flags are cut from the text")
	assert_eq(item["when"], ["has_sword", "seen:x"], "when flags")
	assert_eq(item["unless"], ["left_it"], "unless flags")


func test_an_event_can_carry_a_condition_too() -> void:
	var parsed := Parser.parse("[a]\n# [goto b] on to the guide @when ruins_collapsed\n", "x.txt")
	var item: Dictionary = parsed.scenes["a"]["items"][0]
	assert_eq(item["type"], "event", "still an event")
	assert_eq(item["args"], ["b"] as Array[String], "args are untouched")
	assert_eq(item["when"], ["ruins_collapsed"], "the condition is read")


func test_a_line_without_conditions_has_no_condition_keys() -> void:
	var parsed := Parser.parse("[a]\nULUN: Hello.\n", "x.txt")
	var item: Dictionary = parsed.scenes["a"]["items"][0]
	assert_false(item.has("when") or item.has("unless"), "nothing added")


func test_a_condition_without_a_flag_is_an_error_naming_the_line() -> void:
	var parsed := Parser.parse("[a]\nULUN: Hello. @when\n", "x.txt")
	assert_true(parsed.errors.size() == 1 and parsed.errors[0].begins_with("x.txt:2:"), "one error naming line 2")


func test_a_spirit_mark_is_kept_on_the_line_and_not_in_its_text() -> void:
	var parsed := Parser.parse("[a]\nULUN: One. @spirit voice\nULUN: Two. @spirit faint @when x\nULUN: Three. @when x @spirit faint\nULUN: Four.\n", "x.txt")
	assert_eq(parsed.errors, [] as Array[String], "no errors")
	var items: Array = parsed.scenes["a"]["items"]
	assert_eq(items.map(func(item: Dictionary) -> String: return item["text"]), ["One.", "Two.", "Three.", "Four."], "texts")
	assert_eq(items.map(func(item: Dictionary) -> String: return item.get("spirit", "")), ["voice", "faint", "faint", ""], "marks")
	assert_eq(items[1]["when"], ["x"], "with a condition after it")
	assert_eq(items[2]["when"], ["x"], "with a condition before it")


func test_a_spirit_mark_that_is_unknown_or_not_on_a_line_is_an_error() -> void:
	var parsed := Parser.parse("[a]\nULUN: One. @spirit loud\nULUN: Two. @spirit\n# [shake] note @spirit faint\n", "x.txt")
	assert_eq(parsed.errors.size(), 3, "three errors")
	for i in 3:
		assert_true(parsed.errors[i].begins_with("x.txt:%d:" % (i + 2)), parsed.errors[i])
