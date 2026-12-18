extends "res://Tests/Level7Presentation.gd"
const Data=preload("res://Levels/Level7/DoorData.gd")
func run()->void:
 preload("res://GameProgress.gd").set_language("mm")
 var vp:=SubViewport.new();vp.size=Vector2i(1440,900);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
 var game:=Preview.new();vp.add_child(game);game.step=Data.STEP_QUIZ;game.question_index=2;game._build();game._voice.stop();game._finish_caption()
 for tick in range(4):await get_tree().process_frame
 game._voice.stop();game._finish_caption()
 assert(game.find_child("Stage8NumberConfirm",true,false)==null)
 var field:LineEdit=game.find_child("Stage8NumberInput",true,false)
 var next:Button=game.find_child("Stage8QuizActionButton",true,false)
 assert(next.disabled)
 field.text="25.4";field.text_changed.emit(field.text)
 assert(not next.disabled and game.answers[2]==-1)
 assert("25.4 mm" in game.find_child("Stage8SummaryValue_2",true,false).text)
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  vp.get_texture().get_image().save_png("res://DesignPreviews/Level7/next-answer-summary.png")
 next.pressed.emit()
 for tick in range(3):await get_tree().process_frame
 assert(game.answers[2]==0 and game.question_index==game.question_order[(game.question_order.find(2)+1)%8])
 # Visiting an answered question restores the exact entered value.
 game.question_index=2;game._build();game._voice.stop();game._finish_caption()
 field=game.find_child("Stage8NumberInput",true,false)
 assert(field.text.to_float()==25.4)
 field.text="bad";field.text_changed.emit(field.text)
 assert(game.find_child("Stage8QuizActionButton",true,false).disabled)
 field.text="";field.text_changed.emit(field.text)
 assert(game.find_child("Stage8SummaryValue_2",true,false).text=="—")
 field.text="254";field.text_changed.emit(field.text)
 game.find_child("Stage8QuizActionButton",true,false).pressed.emit()
 assert(game.answers[2]==1)
 # The same single button finishes when all other answers have been supplied.
 for i in range(8):game.answers[i]=int(Data.QUESTIONS[i].correct)
 game.answers[6]=-1;game.question_index=6;game._build();game._voice.stop();game._finish_caption()
 field=game.find_child("Stage8NumberInput",true,false)
 field.text="၁၅၂၄";field.text_changed.emit(field.text)
 next=game.find_child("Stage8QuizActionButton",true,false)
 assert(not next.disabled and "Finish" in next.text)
 next.pressed.emit()
 for tick in range(5):await get_tree().process_frame
 assert(game.answers[6]==0 and game.find_child("Stage8CompleteOverlay",true,false)!=null)
 print("LEVEL8_NEXT_ANSWERS_PASS: no Confirm, live summary, Next commits and advances, invalid/empty blocked, draft restore, single Finish")
 game._voice.stop();game.queue_free()
 for tick in range(5):await get_tree().process_frame
 get_tree().quit()
