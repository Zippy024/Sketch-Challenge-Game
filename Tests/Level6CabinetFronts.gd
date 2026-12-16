extends Node
const Model=preload("res://Levels/Level6/KitchenModel.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
const Drawing=preload("res://Levels/Level6/TechnicalDrawing.gd")
const UI=preload("res://KitchenUI.gd")
func _ready() -> void:run.call_deferred()
func run() -> void:
 for mirrored in [false,true]:
  var vp:=SubViewport.new();vp.size=Vector2i(1600,900);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
  var page:=ColorRect.new();page.color=Color("f4f9fc");page.size=Vector2(1600,900);vp.add_child(page)
  var title:=UI.label("L-TYPE / CABINET FRONTS + HANDLE POSITIONS",26,true);title.position=Vector2(28,16);title.size=Vector2(1500,42);page.add_child(title)
  var values:=Mission.defaults();values.a=2;values.b=3;values.upper=2;values.sink=0 if mirrored else 1;values.heating=1;values.width=0
  var model:=Model.new();model.configuration=values;model.choices.assign(Mission.ITEMS);model.choices[7]="wh0001";model.choices[4]="wh0001";model.choices[0]="sk001";model.choices[1]="mf001";model.choices[3]="gs0002";model.position=Vector2(20,80);model.size=Vector2(1040,730);page.add_child(model)
  var drawing:=Drawing.new();drawing.configuration=values;drawing.choices.assign(model.choices);drawing.position=Vector2(1080,80);drawing.size=Vector2(500,730);page.add_child(drawing)
  for frame in range(8):await get_tree().process_frame
  var sink_bays:Array=[]
  for unit in model.run_nodes[0].get_children():
   if unit.get_meta("sink_bay",false):
    assert(unit.get_meta("utility_width_mm",0)==300)
    assert(unit.has_node("Drawer_11") and unit.has_node("Drawer_12"))
    assert(unit.get_node("Drawer_10").has_node("IntegratedStockerGrip"))
    sink_bays.append(unit)
   if unit.has_meta("corner_mm"):
    assert(unit.has_node("CornerAccessDoor"))
    assert(not unit.has_node("Drawer_1"),"Blind corner access is a door, not a full-depth drawer")
  assert(sink_bays.size()==1)
  var target:=Vector3(0,1.15,.48)
  model.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;model.camera.size=3.15
  model.camera.look_at_from_position(target+Vector3(-3.0 if mirrored else 3.0,1.0,5.0),target,Vector3.UP)
  model.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  for frame in range(8):await get_tree().process_frame
  if DisplayServer.get_name()!="headless":
   await RenderingServer.frame_post_draw
   vp.get_texture().get_image().save_png("res://DesignPreviews/LV6/cabinet-fronts-%s.png"%("left" if mirrored else "right"))
  vp.queue_free();await get_tree().process_frame
 print("LEVEL6_CABINET_FRONTS_PASS: mirrored corner access doors, 300 mm utility stacks, shared 2D frontage")
 get_tree().quit()
