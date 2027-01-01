extends RefCounted
## Reads and updates the machine-read lines of an asset request file
## (assets/requests/<name>.md). Only these lines are read:
##   Status: requested            # requested / received / done
##   Kind: character              # character / texture / ui / illustration
##   Files to save in assets/incoming/:
##     - farmer_front.png
##   Import:
##     - farmer_back.png: mirror
##     - farmer_walk_side.png: frames=4
##     - farmer_sword_side.png: body=farmer_side   # sized and placed by that body
##     - farmer_sword_swing_side.png: body=farmer_side, feet   # lined up by the feet
##     - landing_hills.png: layer   # an illustration kept whole, not trimmed
## Everything else (the prompts) is free text and is never changed.

const KINDS := ["character", "texture", "ui", "illustration"]


## The fixes of a file that has no Import line. Returns a fresh copy.
static func no_fixes() -> Dictionary:
	return {"mirror": false, "frames": 0, "body": "", "feet": false, "layer": false}


## Returns {"status", "kind", "files": Array[String], "fixes": {file: no_fixes()}}
## or {"error": String}.
static func parse(text: String) -> Dictionary:
	var status := ""
	var kind := ""
	var files: Array[String] = []
	var fixes := {}
	var section := ""
	for raw in text.split("\n"):
		var line := _strip_comment(raw).strip_edges()
		if raw.begins_with("## "):
			break # The prompts start here.
		if line.begins_with("Status:") and status == "":
			status = line.trim_prefix("Status:").strip_edges()
			section = ""
		elif line.begins_with("Kind:") and kind == "":
			kind = line.trim_prefix("Kind:").strip_edges()
			section = ""
		elif line.begins_with("Files to save"):
			section = "files"
		elif line == "Import:":
			section = "import"
		elif line.begins_with("- ") and section == "files":
			files.append(line.trim_prefix("- ").strip_edges())
		elif line.begins_with("- ") and section == "import":
			var entry := line.trim_prefix("- ")
			var colon := entry.find(":")
			if colon < 0:
				return {"error": "Import line without a colon: %s" % entry}
			var file := entry.substr(0, colon).strip_edges()
			fixes[file] = _parse_fixes(entry.substr(colon + 1))
			if fixes[file].has("error"):
				return {"error": "%s: %s" % [file, fixes[file].error]}
		elif line != "" and not line.begins_with("- "):
			section = ""
	if kind not in KINDS:
		return {"error": "Kind must be one of %s, got '%s'" % [", ".join(KINDS), kind]}
	if files.is_empty():
		return {"error": "no files listed under 'Files to save'"}
	for file in fixes:
		if file not in files:
			return {"error": "Import line names '%s', which is not listed under 'Files to save'" % file}
	return {"status": status, "kind": kind, "files": files, "fixes": fixes}


## Returns the text with the Status value replaced; the rest is unchanged.
static func with_status(text: String, new_status: String) -> String:
	var lines := text.split("\n")
	for i in lines.size():
		if lines[i].begins_with("## "):
			break
		if lines[i].strip_edges().begins_with("Status:"):
			var line := lines[i]
			var start := line.find("Status:") + "Status:".length()
			while start < line.length() and line[start] == " ":
				start += 1
			var end := start
			while end < line.length() and line[end] != " " and line[end] != "#":
				end += 1
			lines[i] = line.substr(0, start) + new_status + line.substr(end)
			break
	return "\n".join(lines)


static func _parse_fixes(spec: String) -> Dictionary:
	var result := no_fixes()
	for part in spec.split(",", false):
		var fix := part.strip_edges()
		if fix == "mirror":
			result.mirror = true
		elif fix == "layer":
			result.layer = true
		elif fix == "feet":
			result.feet = true
		elif fix.begins_with("body="):
			result.body = fix.trim_prefix("body=").strip_edges()
		elif fix.begins_with("frames="):
			var value := fix.trim_prefix("frames=")
			if not value.is_valid_int() or value.to_int() < 1:
				return {"error": "frames needs a whole number above 0, got '%s'" % value}
			result.frames = value.to_int()
		elif fix != "":
			return {"error": "unknown import fix '%s'" % fix}
	return result


static func _strip_comment(line: String) -> String:
	var hash := line.find("#")
	return line if hash < 0 or line.begins_with("#") else line.substr(0, hash)
