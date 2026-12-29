extends "res://tests/test_case.gd"
## The library book: parsing library/library.txt-shaped text, what shows for a
## story, and the messages for mistakes.

const Book := preload("res://scripts/library/library_book.gd")
const Terms := preload("res://scripts/dialog/terms.gd")
const StoryFlags := preload("res://scripts/story/story_flags.gd")

const TERMS_JSON := '{"terms": [{"id": "Ulun", "name": "Ulun", "icon": "🌱", "speaks": true}, {"id": "Kalnal", "name": "Kalnal", "icon": "🪣", "speaks": true}, {"id": "Yalan", "name": "Yalan", "icon": "🌧️", "speaks": true}]}'


func _terms() -> RefCounted:
	return Terms.parse(TERMS_JSON)


func _real_book() -> RefCounted:
	var terms := Terms.parse(FileAccess.get_file_as_string("res://dialog/terms.json"))
	return Book.parse(FileAccess.get_file_as_string("res://library/library.txt"), "library.txt", terms)


func _story(flags: Array) -> RefCounted:
	var story := StoryFlags.new()
	for flag in flags:
		story.set_flag(flag)
	return story


func _ids(entries: Array[Dictionary]) -> Array:
	return entries.map(func(e: Dictionary) -> String: return e["id"])


func _texts(entry: Dictionary) -> Array:
	return entry["paragraphs"].map(func(pieces: Array) -> String:
		var text := ""
		for piece in pieces:
			text += piece["name"] if piece["kind"] == "name" else piece["text"]
		return text)


func test_a_new_game_shows_only_ulun_with_his_first_paragraph() -> void:
	var book := _real_book()
	assert_eq(book.errors, [], "the real file is clean")
	var shown: Array[Dictionary] = book.visible_entries(_story([]))
	assert_eq(_ids(shown), ["Ulun"], "only Ulun")
	assert_eq(shown[0]["meaning"], "earth-hand", "the meaning of his name")
	assert_eq(shown[0]["paragraphs"].size(), 1, "one paragraph")
	assert_eq(shown[0]["icon"], "🌱", "the icon comes from terms.json")


func test_meeting_nay_adds_her_and_not_her_later_paragraph() -> void:
	var shown: Array[Dictionary] = _real_book().visible_entries(_story(["seen:farm_nay_intro"]))
	assert_eq(_ids(shown), ["Ulun", "Ñay"], "entries in file order")
	assert_eq(shown[1]["paragraphs"].size(), 1, "her first-scale paragraph stays hidden")


func test_the_sword_adds_a_paragraph_below_the_first_and_replaces_nothing() -> void:
	var before: Array[Dictionary] = _real_book().visible_entries(_story([]))
	var after: Array[Dictionary] = _real_book().visible_entries(_story(["has_sword"]))
	var first: Array = _texts(before[0])
	var second: Array = _texts(after[0])
	assert_eq(second.size(), 2, "two paragraphs")
	assert_eq(second[0], first[0], "the first is unchanged and above")


func test_yalan_and_sanki_follow_the_legend_but_only_sanki_follows_the_sword_waking() -> void:
	var legend: Array = _ids(_real_book().visible_entries(_story(["seen:village_yalan_legend"])))
	assert_true("Yalan" in legend and "Sanki" in legend, "the legend shows Yalan and Sanki")
	var skipped: Array = _ids(_real_book().visible_entries(_story(["seen:ruins_sword_wakes"])))
	assert_true("Sanki" in skipped and "Kalunuyki" in skipped, "the sword waking shows Sanki and Kalunuyki")
	assert_false("Yalan" in skipped, "and not Yalan")


func test_a_villager_met_late_shows_every_paragraph_whose_flags_are_set_in_order() -> void:
	var shown: Array[Dictionary] = _real_book().visible_entries(_story(["seen:village_yalan_after"]))
	var yalan = shown.filter(func(e: Dictionary) -> bool: return e["id"] == "Yalan")[0]
	var texts := _texts(yalan)
	assert_eq(texts.size(), 2, "the first-met and the after-the-sword paragraphs")
	assert_true(texts[0].begins_with("She keeps the old stories"), "file order")
	assert_true(texts[1].begins_with("She knew the sword's name"), "file order")


func test_names_in_paragraphs_are_tags_that_show_their_icon() -> void:
	var shown: Array[Dictionary] = _real_book().visible_entries(_story(["seen:village_yalan_legend"]))
	var yalan = shown.filter(func(e: Dictionary) -> bool: return e["id"] == "Yalan")[0]
	var names: Array = yalan["paragraphs"][0].filter(func(p: Dictionary) -> bool: return p["kind"] == "name")
	assert_eq(names.size(), 1, "one name in the paragraph")
	assert_eq(names[0]["icon"], "🪣", "Kalnal's icon")


