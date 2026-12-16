extends Node
const Geometry=preload("res://Levels/Level6/LayoutGeometry.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
const Sources=preload("res://Levels/Level6/SourceOptions.gd")
const Model=preload("res://Levels/Level6/KitchenModel.gd")
func _ready() -> void:run.call_deferred()
func close(a:float,b:float,message:String) -> void:assert(absf(a-b)<.0001,message+": "+str(a)+" / "+str(b))
func run() -> void:
 var base:Dictionary={}
 for field in Mission.FIELDS:base[field[0]]=field[3]
 var checked:int=0
 for kind in range(5):
  for option in Sources.details(kind):
   var values:=base.duplicate();values.layout=kind;values.details=option[0];values.b=2 if kind in [1,3] else 0;values.depth=checked%3;values.counter=checked%3;values.width=checked%3
   values.a=0 if checked%2==0 else 3
   values.wall=(checked+1)%3
   values.plan=int(Sources.plans(values)[0][0]);values.sink=checked%2
   var spec:=Geometry.describe(values)
   for index in range(spec.runs.size()):
    var run:Dictionary=spec.runs[index]
    for corner in Geometry.footprint(spec,index):
     assert(corner.x>=spec.room_minimum.x-.0001 and corner.x<=spec.room_maximum.x+.0001)
     assert(corner.y>=spec.room_minimum.y-.0001 and corner.y<=spec.room_maximum.y+.0001)
    if run.back_wall:
     var rear:Vector2=Geometry.point_on(run,Vector2(0,-spec.depth*.5))
     var nearest:float=minf(minf(absf(rear.x-spec.room_minimum.x),absf(rear.x-spec.room_maximum.x)),minf(absf(rear.y-spec.room_minimum.y),absf(rear.y-spec.room_maximum.y)))
     close(nearest,0,"Wall-mounted run must actually meet a room wall")
    if int(run.end_wall)!=0:
     var endpoint:Vector2=Geometry.point_on(run,Vector2(run.end_wall*run.length*.5,0))
     close(endpoint.x,spec.room_minimum.x if run.end_wall<0 else spec.room_maximum.x,"Peninsula end must meet side wall")
   var stove_run:Dictionary=spec.runs[spec.stove.run]
   var bay:int=int(stove_run.stove_module)
   assert(bay==0 or bay==stove_run.modules.size()-1,"Cooker belongs in an end bay, not on the central divider")
   var expected_x:float=-stove_run.length*.5
   for i in range(bay):expected_x+=float(stove_run.modules[i])
   expected_x+=float(stove_run.modules[bay])*.5
   close(spec.stove.offset,expected_x,"Cooktop and grill must be centred on one appliance bay")
   var viewport:=SubViewport.new();viewport.size=Vector2i(900,700);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(viewport)
   var model:=Model.new();model.configuration=values;model.choices.assign(Mission.ITEMS);viewport.add_child(model);model.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
   model.yaw=PI*.5 if kind==3 else (.65 if kind==1 else .30);model.pitch=.38;model._update_camera()
   for frame in range(4):await get_tree().process_frame
   close(model.room_bounds.position.x,spec.room_minimum.x,"Room wall x")
   close(model.room_bounds.position.z,spec.room_minimum.y,"Room wall z")
   for index in range(spec.runs.size()):
    var run:Dictionary=spec.runs[index]
    var counter:Node3D=model._groups[0].get_node("WorktopRun_%d"%index)
    var bounds:=AABB();var first:bool=true
    for mesh in counter.get_children():
     var world_bounds:AABB=mesh.global_transform*mesh.get_aabb()
     if first:bounds=world_bounds;first=false
     else:bounds=bounds.merge(world_bounds)
    if run.back_wall:
     var normal:=Vector2(sin(float(run.angle)),cos(float(run.angle)))
     if normal.y>.5:close(bounds.position.z,spec.room_minimum.y,"Actual worktop rear touches back wall")
     elif normal.y<-.5:close(bounds.end.z,spec.room_maximum.y,"Actual opposing worktop touches wall")
     elif normal.x>.5:close(bounds.position.x,spec.room_minimum.x,"Actual L return touches side wall")
    if int(run.end_wall)!=0:
     close(bounds.position.x if run.end_wall<0 else bounds.end.x,spec.room_minimum.x if run.end_wall<0 else spec.room_maximum.x,"Actual peninsula worktop end touches wall")
   if model.specification.hood_mount=="ceiling" and preload("res://Levels/Level6/HoodCompatibility.gd").allowed(model.configuration,model.choices[2]):
    var duct:MeshInstance3D=model.scene.find_child("CeilingHoodDuct",true,false)
    var duct_bounds:AABB=duct.global_transform*duct.get_aabb()
    close(duct_bounds.end.y,spec.wall,"Duct must reach actual ceiling")
    close(duct_bounds.position.y,spec.height+.8+(.40 if model._variant(2)==4 else 0.0),"Duct meets retained hood housing without a gap")
   if spec.hood_mount!="none":
    for mesh in model._groups[2].find_children("*","MeshInstance3D",true,false):
     if mesh.is_visible_in_tree():
      var hood_bounds:AABB=mesh.global_transform*mesh.get_aabb()
      assert(hood_bounds.end.y<=spec.wall+.002,"Installed hood must not penetrate the ceiling")
   close(model._groups[6].scale.x,1.0,"Burners must not be stretched")
   for mesh in model._groups[6].get_children():
    if mesh is MeshInstance3D and mesh.mesh is TorusMesh:close(mesh.get_aabb().size.x,mesh.get_aabb().size.z,"Burners must remain circular")
   var grill:MeshInstance3D=model.scene.find_child("FixedGrillFront",true,false)
   if int(values.width)==2:assert(grill==null,"Wide appliances do not have the regular grill fascia")
   else:
    assert(grill!=null)
    close(grill.get_aabb().size.x,spec.appliance-.025,"Actual fascia width follows equipment width")
    var unit:Node3D=model.run_nodes[spec.stove.run].get_node("BaseUnit_%d_%d"%[spec.stove.run,bay])
    var source_center:Vector3=grill.global_transform*Vector3.ZERO
    var local_center:Vector3=model.run_nodes[spec.stove.run].to_local(source_center)
    close(local_center.x,spec.stove.offset,"Fascia must align with appliance bay")
    for drawer in unit.find_children("DrawerFront","MeshInstance3D",true,false):
     var top:float=drawer.position.y+drawer.get_aabb().size.y*.5
     assert(top<=spec.height-.225+.001,"No drawer front or pull may cross grill/control opening")
   if not spec.floor_visible:
    for node in model.run_nodes:assert(not node.visible)
    assert(not model._groups[7].find_children("WallUnitsRun_*","Node3D",true,false).is_empty())
   if DisplayServer.get_name()!="headless" and int(option[0]) in [1,0,9,10,11,6,7]:
    await RenderingServer.frame_post_draw
    viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/installation-%d-%d.png"%[kind,int(option[0])])
    if kind==0 and int(option[0])==1:
     var center:Vector2=Geometry.fixture_point(spec,"stove")
     var target:=Vector3(center.x,spec.height*.57,center.y)
     model.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;model.camera.size=1.30
     model.camera.look_at_from_position(target+Vector3(.8,.6,3),target,Vector3.UP);model.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
     for frame in range(4):await get_tree().process_frame
     await RenderingServer.frame_post_draw
     viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/installation-cooker-bay.png")
   viewport.queue_free();await get_tree().process_frame;checked+=1
 # Dining-side storage really changes the rear face; Table Type keeps a closed plain panel.
 for plan in [0,1,2]:
  var values:=base.duplicate();values.layout=4;values.details=6;values.plan=plan
  var model:=Model.new();model.configuration=values;model.choices.assign(Mission.ITEMS);model.size=Vector2(700,550);add_child(model)
  await get_tree().process_frame
  var doors:Array=model.scene.find_children("DiningSideDoor*","MeshInstance3D",true,false)
  var panels:Array=model.scene.find_children("DiningSidePlainPanel*","MeshInstance3D",true,false)
  assert(doors.is_empty() and not panels.is_empty(),"Package names must not invent rear storage")
  model.queue_free();await get_tree().process_frame
 print("LEVEL6_INSTALLATION_PASS: %d source layouts, exact wall/end contact, end-bay cooker alignment, circular burners, unobstructed controls and rear storage"%checked)
 get_tree().quit()
