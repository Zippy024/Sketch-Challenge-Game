extends Node
const Mission=preload("res://Levels/Level5/DishwasherMission.gd")
const ReferenceSheet=preload("res://Levels/Level5/KitchenReferenceSheet.gd")
const Dimensions=preload("res://Levels/Level5/DimensionMission.gd")
const Drawing=preload("res://Levels/Level5/KitchenDrawing.gd")
const Model=preload("res://Levels/Level4/EquipmentKitchenModel.gd")
const Progress=preload("res://GameProgress.gd")
class PreviewLevel:
 extends "res://Levels/Level5/Level5.gd"
 func _ready() -> void:
  _editor_preview=true;theme=UI.make_theme();_build()
func _ready() -> void:call_deferred("run")
func run() -> void:
 Progress._loaded=true
 assert(ReferenceSheet.MODULE_WIDTHS==[1.050,.450,1.050])
 assert(is_equal_approx(ReferenceSheet.MODULE_WIDTHS[0]+ReferenceSheet.MODULE_WIDTHS[1]+ReferenceSheet.MODULE_WIDTHS[2],2.550))
 assert(Drawing.COLUMN_WIDTHS==[1.050,0.450,1.050])
 assert(is_equal_approx(Drawing.DISHWASHER_WIDTH,0.450))
 assert(is_equal_approx(Drawing.COLUMN_WIDTHS[0]+Drawing.COLUMN_WIDTHS[1]+Drawing.COLUMN_WIDTHS[2],Model.WORKTOP_WIDTH))
 assert(Drawing.GRILL_OPENING_SIZE==Vector2(105,23) and Drawing.GRILL_CONTROL_SPACING==15.0)
 assert(Progress.is_level_unlocked(5) and ResourceLoader.exists(Progress.scene_for_stage(5)))
 for seed_value in [1,14,205,99999]:
  var options:=Mission.candidates(seed_value);assert(options.size()==3 and options==Mission.candidates(seed_value))
  var correct: int=0
  for option in options:
   if Mission.drawing_correct(option.id):correct+=1;assert(option.middle_symbol=="v")
   else:assert(option.middle_symbol in ["diagonal","drawers"])
  assert(correct==1)
 var visit_seed: int=1
 for visit in range(100):
  var old_order:=Mission.candidates(visit_seed)
  visit_seed=Mission.next_visit_seed(visit_seed)
  var new_order:=Mission.candidates(visit_seed)
  for i in range(3):assert(old_order[i].id!=new_order[i].id)
 assert(Progress._validated_dishwasher_state({"phase":2,"drawing":"plain_drawer"}).phase==1)
 assert(Progress._validated_dishwasher_state({"phase":1,"drawing":"dw_left"}).drawing.is_empty())
 assert(Dimensions.KEYS.slice(0,3)==["right_cabinet","left_cabinet","hood_width"])
 assert(Dimensions.EXPECTED.left_cabinet==2550-450-Dimensions.EXPECTED.right_cabinet)
 assert(Dimensions.EXPECTED.right_cabinet==1500-450)
 assert(Dimensions.EXPECTED.hood_width==Dimensions.EXPECTED.left_cabinet-150)
 assert(Dimensions.EXPECTED.wall_from_floor==850+350)
 assert(Dimensions.EXPECTED.overall_height==1200+Dimensions.EXPECTED.wall_from_floor)
 assert(preload("res://Levels/Level5/ReasoningDrawing.gd").GIVEN_LENGTH==2550 and not Dimensions.KEYS.has("total"))
 var guide=preload("res://Levels/Level5/ReasoningDrawing.gd").guide_paths("right_cabinet")
 assert(guide[0]==PackedVector2Array([Vector2(495,1015),Vector2(495,100),Vector2(945,100),Vector2(945,1015)]))
 assert(preload("res://Levels/Level5/ReasoningDrawing.gd").guide_paths("").is_empty())
 for path in preload("res://Levels/Level5/ReasoningDrawing.gd").guide_paths("left_cabinet"):
  for point in path:assert(point.y>=980)
 var previous_completion: bool=Progress._stage5_cleared
 var game:=PreviewLevel.new();get_tree().root.add_child(game);await get_tree().process_frame
 assert(game.phase==1 and game._cards.size()==3)
 assert(not game._speech_ready and game._cards[0].disabled)
 game._choose_drawing("match");assert(game.phase==1 and game.drawing.is_empty())
 game._voice.seek(game._voice.stream.get_length()-0.05)
 await game._voice.finished
 await get_tree().process_frame
 assert(game._speech_ready and not game._cards[0].disabled)
 assert(not game._action.visible and game._reference_index==0)
 game._action.pressed.emit();assert(game._reference_index==0)
 assert(game._question.visible_characters>=0)
 game._choose_drawing("plain_drawer");assert(game.phase==1 and game.mistakes==1)
 game._choose_drawing("match");await get_tree().process_frame
 assert(game.phase==2 and game._cards.is_empty() and game._dimension_fields.size()==1 and game._calculation_step==0)
 assert(game._dimension_fields.has("right_cabinet"))
 assert(game.find_child("Level5DrawingChoices",true,false)==null and not game._action.visible)
 assert(not game._speech_ready and not game._dimension_fields["right_cabinet"].editable)
 game._voice.stop();game._on_voice_finished();await get_tree().process_frame
 assert(game._speech_ready and game._dimension_fields["right_cabinet"].editable)
 var numeric:LineEdit=game._dimension_fields["right_cabinet"]
 for pair in [["0900","900"],["00045","45"],["00000","0"],["0","0"],["900","900"],["",""]]:
  numeric.text=pair[0];numeric.text_changed.emit(pair[0])
  assert(numeric.text==pair[1] and game.dimension_values["right_cabinet"]==pair[1])
 numeric.text="";numeric.text_changed.emit("")

 game._check_dimensions();assert(game.phase==2 and game.mistakes==1 and game._calculation_step==0)
 for i in range(Dimensions.KEYS.size()):
  var key: String=Dimensions.KEYS[i]
  if not game._speech_ready:
   game._voice.stop();game._on_voice_finished();await get_tree().process_frame
  assert(game._calculation_step==i and game._dimension_fields[key].has_focus())
  assert(game._dimension_plan._guides_visible)
  var field: LineEdit=game._dimension_fields[key];field.text="1";field.text_changed.emit("1")
  if i<Dimensions.KEYS.size()-1:
   var previous_plan=game._dimension_plan
   field.text_submitted.emit(field.text);assert(not previous_plan._guides_visible);await get_tree().process_frame
   assert(game.mistakes==1 and game._dimension_review.is_empty() and not game._dimension_plan.reviewed)
 game._check_dimensions();await get_tree().process_frame
 assert(game.phase==1 and game.mistakes==2 and game.drawing.is_empty())
 assert(game.dimension_values.is_empty() and game._dimension_review.is_empty())
 assert(game._calculation_step==0 and game._cards.size()==3)
 assert(game._failure_rows.get_child_count()==2)
 var retry_seed:=game.seed_value
 game._retry();await get_tree().process_frame
 assert(game.phase==1 and game.mistakes==2 and game.dimension_values.is_empty() and game.drawing.is_empty())
 assert(game.seed_value!=retry_seed and game._failure_rows.get_child_count()==2)
 game._voice.stop();game._on_voice_finished();await get_tree().process_frame
 game._choose_drawing("match");await get_tree().process_frame
 assert(game.phase==2 and game._dimension_fields.size()==1 and game._calculation_step==0)
 for i in range(Dimensions.KEYS.size()):
  var key: String=Dimensions.KEYS[i]
  if not game._speech_ready:
   game._voice.stop();game._on_voice_finished();await get_tree().process_frame
  var field: LineEdit=game._dimension_fields[key];field.text=str(Dimensions.EXPECTED[key]);field.text_changed.emit(field.text)
  if i<Dimensions.KEYS.size()-1:
   field.text_submitted.emit(field.text);await get_tree().process_frame
 game._dimension_fields[Dimensions.KEYS[-1]].text_submitted.emit(str(Dimensions.EXPECTED[Dimensions.KEYS[-1]]));await get_tree().process_frame
 assert(game.phase==3 and Progress._stage5_cleared==previous_completion)
 assert(game._failure_rows.get_child_count()==2)
 assert(Dimensions.evaluate(game.dimension_values).correct)
 assert(Progress._validated_dishwasher_state({"phase":3,"drawing":"match","dimensions":game.dimension_values}).phase==3)
 assert(Progress._validated_dishwasher_state({"phase":3,"drawing":"match","dimensions":{"total":"2550"}}).phase==2)
 game._retry();assert(game.phase==1 and game.dimension_values.is_empty() and game.mistakes==2)
 game._restart();assert(game.phase==1 and game.mistakes==0 and game._failure_rows.get_child_count()==0)
 game.mistakes=4;game.drawing="match"
 game._request_restart();assert(game._restart_confirmation!=null and get_tree().paused)
 game._restart_confirmation.canceled.emit()
 assert(not get_tree().paused and game.mistakes==4 and game.drawing=="match")
 await get_tree().process_frame
 game._request_restart();game._restart_confirmation.confirmed.emit()
 assert(not get_tree().paused and game.phase==1 and game.mistakes==0 and game.drawing.is_empty())

 for language in ["en","mm","jp"]:
  game._language(language);assert(game._cards.size()==3 and not game._action.visible)
 game.queue_free();await get_tree().process_frame
 print("LEVEL5_MISSION_OK: dishwasher first, floor-plan-only first reference, five sequential reasoning questions, exact numeric validation, correction, completion gating, references and languages; no player saves")
 get_tree().quit()
