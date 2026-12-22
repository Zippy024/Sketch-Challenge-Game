extends Node
const Mission=preload("res://Levels/Level6/Mission.gd")
const Source=preload("res://Levels/Level6/SourceOptions.gd")
const Hood=preload("res://Levels/Level6/HoodCompatibility.gd")
func _ready()->void:run.call_deferred()
func settle()->void:
 for frame in range(6):await get_tree().process_frame
func run()->void:
 var vp:=SubViewport.new();vp.size=Vector2i(1440,850);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
 var game=preload("res://Levels/Level10/Level10.gd").new();vp.add_child(game);await settle()
 assert(Mission.complete(game.configuration) and not game._next.disabled,"Fresh defaults allow entry without selecting anything")
 game._enter_room();await settle();assert(game.in_room)
 game.in_room=false;game._build();await settle()
 for layout in range(5):
  game._choose("layout",layout);await settle()
  assert(Mission.complete(game.configuration) and not game._next.disabled,"Changing layout fills compatible defaults")
 var branches:=0
 for layout in range(5):
  for detail in Source.details(layout):
   var seed:=Mission.defaults();seed.layout=layout;seed.details=int(detail[0])
   for plan in Source.plans(seed):
    game.configuration=seed.duplicate();game.configuration.plan=int(plan[0]);game._ensure_default_configuration()
    assert(Mission.complete(game.configuration),"Source branch should allow 3D: "+str(game.configuration))
    branches+=1
 var models:Dictionary={}
 for row in [[0,0,10],[0,1,10],[0,2,5],[0,3,4],[0,4,0],[0,5,0],[1,0,10],[2,6,5],[2,7,9],[2,8,5],[3,9,10],[3,10,10],[3,11,10],[4,6,4],[4,8,4]]:
  game.in_room=false
  game.configuration=Mission.defaults()
  game.configuration.layout=row[0];game.configuration.details=row[1]
  game._ensure_default_configuration();game._ensure_default_items();game._build();await settle()
  assert(not game._next.disabled)
  game._enter_room();await settle()
  assert(game.in_room and is_instance_valid(game._review_model))
  var products:Array=Mission.options(2,game.configuration)
  assert(products.size()==row[2],str(row))
  if products.is_empty():
   assert(game._review_model._groups[2].get_child_count()==0)
   continue
  game._set_speech_ready(true);game._go_step(2)
  assert(game._choice_content.find_children("EquipmentOption_*","Button",true,false).size()==row[2])
  for product in products:
   var id:String=product[0]
   assert(Hood.allowed(game.configuration,id))
   if models.has(id):continue
   var card=game._choice_content.find_child("EquipmentOption_"+id,true,false)
   assert(card!=null and not card.disabled)
   var photo:Texture2D=card.find_children("*","TextureRect",true,false)[0].texture
   assert(photo!=null and photo.resource_path.begins_with("res://Levels/Level6/Assets/HoodPhotos/"),id)
   assert(photo==game.Hoods.PHOTOS[id],id)
   game._select(id)
   assert(game.selections[2]==id and game._review_model.choices[2]==id)
   assert(game._review_model._groups[2].has_node("MountedHoodCanopy"),id)
   models[id]=game._option_label(product)
 assert(models.size()==20)
 game._back_to_configuration();await settle()
 game._choose("layout",0);await settle()
 assert(game.selections[2].is_empty())
 game._enter_room();await settle()
 game._set_speech_ready(true);game._go_step(2);game._select("rh008")
 game._back_to_configuration();await settle()
 game._choose("details",1);await settle()
 assert(game.selections[2]=="rh008")
 game._retry();await settle()
 # True missing/invalid selections and physical-fit failures still block entry.
 var invalid:=Mission.defaults();invalid.erase("a");assert(not Mission.complete(invalid))
 invalid=Mission.defaults();invalid.details=2;assert(not Mission.complete(invalid))
 invalid=Mission.defaults();invalid.a=26;invalid.a_mm=1815;assert(not Mission.complete(invalid))
 invalid=Mission.defaults();invalid.a=5;assert(not Mission.complete(invalid) and not Mission.fit_message(invalid).is_empty())
 print("LEVEL10_ROOM_ENTRY_PASS: ",branches," source branches, 20 product previews, incompatible hoods excluded, physical and input validation retained")
 get_tree().quit()
