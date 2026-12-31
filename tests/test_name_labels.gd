extends "res://tests/test_case.gd"
## Names over the people Ulun looks at, the joined prompt, the marker above
## them and each speaker's first-time icon.

const ObjectiveHud := preload("res://scripts/ui/objective_hud.gd")
const NameLabels := preload("res://scripts/ui/name_labels.gd")


func _game() -> Node:
	MessageOverlay.clear_all()
	var game: Node = load("res://scenes/game.tscn").instantiate()
	game.level_name = "village"
	tree.root.add_child(game)
	await tree.physics_frame
	await tree.physics_frame
	return game


func _stop(game: Node) -> void:
	game.queue_free()
	MessageOverlay.clear_all()
	await tree.process_frame


func _villager(id: String) -> Node:
	for villager in tree.get_nodes_in_group("npcs"):
		if villager.id == id:
			return villager
	return null


func _wait(seconds: float) -> void:
	for i in roundi(seconds * Engine.physics_ticks_per_second):
		await tree.physics_frame
	await tree.process_frame


## Puts Ulun `away` tiles west of Yalan, looking along `look`.
func _stand_by(game: Node, away: float, look: Vector2) -> Node:
	var yalan := _villager("Yalan")
	game.ulun.teleport(yalan.global_position + Vector3(-away, 0.0, 0.0))
	game.ulun.look.hold = look
	game.ulun.look.snap(look)
	await _wait(0.6)
	return yalan


func test_a_named_villager_seen_close_has_a_name_and_loses_it_when_he_looks_away() -> void:
	var game := await _game()
	await _stand_by(game, 3.0, Vector2.RIGHT)
	assert_true("Yalan" in game.name_labels.shown_names(), "named: %s" % [game.name_labels.shown_names()])
	await _stand_by(game, 3.0, Vector2.LEFT)
	assert_false("Yalan" in game.name_labels.shown_names(), "not while blurry")
	await _stand_by(game, 6.0, Vector2.RIGHT)
	assert_false("Yalan" in game.name_labels.shown_names(), "not from far")
	assert_false("" in game.name_labels.shown_names(), "the unnamed never")
	await _stop(game)


func test_in_talk_range_one_bubble_names_them_and_says_talk() -> void:
	var game := await _game()
	await _stand_by(game, 1.2, Vector2.RIGHT)
	assert_eq(game.talk_prompt.shown_name(), "Yalan", "the prompt names her")
	assert_eq(game.talk_prompt.shown_word(), "Talk", "and says Talk")
	assert_false("Yalan" in game.name_labels.shown_names(), "with no second label")
	await _stop(game)


func test_the_marker_sits_above_a_label() -> void:
	var hud: Control = ObjectiveHud.new()
	tree.root.add_child(hud)
	var area := Rect2(400, 300, 200, 60)
	hud.show_markers([Vector2(500, 340)] as Array[Vector2], Rect2(0, 0, 1600, 900), [area] as Array[Rect2])
	assert_true(hud._markers[0].position.y <= area.position.y, "above it: %s" % hud._markers[0].position)
	hud.free()


func test_each_speaker_pops_once_and_not_while_unseen() -> void:
	var game := await _game()
	await _stand_by(game, 1.2, Vector2.RIGHT)
	game.runner.play("village_yalan_legend")
	var first: String = game.runner.current_speaker
	assert_true(game.story.has("met:" + first), "%s met" % first)
	assert_true(game.get_node_or_null("Hud/IconPop") != null, "the icon is on its way")
	game.runner.skip()
	await tree.process_frame
	game.runner.play("village_yalan_legend")
	assert_true(game.get_node_or_null("Hud/IconPop") == null, "not again")
	game.runner.skip()
	game.runner.play("farm_nay_call")
	assert_false(game.story.has("met:Ñay"), "someone who isn't there does not pop")
	await _stop(game)


func test_kalunuykis_icon_starts_at_the_swords_eye() -> void:
	var game := await _game()
	game.story.set_flag("has_sword")
	game.runner.play("ruins_guide")
	for i in 20:
		if game.runner.current_speaker == "Kalunuyki":
			break
		game.runner.interact()
	assert_eq(game.runner.current_speaker, "Kalunuyki", "the guardian speaks")
	var pop: Node = game.get_node("Hud/IconPop")
	assert_almost(pop.from.call().distance_to(game.camera.unproject_position(game.ulun.eye_spot())), 0.0, 0.1, "from the eye")
	await _stop(game)


func test_the_game_keeps_the_one_he_follows_there() -> void:
	MessageOverlay.clear_all()
	var game: Node = load("res://scenes/game.tscn").instantiate()
	game.level_name = "river"
	tree.root.add_child(game)
	await tree.physics_frame
	# He is only placed at the river when it loads with the flag set.
	game.story.set_flag("seen:village_kalnal_after")
	game.load_map("river")
	await _wait(0.2)
	assert_eq(game.people.followed_id, "Kalnal", "the one the objective follows")
	var kalnal := _villager("Kalnal")
	game.runner.skip()
	game.ulun.teleport(kalnal.global_position + Vector3(-30.0, 0.0, 0.0))
	await _wait(0.5)
	assert_eq(game.people.presence_of(kalnal), 1.0, "never vanishes while followed")
	await _stop(game)


func test_the_speakers_icon_is_larger_than_the_icons_in_the_text() -> void:
	assert_true(ConfigStore.dialog.speaker_icon_size >= ConfigStore.dialog.icon_size * 1.4, "about one and a half times")
