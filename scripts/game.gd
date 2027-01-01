extends Node3D
## The playable scene. It keeps Ulun, the camera, the vision system, the HUD,
## the story and the dialog runner, and swaps the map around them: walking onto
## an exit fades out, builds the next map (level, villagers, deer), puts Ulun
## on the arrival spot and fades back in. A map with a mistake shows its
## messages on screen and falls back to a small open floor, so the camera, the
## cone and the dev keys still work.
##
## What the game does with the story: villagers play the first scene whose
## conditions pass, triggers and exits watch Ulun's cell, and the sword flag
## decides whether he can attack and whether the cone is gold.

const DarkPictures := preload("res://scripts/level/dark_pictures.gd")
const Effects := preload("res://scripts/props/effects.gd")
const GroundDetails := preload("res://scripts/props/ground_details.gd")
const Grid := preload("res://scripts/level/level_grid.gd")
const GridPath := preload("res://scripts/level/grid_path.gd")
const Builder := preload("res://scripts/level/level_builder.gd")
const FloorKind := preload("res://scripts/level/floor_kind.gd")
const Ground := preload("res://scripts/props/ground.gd")
const MapLoader := preload("res://scripts/level/map_loader.gd")
const CrowdPlacement := preload("res://scripts/npc/crowd_placement.gd")
const CrowdWalker := preload("res://scripts/npc/crowd_walker.gd")
const Fadeable := preload("res://scripts/props/fadeable.gd")
const StairsBlockage := preload("res://scripts/props/stairs_blockage.gd")
const Store := preload("res://scripts/autoload/config_store.gd")
const NoiseBus := preload("res://scripts/combat/noise_bus.gd")
const StoryFlags := preload("res://scripts/story/story_flags.gd")
const WorldHold := preload("res://scripts/story/world_hold.gd")
const DialogRunner := preload("res://scripts/dialog/dialog_runner.gd")
const Sounds := preload("res://scripts/audio/placeholder_sounds.gd")
const Ambience := preload("res://scripts/audio/ambience.gd")
const Music := preload("res://scripts/audio/music.gd")
const Water := preload("res://scripts/props/water.gd")
const ShrineRooms := preload("res://scripts/story/shrine_rooms.gd")
const GuardianFight := preload("res://scripts/story/guardian_fight.gd")
const FirstScale := preload("res://scripts/story/first_scale.gd")
const HomeNight := preload("res://scripts/story/home_night.gd")
const HouseInterior := preload("res://scripts/props/house_interior.gd")
const House := preload("res://scripts/props/house.gd")
const DrinkingDeer := preload("res://scripts/props/drinking_deer.gd")
const Bucket := preload("res://scripts/props/bucket.gd")
const ReadSpot := preload("res://scripts/props/read_spot.gd")
const ExamineSpot := preload("res://scripts/props/examine_spot.gd")
const DoorPuzzle := preload("res://scripts/story/door_puzzle.gd")
const ChapterParts := preload("res://scripts/story/chapter_parts.gd")
const Herds := preload("res://scripts/enemies/herds.gd")
const LookForEvent := preload("res://scripts/story/look_for_event.gd")
const Chest := preload("res://scripts/props/chest.gd")
const ChestOpening := preload("res://scripts/props/chest_opening.gd")
const RestingPlace := preload("res://scripts/props/resting_place.gd")
const Rest := preload("res://scripts/player/rest.gd")
const Villager := preload("res://scripts/npc/villager.gd")
const LookInput := preload("res://scripts/player/look_input.gd")
const PeopleReveal := preload("res://systems/vision/people_reveal.gd")
const Opening := preload("res://scripts/story/opening.gd")
const Comic := preload("res://scripts/ui/comic.gd")
const SaveStore := preload("res://scripts/save/save_store.gd")
const ControlHints := preload("res://scripts/ui/control_hints.gd")
const NameLabels := preload("res://scripts/ui/name_labels.gd")
const IconPop := preload("res://scripts/ui/icon_pop.gd")
const ObjectiveHud := preload("res://scripts/ui/objective_hud.gd")
const TalkPrompt := preload("res://scripts/ui/talk_prompt.gd")
const PauseMenu := preload("res://scripts/ui/pause_menu.gd")
const TextTheme := preload("res://scripts/ui/text_theme.gd")
const MapScreen := preload("res://scripts/ui/map_screen.gd")
const SpiritFigure := preload("res://scripts/spirit/spirit_figure.gd")
const LibraryScreen := preload("res://scripts/ui/library_screen.gd")
const LibraryFiles := preload("res://scripts/library/library_files.gd")
const DEER_SCENE := preload("res://scenes/deer.tscn")
const VILLAGER_SCENE := preload("res://scenes/villager.tscn")
const EnemyReveal := preload("res://systems/vision/enemy_reveal.gd")
const DeerTerrain := preload("res://scripts/enemies/deer_terrain.gd")

## Each of these flags is one scale Ulun carries, and widens the cone.
const SCALE_FLAGS := [FirstScale.TAKEN]
## Set once the sword's eye is turned to the wall: the cone goes back to pale.
const EYE_AWAY_FLAG := "sword_eye_away"

## Set before adding the scene to the tree to open a different map. It may
## carry an arrival name: "village@from_ruins". After that it is the name of
## the map that is open now.
var level_name := ""
## Folder to read levels from first (the repo's levels/ next to the exported
## app, by default). Tests point this at a fixture folder.
var levels_dir := ""
## The dialog files. Tests point this at their own store.
var dialog_store: Node

## Where the game saves itself. The title screen sets it; without one (tests,
## screenshots, after a test key) nothing is ever written.
var save_store: SaveStore
## The save to start from, set before adding the scene to the tree, or {}.
var resume := {}
## Set before adding the scene to the tree, on New game: the comic plays first,
## over the farm already loaded behind it.
var with_comic := false
## The comic while it is on screen, or null.
var comic: Comic
## From the comic's morning until Ulun has control: birds, and no music.
var _morning := false
var _comic_fade := -1.0
## What the comic hid on the HUD, to show again.
var _hidden_hud: Array[CanvasItem] = []

## Emitted after a death, once the room has been set back to its start.
signal room_restarted
## Emitted once a map is built and Ulun stands on his arrival spot.
signal map_loaded(map_name: String)

var grid: RefCounted
var companion: RefCounted
## The level's floor, walls and props.
var level_root: Node3D
## Everything that belongs to the open map; freed when the map changes.
var map_root: Node3D
## Carries footsteps, swings and crashes to the deer.
var noise_bus: Node
## Holds the deer, so a room restart can replace them all.
var deer_root: Node3D
## Holds the villagers.
var npc_root: Node3D
## What the deer know about this level's ground, shared by all of them.
var deer_terrain: RefCounted
## How far the story has gone. The save keeps its flags.
var story: RefCounted = StoryFlags.new()
## Stops the enemies and protects Ulun during scenes, chests, rests, map
## changes and camera cues.
var world: RefCounted = WorldHold.new()
var runner: RefCounted
## The villager Ulun can talk to right now, or the thing he can use, or null.
var talk_target: Node
## Kalunuyki's see-through figure.
var spirit: Node3D
## The "Talk" bubble drawn over the villager Ulun can talk to.
var talk_prompt: Control
## The pause menu (Resume, Map, Library, Quit).
var menu: Control
## The objective line and its red marker.
var objective_hud: Control
## The names over the people Ulun looks at, and the first-time icon on its way.
var name_labels: Control
var _icon_pop: Control
## The lessons of looking and moving after the opening.
var hints: Control
var _companions := {}

@onready var ulun: CharacterBody3D = $Ulun
@onready var camera: Camera3D = $Camera
@onready var vision: Node3D = $VisionSystem
@onready var post: MeshInstance3D = $Camera/VisionPost
@onready var hearts_hud: HBoxContainer = $Hud/Hearts
@onready var dialog_box: Control = $Hud/DialogBox
@onready var _fade: ColorRect = $Hud/Fade
@onready var _environment: Environment = $WorldEnvironment.environment
@onready var _sun: DirectionalLight3D = $Sun

var _restarting := false
var _changing_map := false
var _exit_overrides := {}
## Levels built ahead of time for the changes this map may go through, kept
## outside the tree until then: str(overrides) -> level node.
var _prepared := {}
var _pending_start_scene := ""
## Spots Ulun walks through to reach the start before the opening scene.
var _intro_walk: Array[Vector3] = []
## The trigger Ulun stood in at the last step, or {}.
var _under_trigger := {}
## The black opening of a new game while it runs.
var _opening: Node
var _walking_in := false
## True while the camera shows a wall opening.
var _cue_active := false
var _walk_scene := ""
## The light that travels with Ulun (only on in dark places).
var carried_light: OmniLight3D
## The preset the open map uses, or "" for the scene's own lighting.
var time_of_day := ""
var _default_light := {}
var _talking: Node
## An exit that leads nowhere, so it isn't tried again every frame.
var _broken_exit: Dictionary = {}
## Where Ulun comes back after falling: the last checkpoint he entered on this
## map, else the map's start.
var _return_cell := Vector2i.ZERO
## Set once Ulun has rested with the sword in his hand.
const FIRST_REST_SCENE := "first_rest"
## The chest opening or rest that is running, if any.
var _using: Node
## Tiles the story changed when the map opened (green crop rows).
var _story_tiles := {}
## How grey the water is, read when the map opened.
var _water_grey := 0.0
var _ambience: Node
## The music and its short cues.
var music: Node
## How much of each villager and calm deer is drawn.
var people: Node
## The herds of the open map.
var herds: Node
## The two-eyed door of the open map, with its pillar and floor button.
var door_puzzle: Node
## The hidden writing and the watching statues of the open map.
var shrine_rooms: Node
## The stone guardian of the open map.
var guardian_fight: Node
## The first scale's chamber of the open map.
var first_scale: Node
## The last image of the chapter, in the open map.
var home_night: Node
## Kalnal's bucket, while he sits at the river.
var _bucket: Node3D
## The part of the chapter F8 or F9 opened last.
var _part := -1
## Where Continue would put him: the last map entrance or resting place.
var _spot := Vector2i.ZERO
## Map, spot, restart point and flags as last written, so an unchanged game isn't written again.
var _saved := ""
## Set by a rest, which can change his hearts and nothing else.
var _save_due := false
## After a failed write, when to try again (engine milliseconds).
var _retry_save_at := 0


