extends SceneTree
const P=preload("res://GameProgress.gd")
const R=preload("res://StageRating.gd")
const Parts=preload("res://Stage3Assets/Model/JapaneseParts.gd")
func _initialize() -> void:call_deferred("run")
func wait_for_stage(stage: int) -> void:
 var target: String="res://Levels/Level4/Level4.gd" if stage==4 else "res://Stage3.gd"
 for frame in range(600):
  if is_instance_valid(current_scene) and current_scene.get_script()!=null and current_scene.get_script().resource_path==target:return
  await process_frame
 assert(false,"Stage did not load")
func run() -> void:
 root.size=Vector2i(1440,810)
 P.reset_progress();P.complete(3)
 assert(not P.is_completed(3) and P.is_level_unlocked(4))
 P.open_stage(4);assert(P.resume_stage()==4)
 assert(P.get_highest_unlocked()==7 and P.is_level_unlocked(7) and not P.is_level_unlocked(5))
 var equipment=preload("res://Levels/Level4/EquipmentRequest.gd")
 P.save_equipment_choices(equipment.CHOICES,8);P.complete(4)
 assert(P.is_completed(4) and not P.is_completed(3) and P.completed_count()==1)
 P.reset_progress()
 # A previously misgraded completion with two wrong choices does not become a Stage 3 pass; Stage 4 remains freely available.
 var config:=ConfigFile.new()
 config.set_value("settings","language","en")
 config.set_value("progress","stage3_cleared",true)
 config.set_value("session","stage",4);config.set_value("session","step",10)
 config.set_value("session","parts_version",4)
 config.set_value("session","parts_answers",Parts.NAMES)
 config.set_value("session","parts_solved",[true,true,true,true,true,true,true,true])
 config.set_value("session","kitchen_choices",[0,0])
 config.save(P.SAVE_PATH);P._loaded=false
 assert(not P.is_completed(3) and P.is_level_unlocked(4) and P.resume_stage()==4)
 P.open_stage(3,true)
 R.begin(3,true)
 change_scene_to_file("res://stage_3.tscn");await create_timer(.4).timeout
 var game=current_scene
 var review=game.find_child("Stage3AttemptReview",true,false)
 assert(review!=null and game.find_child("Stage3CompleteOverlay",true,false)==null)
 assert(P.kitchen_section_status()==[false,false,true])
 assert(review.find_child("Stage3BlockedContinue",true,false)==null)
 game._go_stage_four();await process_frame;assert(current_scene==game)
 var written=P.kitchen_parts().answers.duplicate()
 review.find_child("RetryIncorrectSections",true,false).pressed.emit();await create_timer(.3).timeout
 assert(game.step==0 and P.kitchen_parts().solved.count(true)==0 and P.kitchen_answered_count()==0)
 assert(P.kitchen_parts().answers!=written)
 game._speech.player.stop();game._speech._finished();game._choose(2)
 await create_timer(1.1).timeout
 assert(game.step==1 and P.is_level_unlocked(4))
 # Persist the section retry without losing the passed component section.
 game._suspend_session_save();P._loaded=false
 assert(P.kitchen_choices()==[2,-1] and P.kitchen_parts().solved.count(true)==0)
 change_scene_to_file("res://stage_3.tscn");await create_timer(.4).timeout
 game=current_scene;game._speech.player.stop();game._speech._finished();game._choose(1)
 await create_timer(1.1).timeout
 game._speech.player.stop();game._speech._finished()
 for i in range(8):
  game._open_answer(i,true);game._submit_part_answer(Parts.NAMES[i])
 await create_timer(.3).timeout
 assert(P.kitchen_attempt_passed() and P.is_completed(3) and P.is_level_unlocked(4))
 assert(game.find_child("TrainingResults",true,false)==null)
 var success=game.find_child("Stage3CompleteOverlay",true,false);assert(success!=null)
 success.find_child("CompletionNext",true,false).pressed.emit()
 await wait_for_stage(4)
 assert(P.resume_stage()==4 and current_scene.find_child("TrainingResults",true,false)==null)
 # A verified pass remains earned across later replays; forged current completion is rejected.
 P.open_stage(3);P._loaded=false
 assert(P.is_completed(3) and P.is_level_unlocked(4))
 P.reset_progress();P.open_stage(3);P.record_kitchen_choice(0,2);P.record_kitchen_choice(1,1)
 P.save_kitchen_parts(["wrong","wrong","wrong","wrong","wrong","wrong","wrong","wrong"],[true,true,true,true,true,true,true,true])
 P.complete(3);assert(not P.is_completed(3) and P.is_level_unlocked(4))
 print("STAGE3_VALIDATION_OK: Stage 4 freely accessible and completable, all-three Stage 3 pass gate, legacy correction, clear failure review, full replay, saved retries and direct Stage 4 continuation")
 quit()
