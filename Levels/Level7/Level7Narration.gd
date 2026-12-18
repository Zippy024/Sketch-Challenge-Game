extends "res://Levels/Narration/CustomerNarration.gd"
## Level 8 uses its own speaker profiles without changing other levels' voices.
const SPEAKERS=preload("res://Levels/Level7/narration_manifest.json")
var speaker_role:String="customer"
static func profile_clip_path(text:String,language:String,role:String)->String:
 var record:Dictionary=SPEAKERS.data.get(role+"|"+language+"|"+text,{})
 return str(record.get("path",""))
func speak(text:String,language:String)->bool:
 stop();last_text=text.trim_prefix("•").strip_edges();last_language=language
 var path:=profile_clip_path(last_text,language,speaker_role)
 if path.is_empty() or not ResourceLoader.exists(path):return false
 stream=load(path) as AudioStream
 if stream==null:return false
 stream_paused=false;pitch_scale=1.0;play();return true
