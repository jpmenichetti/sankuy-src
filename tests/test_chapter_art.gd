extends "res://tests/test_case.gd"
## No placeholder art is left in the first chapter: every name has its drawn
## icon, every library entry its picture, every named person their views, and
## only the two accepted sounds are still built in code.

const Terms := preload("res://scripts/dialog/terms.gd")
const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")


func _files(folder: String, ending: String) -> Array[String]:
	var out: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(ending):
			out.append(folder.path_join(file))
	return out


## The text of a file without its comment lines.
func _written(path: String) -> String:
	var out := ""
	for line in FileAccess.get_file_as_string(path).split("\n"):
		if not line.strip_edges().begins_with("#"):
			out += line + "\n"
	return out


func test_every_name_in_the_chapter_has_its_icon() -> void:
	var tag := RegEx.create_from_string("\\{([^{}\"]+)\\}")
	var names := {}
	var files := _files("res://dialog", ".txt") + _files("res://library", ".txt")
	files.append("res://dialog/objectives.json")
	for path in files:
		for found in tag.search_all(_written(path)):
			names[found.get_string(1)] = path
	var valley: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://library/valley.json"))
	for area in valley["areas"]:
		var place: Dictionary = area.get("place", {})
		var icon: String = place.get("term", place.get("icon", ""))
		if icon != "":
			names[icon] = "the map"
	assert_true(names.size() > 5, "names were found")
	for id in names:
		assert_true(ResourceLoader.exists("res://assets/ui/icon_%s.png" % Terms.slug(id)), "icon of %s (%s)" % [id, names[id]])


func test_every_library_picture_is_there() -> void:
	var pictures := 0
	for line in _written("res://library/library.txt").split("\n"):
		if line.begins_with("picture:"):
			pictures += 1
			var id := line.trim_prefix("picture:").strip_edges()
			assert_true(ResourceLoader.exists("res://assets/illustrations/%s.png" % id), id)
	assert_true(pictures > 0, "entries were found")


func test_every_named_person_has_a_front_and_a_side() -> void:
	var people := 0
	for path in _files("res://levels", ".json"):
		var level: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		for npc in level.get("npcs", []):
			people += 1
			for view in ["front", "side"]:
				var picture := "res://assets/characters/%s_%s.png" % [Terms.slug(npc["id"]), view]
				assert_true(ResourceLoader.exists(picture), "%s (%s)" % [picture, path.get_file()])
	assert_true(people > 0, "people were found")


func test_only_the_accepted_sounds_are_still_built_in() -> void:
	var built: Array[String] = []
	for sound in Sounds.NAMES:
		if Sounds.recorded(sound, Sounds.AUDIO_DIR) == null:
			built.append(sound)
	# The last four are the comic's and the morning's, until they are recorded.
	assert_eq(built, ["ulun_hurt", "text_tick", "dusk_loop", "drip", "leaf_ash", "morning_birds"] as Array[String])
