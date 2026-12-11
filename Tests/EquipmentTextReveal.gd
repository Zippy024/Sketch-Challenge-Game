extends Node
const Progress=preload("res://GameProgress.gd")
const Request=preload("res://Levels/Level4/EquipmentRequest.gd")
class PreviewLevel:
 extends "res://Levels/Level4/Level4.gd"
 func _ready() -> void:
  _editor_preview=true
  theme=UI.make_theme()
  _build()
func _ready() -> void: call_deferred("run")
func run() -> void:
 Progress._loaded=true
 var game:=PreviewLevel.new();get_tree().root.add_child(game)
 await get_tree().process_frame
 assert(game._customer_question.visible_characters>=0)
 game._question_reveal.custom_step(.20)
 var shown: int=game._customer_question.visible_characters
 assert(shown>0 and shown<game._customer_question.get_total_character_count())
 game._build()
 assert(game._customer_question.visible_characters==shown)
 game._question_reveal.custom_step(10.0)
 assert(game._customer_question.visible_characters==-1)
 game._voice.stop();game._on_voice_finished()
 game.selections.assign(Request.CHOICES)
 game.selections[0]="sk001"
 game._finish()
 assert(game._feedback.visible_characters==0)
 assert(game._customer_question.visible_characters==-1)
 game._result_reveal.custom_step(.20)
 assert(game._feedback.visible_characters>0 and game._feedback.visible_characters<game._feedback.get_total_character_count())
 assert(not game._feedback_scroll.visible)
 assert(game._finish_button.text==game.UI.answer_caption())
 game._result_reveal.custom_step(10.0)
 assert(game._feedback.visible_characters==-1)
 assert(game._feedback_rows.get_child_count()==1)
 var intro_text:String=game._customer_question.text
 game._feedback_history.append(false);game._render_feedback_history(false)
 assert(game._feedback_rows.get_child_count()==2 and game._customer_question.text==intro_text)
 game._build()
 assert(game._feedback_rows.get_child_count()==2 and game._customer_question.text==intro_text)
 game.queue_free();await get_tree().process_frame
 print("EQUIPMENT_TEXT_REVEAL_OK: gradual question and latest result, stable rebuild and previous history; no save writes")
 get_tree().quit()
