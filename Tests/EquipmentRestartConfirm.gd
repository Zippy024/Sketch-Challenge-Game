extends Node
class Preview:
 extends "res://Levels/Level4/Level4.gd"
 func _ready() -> void:
  _editor_preview=true;theme=UI.make_theme();_build()
func _ready() -> void:call_deferred("run")
func run() -> void:
 process_mode=Node.PROCESS_MODE_ALWAYS
 var game:=Preview.new();add_child(game)
 await get_tree().process_frame
 game._voice.stop();game._on_voice_finished()
 game.selections[0]="sk001";game._mistakes=4
 game.find_child("Stage4Retry",true,false).pressed.emit()
 assert(game.has_node("RestartConfirmation") and get_tree().paused)
 assert(game.selections[0]=="sk001" and game._mistakes==4)
 game.find_child("CancelRestart",true,false).pressed.emit()
 assert(not get_tree().paused and game._mistakes==4 and game.selections[0]=="sk001")
 await get_tree().process_frame
 game.find_child("Stage4Retry",true,false).pressed.emit()
 assert(game._mistakes==4)
 game.find_child("ConfirmRestart",true,false).pressed.emit()
 assert(not get_tree().paused and game._mistakes==0 and game.selections.count("")==8)
 assert(game._voice.playing)
 print("EQUIPMENT_RESTART_CONFIRM_OK: header opens modal, cancel preserves state, OK resets")
 get_tree().quit()
