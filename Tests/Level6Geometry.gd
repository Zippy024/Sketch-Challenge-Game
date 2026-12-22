extends Node
const Geometry=preload("res://Levels/Level6/LayoutGeometry.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
const Model=preload("res://Levels/Level6/KitchenModel.gd")
const Drawing=preload("res://Levels/Level6/TechnicalDrawing.gd")
func _ready() -> void:run.call_deferred()
func run() -> void:
 DirAccess.make_dir_recursive_absolute("res://DesignPreviews/LV6")
 var baseline:Dictionary={}
 for field in Mission.FIELDS:baseline[field[0]]=field[3]
 var source_options=preload("res://Levels/Level6/SourceOptions.gd")
 for kind in range(5):
  assert(source_options.details(kind).size()==[6,3,3,3,2][kind])
  for option in source_options.details(kind):assert(ResourceLoader.exists(source_options.ROOT+option[2]+".png"))
 assert(source_options.plans(baseline)==[[3,"Not applicable",""]])
 var signatures:Array[String]=[]
 for kind in range(5):
  var values:=baseline.duplicate();values.layout=kind;values.sink=1;values.counter=2;values.wall=2;values.width=2
  var source=preload("res://Levels/Level6/SourceOptions.gd")
  var rules=preload("res://Levels/Level6/ConfiguratorRules.gd")
  values.details=7 if kind==2 else int(source.details(kind)[0][0]);values.plan=int(source.plans(values)[0][0])
  for key in ["depth","a","b","upper"]:values[key]=rules.choices(key,values).filter(func(id):return key!="a" or id!=26)[-1]
  values.width=rules.choices("width",values)[-1]
  var spec:=Geometry.describe(values)
  assert(Mission.complete(values))
  assert(spec.a==float(rules.A_MM[values.a])/1000.0 and spec.depth==float(rules.DEPTH_MM[values.depth])/1000.0)
  assert(spec.height==.9 and spec.wall==2.5 and spec.appliance==float([600,750,900][values.width])/1000.0)
  assert(spec.runs.size()==(2 if kind in [1,3] else 1))
  signatures.append(str(spec.runs)+str(spec.layout))
  var viewport:=SubViewport.new();viewport.size=Vector2i(1000,760);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(viewport)
  var model:=Model.new();model.configuration=values;model.choices.assign(Mission.ITEMS);viewport.add_child(model);model.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  model.yaw=.68 if kind in [1,3] else .22;model.pitch=.33 if kind in [1,3] else .16;model._update_camera()
  for frame in range(9):await get_tree().process_frame
  var toe:MeshInstance3D=model.run_nodes[0].get_child(0)
  assert(absf(toe.get_aabb().size.x-spec.a)<.001,"Actual cabinet length did not follow A")
  var counter:Node3D=model._groups[0].get_node("WorktopRun_0")
  var bounds:=AABB();var first:bool=true
  for slab in counter.get_children():
   var slab_bounds:AABB=slab.get_aabb();slab_bounds.position+=slab.position
   if first:bounds=slab_bounds;first=false
   else:bounds=bounds.merge(slab_bounds)
  assert(absf(bounds.size.x-spec.a)<.001 and absf(bounds.size.z-spec.depth)<.001,"Worktop meshes must follow A and depth: layout=%d expected=%s actual=%s"%[kind,Vector2(spec.a,spec.depth),bounds.size])
  assert(absf(bounds.end.y-spec.height)<.001,"Worktop surface must follow counter height")
  var sink_point:Vector2=Geometry.fixture_point(spec,"sink")
  var actual_sink:Vector3=model._groups[4].to_global(Vector3(.75,.876,0))
  assert(Vector2(actual_sink.x,actual_sink.z).distance_to(sink_point)<.001)
  var stove_point:Vector2=Geometry.fixture_point(spec,"stove")
  var actual_stove:Vector3=model._groups[6].to_global(Vector3(Model.COOKTOP_CENTER_X,.888,0))
  assert(Vector2(actual_stove.x,actual_stove.z).distance_to(stove_point)<.001,"Cooktop belongs on the configured run")
  assert(model._groups[6].scale==Vector3.ONE)
  var cooktop:MeshInstance3D=model._groups[6].get_node("CooktopPlate")
  var cooktop_bounds:AABB=cooktop.transform*cooktop.get_aabb()
  assert(absf(cooktop_bounds.size.x-(spec.appliance-.016))<.001)
  assert((model.scene.find_child("FixedGrillModule",true,false)==null)==(values.width==2),"Wide appliances must not keep the regular grill fascia")
  assert(not model.scene.find_children("Dishwasher450","MeshInstance3D",true,false).is_empty())
  if DisplayServer.get_name()!="headless":
   await RenderingServer.frame_post_draw
   viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/linked-3d-%d.png"%kind)
  viewport.remove_child(model);model.queue_free()
  var drawing:=Drawing.new();drawing.configuration=values;drawing.choices.assign(Mission.ITEMS);viewport.add_child(drawing);drawing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  for frame in range(4):await get_tree().process_frame
  assert(drawing.specification==spec,"Drawing and room must share the same dimensions")
  if DisplayServer.get_name()!="headless":
   await RenderingServer.frame_post_draw
   viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/linked-drawing-%d.png"%kind)
  viewport.queue_free();await get_tree().process_frame
 assert(signatures.size()==5 and signatures[0]!=signatures[1] and signatures[1]!=signatures[3])
 for kind in range(5):
  for length in range(4):
   var fixed:=baseline.duplicate();fixed.layout=kind;fixed.a=length
   var room:Dictionary=Geometry.describe(fixed)
   assert((room.room_maximum-room.room_minimum).is_equal_approx(Vector2(6,4)),"Floor footprint must stay fixed across kitchen type and length")
 var too_short:=baseline.duplicate();too_short.layout=1;too_short.b=1;too_short.depth=2;too_short.width=2
 assert(not Mission.complete(too_short) and not Mission.fit_message(too_short).is_empty())
 var left:=baseline.duplicate();left.sink=0
 assert(Geometry.fixture_point(Geometry.describe(left),"sink").x<0)
 var no_dw:=baseline.duplicate();no_dw.dishwasher=1
 assert(not Geometry.describe(no_dw).dishwasher)
 print("LEVEL6_GEOMETRY_PASS: five layouts, real mesh dimensions, fixture placement, shared drawing dimensions and fit validation")
 get_tree().quit()
