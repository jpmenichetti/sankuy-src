extends "res://tests/test_case.gd"
## Where a save is, for the title screen's Continue.

const SavePlace := preload("res://scripts/ui/save_place.gd")


func _find(map: String) -> Dictionary:
	return SavePlace.find(map, Dialog.terms)


func test_places_on_the_valley_map_have_their_names_and_drawings() -> void:
	var cases := [["village", "Sankan", "icon_sankan.png"], ["farm", "Ulun's farm", "icon_farm.png"],
		["ruins", "Nilpaumpa", "icon_nilpaumpa.png"], ["siltikalun", "Siltikalun", "icon_siltikalun.png"]]
	for case: Array in cases:
		var place := _find(case[0])
		assert_eq(place["name"], case[1])
		assert_eq(String(place["picture"]).get_file(), case[2])
		assert_eq(place["emoji"], "")


func test_other_places_go_by_their_level_title() -> void:
	for case: Array in [["house", "Ulun's house"], ["river", "The river"], ["wood", "The grey wood"]]:
		assert_eq(_find(case[0]), {"name": case[1], "picture": "", "emoji": ""})


func test_an_unknown_map_has_no_name() -> void:
	assert_eq(_find("nowhere")["name"], "")