func _ready() -> void:
	if not resume.is_empty():
		story.start_from(resume["flags"])
		level_name = resume["map"]
	if dialog_store == null:
		dialog_store = Dialog
	for line in dialog_store.errors:
		MessageOverlay.add_persistent(line)
	_keep_sound_awake()
	_ambience = Ambience.new()
	add_child(_ambience)
	music = Music.new()
	music.name = "Music"
	add_child(music)
	noise_bus = NoiseBus.new()
	noise_bus.name = "Noises"
	add_child(noise_bus)
	ulun.noise_bus = noise_bus
	ulun.can_attack = can_attack
	ulun.walk_finished.connect(_on_walk_finished)
	world.changed.connect(func(held: bool) -> void: ulun.health.protected = held)
	_remember_default_light()
	carried_light = OmniLight3D.new()
	carried_light.name = "CarriedLight"
	carried_light.shadow_enabled = false
	carried_light.position.y = 1.2
	carried_light.visible = false
	ulun.add_child(carried_light)
	ConfigStore.reloaded.connect(func(_report: Dictionary) -> void: _apply_time_of_day())
	camera.target = ulun
	camera.make_current()
	vision.target = ulun
	vision.post_material = post.mesh.material
	var reveal: Node = EnemyReveal.new()
	reveal.name = "EnemyReveal"
	reveal.vision_system = vision
	people = PeopleReveal.new()
	people.name = "PeopleReveal"
	people.vision_system = vision
	people.speaker_of = func() -> Node: return _speaker_node(runner.current_speaker) if runner.is_playing() else null
	add_child(reveal)
	add_child(people)
	herds = Herds.new()
	herds.world = world
	herds.ulun = ulun
	herds.vision = vision
	herds.herd_left.connect(_on_herd_left)
	add_child(herds)
	door_puzzle = DoorPuzzle.new()
	door_puzzle.game = self
	add_child(door_puzzle)
	shrine_rooms = ShrineRooms.new()
	shrine_rooms.game = self
	add_child(shrine_rooms)
	guardian_fight = GuardianFight.new()
	guardian_fight.game = self
	add_child(guardian_fight)
	DevKeys.gold_preview_changed.connect(vision.set_gold)
	DevKeys.gold_preview_changed.connect(_on_gold_preview)
	DevKeys.next_map_requested.connect(open_next_dev_map)
	DevKeys.sword_toggled.connect(toggle_sword)
	DevKeys.next_part_requested.connect(open_next_part)
	DevKeys.shrine_requested.connect(open_shrine)
	DevKeys.blur_requested.connect(_try_next_blur)
	DevKeys.far_sight_requested.connect(_toggle_far_sight)
	ulun.health.changed.connect(hearts_hud.show_hearts)
	hearts_hud.show_hearts(ulun.health.hearts, ulun.health.max_hearts)
	ulun.died.connect(_on_ulun_died)
	talk_prompt = TalkPrompt.new()
	talk_prompt.name = "TalkPrompt"
	$Hud.add_child(talk_prompt)
	$Hud.move_child(talk_prompt, _fade.get_index())
	hints = ControlHints.new()
	hints.name = "ControlHints"
	hints.story = story
	hints.ulun = ulun
	hints.busy = func() -> bool: return runner.is_playing() or menu.is_open() or _changing_map or _walking_in or world.is_held()
	$Hud.add_child(hints)
	$Hud.move_child(hints, _fade.get_index())
	name_labels = NameLabels.new()
	name_labels.name = "NameLabels"
	$Hud.add_child(name_labels)
	$Hud.move_child(name_labels, _fade.get_index())
	objective_hud = ObjectiveHud.new()
	objective_hud.name = "ObjectiveHud"
	$Hud.add_child(objective_hud)
	$Hud.move_child(objective_hud, _fade.get_index())
	menu = PauseMenu.new()
	menu.name = "PauseMenu"
	menu.story = story
	menu.screen_factory = _make_menu_screen
	menu.quit_requested.connect(_quit)
	menu.opened.connect(objective_hud.hide)
	$Hud.add_child(menu)
	$Hud.move_child(menu, _fade.get_index())
	runner = DialogRunner.new(dialog_store, dialog_box, story, _on_event)
	runner.scene_started.connect(func(_id: String) -> void: _refresh_controls())
	runner.scene_finished.connect(_on_scene_finished)
	runner.scene_finished.connect(func(_id: String) -> void: _end_morning())
	runner.line_shown.connect(_on_line_icon)
	runner.scene_finished.connect(func(_id: String) -> void: _end_icon_pop())
	first_scale = FirstScale.new()
	first_scale.game = self
	add_child(first_scale)
	home_night = HomeNight.new()
	home_night.game = self
	add_child(home_night)
	story.flag_changed.connect(_on_flag_changed)
	_add_spirit()
	if ConfigStore.debug.dev_tools_enabled and resume.is_empty():
		var asked := Screenshot.parse_map(OS.get_cmdline_user_args())
		if asked != "":
			level_name = asked
	if level_name == "":
		level_name = ConfigStore.level.start_level
	var spec := MapLoader.split_spec(level_name)
	load_map(spec[0], spec[1])
	if not resume.is_empty():
		_return_to_save()
	var ahead := Screenshot.parse_comic(OS.get_cmdline_user_args()) if ConfigStore.debug.dev_tools_enabled else -1.0
	if resume.is_empty() and (with_comic or ahead >= 0.0):
		_start_comic()
	else:
		_play_pending_start_scene()
	_apply_text_theme()
	ConfigStore.reloaded.connect(func(_report: Dictionary) -> void: _apply_text_theme())
	_apply_screenshot_arguments()
	if comic != null and ahead > 0.0:
		comic.fast_forward(ahead)


# --- the comic ---

## The comic covers the farm, which waits: the opening and its first scene are
## not started until the comic's morning.
func _start_comic() -> void:
	var layer := CanvasLayer.new()
	layer.name = "ComicLayer"
	layer.layer = $Hud.layer + 1
	add_child(layer)
	comic = Comic.new()
	comic.name = "Comic"
	comic.grow_seconds = Opening.seconds(ConfigStore.level)
	comic.morning.connect(_on_comic_morning)
	comic.finished.connect(_on_comic_finished)
	# The black the opening starts from. The rest of the HUD waits.
	_fade.color.a = 1.0
	for child: Node in $Hud.get_children():
		if child is CanvasItem and child != _fade and child.visible:
			child.visible = false
			_hidden_hud.append(child)
	# The farm is silent under the comic, which has its own sounds.
	var none: Array[String] = []
	_ambience.play(none)
	# Built now, while the screen is black, so the morning doesn't stall on it.
	Sounds.stream("morning_birds")
	layer.add_child(comic)
	_comic_fade = comic.timeline.number("music_fade_seconds", 0.5)
	_refresh_controls()


func _on_comic_morning() -> void:
	_morning = true
	var loops: Array[String] = []
	loops.assign(companion.ambience)
	loops.append("morning_birds")
	_ambience.play(loops)
	_play_pending_start_scene()
	# Only the opening lifts the black, and only a walk or a scene ends the
	# morning. A farm with a broken file has neither.
	if _opening == null:
		_fade.color.a = 0.0
	if not _walking_in and not runner.is_playing():
		_end_morning()
	_refresh_controls()


func _on_comic_finished() -> void:
	comic.get_parent().queue_free()
	comic = null
	for item in _hidden_hud:
		item.visible = true
	_hidden_hud.clear()
	_refresh_controls()


## True while the comic hides the farm; false once its eye opens.
func _comic_covers() -> bool:
	return comic != null and not comic.timeline.is_over()


## The first scene is over: the birds leave and the place's music starts.
func _end_morning() -> void:
	if not _morning:
		return
	_morning = false
	_ambience.play(companion.ambience)


# --- saving ---

## Puts him where the save left him, with its hearts.
func _return_to_save() -> void:
	var cell: Vector2i = resume["spot"]
	if not grid.is_open_floor(cell):
		cell = grid.start_cell()
	_spot = cell
	if resume.has("back") and grid.is_open_floor(resume["back"]):
		_return_cell = resume["back"]
	ulun.teleport(Grid.world_position(cell))
	camera.snap()
	_apply_hearts()
	ulun.health.restore(resume["hearts"])
	# The lessons he hasn't learned show again.
	hints.active = true


## Writes the save once nothing is going on, if anything changed. Never in the
## middle of a scene, a fall or a map change, so a save is always a place to
## start from.
func _autosave() -> void:
	if save_store == null or not _is_quiet() or _ending_is_ready():
		return
	if Time.get_ticks_msec() < _retry_save_at:
		return
	var flags := _flags_to_save()
	var key := str([level_name, _spot, _return_cell, flags])
	if key == _saved and not _save_due:
		return
	if save_store.write({"map": level_name, "spot": _spot, "back": _return_cell, "hearts": ulun.health.hearts, "flags": flags}):
		_saved = key
		_save_due = false
	else:
		_retry_save_at = Time.get_ticks_msec() + int(ConfigStore.level.save_retry_seconds * 1000.0)
		MessageOverlay.add_persistent("The game could not be saved (%s)" % save_store.path)


func _is_quiet() -> bool:
	return not (comic != null or runner.is_playing() or world.is_held() or _changing_map or _restarting or _walking_in or ulun.health.is_dead())


## True while the chapter's last scene is waiting in this map. Saving stops
## then, so Continue returns to before he walked in.
func _ending_is_ready() -> bool:
	if companion.night.is_empty():
		return false
	return companion.triggers.any(func(trigger: Dictionary) -> bool:
		return trigger["scene"] == companion.night["scene"] and story.passes(trigger["when"], trigger["unless"]))


## The story's flags, without the deer healed in a fight that isn't won yet:
## like after a fall, that fight starts again.
func _flags_to_save() -> Array:
	var flags: Array = story.all_flags()
	for herd in companion.herds:
		for flag in _unfinished_flags(herd):
			flags.erase(flag)
	return flags


## The gold preview can open what only the sword should.
func _on_gold_preview(on: bool) -> void:
	if on:
		_stop_saving()


