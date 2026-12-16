extends Node
const Model=preload("res://Levels/Level6/KitchenModel.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
const Catalog=preload("res://Levels/Level4/EquipmentCatalog.gd")
const Art=preload("res://Levels/Level4/EquipmentPreview.gd")
const UI=preload("res://KitchenUI.gd")
func _ready() -> void:run.call_deferred()
func run() -> void:
 var checked:int=0
 var sheet:=Image.create(1100,8*320,false,Image.FORMAT_RGBA8);sheet.fill(Color.WHITE)
 for variant in range(8):
  for mirrored in [false,true]:
   for narrow in [false,true]:
    var values:=Mission.defaults();values.sink=0 if mirrored else 1;values.a=7 if narrow else 1
    var vp:=SubViewport.new();vp.size=Vector2i(1100,320);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
    var background:=ColorRect.new();background.color=Color("f4f9fc");background.size=Vector2(1100,320);vp.add_child(background)
    var model:=Model.new();model.configuration=values;model.choices.assign(Mission.ITEMS);model.choices[5]=Catalog.CATEGORIES[5].options[variant][0];model.position=Vector2(400,35);model.size=Vector2(680,280);vp.add_child(model)
    for frame in range(4):await get_tree().process_frame
    var focus:Node3D=null
    for mount in model._groups[1].find_children("DrawerHandleMount*","Node3D",true,false):
     var face:MeshInstance3D=model.get_node(mount.get_meta("drawer_face_path"))
     var face_bounds:AABB=face.get_aabb()
     for mesh in mount.find_children("*","MeshInstance3D",true,false):
      var relative:Transform3D=face.global_transform.affine_inverse()*mesh.global_transform
      var bounds:AABB=relative*mesh.get_aabb()
      assert(bounds.position.x>=face_bounds.position.x-.002 and bounds.end.x<=face_bounds.end.x+.002,"Handle must fit inside its own drawer frontage, including narrow L-corner drawers")
      assert(bounds.position.y>=face_bounds.position.y-.002 and bounds.end.y<=face_bounds.end.y+.002,"Handle must stay vertically on its drawer")
     if focus==null:focus=mount
     checked+=1
    for cabinet in model._groups[7].find_children("UpperCabinet_*","Node3D",true,false):assert(cabinet.get_meta("handleless",false))
    for run in model.run_nodes:
     for unit in run.get_children():
      if unit.has_meta("corner_mm"):
       assert(unit.get_meta("drawer_width_mm")==roundi(float(unit.get_meta("width_mm"))-float(unit.get_meta("corner_mm"))))
      if unit.get_meta("dishwasher_bay",false):assert(unit.get_node("Drawer_0").has_node("IntegratedStockerGrip"))
    if not mirrored and not narrow and DisplayServer.get_name()!="headless":
     var art:=TextureRect.new();art.texture=Art.product_texture(5,variant);art.position=Vector2(10,40);art.size=Vector2(370,260);art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;vp.add_child(art)
     var title:=UI.label(str(model.choices[5])+" / selected handle and installed drawer handle",18,true);title.size=Vector2(1080,32);title.position=Vector2(10,2);vp.add_child(title)
     var face:MeshInstance3D=model.get_node(focus.get_meta("drawer_face_path"));var bounds:AABB=face.global_transform*face.get_aabb();var center:Vector3=bounds.get_center();center.y=bounds.end.y-.04
     model.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;model.camera.size=.5;model.camera.look_at_from_position(center+Vector3(.15,.06,2),center,Vector3.UP);model.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
     for frame in range(5):await get_tree().process_frame
     await RenderingServer.frame_post_draw
     var row:=vp.get_texture().get_image();row.convert(Image.FORMAT_RGBA8);sheet.blit_rect(row,Rect2i(0,0,1100,320),Vector2i(0,variant*320))
    vp.queue_free();await get_tree().process_frame
 if DisplayServer.get_name()!="headless":sheet.save_png("res://DesignPreviews/LV6/audit-handles.png")
 print("LEVEL6_HANDLES_DRAWERS_PASS: %d handle mounts inside drawer fronts, eight styles, mirrored/narrow L corners, handleless upper units and dishwasher stockers"%checked)
 get_tree().quit()
