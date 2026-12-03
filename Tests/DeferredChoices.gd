extends SceneTree
const P=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
const Parts=preload("res://Stage3Assets/Model/JapaneseParts.gd")
func _initialize() -> void:call_deferred("run")
func run() -> void:
	P.reset_progress();P.set_language("en");P.open_stage(3)
	change_scene_to_file("res://stage_3.tscn");await create_timer(.5).timeout
	var game=current_scene
	game._speech.player.stop();game._speech._finished()
	game._choose(0);game._choose(2)
	assert(P.kitchen_choices()==[0,-1] and game.step==1)
	assert(int(Rating.current(3).mistakes)==0 and not game._feedback_panel.visible)
	game._suspend_session_save()
	# Persist/reload a partial attempt; a recorded answer cannot be replaced.
	P._loaded=false
	assert(P.kitchen_choices()==[0,-1])
	assert(not P.record_kitchen_choice(0,2))
	assert(P.record_kitchen_choice(1,0))
	var answers: Array[String]=Parts.NAMES.duplicate()
	answers[7]=""
	var solved: Array[bool]=[true,true,true,true,true,true,true,false]
	P.save_kitchen_step(9);P.save_kitchen_parts(answers,solved)
	change_scene_to_file("res://stage_3.tscn");await create_timer(.5).timeout
	game=current_scene;game._speech.player.stop();game._speech._finished()
	game._open_answer(7,true);game._submit_part_answer(Parts.NAMES[7])
	assert(P.is_completed(3) and int(Rating.finish(3).mistakes)==2)
	P.score_kitchen_choices();assert(int(Rating.finish(3).mistakes)==2)
	P.open_stage(3);assert(P.kitchen_choices()==[-1,-1])
	print("DEFERRED_CHOICES_OK: single attempts, no early verdict, persisted choices, final scoring once, retry reset")
	quit()
