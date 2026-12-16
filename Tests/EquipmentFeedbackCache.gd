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
 game.selections.assign(game.Request.CHOICES);game.selections[0]="sk001"
 game._question_reveal.custom_step(20)
 var intro:String=game._customer_question.text
 game._finish()
 for i in range(90):
  await get_tree().process_frame
  if game._feedback_cache_key==str(game.selections):break
 assert(game._feedback_cache_key==str(game.selections))
 assert(game._feedback_capture_count==1 and not is_instance_valid(game._review_model))
 assert(game._view_mode=="2d" and game._technical_plan.visible)
 if DisplayServer.get_name()!="headless":assert(game._feedback_texture!=null)
 assert(game._customer_question.text==intro)
 assert(game.find_child("FeedbackDivider_0",true,false)!=null)
 assert(game._customer_bubble.get_meta("feedback_badge").visible)
 game._voice.stop();await game._on_voice_finished()
 var start:int=Time.get_ticks_usec()
 await game._open_feedback()
 print("CACHED_FEEDBACK_OPEN_MS=",(Time.get_ticks_usec()-start)/1000.0)
 assert(game._feedback_capture_count==1)
 assert(game.find_child("FeedbackKitchenPicture",true,false)!=null)
 assert(game._view_mode=="2d" and not is_instance_valid(game._review_model))
 await get_tree().process_frame
 await get_tree().process_frame
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png("res://.godot/feedback-cached-preview.png")
 print("EQUIPMENT_FEEDBACK_CACHE_OK: prewarm from 2D, cache reused, selected picture, pinned verdict and divider")
 get_tree().quit()