## A test key changes the story, so from then on the player's save is left alone.
func _stop_saving() -> void:
	if save_store == null:
		return
	save_store = null
	MessageOverlay.add_transient("Test key used: nothing more is saved until you restart the game")


func _physics_process(_delta: float) -> void:
	_ambience.listen(ulun.ground_position(), _delta)
	# Until the morning he stands where the comic found him.
	if _changing_map or _restarting or _comic_covers():
		return
	if runner.is_playing():
		_clear_talk_target()
		return
	if world.is_held():
		_clear_talk_target()
	else:
		_update_talk_target()
	if not world.is_held() and (_notice_chest() or _notice_carving()):
		return
	_update_carvings(_delta)
	if not world.is_held():
		door_puzzle.tick(_delta)
		if not runner.is_playing():
			shrine_rooms.tick(_delta)
		if not runner.is_playing() and not world.is_held():
			guardian_fight.tick()
		if not runner.is_playing() and not world.is_held():
			first_scale.tick()
		if runner.is_playing() or world.is_held():
			return
	_update_hidden_areas()
	_lower_ulun_on_steps()
	Fadeable.update(get_tree().get_nodes_in_group(Fadeable.GROUP), ulun.global_position + Vector3(0, 0.6, 0), camera.global_transform.basis.z, _delta, ConfigStore.level)
	_update_plants(_delta)
	var cell := Vector2i(floori(ulun.global_position.x), floori(ulun.global_position.z))
	var checkpoint: Dictionary = companion.checkpoint_under(cell, story)
	if not checkpoint.is_empty():
		_return_cell = checkpoint["back"]
	var trigger := MapLoader.trigger_under(companion, cell, story)
	# A repeating trigger speaks as he walks in, not for as long as he stays.
	var stayed: bool = trigger == _under_trigger and trigger.get("repeat", false)
	_under_trigger = trigger
	if not trigger.is_empty() and not stayed:
		if runner.play(trigger["scene"]) and trigger["look_at"] != null:
			ulun.look_toward(Grid.world_position(trigger["look_at"]))
		return
	var entry := MapLoader.exit_under(companion, cell, story)
	if not entry.is_empty():
		_use_exit(entry)


func _exit_tree() -> void:
	_drop_prepared_levels()


func _process(_delta: float) -> void:
	if runner == null:
		return
	_update_music()
	_update_eye_glow()
	DarkPictures.light(self, _delta)
	var gamepad: bool = ulun.look.device == LookInput.Device.GAMEPAD
	if runner.is_playing():
		talk_prompt.hide_prompt()
		dialog_box.set_hint(gamepad)
		_point_bubble()
	elif talk_target != null:
		talk_prompt.show_at(_over_head(talk_target), gamepad, ConfigStore.npc.prompt_size, talk_target.prompt if "prompt" in talk_target else "Talk", _name_of(talk_target) if _is_clear(talk_target) else {})
	else:
		talk_prompt.hide_prompt()
	_update_name_labels(_delta)
	_autosave()
	# Last, so the marker can stay above this frame's labels.
	_update_objective()


## The screen point above a person's head.
func _over_head(person: Node3D) -> Vector2:
	var head: Vector3 = person.global_position + Vector3.UP * _head_height(person)
	return camera.unproject_position(head) - Vector2(0, ConfigStore.npc.prompt_gap_pixels)


## The term of a named villager, or {} for anyone or anything else.
func _name_of(person: Node) -> Dictionary:
	if not person is Villager or person.id == "":
		return {}
	return dialog_store.terms.terms.get(person.id, {})


## True when Ulun sees that person sharp: there, and inside the cone.
func _is_clear(person: Node) -> bool:
	return people.presence_of(person) > 0.5 and vision.visibility.is_point_visible(person.ground_position())


func _update_name_labels(delta: float) -> void:
	var wanted := {}
	var dropped: Array = []
	var free: bool = not (runner.is_playing() or menu.is_open() or _changing_map or _walking_in)
	for villager in get_tree().get_nodes_in_group("npcs"):
		var who := _name_of(villager)
		if who.is_empty():
			continue
		if not free or (villager == talk_target and talk_prompt.visible):
			# The bubble or the joined prompt already names them.
			dropped.append(villager.get_instance_id())
		elif villager.ground_position().distance_to(ulun.ground_position()) <= ConfigStore.npc.label_range_tiles and _is_clear(villager):
			wanted[villager.get_instance_id()] = {"point": _over_head(villager), "who": who}
	name_labels.update(wanted, delta, dropped)


## The first time someone speaks, their icon goes from them to the bubble.
## Whoever can't be seen then (a shout from far off) keeps the pop for later.
func _on_line_icon(speaker_id: String, _mark: String) -> void:
	_end_icon_pop()
	var flag := "met:" + speaker_id
	var who: Dictionary = dialog_store.terms.terms.get(speaker_id, {})
	if who.is_empty() or story.has(flag):
		return
	var node := _speaker_node(speaker_id)
	# By ID, so a speaker removed while the icon travels is simply gone.
	var speaker := node.get_instance_id()
	var from := func() -> Vector2: return _over_head(instance_from_id(speaker)) if is_instance_id_valid(speaker) else Vector2.ZERO
	if speaker_id == "Kalunuyki":
		from = func() -> Vector2: return camera.unproject_position(ulun.eye_spot())
	elif speaker_id != "Ulun":
		if node == ulun or node.global_position.distance_to(ulun.global_position) > PeopleReveal.full_tiles(ConfigStore.vision, vision.visibility) or not vision.visibility.reaches(node.ground_position()):
			return
	story.set_flag(flag)
	_icon_pop = IconPop.new()
	_icon_pop.name = "IconPop"
	_icon_pop.from = from
	_icon_pop.to = dialog_box.speaker_icon_area
	_icon_pop.done.connect(dialog_box.set_speaker_icon_shown.bind(true))
	dialog_box.set_speaker_icon_shown(false)
	$Hud.add_child(_icon_pop)
	$Hud.move_child(_icon_pop, _fade.get_index())
	_icon_pop.setup(dialog_box.icon_path(speaker_id), who["icon"])


func _end_icon_pop() -> void:
	if is_instance_valid(_icon_pop):
		_icon_pop.finish()
	_icon_pop = null


## Aims the bubble at whoever speaks and keeps it off them. It also stays off
## the spirit, the people around him and the guardian, when there is room.
func _point_bubble() -> void:
	var speaker := _speaker_node(runner.current_speaker)
	var tall := _head_height(speaker)
	var head := speaker.global_position + Vector3.UP * tall
	var others := Rect2()
	if spirit.is_showing():
		others = _screen_area(head, tall).merge(_screen_area(ulun.global_position + Vector3.UP * _head_height(ulun), _head_height(ulun)))
		others = others.merge(_screen_area(spirit.head_point(), spirit.height()))
		if runner.current_speaker == SpiritFigure.SPEAKER:
			head = spirit.head_point()
			tall = spirit.height()
	elif home_night.sword != null and runner.current_speaker == SpiritFigure.SPEAKER:
		tall = ConfigStore.sword_look.picture_height_tiles
		head = home_night.sword.global_position + Vector3.UP * tall
	var area := _screen_area(head, tall)
	var watched: Node3D = guardian_fight.shown_in(runner.current_scene)
	if watched != null:
		var height: float = ConfigStore.guardian.height_tiles
		var there := _screen_area(watched.global_position + Vector3.UP * height, height)
		others = there if not others.has_area() else others.merge(there)
	dialog_box.keep_clear(area, area.merge(others) if others.has_area() else Rect2())
	dialog_box.point_at(camera.unproject_position(head))


## A standing figure on screen, from its head down `tall` tiles to its feet.
func _screen_area(head: Vector3, tall: float) -> Rect2:
	var top := camera.unproject_position(head)
	var feet := camera.unproject_position(head - Vector3.UP * tall)
	var half: float = ConfigStore.spirit.half_width_tiles * camera.unproject_position(head + camera.global_basis.x).distance_to(top)
	return Rect2(top.x - half, top.y, half * 2.0, feet.y - top.y)


func _add_spirit() -> void:
	spirit = SpiritFigure.new()
	spirit.ulun = ulun
	spirit.is_open = func(cell: Vector2i) -> bool: return grid.is_open_floor(cell)
	spirit.may_show = can_attack
	spirit.people = _people_near_spirit
	add_child(spirit)
	runner.line_shown.connect(spirit.on_line)
	runner.scene_finished.connect(spirit.on_scenes_finished)


## Whoever Ulun is talking to, so the spirit doesn't cover them.
func _people_near_spirit() -> Array:
	if is_instance_valid(_talking) and _talking is Villager:
		return [{"spot": _talking.ground_position(), "height": _talking.head_height()}]
	return []


## The sword's eye glows only while one of Kalunuyki's own lines is showing.
func _update_eye_glow() -> void:
	var speaking: bool = runner.current_speaker == SpiritFigure.SPEAKER and runner.state in [DialogRunner.State.TYPING, DialogRunner.State.READING]
	var goal := 0.0
	if speaking and ConfigStore.spirit.show != "off":
		goal = ConfigStore.spirit.glow_faint_strength if spirit.is_faint() else ConfigStore.spirit.glow_strength * spirit.flicker()
	ulun.held_sword.eye_glow_goal = goal
	if home_night.sword != null:
		home_night.sword.show_glow(goal)


## The companion of any map by name (read once), for finding the exit toward a
## target on another map. Null when the map has none.
func _companion_of(map_name: String) -> Variant:
	if map_name == level_name:
		return companion
	if not _companions.has(map_name):
		var levels: String = levels_dir if levels_dir != "" else Store.exported_app_levels_dir()
		_companions[map_name] = MapLoader.load_map(map_name, levels)["companion"] if MapLoader.exists(map_name, levels) else null
	return _companions[map_name]


