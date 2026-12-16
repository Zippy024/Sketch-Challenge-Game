extends Node
class Preview:
 extends "res://Levels/Level4/Level4.gd"
 func _ready() -> void:
  _editor_preview=true;theme=UI.make_theme();_build()
func _ready() -> void:call_deferred("run")
func run() -> void:
 var game:=Preview.new();add_child(game)
 await get_tree().process_frame
 for id in ["SidebarToggle","EquipmentReferenceOpen","KitchenView2D","KitchenView3D","TechnicalDrawing","RenderedElevation","EquipmentSave"]:
  assert(game.find_child(id,true,false).disabled)
 game._voice.stop();game._on_voice_finished()
 assert(not game.find_child("KitchenView2D",true,false).disabled)
 for category in range(8):game.selections[category]=game.Catalog.CATEGORIES[category].options[0][0]
 game._switch_view("3d")
 game._finish()
 assert(game._finish_button.text==game.UI.answer_caption())
 assert(not game._feedback_scroll.visible)
 await get_tree().create_timer(0.2).timeout
 assert(game._voice.playing and game.find_child("EquipmentFeedbackOverlay",true,false)==null)
 game._voice.seek(game._voice.stream.get_length()-0.08)
 await game._voice.finished
 if game._result_reveal.is_running():await game._result_reveal.finished
 await get_tree().process_frame
 await get_tree().create_timer(0.2).timeout
 assert(game.find_child("EquipmentFeedbackOverlay",true,false)!=null)
 assert(game.find_child("FeedbackKitchenPicture",true,false)!=null)
 var model=game._review_model
 assert(model._error_meshes.is_empty())
 for group in model._groups:
  for mesh in group.find_children("*","MeshInstance3D",true,false):assert(mesh.material_overlay==null)
 assert(game._missing_panel.visible and not game._missing_label.text.is_empty())
 assert(game._missing_glow_categories.is_empty())
 var first_wrong:int=game._last_result.mismatches[0]
 game._go_step(first_wrong);game._select(game.Request.CHOICES[first_wrong])
 assert(not first_wrong in game._pending_review_categories)
 assert(not first_wrong in game._missing_glow_categories)
 var mistakes_before:int=game._mistakes
 game.find_child("FeedbackTryAgain",true,false).pressed.emit()
 assert(game._mistakes==mistakes_before)
 assert(game._voice.playing and game._customer_question.visible_characters>=0)
 assert(game._feedback_history.is_empty() and not game._feedback_rows.visible)
 assert(not game._customer_bubble.get_meta("feedback_badge").visible)
 assert(game._customer_bubble.get_meta("answer_state")=="neutral")
 assert(game.selections.count("")==8 and game._missing_glow_categories.is_empty())
 assert(not game._floor_prompt_armed and not game._missing_prompt_requested)
 assert(game._pending_review_categories.is_empty())
 game._last_result.clear();game.selections.assign(game.Request.CHOICES)
 game._voice.stop();game._on_voice_finished();game._finish()
 assert(game._completion_pending and game.find_child("KitchenView2D",true,false).disabled)
 assert(game.find_child("Stage4CompleteOverlay",true,false)==null)
 game._voice.stop();game._on_voice_finished()
 await get_tree().create_timer(2.0).timeout
 assert(game.find_child("Stage4CompleteOverlay",true,false)!=null)
 assert(not game.find_child("ResultPopupContent",true,false).visible)
 game.find_child("FeedbackContinue",true,false).pressed.emit()
 assert(game.find_child("ResultPopupContent",true,false).visible)
 game._view_mode="3d";game._mistakes=4;game._elapsed=19.0
 game._retry()
 assert(game._mistakes==0 and game._elapsed==0 and game.selections.count("")==8)
 assert(game._view_mode=="2d" and game._technical_mode and game._feedback_history.is_empty())
 assert(not game._customer_bubble.get_meta("feedback_badge").visible)
 assert(game._voice.playing)
 print("EQUIPMENT_FEEDBACK_OK: Finish/Feedback, overlay, no 3D red overlays, mismatch-only menu guidance")
 get_tree().quit()
