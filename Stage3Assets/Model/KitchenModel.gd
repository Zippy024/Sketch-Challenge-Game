extends "res://Levels/Level4/EquipmentKitchenModel.gd"
# Stage 3 assesses the very same installed equipment geometry as Stage 4.
# Only quiz picking, numbered pointers and answer highlights are added here.
const Quiz = preload("res://Stage3Assets/Model/JapaneseParts.gd")
var reviewed_part: int=-1
var _emphasis: StandardMaterial3D

func _ready() -> void:
 super._ready()
 var dimensions := get_node_or_null("EquipmentDimensions")
 if dimensions != null:
  remove_child(dimensions)
  dimensions.queue_free()
 set_view("front")
 _position_pointers()

func _build_pointers() -> void:
 _anchors = [
  Vector3(0.20,0.846,0.29)+INSTALL_OFFSET,
  Vector3(-0.15,0.547,0.345)+INSTALL_OFFSET,
  Vector3(HOOD_CENTER_X,HOOD_BOTTOM+0.10,0.01)+INSTALL_OFFSET,
  Vector3(0.45,0.003,0.65), # Clear floor beside the cabinet, away from its toe kick.
  Vector3(SINK_CENTER_X,0.79,0.02)+INSTALL_OFFSET,
  _groups[5].to_global(_faucet_mount()+Vector3(0,0.11,0.08)),
  Vector3(COOKTOP_CENTER_X,0.865,-0.02)+INSTALL_OFFSET,
  Vector3(0.70,0.36,0.323)+INSTALL_OFFSET # Drawer face, below its handle.
 ]
 _pointer_offsets = [Vector2(40,-22),Vector2(-62,8),Vector2(-32,-28),Vector2(30,8),Vector2(36,-18),Vector2(38,-38),Vector2(-35,-20),Vector2(62,12)]
 for i in range(Quiz.COUNT):
  # Stage 4's review meshes need no physics. Add quiz bodies to their existing
  # meshes here, without changing geometry, materials or equipment selections.
  for mesh in _groups[i].find_children("*","MeshInstance3D",true,false):
   if mesh.mesh == null:continue
   for body in mesh.find_children("*","StaticBody3D",true,false):
    mesh.remove_child(body)
    body.queue_free()
   var bounds: AABB=mesh.get_aabb()
   if bounds.size.is_zero_approx():continue
   var body:=StaticBody3D.new()
   body.set_meta("part",i)
   var collision:=CollisionShape3D.new()
   var box:=BoxShape3D.new()
   box.size=bounds.size.max(Vector3.ONE*0.004)
   collision.shape=box
   collision.position=bounds.get_center()
   body.add_child(collision)
   mesh.add_child(body)
  var pointer:=Button.new()
  pointer.name="PartPointer%d"%(i+1)
  pointer.custom_minimum_size=Vector2(32,32)
  pointer.size=Vector2(32,32)
  pointer.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
  pointer.tooltip_text=""
  pointer.pressed.connect(_choose.bind(i))
  pointer.mouse_entered.connect(set_hovered.bind(i))
  pointer.mouse_exited.connect(set_hovered.bind(-1))
  add_child(pointer)
  var number:=UI.inline_label(str(i+1),13,true)
  number.name="PointerNumber"
  number.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  number.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  pointer.add_child(number)
  number.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  _pointers.append(pointer)

func _resize_view() -> void:
 if not is_instance_valid(viewport) or size.x<=0 or size.y<=0:return
 var physical: Vector2=(get_viewport_transform()*get_global_transform()).get_scale().abs()
 var target:=size*physical
 var fit:=minf(1.0,minf(4096.0/maxf(1.0,target.x),2304.0/maxf(1.0,target.y)))
 viewport.size=Vector2i((target*fit).round().max(Vector2.ONE))
 _update_camera()

func _update_camera() -> void:
 super._update_camera()
 if not _pointers.is_empty():_position_pointers()

