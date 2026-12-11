extends SceneTree
const Model=preload("res://Stage3Assets/Model/KitchenModel.gd")
const Equipment=preload("res://Levels/Level4/EquipmentKitchenModel.gd")
const Progress=preload("res://GameProgress.gd")
const Parts=preload("res://Stage3Assets/Model/JapaneseParts.gd")
var chosen: Array[int]=[]
func _initialize() -> void:call_deferred("_run")
func _wait() -> void:await create_timer(.1).timeout
func _run() -> void:
 root.size=Vector2i(1440,810)
 # Retain verified old component answers by identity; board is no longer assessed.
 var old:=ConfigFile.new()
 old.set_value("session","stage",3)
 old.set_value("session","step",9)
 old.set_value("session","parts_version",3)
 old.set_value("session","parts_answers",["カウンター","キッチンボード","フード","取っ手","シンク","水栓","IH","引き出し"])
 old.set_value("session","parts_solved",[true,true,true,true,true,true,true,true])
 old.set_value("session","kitchen_choices",[2,1])
 old.save(Progress.SAVE_PATH)
 Progress._loaded=false
 assert(Progress.kitchen_parts().answers[1]=="取っ手" and Progress.kitchen_parts().solved[1])
 assert(Progress.kitchen_parts().answers[3]=="" and not Progress.kitchen_parts().solved[3])
 assert(Progress.kitchen_step()==9 and Progress.kitchen_choices()==[2,1])
 var answers: Array[String]=Progress.kitchen_parts().answers
 var solved: Array[bool]=Progress.kitchen_parts().solved
 answers[3]="床";solved[3]=true
 Progress.save_kitchen_parts(answers,solved)
 Progress._loaded=false
 assert(Progress.kitchen_step()==10 and Progress.kitchen_parts().answers[3]=="床")
 var current:=ConfigFile.new();current.load(Progress.SAVE_PATH)
 assert(current.get_value("session","parts_version")==5)
 Progress.open_stage(3)
 assert(Progress.kitchen_parts().solved.count(true)==0)
 for i in range(8):assert(Parts.is_correct(i,Parts.NAMES[i]))
 assert(Parts.is_correct(1,"はんどる") and Parts.is_correct(3,"ゆか") and Parts.is_correct(6,"ガスコンロ"))
 assert(not Parts.is_correct(1,"キッチンボード"))
 assert(Parts.conversion_candidates("ゆか")==["床"] and Parts.reading("床")=="ゆか")
 var model=Model.new();model.size=Vector2(1000,540);root.add_child(model)
 model.part_selected.connect(func(i: int):chosen.append(i))
 await _wait()
 assert(model is Equipment)
 assert(model.find_child("EquipmentDimensions",true,false)==null)
 assert(model._groups[3].find_child("RoomOakFloor",true,false)!=null)
 assert(model._groups.size()==8 and model._pointers.size()==8)
 assert(model._installation.name=="PeninsulaInstallation")
 # The three previously ambiguous leaders must point directly to their own
 # visible surfaces, not handles/drawer seams/the cabinet toe kick.
 for dimensions in [Vector2(1000,540),Vector2(900,350),Vector2(640,320)]:
  model.size=dimensions;await _wait()
  for preset in ["front","perspective"]:
   model.set_view(preset);await _wait()
   for part in [1,7,3]:
    var target: Vector2=model.camera.unproject_position(model._anchors[part])*model.size/Vector2(model.viewport.size)
    assert(Rect2(Vector2(12,12),model.size-Vector2(24,24)).has_point(target),"Marker target outside viewport: %s %d %s"%[preset,part+1,target])
    assert(model._ray_part(target)==part,"Marker %d points to part %d in %s"%[part+1,model._ray_part(target)+1,preset])
   assert(model._pointers[1].position.distance_to(model._pointers[7].position)>48)
 model.size=Vector2(1000,540);await _wait()
 # Every component has a real visible surface that can be picked, not just a numbered button.
 for i in range(8):
  var found:=false
  for preset in ["perspective","front","rear"]:
   model.set_view(preset);await _wait()
   var targets: Array[Vector3]=[model._anchors[i]]
   for mesh in model._groups[i].find_children("*","MeshInstance3D",true,false):
    if mesh.mesh!=null:targets.append(mesh.to_global(mesh.get_aabb().get_center()))
   for target in targets:
    var point: Vector2=model.camera.unproject_position(target)*model.size/Vector2(model.viewport.size)
    if not model.get_rect().has_point(point) or model._ray_part(point)!=i:continue
    var hover:=InputEventMouseMotion.new();hover.position=point;model._gui_input(hover);await _wait()
    assert(model.hovered==i)
    var press:=InputEventMouseButton.new();press.position=point;press.button_index=MOUSE_BUTTON_LEFT;press.pressed=true
    model._gui_input(press);press.pressed=false;model._gui_input(press);await _wait()
    assert(chosen.back()==i and model.selected==i)
    found=true;break
   if found:break
  print("EQUIPMENT_QUIZ_HIT ",i," ",found)
  assert(found)
 model.set_view("perspective")
 var before: Vector2=model._pointers[0].position
 model.rotate_by(PI/4)
 assert(not model._pointers[0].position.is_equal_approx(before))
 var flags: Array[bool]=[true,false,false,false,false,false,false,false]
 model.set_selected(0);model.set_hovered(0);model.set_solved(flags)
 assert(not model._pointers[0].visible and model._pointers[0].disabled and model.selected==-1 and model.hovered==-1)
 var count:=chosen.size();model._pointers[0].pressed.emit();model._choose(0)
 assert(chosen.size()==count)
 model.set_solved([false,false,false,false,false,false,false,false])
 assert(model._pointers[0].visible and not model._pointers[0].disabled)
 model._pointers[0].pressed.emit();assert(chosen.back()==0)
 model.zoom_by(-.2)
 var pose: Dictionary=model.view_state()
 model.set_view("front");model.apply_view_state(pose)
 assert(is_equal_approx(model.yaw,pose.yaw) and is_equal_approx(model.zoom,pose.zoom))
 print("DIRECT_KITCHEN_PARTS_OK: shared Stage 4 geometry, eight real mesh picks, hover/click, solved guards, names, floor and save migration")
 quit()

