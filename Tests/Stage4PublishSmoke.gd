extends Node
const P=preload("res://GameProgress.gd")
const R=preload("res://Levels/Level4/EquipmentRequest.gd")
class Preview:
 extends "res://Levels/Level4/Level4.gd"
 func _ready() -> void:
  _editor_preview=true
  _view_mode="3d"
  theme=UI.make_theme()
  set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  _build()
func _ready() -> void:
 call_deferred("run")
func run() -> void:
 assert(ProjectSettings.get_setting("application/config/custom_user_dir_name","")=="SketchChallenge-Stage4Publish-Tests")
 var config:=ConfigFile.new()
 config.set_value("progress","stage1_cleared",true)
 config.set_value("progress","stage2_cleared",false)
 config.set_value("progress","stage3_cleared",true)
 config.set_value("progress","stage3_verified_pass",true)
 config.set_value("settings","language","mm")
 config.set_value("session","answer","preserve-stage2-draft")
 config.set_value("session","parts_version",3)
 assert(config.save(P.SAVE_PATH)==OK)
 P._loaded=false;P._ensure_loaded()
 assert(P.is_completed(1) and not P.is_completed(2) and P.is_completed(3))
 assert(P.answer()=="preserve-stage2-draft")
 assert(P.is_level_unlocked(4) and P.STAGE_IDS.has(4))
 for stage in [1,2,3,4]:assert(load(P.scene_for_stage(stage)) is PackedScene)
 assert(load("res://GameMenu.tscn") is PackedScene)
 P.open_stage(4,true)
 var game:=Preview.new();game.selections.assign(R.CHOICES)
 get_tree().root.add_child(game)
 await get_tree().process_frame
 game.selections[1]="mf001";game._finish()
 assert(not game._last_result.correct and game._review_model._error_meshes.size()>0)
 game._finish();assert(game._feedback_history.size()==2)
 game._go_step(1);game._select(R.CHOICES[1]);game._finish()
 assert(game._last_result.correct)
 P.save_equipment_choices(R.CHOICES,8);P.complete(4)
 P._loaded=false;P._ensure_loaded()
 assert(P.is_completed(4) and P.is_completed(1) and not P.is_completed(2) and P.is_completed(3))
 assert(P.answer()=="preserve-stage2-draft")
 print("STAGE4_PUBLISH_OK: latest-main UI, all scenes, exact grading, history, 3D errors and preserved stage1-3 saves")
 get_tree().quit()
