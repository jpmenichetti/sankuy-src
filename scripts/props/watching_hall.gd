extends RefCounted
## The rule of the watching statues: the hall wants a pose, and each statue takes
## it only after it has been fully out of the cone for a moment. So nobody ever
## sees one change. Plain rules; the statues are told through `take_pose`.

const Statue := preload("res://scripts/props/watching_statue.gd")

var wanted := Statue.Pose.BOWED
var unseen_seconds := 0.25
## Things with `pose`, `flipped` and `take_pose(pose, face_left)`.
var statues: Array = []

var _unseen: Array[float] = []


func _init(who: Array, seconds: float) -> void:
	statues = who
	unseen_seconds = seconds
	for i in statues.size():
		_unseen.append(0.0)


## `seen` says for each statue whether any of it is in the cone, `left` whether
## the sword is to its left on the screen. Returns how many changed pose.
func tick(seen: Array, left: Array, delta: float) -> int:
	var changed := 0
	for i in statues.size():
		if seen[i]:
			_unseen[i] = 0.0
			continue
		_unseen[i] += delta
		if _unseen[i] < unseen_seconds or wanted == Statue.Pose.BOWED:
			continue
		if statues[i].pose != wanted:
			changed += 1
			statues[i].take_pose(wanted, left[i])
		elif statues[i].flipped != left[i]:
			statues[i].take_pose(wanted, left[i])
	return changed
