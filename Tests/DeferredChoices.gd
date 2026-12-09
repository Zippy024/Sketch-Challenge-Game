extends SceneTree
const P=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
const Parts=preload("res://Stage3Assets/Model/JapaneseParts.gd")
func _initialize() -> void:call_deferred("run")
func run() -> void:
 root.size=Vector2i(1440,810)
 P.reset_progress();P.set_language("en");P.open_stage(3)
 change_scene_to_file("res://stage_3.tscn");await create_timer(.5).timeout
 var game=current_scene
 game._speech.player.stop();game._speech._finished();game._choose(0);game._choose(2)
 assert(P.kitchen_choices()==[0,-1] and game.step==1 and int(Rating.current(3).mistakes)==0)
 game._suspend_session_save();P._loaded=false
 assert(P.kitchen_choices()==[0,-1] and not P.record_kitchen_choice(0,2))
 assert(P.record_kitchen_choice(1,0))
 var answers: Array[String]=Parts.NAMES.duplicate();answers[7]=""
 var solved: Array[bool]=[true,true,true,true,true,true,true,false]
 P.save_kitchen_step(9);P.save_kitchen_parts(answers,solved)
 change_scene_to_file("res://stage_3.tscn");await create_timer(.5).timeout
 game=current_scene;game._speech.player.stop();game._speech._finished()
 game._open_answer(7,true);game._submit_part_answer(Parts.NAMES[7])
 assert(P.kitchen_confirmation_pending())
 game.find_child("Stage3SubmitParts",true,false).pressed.emit()
 assert(not P.is_completed(3) and P.is_level_unlocked(4) and int(Rating.current(3).mistakes)==2)
 P.score_kitchen_choices();assert(int(Rating.current(3).mistakes)==2)
 assert(Rating.best(3).is_empty())
 for lang in ["en","jp","mm"]:
  P.set_language(lang)
  var review=load("res://Stage3AttemptReview.gd").new();root.add_child(review);await create_timer(.2).timeout
  assert(not review.find_child("SectionResult0",true,false).get_meta("passed"))
  assert(review.find_child("Stage3BlockedContinue",true,false)==null)
  assert(review.find_child("Stage3Replay",true,false)!=null and review.find_child("Stage3MainMenu",true,false)!=null)
  assert(root.get_visible_rect().encloses(review.find_child("Stage3ReviewCard",true,false).get_global_rect()))
  review.queue_free();await process_frame
 P.open_stage(3);assert(P.kitchen_choices()==[-1,-1])
 print("DEFERRED_CHOICES_OK: one selection each, no early verdict, failures do not clear Stage 3; Stage 4 remains accessible, scoring once and retry reset")
 quit()