## Shows the objective text and puts a marker over each target on this map
## (or on the exit toward it). Both hide during a scene, a map change and in the menu.
func _update_objective() -> void:
	var router: RefCounted = dialog_store.objectives
	var step: Dictionary = router.current_step(story)
	people.followed_id = ""
	for target in router.live_targets(step, story):
		if target["kind"] == "follow" and target["map"] == level_name:
			people.followed_id = target["value"]
	var hidden: bool = comic != null or runner.is_playing() or menu.is_open() or _changing_map or _walking_in or home_night.is_ending or step.is_empty()
	objective_hud.visible = not hidden
	if hidden:
		return
	objective_hud.set_heading(_plain_text(router.heading))
	objective_hud.set_text(_goal_markup(step["text"]))
	var points: Array[Vector2] = []
	for cell in router.marker_points(step, story, level_name, _companion_of, _villager_spot):
		var world := Vector3(cell.x, ConfigStore.objective.height_tiles, cell.y)
		points.append(camera.unproject_position(world))
	var avoid: Array[Rect2] = name_labels.areas()
	if talk_prompt.visible:
		avoid.append(talk_prompt.area())
	objective_hud.show_markers(points, get_viewport().get_visible_rect(), avoid)


## Where that villager is on this map now, or null.
func _villager_spot(id: String) -> Variant:
	for villager in get_tree().get_nodes_in_group("npcs"):
		if villager.id == id and not villager.is_queued_for_deletion():
			return villager.ground_position()
	return null


## The goal line's BBCode: names with their icons, as in the dialog.
func _goal_markup(text: String) -> String:
	var pieces: Array[Dictionary] = dialog_store.terms.split(text, "objective", [] as Array[String])
	return dialog_box.markup(pieces, ConfigStore.objective.icon_size)


## Text with its {Name} tags written as "icon Name".
func _plain_text(text: String) -> String:
	var out := ""
	for piece in dialog_store.terms.split(text, "objective", [] as Array[String]):
		out += piece["text"] if piece["kind"] == "text" else "%s %s" % [piece["icon"], piece["name"]]
	return out


## Gives all game text the font from config/text.tres and sizes the map name.
func _apply_text_theme() -> void:
	TextTheme.apply(get_window(), ConfigStore.text)
	TextTheme.apply_to_layer($Hud, ConfigStore.text)
	var settings: LabelSettings = $Hud/Label.label_settings
	settings.font_size = ConfigStore.text.label_size


## Who says a line: the villager Ulun is talking to when the line is theirs,
## else the nearest one of that name, else Ulun. Unnamed villagers all have the
## same empty name.
func _speaker_node(speaker_id: String) -> Node3D:
	if is_instance_valid(_talking) and _talking is Villager and _talking.id == speaker_id:
		return _talking
	var nearest: Node3D = ulun
	var best := INF
	for villager in get_tree().get_nodes_in_group("npcs"):
		var away: float = villager.ground_position().distance_to(ulun.ground_position())
		if villager.id == speaker_id and away < best:
			best = away
			nearest = villager
	return nearest


func _head_height(node: Node3D) -> float:
	if node == ulun:
		return ConfigStore.player.sprite_height_tiles + 0.1
	return node.head_height() + 0.1


## --story=, --map=, --at=, --look=, --play= and --menu= (see Screenshot): set up a chosen
## moment for a screenshot.
func _apply_screenshot_arguments() -> void:
	if not ConfigStore.debug.dev_tools_enabled:
		return
	var args := OS.get_cmdline_user_args()
	for flag in Screenshot.parse_story(args):
		story.set_flag(flag)
	if Screenshot.parse_map(args) != "":
		# A picture of a map, not of its opening scene.
		for i in 10:
			await get_tree().physics_frame
		ulun.finish_walk()
		runner.skip()
	var at := Screenshot.parse_at(args)
	if at.x >= 0:
		ulun.teleport(Grid.world_position(at))
		camera.snap()
	var look := Screenshot.parse_look(args)
	if look != Vector2.ZERO:
		ulun.look.hold = look
	var play := Screenshot.parse_play(args)
	if not play.is_empty():
		for i in 10:
			await get_tree().physics_frame
		ConfigStore.dialog.characters_per_second = 0.0
		if runner.is_playing():
			runner.skip()
		runner.play(play["scene"])
		for i in play["lines"]:
			await _scene_event_over()
			runner.interact()
		await _scene_event_over()
	var screen := Screenshot.parse_menu(args)
	if screen != "":
		for i in 10:
			await get_tree().physics_frame
		menu.open()
		if screen != "main":
			menu.choose(screen)


## Waits while the scene waits for a shake, the sword waking and the like.
func _scene_event_over() -> void:
	while runner.state == DialogRunner.State.EVENT:
		await get_tree().process_frame


## Builds the Map or Library screen. The files are read again each time, and
## any mistakes in them go on screen.
func _make_menu_screen(id: String) -> Control:
	var loaded := LibraryFiles.load_all(dialog_store.terms)
	for line in loaded["errors"]:
		MessageOverlay.add_persistent(line)
	if id == "map":
		var screen := MapScreen.new()
		screen.setup(ConfigStore.menu, loaded["map"], story, dialog_store.terms, level_name)
		return screen
	var library := LibraryScreen.new()
	library.setup(ConfigStore.menu, loaded["book"], story)
	return library


func _quit() -> void:
	get_tree().quit()


## The menu opens only when nothing else is in charge: no scene, map change,
## respawn or walk-in. (Timers keep running while the game is paused, so
## these gates are what keep those from finishing behind the menu.)
func _can_open_menu() -> bool:
	return not (comic != null or runner.is_playing() or world.is_held() or _changing_map or _restarting or _walking_in or menu.is_open())


func _unhandled_input(event: InputEvent) -> void:
	# Not even Pause: it would skip the walk and the scene behind the comic.
	if comic != null:
		return
	if _walking_in and event.is_action_pressed("pause"):
		ulun.finish_walk()
		get_viewport().set_input_as_handled()
	elif runner.is_playing() and event.is_action_pressed("pause"):
		runner.skip()
		music.end_cue("cue_sword_wakes")
		get_viewport().set_input_as_handled()
	elif runner.is_playing() and event.is_action_pressed("ui_accept"):
		_end_icon_pop()
		runner.interact()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause") and _can_open_menu():
		menu.open()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		if runner.is_playing():
			_end_icon_pop()
			runner.interact()
			get_viewport().set_input_as_handled()
		elif talk_target != null and not _changing_map and not _restarting:
			_use(talk_target)
			get_viewport().set_input_as_handled()
	elif runner.state == DialogRunner.State.CHOOSING:
		if event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
			runner.move_choice(-1)
		elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
			runner.move_choice(1)


# --- the level's props: the altar and the sun carvings ---

func _build_level() -> void:
	level_root = _built(map_root, _exit_overrides)
	_dress_level()


func _built(parent: Node, overrides: Dictionary) -> Node3D:
	return Builder.build(grid, parent, ConfigStore.level, ConfigStore.vision, _story_tiles.merged(overrides, true), companion)


## Building a whole map takes long enough to be seen as a freeze, so the levels
## this map may change to are built now, while the screen is still black.
func _prepare_coming_levels() -> void:
	for overrides in MapLoader.coming_overrides(companion, story):
		var holder := Node3D.new()
		var level := _built(holder, overrides)
		holder.remove_child(level)
		holder.free()
		_prepared[str(overrides)] = level


func _drop_prepared_levels() -> void:
	for level: Node in _prepared.values():
		level.free()
	_prepared.clear()


func _dress_level() -> void:
	Water.set_grey(level_root, _water_grey)
	_light_houses()
	_restore_props()


## A lamp is lit in the houses whose flags are all set. The builder makes them
## in the companion's order.
func _light_houses() -> void:
	var houses := level_root.get_children().filter(func(node: Node) -> bool: return node is House)
	for i in houses.size():
		var flags: Array = companion.buildings[i]["lit_when"]
		houses[i].set_lit(not flags.is_empty() and story.passes(flags, []))


## The flag that remembers a carving was opened (so a rebuilt map keeps it).
func carving_flag(carving: Node) -> String:
	return "carving:%s:%d,%d" % [level_name, carving.cell.x, carving.cell.y]


## Puts the props back as the story left them: opened carvings stay open and
## the altar's sword is gone once it has been drawn.
func _restore_props() -> void:
	for carving in get_tree().get_nodes_in_group("carvings"):
		if carving.link == "" and level_root.is_ancestor_of(carving) and story.has(carving_flag(carving)):
			_open_carving(carving, true)
	for area in get_tree().get_nodes_in_group("hidden_areas"):
		if level_root.is_ancestor_of(area) and story.has(area.reveal_flag):
			area.reveal()
			for i in area.sections.size():
				if story.has(_section_flag(area, i)):
					area.show_section(i)
	for chest in get_tree().get_nodes_in_group(Chest.GROUP):
		if chest is Chest and level_root.is_ancestor_of(chest) and story.has(Chest.flag(chest.id)):
			chest.show_open()
	for place in get_tree().get_nodes_in_group(Chest.GROUP):
		if place is RestingPlace and level_root.is_ancestor_of(place):
			place.allowed = _no_enemy_near
	door_puzzle.restore(level_root)
	shrine_rooms.restore(level_root)
	guardian_fight.restore(level_root)
	first_scale.restore(level_root)
	home_night.restore(level_root)
	_update_altar()


## Ulun's picture sinks as he walks down the steps of a hole.
func _lower_ulun_on_steps() -> void:
	var drop := 0.0
	for built in get_tree().get_nodes_in_group("stairs_hole"):
		if level_root != null and level_root.is_ancestor_of(built):
			drop = built.drop_at(ulun.global_position)
	ulun.visual_drop = drop


func _section_flag(area: Node, index: int) -> String:
	return "hidden:%s:%s:%d" % [level_name, area.reveal_flag, index]


## Switches on the hidden sections Ulun has walked up to and remembers them.
func _update_hidden_areas() -> void:
	if level_root == null:
		return
	var cell := Vector2i(floori(ulun.global_position.x), floori(ulun.global_position.z))
	for area in get_tree().get_nodes_in_group("hidden_areas"):
		if level_root.is_ancestor_of(area) and area.revealed:
			area.visit(cell)
			for i in area.sections.size():
				if area.sections[i]["shown"]:
					story.set_flag(_section_flag(area, i))


func _update_altar() -> void:
	if level_root == null:
		return
	for altar in get_tree().get_nodes_in_group("npcs"):
		if altar.has_method("set_sword_present") and level_root.is_ancestor_of(altar):
			altar.set_sword_present(not story.has("has_sword"))


