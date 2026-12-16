extends Node
const Mission=preload("res://Levels/Level6/Mission.gd")
const Catalog=preload("res://Levels/Level4/EquipmentCatalog.gd")
const OldRequest=preload("res://Levels/Level4/EquipmentRequest.gd")
const Progress=preload("res://GameProgress.gd")
func _ready() -> void:run.call_deferred()
func settle() -> void:
 for frame in range(10):await get_tree().process_frame
func run() -> void:
 for category in range(8):
  assert(Mission.ITEMS[category]!=OldRequest.CHOICES[category],"Every requested category must differ from Stage 4")
  assert(Mission.ITEMS[category] in Catalog.CATEGORIES[category].options.map(func(option:Array):return str(option[0])))
 assert(Mission.evaluate(Mission.defaults(),Mission.ITEMS).correct)
 assert(Mission.evaluate(Mission.defaults(),OldRequest.CHOICES).mismatches.size()==8)
 Progress.open_stage(10)
 var vp:=SubViewport.new();vp.size=Vector2i(1440,850);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
 var game=load(Progress.scene_for_stage(10)).instantiate();vp.add_child(game);await settle()
 assert(Mission.complete(game.configuration) and not game._next.disabled)
 assert(not game.selections.has(""))
 var scroll:ScrollContainer=game._config_scroll;scroll.scroll_vertical=900;await settle();var position:int=scroll.scroll_vertical
 assert(position>0)
 for reference in [2,1,0,2]:
  game._change_reference(reference);await settle()
  assert(game._config_scroll==scroll and scroll.scroll_vertical==position,"Reference tabs must not rebuild or reset the configuration scroller")
 game._enter_room();await settle();assert(game.in_room and is_instance_valid(game._review_model))
 game.step=7;game._build();await settle()
 var scrollers:Array=game._sidebar.find_children("*","ScrollContainer",true,false)
 assert(not scrollers.is_empty())
 var items:ScrollContainer=scrollers[0];items.scroll_vertical=150;await settle();var item_position:int=items.scroll_vertical
 assert(item_position>0)
 var model:Control=game._review_model
 for reference in [0,1,2]:
  game._change_reference(reference);await settle()
  assert(game._review_model==model and items.scroll_vertical==item_position,"Request tabs must preserve the 3D model and equipment scroll position")
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  vp.get_texture().get_image().save_png("res://DesignPreviews/LV6/stage10-default-room.png")
 game._mistakes=2;game._try_again();await settle()
 assert(game._mistakes==2 and Mission.complete(game.configuration) and not game._next.disabled and not game.selections.has(""))
 game._enter_room();await settle();assert(game.in_room)
 print("LEVEL10_DEFAULTS_REQUEST_PASS: eight distinct requests, valid initial defaults, immediate 3D entry, both reference-tab scrollers stable, retry defaults")
 get_tree().quit()
