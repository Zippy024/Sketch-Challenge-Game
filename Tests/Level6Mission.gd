extends Node
const Mission=preload("res://Levels/Level6/Mission.gd")
const Geometry=preload("res://Levels/Level6/LayoutGeometry.gd")
const Progress=preload("res://GameProgress.gd")
func _ready() -> void:run.call_deferred()
func run() -> void:
 assert(not Mission.complete({}))
 var values:=Mission.defaults()
 assert(Mission.complete(values) and Mission.evaluate(values,Mission.ITEMS).correct)
 assert(values.layout==1 and values.a==1 and values.b==1 and values.floor==0 and values.heating==0)
 var rules=preload("res://Levels/Level6/DishwasherRules.gd")
 for dw_width in [450,600]:
  assert(rules.required_floor({"install":true,"opening":"front_open","width_mm":dw_width})==1)
  assert(rules.required_floor({"install":true,"opening":"pull_out","width_mm":dw_width})==0)
 assert(rules.required_floor({"install":false})==-1)
 var wrong_floor:=values.duplicate();wrong_floor.floor=1
 assert(not Mission.complete(wrong_floor),"Panasonic L layouts do not offer the low floor unit")
 assert(Mission.evaluate(wrong_floor,Mission.ITEMS).configuration==["Floor Unit"])
 assert(not Mission.evaluate(wrong_floor,Mission.ITEMS).correct)
 var altered:=values.duplicate();altered.plan=0
 assert(Mission.evaluate(altered,Mission.ITEMS).configuration==["Plan Type"],"L-type does not accept an I-type package")
 altered=values.duplicate();altered.heating=1
 assert(Mission.evaluate(altered,Mission.ITEMS).configuration==["Heating Equipment"])
 for family in [0,1]:
  altered.heating=family
  for item in Mission.options(3,altered):assert(str(item[0]).begins_with("es" if family==0 else "gs"))
 var viewport:=SubViewport.new();viewport.size=Vector2i(1600,1000);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(viewport)
 Progress.set_language("en")
 var game:=preload("res://Levels/Level6/Level6.gd").new();viewport.add_child(game)
 for frame in range(12):await get_tree().process_frame
 game.configuration=values.duplicate();game._build()
 for frame in range(10):await get_tree().process_frame
 assert(not game._next.disabled and game.find_child("Configuration_plan_0",true,false)==null)
 assert(game.find_child("Configuration_floor_1",true,false)==null)
 assert(not game.find_child("Configuration_floor_0",true,false).disabled)
 assert(game.find_child("Configuration_unit_0",true,false)!=null)
 assert(not game.find_child("Configuration_sink_0",true,false).disabled)
 if DisplayServer.get_name()!="headless":
  game._customer_question.visible_characters=-1
  await RenderingServer.frame_post_draw
  viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/updated-configuration.png")
 for reference in range(3):
  game.reference_index=reference
  assert(game._reference_texture()!=null)
 game.reference_index=2;Progress.set_language("jp")
 assert(game._reference_texture().resource_path.ends_with("RequestJP.png"))
 Progress.set_language("en")
 game.selections[3]="es0004";game._choose("heating",1);assert(game.selections[3].begins_with("gs"))
 game._choose("heating",0);game._enter_room()
 for frame in range(20):await get_tree().process_frame
 assert(game.in_room and game._review_model.specification.a==2.4)
 var corner:Node3D=game._review_model.run_nodes[0].get_node("BaseUnit_0_0")
 assert(corner.get_meta("corner_mm")==650 and corner.get_meta("drawer_width_mm")==325)
 assert(corner.has_node("BlindCornerPanel"))
 for drawer in corner.find_children("DrawerFront","MeshInstance3D",true,false):assert(absf(drawer.get_aabb().size.x-.319)<.001)
 var appliance:Node3D=game._review_model.run_nodes[0].get_node("BaseUnit_0_1")
 assert(appliance.has_node("Drawer_0") and not appliance.has_node("DishwasherServicePlinth"))
 var stocker:Node3D=appliance.get_node("Drawer_0")
 assert(stocker.get_meta("under_dishwasher") and stocker.get_meta("height_mm")==160)
 var body:MeshInstance3D=appliance.get_node("DishwasherBody")
 var body_bounds:AABB=body.get_aabb();body_bounds.position+=body.position
 var face:MeshInstance3D=stocker.get_node("DrawerFront")
 var face_bounds:AABB=face.get_aabb();face_bounds.position+=face.position
 assert(body_bounds.position.y>face_bounds.end.y,"Dishwasher must clear the low stocker underneath")
 var high_values:=values.duplicate();high_values.floor=1
 assert(Geometry.stocker_height(Geometry.describe(high_values))<Geometry.stocker_height(Geometry.describe(values)))
 var automatic:=values.duplicate();automatic.erase("unit")
 assert(Mission.complete(automatic) and Mission.evaluate(automatic,Mission.ITEMS).correct)
 var open_model:=preload("res://Levels/Level6/KitchenModel.gd").new()
 open_model.configuration=values;open_model.dishwasher_open=true;open_model.choices.assign(Mission.ITEMS);open_model.size=Vector2(600,500);add_child(open_model)
 await get_tree().process_frame
 var open_unit:Node3D=open_model.run_nodes[0].get_node("BaseUnit_0_1")
 assert(absf(open_unit.get_node("DishwasherOpenDoor").rotation.x)<.001,"Pull-out appliance translates instead of hinging")
 assert(open_unit.get_node("DishwasherOpenDoor").has_node("Dishwasher450"))
 open_model.queue_free()
 var spec:=Geometry.describe(values)
 assert(spec.rear_storage=="plain" and spec.runs[1].length==1.15)
 game.step=2;game._refresh_choices();game._set_speech_ready(true)
 assert(game.find_child("EquipmentOption_rh003",true,false).disabled)
 assert(not game.find_child("EquipmentOption_rh004",true,false).disabled)
 game.selections[2]="";game._select("rh003");assert(game.selections[2].is_empty())
 game.selections.assign(Mission.ITEMS);game._build()
 for frame in range(20):await get_tree().process_frame
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/updated-room.png")
 game._switch_view("2d")
 for frame in range(8):await get_tree().process_frame
 assert(game._technical_plan.specification.a==2.4 and game._technical_plan.specification.appliance==.75)
 assert(Mission.evaluate(game.configuration,game.selections).correct)
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/updated-drawing.png")
 game._back_to_configuration()
 var question:Label=game._customer_question
 game._choose("layout",0);game._choose("details",1);game._choose("plan",0)
 for frame in range(8):await get_tree().process_frame
 assert(game._customer_question==question,"Configuration change must not restart customer speech")
 assert(game.find_child("Configuration_plan_0",true,false)!=null)
 assert(game.find_child("Configuration_floor_1",true,false)!=null)
 game._choose("plan",0);game._choose("floor",1)
 for frame in range(8):await get_tree().process_frame
 assert(game.configuration.unit==1 and Geometry.describe(game.configuration).unit=="low_type_stocker")
 assert(game.configuration.dishwasher==0)
 assert(game.find_child("Configuration_dishwasher_1",true,false)==null)
 game._choose("layout",1)
 for frame in range(8):await get_tree().process_frame
 assert(game.configuration.floor==0 and not game._next.disabled,"Changing to L must replace the incompatible low unit with a valid default")
 game._choose("floor",0);game._choose("details",5);game._choose("a",1);game._choose("b",1);game._choose("upper",3);game._choose("counter",1)
 for frame in range(8):await get_tree().process_frame
 assert(game.configuration.dishwasher==1 and Mission.complete(game.configuration))
 game.selections[6]="";game.selections[7]=""
 game._enter_room()
 for frame in range(12):await get_tree().process_frame
 assert(game._first_unselected()==6,"Wall-only mode must skip inapplicable equipment")
 assert(game._sidebar.rail.get_node("EquipmentCategory2").disabled)
 game.selections[6]=Mission.ITEMS[6];game.selections[7]=Mission.ITEMS[7];game._update_completion()
 assert(game._first_unselected()==8 and game._progress_label.text=="2 / 2")
 game._mistakes=2;game._try_again();assert(game._mistakes==2 and not game.in_room and game.configuration==Mission.defaults())
 game._retry();assert(game._mistakes==0)
 print("LEVEL6_MISSION_PASS: L request, references EN/JP, corner clearance, family filtering, mounting, retry")
 get_tree().quit()
