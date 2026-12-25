extends RefCounted
## The rule behind a sun carving: it opens when the gold cone has rested on it
## for `rest_seconds` without a break. Pale light never counts, and a frame
## where it isn't seen puts the progress back to zero. Once open it stays open.
## Pure logic, so later linked carvings can reuse it.

var rest_seconds := 0.5
## Seconds of unbroken gold light so far.
var progress := 0.0
var is_open := false


func _init(rest := 0.5) -> void:
	rest_seconds = rest


## Advances one frame. Returns true on the frame it opens.
func step(gold: bool, seen: bool, delta: float) -> bool:
	if is_open:
		return false
	if gold and seen:
		progress += delta
		if progress >= rest_seconds - 0.0001:
			is_open = true
			return true
	else:
		progress = 0.0
	return false
