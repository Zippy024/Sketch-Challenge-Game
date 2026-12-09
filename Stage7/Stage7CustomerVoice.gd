extends "res://CustomerSpeech.gd"
# Keep the complete request readable while narration plays or is paused.
func start(target: Label,path: String) -> void:
 super.start(target,path)
 _reveal_at(0)
func replay_question() -> void:
 super.replay_question()
 _reveal_at(0)
func _reveal_at(_elapsed: float) -> void:
 if is_instance_valid(caption):caption.visible_characters=-1