## Each frame: a carving the gold cone is resting on counts up, and opens
## when it has rested long enough.
func _update_carvings(delta: float) -> void:
	for carving in get_tree().get_nodes_in_group("carvings"):
		if carving.link != "" or carving.timer.is_open or not level_root.is_ancestor_of(carving) or not story.passes(carving.needs, []):
			continue
		var seen: bool = vision.visibility.is_point_visible(carving.sight_point())
		var opened: bool = carving.timer.step(vision.is_gold(), seen, delta)
		carving.show_progress(carving.timer.progress, carving.timer.rest_seconds)
		if opened:
			_open_carving(carving, false)


func _open_carving(carving: Node, quietly: bool) -> void:
	carving.timer.is_open = true
	var seconds: float = 0.0 if quietly else ConfigStore.vision.door_open_seconds
	carving.light_up(ConfigStore.vision.carving_glow_color, ConfigStore.vision.carving_glow_strength, quietly)
	if not quietly:
		play_sound("eye_open")
	if quietly:
		for wall in carving.walls:
			wall.open(0.0)
		return
	story.set_flag(carving_flag(carving))
	_reveal_cue(carving, func() -> void:
		if carving.scene != "":
			var entry: Dictionary = carving.get_meta("entry", {})
			if story.passes(entry.get("when", []), entry.get("unless", [])) and not story.seen(carving.scene):
				runner.play(carving.scene))


## The camera goes to the wall, the wall shakes and sheds dust, and then it
## slides down; hidden areas this carving reveals appear, the camera returns
## and `done` runs. Ulun can't move meanwhile.
func _reveal_cue(carving: Node, done: Callable) -> void:
	if carving.walls.is_empty():
		play_sound("stone_scrape")
		done.call()
		return
	var wall: Node = carving.walls[0]
	_cue_active = true
	_refresh_controls()
	var level := ConfigStore.camera
	camera.look_finished.connect(func() -> void:
		_cue_active = false
		_refresh_controls()
		done.call(), CONNECT_ONE_SHOT)
	camera.look_at_point(wall.global_position * Vector3(1, 0, 1))
	# After the carving's own sound, so the two don't cover each other.
	get_tree().create_timer(ConfigStore.puzzle.carving_sound_seconds).timeout.connect(play_sound.bind("rumble"))
	for each in carving.walls:
		_add_rubble_puff(each.global_position * Vector3(1, 0, 1) + Vector3(0, 0.1, 0), 0.0)
	var seconds: float = ConfigStore.vision.door_open_seconds
	wall.shake(level.look_shake_seconds, level.look_shake_tiles, func() -> void:
		play_sound(wall.open_sound if "open_sound" in wall else "stone_scrape")
		for each in carving.walls:
			each.open(seconds)
		var flag := carving_flag(carving)
		get_tree().create_timer(seconds).timeout.connect(func() -> void:
			for area in get_tree().get_nodes_in_group("hidden_areas"):
				if is_instance_valid(area) and area.reveal_flag == flag:
					area.reveal()))


## Plays one of the placeholder sounds (or its real recording) once.
func _keep_sound_awake() -> void:
	var player := AudioStreamPlayer.new()
	player.name = "SoundKeepAwake"
	player.stream = Sounds.silence()
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.autoplay = true
	add_child(player)


func play_sound(sound_name: String) -> void:
	Sounds.play_once(self, sound_name)


# --- the music ---

## The piece for this place and moment, and how loud it may be. Cues are
## started where their moment happens, never from a story flag, so loading a
## save or jumping ahead plays none.
func _update_music() -> void:
	var fight: String = guardian_fight.music()
	music.piece = fight if fight != "" else companion.music_for(story)
	# The comic has its own pieces, once each; the morning after has none.
	music.loop = not _comic_covers()
	music.fade_seconds = _comic_fade if comic != null or _morning else -1.0
	if _comic_covers():
		music.piece = comic.music_piece()
	elif _morning:
		music.piece = ""
	music.second = guardian_fight.guardian.brain.strikes >= ConfigStore.music.guardian_second_layer_strikes if fight != "" else vision.is_gold()
	music.second_seconds = ConfigStore.vision.color_transition_seconds
	var config: Resource = ConfigStore.music
	var duck: float = config.dialog_duck_db if runner.is_playing() else 0.0
	if get_tree().get_nodes_in_group("enemies").any(func(enemy: Node) -> bool: return "brain" in enemy and enemy.brain.has_method("is_hunting") and enemy.brain.is_hunting()):
		duck = maxf(duck, config.hunt_duck_db)
	music.duck_db = duck


## A cue for a moment of a scene; none while the player is skipping it.
func _scene_cue(cue: String) -> void:
	if not runner.skipping:
		music.cue(cue)


# --- the light ---

func _remember_default_light() -> void:
	_default_light = {
		"sky": _environment.background_color, "ambient": _environment.ambient_light_color,
		"ambient_energy": _environment.ambient_light_energy, "fog": _environment.fog_enabled,
		"sun_color": _sun.light_color, "sun_energy": _sun.light_energy, "sun_basis": _sun.basis,
	}


## Lights the open map with its time-of-day preset: the sky, the ambient light,
## the haze, the sun and the cone's dimming and reach. A map with no preset
## keeps the scene's own lighting and vision.tres.
func _apply_time_of_day() -> void:
	time_of_day = companion.preset_for(story) if companion != null else ""
	var preset: Resource = ConfigStore.time_of_day.get(time_of_day)
	if time_of_day != "" and preset == null:
		MessageOverlay.add_persistent("%s: there is no time of day called \"%s\"; using the default light" % [companion.source, time_of_day])
	if preset == null:
		_environment.background_color = _default_light["sky"]
		_environment.ambient_light_color = _default_light["ambient"]
		_environment.ambient_light_energy = _default_light["ambient_energy"]
		_environment.fog_enabled = _default_light["fog"]
		_sun.light_color = _default_light["sun_color"]
		_sun.light_energy = _default_light["sun_energy"]
		_sun.basis = _default_light["sun_basis"]
		_sun.visible = true
		vision.clear_overrides()
		carried_light.visible = false
		return
	_environment.background_color = preset.sky_color
	_environment.ambient_light_color = preset.ambient_color
	_environment.ambient_light_energy = preset.ambient_energy
	_environment.fog_enabled = preset.fog_enabled
	_environment.fog_light_color = preset.fog_color
	_environment.fog_density = preset.fog_density
	_sun.light_color = preset.sun_color
	_sun.light_energy = preset.sun_energy
	_sun.visible = preset.sun_energy > 0.0
	_sun.basis = Basis.from_euler(Vector3(-deg_to_rad(preset.sun_height_degrees), deg_to_rad(preset.sun_direction_degrees), 0.0))
	for room in get_tree().get_nodes_in_group(HouseInterior.GROUP):
		room.set_sky(preset.sky_color)
	vision.set_overrides(preset.dimming, preset.cone_range_tiles, preset.paleness, preset.far_sight)
	carried_light.visible = preset.carried_light_energy > 0.0
	carried_light.light_energy = preset.carried_light_energy
	carried_light.light_color = preset.carried_light_color
	carried_light.omni_range = preset.cone_range_tiles


# --- the sword ---

## True when Ulun can attack: the sword is drawn, or this map grants it.
func can_attack() -> bool:
	return story.has("has_sword") or (companion != null and companion.grants_sword)


## F7: gives or takes away the sword.
func toggle_sword() -> void:
	_stop_saving()
	if story.has("has_sword"):
		story.clear_flag("has_sword")
	else:
		story.set_flag("has_sword")


## The cone is gold with the sword, unless its eye is turned away, and wider
## with every scale.
func _apply_sword_state() -> void:
	vision.set_gold(can_attack() and not story.has(EYE_AWAY_FLAG))
	vision.scales = SCALE_FLAGS.filter(story.has).size()
	_update_altar()


func _on_flag_changed(flag: String, _on: bool) -> void:
	if flag.begins_with(Chest.flag("")):
		_apply_hearts()
	if flag == "has_sword" or flag == EYE_AWAY_FLAG or flag in SCALE_FLAGS:
		_apply_sword_state()
	_refresh_exits()


# --- hearts and chests ---

## Ulun's hearts follow the chests the story remembers.
func _apply_hearts() -> void:
	var opened: int = story.all_flags().filter(func(flag: String) -> bool: return flag.begins_with(Chest.flag(""))).size()
	ulun.health.set_extra(opened * ConfigStore.combat.hearts_per_chest)


## Opens a chest while the world stands still. The story remembers it when the
## heart lands.
func _open_chest(chest: Chest) -> void:
	_hold("chest", true)
	ulun.look_toward(chest.global_position)
	var opening := ChestOpening.new()
	_using = opening
	opening.setup(chest, hearts_hud, ulun.health, ConfigStore.chest)
	music.cue("cue_heart_chest")
	# The cue has a chime of its own.
	opening.sound.connect(func(sound_name: String) -> void:
		if sound_name != "heart_chime" or music.cue_playing() != "cue_heart_chest":
			play_sound(sound_name))
	opening.lid_opened.connect(func() -> void: Effects.dust(map_root, chest.global_position + Vector3.UP * 0.4, 0.0, ConfigStore.level))
	opening.landed.connect(func() -> void: story.set_flag(Chest.flag(chest.id)))
	opening.finished.connect(func() -> void:
		ulun.stop_looking()
		_hold("chest", false)
		var scene: String = companion.chest_at(Vector2i(chest.ground_position().floor())).get("opened_scene", "")
		if scene != "" and not story.seen(scene):
			runner.play(scene))
	$Hud.add_child(opening)
	$Hud.move_child(opening, _fade.get_index())


## True when the cone rests on something near enough for Ulun to remark on it.
## He sees farther than that by day.
func _is_noticed(at: Vector2) -> bool:
	return vision.visibility.origin.distance_to(at) <= ConfigStore.vision.notice_range_tiles and vision.visibility.is_point_visible(at)


## Plays a chest's scene the first time the cone finds it closed, unless an
## enemy is near. True when a scene started.
func _notice_chest() -> bool:
	for chest in get_tree().get_nodes_in_group(Chest.GROUP):
		if not chest is Chest or chest.opened:
			continue
		var scene: String = companion.chest_at(Vector2i(chest.ground_position().floor())).get("seen_scene", "")
		if scene == "" or story.seen(scene) or not _is_noticed(chest.ground_position()) or not _no_enemy_near():
			continue
		if runner.play(scene):
			ulun.look_toward(chest.global_position)
			return true
	return false


