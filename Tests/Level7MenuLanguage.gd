extends "res://Tests/Level7Presentation.gd"
const Data=preload("res://Levels/Level7/DoorData.gd")
const Progress=preload("res://GameProgress.gd")
func settle()->void:
 for frame in range(6):await get_tree().process_frame
func change_from_menu(game:Control,language:String)->void:
 game._open_game_menu()
 var menu:Control=game._pause_menu
 assert(get_tree().paused)
 menu._set_language(language)
 menu.resume_requested.emit()
 await settle()
 assert(not get_tree().paused and not is_instance_valid(game._pause_menu))
 var status:Control=game.find_child("GameLanguageStatus",true,false)
 assert(status.get_meta("language")==language)
 assert(game._voice.last_language==language and game._voice.playing)
func run()->void:
 process_mode=Node.PROCESS_MODE_ALWAYS
 Progress.set_language("jp")
 var vp:=SubViewport.new();vp.size=Vector2i(1440,810);add_child(vp)
 var game:=Preview.new();vp.add_child(game)
 game.lesson_index=1;game._build();await settle()
 for language in ["en","mm","jp"]:
  await change_from_menu(game,language)
  assert(game.lesson_index==1 and game._question.text==Data.text(Data.LESSONS[1].speech,language))
  assert(game._voice.last_text==game._question.text)
  assert(game._lesson_video.stream.resource_path.ends_with("door-clearance.ogv"))
 game.step=Data.STEP_QUIZ;game.question_order.assign(range(8));game.question_index=2
 game.answers[0]=2;game.number_answers[2]="25.4";game.mistakes=3;game._build();await settle()
 for language in ["en","mm","jp"]:
  await change_from_menu(game,language)
  assert(game._question.text==Data.text(Data.QUESTIONS[2].prompt,language))
  assert(game.question_index==2 and game.answers[0]==2 and game.number_answers[2]=="25.4" and game.mistakes==3)
  assert(game.question_order==range(8))
  assert(not game.find_child("Stage8NumberInput",true,false).editable)
 # Returning without a language change preserves the live question and narration.
 var question:Label=game._question
 game._open_game_menu();game._pause_menu.resume_requested.emit();await settle()
 assert(game._question==question)
 print("LEVEL7_MENU_LANGUAGE_PASS: EN/MM/JP header, lesson, quiz and voice agree after menu resume; answers/order/mistakes preserved; unchanged language does not rebuild")
 game._voice.stop();vp.queue_free();await settle();get_tree().quit()
