extends SceneTree
const P=preload("res://GameProgress.gd")
const R=preload("res://StageRating.gd")
const Parts=preload("res://Stage3Assets/Model/JapaneseParts.gd")
func _initialize() -> void:call_deferred("run")
func settle() -> void:await create_timer(.25).timeout
func click_control(control: Control) -> void:
 var point: Vector2=control.get_global_rect().get_center()
 var move:=InputEventMouseMotion.new();move.position=point;move.global_position=point;root.push_input(move,true)
 await process_frame
 var press:=InputEventMouseButton.new();press.button_index=MOUSE_BUTTON_LEFT;press.position=point;press.global_position=point;press.pressed=true;root.push_input(press,true)
 await process_frame
 press.pressed=false;root.push_input(press,true)
 await settle()
func ready_parts() -> Node:
 change_scene_to_file("res://stage_3.tscn");await settle()
 var game=current_scene;game._speech.player.stop();game._speech._finished();return game
func run() -> void:
 root.size=Vector2i(1440,810)
 P.reset_progress();P.set_language("en");P.open_stage(3)
 P.record_kitchen_choice(0,0);P.record_kitchen_choice(1,1);P.save_kitchen_step(2)
 var game=await ready_parts();var model=game._parts_model
 assert(is_zero_approx(model.yaw) and is_equal_approx(model.pitch,.32))
 for lang in ["en","mm","jp"]:
  game._change_lang(lang);await settle();game._speech.player.stop();game._speech._finished();model=game._parts_model
  for i in range(Parts.COUNT):
   game._open_answer(i);await settle()
   assert(game._answer_popover.get_parent()==game and not model.is_ancestor_of(game._answer_popover))
   var box: Rect2=game._answer_popover.get_global_rect()
   assert(model.size.x>game._answer_area.size.x-2,"3D viewport reserves a separate answer column")
   for pointer in model._pointers:
    assert(not box.intersects(pointer.get_global_rect()),"Floating answer box covers a numbered pointer")
   assert(game.get_global_rect().encloses(box),"Answer dock outside game")
   var readings: Array[String]=["かうんたー","とって","ふーど","ゆか","しんく","すいせん","こんろ","ひきだし"]
   game._answer_popover.input.text=readings[i]
   game._answer_popover._text_changed(readings[i]);await click_control(game._answer_popover._convert)
   assert(game._answer_popover.visible and game._answer_popover._candidates.visible)
   var converted_box: Rect2=game._answer_popover.get_global_rect()
   for pointer in model._pointers:
    assert(not converted_box.intersects(pointer.get_global_rect()),"Conversion popup covers a numbered pointer")
   await click_control(game._answer_popover._candidates.get_child(0))
   assert(game._answer_popover.visible and not game._answer_popover._candidates.visible)
   var active: int=0
   for mesh in model._groups[i].find_children("*","MeshInstance3D",true,false):
    assert(mesh.material_overlay!=null and mesh.material_overlay.albedo_color.a>.5)
    active+=1
   assert(active>0,"Missing highlight for part %d"%i)
   game._close_answer()
 game._change_lang("en");await settle();game._speech.player.stop();game._speech._finished()
 game._open_answer(0)
 game._answer_popover.input.text="わからない";game._answer_popover.input.text_changed.emit("わからない")
 assert(not game._answer_popover._check.disabled)
 await click_control(game._answer_popover._convert)
 for pointer in game._parts_model._pointers:
  assert(not game._answer_popover.get_global_rect().intersects(pointer.get_global_rect()))
 game._answer_popover.input.grab_focus()
 game._answer_popover.input.text_submitted.emit("わからない");await settle()
 assert(game.step==3 and P.kitchen_parts().submitted[0] and not P.kitchen_parts().solved[0])
 assert(int(R.current(3).mistakes)==0 and game._answer_state=="neutral")
 assert(not game._answer_popover.visible and game.find_child("Stage3AttemptReview",true,false)==null)
 var saved_button=game.find_child("Stage3PartProgress1",true,false)
 assert(saved_button.text=="1 · わからない" and saved_button.get_theme_stylebox("normal").bg_color==Color("dff4e9"))
 saved_button.pressed.emit()
 assert(game._answer_popover.visible and game._answer_popover.input.editable and game._answer_popover.input.text=="わからない")
 game._answer_popover.input.text="cancelled"
 game._close_answer()
 assert(P.kitchen_parts().answers[0]=="わからない")
 game._suspend_session_save();P._loaded=false
 assert(P.kitchen_step()==3 and P.kitchen_parts().submitted[0] and not P.kitchen_parts().solved[0])
 game=await ready_parts()
 for i in range(1,Parts.COUNT):
  game._open_answer(i);game._submit_part_answer(Parts.NAMES[i])
 assert(P.kitchen_confirmation_pending() and not P.is_completed(3))
 await settle()
 var submit=game.find_child("Stage3SubmitParts",true,false)
 assert(submit.global_position.y>=game._parts_model.get_global_rect().end.y)
 assert(absf(submit.get_global_rect().end.x-game._answer_area.get_global_rect().end.x)<2)
 submit.pressed.emit()
 await settle()
 var review=game.find_child("Stage3AttemptReview",true,false)
 assert(review!=null and not P.is_completed(3) and int(R.current(3).mistakes)==2)
 assert(review.find_child("ComponentResult0",true,false).get_meta("passed")==false)
 for i in range(1,8):assert(review.find_child("ComponentResult%d"%i,true,false).get_meta("passed"))
 assert(review.find_child("SectionResult0",true,false).get_meta("passed")==false)
 assert(review.find_child("Stage3BlockedContinue",true,false)==null)
 assert(review.find_child("RetryIncorrectSections",true,false)==null)
 game._refresh();await settle();assert(int(R.current(3).mistakes)==2)
 game.find_child("Stage3Replay",true,false).pressed.emit();await settle()
 assert(game.step==0 and P.kitchen_parts().submitted.count(true)==7 and P.kitchen_choices()==[-1,1])
 assert(int(R.current(3).mistakes)==2 and game._speech_ready)
 game._retry_stage()
 game._suspend_session_save()
 P.record_kitchen_choice(0,2);P.record_kitchen_choice(1,1);P.save_kitchen_step(2)
 game=await ready_parts()
 for i in range(Parts.COUNT):game._open_answer(i);game._submit_part_answer(Parts.NAMES[i])
 assert(P.kitchen_confirmation_pending() and not P.is_completed(3))
 game.find_child("Stage3PartProgress8",true,false).pressed.emit()
 game._submit_part_answer("wrong")
 assert(P.kitchen_parts().submitted.count(true)==8 and not P.kitchen_parts().solved[7])
 game.find_child("Stage3PartProgress8",true,false).pressed.emit()
 game._submit_part_answer(Parts.NAMES[7])
 game._suspend_session_save();P._loaded=false
 assert(P.kitchen_confirmation_pending())
 game=await ready_parts()
 assert(game.find_child("Stage3CompleteOverlay",true,false)==null)
 game.find_child("Stage3SubmitParts",true,false).pressed.emit()
 await settle()
 assert(P.kitchen_attempt_passed() and P.is_completed(3))
 assert(game.find_child("Stage3CompleteOverlay",true,false)!=null and game.find_child("Stage3AttemptReview",true,false)==null)
 assert(game.find_child("CompletionNext",true,false)!=null)
 assert(game.find_child("Stage3ReferencePlan",true,false)!=null and game.find_child("KitchenPartsDiagram",true,false)!=null)
 assert(game.find_child("Stage3PartChecklist",true,false)!=null)
 print("DEFERRED_PART_RESULTS_OK: front start, floating editor, strong highlights on eight parts, no early grading, saved wrong answer, combined final review, replay and standard winning popup")
 quit()
