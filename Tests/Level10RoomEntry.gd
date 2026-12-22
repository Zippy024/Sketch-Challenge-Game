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
 # Exercise actual room entry for each previously blocked source branch.
 for values in [{"layout":0,"details":2,"plan":3},{"layout":2,"details":6,"plan":4},{"layout":2,"details":6,"plan":5},{"layout":2,"details":6,"plan":6},{"layout":3,"details":10,"plan":8}]:
  game.in_room=false;game.configuration=Mission.defaults();game.configuration.merge(values,true)
  game._ensure_default_configuration();game._ensure_default_items();game._build();await settle()
  assert(not game._next.disabled,"Catalog coverage cannot block room entry")
  assert(not game._summary.text.is_empty())
  game._enter_room();await settle()
  assert(game.in_room and is_instance_valid(game._review_model))
  assert(game._review_model._groups[2].get_child_count()==0,"Do not substitute an incompatible hood")
  for product in Mission.options(2,game.configuration):assert(not Hood.allowed(game.configuration,str(product[0])))
 # True missing/invalid selections and physical-fit failures still block entry.
 var invalid:=Mission.defaults();invalid.erase("a");assert(not Mission.complete(invalid))
 invalid=Mission.defaults();invalid.details=2;assert(not Mission.complete(invalid))
 invalid=Mission.defaults();invalid.a=26;invalid.a_mm=1815;assert(not Mission.complete(invalid))
 invalid=Mission.defaults();invalid.a=5;assert(not Mission.complete(invalid) and not Mission.fit_message(invalid).is_empty())
 print("LEVEL10_ROOM_ENTRY_PASS: ",branches," source branches, five formerly blocked room entries, incompatible hoods excluded, physical and input validation retained")
 get_tree().quit()
