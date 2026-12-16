extends Node
const Progress=preload("res://GameProgress.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
func _ready() -> void:run.call_deferred()
func run() -> void:
 # This scene is run with a dedicated APPDATA test profile.
 for path in ["user://level10_testing.cfg",Progress.SAVE_PATH,"user://stage_rating_v1.cfg"]:
  if FileAccess.file_exists(path):DirAccess.remove_absolute(path)
 var legacy:=ConfigFile.new();legacy.set_value("attempt","revision",4);legacy.set_value("attempt","configuration",Mission.defaults());legacy.set_value("attempt","items",Mission.ITEMS);legacy.set_value("attempt","mistakes",3);legacy.save("user://level6_testing.cfg")
 var progress:=ConfigFile.new();progress.set_value("session","stage",6);progress.set_value("progress","stage6_cleared",true);progress.save(Progress.SAVE_PATH)
 var rating:=ConfigFile.new();rating.set_value("best","stage_6",{"stars":2,"seconds":55,"mistakes":3});rating.save("user://stage_rating_v1.cfg")
 Progress._loaded=false;Progress._ensure_loaded()
 assert(Progress.resume_stage()==10 and Progress.is_completed(10) and not Progress.is_completed(6))
 assert(not Progress.is_level_unlocked(6) and Progress.is_level_unlocked(10))
 assert(Progress.scene_for_stage(6).is_empty())
 assert(Progress.scene_for_stage(10)=="res://Levels/Level10/Level10.tscn")
 assert(Progress.get_highest_unlocked()==10)
 assert(Progress.Rating.best(10).stars==2)
 var game=load(Progress.scene_for_stage(10)).instantiate();add_child(game)
 for frame in range(8):await get_tree().process_frame
 assert(game._stage_number()==10 and game._mistakes==3 and game.configuration==Mission.defaults())
 game._try_again();assert(game._mistakes==3 and game.configuration==Mission.defaults())
 game._retry();assert(game._mistakes==0)
 Progress.open_stage(10)
 var fresh:=ConfigFile.new();fresh.load("user://level10_testing.cfg");assert(not fresh.has_section("attempt"))
 Progress._loaded=false;Progress._ensure_loaded();assert(Progress.resume_stage()==10)
 fresh.load("user://level10_testing.cfg");assert(not fresh.has_section("attempt"),"A fresh restart must not resurrect the old Stage 6 attempt")
 var picker:=preload("res://StageCardPicker.gd").new();add_child(picker)
 for frame in range(4):await get_tree().process_frame
 picker._select(10)
 assert(picker._number.text=="10" and not picker._start.disabled)
 assert(picker._caption.text!=picker.UI.text("Coming soon"))
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  get_tree().root.get_texture().get_image().save_png("res://DesignPreviews/LV6/stage10-menu.png")
 picker._select(6);assert(picker._start.disabled)
 print("LEVEL10_RELOCATION_PASS: slot/menu route, saved attempt and ratings migration, restart semantics, no legacy resurrection")
 get_tree().quit()
