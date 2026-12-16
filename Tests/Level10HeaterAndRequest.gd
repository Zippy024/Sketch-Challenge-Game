extends Node
const Mission=preload("res://Levels/Level6/Mission.gd")
const Progress=preload("res://GameProgress.gd")
const Catalog=preload("res://Levels/Level4/EquipmentCatalog.gd")
const UI=preload("res://KitchenUI.gd")
func _ready() -> void:run.call_deferred()
func run() -> void:
 assert(Mission.request_issues(Mission.defaults()).is_empty())
 var invalid:=Mission.defaults();invalid.heating=1;assert(not Mission.request_issues(invalid).is_empty())
 invalid=Mission.defaults();invalid.layout=0;invalid.details=3;invalid.plan=0;invalid.b=0;assert(not Mission.request_issues(invalid).is_empty())
 var vp:=SubViewport.new();vp.size=Vector2i(1200,500);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
 var page:=ColorRect.new();page.color=Color("f4f9fc");page.size=Vector2(1200,500);vp.add_child(page)
 var base:=preload("res://Levels/Level4/EquipmentKitchenModel.gd").new();base.choices.assign(Mission.ITEMS);base.position=Vector2(0,55);base.size=Vector2(590,435);page.add_child(base)
 var model:=preload("res://Levels/Level6/KitchenModel.gd").new();model.configuration=Mission.defaults();model.choices.assign(Mission.ITEMS);model.position=Vector2(610,55);model.size=Vector2(590,435);page.add_child(model)
 for column in range(2):
  var title:=UI.label(("LEVEL 4" if column==0 else "LEVEL 10")+" / AUJAS1V7KS / W750",21,true);title.position=Vector2(column*600+18,12);title.size=Vector2(570,35);page.add_child(title)
 for frame in range(8):await get_tree().process_frame
 for groups in [[base._groups[6],model._groups[6]],[base.scene.find_child("FixedGrillModule",true,false),model.scene.find_child("FixedGrillModule",true,false)]]:
  assert(groups[0].get_child_count()==groups[1].get_child_count())
  for i in range(groups[0].get_child_count()):
   var a:Node3D=groups[0].get_child(i);var b:Node3D=groups[1].get_child(i)
   assert(a.transform.is_equal_approx(b.transform),"Level 4 and Level 10 heater component placement must match")
   if a is MeshInstance3D:assert(a.get_aabb().is_equal_approx(b.get_aabb()))
 assert(model._groups[6].get_meta("shared_stage4_product",false))
 var plate:MeshInstance3D=model._groups[6].get_child(0)
 var plate_bounds:AABB=plate.global_transform*plate.get_aabb()
 assert(absf(plate_bounds.position.y-model.specification.height-.002)<.0002,"Heater must sit at the real counter surface, not hover")
 for installed in [base,model]:
  var grill:MeshInstance3D=installed.scene.find_child("FixedGrillModule",true,false).get_node("FixedGrillFront")
  var rect:AABB=grill.global_transform*grill.get_aabb();var target:Vector3=rect.get_center()+Vector3(0,.08,-.12)
  var front:Vector3=grill.global_transform.basis.z.normalized();var side:Vector3=grill.global_transform.basis.x.normalized()
  installed.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;installed.camera.size=.95;installed.camera.look_at_from_position(target+front*2+side*.30+Vector3.UP*.9,target,Vector3.UP);installed.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 var game:=preload("res://Levels/Level10/Level10.gd").new();game.configuration=Mission.defaults()
 for language in ["en","mm","jp"]:
  Progress.set_language(language)
  game.reference_index=2
  assert(game._reference_texture().resource_path.ends_with("RequestJP.png" if language=="jp" else "RequestEN.png"))
  assert(game._option_label(Catalog.CATEGORIES[3].options[1])=="AUJAS1V7KS")
  assert(Catalog.display_name(Catalog.CATEGORIES[0].options[5],language)==("複合素材" if language=="jp" else "Composite Material"))
 game.free()
 for frame in range(8):await get_tree().process_frame
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  vp.get_texture().get_image().save_png("res://DesignPreviews/LV6/stage4-stage10-heater.png")
 print("LEVEL10_HEATER_REQUEST_PASS: eight available checked items, invalid combinations rejected, exact shared W750 heater/fascia geometry, JP vs EN/MM sheet and names")
 get_tree().quit()
