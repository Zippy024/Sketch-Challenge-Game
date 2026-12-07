extends SceneTree
const Model=preload("res://Levels/Level4/EquipmentKitchenModel.gd")
const Catalog=preload("res://Levels/Level4/EquipmentCatalog.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
 for v in range(6):
  var model:=Model.new();model.size=Vector2(960,540);model.choices[2]=Catalog.CATEGORIES[2].options[v][0]
  root.add_child(model);await process_frame
  var hood: Node3D=model._groups[2]
  var canopy: MeshInstance3D=hood.get_node("MountedHoodCanopy")
  var width: float=.750 if v==4 else .900
  var depth: float=.650 if v==5 else .600
  assert(is_equal_approx(canopy.get_aabb().size.x,width))
  assert(is_equal_approx(canopy.get_aabb().size.z,depth))
  assert(is_equal_approx(canopy.position.z-depth*.5,Model.MOUNT_WALL_FRONT))
  assert(hood.find_children("HoodFilterMesh*","MeshInstance3D",true,false).size()==2)
  assert(hood.has_node("HoodTaskLightLeft") and hood.has_node("HoodTaskLightRight"))
  assert(hood.has_node("HoodControlPanel"))
  if v in [0,1,2,3,5]:
   var title: String={0:"WallHoodBroadCover",1:"WallHoodBroadCover",2:"CenterHoodNarrowChimney",3:"ThinHoodShallowCover",5:"SideHoodFullDuct"}[v]
   var cover: MeshInstance3D=hood.get_node(title)
   assert(is_equal_approx(cover.position.z-cover.get_aabb().size.z*.5,Model.MOUNT_WALL_FRONT))
   assert(is_equal_approx(cover.get_aabb().size.z,[.375,.375,.320,.350,.190,.330][v]))
  else:assert(hood.has_node("BootHoodSlopingBody"))
  model.queue_free();await process_frame
 print("APPROVED_HOODS_OK: six reference profiles, wall contact, canopy dimensions, filters and lights; no player saves")
 quit()
