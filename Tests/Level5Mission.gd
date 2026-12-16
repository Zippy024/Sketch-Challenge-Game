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
 assert(game.find_child("Stage5DrawingSubmit",true,false)==null)
 game.find_child("Drawing_plain_drawer",true,false).pressed.emit();await get_tree().process_frame
 assert(game.phase==2 and game.mistakes==0 and game.drawing=="plain_drawer")
 assert(game._feedback==null and game._feedback_history.is_empty())
 assert(game.find_child("GameFooterInstruction",true,false)==null and not game.find_child("GameFooterBounds",true,false).visible)
 assert(game.find_child("Phase2ActionButtons",true,false).get_parent().name=="Phase2BottomBar")
 assert(game.find_child("Phase2ActionButtons",true,false).find_children("*","Button",true,false).size()==1)
 assert(game.find_child("Phase2ActionButton",true,false).text==game.UI.answer_caption())
 for i in range(Dimensions.KEYS.size()):
  var key: String=Dimensions.KEYS[i]
  if not game._speech_ready:
   game._voice.stop();game._on_voice_finished();await get_tree().process_frame
  var field: LineEdit=game._dimension_fields[key];field.text=str(Dimensions.EXPECTED[key]);field.text_changed.emit(field.text)
  assert(game.find_child("Phase2SummaryPanel",true,false)!=null)
  assert(game.find_child("Phase2SummaryValue_%d"%(i+1),true,false).text==str(Dimensions.EXPECTED[key]))
  if i==2:
   game._go_calculation(0);await get_tree().process_frame
   if not game._speech_ready:
    game._voice.stop();game._on_voice_finished();await get_tree().process_frame
   game._dimension_fields[Dimensions.KEYS[0]].text_submitted.emit(str(Dimensions.EXPECTED[Dimensions.KEYS[0]]));await get_tree().process_frame
   assert(game._calculation_step==3)
  elif i<Dimensions.KEYS.size()-1:
   field.text_submitted.emit(field.text);await get_tree().process_frame
   assert(game.phase==2 and game.mistakes==0)
 game.find_child("Phase2ActionButton",true,false).pressed.emit();await get_tree().process_frame
 assert(game.phase==4 and game.mistakes==1)
 assert(game._feedback!=null and game._voice.last_text==game._feedback.text and game._voice.playing)
 assert(not "ပဲ နော်" in game._feedback.text)
 assert(game.find_child("Level5ErrorSummaryCard",true,false)!=null and game.find_child("Level5ErrorDrawing",true,false)!=null)
 for key in Dimensions.KEYS:
  var result_card=game.find_child("Level5ErrorCard_"+key,true,false)
  var symbol=result_card.find_child("AnswerVerdictIcon",true,false)
  assert(symbol is TextureRect and symbol.texture==game.UI.verdict_texture(not key in game._dimension_review.mismatches))
 var dishwasher=game.find_child("Level5ErrorDishwasherBadge",true,false)
 assert(dishwasher.find_child("AnswerVerdictIcon",true,false).texture==game.UI.verdict_texture(Mission.drawing_correct(game.drawing)))
 var play_again:=game.find_child("Level5PlayAgainButton",true,false) as Button
 assert(play_again!=null and play_again.disabled)
 assert(game.find_child("Level5ErrorBottomBar",true,false).find_children("*","Button",true,false).size()==1)
 game._voice.stop();game._on_voice_finished();await get_tree().process_frame
 assert(not play_again.disabled)
 play_again.pressed.emit();await get_tree().process_frame
 assert(game.phase==1 and game.mistakes==1 and game.drawing.is_empty() and game.dimension_values.is_empty())
 assert(game._bubble.get_meta("answer_state","")=="neutral")
 assert(not game._bubble.get_meta("feedback_badge").visible)
 assert(game._feedback_history.is_empty() and not game._feedback_rows.visible and game._feedback==null)
 assert("1" in game.find_child("FailedCheckCount",true,false).text)
 assert(game._voice.playing and not game._voice.last_text.is_empty() and game._voice.last_text in game._question.text)
 assert(game._question_reveal!=null and game._question.visible_characters>=0 and game._question.visible_characters<game._question.get_total_character_count())
 await get_tree().process_frame
 assert(game._dialogue_scroll.scroll_vertical==0)
 game._voice.stop();game._on_voice_finished();await get_tree().process_frame
 game._choose_drawing("match");await get_tree().process_frame
 assert(game.phase==2 and game._cards.is_empty() and game._dimension_fields.size()==1 and game._calculation_step==0)
 assert(game._dimension_fields.has("right_cabinet"))
 assert(game.find_child("Level5DrawingChoices",true,false)==null and not game._action.visible)
 assert(not game._speech_ready and not game._dimension_fields["right_cabinet"].editable)
 game._voice.stop();game._on_voice_finished();await get_tree().process_frame
 assert(game._speech_ready and game._dimension_fields["right_cabinet"].editable)
 game._check_dimensions();assert(game.phase==2 and game.mistakes==1 and game._calculation_step==0)
 assert(game._voice.last_text==game._feedback.text)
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
 game._go_calculation(0);await get_tree().process_frame
 assert(game._calculation_step==0 and game.find_child("Phase2ActionButton",true,false).text==game.UI.answer_caption())
 if not game._speech_ready:
  game._voice.stop();game._on_voice_finished();await get_tree().process_frame
 game._dimension_fields[Dimensions.KEYS[0]].text_submitted.emit("1");await get_tree().process_frame
 assert(game.phase==4 and game.mistakes==2)
 assert(game.find_child("Level5ErrorDrawing",true,false).incorrect.size()==5)
 game._voice.stop();game._on_voice_finished();await get_tree().process_frame
 game.find_child("Level5PlayAgainButton",true,false).pressed.emit();await get_tree().process_frame
 assert(game.phase==1 and game.mistakes==2 and game.drawing.is_empty())
 assert(game.dimension_values.is_empty() and game._dimension_review.is_empty())
 assert(game._calculation_step==0 and game._cards.size()==3)
 game._voice.stop();game._on_voice_finished();await get_tree().process_frame
 game._choose_drawing("match");await get_tree().process_frame
 assert(game.phase==2 and game._dimension_fields.size()==1 and game._calculation_step==0)
 for i in range(Dimensions.KEYS.size()):
  var key: String=Dimensions.KEYS[i]
  if not game._speech_ready:
   game._voice.stop();game._on_voice_finished();await get_tree().process_frame
  var field: LineEdit=game._dimension_fields[key];field.text=str(Dimensions.EXPECTED[key]);field.text_changed.emit(field.text)
  assert(game.find_child("Phase2SummaryPanel",true,false)!=null)
  assert(game.find_child("Phase2SummaryValue_%d"%(i+1),true,false).text==str(Dimensions.EXPECTED[key]))
  if i<Dimensions.KEYS.size()-1:
   field.text_submitted.emit(field.text);await get_tree().process_frame
 game._dimension_fields[Dimensions.KEYS[-1]].text_submitted.emit(str(Dimensions.EXPECTED[Dimensions.KEYS[-1]]));await get_tree().process_frame
 assert(game.phase==3 and Progress._stage5_cleared==previous_completion)
 assert(game._feedback!=null and game._voice.playing)
 assert(game._voice.last_text==game._feedback.text)
 assert(game.find_child("Level5CompleteDrawingCard",true,false)!=null and game.find_child("Level5CompleteStudioCard",true,false)!=null)
 assert(game.find_child("Level5StudioKitchenImage",true,false).texture!=null)
 assert(game.find_child("Level5CompleteCards",true,false).find_children("*","Button",true,false).is_empty())
 assert(game.find_child("Stage5CompleteOverlay",true,false)==null)
 game._voice.seek(game._voice.stream.get_length()-0.05)
 await game._voice.finished
 if game._result_reveal!=null and game._result_reveal.is_running():await game._result_reveal.finished
 await get_tree().process_frame
 var overlay:=game.find_child("Stage5CompleteOverlay",true,false)
 assert(overlay!=null and not overlay.visible)
 game.find_child("Level5ShowResults",true,false).pressed.emit()
 assert(overlay.visible)
 assert(game.find_child("Stage5WorkspaceHeading",true,false).text==overlay.find_child("CompletionMission",true,false).text)
 assert(Dimensions.evaluate(game.dimension_values).correct)
 assert(Progress._validated_dishwasher_state({"phase":3,"drawing":"match","dimensions":game.dimension_values}).phase==3)
 assert(Progress._validated_dishwasher_state({"phase":3,"drawing":"match","dimensions":{"total":"2550"}}).phase==2)
 game._retry();assert(game.phase==1 and game.dimension_values.is_empty())
 for language in ["en","mm","jp"]:
  game._language(language);assert(game._cards.size()==3 and not game._action.visible)
  assert(game._voice.last_text==game._question.text.replace("\u00a0"," ").trim_prefix("•").strip_edges())
 game.queue_free();await get_tree().process_frame
 print("LEVEL5_MISSION_OK: dishwasher first, floor-plan-only first reference, five sequential reasoning questions, exact numeric validation, correction, completion gating, references and languages; no player saves")
 get_tree().quit()
