extends "res://tests/test_case.gd"
## Every line in dialog/ matches the approved text in docs/ word for word, once its icons and names are written as {Name} tags and its speakers
## as plain IDs. This test converts the approved text its own way, so a slip
## in the conversion shows up here.

const Terms := preload("res://scripts/dialog/terms.gd")
const Parser := preload("res://scripts/dialog/dialog_parser.gd")
const StoreScript := preload("res://scripts/dialog/dialog_store.gd")
const INTRO := "res://docs/dialog-intro.md"
const CHAPTER := "res://docs/dialog-siltikalun.md"
const VARIATION_SELECTOR := "\ufe0f"

## Scenes that must be in dialog/ at this point of the milestone.
const REQUIRED := [
	"farm_ulun_morning", "farm_nay_call", "farm_nay_intro", "village_yalan_legend", "village_kalnal_before", "field_tremor",
	"village_nay_after", "village_yalan_after", "village_kalnal_after",
	"ruins_entrance", "ruins_statues", "ruins_find_sword", "ruins_find_sword_leave", "ruins_sword_wakes",
	"ruins_collapse", "ruins_sun_seen", "ruins_sun_carving", "ruins_statues_after", "ruins_call_to_shrine", "ruins_passage_end",
	"ruins_guide", "field_too_early", "village_both_done", "field_collapsed",
	"villager_adult_1", "villager_adult_2", "villager_adult_3", "villager_adult_4", "villager_adult_5",
	"villager_child_1", "villager_child_2", "villager_child_3",
]

## The same for the Siltikalun chapter. Each round adds its own. (wood_herd has
## no lines, so it is in no dialog file.)
const REQUIRED_CHAPTER := ["river_kalnal", "wood_first_deer", "wood_deer_healed", "wood_chest", "wood_chest_opened", "first_rest",
	"shrine_arrival", "shrine_door_one_eye", "shrine_door_hint", "shrine_door_opens",
	"shrine_inscription", "shrine_inscription_scratched",
	"shrine_offerings_toys", "shrine_offerings_struggle", "shrine_offerings_drawings",
	"shrine_watching_hall_1", "shrine_watching_hall_2",
	"shrine_guardian_wakes", "shrine_guardian_hint", "shrine_guardian_falls", "shrine_seal_opens",
	"shrine_scale", "shrine_scale_taken", "shrine_first_memory",
	"river_kalnal_return", "village_nay_first_scale", "village_yalan_first_scale", "house_sword_to_wall",
	"river_kalnal_again", "village_nay_again", "village_yalan_again",
]


## Approved scene id -> Array of [SPEAKER_ID_lowercase, text with {Tags}, when flags, unless flags].
## A speaker with no icon in front (VILLAGER) is an unnamed one.
func _approved(terms: RefCounted, file: String) -> Dictionary:
	var out := {}
	var parts := FileAccess.get_file_as_string(file).split("```")
	for i in range(1, parts.size(), 2):
		var current := ""
		for raw in parts[i].split("\n"):
			var line := raw.strip_edges()
			if line == "" or line.begins_with("#") or line.begins_with(">"):
				continue
			if line.begins_with("[") and line.ends_with("]"):
				current = line.substr(1, line.length() - 2)
				out[current] = []
				continue
			var found := RegEx.create_from_string("^(?:\\S+ )?([\\p{Lu}_]+): (.*)$").search(_drop_variation(line))
			assert_true(found != null, "an approved line has the shape ICON SPEAKER: text: %s" % line)
			if found:
				var text := found.get_string(2)
				var when: Array = []
				var unless: Array = []
				var tail := RegEx.create_from_string("\\s@(when|unless)\\s+(\\S+)\\s*$")
				var cut := tail.search(text)
				while cut != null:
					(when if cut.get_string(1) == "when" else unless).append_array(cut.get_string(2).split(","))
					text = text.substr(0, cut.get_start())
					cut = tail.search(text)
				out[current].append([found.get_string(1).to_lower(), _tag_names(text, terms), when, unless])
	return out


func _drop_variation(text: String) -> String:
	return text.replace(VARIATION_SELECTOR, "")


## Turns "<icon> <Name>" into "{<id>}" for every name in terms.json.
func _tag_names(text: String, terms: RefCounted) -> String:
	for id in terms.terms:
		var term: Dictionary = terms.terms[id]
		text = text.replace(_drop_variation(term["icon"]) + " " + term["name"], "{%s}" % id)
	return text


func test_every_required_scene_matches_the_approved_text_line_for_line() -> void:
	var store := StoreScript.new()
	store.load_from("res://dialog")
	for file in [[INTRO, REQUIRED], [CHAPTER, REQUIRED_CHAPTER]]:
		var approved := _approved(store.terms, file[0])
		for id in file[1]:
			assert_true(approved.has(id), "%s is in the approved dialog" % id)
			assert_true(store.has_scene(id), "%s is in dialog/" % id)
		for line in _differences(store, approved):
			fail(line)
	store.free()


func test_a_changed_word_is_found() -> void:
	var store := StoreScript.new()
	store.load_from("res://dialog")
	var approved := _approved(store.terms, CHAPTER)
	assert_eq(_differences(store, approved), [] as Array[String], "the same to begin with")
	approved["river_kalnal"][0][1] = "This is as far as we go."
	assert_eq(_differences(store, approved).size(), 1, "one line differs")
	store.free()


## What differs between the scenes that are in both, one line each.
func _differences(store: Node, approved: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for id in approved:
		if not store.has_scene(id):
			continue
		var written: Array = []
		for item in store.scene(id)["items"]:
			if item["type"] == "line":
				written.append([item["speaker"].to_lower(), item["text"], item.get("when", []), item.get("unless", [])])
		if written.size() != approved[id].size():
			out.append("%s has %d lines instead of %d" % [id, written.size(), approved[id].size()])
		for n in mini(written.size(), approved[id].size()):
			if written[n] != approved[id][n]:
				out.append("%s line %d: %s instead of %s" % [id, n + 1, written[n], approved[id][n]])
	return out


func test_every_name_tag_in_dialog_is_in_terms_json() -> void:
	var store := StoreScript.new()
	assert_eq(store.load_from("res://dialog"), [] as Array[String], "no problems after loading")
	store.free()


func test_no_icon_is_typed_by_hand_in_the_dialog_files() -> void:
	var store := StoreScript.new()
	store.load_from("res://dialog")
	var icons: Array[String] = []
	for id in store.terms.terms:
		icons.append(_drop_variation(store.terms.terms[id]["icon"]))
	for id in store.scenes:
		for item in store.scene(id)["items"]:
			if item["type"] != "line":
				continue
			for icon in icons:
				assert_false(_drop_variation(item["text"]).contains(icon), "%s line %d has a typed icon" % [id, item["line"]])
	store.free()
