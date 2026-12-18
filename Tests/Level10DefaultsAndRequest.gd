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
 Progress.reset_progress()
 Progress.record_retry(4)
 Progress.record_retry(4)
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
 # Both equipment and configuration errors should open review from one press.
 Progress.set_language("mm")
 for configuration_only in [false,true]:
  game.configuration=Mission.defaults()
  game.selections.assign(Mission.ITEMS)
  if configuration_only:game.configuration.wall=2
  else:game.selections[0]=OldRequest.CHOICES[0]
  game._build();await settle()
  game._voice.stop();game._on_voice_finished()
  var retries:=Progress.retry_count(10)
  var count:int=game._mistakes
  game._finish_button.pressed.emit()
  assert(game._last_result.mismatches.is_empty()==configuration_only)
  assert(game._voice.playing and game._feedback_pending and game._finish_button.disabled)
  assert(game._feedback_history.size()==1 and game._mistakes==count+1)
  assert(game.find_child("EquipmentFeedbackOverlay",true,false)==null)
  await game._voice.finished
  if game._result_reveal.is_running():await game._result_reveal.finished
  await settle()
  assert(game.find_children("EquipmentFeedbackOverlay","CanvasLayer",true,false).size()==1)
  assert(Progress.retry_count(10)==retries)
  var expected:=Progress.retry_text(10,retries)
  var panel=game.find_child("FeedbackPanel",true,false)
  assert(panel.find_children("*","Label",true,false).any(func(item):return item.text.ends_with(expected)))
  game.find_child("FeedbackTryAgain",true,false).pressed.emit()
  await settle()
  assert(game.in_room!=configuration_only and game._mistakes==count+1)
  if configuration_only:
   assert(game.configuration.wall==2)
   game._enter_room();await settle()
  else:assert(game.selections[0]==OldRequest.CHOICES[0])
  var badge=game.find_child("FailedCheckCount",true,false)
  assert(badge.visible and badge.text==Progress.retry_text(10,retries+1))
  assert(Progress.retry_count(4)==2 and Progress.retry_count(10)==retries+1)
  assert(game._feedback_history.is_empty() and game._last_result.is_empty())
  assert(game.find_child("EquipmentResultMessage_0",true,false)==null)
  assert(not game._customer_bubble.get_meta("feedback_badge").visible)
  assert(game.find_child("EquipmentFeedbackOverlay",true,false)==null)
 game._retry();await settle()
 assert(Progress.retry_count(10)==2,"Restart before submission is not a retry")
 for i in range(3):Progress.record_retry(10)
 Progress._loaded=false
 assert(Progress.retry_count(10)==5 and Progress.retry_count(4)==2)
 for id in [1,2,3,5,7]:assert(Progress.retry_count(id)==0)
 print("LEVEL10_DEFAULTS_REQUEST_PASS: eight distinct requests, valid initial defaults, immediate 3D entry, both reference-tab scrollers stable, retry defaults")
 get_tree().quit()
