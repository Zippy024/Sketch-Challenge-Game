extends Node
const Stage=preload("res://Levels/Level7/Level7.gd")
class Preview:
 extends Stage
 func _ready() -> void:
  _editor_preview=true;set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);theme=UI.make_theme();_build()
 func _language(value:String)->void:
  Progress.set_language(value);_build()
func _ready() -> void:run.call_deferred()
func run() -> void:
 preload("res://GameProgress.gd").set_language("mm")
 var vp:=SubViewport.new();vp.size=Vector2i(1440,900);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
 var game:=Preview.new();vp.add_child(game)
 for lesson in [0,1,2,3,4]:
  game.lesson_index=lesson;game._build()
  for frame in range(12):await get_tree().process_frame
  if DisplayServer.get_name()!="headless":
   await RenderingServer.frame_post_draw
   vp.get_texture().get_image().save_png("res://DesignPreviews/Level7/lesson-%d.png"%lesson)
 print("LEVEL8_PRESENTATION_RENDERED")
 get_tree().quit()
