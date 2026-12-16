extends Node
const Model=preload("res://Levels/Level6/KitchenModel.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
const Geometry=preload("res://Levels/Level6/LayoutGeometry.gd")
func _ready() -> void:run.call_deferred()
func top_hit(model:Control,point:Vector2) -> Node:
 var best:float=-INF;var result:Node=null
 for mesh in model.scene.find_children("*","MeshInstance3D",true,false):
  if not mesh.is_visible_in_tree() or mesh.mesh==null:continue
  var bounds:AABB=mesh.global_transform*mesh.get_aabb()
  if point.x<bounds.position.x or point.x>bounds.end.x or point.y<bounds.position.z or point.y>bounds.end.z:continue
  var faces:PackedVector3Array=mesh.mesh.get_faces()
  for i in range(0,faces.size(),3):
   var a:Vector3=mesh.global_transform*faces[i];var b:Vector3=mesh.global_transform*faces[i+1];var c:Vector3=mesh.global_transform*faces[i+2]
   var denominator:float=(b.z-c.z)*(a.x-c.x)+(c.x-b.x)*(a.z-c.z)
   if absf(denominator)<.0000001:continue
   var u:float=((b.z-c.z)*(point.x-c.x)+(c.x-b.x)*(point.y-c.z))/denominator
   var v:float=((c.z-a.z)*(point.x-c.x)+(a.x-c.x)*(point.y-c.z))/denominator
   if u<-.00001 or v<-.00001 or u+v>1.00001:continue
   var y:float=u*a.y+v*b.y+(1-u-v)*c.y
   if y>best:best=y;result=mesh
 return result
func run() -> void:
 var baseline:Dictionary={}
 for field in Mission.FIELDS:baseline[field[0]]=field[3]
 for variant in range(6):
  var values:=baseline.duplicate()
  # Cover wall-backed and freestanding rear-storage sink units.
  if variant%2==1:values.layout=4;values.details=6;values.plan=0
  var viewport:=SubViewport.new();viewport.size=Vector2i(900,680);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(viewport)
  var model:=Model.new();model.configuration=values;model.choices.assign(Mission.ITEMS);model.choices[0]="sk00%d"%(variant+1);viewport.add_child(model);model.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  for frame in range(3):await get_tree().process_frame
  var spec:Dictionary=model.specification;var center:Vector2=Geometry.fixture_point(spec,"sink")
  for offset in [-.12,0.0,.12]:
   var point:=Vector2(center.x+offset,center.y+.10)
   var hit:Node=top_hit(model,point)
   assert(hit!=null and model._groups[4].is_ancestor_of(hit),"Sink %d: the bowl must be visible from above; occluder: %s"%[variant,str(hit)])
  if DisplayServer.get_name()!="headless":
   var target:=Vector3(center.x,spec.height-.06,center.y)
   model.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;model.camera.size=.74;model.camera.look_at_from_position(target+Vector3(.05,2.4,1.0),target,Vector3.UP);model.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
   for frame in range(4):await get_tree().process_frame
   await RenderingServer.frame_post_draw
   viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/sink-clear-%d.png"%(variant+1))
  viewport.queue_free();await get_tree().process_frame
 print("LEVEL6_SINK_PASS: six basins, actual vertical visibility checks, wall-backed and rear-storage cabinets")
 get_tree().quit()
