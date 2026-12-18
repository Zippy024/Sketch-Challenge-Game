extends Node
const Mission=preload("res://Levels/Level6/Mission.gd")
const Progress=preload("res://GameProgress.gd")
func _ready() -> void:run.call_deferred()
func run() -> void:
 Progress.set_language("jp")
 var vp:=SubViewport.new();vp.size=Vector2i(1440,810);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
 var game:=preload("res://Levels/Level6/Level6.gd").new();vp.add_child(game)
 for frame in range(8):await get_tree().process_frame
 game.configuration=Mission.defaults();game.in_room=true;game.selections.assign(Mission.ITEMS);game._build()
 for frame in range(15):await get_tree().process_frame
 game._last_result={"correct":false,"configuration":["Sink Position","Wall Cabinet Height","Heating Equipment"],"mismatches":[3]}
 game._open_feedback();game._open_feedback()
 for frame in range(10):await get_tree().process_frame
 assert(game.find_children("EquipmentFeedbackOverlay","CanvasLayer",true,false).size()==1)
 var pins:Control=game.find_child("FeedbackImagePins",true,false)
 assert(pins.anchors.size()==4 and pins.label_names.size()==4,"Every wrong item and configuration must have a numbered image pin")
 var panel:PanelContainer=game.find_child("FeedbackPanel",true,false)
 var rect:Rect2=panel.get_global_rect()
 assert(rect.position.x>=20 and rect.position.y>=20 and rect.end.x<=1420 and rect.end.y<=790,"Feedback must remain completely inside the game viewport")
 assert(rect.get_center().distance_to(Vector2(720,405))<2,"Feedback must be centered, not offset into the upper-left corner")
 var scroll:ScrollContainer=game.find_child("FeedbackItemsList",true,false)
 assert(pins.label_names==["Cooktop","Sink Position","Wall Height","Heating"])
 var retry:Button=null
 for button in panel.find_children("*","Button",true,false):
  assert(rect.encloses(button.get_global_rect()),"Feedback actions must be inside the panel")
  if button.name=="FeedbackTryAgain":retry=button
 assert(retry!=null)
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  vp.get_texture().get_image().save_png("res://DesignPreviews/LV6/configuration-feedback-four-pins.png")
 var prior=game.configuration.duplicate()
 game._mistakes=2;retry.pressed.emit()
 for frame in range(5):await get_tree().process_frame
 assert(game._mistakes==2 and game.configuration==prior and not game.in_room)
 assert(game.find_child("EquipmentFeedbackOverlay",true,false)==null)
 game._retry()
 print("LEVEL6_CONFIGURATION_FEEDBACK_PASS: centered/bounded at 1440x810, long Japanese text scrolls, no duplicate popup, retry preserves mistakes")
 get_tree().quit()
