extends "res://Stage4Assets/ReferencePlanOverlay.gd"

func _ready() -> void:
 super._ready()
 name = "Stage4RequestOverlay"
 viewer.texture = preload("res://Levels/Level4/EquipmentCatalog.gd").request_texture(preload("res://GameProgress.gd").get_language())
 viewer.show_boundary = false
 viewer._hint_active = false
 viewer.set_process(false)
 viewer.queue_redraw()
