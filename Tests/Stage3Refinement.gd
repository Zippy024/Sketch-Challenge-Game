extends SceneTree
const P=preload("res://GameProgress.gd")
func _initialize() -> void:call_deferred("run")
func run() -> void:
 root.size=Vector2i(1440,810)
 for lang in ["en","mm","jp"]:
  if current_scene and current_scene.has_method("_suspend_session_save"):current_scene._suspend_session_save()
  P.reset_progress();P.set_language(lang);P.open_stage(3);P.save_kitchen_step(2)
  change_scene_to_file("res://stage_3.tscn");await create_timer(.5).timeout
  var game=current_scene
  var plan=game.find_child("Stage3ReferencePlan",true,false)
  var checklist=game.find_child("Stage3PartChecklist",true,false)
  assert(plan.size.y>=200,"Reference too small: %s %s"%[lang,plan.size])
  assert(checklist.size.y<=64,"Checklist too tall: %s %s"%[lang,checklist.size])
  for i in range(8):
   var button=game.find_child("Stage3PartProgress%d"%(i+1),true,false)
   assert(button.size.y>=30 and button.size.y<=33 and checklist.get_global_rect().encloses(button.get_global_rect()))
   assert(button.mouse_default_cursor_shape==Control.CURSOR_POINTING_HAND and button.icon!=null)
   assert(button.icon_alignment==HORIZONTAL_ALIGNMENT_RIGHT and button.get_theme_font_size("font_size")>=10)
   var normal: StyleBoxFlat=button.get_theme_stylebox("normal")
   var hover: StyleBoxFlat=button.get_theme_stylebox("hover")
   var pressed: StyleBoxFlat=button.get_theme_stylebox("pressed")
   assert(normal.shadow_size==0 and normal.border_width_bottom==2)
   assert(normal.bg_color!=hover.bg_color and hover.bg_color!=pressed.bg_color)
  for i in range(3):
   var caption=game.find_child("Stage3SectionCaption%d"%i,true,false)
   var parent=caption.get_parent()
   assert(caption.get_theme_font_size("font_size")>=14)
   assert(caption.vertical_alignment==VERTICAL_ALIGNMENT_CENTER and caption.horizontal_alignment==HORIZONTAL_ALIGNMENT_CENTER)
   assert(parent.get_global_rect().encloses(caption.get_global_rect()))
  for label in game.find_children("*","Label",true,false):
   assert(not label.text.begins_with("Section ") and not label.text.begins_with("Choose once."))
  print("REFINED_STAGE3 ",lang," reference=",plan.size," checklist=",checklist.size)
 var warm=root.get_node("StageWarmup")
 warm.request(P.scene_for_stage(1))
 var scene: PackedScene=await warm.obtain(P.scene_for_stage(1))
 assert(scene!=null and warm.scenes.has(P.scene_for_stage(1)))
 assert(await warm.obtain(P.scene_for_stage(1))==scene)
 print("STAGE3_REFINEMENT_OK: larger references, compact checklists, centered readable phase labels and cached scene loads")
 quit()