## The same for a sun carving: its scene plays the first time the cone finds it.
func _notice_carving() -> bool:
	for carving in get_tree().get_nodes_in_group("carvings"):
		if not level_root.is_ancestor_of(carving):
			continue
		var entry: Dictionary = carving.get_meta("entry", {})
		var scene: String = entry.get("seen_scene", "")
		if scene == "" or story.seen(scene) or not story.passes([], entry["seen_unless"]) or not _is_noticed(carving.sight_point()):
			continue
		if runner.play(scene):
			ulun.look_toward(carving.global_position)
			return true
	return false


## Ulun sits down and closes his eyes. The first time he does it with the sword
## in his hand, its voice asks why, and he only opens them after that.
func _rest_at(place: RestingPlace) -> void:
	_hold("rest", true)
	var rest := Rest.new()
	_using = rest
	rest.setup(place, ulun, vision, ConfigStore.rest)
	music.cue("cue_rest")
	rest.sound.connect(play_sound)
	rest.eyes_closed.connect(func() -> void:
		if can_attack() and not story.seen(FIRST_REST_SCENE) and runner.play(FIRST_REST_SCENE):
			rest.waiting = true)
	rest.finished.connect(func() -> void:
		_spot = Vector2i(ulun.ground_position().floor())
		_save_due = true
		_hold("rest", false))
	add_child(rest)


## True when no enemy that could hear Ulun is near him.
func _no_enemy_near() -> bool:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.is_awake() and enemy.ground_position().distance_to(ulun.ground_position()) <= ConfigStore.rest.enemy_distance_tiles:
			return false
	return true


## Drops a chest opening or rest that the map change cut short.
func _stop_using() -> void:
	if is_instance_valid(_using):
		_using.free()
	_using = null
	ulun.stop_looking()
	for reason in ["chest", "rest", "healed", "hall", "guardian", "scale", "night"]:
		world.set_held(reason, false)
	_refresh_controls()


func _hold(reason: String, on: bool) -> void:
	world.set_held(reason, on)
	_clear_talk_target()
	_refresh_controls()


# --- maps ---

## F6: opens the next map in `dev_maps` at its first arrival spot.
func open_next_dev_map() -> void:
	var maps: PackedStringArray = ConfigStore.debug.dev_maps
	if maps.is_empty():
		return
	var at := maps.find(level_name)
	var next := maps[(at + 1) % maps.size()]
	var spec := MapLoader.split_spec(next)
	_stop_saving()
	load_map(spec[0], spec[1])
	_play_pending_start_scene()


## F8: opens the next part of the chapter with exactly the story it needs,
## whatever was played before. After the last one comes the first.
func open_next_part() -> void:
	_open_part(func(parts: Array) -> int: return (_part + 1) % parts.size())


## F9: opens the part of the chapter that starts inside the shrine. F8 goes on from there.
func open_shrine() -> void:
	_open_part(func(parts: Array) -> int: return parts.find_custom(func(part: Dictionary) -> bool: return part["name"] == ConfigStore.debug.shrine_part))


## Opens the part whose number `choose` gives for the list of parts (-1: none).
func _open_part(choose: Callable) -> void:
	if _changing_map or _restarting or _cue_active or menu.is_open():
		return
	var chapter := ChapterParts.load_file()
	for line in chapter.errors:
		MessageOverlay.add_persistent(line)
	if chapter.parts.is_empty():
		return
	var number: int = choose.call(chapter.parts)
	if number < 0:
		MessageOverlay.add_transient("No part of the chapter is called \"%s\" (config/debug.tres)" % ConfigStore.debug.shrine_part)
		return
	_stop_saving()
	_part = number
	var part: Dictionary = chapter.parts[_part]
	runner.stop()
	ulun.aim_enabled = false
	story.start_from(part["flags"])
	load_map(part["map"], part["arrive"])
	_apply_hearts()
	ulun.health.reset()
	_play_pending_start_scene()
	_refresh_controls()
	MessageOverlay.add_transient("Part %d of %d: %s" % [_part + 1, chapter.parts.size(), part["name"]])


## Builds the named map and puts Ulun on the named arrival spot (or the map's
## start). The old map's nodes are freed.
func load_map(map_name: String, arrival: String = "") -> void:
	var loaded := MapLoader.load_map(map_name, levels_dir if levels_dir != "" else Store.exported_app_levels_dir())
	var messages: Array[String] = []
	messages.assign(loaded["messages"])
	grid = loaded["grid"]
	companion = loaded["companion"]
	level_name = map_name
	_companions.clear()
	_stop_using()
	music.stop_cue()
	home_night.reset()
	spirit.vanish()
	if map_root:
		remove_child(map_root)
		map_root.queue_free()
	map_root = Node3D.new()
	map_root.name = "Map"
	add_child(map_root)
	_return_cell = grid.start_cell()
	_story_tiles.clear()
	for cell in companion.green_row_cells(grid, story):
		_story_tiles[cell] = Grid.CROP
	_water_grey = companion.grey_water_for(story)
	_morning = false
	_ambience.play(companion.ambience)
	_ambience.set_water(grid.cells_with(Water.WET))
	_exit_overrides = MapLoader.exit_overrides(companion, story)
	var patches := Ground.worn_patches(grid, _story_tiles, companion, ConfigStore.ground)
	var here := [grid, _story_tiles, companion]
	ulun.floor_under = func(point: Vector2) -> String: return FloorKind.at(point, here[0], here[1], here[2], patches)
	_drop_prepared_levels()
	_build_level()
	_prepare_coming_levels()
	deer_terrain = DeerTerrain.new(grid, ConfigStore.deer.body_radius, ConfigStore.level.solid_layer)
	npc_root = Node3D.new()
	npc_root.name = "Villagers"
	map_root.add_child(npc_root)
	_spawn_villagers()
	_spawn_crowd()
	camera.closer = companion.closer
	_spawn_drinking_deer()
	deer_root = Node3D.new()
	deer_root.name = "Deer"
	map_root.add_child(deer_root)
	_spawn_deer()
	_walking_in = false
	_under_trigger = {}
	name_labels.clear()
	_end_icon_pop()
	_end_opening()
	ulun.cancel_walk()
	var first_visit: bool = not story.has("visited:" + map_name)
	_intro_walk.clear()
	var arrival_at: Vector2i = MapLoader.arrival_cell(grid, companion, arrival, map_name, messages)
	if first_visit and companion.start_scene != "" and companion.intro_from != "":
		var route := GridPath.find(grid, companion.arrivals[companion.intro_from], grid.start_cell())
		if route.size() > 1:
			arrival_at = route[0]
			for cell in route.slice(1):
				_intro_walk.append(Grid.world_position(cell))
	ulun.teleport(Grid.world_position(arrival_at))
	camera.snap()
	# A walk-in ends on the start, which is where he would come back to.
	_spot = arrival_at if _intro_walk.is_empty() else grid.start_cell()
	_restore_rubble()
	for line in messages:
		MessageOverlay.add_persistent(line)
	_broken_exit = {}
	talk_target = null
	_talking = null
	_apply_time_of_day()
	_apply_sword_state()
	vision.settle_width()
	$Hud/Label.text = _label_text()
	if not story.has("visited:" + map_name):
		story.set_flag("visited:" + map_name)
		_pending_start_scene = companion.start_scene
	map_loaded.emit(map_name)


func _play_pending_start_scene() -> void:
	var scene := _pending_start_scene
	_pending_start_scene = ""
	if scene == "":
		return
	if _intro_walk.is_empty():
		_play_start_scene(scene)
		return
	_walking_in = true
	_walk_scene = scene
	_refresh_controls()
	var wait := 0.0
	if companion.start_look != null:
		ulun.look.snap(_toward(companion.start_look))
		# Held, so a resting mouse pointer can't turn him during the wait.
		ulun.look_toward(Grid.world_position(companion.start_look))
		_opening = Opening.new()
		_opening.name = "Opening"
		_opening.vision = vision
		_opening.fade = _fade
		add_child(_opening)
		wait = Opening.seconds(ConfigStore.level)
	ulun.walk_along(_intro_walk.duplicate(), wait)
	_intro_walk.clear()


func _on_walk_finished() -> void:
	if not _walking_in:
		return
	_walking_in = false
	_end_opening()
	ulun.stop_looking()
	_play_start_scene(_walk_scene)


## The ground direction from Ulun to a cell.
func _toward(cell: Vector2i) -> Vector2:
	var offset := Grid.world_position(cell) - ulun.global_position
	return Vector2(offset.x, offset.z).normalized()


func _end_opening() -> void:
	if is_instance_valid(_opening):
		_opening.finish()
	_opening = null


## Plays the map's opening scene. With a "start_look" Ulun looks that way and
## the first hints follow; otherwise he and the nearest villager turn toward
## each other.
func _play_start_scene(scene: String) -> void:
	if companion.start_look != null:
		if runner.play(scene):
			ulun.look_toward(Grid.world_position(companion.start_look))
		hints.active = true
		_refresh_controls()
		return
	var nearest: Node = null
	var best := INF
	for villager in get_tree().get_nodes_in_group("npcs"):
		var distance: float = villager.global_position.distance_to(ulun.global_position)
		if distance < best:
			best = distance
			nearest = villager
	if runner.play(scene):
		if nearest != null:
			_talking = nearest
			nearest.face(ulun.global_position)
			ulun.look_toward(nearest.global_position)
	_refresh_controls()


func _use_exit(entry: Dictionary) -> void:
	if _changing_map or entry == _broken_exit:
		return
	var levels: String = levels_dir if levels_dir != "" else Store.exported_app_levels_dir()
	if not MapLoader.exists(entry["to"], levels):
		MessageOverlay.add_persistent("%s: the exit at %s leads to \"%s\", which is not in the levels folder" % [companion.source, companion.describe(entry["cells"][0]), entry["to"]])
		_broken_exit = entry
		return
	travel(entry["to"], entry["arrive"])


