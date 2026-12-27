extends Node3D
## Stone that hides part of a map. Until it is revealed a "Cover" of wall
## blocks sits over the hidden cells and every section is switched off. Once
## revealed the cover goes, and each section (a piece of the real map) switches
## on when Ulun first steps into its rectangle, and stays on.

signal revealed_now
signal section_shown(index: int)

## The story flag whose being set reveals the area (a carving's flag).
var reveal_flag := ""
var revealed := false
var cover: Node3D
## Each: {node: Node3D, enter_min: Vector2i, enter_max: Vector2i, shown: bool}.
var sections: Array[Dictionary] = []


func setup(flag: String, cover_node: Node3D) -> void:
	name = "HiddenArea"
	reveal_flag = flag
	cover = cover_node
	add_child(cover)
	add_to_group("hidden_areas")


func add_section(node: Node3D, enter_min: Vector2i, enter_max: Vector2i, at_once := false) -> void:
	node.visible = false
	add_child(node)
	sections.append({"node": node, "enter_min": enter_min, "enter_max": enter_max, "shown": false, "at_once": at_once})


## Takes the cover away. The sections stay off until Ulun comes to them, except
## the ones that show at once.
func reveal() -> void:
	if revealed:
		return
	revealed = true
	if cover != null:
		cover.visible = false
		cover.queue_free()
		cover = null
	for i in sections.size():
		if sections[i]["at_once"]:
			show_section(i)
	revealed_now.emit()


## Switches a section on without waiting for Ulun (a rebuilt map).
func show_section(index: int) -> void:
	if index < 0 or index >= sections.size() or sections[index]["shown"]:
		return
	sections[index]["shown"] = true
	sections[index]["node"].visible = true
	section_shown.emit(index)


## Ulun stands on `cell`: switches on the sections whose rectangle holds it.
func visit(cell: Vector2i) -> void:
	if not revealed:
		return
	for i in sections.size():
		var s: Dictionary = sections[i]
		if not s["shown"] and cell.x >= s["enter_min"].x and cell.x <= s["enter_max"].x and cell.y >= s["enter_min"].y and cell.y <= s["enter_max"].y:
			show_section(i)