func test_kalunuyki_shows_as_the_spirit_and_nothing_reveals_him_in_m4b() -> void:
	var book := _real_book()
	var entry = book.entries.filter(func(e: Dictionary) -> bool: return e["id"] == "Kalunuyki")[0]
	assert_eq(entry["picture"], "library_kalunuyki_spirit", "the spirit in plain robes, never his armor")
	var ids := _ids(book.visible_entries(_story(["seen:ruins_sword_wakes"])))
	assert_eq(ids.find("Nilpauyki") + 1, ids.find("Kalunuyki"), "the sword's entry comes just before him")
	for name in ["library_kalunuyki_spirit", "library_nilpauyki"]:
		assert_true(ResourceLoader.exists("res://assets/illustrations/%s.png" % name), name)
	var everything: Array[Dictionary] = book.visible_entries(_story(["has_sword", "seen:farm_nay_intro", "seen:village_yalan_legend", "seen:village_yalan_after", "seen:village_kalnal_before", "seen:village_kalnal_after", "seen:ruins_sword_wakes"]))
	for shown in everything:
		for text in _texts(shown):
			assert_false(text.to_lower().contains("priest") and shown["id"] == "Kalunuyki", "Kalunuyki is not called a priest before the first scale")
			assert_false(text.contains("hills") and text.contains("Sanki"), "no paragraph says the hills are Sanki")


func test_the_first_scale_paragraphs_stay_dormant_until_their_scenes_are_seen() -> void:
	var m4b: Array[Dictionary] = _real_book().visible_entries(_story(["has_sword", "seen:farm_nay_intro", "seen:village_yalan_legend", "seen:village_yalan_after", "seen:village_kalnal_after", "seen:ruins_sword_wakes"]))
	var total := 0
	for shown in m4b:
		total += shown["paragraphs"].size()
	var m5: Array[Dictionary] = _real_book().visible_entries(_story(["has_sword", "seen:farm_nay_intro", "seen:village_yalan_legend", "seen:village_yalan_after", "seen:village_kalnal_after", "seen:ruins_sword_wakes", "seen:village_nay_first_scale", "seen:village_yalan_first_scale", "seen:river_kalnal", "seen:shrine_first_memory", "seen:shrine_scale"]))
	var total_m5 := 0
	for shown in m5:
		total_m5 += shown["paragraphs"].size()
	assert_eq(total_m5 - total, 6, "exactly the six later paragraphs appear with their flags")


func test_mistakes_name_the_file_and_line_and_the_rest_still_loads() -> void:
	var text := "[Ulun]\nmeaning: earth-hand\n@always\nfirst {Nobody} paragraph\n\n[Stranger]\nmeaning: x\n@always\nhello\n\n[Kalnal]\n@always\n\n[Yalan]\nmeaning: rain\n@when a\n"
	var book := Book.parse(text, "library.txt", _terms())
	var joined := "\n".join(book.errors)
	assert_true(joined.contains("library.txt:3: {Nobody} is not in terms.json"), "unknown tag: " + joined)
	assert_true(joined.contains("library.txt:6: [Stranger] is not in terms.json"), "unknown name")
	assert_true(joined.contains("library.txt:11: [Kalnal] has no meaning"), "missing meaning")
	assert_true(joined.contains("library.txt:12: this paragraph has no text"), "empty paragraph")
	assert_true(joined.contains("library.txt:16: this paragraph has no text"), "empty last paragraph")
	var shown: Array[Dictionary] = book.visible_entries(_story([]))
	assert_eq(_ids(shown), ["Ulun"], "the good entry still loads; unknown names never show")


func test_a_line_before_any_name_and_a_bad_paragraph_marker_are_reported() -> void:
	var book := Book.parse("stray\n[Ulun]\nmeaning: m\n@sometimes\ntext\n", "library.txt", _terms())
	var joined := "\n".join(book.errors)
	assert_true(joined.contains("library.txt:1: this line comes before any [Name]"), "stray line")
	assert_true(joined.contains("library.txt:4:"), "bad @ line")


func test_every_name_in_the_real_file_is_in_terms() -> void:
	var book := _real_book()
	for entry in book.entries:
		assert_true(book.terms.terms.has(entry["id"]), "%s is in terms.json" % entry["id"])
	assert_eq(book.entries.size(), 7, "seven characters")
