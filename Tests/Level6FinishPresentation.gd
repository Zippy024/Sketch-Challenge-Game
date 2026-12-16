extends Node
const Model=preload("res://Levels/Level6/KitchenModel.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
const Geometry=preload("res://Levels/Level6/LayoutGeometry.gd")
func _ready() -> void:run.call_deferred()
func run() -> void:
 var config:Dictionary={}
 for field in Mission.FIELDS:config[field[0]]=field[3]
 config.layout=1;config.details=0;config.b=2
 var viewport:=SubViewport.new();viewport.size=Vector2i(1000,760);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(viewport)
 var model:=Model.new();model.configuration=config;model.choices.assign(Mission.ITEMS);model.choices[2]="rh005";model.choices[4]="dg0001";viewport.add_child(model);model.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for frame in range(5):await get_tree().process_frame
 var material:Material=null
 for run in model._groups[0].get_children():
  for mesh in run.find_children("*","MeshInstance3D",true,false):
   assert(mesh.material_override is ShaderMaterial)
   assert(mesh.material_override.shader.resource_path=="res://Levels/Level6/CounterFinish.gdshader")
   if material==null:material=mesh.material_override
   else:assert(material==mesh.material_override,"All L-counter pieces share one material instance")
 var body:MeshInstance3D=model._groups[2].get_node("BootHoodSlopingBody")
 var bounds:AABB=body.get_aabb()
 assert(absf(bounds.size.y-.38)<.001,"Boot body must use catalog slope without an invented vertical lower box")
 if DisplayServer.get_name()!="headless":
  for kind in [0,1]:
   var stove:Vector2=Geometry.fixture_point(model.specification,"stove")
   var target:=Vector3(-.8,model.specification.height,.32) if kind==0 else Vector3(stove.x,model.specification.height+1.05,stove.y)
   model.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;model.camera.size=1.85 if kind==0 else 1.25
   model.camera.look_at_from_position(target+(Vector3(2,2.8,3) if kind==0 else Vector3(3,.15,2)),target,Vector3.UP)
   model.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
   for frame in range(5):await get_tree().process_frame
   await RenderingServer.frame_post_draw
   viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/counter-continuous.png" if kind==0 else "res://DesignPreviews/LV6/boot-catalog-profile.png")
 if DisplayServer.get_name()!="headless":
  model.hide()
  var drawing:=preload("res://Levels/Level6/TechnicalDrawing.gd").new()
  var ceiling:=config.duplicate();ceiling.layout=0;ceiling.details=3;ceiling.b=0
  drawing.configuration=ceiling;drawing.choices.assign(Mission.ITEMS);drawing.choices[2]="rh003"
  viewport.add_child(drawing);drawing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  for frame in range(5):await get_tree().process_frame
  await RenderingServer.frame_post_draw
  viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/hood-750-dimensions.png")
 print("LEVEL6_FINISH_PRESENTATION_PASS: shared world-space countertop material, original boot slope")
 get_tree().quit()
