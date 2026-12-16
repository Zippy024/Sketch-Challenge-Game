extends Node
const Model=preload("res://Levels/Level6/KitchenModel.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
const Compatibility=preload("res://Levels/Level6/HoodCompatibility.gd")
const UI=preload("res://KitchenUI.gd")
func _ready() -> void:run.call_deferred()
func run() -> void:
 var installed:int=0;var blocked:int=0
 for mirrored in [false,true]:
  var sheet:=Image.create(1440,6*360,false,Image.FORMAT_RGBA8);sheet.fill(Color("f4f9fc"))
  for variant in range(6):
   var values:=Mission.defaults();values.layout=1;values.sink=0 if mirrored else 1;values.a=2;values.b=3;values.upper=2
   var vp:=SubViewport.new();vp.size=Vector2i(1440,360);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
   var page:=ColorRect.new();page.color=Color("f4f9fc");page.size=Vector2(1440,360);vp.add_child(page)
   var models:Array=[]
   for column in range(3):
    var title:=UI.label("rh00%d / %s"%[variant+1,["FRONT + CABINET","SIDE / WALL CONTACT","REAR / WALL CONTACT"][column]],17,true);title.position=Vector2(column*480+12,6);title.size=Vector2(455,36);page.add_child(title)
    var model:=Model.new();model.configuration=values;model.choices.assign(Mission.ITEMS);model.choices[2]="rh00%d"%(variant+1);model.choices[7]="wh0001";model.position=Vector2(column*480,45);model.size=Vector2(475,305);page.add_child(model);models.append(model)
   for frame in range(6):await get_tree().process_frame
   var first:Control=models[0]
   var allowed:bool=Compatibility.allowed(values,first.choices[2])
   if allowed:
    installed+=1
    var canopy:MeshInstance3D=first._groups[2].get_node("MountedHoodCanopy")
    var run:Node3D=first.run_nodes[1]
    var local_bounds:AABB=(run.global_transform.affine_inverse()*canopy.global_transform)*canopy.get_aabb()
    assert(absf(local_bounds.position.z+first.specification.depth*.5)<.0002,"L hood rear contact rh00%d hand=%s: %.6f / %.6f"%[variant+1,str(mirrored),local_bounds.position.z,-first.specification.depth*.5])
    var hood_bounds:AABB=canopy.global_transform*canopy.get_aabb()
    var target:Vector3=hood_bounds.get_center()+Vector3(0,.28,0)
    var direction:Vector3=run.global_transform.basis.z.normalized()
    var side:Vector3=run.global_transform.basis.x.normalized()
    var poses:Array=[direction*3-side*.9+Vector3.UP*.35,-side*3+direction*.45+Vector3.UP*.32,-direction*3-side*.60+Vector3.UP*.32]
    for column in range(3):
     var model:Control=models[column]
     model.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;model.camera.size=1.65
     model.camera.look_at_from_position(target+poses[column],target,Vector3.UP);model.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    var covers:Array=[]
    for part in first._groups[2].get_children():
     if variant in [0,1,3] and part.name in ["WallHoodBroadCover","ThinHoodShallowCover"]:continue
     if part.name in ["SmartHoodUpperFascia","WallHoodBroadCover","ThinHoodShallowCover","SideHoodFullDuct","BootHoodVentHousing"]:
      var bounds:AABB=part.global_transform*part.get_aabb()
      assert(absf(bounds.end.y-first.upper_band.top)<.0002,"L hood enclosure top must match cabinet installation line")
      covers.append(part)
    assert(not covers.is_empty())
    for pivot in first._groups[7].get_children():
     if not pivot.name.begins_with("WallUnitsRun_"):continue
     for cabinet in pivot.get_children():
      for mesh in cabinet.find_children("*","MeshInstance3D",true,false):
       var bounds:AABB=mesh.global_transform*mesh.get_aabb()
       assert(bounds.end.y<=first.upper_band.top+.0002,"Upper cabinet must not extend above installation line")
       for cover in covers:
        var cover_bounds:AABB=cover.global_transform*cover.get_aabb()
        assert(not bounds.grow(-.001).intersects(cover_bounds.grow(-.001)),"L wall cabinets must not intersect the selected hood enclosure")
       if pivot.name=="WallUnitsRun_1" and mesh.name=="UpperDoor":
        var door_local:AABB=(run.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
        var hood_local:AABB=(run.global_transform.affine_inverse()*covers[0].global_transform)*covers[0].get_aabb()
        assert(absf(door_local.end.z-hood_local.end.z)<.0002,"L cooker-run cabinet doors and selected hood cover fronts must align")
   else:
    blocked+=1
    for column in range(3):
     assert(models[column]._groups[2].get_node_or_null("MountedHoodCanopy")==null)
     var note:=UI.label("CEILING MODEL / BLOCKED\nRear-wall L-Type requires a wall hood.",18,true);note.position=Vector2(column*480+30,130);note.size=Vector2(420,100);page.add_child(note)
   for frame in range(6):await get_tree().process_frame
   if DisplayServer.get_name()!="headless":
    await RenderingServer.frame_post_draw
    var row:=vp.get_texture().get_image();row.convert(Image.FORMAT_RGBA8);sheet.blit_rect(row,Rect2i(0,0,1440,360),Vector2i(0,variant*360))
   vp.queue_free();await get_tree().process_frame
  if DisplayServer.get_name()!="headless":sheet.save_png("res://DesignPreviews/LV6/l-hood-views-%s.png"%("left" if mirrored else "right"))
 assert(installed==10 and blocked==2)
 print("LEVEL6_L_HOOD_VIEWS_PASS: both L hands, 10 wall contacts, cabinet installation lines, 2 ceiling products blocked; front/side/rear native views")
 get_tree().quit()
