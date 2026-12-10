extends AudioStreamPlayer
# Packaged, language-matched TTS clips work offline and in exported Web builds.
const MANIFEST = preload("res://Levels/Narration/manifest.json")
var last_text: String = ""
var last_language: String = ""
var clips: Dictionary = {}

func _ready() -> void:
	name = "CustomerNarration"
	clips = MANIFEST.data
	volume_db = -3.0

func speak(text: String, language: String) -> bool:
	stop()
	last_text = text.replace("\u00a0"," ").trim_prefix("•").strip_edges().strip_edges()
	last_language = language
	var path: String = clip_path(last_text,language)
	if path.is_empty() or not ResourceLoader.exists(path):
		return false
	stream = load(path) as AudioStream
	play()
	return true

static func clip_path(text: String, language: String) -> String:
	var lookup:=text
	# A typography-only correction keeps the existing, identically spoken clip.
	if language=="mm":lookup=lookup.replace("နည်းနည်းလေးလွဲနေသလိုပဲနော်။","နည်းနည်းလေးလွဲနေသလိုပဲ နော်။")
	return MANIFEST.data.get(language+"|"+lookup,"")

func replay() -> void:
	if stream != null: play()
