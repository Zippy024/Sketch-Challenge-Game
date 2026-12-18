extends "res://Tests/Level7Presentation.gd"
func finish_short_clip(game:Control)->void:
 var clip:=AudioStreamWAV.new();clip.format=AudioStreamWAV.FORMAT_8_BITS;clip.mix_rate=16000
 var samples:=PackedByteArray();samples.resize(1600);samples.fill(128);clip.data=samples
 var completion:Dictionary={"finished":false}
 game._voice.finished.connect(func():completion.finished=true,CONNECT_ONE_SHOT)
 game._voice.stream=clip;game._voice.play()
 var deadline:int=Time.get_ticks_msec()+5000
 while not completion.finished and Time.get_ticks_msec()<deadline:
  await get_tree().create_timer(.05).timeout
 assert(completion.finished and not game._voice.playing)
 game._sync_answer_gate()
func run()->void:
 var vp:=SubViewport.new();vp.size=Vector2i(1440,810);add_child(vp)
 var game:=Preview.new();vp.add_child(game)
 for language in ["mm","en","jp"]:
  var prompt:String=preload("res://Levels/Level7/DoorData.gd").text(preload("res://Levels/Level7/DoorData.gd").QUESTIONS[7].prompt,language)
  var clip_path:String=preload("res://Levels/Level7/Level7Narration.gd").profile_clip_path(prompt,language,"customer")
  assert(not clip_path.is_empty() and load(clip_path).get_length()>1.0)
  game._language(language);game.step=1;game.question_index=0;game._speech_key="";game._build()
  assert(game._voice.playing)
  var option:Button=game.find_child("Stage8Option_1",true,false)
  assert(option.disabled and game.find_child("Stage8QuizActionButton",true,false).disabled)
  game._pick_answer(1);assert(game.answers[0]==-1)
  var original:int=game.question_index;game._advance_question();assert(game.question_index==original)
  await finish_short_clip(game)
  assert(not option.disabled)
  game._pick_answer(1);assert(game.answers[0]==1)
  assert(not game._voice.playing and not game.find_child("Stage8QuizActionButton",true,false).disabled)
  game.question_index=2;game._build()
  var field:LineEdit=game.find_child("Stage8NumberInput",true,false)
  assert(game._voice.playing and not field.editable)
  game._voice.stream_paused=true;game._sync_answer_gate();assert(not field.editable)
  game._voice.stream_paused=false
  await finish_short_clip(game)
  assert(field.editable and field.has_focus())
  var key:=InputEventKey.new();key.pressed=true;key.keycode=KEY_2;key.unicode=50
  vp.push_input(key)
  await get_tree().process_frame
  assert(field.text=="2")
  var action:Button=game.find_child("Stage8QuizActionButton",true,false)
  action.grab_focus();game._sync_answer_gate();assert(action.has_focus())
  field.text="25.4";field.text_changed.emit(field.text)
  assert(not game.find_child("Stage8QuizActionButton",true,false).disabled)
  game._advance_question();assert(game.answers[2]==0)
  game.answers.fill(-1);game.number_answers.fill("")
 print("LEVEL8_SPEECH_GATE_PASS: all languages, choices/input/Next locked until actual audio finish, pause stays locked, same-question selection does not replay")
 game._voice.stop();game.queue_free()
 for tick in range(5):await get_tree().process_frame
 get_tree().quit()
