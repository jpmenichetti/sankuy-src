extends "res://tests/test_case.gd"
## The library screen: what it lists for a story, the two focus regions and the picture fallbacks.

const LibraryScreen := preload("res://scripts/ui/library_screen.gd")
const Book := preload("res://scripts/library/library_book.gd")
const Terms := preload("res://scripts/dialog/terms.gd")
const StoryFlags := preload("res://scripts/story/story_flags.gd")


func _terms() -> RefCounted:
	return Terms.parse(FileAccess.get_file_as_string("res://dialog/terms.json"))


func _story(flags: Array) -> RefCounted:
	var story := StoryFlags.new()
	for flag in flags:
		story.set_flag(flag)
	return story


func _screen(flags: Array, text: String = "") -> Control:
	if text == "":
		text = FileAccess.get_file_as_string("res://library/library.txt")
	var screen := LibraryScreen.new()
	screen.setup(ConfigStore.menu, Book.parse(text, "library.txt", _terms()), _story(flags))
	tree.root.add_child(screen)
	return screen


func _key(action: String) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


func _drop(screen: Control) -> void:
	screen.queue_free()
	await tree.process_frame


func test_a_new_game_lists_only_ulun_with_his_first_paragraphs() -> void:
	var screen := _screen([])
	assert_eq(screen.shown_names, ["Ulun"] as Array[String])
	screen.focus_first()
	assert_eq(screen.selected_name(), "Ulun", "the first entry is selected")
	assert_false(screen.page_text().contains("sword"), "no sword paragraph yet")
	await _drop(screen)


func test_a_later_flag_adds_an_entry_and_a_paragraph() -> void:
	var screen := _screen(["has_sword", "seen:ruins_sword_wakes"])
	assert_true(screen.shown_names.has("Kalunuyki"), "Kalunuyki appears after the sword wakes")
	assert_true(screen.shown_names.has("Sanki"), "Sanki appears too")
	await _drop(screen)


func test_a_listed_name_shows_its_illustration() -> void:
	var screen := _screen([])
	assert_eq(screen.portrait_kind, "illustration")
	await _drop(screen)


func test_a_missing_picture_falls_back_without_failing() -> void:
	var text := "[Ulun]\npicture: no_such_picture\nmeaning: earth-hand\n@always\nHello.\n[Nay]\npicture: nope\nmeaning: x\n@always\nHi.\n"
	var screen := _screen([], text)
	assert_true(screen.portrait_kind in ["character", "plain"], "a fallback was used: " + screen.portrait_kind)
	assert_true(screen.page_text().contains("Hello."), "the text still shows")
	await _drop(screen)


func test_right_enters_the_text_and_left_returns_to_the_list() -> void:
	var screen := _screen([])
	screen.focus_first()
	assert_false(screen.text_has_focus(), "the list has the focus first")
	screen._on_list_input(_key("ui_right"))
	assert_true(screen.text_has_focus(), "right moves into the text")
	screen._on_text_input(_key("ui_left"))
	assert_false(screen.text_has_focus(), "left returns to the list")
	screen._on_list_input(_key("ui_right"))
	screen._on_text_input(_key("ui_cancel"))
	assert_false(screen.text_has_focus(), "cancel also returns to the list")
	await _drop(screen)


func test_an_empty_library_says_so() -> void:
	var screen := _screen([], "[Ulun]\npicture: library_ulun\nmeaning: m\n@when never\nText.\n")
	assert_eq(screen.shown_names.size(), 0)
	assert_eq(screen.selected_name(), "")
	await _drop(screen)
