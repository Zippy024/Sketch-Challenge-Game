extends Node
const Progress=preload("res://GameProgress.gd")
const Narration=preload("res://Levels/Narration/CustomerNarration.gd")
class Preview4:
	extends "res://Levels/Level4/Level4.gd"
	func _ready() -> void:
		_editor_preview=true;theme=UI.make_theme();_build()
class Preview5:
	extends "res://Levels/Level5/Level5.gd"
	func _ready() -> void:
		_editor_preview=true;theme=UI.make_theme();_build()
func _ready() -> void: call_deferred("run")
func run() -> void:
	Progress._loaded=true
	assert(Narration.MANIFEST.data.size()==39)
	for key in Narration.MANIFEST.data:
		var stream:=load(Narration.MANIFEST.data[key]) as AudioStream
		assert(stream!=null and stream.get_length()>.4)
	for language in ["en","mm","jp"]:
		Progress._language=language
		var level4:=Preview4.new();add_child(level4)
		await get_tree().process_frame
		assert(level4._voice.playing and level4._voice.last_language==language)
		assert(level4._voice.last_text==level4._customer_question.text.replace("\u00a0"," ").trim_prefix("•").strip_edges())
		var voice=level4._voice
		level4._build()
		assert(level4._voice==voice)
		assert(level4.find_child("ReplayCustomerQuestion",true,false)==null)
		assert(level4.find_child("SpeakingMeter",true,false).audio_player==voice)
		voice.replay()
		assert(voice.playing)
		await get_tree().process_frame
		assert(level4.find_child("SpeakingMeter",true,false).speaking)
		voice.stop();await get_tree().process_frame
		assert(not level4.find_child("SpeakingMeter",true,false).speaking)
		level4._voice.stop();level4._on_voice_finished()
		level4.selections.assign(level4.Request.CHOICES);level4._finish()
		assert(voice.last_text==level4._customer_question.text.replace("\u00a0"," ").trim_prefix("•").strip_edges())
		assert(voice.playing and level4._completion_pending)
		assert(level4.find_child("Stage4CompleteOverlay",true,false)==null)
		voice.stop();level4._completion_pending=false;level4._last_result.clear()
		level4.selections[0]="sk001";level4._on_voice_finished();level4._finish()
		assert(voice.playing and not level4._last_result.correct)
		assert(voice.last_text==level4._customer_question.text.replace("\u00a0"," ").trim_prefix("•").strip_edges())
		assert(voice.stream.resource_path==Narration.MANIFEST.data[language+"|"+voice.last_text])
		level4.queue_free();await get_tree().process_frame
		var level5:=Preview5.new();add_child(level5)
		await get_tree().process_frame
		assert(level5._voice.playing and level5._voice.last_language==language)
		level5.phase=2
		for step in range(5):
			level5._voice.stop();level5._on_voice_finished()
			level5._go_calculation(step)
			assert(level5._voice.last_language==language and level5._voice.playing)
			assert(level5._voice.last_text==level5._question.text.replace("\u00a0"," ").trim_prefix("•").strip_edges())
			assert(level5._voice.stream.resource_path.get_file().begins_with(language+"-"))
		get_tree().paused=true
		var position: float=level5._voice.get_playback_position()
		await get_tree().create_timer(.1,true).timeout
		assert(absf(level5._voice.get_playback_position()-position)<.03)
		get_tree().paused=false
		level5.queue_free();await get_tree().process_frame
	print("LEVEL45_NARRATION_OK: 39 decoded clips, three languages, five prompts, replay, feedback, rebuild and pause; no save writes")
	get_tree().quit()
