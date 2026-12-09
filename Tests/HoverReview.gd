extends SceneTree
const P=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
const Parts=preload("res://Stage3Assets/Model/JapaneseParts.gd")
func _initialize() -> void:call_deferred("run")
func settle(seconds: float=.3) -> void:await create_timer(seconds).timeout
func run() -> void:
 root.size=Vector2i(1440,810)
 P.reset_progress();P.set_language("en");P.open_stage(3);P.save_kitchen_step(2)
 change_scene_to_file("res://stage_3.tscn");await settle(.5)
 var game=current_scene
 game._speech.player.stop();game._speech._finished()
 var model=game._parts_model
 var label=game.find_child("Stage3PartProgress2",true,false)
 # The left label and the 3D pointer both open a focused answer through hover.
 label.mouse_entered.emit();await settle()
 assert(game._answer_popover.visible and game._answer_popover.part_index==1 and game._answer_popover.input.has_focus())
 label.mouse_exited.emit();game._close_answer();await settle()
 model._pointers[4].mouse_entered.emit();await settle()
 assert(game._answer_popover.visible and game._answer_popover.part_index==4 and game._answer_popover.input.has_focus())
 model._pointers[4].mouse_exited.emit();game._close_answer();await settle()
 game._open_answer(1,true);game._submit_part_answer(Parts.NAMES[1]);await settle(.1)
 assert(game._parts_solved[1] and not model._pointers[1].visible)
 assert(not label.disabled)
 var before_answers=P.kitchen_parts().answers.duplicate()
 var before_mistakes: int=int(Rating.current(3).mistakes)
 var before_step: int=game.step
 model.rotate_by(PI)
 var reviewed_yaw: float=model.yaw
 label.mouse_entered.emit();await settle(.1)
 assert(model.reviewed_part==1 and model._pointers[1].visible and model._pointers[1].disabled)
 assert(not game._answer_popover.visible and model.selected==-1)
 assert(is_equal_approx(model.yaw,reviewed_yaw))
 assert(model._materials[1][0].material.emission_enabled)
 label.mouse_exited.emit();await settle(.1)
 assert(model.reviewed_part==-1 and not model._pointers[1].visible)
 label.pressed.emit()
 assert(model.reviewed_part==1 and model._pointers[1].visible)
 assert(game._answer_popover.visible and game._answer_popover.input.editable and game._answer_popover.input.text==Parts.NAMES[1])
 game._submit_part_answer("wrong")
 assert(P.kitchen_parts().answers[1]=="wrong" and game.step==before_step and int(Rating.current(3).mistakes)==before_mistakes)
 label.pressed.emit();game._submit_part_answer(Parts.NAMES[1])
 assert(P.kitchen_parts().answers==before_answers)
 game._close_answer();await settle()
 model._pointers[0].mouse_entered.emit();game._close_answer();await settle()
 assert(not game._answer_popover.visible) # A cancelled hover cannot reopen a closed editor.
 # Every rendered line is anchored to a physical pixel, with native text/reveal intact.
 for dimensions in [Vector2i(1366,768),Vector2i(1440,810),Vector2i(1800,1125)]:
  root.size=dimensions;await settle(.1)
  var caption=game._speech.caption
  assert(caption is Label and caption._lines.size()>0)
  caption.text="• What would happen if we were to keep the wall behind the existing kitchen?"
  caption.visible_characters=-1;await settle(.1)
  assert(caption._ranges.size()>=2)
  for row in caption._lines:
   if not row.visible:continue
   var origin: Vector2=(row.get_viewport_transform()*row.get_global_transform())*Vector2(0,float(row.get_meta("crisp_baseline")))
   assert(origin.distance_to(origin.round())<.01,"Fractional dialogue baseline: "+str(origin))
  caption.visible_characters=12;await settle(.1)
  assert(caption._lines[0].visible_characters==12 and caption._lines[1].visible_characters==0)
 print("HOVER_REVIEW_OK: hover answers from both locations, saved location review and click-to-edit without early scoring, cancelled hover and crisp dialogue baselines")
 quit()
