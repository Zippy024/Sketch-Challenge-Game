extends Node
const Mission=preload("res://Levels/Level6/Mission.gd")
const Source=preload("res://Levels/Level6/SourceOptions.gd")
const Geometry=preload("res://Levels/Level6/LayoutGeometry.gd")
const Progress=preload("res://GameProgress.gd")
var game:Control
var viewport:SubViewport
func _ready() -> void:run.call_deferred()
func settle() -> void:
 for frame in range(8):await get_tree().process_frame
func capture(file:String,scroll:int) -> void:
 game._config_scroll.scroll_vertical=scroll
 await settle()
 if game._question_reveal!=null:game._question_reveal.kill()
 game._customer_question.visible_characters=-1
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  viewport.get_texture().get_image().save_png("res://DesignPreviews/LV6/"+file+".png")
func run() -> void:
 Progress.set_language("en")
 var sink_field:Array=[]
 for field in Mission.FIELDS:
  if field[0]=="sink":sink_field=field
 var sink_entries:Array=Source.entries(sink_field,{"layout":1})
 assert(sink_entries[0][2]=="sink-l-0" and sink_entries[1][2]=="sink-l-1","L sink hand must show L-shaped A/B diagrams")
 viewport=SubViewport.new();viewport.size=Vector2i(1440,1000);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(viewport)
 game=preload("res://Levels/Level6/Level6.gd").new();viewport.add_child(game);await settle()
 game.configuration={};game.in_room=false;game._build();await settle()
 assert(game.find_child("Configuration_details_0",true,false)!=null)
 assert(game.find_child("Configuration_width_2",true,false)!=null)
 assert(not game.find_child("Configuration_width_2",true,false).disabled)
 assert(game.find_child("Configuration_a",true,false)!=null)
 assert(game.find_child("Configuration_dishwasher_0",true,false)!=null)
 await capture("all-options-on-open",0)
 var first_tile:Button=game.find_child("Configuration_layout_0",true,false)
 var third_tile:Button=game.find_child("Configuration_layout_2",true,false)
 var fourth_tile:Button=game.find_child("Configuration_layout_3",true,false)
 assert(is_equal_approx(first_tile.global_position.y,third_tile.global_position.y),"Three layout pictures should fit on the same row at 1440 px")
 assert(fourth_tile.global_position.y>first_tile.global_position.y)
 assert(game.find_child("ConfigurationSelectedItems",true,false)!=null)
 assert(game._configuration_count.text=="Selected: 0 / 13")
 assert(game.find_child("SelectionSummary_layout",true,false).text=="Not selected")
 var question:Label=game._customer_question
 game._choose("layout",0);game._choose("details",1);game._choose("plan",1)
 for key in ["floor","sink","a","upper","counter","dishwasher","heating"]:game._choose(key,{"floor":0,"sink":1,"a":1,"upper":3,"counter":1,"dishwasher":0,"heating":0}[key])
 game._choose("width",2);await settle()
 assert(game._customer_question==question)
 assert(game.find_child("Configuration_floor_1",true,false)==null)
 assert(game.find_child("Configuration_width_0",true,false).disabled)
 assert(game.find_child("Configuration_width_2",true,false)!=null)
 assert(Mission.complete(game.configuration))
 assert(game._configuration_count.text=="Selected: 13 / 13")
 assert(game.find_child("SelectionSummary_width",true,false).text.begins_with("90 cm"))
 assert(game._summary.text=="Ready for 3D Room")
 var plan_art:TextureRect=game.find_child("SourceIllustration_plan_1",true,false)
 assert(plan_art.texture.resource_path.ends_with("SourceOptions/plan-0.jpeg"))
 await capture("panasonic-essential",500)
 await capture("equipment-width-90cm",99999)
 game._choose("plan",2);await settle()
 assert(game.configuration.has("width") and game.configuration.width!=2)
 assert(game.find_child("SelectionSummary_width",true,false).text!="Not selected")
 assert(game._summary.text=="Ready for 3D Room")
 assert(game.find_child("Configuration_floor_1",true,false)==null)
 assert(game.find_child("Configuration_width_2",true,false).disabled)
 assert(game.find_child("Configuration_width_1",true,false)!=null)
 await capture("panasonic-simple",500)
 game._choose("plan",0);game._choose("floor",1);game._choose("width",1);game._choose("a",26);await settle()
 assert(game.configuration.unit==1 and game.configuration.dishwasher==0)
 assert(game.find_child("Configuration_unit_1",true,false)!=null)
 assert(game.find_child("Configuration_dishwasher_1",true,false)==null)
 var custom:SpinBox=game.find_child("Configuration_custom_a",true,false)
 assert(custom!=null and custom.min_value==1650 and custom.max_value==2840 and custom.step==10)
 custom.value=2530;await settle()
 assert(Geometry.describe(game.configuration).a==2.53 and Mission.complete(game.configuration))
 assert(game.find_child("SourceIllustration_unit_1",true,false).texture.resource_path.ends_with("SourceOptions/unit-low.jpeg"))
 await capture("panasonic-basic-low",950)
 game._choose("layout",2);game._choose("details",6);game._choose("plan",6);await settle()
 assert(game.find_child("SourceIllustration_plan_6",true,false).texture.resource_path.ends_with("SourceOptions/plan-face-1.jpeg"))
 assert(Geometry.describe(game.configuration).rear_storage=="partial")
 await capture("panasonic-full-flat",500)
 game._choose("layout",1);await settle()
 assert(game.configuration.has("details") and game.configuration.floor==0)
 assert(not game._next.disabled)
 # Verify all source picture branches, including different II/island plan pictures.
 for kind in range(5):
  for detail in Source.details(kind):
   var values:Dictionary={"layout":kind,"details":detail[0]}
   for field in Mission.FIELDS:
    if field[4].is_empty() or field[0] in ["unit","width"]:continue
    for entry in Source.entries(field,values):
     if str(entry[2]).is_empty():continue
     assert(Source.texture_for(entry[2],field[0],entry[0],values)!=null)
 game._retry()
 print("LEVEL6_SOURCE_FLOW_PASS: actual artwork, tier-dependent options, automatic unit, custom width, storage branch, stale selection reset")
 get_tree().quit()
