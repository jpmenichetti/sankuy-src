extends RefCounted
## Plays a dialog scene from start to finish. It walks the scene's items in
## order: a line goes to the dialog box, a choice waits for a pick, a note is
## skipped, and a tagged direction is an event. `set <flag>` and `goto <scene>`
## are done here; every other event goes to the game's event table and the
## runner waits until the game says the event is done.
##
## Interact finishes a line that is still typing, and moves on once it is
## finished. When a scene ends it is recorded as seen in the story.

enum State { IDLE, TYPING, READING, CHOOSING, EVENT }

## A scene began: the game turns Ulun's controls off.
signal scene_started(scene_id: String)
## A scene ended: the game turns them back on.
signal scene_finished(scene_id: String)
## A line appeared: who says it (a name ID) and its `@spirit` mark ("" for none).
## Never sent for lines that are skipped.
signal line_shown(speaker_id: String, mark: String)

var store: Node
var box: Control
var story: RefCounted
## Called as handler(name: String, args: Array, done: Callable) -> bool. It
## returns false for an event it doesn't know; otherwise the runner waits
## until `done` is called.
var handler: Callable
## Called with a line of text to show on screen.
var messages: Callable = func(text: String) -> void: MessageOverlay.add_persistent(text)

var state := State.IDLE
var current_scene := ""
## The name ID of whoever is speaking now (or of Ulun while a choice shows).
var current_speaker := ""
var skipping := false

var _items: Array = []
var _index := 0
var _choice: Dictionary = {}
var _where := ""


func _init(dialog_store: Node, dialog_box: Control, story_flags: RefCounted, event_handler: Callable) -> void:
	store = dialog_store
	box = dialog_box
	story = story_flags
	handler = event_handler
	box.line_finished.connect(_on_line_finished)
	box.advance_requested.connect(interact)
	box.choice_picked.connect(_on_choice_picked)


func is_playing() -> bool:
	return state != State.IDLE


## Starts a scene. Returns false when one is already playing or the scene
## doesn't exist (a message says so).
func play(scene_id: String) -> bool:
	if is_playing():
		return false
	if not store.has_scene(scene_id):
		messages.call("There is no dialog scene [%s]" % scene_id)
		return false
	state = State.READING # busy until the first item decides what to wait for
	skipping = false
	scene_started.emit(scene_id)
	_enter(scene_id)
	return true


## The Interact button (or a click on the box).
func interact() -> void:
	match state:
		State.TYPING:
			box.finish()
		State.READING:
			_index += 1
			_step()
		State.CHOOSING:
			_on_choice_picked(box.highlighted())


## Skips the rest of the scene: lines are passed over, events still run, and a
## choice still waits for a pick.
func skip() -> void:
	if not is_playing():
		return
	skipping = true
	match state:
		State.TYPING, State.READING:
			_index += 1
			_step()


## Drops the scene where it is: nothing more of it runs and it isn't recorded
## as seen.
func stop() -> void:
	state = State.IDLE
	current_scene = ""
	current_speaker = ""
	skipping = false
	_items = []
	box.hide_box()


## Up or down (step -1 or 1) while a choice is showing.
func move_choice(step: int) -> void:
	if state == State.CHOOSING:
		box.move_highlight(step)


func _enter(scene_id: String) -> void:
	current_scene = scene_id
	_items = store.scene(scene_id)["items"]
	_index = 0
	_step()


## Carries on from the current item until something has to wait.
func _step() -> void:
	while _index < _items.size():
		var item: Dictionary = _items[_index]
		_where = "%s:%d" % [store.scene(current_scene)["file"], item["line"]]
		if not story.passes(item.get("when", []), item.get("unless", [])):
			_index += 1
			continue
		match item["type"]:
			"note":
				_index += 1
			"line":
				_show_line(item)
				if skipping:
					continue
				return
			"choice":
				_show_choice(item)
				return
			"event":
				if not _run_event(item):
					return
	_finish_scene()


func _show_line(item: Dictionary) -> void:
	if skipping:
		_index += 1
		return
	var problems: Array[String] = []
	var speaker: Dictionary = store.terms.resolve_speaker(item["speaker"], _where, problems)
	var pieces: Array[Dictionary] = store.terms.split(item["text"], _where, problems)
	for line in problems:
		messages.call(line)
	current_speaker = speaker.get("id", "")
	state = State.TYPING
	box.show_line(speaker, pieces)
	if box.is_finished():
		state = State.READING
	line_shown.emit(current_speaker, item.get("spirit", ""))


func _show_choice(item: Dictionary) -> void:
	var problems: Array[String] = []
	var labels: Array[Array] = []
	for option in item["options"]:
		labels.append(store.terms.split(option["label"], _where, problems))
	for line in problems:
		messages.call(line)
	_choice = item
	skipping = false
	current_speaker = "Ulun"
	state = State.CHOOSING
	box.show_choice(labels)


## Runs one event. Returns true when the scene can carry on at once, false
## when the runner must wait (for the game, or because the scene changed).
func _run_event(item: Dictionary) -> bool:
	var args: Array = item["args"]
	match item["name"]:
		"set":
			if args.is_empty():
				messages.call("%s: [set] needs a flag name" % _where)
			else:
				story.set_flag(args[0])
			_index += 1
			return true
		"goto":
			if args.is_empty() or not store.has_scene(args[0]):
				messages.call("%s: [goto] names a scene that doesn't exist (%s)" % [_where, args[0] if not args.is_empty() else "nothing"])
				_index += 1
				return true
			story.mark_seen(current_scene)
			_enter(args[0])
			return false
	box.hide_box()
	state = State.EVENT
	var known: bool = handler.is_valid() and handler.call(item["name"], args, _event_done.bind(current_scene, _index))
	if state != State.EVENT:
		return false # the event finished (or changed the scene) while it was being started
	if not known:
		messages.call("%s: the event [%s] is not known to the game; skipped" % [_where, item["name"]])
		state = State.READING
		_index += 1
		return true
	return false


func _event_done(scene_id: String, index: int) -> void:
	if state != State.EVENT or scene_id != current_scene or index != _index:
		return
	_index += 1
	_step()


func _on_line_finished() -> void:
	if state == State.TYPING:
		state = State.READING


func _on_choice_picked(index: int) -> void:
	if state != State.CHOOSING:
		return
	var options: Array = _choice["options"]
	if index < 0 or index >= options.size():
		return
	var target: String = options[index]["scene"]
	if not store.has_scene(target):
		messages.call("%s: the choice leads to a scene that doesn't exist (%s)" % [_where, target])
		return
	story.mark_seen(current_scene)
	state = State.IDLE
	_enter(target)


func _finish_scene() -> void:
	story.mark_seen(current_scene)
	var finished := current_scene
	state = State.IDLE
	current_scene = ""
	current_speaker = ""
	skipping = false
	_items = []
	box.hide_box()
	scene_finished.emit(finished)
