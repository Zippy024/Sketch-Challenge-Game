extends Node
# Keep parsed scenes ready while the player is on the menu. Do not instantiate
# hidden stages or start their timers, audio, progress or graphics resources.
var scenes: Dictionary={}
var pending: Dictionary={}

func request(path: String) -> void:
 if path.is_empty() or scenes.has(path) or pending.has(path):return
 if ResourceLoader.load_threaded_request(path,"PackedScene")==OK:
  pending[path]=true
  set_process(true)

func _ready() -> void:
 process_mode=Node.PROCESS_MODE_ALWAYS
 set_process(false)

func _process(_delta: float) -> void:
 for path in pending.keys():
  var status:=ResourceLoader.load_threaded_get_status(path)
  if status==ResourceLoader.THREAD_LOAD_LOADED:
   scenes[path]=ResourceLoader.load_threaded_get(path)
   pending.erase(path)
  elif status in [ResourceLoader.THREAD_LOAD_FAILED,ResourceLoader.THREAD_LOAD_INVALID_RESOURCE]:
   pending.erase(path)
 set_process(not pending.is_empty())

func obtain(path: String) -> PackedScene:
 request(path)
 while pending.has(path):await get_tree().process_frame
 return scenes.get(path) as PackedScene
