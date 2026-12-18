extends SceneTree
const P=preload("res://GameProgress.gd")
const D=preload("res://Levels/Level7/DoorData.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
 assert(P.display_number(8)==7 and P.display_number(7)==1)
 assert(P.is_level_unlocked(8))
 assert(P.scene_for_stage(8)=="res://Levels/Level7/Level7.tscn")
 assert(ResourceLoader.exists(P.scene_for_stage(8)))
 P.reset_progress();P.open_stage(8)
 assert(P.resume_stage()==8 and P.door_state().is_empty())
 var answers:Array=[];var numbers:Array=[]
 for q in D.QUESTIONS:
  answers.append(q.correct);numbers.append(str(q.expected) if q.input=="number" else "")
 var state:Dictionary={"step":2,"lesson":4,"question":0,"answers":answers,"number_answers":numbers,"question_order":[7,5,2,0,6,3,1,4],"question_revision":6,"mistakes":2,"elapsed":140.0}
 P.save_door_state(state);P.complete(8)
 assert(P.is_completed(8) and P.resume_stage()==9)
 P._loaded=false;P._ensure_loaded()
 assert(P.is_completed(8) and P.door_state().question_order==state.question_order)
 assert(P.door_state().elapsed==140.0 and P.door_state().mistakes==2)
 P.open_stage(8,true);assert(not P.door_state().is_empty())
 P.open_stage(8,false);assert(P.door_state().is_empty())
 # All 45 exact text/role/language clips are packaged and loadable.
 var manifest:Dictionary=preload("res://Levels/Level7/narration_manifest.json").data
 assert(manifest.size()==45)
 for key in manifest:
  var clip:AudioStream=load(manifest[key].path);assert(clip!=null and clip.get_length()>0.1)
 P.set_language("mm");root.size=Vector2i(1440,810)
 assert(change_scene_to_file(P.scene_for_stage(8))==OK)
 await create_timer(.3).timeout
 var game:=current_scene
 var header:=game.find_child("GameHeader",true,false)
 assert(header!=null and header.find_child("ReachNode08",true,false)!=null)
 header.find_child("Stage8Retry",true,false).pressed.emit()
 await process_frame
 var confirmation:=game.find_child("RestartConfirmation",true,false)
 assert(confirmation!=null and paused)
 assert("07" in confirmation.find_child("RestartStage",true,false).text)
 confirmation.find_child("CancelRestart",true,false).pressed.emit()
 await process_frame
 assert(not paused and game.find_child("RestartConfirmation",true,false)==null)
 game._voice.stop();game.queue_free()
 for tick in range(5):await process_frame
 print("LEVEL7_RELEASE_OK: player-facing number 7, save/resume, completion progression, fresh retry, 45 packaged narration clips")
 quit()