## Fades out, opens the map with Ulun on that arrival spot, and fades back in.
func travel(map_name: String, arrival: String) -> void:
	_changing_map = true
	_refresh_controls()
	var seconds: float = ConfigStore.level.map_fade_seconds
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, seconds)
	tween.tween_callback(load_map.bind(map_name, arrival))
	tween.tween_property(_fade, "color:a", 0.0, seconds)
	tween.tween_callback(_map_change_done)


func _map_change_done() -> void:
	_changing_map = false
	_refresh_controls()
	_play_pending_start_scene()


## Draws exits again when a story flag may have hidden, shown or closed one.
func _refresh_exits() -> void:
	if companion == null or level_root == null:
		return
	var overrides := MapLoader.exit_overrides(companion, story)
	if overrides == _exit_overrides:
		return
	_exit_overrides = overrides
	map_root.remove_child(level_root)
	level_root.queue_free()
	var key := str(overrides)
	if _prepared.has(key):
		level_root = _prepared[key]
		_prepared.erase(key)
		map_root.add_child(level_root)
		_dress_level()
	else:
		_build_level()
	map_root.move_child(level_root, 0)


# --- villagers and talking ---

func _spawn_villagers() -> void:
	for entry in companion.npcs:
		if not story.passes(entry["when"], entry["unless"]):
			continue
		var villager: Villager = VILLAGER_SCENE.instantiate()
		villager.id = entry["id"]
		villager.scenes.assign(entry["scenes"])
		villager.position = Grid.world_position(entry["cell"])
		npc_root.add_child(villager)
		if not entry["sits_when"].is_empty() and story.passes(entry["sits_when"], []):
			_sit_by_the_water(villager, entry["cell"])
		elif entry["walk_in"] != null and not story.seen(villager.current_scene(story)):
			villager.position = Grid.world_position(entry["walk_in"])
			villager.walk_to(GridPath.find(grid, entry["walk_in"], entry["cell"]), ulun)


## He sits on the bank with his legs over the edge and his bucket beside him.
## Until that picture is drawn he stands on the bank.
func _sit_by_the_water(villager: Node3D, cell: Vector2i) -> void:
	var toward := Vector3.ZERO
	for step: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		if toward == Vector3.ZERO and grid.tile_at(cell.x + step.x, cell.y + step.y) in Water.WET:
			toward = Vector3(step.x, 0, step.y)
	var picture: Texture2D = villager.sit_picture()
	if picture != null:
		var home: Resource = ConfigStore.home
		villager.sit(picture, home.sit_height_tiles, home.sit_legs_tiles, home.sit_lift_tiles)
		villager.position += toward * home.sit_forward_tiles
	_bucket = Bucket.new()
	_bucket.setup(Grid.world_position(cell) + toward * 0.25 + toward.cross(Vector3.UP).abs() * 0.55, toward, ConfigStore.home)
	_bucket.skipped = func() -> bool: return runner.skipping
	npc_root.add_child(_bucket)


func _spawn_drinking_deer() -> void:
	for entry in companion.drinking_deer:
		if story.passes(entry["when"], entry["unless"]):
			var deer := DrinkingDeer.new()
			deer.setup(entry, 1 << (ConfigStore.level.solid_layer - 1))
			map_root.add_child(deer)


## A villager whose errand starts after `scene` walks off and is gone.
func _send_villagers_off(scene: String) -> void:
	for entry in companion.npcs:
		var off: Dictionary = entry["walk_off"]
		if off.is_empty() or off["after"] != scene:
			continue
		for villager in npc_root.get_children():
			if villager.id != entry["id"] or villager.is_queued_for_deletion():
				continue
			var at: Vector2 = villager.ground_position()
			villager.walk_to(GridPath.find(grid, Vector2i(at.floor()), off["to"]), ulun)
			if not villager.arrived.is_connected(_on_villager_gone):
				villager.arrived.connect(_on_villager_gone.bind(villager), CONNECT_ONE_SHOT)


func _on_villager_gone(villager: Node) -> void:
	if talk_target == villager:
		_clear_talk_target()
	villager.queue_free()


## The unnamed crowd: each villager gets the one-line scene "villager_<design>_<n>",
## a palette, and (when walking) a route. They start apart from each other.
func _spawn_crowd() -> void:
	var entries: Array = []
	for member in companion.crowd:
		entries.append({"design": member["design"], "route": member["route"]})
	var starts: Array[int] = CrowdPlacement.choose_starts(entries, hash(level_name))
	for i in companion.crowd.size():
		var member: Dictionary = companion.crowd[i]
		var villager: Villager = VILLAGER_SCENE.instantiate()
		villager.picture_slug = "villager_" + member["design"]
		villager.palette = member["palette"]
		villager.height_scale = member["scale"] * (0.8 if member["design"] == "child" else 1.0)
		villager.scenes.assign([{"scene": member["scene"], "when": [] as Array[String], "unless": [] as Array[String]}])
		var start: Vector2i = member["route"][starts[i]]
		villager.position = Grid.world_position(start)
		if member["mode"] == "walk":
			villager.walker = CrowdWalker.new(grid, member["route"], starts[i], hash([level_name, i]))
			villager.keep_away_from = ulun
		npc_root.add_child(villager)


func _update_talk_target() -> void:
	var near := get_tree().get_nodes_in_group("npcs").filter(func(villager: Node) -> bool: return villager.current_scene(story) != "")
	var places: Array[Node] = []
	for thing in get_tree().get_nodes_in_group(Chest.GROUP):
		if thing.can_use():
			(places if thing is RestingPlace else near).append(thing)
	talk_target = Villager.pick(near, ulun.ground_position(), ulun.look.direction, ConfigStore.npc)
	# A resting place needs no facing: standing beside it is enough, unless
	# someone or something he faces is in reach.
	if talk_target == null:
		talk_target = _resting_place_beside(places)


func _resting_place_beside(places: Array[Node]) -> Node:
	var best: Node = null
	var closest: float = ConfigStore.rest.reach_tiles
	for place in places:
		var away: float = place.edge_distance(ulun.ground_position())
		if away <= closest:
			best = place
			closest = away
	return best


func _clear_talk_target() -> void:
	talk_target = null


func _use(target: Node) -> void:
	if target is Chest:
		_open_chest(target)
	elif target is RestingPlace:
		_rest_at(target)
	elif target is ExamineSpot or target is ReadSpot:
		if runner.play(target.scene):
			ulun.look_toward(target.global_position)
			if target is ReadSpot:
				target.used.emit()
	else:
		_talk_to(target)


func _talk_to(villager: Node) -> void:
	var scene: String = villager.current_scene(story)
	if scene == "":
		return
	villager.face(ulun.global_position)
	if runner.play(scene):
		_talking = villager
		ulun.look_toward(villager.global_position)
	else:
		villager.stop_facing()


func _on_scene_finished(scene_id: String) -> void:
	_wake_deer_after(scene_id)
	if is_instance_valid(_using) and _using is Rest:
		_using.waiting = false
	ulun.stop_looking()
	if _talking != null and is_instance_valid(_talking):
		_talking.stop_facing()
	_talking = null
	_send_villagers_off(scene_id)
	_refresh_controls()


## The game's event table (the runner does `set` and `goto` itself). Returns
## false for an event it doesn't know; otherwise calls `done` when the event is
## over, so a shake or the sword waking finishes before the next line.
func _on_event(event_name: String, _args: Array, done: Callable) -> bool:
	match event_name:
		"shake":
			_shake_then(done)
		"open_stairs":
			_open_stairs(done)
		"rubble":
			_drop_rubble()
			get_tree().create_timer(ConfigStore.level.ceiling_crack_seconds + ConfigStore.level.rubble_settle_seconds).timeout.connect(done)
		"look_for":
			_look_for(_args, done)
		"picture":
			return first_scale.show_picture(_args[0] if not _args.is_empty() else "", done)
		"guardian":
			guardian_fight.act(_args[0] if not _args.is_empty() else "", done)
		"night":
			return home_night.act(_args[0] if not _args.is_empty() else "", done)
		"bucket":
			if runner.skipping or not is_instance_valid(_bucket):
				done.call()
			else:
				play_sound("bucket")
				_bucket.fill(done)
		"fill_line":
			shrine_rooms.fill_line(int(_args[0]) if not _args.is_empty() else 0, done)
		"draw_sword":
			_scene_cue("cue_sword_wakes")
			story.set_flag("has_sword")
			get_tree().create_timer(maxf(ConfigStore.vision.color_transition_seconds, 0.05)).timeout.connect(done)
		"collapse":
			story.set_flag("ruins_collapsed")
			_shake_then(done)
		_:
			return false
	return true


## The field gives way: it shakes and throws up dust, then the flag is set (the
## hole is built), lumps of soil tumble in and the steps rise.
func _open_stairs(done: Callable) -> void:
	var hole: Dictionary = companion.stairs_hole
	if hole.is_empty():
		story.set_flag("stairs_open")
		done.call()
		return
	var level := ConfigStore.level
	play_sound("rumble")
	camera.shake()
	var rng := RandomNumberGenerator.new()
	rng.seed = hole["min"].x * 31 + hole["min"].y
	for i in level.stairs_burst_count:
		var at := Vector3(rng.randf_range(hole["min"].x, hole["max"].x + 1.0), 0.1, rng.randf_range(hole["min"].y, hole["max"].y + 1.0))
		var wait: float = rng.randf() * level.stairs_break_seconds
		Effects.dust(map_root, at, wait, level)
		Effects.chips(map_root, at, wait, level, level.soil_edge_color)
	get_tree().create_timer(level.stairs_break_seconds).timeout.connect(func() -> void:
		story.set_flag("stairs_open")
		for built in get_tree().get_nodes_in_group("stairs_hole"):
			built.drop_soil(level.slab_fall_seconds, level.soil_edge_color, level.stairs_clod_count)
			built.rise(level.steps_rise_seconds, level.slab_fall_seconds)
		get_tree().create_timer(level.slab_fall_seconds + level.steps_rise_seconds).timeout.connect(done))


## Rumbles and shakes the picture; calls `done` when the shake ends.
func _shake_then(done: Callable) -> void:
	play_sound("rumble")
	camera.shake_finished.connect(done, CONNECT_ONE_SHOT)
	camera.shake()


