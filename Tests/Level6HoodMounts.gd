extends Node
const Model=preload("res://Levels/Level6/KitchenModel.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
const Compatibility=preload("res://Levels/Level6/HoodCompatibility.gd")
func _ready() -> void:run.call_deferred()
func run() -> void:
 var base:Dictionary={}
 for field in Mission.FIELDS:base[field[0]]=field[3]
 var installed:int=0;var blocked:int=0
 for detail in [1,2,3]:
  for variant in range(6):
   var config:=base.duplicate();config.layout=0;config.details=detail
   var viewport:=SubViewport.new();viewport.size=Vector2i(1000,760);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(viewport)
   var model:=Model.new();model.configuration=config;model.choices.assign(Mission.ITEMS);model.choices[2]="rh00%d"%(variant+1);viewport.add_child(model);model.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
   for frame in range(3):await get_tree().process_frame
   assert(model.scene.find_child("SideWallHoodEnclosure",true,false)==null,"No fabricated side enclosure")
   assert(model.scene.find_child("SideWallHoodDuct",true,false)==null,"No fabricated side duct")
   var allowed:bool=Compatibility.allowed(config,model.choices[2])
   var canopy:Node=model._groups[2].get_node_or_null("MountedHoodCanopy")
   if allowed:
    installed+=1;assert(canopy!=null,"Compatible hood must be installed")
    if model.specification.hood_mount=="ceiling":
     var canopy_bounds:AABB=canopy.global_transform*canopy.get_aabb()
     assert(absf(model.specification.wall-canopy_bounds.position.y-.75)<.001,"Ceiling hood overall height must be exactly 750 mm")
   else:
    blocked+=1;assert(canopy==null,"Incompatible hood must have no 3D geometry")
    assert(model.scene.find_child("CeilingHoodDuct",true,false)==null,"Never synthesize a duct to force an incompatible product to fit")
    var result:Dictionary=Mission.evaluate(config,model.choices)
    assert(2 in result.mismatches,"Incompatible hood must never grade as valid")
   if allowed and DisplayServer.get_name()!="headless" and detail==1 and variant in [2,4]:
    var rect:AABB=canopy.global_transform*canopy.get_aabb()
    var target:=rect.get_center()+Vector3(0,.30,0)
    model.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;model.camera.size=1.6
    model.camera.look_at_from_position(target+Vector3(1,.18,3),target,Vector3.UP)
    model.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    for frame in range(5):await get_tree().process_frame
    await RenderingServer.frame_post_draw
    viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/real-ceiling-mount.png" if variant==2 else "res://DesignPreviews/LV6/real-rear-wall-mount.png")
   viewport.queue_free();await get_tree().process_frame
 assert(installed==6 and blocked==12)
 print("LEVEL6_HOOD_COMPATIBILITY_PASS: 6 permitted / 12 blocked, no fabricated mounting geometry")
 get_tree().quit()
