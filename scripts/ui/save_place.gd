extends RefCounted
## The name and icon of the place a save is in, for Continue. The valley map
## names the places it shows; any other map goes by the title in its
## levels/<map>.json, with no icon.

const LibraryFiles := preload("res://scripts/library/library_files.gd")
const ValleyMap := preload("res://scripts/library/valley_map.gd")
const MapLoader := preload("res://scripts/level/map_loader.gd")
const DialogBox := preload("res://scripts/ui/dialog_box.gd")


## {"name", "picture": a drawn icon's path, "emoji": shown when there is no
## drawing}, each "" when there is none. `terms` resolves names from
## dialog/terms.json.
static func find(map_name: String, terms: RefCounted, levels_dir: String = "") -> Dictionary:
	var path := LibraryFiles.source_dir().path_join(LibraryFiles.MAP_FILE)
	if FileAccess.file_exists(path):
		var valley: RefCounted = ValleyMap.parse(FileAccess.get_file_as_string(path), LibraryFiles.MAP_FILE)
		for area: Dictionary in valley.areas:
			var place: Dictionary = area["place"]
			if map_name not in area["maps"] or place.is_empty():
				continue
			if terms.terms.has(place["term"]):
				var term: Dictionary = terms.terms[place["term"]]
				var picture := DialogBox.icon_path(place["term"])
				return {"name": term["name"], "picture": picture, "emoji": term["icon"] if picture == "" else ""}
			if place["label"] != "":
				var picture: String = DialogBox.icon_path(place["icon"]) if place["icon"] != "" else ""
				return {"name": place["label"], "picture": picture, "emoji": ""}
	var title := ""
	if MapLoader.exists(map_name, levels_dir):
		title = MapLoader.load_map(map_name, levels_dir)["companion"].title
	return {"name": title, "picture": "", "emoji": ""}
