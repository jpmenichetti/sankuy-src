extends RefCounted
## Whether the world stands still, and why. A scene, a chest opening, a rest, a
## map change or a camera cue can each hold it, and it stays held until every
## one of them has let go. While it is held enemies don't act and Ulun can't be
## hurt; pictures and effects keep moving. Pure, no nodes.

## The world was held or let go (not sent when a second reason joins in).
signal changed(held: bool)

var _reasons := {}


func is_held() -> bool:
	return not _reasons.is_empty()


func is_held_by(reason: String) -> bool:
	return _reasons.has(reason)


## Adds or removes one reason. Doing either twice changes nothing.
func set_held(reason: String, on: bool) -> void:
	var before := is_held()
	if on:
		_reasons[reason] = true
	else:
		_reasons.erase(reason)
	if is_held() != before:
		changed.emit(is_held())
