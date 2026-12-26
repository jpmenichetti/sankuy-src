extends RefCounted
## Where each villager of the crowd starts. Every entry has a list of waypoints
## (a walker's route, or the one spot of a villager who stays); the start is
## one of them, picked by `seed_value`, then moved to another waypoint when it
## would put two villagers of the same design side by side.


## `entries`: [{design: String, route: Array[Vector2i]}]. Returns the index of
## the waypoint each entry starts at.
static func choose_starts(entries: Array, seed_value: int) -> Array[int]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var chosen: Array[int] = []
	var cells: Array[Vector2i] = []
	for i in entries.size():
		var route: Array = entries[i]["route"]
		var pick := rng.randi_range(0, maxi(route.size() - 1, 0))
		for attempt in route.size():
			var candidate := (pick + attempt) % route.size()
			if not _beside_same_design(entries, chosen, cells, i, route[candidate]):
				pick = candidate
				break
		chosen.append(pick)
		cells.append(route[pick])
	return chosen


static func _beside_same_design(entries: Array, chosen: Array[int], cells: Array[Vector2i], index: int, cell: Vector2i) -> bool:
	for j in chosen.size():
		if entries[j]["design"] != entries[index]["design"]:
			continue
		var other: Vector2i = cells[j]
		if absi(other.x - cell.x) <= 1 and absi(other.y - cell.y) <= 1:
			return true
	return false
