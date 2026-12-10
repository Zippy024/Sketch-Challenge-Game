extends Node
class Preview:
 extends "res://Levels/Level4/Level4.gd"
 func _ready() -> void:
  _editor_preview=true;theme=UI.make_theme();_build()
func _ready() -> void:call_deferred("run")
func run() -> void:
 var game:=Preview.new();add_child(game)
 await get_tree().process_frame
 game._voice.stop();game._on_voice_finished()
 for category in range(8):game.selections[category]=game.Catalog.CATEGORIES[category].options[0][0]
 game._switch_view("3d")
 game._finish()
 assert(game._finish_button.text=="Feedback")
 assert(not game._feedback_scroll.visible)
 game._voice.stop();game._on_voice_finished()
 await get_tree().process_frame
 game._finish()
 await get_tree().create_timer(0.2).timeout
 assert(game.find_child("EquipmentFeedbackOverlay",true,false)!=null)
 assert(game.find_child("FeedbackKitchenPicture",true,false)!=null)
 var model=game._review_model
 assert(not model._error_meshes.is_empty())
 await get_tree().create_timer(0.6).timeout
 assert(model._error_meshes[0].material_overlay==null)
 await get_tree().create_timer(0.5).timeout
 assert(model._error_meshes[0].material_overlay!=null)
 game.find_child("EquipmentFeedbackOverlay",true,false).queue_free()
 game._last_result.clear();game.selections.assign(game.Request.CHOICES)
 game._voice.stop();game._on_voice_finished();game._finish()
 assert(game._completion_pending)
 assert(game.find_child("Stage4CompleteOverlay",true,false)==null)
 game._voice.stop();game._on_voice_finished()
 await get_tree().create_timer(2.0).timeout
 assert(game.find_child("Stage4CompleteOverlay",true,false)!=null)
 print("EQUIPMENT_FEEDBACK_OK: Finish/Feedback, overlay, original/red alternating")
 get_tree().quit()
