extends Node
const Sheet=preload("res://Levels/Level4/EquipmentRequestSheet.gd")
func _ready() -> void:call_deferred("run")
func run() -> void:
 var viewport:=SubViewport.new();viewport.size=Sheet.CANVAS;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(viewport)
 viewport.add_child(Sheet.new())
 for i in range(12):await get_tree().process_frame
 await RenderingServer.frame_post_draw
 var picture:=viewport.get_texture().get_image();assert(not picture.is_empty())
 assert(picture.save_png("res://.godot/instruction-bilingual-preview.png")==OK)
 if "--publish" in OS.get_cmdline_user_args():assert(picture.save_png("res://Levels/Level4/Assets/Stage4Request.png")==OK)
 print("BILINGUAL_REQUEST_RENDER_OK")
 get_tree().quit()
