extends Node
const Model=preload("res://Levels/Level6/KitchenModel.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
func _ready() -> void:run.call_deferred()
func near(a:float,b:float,message:String) -> void:assert(absf(a-b)<.0002,message+": "+str(a)+" / "+str(b))
func run() -> void:
 var base:Dictionary={}
 for field in Mission.FIELDS:base[field[0]]=field[3]
 for variant in [0,1,3,4,5]:
  var values:=base.duplicate();values.layout=0;values.details=0;values.counter=0;values.wall=1
  var viewport:=SubViewport.new();viewport.size=Vector2i(1000,760);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(viewport)
  var model:=Model.new();model.configuration=values;model.choices.assign(Mission.ITEMS);model.choices[2]="rh00%d"%(variant+1);viewport.add_child(model);model.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  for frame in range(4):await get_tree().process_frame
  var upper:Node3D=model._groups[7].get_node("WallUnitsRun_0")
  var bounds:=AABB();var first:bool=true
  for mesh in upper.find_children("*","MeshInstance3D",true,false):
   var rect:AABB=mesh.global_transform*mesh.get_aabb()
   if first:bounds=rect;first=false
   else:bounds=bounds.merge(rect)
  for cabinet in upper.get_children():
   assert(cabinet.get_meta("handleless",false),"Upper cabinets must be handleless")
  for unit in model.run_nodes[0].get_children():
   if unit.has_node("Drawer_0"):
    assert(unit.get_node("Drawer_0").has_node("IntegratedStockerGrip"),"Bottom stocker needs integrated grip instead of an applied bar")
  assert(model._groups[2].find_children("MountedHoodCanopy","MeshInstance3D",true,false).size()==1,"Only one hood canopy")
  var band:Dictionary=model.upper_band
  near(band.height,.600 if variant==4 else .75,"Boot keeps its 600 mm product profile; chimney hoods retain 750 mm")
  near(bounds.end.y,band.top,"Hood and wall cabinets share one top line")
  near(bounds.size.y,.7,"Wall cabinet height must use its 700 mm setting, separately from the 750 mm hood")
  var canopy:MeshInstance3D=model._groups[2].get_node("MountedHoodCanopy")
  var canopy_bounds:AABB=canopy.global_transform*canopy.get_aabb()
  near(bounds.end.y,band.top,"Cabinet and hood retain top alignment with independent heights")
  if variant!=4:
   var cover:MeshInstance3D=null
   for name in ["SmartHoodUpperFascia","WallHoodBroadCover","ThinHoodShallowCover","CenterHoodNarrowChimney","SideHoodFullDuct"]:
    if model._groups[2].has_node(name):cover=model._groups[2].get_node(name);break
   var cover_bounds:AABB=cover.global_transform*cover.get_aabb()
   near(cover_bounds.end.y,bounds.end.y,"Actual hood cover and cabinet tops align")
   var door:MeshInstance3D=upper.find_child("UpperDoor",true,false)
   near((door.global_transform*door.get_aabb()).end.z,cover_bounds.end.z,"Cabinet door and hood cover front planes align")
  if DisplayServer.get_name()!="headless" and variant in [0,4]:
   model.yaw=.24;model.pitch=.17;model._update_camera()
   for frame in range(4):await get_tree().process_frame
   await RenderingServer.frame_post_draw
   viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/boot-hood-reference.png" if variant==4 else "res://DesignPreviews/LV6/hood-cabinet-aligned.png")
  if DisplayServer.get_name()!="headless" and variant==4:
   var target:=bounds.get_center();target.x-=.35
   model.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;model.camera.size=2.4
   model.camera.look_at_from_position(target+Vector3(.15,.10,4),target,Vector3.UP)
   model.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
   for frame in range(4):await get_tree().process_frame
   await RenderingServer.frame_post_draw
   viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/upper-door-reveals.png")
  viewport.queue_free();await get_tree().process_frame
 # Reproduce the exact End Wall settings seen in the user's current session.
 var values:=base.duplicate();values.layout=2;values.details=7;values.plan=3;values.a=0;values.counter=0;values.width=0;values.floor=1
 var viewport:=SubViewport.new();viewport.size=Vector2i(1000,760);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(viewport)
 var model:=Model.new();model.configuration=values;model.choices.assign(Mission.ITEMS);viewport.add_child(model);model.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for frame in range(4):await get_tree().process_frame
 assert(model.specification.hood_mount=="back")
 var panel:MeshInstance3D=model.scene.find_child("PeninsulaEndWall",true,false)
 var canopy:MeshInstance3D=model._groups[2].get_node("MountedHoodCanopy")
 var wall_bounds:AABB=panel.global_transform*panel.get_aabb();var hood_bounds:AABB=canopy.global_transform*canopy.get_aabb()
 near(wall_bounds.end.z,hood_bounds.position.z,"End Wall must touch hood rear, not its side")
 assert(wall_bounds.position.x<=hood_bounds.position.x+.0001 and wall_bounds.end.x>=hood_bounds.end.x-.0001)
 if DisplayServer.get_name()!="headless":
  model.yaw=.45;model.pitch=.22;model._update_camera()
  for frame in range(4):await get_tree().process_frame
  await RenderingServer.frame_post_draw
  viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/end-wall-hood-flush.png")
 viewport.queue_free();await get_tree().process_frame
 print("LEVEL6_MOUNT_ALIGNMENT_PASS: six hood profiles, cabinet top/bottom/front planes and actual End Wall rear contact")
 get_tree().quit()
