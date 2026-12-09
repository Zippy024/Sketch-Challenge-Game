extends "res://Stage4Assets/ReferencePlanOverlay.gd"

func _ready() -> void:
 super._ready()
 name = "Stage4RequestOverlay"
 viewer.texture = preload("res://Levels/Level4/Assets/Stage4Request.png")
 viewer.show_boundary = false
 viewer._hint_active = false
 viewer.set_process(false)
 viewer.queue_redraw()
 viewer.get_parent().get_child(0).get_child(0).text = "Stage 4 — Request"