func set_view(which: String) -> void:
 interaction_started.emit()
 flat_view=false
 _pan_offset=Vector2.ZERO
 yaw={"front":0.0,"rear":PI,"perspective":0.65}.get(which,0.65)
 pitch=0.32 if which=="front" else 0.50
 zoom=DEFAULT_ZOOM
 _update_camera()

func _ray_part(position: Vector2) -> int:
 if size.x<=0 or size.y<=0 or not is_instance_valid(camera):return -1
 var point:=position*Vector2(viewport.size)/size
 var origin:=camera.project_ray_origin(point)
 var query:=PhysicsRayQueryParameters3D.create(origin,origin+camera.project_ray_normal(point)*30.0)
 var world:=viewport.find_world_3d()
 if world==null:return -1
 var hit:=world.direct_space_state.intersect_ray(query)
 var index: int=int(hit.collider.get_meta("part",-1)) if not hit.is_empty() else -1
 return index if index>=0 and index<Quiz.COUNT and not _solved[index] else -1

func _gui_input(event: InputEvent) -> void:
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT:
  _panning=event.pressed
  if event.pressed:interaction_started.emit()
  accept_event()
  return
 super._gui_input(event)

func _unhandled_input(event: InputEvent) -> void:
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT and not event.pressed:_panning=false
 super._unhandled_input(event)

func set_solved(values: Array[bool]) -> void:
 reviewed_part=-1
 _solved=values.duplicate()
 if selected>=0 and _solved[selected]:selected=-1
 if hovered>=0 and _solved[hovered]:hovered=-1
 _update_materials()

func set_selected(index: int) -> void:
 super.set_selected(index if index>=0 and index<Quiz.COUNT and not _solved[index] else -1)

func set_hovered(index: int) -> void:
 super.set_hovered(index if index>=0 and index<Quiz.COUNT and not _solved[index] else -1)

func _choose(index: int) -> void:
 if index<0 or index>=Quiz.COUNT or _solved[index]:return
 super._choose(index)

func _update_materials() -> void:
 if _emphasis==null:
  _emphasis=StandardMaterial3D.new()
  _emphasis.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  _emphasis.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  _emphasis.albedo_color=Color(0.02,0.86,0.57,0.58)
  _emphasis.emission_enabled=true
  _emphasis.emission=Color("08bd7a")
  _emphasis.emission_energy_multiplier=0.45
 var answer_selection:=selected
 if reviewed_part>=0:selected=reviewed_part
 super._update_materials()
 for i in range(_groups.size()):
  var active: bool=i==selected or i==hovered
  for mesh in _groups[i].find_children("*","MeshInstance3D",true,false):
   mesh.material_overlay=_emphasis if active else null
 selected=answer_selection
 for i in range(_pointers.size()):
  _pointers[i].visible=not _solved[i] or i==reviewed_part
  _pointers[i].disabled=_solved[i]
  if i==reviewed_part:
   _pointers[i].add_theme_stylebox_override("disabled",UI.box(Color("e7f5ea"),UI.TEAL,16,0))
   _pointers[i].get_node("PointerNumber").add_theme_color_override("font_color",UI.INK)

func _draw() -> void:
 if not is_instance_valid(camera) or not camera.is_inside_tree():return
 for i in range(_pointers.size()):
  if not _pointers[i].visible:continue
  var tip:=part_center(i)
  var start:=_pointers[i].position+Vector2(16,16)
  draw_line(tip,start,Color("367f77"),1.6,true)
  # A light halo keeps the exact target readable on dark handles and pale faces.
  draw_circle(tip,3.8,Color.WHITE)
  draw_circle(tip,2.3,Color("367f77"))

func review_part(index: int) -> void:
 if index<0 or index>=Quiz.COUNT or not _solved[index]:
  reviewed_part=-1
 else:
  reviewed_part=index
  _pending_hover=Vector2(-1,-1)
  _pending_pick=Vector2(-1,-1)
 _update_materials()
 queue_redraw()

