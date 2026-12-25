extends "res://tests/test_case.gd"
## Names, icons and speakers from dialog/terms.json.

const Terms := preload("res://scripts/dialog/terms.gd")

const JSON_TEXT := '{"terms": [' \
	+ '{"id": "Ñay", "name": "Ñay", "icon": "🌸", "speaks": true},' \
	+ '{"id": "Kalunuyki", "name": "Kalunuyki", "icon": "👁️", "speaks": true},' \
	+ '{"id": "Nilpauyki", "name": "Nilpauyki", "icon": "🗡️", "speaks": false},' \
	+ '{"id": "scale", "name": "scale", "icon": "💠", "speaks": false}]}'


func _terms() -> RefCounted:
	return Terms.parse(JSON_TEXT)


func test_a_speaker_label_matches_its_id_ignoring_case() -> void:
	var problems: Array[String] = []
	assert_eq(_terms().resolve_speaker("ÑAY", "x:1", problems)["id"], "Ñay", "ÑAY is Ñay")
	assert_eq(_terms().resolve_speaker("KALUNUYKI", "x:1", problems)["id"], "Kalunuyki", "KALUNUYKI")
	assert_eq(problems, [] as Array[String], "no problems")


func test_a_speaker_that_cannot_speak_is_an_error() -> void:
	var problems: Array[String] = []
	var term: Dictionary = _terms().resolve_speaker("NILPAUYKI", "x.txt:4", problems)
	assert_true(term.is_empty(), "no term")
	assert_true(problems[0].contains("x.txt:4") and problems[0].contains("can't speak"), problems[0])


func test_an_unknown_speaker_is_an_error_naming_the_place() -> void:
	var problems: Array[String] = []
	_terms().resolve_speaker("NOBODY", "x.txt:9", problems)
	assert_true(problems[0].contains("x.txt:9") and problems[0].contains("NOBODY"), problems[0])


func test_a_name_in_text_splits_into_a_name_piece_and_text() -> void:
	var problems: Array[String] = []
	var pieces: Array[Dictionary] = _terms().split("{Nilpauyki}, the eye of the sun", "x:1", problems)
	assert_eq(pieces.size(), 2, "two pieces")
	assert_eq(pieces[0]["kind"], "name", "name first")
	assert_eq(pieces[0]["name"], "Nilpauyki", "display name")
	assert_eq(pieces[0]["icon"], "🗡️", "icon")
	assert_eq(pieces[1], {"kind": "text", "text": ", the eye of the sun"}, "then text")
	assert_eq(problems, [] as Array[String], "no problems")


func test_scale_followed_by_s_is_a_name_then_the_letter() -> void:
	var problems: Array[String] = []
	var pieces: Array[Dictionary] = _terms().split("{scale}s", "x:1", problems)
	assert_eq(pieces[0]["id"], "scale", "scale name")
	assert_eq(pieces[1], {"kind": "text", "text": "s"}, "the s")


func test_an_unknown_tag_is_an_error_and_shows_as_plain_text() -> void:
	var problems: Array[String] = []
	var pieces: Array[Dictionary] = _terms().split("Hi {Nobody}!", "x.txt:7", problems)
	assert_true(problems[0].contains("x.txt:7") and problems[0].contains("{Nobody}"), problems[0])
	assert_eq(pieces.size(), 1, "one text piece")
	assert_eq(pieces[0]["text"], "Hi {Nobody}!", "left as written")


func test_text_with_no_tags_is_one_piece() -> void:
	var problems: Array[String] = []
	assert_eq(_terms().split("Plain words.", "x:1", problems), [{"kind": "text", "text": "Plain words."}] as Array[Dictionary], "one piece")


func test_terms_that_are_not_valid_json_give_one_error() -> void:
	var terms := Terms.parse("{ nope", "terms.json")
	assert_eq(terms.errors.size(), 1, "one error")
	assert_true(terms.errors[0].contains("terms.json"), "names the file")


func test_the_real_terms_file_lists_every_name_from_the_spec() -> void:
	var terms := Terms.parse(FileAccess.get_file_as_string("res://dialog/terms.json"))
	assert_eq(terms.errors, [] as Array[String], "no errors")
	for id in ["Ulun", "Kalunuyki", "Nilpauyki", "Sanki", "Yalan", "Ñay", "Kalnal", "Nalmuy", "Suntun", "Tilli",
			"Sankan", "Nilpaumpa", "Siltikalun", "Nalliuyki", "Yawalumpa", "Yampumpa", "scale"]:
		assert_true(terms.terms.has(id), "%s is listed" % id)


func test_the_villager_speaker_is_unnamed_and_is_not_a_problem() -> void:
	var problems: Array[String] = []
	var speaker: Dictionary = _terms().resolve_speaker("VILLAGER", "x:1", problems)
	assert_eq(speaker, {}, "no name and no icon")
	assert_eq(problems, [] as Array[String], "no complaint")