## The ceiling cracks and trickles dust, then slabs of different sizes fall one
## after another onto the companion's `rubble` cells and stay there, blocking
## walking and sight.
func _drop_rubble() -> void:
	var height := _slab_height()
	var crack: float = ConfigStore.level.ceiling_crack_seconds
	play_sound("rumble")
	var index := 0
	for cell in companion.rubble:
		var body := _add_slab(cell)
		body.position.y += ConfigStore.level.rubble_drop_tiles
		var wait: float = crack + ConfigStore.level.rubble_stagger_seconds * index
		var tween := create_tween()
		tween.tween_interval(wait)
		tween.tween_property(body, "position:y", height / 2.0, ConfigStore.level.rubble_fall_seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		# A trickle of dust from the cracking ceiling, then the burst on landing.
		Effects.dust(map_root, Vector3(cell.x + 0.5, height, cell.y + 0.5), 0.0, ConfigStore.level)
		_add_rubble_puff(Vector3(cell.x + 0.5, 0.1, cell.y + 0.5), wait + ConfigStore.level.rubble_fall_seconds)
		index += 1


## The slabs that fell before this map was opened lie where they landed.
func _restore_rubble() -> void:
	if story.has("ruins_collapsed"):
		for cell in companion.rubble:
			_add_slab(cell)


func _slab_height() -> float:
	return maxf(ConfigStore.level.rock_height, ConfigStore.vision.sight_height + 0.1)


## One fallen slab standing on `cell`, blocking walking and sight.
func _add_slab(cell: Vector2i) -> StaticBody3D:
	var height := _slab_height()
	var body := StaticBody3D.new()
	body.name = "Rubble"
	body.add_to_group("rubble")
	body.collision_layer = 1 << (ConfigStore.level.solid_layer - 1) | 1 << (ConfigStore.level.blocks_sight_layer - 1)
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(ConfigStore.level.rock_size, height, ConfigStore.level.rock_size)
	shape.shape = box
	body.add_child(shape)
	var look := StairsBlockage.make_visual(cell, height, ConfigStore.level)
	look.position.y = -height / 2.0
	body.add_child(look)
	body.position = Vector3(cell.x + 0.5, height / 2.0, cell.y + 0.5)
	map_root.add_child(body)
	return body


## Dust and a few chips of stone, where something heavy moves or lands.
func _add_rubble_puff(at: Vector3, delay: float) -> void:
	Effects.dust(map_root, at, delay, ConfigStore.level)
	Effects.chips(map_root, at, delay, ConfigStore.level, ConfigStore.level.rock_color)


## Crops and small ground plants lean away from Ulun, and a grey crop plant he
## walks into breaks up into ash.
func _update_plants(delta: float) -> void:
	for details in get_tree().get_nodes_in_group(GroundDetails.GROUP):
		details.update(ulun.global_position)
	for crops in get_tree().get_nodes_in_group("crops"):
		crops.update(ulun.global_position, delta)


## Holds the world while a scene plays, the map changes or the camera shows
## something. Ulun's controls are off then, and also while he is being sent back
## or walks in by himself.
func _refresh_controls() -> void:
	world.set_held("scene", runner.is_playing())
	world.set_held("map", _changing_map)
	world.set_held("cue", _cue_active)
	world.set_held("comic", _comic_covers())
	ulun.controls_enabled = not (world.is_held() or _restarting or _walking_in)


# --- dying ---

## Fades to black, waits, sets the room back to its start and fades back in.
func _on_ulun_died() -> void:
	if _restarting:
		return
	_restarting = true
	var combat: Resource = ConfigStore.combat
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, combat.fade_seconds)
	tween.tween_interval(combat.respawn_delay_seconds)
	tween.tween_callback(restart_room)
	tween.tween_property(_fade, "color:a", 0.0, combat.fade_seconds)
	tween.tween_callback(func() -> void:
		_restarting = false
		_refresh_controls())


## Ulun back on the last checkpoint (or the start) with full hearts, and every
## deer back on its spot, poisoned, except the ones whose fight was won. The
## map itself stays as it is.
func restart_room() -> void:
	for deer in deer_root.get_children():
		deer_root.remove_child(deer)
		deer.queue_free()
	for herd in companion.herds:
		_forget_unfinished(herd)
	_spawn_deer()
	ulun.restart_at(Grid.world_position(_return_cell))
	camera.snap()
	# His hearts are full again, which nothing else in the save would show.
	_save_due = true
	room_restarted.emit()


## A herd's fight starts again from the beginning unless all of it was healed.
func _forget_unfinished(herd: Dictionary) -> void:
	_unfinished_flags(herd).map(story.clear_flag)


## The healed flags of a herd that isn't all healed yet, else none.
func _unfinished_flags(herd: Dictionary) -> Array:
	var flags: Array = _herd_deer(herd).map(func(entry: Dictionary) -> String: return healed_flag(entry["id"]))
	return [] if flags.all(story.has) else flags


## The entries of a herd's deer, in the order of the companion file.
func _herd_deer(herd: Dictionary) -> Array:
	return companion.enemies.filter(func(entry: Dictionary) -> bool: return entry["herd"] == herd["id"])


## The flag that remembers a named deer was healed.
func healed_flag(id: String) -> String:
	return "healed:%s:%s" % [level_name, id]


## One poisoned deer on each E of the level. A named deer that was healed
## doesn't come back.
func _spawn_deer() -> void:
	herds.clear()
	for cell in grid.enemies:
		var entry: Dictionary = companion.enemy_at(cell)
		if entry.get("herd", "") == "" and not (entry.has("id") and story.has(healed_flag(entry["id"]))):
			_add_deer(cell, entry)
	for herd in companion.herds:
		_spawn_herd(herd)


## The deer of one herd, in the order of the companion file. The healed ones
## wait at the edge until the rest are healed too; a herd that is all healed
## has left.
func _spawn_herd(herd: Dictionary) -> void:
	var entries := _herd_deer(herd)
	var healed: Array = entries.map(func(entry: Dictionary) -> bool: return story.has(healed_flag(entry["id"])))
	if not false in healed:
		return
	var deer := []
	for i in entries.size():
		deer.append(_add_deer(herd["wait"][i % herd["wait"].size()] if healed[i] else entries[i]["cell"], entries[i]))
	herds.start(herd, deer, healed)


func _add_deer(cell: Vector2i, entry: Dictionary) -> Node3D:
	var id: String = entry.get("id", "")
	var deer: CharacterBody3D = DEER_SCENE.instantiate()
	deer.noise_bus = noise_bus
	deer.ulun = ulun
	deer.terrain = deer_terrain
	deer.world = world
	deer.id = id
	deer.look = entry.get("look", "")
	var light: Resource = ConfigStore.time_of_day.get(companion.preset_for(story))
	deer.fog_opacity = light.fog_shape_opacity if light != null else 0.0
	deer.healed.connect(music.cue.bind("cue_healed"))
	if id != "":
		deer.healed.connect(func() -> void: story.set_flag(healed_flag(id)))
	deer.position = Grid.world_position(cell)
	deer_root.add_child(deer)
	var wakes_after: String = entry.get("wakes_after", "")
	if wakes_after != "" and not story.seen(wakes_after):
		deer.brain.sleep()
	var scene: String = entry.get("healed_scene", "")
	if scene != "":
		deer.brain.look_first = ConfigStore.herd.heal_look_seconds
		deer.healed.connect(_play_healed_scene.bind(scene))
	return deer


## A deer that stood still for a scene goes for Ulun when the scene is over.
func _wake_deer_after(scene: String) -> void:
	for deer in deer_root.get_children():
		if companion.enemies.any(func(entry: Dictionary) -> bool: return entry["id"] == deer.id and entry["wakes_after"] == scene):
			deer.brain.join_hunt(ulun.ground_position())


## Ulun stands and watches a healed deer look at him and bolt, and then its
## scene plays.
func _play_healed_scene(scene: String) -> void:
	if story.seen(scene):
		return
	_hold("healed", true)
	var here := map_root
	get_tree().create_timer(ConfigStore.herd.heal_scene_seconds, false).timeout.connect(func() -> void:
		if map_root == here:
			_hold("healed", false)
			runner.play(scene))


## `[look_for <deer>]`: the scene waits until the player finds it.
func _look_for(args: Array, done: Callable) -> void:
	if first_scale.basin != null and args == ["scale"]:
		_look_at_it(first_scale.basin, ConfigStore.pictures, first_scale.clear.bind(done))
		return
	var found := deer_root.get_children().filter(func(deer: Node) -> bool: return not args.is_empty() and deer.id == args[0])
	if found.is_empty():
		done.call()
		return
	_look_at_it(found[0], ConfigStore.herd, done)


func _look_at_it(target: Node3D, config: Resource, done: Callable) -> void:
	var event := LookForEvent.new()
	event.target = target
	event.config = config
	event.ulun = ulun
	event.vision = vision
	event.runner = runner
	event.finished.connect(done)
	map_root.add_child(event)


## The herd is gone, and the camera shows what it leaves behind.
func _on_herd_left(entry: Dictionary) -> void:
	if _changing_map:
		return # He is already walking out; the camera would look at the next map.
	show_cue(Grid.world_position(entry["show"]), ConfigStore.herd.door_look_seconds)


## The camera looks at a spot for a while and comes back, then `done` runs. The
## world waits meanwhile.
func show_cue(at: Vector3, seconds: float, done := Callable()) -> void:
	_cue_active = true
	_refresh_controls()
	camera.look_finished.connect(func() -> void:
		_cue_active = false
		_refresh_controls()
		if done.is_valid():
			done.call(), CONNECT_ONE_SHOT)
	camera.look_at_point(at, seconds)


func _toggle_far_sight() -> void:
	MessageOverlay.add_transient("Daylight sight to the horizon: %s" % ("on" if vision.toggle_far_sight() else "off"))


func _try_next_blur() -> void:
	MessageOverlay.add_transient("Blur outside the cone: %s" % vision.cycle_blur())


func _label_text() -> String:
	var title: String = companion.title if companion.title != "" else level_name.replace("_", " ")
	var text := title
	if ConfigStore.debug.dev_tools_enabled:
		text += "   [F3 far, F4 blur, F5 reload, F6 map, F7 sword, F8 part, F9 shrine, G gold]"
	return text
