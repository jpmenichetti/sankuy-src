extends "res://tests/test_case.gd"
## Every line in dialog/ matches the approved docs/dialog-intro.md word for
## word, once its icons and names are written as {Name} tags and its speakers
## as plain IDs. This test converts the approved text its own way, so a slip
## in the conversion shows up here.

const Terms := preload("res://scripts/dialog/terms.gd")
const Parser := preload("res://scripts/dialog/dialog_parser.gd")
const StoreScript := preload("res://scripts/dialog/dialog_store.gd")
const APPROVED := "res://docs/dialog-intro.md"
const VARIATION_SELECTOR := "\ufe0f"

## Scenes that must be in dialog/ at this point of the milestone.
const REQUIRED := [
	"farm_nay_intro", "village_yalan_legend", "village_kalnal_before", "field_tremor",
	"village_nay_after", "village_yalan_after", "village_kalnal_after",
	"ruins_entrance", "ruins_statues", "ruins_find_sword", "ruins_find_sword_leave", "ruins_sword_wakes",
	"ruins_collapse", "ruins_sun_carving", "ruins_statues_after", "ruins_call_to_shrine", "ruins_passage_end",
	"ruins_guide", "field_too_early", "village_both_done", "field_collapsed",
	"villager_adult_1", "villager_adult_2", "villager_adult_3", "villager_adult_4", "villager_adult_5",
	"villager_child_1", "villager_child_2", "villager_child_3",
]


## Approved scene id -> Array of [SPEAKER_ID_lowercase, text with {Tags}, when flags, unless flags].
## A speaker with no icon in front (VILLAGER) is an unnamed one.
func _approved(terms: RefCounted) -> Dictionary:
	var out := {}
	var parts := FileAccess.get_file_as_string(APPROVED).split("```")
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
	var approved := _approved(store.terms)
	for id in REQUIRED:
		assert_true(approved.has(id), "%s is in the approved dialog" % id)
		assert_true(store.has_scene(id), "%s is in dialog/" % id)
	for id in approved:
		if not store.has_scene(id):
			continue
		var written: Array = []
		for item in store.scene(id)["items"]:
			if item["type"] == "line":
				written.append([item["speaker"].to_lower(), item["text"], item.get("when", []), item.get("unless", [])])
		assert_eq(written.size(), approved[id].size(), "%s has the same number of lines" % id)
		for n in mini(written.size(), approved[id].size()):
			assert_eq(written[n], approved[id][n], "%s line %d" % [id, n + 1])
	store.free()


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
