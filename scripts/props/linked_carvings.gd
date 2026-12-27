extends RefCounted
## The rule behind a door whose eyes are sun carvings. Each eye opens after the
## gold light has rested on it, and shuts a moment after the light leaves. The
## door opens only when the light is on every eye at the same time: an eye that
## is still open from before doesn't count, so sweeping between them never
## works. Plain rules, no nodes.

var rest_seconds := 0.5
var linger_seconds := 0.7
var together_seconds := 0.6
## How far each eye is toward opening, 0 to 1, and which are open.
var progress: Array[float] = []
var open: Array[bool] = []
var is_open := false
## The eyes that opened or shut in the last step.
var just_opened: Array[int] = []
var just_shut: Array[int] = []

var _unlit: Array[float] = []
var _together := 0.0


func _init(count: int, rest: float, linger: float, together: float) -> void:
	rest_seconds = rest
	linger_seconds = linger
	together_seconds = together
	for i in count:
		progress.append(0.0)
		open.append(false)
		_unlit.append(0.0)


## Advances one frame. `lit` says for each eye whether gold light is on it now.
## Returns true on the frame the door opens.
func step(lit: Array, delta: float) -> bool:
	just_opened.clear()
	just_shut.clear()
	if is_open:
		return false
	for i in open.size():
		if lit[i]:
			_unlit[i] = 0.0
			progress[i] = minf(progress[i] + delta / maxf(rest_seconds, 0.001), 1.0)
			if progress[i] >= 1.0 and not open[i]:
				open[i] = true
				just_opened.append(i)
			continue
		_unlit[i] += delta
		if not open[i]:
			progress[i] = 0.0
		elif _unlit[i] >= linger_seconds:
			open[i] = false
			progress[i] = 0.0
			just_shut.append(i)
	_together = _together + delta if not false in lit and not false in open else 0.0
	is_open = _together >= together_seconds and not open.is_empty() and not false in lit
	return is_open
