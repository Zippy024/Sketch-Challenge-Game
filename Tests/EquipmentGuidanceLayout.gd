extends Node
const Progress=preload("res://GameProgress.gd")
class Preview:
 extends "res://Levels/Level4/Level4.gd"
 func _ready() -> void:
  _editor_preview=true;theme=UI.make_theme();_build()
func settle() -> void:
 for i in range(4):await get_tree().process_frame
func _ready() -> void:call_deferred("run")
func run() -> void:
 Progress._loaded=true;Progress._language="mm"
 var game:=Preview.new();add_child(game);await settle()
 game._voice.stop();game._on_voice_finished()
 assert(not game.find_child("FailedCheckCount",true,false).visible)
 var initial_size:Vector2=game._missing_panel.size
 assert(game.find_child("Stage4TopInstruction",true,false).get_global_rect().end.y<=game.find_child("EquipmentWorkspace",true,false).global_position.y,"Instruction must be above the workspace")
 var standard=game.UI.answer_button(Callable())
 assert(game._finish_button.custom_minimum_size==standard.custom_minimum_size)
 assert(game._finish_button.get_theme_font_size("font_size")==standard.get_theme_font_size("font_size"))
 standard.free()
 for count in [1,2,3,7,8]:
  game.selections.assign(game.Catalog.empty_choices())
  for category in range(count):game.selections[category]=game.Request.CHOICES[category]
  game._update_completion();await settle()
  assert(game._missing_panel.size.is_equal_approx(initial_size))
  assert(not "、" in game._missing_label.text)
  if count<8:assert("မပြောင်းလဲရသေးသော" in game._missing_label.text and " | " in game._missing_label.text or count==7)
 game._feedback_history.append(false);game._last_result={"correct":false};game._mistakes=3;game._elapsed=15
 game._try_again();await settle()
 assert(game._mistakes==3 and game._elapsed>=15 and game._elapsed<16 and game.selections.count("")==8)
 assert(not game._customer_bubble.get_meta("feedback_badge").visible)
 assert(game._customer_bubble.get_meta("answer_state")=="neutral")
 assert(game._voice.playing and game._question_reveal.is_running())
 assert(game._feedback_history.is_empty() and not game._feedback_rows.visible)
 assert(game.find_child("FailedCheckCount",true,false).visible)
 assert(game.find_child("FailedCheckCount",true,false).text=="ပြန်ကြိုးစားမှု 1 ကြိမ်")
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png("res://.godot/footer-retry-preview.png")
 game._retry();await settle()
 assert(game._mistakes==0 and game._elapsed<1 and game.selections.count("")==8)
 assert(not game._customer_bubble.get_meta("feedback_badge").visible and game._voice.playing)
 assert(game._missing_panel.size.is_equal_approx(initial_size))
 print("EQUIPMENT_GUIDANCE_LAYOUT_OK: stable top guidance, standard Finish, pipe names, verdict restored, retry preserves mistakes, header resets")
 get_tree().quit()
