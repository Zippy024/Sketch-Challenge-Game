extends Node
const Sheet=preload("res://Levels/Level4/EquipmentRequestSheet.gd")
func _ready() -> void:call_deferred("run")
func run() -> void:
 for language in ["jp","en"]:
  var viewport:=SubViewport.new();viewport.size=Sheet.CANVAS;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(viewport)
  var sheet:=Sheet.new();sheet.language=language;viewport.add_child(sheet)
  for i in range(18):await get_tree().process_frame
  await RenderingServer.frame_post_draw
  var picture:=viewport.get_texture().get_image();assert(not picture.is_empty())
  assert(picture.save_png("res://.godot/instruction-%s-preview.png"%language)==OK)
  if "--publish" in OS.get_cmdline_user_args():
   assert(picture.save_png("res://Levels/Level4/Assets/Stage4RequestJP.png" if language=="jp" else "res://Levels/Level4/Assets/Stage4Request.png")==OK)
  viewport.queue_free();await get_tree().process_frame
 print("BILINGUAL_REQUEST_RENDER_OK")
 get_tree().quit()
