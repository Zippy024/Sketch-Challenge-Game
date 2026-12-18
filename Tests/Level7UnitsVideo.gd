extends "res://Tests/Level7Presentation.gd"
func run()->void:
 var vp:=SubViewport.new();vp.size=Vector2i(1440,810);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
 var game:=Preview.new();vp.add_child(game)
 for language in ["mm","en","jp"]:
  game._language(language);game._select_lesson(2)
  for tick in range(8):await get_tree().process_frame
  var video:VideoStreamPlayer=game.find_child("Stage8UnitsCompareVideo",true,false)
  assert(video!=null and video.is_playing())
  assert(video.stream.resource_path=="res://Levels/Level7/Assets/mm-vs-feet-units.ogv")
  assert(game._lesson_diagram.visible==false and game._voice.last_language==language)
  game._voice.stop();game._advance_teaching(100);assert(game.lesson_index==2)
  game._toggle_lesson_play();assert(video.paused)
  game._toggle_lesson_play();assert(not video.paused)
  game._select_lesson(2);assert(game._lesson_video!=video and game._lesson_video.is_playing())
  if DisplayServer.get_name()!="headless":
   await get_tree().create_timer(1.0).timeout
   await RenderingServer.frame_post_draw
   vp.get_texture().get_image().save_png("res://DesignPreviews/Level7/units-video-"+language+".png")
 print("LEVEL7_UNITS_VIDEO_PASS: identical original video in all three languages, localized narration, pause/replay, wait for clip")
 game._voice.stop();game.queue_free()
 for tick in range(5):await get_tree().process_frame
 get_tree().quit()
