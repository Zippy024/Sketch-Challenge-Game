extends SceneTree
const Model=preload("res://Levels/Level4/EquipmentKitchenModel.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
 for code in ["sk001","sk002","sk003","sk004","sk005","sk006"]:
  var model:=Model.new();model.size=Vector2(960,540);model.choices[0]=code
  root.add_child(model);await process_frame
  var sink: Node3D=model._groups[4]
  assert(sink.get_node("RecessedBasinBowl").mesh.get_surface_count()==1)
  if code in ["sk001","sk002","sk006"]:
   var rack: Node3D=sink.get_node("StainlessDrainRack")
   var bounds: AABB=rack.get_meta("basket_bounds")
   assert(is_equal_approx(bounds.get_center().x,.75))
   assert(is_equal_approx(bounds.get_center().z,-.145 if code=="sk006" else -.120))
  else:
   assert(sink.has_node("SK004FlushDrainCover"))
   assert(sink.has_node("SK004MoveRack" if code=="sk004" else "CompositeMoveRack"))
  model.queue_free();await process_frame
 print("APPROVED_BASINS_OK: six live variants, drain-aligned stainless baskets, composite racks; no player saves")
 quit()
