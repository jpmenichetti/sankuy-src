extends RefCounted
## The rule of the watching statues: the hall wants a pose, and each statue moves
## toward it only after it has been fully out of the cone for a moment. When the
## cone touches one that is moving, it stops as it is. Plain rules; the statues
## are told through `move_toward_pose` and `freeze`.

const Statue := preload("res://scripts/props/watching_statue.gd")

var wanted := Statue.Pose.BOWED
var unseen_seconds := 0.25
## Things with `pose`, `flipped`, `move_toward_pose(pose, face_left, delta)` and `freeze()`.
var statues: Array = []

var _unseen: Array[float] = []
var _moving: Array[bool] = []


func _init(who: Array, seconds: float) -> void:
	statues = who
	unseen_seconds = seconds
	for i in statues.size():
		_unseen.append(0.0)
		_moving.append(false)


## `seen` says for each statue whether any of it is in the cone, `left` whether
## the sword is to its left on the screen. Returns how many began to move to
## another pose.
func tick(seen: Array, left: Array, delta: float) -> int:
	var began := 0
	for i in statues.size():
		if seen[i]:
			if _moving[i]:
				statues[i].freeze()
			_moving[i] = false
			_unseen[i] = 0.0
			continue
		_unseen[i] += delta
		if _unseen[i] < unseen_seconds or wanted == Statue.Pose.BOWED:
			continue
		var other: bool = statues[i].pose != wanted
		var there: bool = statues[i].move_toward_pose(wanted, left[i], delta)
		if other and not _moving[i]:
			began += 1
		_moving[i] = not there
	return began


## True while no statue is moving or about to.
func is_settled() -> bool:
	return not _moving.has(true) and statues.all(func(statue: Object) -> bool: return statue.pose == wanted)
