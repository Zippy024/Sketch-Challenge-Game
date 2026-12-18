extends "res://Tests/Level7Presentation.gd"
func run()->void:
 preload("res://GameProgress.gd").set_language("mm")
 var vp:=SubViewport.new();vp.size=Vector2i(1440,900);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
 var game:=Preview.new();vp.add_child(game);game.step=1;game.question_index=0;game._build()
 for tick in range(8):await get_tree().process_frame
 var drawing=game.find_child("Stage8DrawingZoomButton",true,false)
 assert(drawing!=null)
 var card=game.find_child("Stage8ReferenceQuestion",true,false)
 assert(card._textures[0].get_size()==Vector2(555,426))
 drawing.pressed.emit()
 for tick in range(8):await get_tree().process_frame
 var zoom=game.find_child("Stage8DrawingZoom",true,false)
 assert(zoom!=null and zoom.global_position.x>400 and zoom.size.x<1000)
 assert(game.find_child("CustomerNamePlate",true,false)!=null)
 assert(zoom.canvas.size.x>600 and zoom.canvas.size.y>400)
 zoom.canvas.set_zoom(2);assert(zoom.canvas.zoom==2)
 zoom.canvas.set_zoom(1);assert(zoom.canvas.pan==Vector2.ZERO)
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  vp.get_texture().get_image().save_png("res://DesignPreviews/Level7/drawing-enlarged.png")
 game.find_child("Stage8DrawingZoomClose",true,false).pressed.emit()
 for tick in range(3):await get_tree().process_frame
 assert(game.find_child("Stage8DrawingZoom",true,false)==null and game.question_index==0 and game.answers[0]==-1)
 print("LEVEL8_DRAWING_ZOOM_PASS: click drawing, enlarged within right panel, zoom/reset, close preserves question and answer")
 game._voice.stop();game.queue_free()
 for tick in range(5):await get_tree().process_frame
 get_tree().quit()
