extends RefCounted
## How far the story has gone: a small set of named flags such as has_sword,
## stairs_open, ruins_collapsed and seen:<scene>. The game owns one; it lives
## in memory only (saving comes later). Pure, no nodes.

## A flag was set or cleared, so the game can change what the flag affects.
signal flag_changed(flag: String, on: bool)

var _flags := {}


func set_flag(flag: String) -> void:
	if not _flags.has(flag):
		_flags[flag] = true
		flag_changed.emit(flag, true)


func clear_flag(flag: String) -> void:
	if _flags.erase(flag):
		flag_changed.emit(flag, false)


## Forgets everything and starts from exactly these flags, without telling
## anyone: whoever calls this sets the game up again.
func start_from(flags: Array) -> void:
	_flags.clear()
	for flag in flags:
		_flags[flag] = true


func has(flag: String) -> bool:
	return _flags.has(flag)


## True when every flag in `when` is set and none in `unless` is. An empty
## list always passes.
func passes(when: Array, unless: Array) -> bool:
	for flag in when:
		if not has(flag):
			return false
	for flag in unless:
		if has(flag):
			return false
	return true


## True when at least one of the flags is set. An empty list is false.
func has_any(flags: Array) -> bool:
	for flag in flags:
		if has(flag):
			return true
	return false


func mark_seen(scene_id: String) -> void:
	set_flag("seen:" + scene_id)


func seen(scene_id: String) -> bool:
	return has("seen:" + scene_id)


## Every set flag, sorted, for messages and tests.
func all_flags() -> Array[String]:
	var out: Array[String] = []
	for flag in _flags:
		out.append(flag)
	out.sort()
	return out
