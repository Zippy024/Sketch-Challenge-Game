extends "res://Tests/Level7Presentation.gd"
const Data=preload("res://Levels/Level7/DoorData.gd")
func run()->void:
 var vp:=SubViewport.new();vp.size=Vector2i(1440,810);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
 var game:=Preview.new();vp.add_child(game)
 for language in ["mm","en","jp"]:
  game._language(language);game.step=Data.STEP_QUIZ
  for i in range(8):
   game.question_order.assign(range(8));game.question_index=i;game._build()
   for tick in range(8):await get_tree().process_frame
   var card:Control=game.find_child("Stage8ReferenceQuestion",true,false)
   var bounds:=card.get_global_rect().grow(2)
   for button in card.find_children("Stage8Option_*","Button",true,false):
    assert(bounds.encloses(button.get_global_rect()),"Option outside card: "+language+" "+str(i))
   assert(game.find_child("Stage8QuizActionButton",true,false).get_global_rect().end.y<=812,"Footer outside viewport: "+language+" "+str(i)+" "+str(game.find_child("Stage8QuizActionButton",true,false).get_global_rect()))
   if language=="mm" and DisplayServer.get_name()!="headless":
    await RenderingServer.frame_post_draw
    vp.get_texture().get_image().save_png("res://DesignPreviews/Level7/clean-question-%d.png"%[i+1])
 game._language("mm")
 for i in range(8):
  game.answers[i]=int(Data.QUESTIONS[i].correct)
  if Data.QUESTIONS[i].input=="number":game.number_answers[i]=str(Data.QUESTIONS[i].expected)
 game.answers[2]=1;game.number_answers[2]="24.5";game.answers[6]=1;game.number_answers[6]="1500";game._submit_quiz()
 for tick in range(8):await get_tree().process_frame
 assert(game.find_child("Stage8ResultPanel",true,false)!=null)
 assert(game._question.text==Data.text(Data.RESULT_SPEECH.wrong,"mm") and game._voice.playing)
 for i in range(8):assert(game.find_child("Stage8ResultRow_%d"%i,true,false)!=null)
 assert(game.find_child("Stage8RetryWrongButton",true,false).get_global_rect().end.y<=812)
 assert(game.find_child("Stage8NextLevelButton",true,false)==null)
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  vp.get_texture().get_image().save_png("res://DesignPreviews/Level7/simple-result-retry.png")
 var old_order:=game.question_order.duplicate();var mistakes:int=game.mistakes
 game.find_child("Stage8RetryWrongButton",true,false).pressed.emit()
 assert(game.question_order!=old_order and game.question_index==game.question_order[0])
 assert(not game._answers_unlocked() and game._voice.playing)
 for i in range(8):
  assert(game.answers[i]==-1 and game.number_answers[i].is_empty() and not game._scored_questions[i])
 assert(game.mistakes==mistakes)
 var order:=game.question_order.duplicate();game._build();assert(order==game.question_order)
 for i in range(8):
  game.answers[i]=int(Data.QUESTIONS[i].correct)
  if Data.QUESTIONS[i].input=="number":game.number_answers[i]=str(Data.QUESTIONS[i].expected)
 game._submit_quiz()
 for tick in range(8):await get_tree().process_frame
 assert(game.find_child("Stage8CompleteOverlay",true,false).get_script()==preload("res://StageCompleteOverlay.gd"))
 assert(game._question.text==Data.text(Data.RESULT_SPEECH.correct,"mm") and game._voice.playing)
 assert(game.find_child("CompletionMission",true,false).text==game.UI.text("Door & Inch Basics"))
 assert("7" in game.find_child("CompletionTitle",true,false).text)
 assert(game.find_child("Stage8RetryWrongButton",true,false)==null)
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  vp.get_texture().get_image().save_png("res://DesignPreviews/Level7/simple-result-pass.png")
 print("LEVEL8_SIMPLE_FLOW_PASS: 24 localized layouts fit, full randomized restart, preserved mistakes, stable attempt order, simple pass/fail")
 game._voice.stop();game.queue_free()
 for tick in range(5):await get_tree().process_frame
 get_tree().quit()
