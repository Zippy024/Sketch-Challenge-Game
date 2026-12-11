extends "res://Stage4Assets/EquipmentKitchenShell.gd"
# Reuse Stage 3's room, cabinets, camera and orbit controls. Product meshes are
# simplified installed representations, not dimension-certified manufacturer CAD.
const Catalog = preload("res://Levels/Level4/EquipmentCatalog.gd")
var choices: Array[String] = Catalog.empty_choices()
var hide_handles: bool = false
var use_baked_basins: bool = true
const INITIAL_3D_YAW := 0.04
const INITIAL_3D_PITCH := 0.12
const BASIN_GEOMETRY=preload("res://Levels/Level4/Assets/Geometry/basins.json")

const COOKTOP_PROFILES := {
 "es0001":{"zones":2,"gas":false,"wide":false,"color":"14191c"},
 "es0002":{"zones":2,"gas":false,"wide":false,"color":"bbc1c3"},
 "es0003":{"zones":2,"gas":false,"wide":false,"color":"60696c"},
 "es0004":{"zones":2,"gas":false,"wide":false,"color":"202629"},
 "gs0001":{"zones":3,"gas":true,"wide":false,"color":"272522"},
 "gs0002":{"zones":3,"gas":true,"wide":false,"color":"7b8588"},
 "gs0003":{"zones":3,"gas":true,"wide":true,"color":"81766b"},
 "gs0004":{"zones":3,"gas":true,"wide":true,"color":"b3aa98"},
}

const SINK_SIZES := [Vector2(0.78,0.50),Vector2(0.773,0.497),Vector2(0.64,0.46),Vector2(0.76,0.50),Vector2(0.773,0.497),Vector2(0.773,0.497)]

const MIN_ZOOM := 0.70
const MAX_ZOOM := 6.5
const COOKTOP_WIDTH := 0.750
const COOKTOP_CENTER_X := -WORKTOP_WIDTH*0.5+COOKTOP_WIDTH*0.5
var flat_view: bool = false
var elevation_side: int = 0
var _pan_offset := Vector2.ZERO
var _panning: bool = false
# Original black drawing dimensions (metres), arranged as the latest room reference.
# Red-added upper cupboards are excluded; fixture choices and save IDs stay stable.
const WORKTOP_WIDTH := 2.550
const WORKTOP_DEPTH := 0.652
const WORKTOP_HEIGHT := 0.850
const COUNTER_THICKNESS := 0.040
const CABINET_HEIGHT := 0.810
const LOW_WALL_HEIGHT := 0.349
const SINK_CENTER_X := 0.750
const SINK_SHIFT_X := SINK_CENTER_X-0.75
const APPLIANCE_CENTER_X := -0.9675
const HOOD_CENTER_X := -0.825
const DRAWING_TOP := 2.400
const UPPER_WIDTHS := []
const LOWER_WIDTHS := [0.750,0.750,1.050]
const MOUNT_WALL_FRONT := -0.326
const MOUNT_TOP := DRAWING_TOP
const HOOD_BOTTOM := 1.650
# Peninsula: hood-side end meets the left room wall; rear boards stand free.
const ROOM_LEFT_X := -2.515
const ROOM_BACK_Z := -1.135
const INSTALL_OFFSET := Vector3(ROOM_LEFT_X+WORKTOP_WIDTH*0.5,0,0.50)
var _installation: Node3D

func _ready() -> void:
 yaw = INITIAL_3D_YAW
 pitch = INITIAL_3D_PITCH
 super._ready()
 var dimensions := preload("res://Levels/Level4/EquipmentDimensions.gd").new()
 dimensions.name = "EquipmentDimensions"
 dimensions.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(dimensions)
 dimensions.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 view_changed.connect(dimensions.queue_redraw)
 resized.connect(dimensions.queue_redraw)

func set_view(which: String) -> void:
 _pan_offset = Vector2.ZERO
 flat_view = which == "2d"
 super.set_view("front" if flat_view else "perspective")
 if flat_view:
  yaw = elevation_side*PI*0.5
  pitch = 0.0
 else:
  yaw = INITIAL_3D_YAW
  pitch = INITIAL_3D_PITCH
 for child in scene.get_children():
  if child is Node3D and not child is Light3D: child.visible = not flat_view or child == _installation
 _update_camera()

func turn_elevation(direction: int) -> void:
 elevation_side = posmod(elevation_side+direction,4)
 if flat_view:
  yaw = elevation_side*PI*0.5
  pitch = 0.0
  _pan_offset = Vector2.ZERO
  _update_camera()

func _update_camera() -> void:
 if not is_instance_valid(camera): return
 # Restore the floor independently when returning from a flat elevation or orbiting.
 # The wire room must never inherit the flat-view floor visibility.
 if _groups.size()>3:
  var room_floor:=_groups[3].get_node_or_null("RoomOakFloor") as MeshInstance3D
  if is_instance_valid(room_floor):
   _groups[3].visible=not flat_view
   room_floor.visible=not flat_view
 viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
 var target: Vector3 = Vector3(ROOM_LEFT_X+2.5,1.325,ROOM_BACK_Z+1.71) if not flat_view else Vector3(0,DRAWING_TOP*0.5,0)+INSTALL_OFFSET
 camera.position = target+Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*6.0
 camera.look_at(target,Vector3.UP)
 camera.h_offset = _pan_offset.x
 camera.v_offset = _pan_offset.y
 var aspect: float = float(viewport.size.x)/maxf(1.0,float(viewport.size.y))
 if flat_view:
  camera.projection = Camera3D.PROJECTION_ORTHOGONAL
  camera.size = maxf(3.45,3.35/aspect)*(zoom/DEFAULT_ZOOM)
 else:
  camera.projection = Camera3D.PROJECTION_PERSPECTIVE
  var bounds := AABB(Vector3(ROOM_LEFT_X,0.0,ROOM_BACK_Z),Vector3(5.0,2.65,3.42))
  var fit: float = 0.0
  for i in range(8):
   var point: Vector3 = camera.to_local(bounds.get_endpoint(i))
   var depth: float = maxf(0.1,-point.z)
   fit = maxf(fit,maxf(absf(point.y)/depth,absf(point.x)/(depth*aspect)))
  camera.fov = rad_to_deg(2.0*atan(fit*1.12*(zoom/DEFAULT_ZOOM)))
 queue_redraw()
 view_changed.emit()

func view_state() -> Dictionary:
 var state: Dictionary = super.view_state()
 state["flat_view"] = flat_view
 state["elevation_side"] = elevation_side
 state["pan"] = _pan_offset
 return state

func zoom_by(amount: float) -> void:
 # Multiplicative zoom gives fine control close up and faster travel far away.
 zoom = clampf(zoom*exp(amount*0.65),MIN_ZOOM,MAX_ZOOM)
 _update_camera()

func apply_view_state(state: Dictionary) -> void:
 flat_view = bool(state.get("flat_view",false))
 elevation_side = int(state.get("elevation_side",0))%4
 _pan_offset = state.get("pan",Vector2.ZERO)
 yaw = float(state.get("yaw",yaw))
 pitch = clampf(float(state.get("pitch",pitch)),0.08,1.2)
 if flat_view:
  yaw = elevation_side*PI*0.5
  pitch = 0.0
 zoom = clampf(float(state.get("zoom",zoom)),MIN_ZOOM,MAX_ZOOM)
 for child in scene.get_children():
  if child is Node3D and not child is Light3D: child.visible = not flat_view or child == _installation
 _update_camera()

func _gui_input(event: InputEvent) -> void:
 if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_MIDDLE:
  _panning = event.pressed
  accept_event()
  return
 if event is InputEventMouseMotion and _panning:
  var span: float = camera.size if flat_view else 12.0*tan(deg_to_rad(camera.fov)*0.5)
  _pan_offset += Vector2(-event.relative.x,event.relative.y)*span/maxf(size.y,1.0)
  _update_camera()
  accept_event()
  return
 if event is InputEventMagnifyGesture and event.factor > 0:
  zoom_by(-log(event.factor)/0.65)
  accept_event()
  return
 if flat_view:
  if event is InputEventMouseButton and event.pressed:
   if event.button_index == MOUSE_BUTTON_WHEEL_UP: zoom_by(-0.15)
   elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom_by(0.15)
  accept_event()
  return
 super._gui_input(event)

func _align_top_left() -> void:
 camera.h_offset = _pan_offset.x
 camera.v_offset = _pan_offset.y

func _unhandled_input(event: InputEvent) -> void:
 if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_MIDDLE and not event.pressed:
  _panning = false
 super._unhandled_input(event)

func _build_pointers() -> void:
 pass # Review has no Stage 3 quiz numbers or leader lines.

func _ray_part(_position: Vector2) -> int:
 return -1 # Drag to orbit, without quiz highlights.

func _detail(parent: Node3D, dim: Vector3, pos: Vector3, color: Color, metallic: float=0.0) -> void:
 # Stage 3's built-in grill and hood trim belong to the replaced appliances.
 if parent == scene and ((pos.x < -0.6 and pos.y > 0.67 and pos.y < 0.74 and pos.z > 0.35) or is_equal_approx(pos.y,1.715)):
  return
 # Register trim and drawer faces with their owning selectable part, so a
 # finish choice updates the whole part instead of leaving old white patches.
 var owner_part: int = -1
 for part in [0,3,7]:
  if _groups.size() > part and parent == _groups[part]: owner_part = part
 if parent == scene and pos.z > 0.30 and pos.y < 0.82 and dim.y > 0.10:
  owner_part = 7
 if parent == scene and is_equal_approx(pos.y,0.822): owner_part = 0
 if owner_part >= 0:
  _box(_groups[owner_part],dim,pos,color,owner_part,metallic,false)
 else:
  super._detail(parent,dim,pos,color,metallic)

func _variant(category: int) -> int:
 for i in range(Catalog.CATEGORIES[category].options.size()):
  if Catalog.CATEGORIES[category].options[i][0] == choices[category]: return i
 return 0

func _sink_variant() -> int:
 return [0,3,5,4,1,2][_variant(0)]

func _build_kitchen() -> void:
 # Original drawing sizes with the left-cooker/right-sink reference arrangement.
 _build_drawing_cabinets()
 _rebuild_worktop(_sink_variant())
 _build_front_reveals()
 _build_sink(_sink_variant())
 _groups[4].position = Vector3(SINK_SHIFT_X,-0.025,0)
 _build_faucet(_variant(1))
 _groups[5].position = Vector3(SINK_SHIFT_X,-0.025,0)
 _finish_faucet_materials(_variant(1))
 _build_hood(_variant(2))
 _build_cooktop(_variant(3))
 _groups[6].position.y = -0.0185
 _build_fixed_grill()
 _apply_finishes()
 for category in range(Catalog.COUNT):
  var part: int = Catalog.PART_INDICES[category]
  _groups[part].set_meta("equipment_id",choices[category])
 _place_in_room()

func _handle_box(dim: Vector3, position: Vector3, color: Color) -> void:
 var bar := _box(_groups[1],dim,position,color,1,0.75,false)
 bar.mesh = BeveledBox.create(dim,minf(0.003,minf(dim.x,minf(dim.y,dim.z))*0.24))

func _handle_profile_sweep(path: PackedVector3Array, color: Color) -> void:
 # Bevelled rectangular ribbon, rather than an oval tube for the flat U-pulls.
 var section := [Vector2(-0.008,-0.005),Vector2(0.008,-0.005),Vector2(0.010,-0.003),Vector2(0.010,0.003),Vector2(0.008,0.005),Vector2(-0.008,0.005),Vector2(-0.010,0.003),Vector2(-0.010,-0.003)]
 var vertices := PackedVector3Array()
 var normals := PackedVector3Array()
 var indices := PackedInt32Array()
 for row in range(path.size()):
  var tangent: Vector3 = (path[mini(row+1,path.size()-1)]-path[maxi(row-1,0)]).normalized()
  var outward: Vector3 = tangent.cross(Vector3.UP).normalized()
  for point: Vector2 in section:
   vertices.append(path[row]+Vector3.UP*point.x+outward*point.y)
   normals.append((Vector3.UP*point.x+outward*point.y).normalized())
 for row in range(path.size()-1):
  for i in range(8):
   var j: int = (i+1)%8
   indices.append_array([row*8+i,row*8+j,(row+1)*8+i,row*8+j,(row+1)*8+j,(row+1)*8+i])
 var arrays: Array = [];arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_INDEX]=indices
 var mesh := ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var instance := MeshInstance3D.new();instance.mesh=mesh
 var material := _material(color,0.72,0.27)
 material.cull_mode=BaseMaterial3D.CULL_DISABLED
 instance.material_override=material
 _groups[1].add_child(instance)
 _materials[1].append({"material":material,"color":color})

func _drawing_pull(_parent: Node3D, x: float, y: float, z: float, width: float, _door_knob: bool = false) -> void:
 if hide_handles:return
 var v: int = _variant(5)
 if v in [1,2]: width = minf(width,0.240)
 var color := Color("bba05a") if v == 6 else (Color("c1c8ca") if v in [1,4] else Color("252b2e"))
 _groups[1].set_meta("handle_style",Catalog.CATEGORIES[5].options[v][0])
 if v in [1,2]:
  _handle_box(Vector3(width,0.018,0.006),Vector3(x,y,z+0.004),color)
  _handle_box(Vector3(width,0.005,0.021),Vector3(x,y+0.007,z+0.013),color)
  for side in [-1,1]:_handle_box(Vector3(0.004,0.018,0.021),Vector3(x+side*(width*0.5-0.002),y,z+0.013),color)
 elif v == 7:
  _handle_box(Vector3(width,0.017,0.031),Vector3(x,y,z+0.0155),color)
 elif v == 0:
  var path := PackedVector3Array();var radii := PackedVector2Array()
  for i in range(49):
   var t: float = float(i)/48.0
   path.append(Vector3(x+(t-0.5)*width,y,z+0.014+sin(t*PI)*0.017))
   radii.append(Vector2(0.0065,0.0065))
  _faucet_tube(_groups[1],path,radii,color)
  for side in [-1,1]:_cylinder(_groups[1],Vector3(x+side*width*0.5,y,z+0.007),0.010,0.014,color,PI*0.5)
 else:
  var path := PackedVector3Array()
  var half: float = width*0.5
  var bend: float = 0.014
  for i in range(17):
   var angle: float = PI*0.5*float(i)/16.0
   path.append(Vector3(x-half+bend-bend*cos(angle),y,z+0.009+bend*sin(angle)))
  path.append(Vector3(x+half-bend,y,z+0.023))
  for i in range(1,17):
   var angle: float = PI*0.5*float(i)/16.0
   path.append(Vector3(x+half-bend+bend*sin(angle),y,z+0.009+bend*cos(angle)))
  _handle_profile_sweep(path,color)
  for side in [-1,1]:_handle_box(Vector3(0.016,0.020,0.009),Vector3(x+side*half,y,z+0.0045),color)

func _drawer_face(width: float, center_x: float, y: float, height: float, color: Color, pull_width: float) -> MeshInstance3D:
 var face := _box(_groups[7],Vector3(width-0.008,height,0.018),Vector3(center_x,y,0.309),color,7,0.0,false)
 face.set_meta("drawer_column",center_x)
 if pull_width > 0.0:
  _drawing_pull(_groups[7],center_x,y+height*0.30,0.318,width-0.045 if _variant(5) in [1,2] else (width*0.42 if _variant(5) == 7 else pull_width),height < 0.20)
 return face

func _build_drawing_cabinets() -> void:
 var white := Color("f5f5ef")
 var floor_mesh := _box(_groups[3],Vector3(5.0,0.045,3.42),Vector3(0,-0.025,0.59),Color("d7b988"),3,0.0,false)
 floor_mesh.name = "RoomOakFloor"
 var wood := ShaderMaterial.new()
 wood.shader = preload("res://Levels/Level4/Assets/floor-finish.gdshader")
 wood.set_shader_parameter("finish_color",Catalog.FLOOR_COLORS[1])
 wood.set_shader_parameter("wood",true)
 floor_mesh.material_override = wood
 _materials[3][-1] = {"material":wood,"color":Catalog.FLOOR_COLORS[1]}
 _box(scene,Vector3(WORKTOP_WIDTH-0.025,0.08,0.59),Vector3(0,0.04,0),Color("354044"),-1,0.0,false)
 _box(_groups[7],Vector3(WORKTOP_WIDTH-0.025,0.018,0.60),Vector3(0,0.09,0),white,7,0.0,false)
 var start: float = -WORKTOP_WIDTH*0.5
 for width: float in LOWER_WIDTHS:
  _box(_groups[7],Vector3(0.016,0.73,0.637),Vector3(start+0.008,0.445,0),white,7,0.0,false)
  var center: float = start+width*0.5
  # All three columns share the drawing's top/middle/bottom split.
  _drawer_face(width,center,0.1825,0.175,white,0.0)
  _drawer_face(width,center,0.445,0.340,white,0.28)
  var upper := _drawer_face(width,center,0.715,0.190,white,0.0 if start < -1.0 else 0.20)
  if start < -1.0: upper.position.z = 0.249
  start += width
 var end_panel := _box(_groups[7],Vector3(0.016,0.73,0.637),Vector3(WORKTOP_WIDTH*0.5-0.008,0.445,0),white,7,0.0,false)
 end_panel.name = "CabinetExposedEndPanel"
 _box(_groups[7],Vector3(WORKTOP_WIDTH,0.73,0.018),Vector3(0,0.445,-0.309),white,7,0.0,false)
 # Reference arrangement: full-height hood pier at left, low capped return behind sink.
 var hood_width: float = 0.900
 var low_width: float = WORKTOP_WIDTH-hood_width
 var low_x: float = hood_width*0.5
 var low_top: float = WORKTOP_HEIGHT+LOW_WALL_HEIGHT
 _box(scene,Vector3(low_width,LOW_WALL_HEIGHT,0.055),Vector3(low_x,WORKTOP_HEIGHT+LOW_WALL_HEIGHT*0.5,MOUNT_WALL_FRONT-0.0275),white,-1,0.0,false)
 _box(scene,Vector3(low_width+0.025,0.022,0.105),Vector3(low_x,low_top+0.011,MOUNT_WALL_FRONT-0.0275),white,-1,0.0,false)
 var hood_top: float = HOOD_BOTTOM+[.600,.600,.600,.400,.540,.600][_variant(2)]
 var hood_wall := _box(scene,Vector3(hood_width,hood_top,0.055),Vector3(HOOD_CENTER_X,hood_top*.5,MOUNT_WALL_FRONT-0.0275),white,-1,0.0,false)
 hood_wall.name = "HoodMountWall"
 # No upper cupboard meshes: those appeared only in the rejected red markup.
 _groups[7].set_meta("upper_widths",UPPER_WIDTHS)
 _groups[7].set_meta("lower_widths",LOWER_WIDTHS)

func _build_front_reveals() -> void:
 # Opaque backing stops the room showing through any door/drawer reveal.
 # Keep it behind the faces and register every trim with the counter finish.
 var color := Color("f7f7f3")
 var backing := _box(_groups[0],Vector3(WORKTOP_WIDTH-0.016,0.730,0.014),Vector3(0,0.445,0.286),color,0,0.0,false)
 backing.name = "CounterRevealBacking"
 var edge: float = -WORKTOP_WIDTH*0.5
 for column in range(LOWER_WIDTHS.size()+1):
  var stile := _box(_groups[0],Vector3(0.006,0.730,0.012),Vector3(edge,0.445,0.302),color,0,0.0,false)
  stile.name = "CounterRevealStile%d"%column
  if column < LOWER_WIDTHS.size(): edge += LOWER_WIDTHS[column]
 for face in _groups[7].get_children():
  if not face.has_meta("drawer_column"): continue
  var bounds: AABB = face.get_aabb()
  for side in [-1,1]:
   var rail := _box(_groups[0],Vector3(bounds.size.x,0.006,0.012),Vector3(face.position.x,face.position.y+side*bounds.size.y*0.5,0.302),color,0,0.0,false)
   rail.name = "CounterRevealRail"

func _place_in_room() -> void:
 var floor_mesh := _groups[3].get_node("RoomOakFloor") as MeshInstance3D
 floor_mesh.scale = Vector3.ONE
 floor_mesh.position.z = 0.59
 _installation = Node3D.new()
 _installation.name = "PeninsulaInstallation"
 scene.add_child(_installation)
 for child in scene.get_children():
  if child == _installation or child == floor_mesh or child == _groups[3] or child is Light3D: continue
  if child is Node3D: child.reparent(_installation)
 _installation.position = INSTALL_OFFSET
 for room_environment in scene.find_children("*","WorldEnvironment",true,false):
  room_environment.environment.background_color=Color.WHITE
 # An open architectural frame keeps the room readable without opaque walls.
 var room_frame:=Node3D.new()
 room_frame.name="RoomOutline"
 scene.add_child(room_frame)
 var x0:float=ROOM_LEFT_X
 var x1:float=ROOM_LEFT_X+5.0
 var z0:float=ROOM_BACK_Z
 var z1:float=ROOM_BACK_Z+3.42
 var height:float=2.65
 var stroke:=StandardMaterial3D.new()
 stroke.albedo_color=Color("c4cacf")
 stroke.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 var edges:Array=[]
 for y in [0.0,height]:
  edges.append([Vector3(x0,y,z0),Vector3(x1,y,z0)])
  edges.append([Vector3(x0,y,z1),Vector3(x1,y,z1)])
  edges.append([Vector3(x0,y,z0),Vector3(x0,y,z1)])
  edges.append([Vector3(x1,y,z0),Vector3(x1,y,z1)])
 for x in [x0,x1]:
  for z in [z0,z1]:edges.append([Vector3(x,0,z),Vector3(x,height,z)])
 for edge in edges:
  var delta:Vector3=edge[1]-edge[0]
  var line:=_box(room_frame,Vector3(maxf(absf(delta.x),0.004),maxf(absf(delta.y),0.004),maxf(absf(delta.z),0.004)),(edge[0]+edge[1])*.5,Color("c4cacf"),-1,0.0,false)
  line.name="RoomOutlineEdge"
  line.material_override=stroke
  line.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _apply_finishes() -> void:
 for category in [4,6,7]:
  if choices[category].is_empty(): continue
  var part: int = Catalog.PART_INDICES[category]
  var color: Color = Catalog.DOOR_COLORS[_variant(category)] if category == 7 else (Catalog.FLOOR_COLORS[_variant(category)] if category == 6 else Catalog.FINISH_COLORS[_variant(category)])
  for entry in _materials[part]:
   var previous: Material = entry.material
   var replacement: Material
   var finish := ShaderMaterial.new()
   if category == 6:
    finish.shader = preload("res://Levels/Level4/Assets/floor-finish.gdshader")
    finish.set_shader_parameter("surface_texture",preload("res://Levels/Level4/EquipmentSelectionArt.gd").material_texture(6,_variant(category)))
    finish.set_shader_parameter("use_source",true)
    finish.set_shader_parameter("wood",_variant(category) < 4)
    finish.set_shader_parameter("finish_color",color)
   else:
    finish.shader = preload("res://Levels/Level4/Assets/door-finish.gdshader")
    finish.set_shader_parameter("surface_texture",preload("res://Levels/Level4/EquipmentSelectionArt.gd").material_texture(category,_variant(category)))
    finish.set_shader_parameter("roughness",(0.18 if _variant(category) == 15 else 0.43) if category == 7 else (0.30 if _variant(category) == 6 else 0.40))
    finish.set_shader_parameter("metallic",0.65 if category == 4 and _variant(category) == 6 else 0.0)
   replacement = finish
   for child in _groups[part].get_children():
    if child is MeshInstance3D and child.material_override == previous:
     child.material_override = replacement
   entry["material"] = replacement
   entry["color"] = color

func _build_sink(v: int) -> void:
 var sink: Node3D = _groups[4]
 var color: Color = [Color("b7c1c4"),Color("a8aaa5"),Color("b7c1c4"),Color("c0c9cc"),Color("d6cbb6"),Color("e9e8dd")][v]
 _basin_bowl(sink,color,v in [0,2,3],v)
 var edge: PackedVector3Array = _rounded_ring(0.636*SINK_SIZES[v].x/0.64,0.456*SINK_SIZES[v].y/0.46,0.044,0.876)
 for i in range(edge.size()):
  _pipe(sink,edge[i],edge[(i+1)%edge.size()],0.0011,color.darkened(0.13))
 var drain := Vector3(0.75,0.686,-0.120 if v == 3 else -0.145)
 if v == 3:
  _cylinder(sink,drain,0.052,0.004,Color("48565c"))
  var ring_mesh := MeshInstance3D.new()
  ring_mesh.name = "G76DrainRim"
  var ring := TorusMesh.new()
  ring.inner_radius = 0.050
  ring.outer_radius = 0.057
  ring.rings = 64
  ring.ring_segments = 16
  ring_mesh.mesh = ring
  ring_mesh.position = drain+Vector3(0,0.005,0)
  ring_mesh.material_override = _material(Color("d1d9dc"),0.7,0.18)
  sink.add_child(ring_mesh)
  # G sink photo: two recessed slots around a vertical central strainer grip.
  _cylinder(sink,drain+Vector3(0,0.006,0),0.049,0.003,Color("b8c2c6"))
  for side in [-1,1]:
   var slot := MeshInstance3D.new()
   slot.name = "G76StrainerSlot"
   var oval := SphereMesh.new()
   oval.radius = 1.0;oval.height = 2.0
   oval.radial_segments = 48;oval.rings = 24
   slot.mesh = oval
   slot.scale = Vector3(0.014,0.0015,0.036)
   slot.position = drain+Vector3(side*0.022,0.009,0)
   slot.material_override = _material(Color("263034"),0.2,0.32)
   sink.add_child(slot)
  _box(sink,Vector3(0.012,0.008,0.075),drain+Vector3(0,0.010,0),Color("d1d9dc"),-1,0.8,false)

 elif v == 0:
  drain.z = -0.120
  _cylinder(sink,drain,0.051,0.002,Color("364045"))
  var rim := MeshInstance3D.new();rim.name="StainlessDrainRim"
  var torus := TorusMesh.new();torus.inner_radius=.048;torus.outer_radius=.053;torus.rings=64;torus.ring_segments=16
  rim.mesh=torus;rim.position=drain+Vector3(0,.002,0);rim.material_override=_material(Color("dce2e4"),.85,.19);sink.add_child(rim)
  var cap_vertices:=PackedVector3Array([Vector3.ZERO]);var cap_indices:=PackedInt32Array()
  for i in range(33):
   var angle: float=PI*float(i)/32.0
   cap_vertices.append(Vector3(cos(angle)*.047,0,sin(angle)*.047))
  for i in range(32):cap_indices.append_array([0,i+1,i+2])
  var cap_arrays: Array=[];cap_arrays.resize(Mesh.ARRAY_MAX);cap_arrays[Mesh.ARRAY_VERTEX]=cap_vertices;cap_arrays[Mesh.ARRAY_INDEX]=cap_indices
  var cap_normals:=PackedVector3Array();cap_normals.resize(cap_vertices.size());cap_normals.fill(Vector3.UP);cap_arrays[Mesh.ARRAY_NORMAL]=cap_normals
  var cap_mesh:=ArrayMesh.new();cap_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,cap_arrays)
  var cap:=MeshInstance3D.new();cap.mesh=cap_mesh;cap.position=drain+Vector3(0,.003,0)
  var cap_material:=_material(Color("ced5d8"),.8,.22);cap_material.cull_mode=BaseMaterial3D.CULL_DISABLED;cap.material_override=cap_material;sink.add_child(cap)
 elif v == 2:
  _cylinder(sink,drain,0.045,0.006,Color("d6dfe2"))
  _cylinder(sink,drain+Vector3(0,0.004,0),0.038,0.003,Color("344147"))
  _cylinder(sink,drain+Vector3(0,0.006,-0.006),0.031,0.003,Color("bdc7cb"))
 elif v in [1,4,5]:
  _move_rack_drain(sink,color)
 else:
  _box(sink,Vector3(0.115,0.006,0.038),Vector3(0.75,0.688,-0.147),Color("b1b7b4"),-1,0.4,false)
  _box(sink,Vector3(0.091,0.002,0.022),Vector3(0.75,0.692,-0.147),Color("313632"),-1,0.0,false)
 # Stainless baskets sit directly above their rear-offset drains.
 if v in [0,2,3]:
  _stainless_drain_rack(sink,v)
 if v in [1,4,5]:
  var rack := Node3D.new()
  rack.name = "SK004MoveRack" if v == 4 else "CompositeMoveRack"
  sink.add_child(rack)
  _sk004_square_rack(rack)
  rack.set_meta("rim_height",0.875)
  rack.set_meta("basket_floor_height",0.805)



func _stainless_drain_rack(parent: Node3D, variant: int) -> void:
 var rack := Node3D.new();rack.name="StainlessDrainRack";parent.add_child(rack)
 var center := Vector2(.75,-.120 if variant in [0,3] else -.145)
 var half := Vector2(.090,.035)
 var bottom: float=.813;var top: float=.860
 var color := Color("c1cbce")
 for y in [bottom,(bottom+top)*.5,top]:
  var contour: Array[Vector3]=[]
  var radius: float=.009
  for corner in range(4):
   var pivot := Vector2(half.x-radius,half.y-radius)*Vector2(1.0 if corner in [0,3] else -1.0,1.0 if corner in [0,1] else -1.0)
   for segment in range(9):
    var theta: float=float(corner)*PI*.5+float(segment)*PI/16.0
    var point := pivot+Vector2(cos(theta),sin(theta))*radius
    contour.append(Vector3(center.x+point.x,y,center.y+point.y))
  for i in range(contour.size()):_pipe(rack,contour[i],contour[(i+1)%contour.size()],.0015,color)
 for i in range(9):
  var z: float=center.y-half.y+float(i)*half.y*2.0/8.0
  _pipe(rack,Vector3(center.x-half.x,bottom,z),Vector3(center.x+half.x,bottom,z),.0011,color)
  if i%2==0:
   for side in [-1,1]:_pipe(rack,Vector3(center.x+side*half.x,bottom,z),Vector3(center.x+side*half.x,top,z),.0011,color)
 for x in [-.045,0.0,.045]:
  _pipe(rack,Vector3(center.x+x,bottom,center.y-half.y),Vector3(center.x+x,bottom,center.y+half.y),.0011,color)
 for x in [center.x-.072,center.x+.072]:
  var hook := Vector3(x,top,center.y-half.y)
  var rim := Vector3(x,.877,.02-SINK_SIZES[variant].y*.5+.012)
  _pipe(rack,hook,Vector3(x,.877,hook.z),.0016,color)
  _pipe(rack,Vector3(x,.877,hook.z),rim,.0016,color)
 rack.set_meta("basket_bounds",AABB(Vector3(center.x-half.x,bottom,center.y-half.y),Vector3(half.x*2,top-bottom,half.y*2)))

func _sink_flat_plate(parent: Node3D, title: String, dimensions: Vector2, radius: float, center: Vector3, color: Color) -> MeshInstance3D:
 var contour: PackedVector3Array = _rounded_ring(dimensions.x,dimensions.y,radius,0.0)
 var vertices := PackedVector3Array([Vector3.ZERO])
 for point in contour: vertices.append(Vector3(point.x-0.75,0,point.z-0.02))
 var indices := PackedInt32Array()
 for i in range(contour.size()):indices.append_array([0,i+1,(i+1)%contour.size()+1])
 var arrays: Array=[];arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices
 var normals := PackedVector3Array();normals.resize(vertices.size());normals.fill(Vector3.UP)
 arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_INDEX]=indices
 var mesh := ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var plate := MeshInstance3D.new();plate.name=title;plate.mesh=mesh;plate.position=center
 var material := _material(color,0.0,0.32);material.cull_mode=BaseMaterial3D.CULL_DISABLED
 plate.material_override=material;parent.add_child(plate)
 return plate

func _move_rack_drain(parent: Node3D, color: Color) -> void:
 _sink_flat_plate(parent,"SK004CoverShadow",Vector2(0.132,0.070),0.002,Vector3(0.75,0.6882,-0.160),color.darkened(0.30))
 var cover := _sink_flat_plate(parent,"SK004FlushDrainCover",Vector2(0.128,0.066),0.0015,Vector3(0.75,0.6886,-0.160),color.darkened(0.10))
 cover.set_meta("flush_height",0.6886)
 _sink_flat_plate(parent,"SK004DrainGripSlot",Vector2(0.088,0.012),0.001,Vector3(0.75,0.689,-0.160),Color("424740"))
 for x in [-0.054,0.054]:
  for z in [-0.022,0.022]:
   _cylinder(parent,Vector3(0.75+x,0.689,-0.160+z),0.0026,0.001,Color("89908a"))
 parent.set_meta("drain_floor_height",0.688)
 parent.set_meta("main_floor_height",0.695)

func _sk004_square_rack(parent: Node3D) -> void:
 # Narrower than the recess at every height: no wire passes through the sink.
 var center := Vector2(0.75,-0.150)
 var half := Vector2(0.120,0.027)
 var bottom: float=0.805
 var top: float=0.865
 var color := Color("b5c0c4")
 for y in [bottom,(bottom+top)*0.5,top]:
  var contour: Array[Vector3] = []
  var radius: float = 0.008
  for corner in range(4):
   var angle: float = float(corner)*PI*0.5
   var pivot := Vector2(half.x-radius,half.y-radius)*Vector2(1.0 if corner in [0,3] else -1.0,1.0 if corner in [0,1] else -1.0)
   for segment in range(9):
    var theta: float = angle+float(segment)*PI/16.0
    var point := pivot+Vector2(cos(theta),sin(theta))*radius
    contour.append(Vector3(center.x+point.x,y,center.y+point.y))
  for i in range(contour.size()):
   _pipe(parent,contour[i],contour[(i+1)%contour.size()],0.0015,color)
 for z in [-0.013,0.0,0.013]:
  _pipe(parent,Vector3(center.x-half.x,bottom,center.y+z),Vector3(center.x+half.x,bottom,center.y+z),0.0011,color)
 for i in range(13):
  var x: float=center.x-half.x+float(i)*half.x*2.0/12.0
  _pipe(parent,Vector3(x,bottom,center.y-half.y),Vector3(x,bottom,center.y+half.y),0.0012,color)
  if i%2 == 0:
   for z in [-half.y,half.y]:
    _pipe(parent,Vector3(x,bottom,center.y+z),Vector3(x,top,center.y+z),0.0012,color)
 for side in [-1,1]:
  for z in [-0.172,-0.128]:
   _pipe(parent,Vector3(center.x+side*0.118,top,z),Vector3(center.x+side*0.118,0.873,z),0.0012,color)
   _pipe(parent,Vector3(center.x+side*0.118,0.873,z),Vector3(center.x+side*0.135,0.873,z),0.0012,color)
 parent.set_meta("basket_bounds",AABB(Vector3(center.x-half.x,bottom,center.y-half.y),Vector3(half.x*2,top-bottom,half.y*2)))

func _sink_rack(parent: Node3D, center: Vector2, dimensions: Vector2, height: float) -> void:
 var color := Color("b5c0c4")
 for x in [-0.5,0.5]:
  _pipe(parent,Vector3(center.x+x*dimensions.x,height,center.y-dimensions.y*0.5),Vector3(center.x+x*dimensions.x,height,center.y+dimensions.y*0.5),0.0025,color)
 for z in [-0.5,0.5]:
  _pipe(parent,Vector3(center.x-dimensions.x*0.5,height,center.y+z*dimensions.y),Vector3(center.x+dimensions.x*0.5,height,center.y+z*dimensions.y),0.0025,color)
 for i in range(9):
  var z: float = center.y-dimensions.y*0.5+dimensions.y*float(i)/8.0
  _pipe(parent,Vector3(center.x-dimensions.x*0.5,height,z),Vector3(center.x+dimensions.x*0.5,height,z),0.0018,color)
 for x in [-0.5,0.5]:
  for z in [-0.5,0.5]:
   _pipe(parent,Vector3(center.x+x*dimensions.x,height,center.y+z*dimensions.y),Vector3(center.x+x*dimensions.x,height+0.026,center.y+z*dimensions.y),0.002,color)
 for z in [-0.5,0.5]:
  _pipe(parent,Vector3(center.x-dimensions.x*0.5,height+0.036,center.y+z*dimensions.y),Vector3(center.x+dimensions.x*0.5,height+0.036,center.y+z*dimensions.y),0.002,color)
 for x in [-0.5,0.5]:
  _pipe(parent,Vector3(center.x+x*dimensions.x,height+0.036,center.y-dimensions.y*0.5),Vector3(center.x+x*dimensions.x,height+0.036,center.y+dimensions.y*0.5),0.002,color)
 for i in range(13):
  var x: float = center.x-dimensions.x*0.5+dimensions.x*float(i)/12.0
  for z in [-0.5,0.5]:
   _pipe(parent,Vector3(x,height,center.y+z*dimensions.y),Vector3(x,height+0.036,center.y+z*dimensions.y),0.0013,color)

func _sink_outline(width: float, depth: float, radius: float, height: float, variant: int, shaped: bool = true) -> PackedVector3Array:
 width *= SINK_SIZES[variant].x/0.64
 depth *= SINK_SIZES[variant].y/0.46
 var corners: PackedVector3Array = _rounded_ring(width,depth,radius,height)
 var points := PackedVector3Array()
 # Straight rear edges need vertices too: the former corner-only mesh had no
 # centre vertices to form the G76's distinctive raised rear shoulder.
 var subdivisions: int = 128 if variant in [0,3] else 32
 for i in range(corners.size()):
  for sub in range(subdivisions):
   var point: Vector3 = corners[i].lerp(corners[(i+1)%corners.size()],float(sub)/float(subdivisions))
   if variant in [0,2,3] and shaped:
    var t: float = clampf(absf(point.x-0.75)/(0.145 if variant == 3 else 0.125),0.0,1.0)
    # The outer flange stays rectangular. The rear shoulders of the inner
    # opening come forward; only the middle pocket returns toward the rear.
    var rear_weight: float = smoothstep(0.22,0.44,(0.02-point.z)/depth)
    point.z += (0.048-0.046*0.5*(1.0+cos(t*PI)))*rear_weight
   if variant in [1,4,5] and shaped:
    var rear_weight: float = smoothstep(0.22,0.44,(0.02-point.z)/depth)
    var pocket: float = 1.0-smoothstep(0.11,0.17,absf(point.x-SINK_CENTER_X))
    # Broad continuous tap ledge at both sides, central recessed rack pocket.
    if variant == 4:
     var channel: float = 1.0-smoothstep(0.130,0.145,absf(point.x-SINK_CENTER_X))
     point.z += (0.095-0.095*channel)*rear_weight
    else:
     point.z += (0.070-0.035*pocket)*rear_weight
   points.append(point)
 return points

func _rebuild_worktop(variant: int) -> void:
 var group: Node3D = _groups[0]
 for child in group.get_children():
  group.remove_child(child)
  child.queue_free()
 _materials[0].clear()
 var boundary: PackedVector3Array = _sink_outline(0.628,0.448,0.04,0.8645,variant,false)
 var center := Vector2(SINK_CENTER_X,0.02)
 var outline: Array[Vector2] = []
 for point in boundary: outline.append(Vector2(point.x+SINK_SHIFT_X,point.z))
 # Add the four outer worktop corner rays so no tabletop corner gets clipped.
 for corner in [Vector2(-WORKTOP_WIDTH*0.5,-0.326),Vector2(WORKTOP_WIDTH*0.5,-0.326),Vector2(WORKTOP_WIDTH*0.5,0.326),Vector2(-WORKTOP_WIDTH*0.5,0.326)]:
  for i in range(boundary.size()):
   var a: Vector2 = Vector2(boundary[i].x+SINK_SHIFT_X,boundary[i].z)
   var b: Vector2 = Vector2(boundary[(i+1)%boundary.size()].x+SINK_SHIFT_X,boundary[(i+1)%boundary.size()].z)
   var hit: Variant = Geometry2D.segment_intersects_segment(center,corner,a,b)
   if hit != null:
    outline.append(hit)
    break
 outline.sort_custom(func(a: Vector2,b: Vector2): return (a-center).angle() < (b-center).angle())
 var vertices := PackedVector3Array()
 var normals := PackedVector3Array()
 var indices := PackedInt32Array()
 for point in outline:
  var direction: Vector2 = point-center
  var tx: float = ((WORKTOP_WIDTH*0.5 if direction.x>0 else -WORKTOP_WIDTH*0.5)-center.x)/direction.x if absf(direction.x)>0.00001 else INF
  var tz: float = ((0.326 if direction.y>0 else -0.326)-center.y)/direction.y if absf(direction.y)>0.00001 else INF
  var outer: Vector2 = center+direction*minf(tx,tz)
  vertices.append(Vector3(point.x,WORKTOP_HEIGHT,point.y))
  vertices.append(Vector3(outer.x,WORKTOP_HEIGHT,outer.y))
  normals.append_array([Vector3.UP,Vector3.UP])
 for i in range(outline.size()):
  var next: int = (i+1)%outline.size()
  indices.append_array([i*2,i*2+1,next*2,i*2+1,next*2+1,next*2])
 var arrays: Array = []
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices
 arrays[Mesh.ARRAY_NORMAL]=normals
 arrays[Mesh.ARRAY_INDEX]=indices
 var mesh := ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var top := MeshInstance3D.new()
 top.name = "WorktopMatchedSinkCutout"
 top.mesh=mesh
 var material := _material(Color("f7f7f3"),0.0,0.32)
 material.cull_mode=BaseMaterial3D.CULL_DISABLED
 top.material_override=material
 group.add_child(top)
 _materials[0].append({"material":material,"color":Color("f7f7f3")})
 for z in [-0.324,0.324]:
  _box(group,Vector3(WORKTOP_WIDTH,COUNTER_THICKNESS,0.004),Vector3(0,WORKTOP_HEIGHT-COUNTER_THICKNESS*0.5,z),Color("f7f7f3"),0,0.0,false)
 for x in [-WORKTOP_WIDTH*0.5+0.002,WORKTOP_WIDTH*0.5-0.002]:
  _box(group,Vector3(0.004,COUNTER_THICKNESS,WORKTOP_DEPTH),Vector3(x,WORKTOP_HEIGHT-COUNTER_THICKNESS*0.5,0),Color("f7f7f3"),0,0.0,false)

func _build_move_rack_basin(parent: Node3D, color: Color, variant: int = 4) -> void:
 # Independent shell: the raised rear shoulders end at the bowl wall, not
 # at the floor. A plain rectangular floor prevents false pillars/creases.
 var rings: Array[PackedVector3Array] = []
 for spec in [Vector4(.640,.460,.035,.875),Vector4(.616,.436,.026,.871),Vector4(.602,.422,.024,.854),Vector4(.592,.412,.025,.831),Vector4(.590,.410,.030,.710),Vector4(.586,.406,.034,.697),Vector4(.580,.400,.038,.688)]:
  var contour: PackedVector3Array = _sink_outline(spec.x,spec.y,spec.z,spec.w,variant,false)
  var row: int = rings.size()
  if row >= 2:
   for i in range(contour.size()):
    var point: Vector3 = contour[i]
    var rear: float = smoothstep(.18,.42,(.02-point.z)/(spec.y*SINK_SIZES[variant].y/.46))
    var shoulder: float = smoothstep(.126,.147,absf(point.x-.75))
    point.z += .095*shoulder*rear
    contour[i] = point
  rings.append(contour)
 var vertices := PackedVector3Array()
 var normals := PackedVector3Array()
 var indices := PackedInt32Array()
 var count: int = rings[0].size()
 for row in range(rings.size()):
  for i in range(count):
   var tangent: Vector3 = rings[row][(i+1)%count]-rings[row][(i+count-1)%count]
   var slope: Vector3 = rings[mini(row+1,rings.size()-1)][i]-rings[maxi(row-1,0)][i]
   var normal: Vector3 = tangent.cross(slope).normalized()
   if normal.y < 0: normal = -normal
   vertices.append(rings[row][i]);normals.append(Vector3.UP if row == rings.size()-1 else normal)
 for row in range(rings.size()-1):
  for i in range(count):
   var j: int = (i+1)%count
   indices.append_array([row*count+i,row*count+j,(row+1)*count+i,row*count+j,(row+1)*count+j,(row+1)*count+i])
 # Triangulate the concave floor in its own plane. A centre fan over a
 # concave outline creates overlapping triangles and false diagonal ridges.
 var floor_outline := PackedVector2Array()
 var floor_start: int = vertices.size()
 for point in rings[-1]:
  floor_outline.append(Vector2(point.x,point.z))
  vertices.append(point);normals.append(Vector3.UP)
 var floor_indices: PackedInt32Array = Geometry2D.triangulate_polygon(floor_outline)
 for index in floor_indices: indices.append(floor_start+index)
 var arrays: Array = [];arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_INDEX]=indices
 var mesh := ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var bowl := MeshInstance3D.new();bowl.name="RecessedBasinBowl";bowl.mesh=mesh
 var material := _material(color,0.0,.38);material.cull_mode=BaseMaterial3D.CULL_DISABLED
 bowl.material_override=material;parent.add_child(bowl)
 _materials[4].append({"material":material,"color":color})

func _build_stainless_m_basin(parent: Node3D, color: Color, variant: int = 0) -> void:
 var rings: Array[PackedVector3Array] = []
 for spec in [Vector4(.640,.460,.045,.875),Vector4(.628,.448,.043,.874),Vector4(.610,.430,.040,.862),Vector4(.604,.424,.039,.850),Vector4(.598,.418,.039,.825),Vector4(.589,.409,.039,.745),Vector4(.585,.405,.038,.720),Vector4(.580,.400,.040,.702),Vector4(.570,.390,.044,.690),Vector4(.558,.378,.048,.684)]:
  var contour: PackedVector3Array = _sink_outline(spec.x,spec.y,spec.z,spec.w,variant,false)
  if rings.size() >= 2:
   for i in range(contour.size()):
    var point: Vector3 = contour[i]
    var t: float = clampf((absf(point.x-.75)-(.025 if variant == 3 else .065))/(.110 if variant == 3 else .090),0.0,1.0)
    var shoulder: float = t*t*t*(t*(t*6.0-15.0)+10.0)
    var rear: float = smoothstep(.22,.44,(.02-point.z)/(spec.y*SINK_SIZES[variant].y/.46))
    point.z += (.065 if variant == 3 else .058)*shoulder*rear
    contour[i]=point
  rings.append(contour)
 var vertices:=PackedVector3Array();var normals:=PackedVector3Array();var indices:=PackedInt32Array()
 var count: int=rings[0].size()
 for row in range(rings.size()):
  for i in range(count):
   var tangent: Vector3=rings[row][(i+1)%count]-rings[row][(i+count-1)%count]
   var slope: Vector3=rings[mini(row+1,rings.size()-1)][i]-rings[maxi(row-1,0)][i]
   var normal: Vector3=tangent.cross(slope).normalized()
   if normal.y<0:normal=-normal
   vertices.append(rings[row][i]);normals.append(Vector3.UP if row==rings.size()-1 else normal)
 for row in range(rings.size()-1):
  for i in range(count):
   var j: int=(i+1)%count
   indices.append_array([row*count+i,row*count+j,(row+1)*count+i,row*count+j,(row+1)*count+j,(row+1)*count+i])
 var start: int=vertices.size();var outline:=PackedVector2Array()
 for point in rings[-1]:
  vertices.append(point);normals.append(Vector3.UP);outline.append(Vector2(point.x,point.z))
 for index in Geometry2D.triangulate_polygon(outline):indices.append(start+index)
 var arrays: Array=[];arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_INDEX]=indices
 var mesh:=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var bowl:=MeshInstance3D.new();bowl.name="RecessedBasinBowl";bowl.mesh=mesh
 var material:=_material(color,0.82,.27);material.cull_mode=BaseMaterial3D.CULL_DISABLED
 bowl.material_override=material;parent.add_child(bowl)
 _materials[4].append({"material":material,"color":color})

func _basin_bowl(parent: Node3D, color: Color, steel: bool, variant: int) -> void:
 # Reuse the exact approved vertices; avoid triangulating dense bowls on entry.
 if use_baked_basins:
  var mesh:=load("res://Levels/Level4/Assets/Geometry/basin-%d.res"%variant) as ArrayMesh
  if mesh!=null:
   var bowl:=MeshInstance3D.new();bowl.name="RecessedBasinBowl";bowl.mesh=mesh
   var surface: Dictionary=BASIN_GEOMETRY.data[str(variant)]
   var material:=_material(color,float(surface.metallic),float(surface.roughness))
   material.cull_mode=BaseMaterial3D.CULL_DISABLED;bowl.material_override=material;parent.add_child(bowl)
   _materials[4].append({"material":material,"color":color})
   return
 if variant in [0,3]:
  _build_stainless_m_basin(parent,color,variant)
  return
 if variant in [1,4,5]:
  _build_move_rack_basin(parent,color,variant)
  return
 # Rounded lip, vertical-to-sloping walls and a genuinely recessed floor.
 var bowl_width: float = 0.600
 var bowl_depth: float = 0.420
 var rings: Array = [
  _sink_outline(0.64,0.46,0.045,0.875,variant,false),
  _sink_outline(0.625,0.445,0.043,0.873,variant),
  _sink_outline(bowl_width,bowl_depth,0.047,0.858,variant),
  _sink_outline(bowl_width-0.025,bowl_depth-0.025,0.053,0.718,variant),
  _sink_outline(bowl_width-0.060,bowl_depth-0.060,0.060,0.684,variant)]
 if variant == 4:
  # Outer rim, recessed rear shelf, then the main bowl. The rack sits above
  # the shelf; only its narrow centre notch continues down to the drain.
  rings = [
   _sink_outline(0.640,0.460,0.040,0.875,variant,false),
   _sink_outline(0.612,0.430,0.027,0.868,variant,false),
   _sink_outline(0.600,0.418,0.025,0.858,variant,false),
   _sink_outline(0.600,0.418,0.025,0.855,variant),
   _sink_outline(0.590,0.408,0.025,0.836,variant),
   _sink_outline(0.578,0.392,0.025,0.714,variant),
   _sink_outline(0.560,0.380,0.025,0.684,variant)]
 var vertices := PackedVector3Array()
 var normals := PackedVector3Array()
 var colors := PackedColorArray()
 var indices := PackedInt32Array()
 var shades: Array[float] = [1.0,1.0,1.0,1.0,1.0]
 var count: int = rings[0].size()
 for row in range(rings.size()):
  for i in range(count):
   var point: Vector3 = rings[row][i]
   vertices.append(point)
   var tangent: Vector3 = rings[row][(i+1)%count]-rings[row][(i-1+count)%count]
   var slope: Vector3 = rings[mini(row+1,rings.size()-1)][i]-rings[maxi(row-1,0)][i]
   var surface_normal: Vector3 = tangent.cross(slope).normalized()
   if surface_normal.y < 0.0: surface_normal = -surface_normal
   normals.append(surface_normal if variant == 4 else Vector3.UP if row in [0,1,4] else Vector3((0.75-point.x)*4.0,0.40 if row == 2 else 0.18,(0.02-point.z)*4.0).normalized())
   colors.append(color)
 for row in range(rings.size()-1):
  for i in range(count):
   var next: int = (i+1)%count
   indices.append_array([row*count+i,row*count+next,(row+1)*count+i,row*count+next,(row+1)*count+next,(row+1)*count+i])
 if variant == 4:
  # The rear notch is open to the bowl all the way down. Its floor slopes
  # continuously to the low drain: no front wall, curb or raised platform.
  var previous: int = (rings.size()-1)*count
  for layer in range(2):
   var start: int = vertices.size()
   var half := Vector2(0.084,0.027) if layer == 0 else Vector2(0.074,0.024)
   var radius: float = 0.002
   for i in range(count):
    var outer: Vector3 = rings[-1][i]
    var direction := Vector2(outer.x-0.75,outer.z+0.065)
    var low: float=0.0;var high: float=1.0
    for iteration in range(24):
     var t: float=(low+high)*0.5
     var q: Vector2=(direction*t).abs()-(half-Vector2.ONE*radius)
     var distance: float=q.max(Vector2.ZERO).length()+minf(maxf(q.x,q.y),0.0)-radius
     if distance>0:high=t
     else:low=t
    var factor: float=(low+high)*0.5
    vertices.append(Vector3(0.75+direction.x*factor,0.674 if layer==0 else 0.666,-0.065+direction.y*factor))
    normals.append(Vector3.UP);colors.append(color)
   for i in range(count):
    var next: int=(i+1)%count
    indices.append_array([previous+i,previous+next,start+i,previous+next,start+next,start+i])
   previous=start
  var center: int=vertices.size()
  vertices.append(Vector3(0.75,0.666,-0.065));normals.append(Vector3.UP);colors.append(color)
  for i in range(count):indices.append_array([center,previous+i,previous+(i+1)%count])
 else:
  var center: int=vertices.size()
  vertices.append(Vector3(0.75,0.684,-0.12));normals.append(Vector3.UP);colors.append(color)
  for i in range(count):indices.append_array([center,(rings.size()-1)*count+i,(rings.size()-1)*count+(i+1)%count])
 var arrays: Array = []
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX] = vertices
 arrays[Mesh.ARRAY_NORMAL] = normals
 arrays[Mesh.ARRAY_COLOR] = colors
 arrays[Mesh.ARRAY_INDEX] = indices
 var mesh := ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var bowl := MeshInstance3D.new()
 bowl.name = "RecessedBasinBowl"
 bowl.mesh = mesh
 var material := _material(Color.WHITE,0.88 if steel else 0.0,0.19 if steel else 0.30)
 material.vertex_color_use_as_albedo = true
 material.cull_mode = BaseMaterial3D.CULL_DISABLED
 bowl.material_override = material
 parent.add_child(bowl)
 _materials[4].append({"material":material,"color":Color.WHITE})

func _faucet_tube(parent: Node3D, path: PackedVector3Array, radii: PackedVector2Array, color: Color) -> void:
 # One continuous smooth surface instead of intersecting capped cylinders.
 var vertices := PackedVector3Array()
 var normals := PackedVector3Array()
 var indices := PackedInt32Array()
 const SIDES: int = 48
 for row in range(path.size()):
  var tangent: Vector3 = (path[mini(row+1,path.size()-1)]-path[maxi(row-1,0)]).normalized()
  var side: Vector3 = Vector3.UP if parent == _groups[1] else Vector3.RIGHT
  var up: Vector3 = tangent.cross(side).normalized()
  for i in range(SIDES):
   var angle: float = TAU*float(i)/float(SIDES)
   var normal: Vector3 = (side*cos(angle)/maxf(radii[row].x,0.0001)+up*sin(angle)/maxf(radii[row].y,0.0001)).normalized()
   vertices.append(path[row]+side*cos(angle)*radii[row].x+up*sin(angle)*radii[row].y)
   normals.append(normal)
 for row in range(path.size()-1):
  for i in range(SIDES):
   var next: int = (i+1)%SIDES
   indices.append_array([row*SIDES+i,(row+1)*SIDES+i,row*SIDES+next,row*SIDES+next,(row+1)*SIDES+i,(row+1)*SIDES+next])
 var arrays: Array = []
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices
 arrays[Mesh.ARRAY_NORMAL]=normals
 arrays[Mesh.ARRAY_INDEX]=indices
 var mesh := ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var surface := MeshInstance3D.new()
 surface.mesh=mesh
 var ceramic: bool = color.r > 0.95 and color.g > 0.95
 var matte_black: bool = color.r < 0.20 and color.g < 0.20
 var material := _material(color,0.05 if ceramic or matte_black else 0.78,0.48 if matte_black else (0.30 if ceramic else 0.18))
 material.cull_mode=BaseMaterial3D.CULL_DISABLED
 material.clearcoat_enabled=true
 material.clearcoat=0.45
 material.clearcoat_roughness=0.15
 surface.material_override=material
 parent.add_child(surface)
 _materials[1 if parent == _groups[1] else 5].append({"material":material,"color":color})

func _faucet_path(parent: Node3D, base: Vector3, points: Array, radius: Vector2, color: Color) -> void:
 var path := PackedVector3Array()
 var radii := PackedVector2Array()
 for i in range(points.size()-1):
  for j in range(12):
   var t: float = float(j)/12.0
   var a: Vector3 = points[maxi(0,i-1)]
   var b: Vector3 = points[i]
   var c: Vector3 = points[i+1]
   var d: Vector3 = points[mini(points.size()-1,i+2)]
   path.append(base+0.5*((2.0*b)+(-a+c)*t+(2.0*a-5.0*b+4.0*c-d)*t*t+(-a+3.0*b-3.0*c+d)*t*t*t))
   radii.append(radius)
 path.append(base+Vector3(points[-1]));radii.append(radius)
 _faucet_tube(parent,path,radii,color)

func _finish_faucet_materials(option: int) -> void:
 # Match the photographic chrome / matte-black families consistently, including fittings.
 for child in _groups[5].get_children():
  if child is MeshInstance3D and child.material_override is StandardMaterial3D:
   var mat := child.material_override as StandardMaterial3D
   if mat.albedo_color.r < 0.15: continue # outlet / sensor inset
   mat.metallic = 0.05 if option in [3,4] else 0.78
   mat.roughness = 0.36 if option in [3,4] else 0.20
   if child.mesh is CylinderMesh: child.mesh.radial_segments = 64

func _faucet_mount() -> Vector3:
 # Source cards place stainless M taps at the right, G/composite taps at the left.
 var offsets: Array[float] = [0.21,-0.21,-0.23,-0.23,-0.23,0.18]
 var rear_edge: float = 0.02-SINK_SIZES[_sink_variant()].y*0.5
 return Vector3(SINK_CENTER_X+offsets[_variant(0)],0.875,rear_edge+0.032)

func _build_faucet(option: int) -> void:
 var faucet: Node3D = _groups[5]
 var color := Color("24272a") if option in [3,4] else Color("e3e7e9")
 var base: Vector3 = _faucet_mount()
 faucet.set_meta("mount_position",base)
 faucet.set_meta("construction",["long_mixer","purifier_shower","sensor_chrome","round_black","sensor_black","short_mixer","dedicated_purifier","pullout_shower"][option])
 _cylinder(faucet,base+Vector3(0,0.003,0),0.026,0.006,color)
 if option in [2,3,4]:
  # A true round-neck arch: straight riser, tangent semicircle, downward nozzle.
  _cylinder(faucet,base+Vector3(0,0.075,0),0.023,0.15,color)
  var path := PackedVector3Array();var radii := PackedVector2Array()
  path.append(base+Vector3(0,0.13,0));radii.append(Vector2(0.010,0.010))
  path.append(base+Vector3(0,0.245,0));radii.append(Vector2(0.010,0.010))
  for i in range(65):
   var angle: float = PI*float(i)/64.0
   path.append(base+Vector3(0,0.245+sin(angle)*0.105,0.105-cos(angle)*0.105))
   radii.append(Vector2(0.010,0.010))
  path.append(base+Vector3(0,0.205,0.210));radii.append(Vector2(0.010,0.010))
  _faucet_tube(faucet,path,radii,color)
  _pipe(faucet,base+Vector3(0.018,0.075,0),base+Vector3(0.045,0.075,0),0.012,color)
  _pipe(faucet,base+Vector3(0.045,0.075,0),base+Vector3(0.045,0.145,0),0.003,color)
  if option in [2,4]: _detail(faucet,Vector3(0.012,0.018,0.003),base+Vector3(0,0.059,0.023),Color("101b20"))
  _pipe(faucet,base+Vector3(0,0.204,0.210),base+Vector3(0,0.203,0.210),0.008,Color("172126"))
  return
 if option == 6:
  _cylinder(faucet,base+Vector3(0,0.13,0),0.016,0.26,color)
  _faucet_path(faucet,base,[Vector3(0,0.245,0),Vector3(0,0.245,0.085),Vector3(0,0.240,0.125),Vector3(0,0.218,0.135)],Vector2(0.005,0.005),color)
  _pipe(faucet,base+Vector3(0.014,0.055,0),base+Vector3(0.034,0.055,0),0.009,color)
  _pipe(faucet,base+Vector3(0.034,0.055,0),base+Vector3(0.034,0.105,0),0.003,color)
  return
 var body_points := PackedVector3Array()
 var body_radii := PackedVector2Array()
 for spec in [Vector2(0,0.021),Vector2(0.004,0.023),Vector2(0.010,0.022),Vector2(0.118,0.022),Vector2(0.130,0.0215),Vector2(0.134,0.020)]:
  body_points.append(base+Vector3(0,spec.x,0));body_radii.append(Vector2(spec.y,spec.y))
 _faucet_tube(faucet,body_points,body_radii,color)
 _cylinder(faucet,base+Vector3(0,0.139,0),0.020,0.010,color)
 _cylinder(faucet,base+Vector3(0,0.147,0),0.009,0.008,color)
 # Slim lever over the cartridge; beveled ends rather than a giant oval paddle.
 _faucet_path(faucet,base,[Vector3(0,0.149,-0.010),Vector3(0,0.152,0.075)],Vector2(0.010,0.0025),color)
 if option in [0,5]:
  var reach: float = 0.235 if option == 0 else 0.175
  var p0 := Vector3(0,0.060,0.014)
  var p1 := Vector3(0,0.085,0.060)
  var p2 := Vector3(0,0.183 if option == 0 else 0.133,reach-0.045)
  var p3 := Vector3(0,0.172 if option == 0 else 0.115,reach)
  var points := PackedVector3Array();var radii := PackedVector2Array()
  for i in range(65):
   var t: float = float(i)/64.0;var u: float = 1.0-t
   points.append(base+p0*u*u*u+3.0*p1*u*u*t+3.0*p2*u*t*t+p3*t*t*t)
   radii.append(Vector2(0.0085,0.0085))
  # Outlet bends continuously into the aerator rather than attaching a large cylinder.
  for i in range(1,17):
   var t: float = float(i)/16.0
   points.append(base+p3+Vector3(0,-0.012*(1.0-cos(t*PI/2)),0.012*sin(t*PI/2)))
   radii.append(Vector2(0.0085,0.0085))
  _faucet_tube(faucet,points,radii,color)
  var tip: Vector3 = base+p3+Vector3(0,-0.012,0.012)
  _pipe(faucet,tip,tip+Vector3(0,-0.005,0),0.010,color)
  _pipe(faucet,tip+Vector3(0,-0.0055,0),tip+Vector3(0,-0.006,0),0.0075,Color("1e2a30"))
 else:
  # A single tapered shower spout, without the previous overlapping barrel meshes.
  var reach: float = 0.230 if option == 1 else 0.205
  var path := PackedVector3Array();var radii := PackedVector2Array()
  for i in range(65):
   var t: float = float(i)/64.0
   path.append(base+Vector3(0,0.085+0.019*sin(t*PI*0.5),0.010+(reach-0.010)*t))
   var radius: float = lerpf(0.012,0.017,smoothstep(0.45,0.82,t))
   if t>0.94: radius-=0.002*smoothstep(0.94,1.0,t)
   radii.append(Vector2(radius,radius*0.75))
  _faucet_tube(faucet,path,radii,color)
  var cap := MeshInstance3D.new();var sphere := SphereMesh.new()
  sphere.radius=1.0;sphere.height=2.0;sphere.radial_segments=48;sphere.rings=24
  cap.mesh=sphere;cap.scale=Vector3(0.015,0.01125,0.002)
  cap.position=base+Vector3(0,0.104,reach)
  cap.material_override=_material(color,0.78,0.20);faucet.add_child(cap)
  var nozzle := base+Vector3(0,0.093,reach-0.015)
  _pipe(faucet,nozzle,nozzle+Vector3(0,-0.008,0),0.009,color if option == 1 else Color("222a2e"))
  _pipe(faucet,nozzle+Vector3(0,-0.008,0),nozzle+Vector3(0,-0.009,0),0.0065,Color("172126"))
  if option == 1: _detail(faucet,Vector3(0.008,0.002,0.014),base+Vector3(0,0.118,reach-0.035),Color("53636a"))

func _hood_piece(parent: Node3D, title: String, dim: Vector3, pos: Vector3, color: Color, bevel: float = 0.004) -> MeshInstance3D:
 var piece := _box(parent,dim,pos,color,2,0.65,false)
 piece.name = title
 piece.mesh = BeveledBox.create(dim,minf(bevel,minf(dim.x,minf(dim.y,dim.z))*0.2))
 return piece

func _build_hood(v: int) -> void:
 # Dimensions follow the six user-supplied reference drawings (metres).
 var hood: Node3D = _groups[2]
 var widths: Array[float]=[.900,.900,.900,.900,.750,.900]
 var depths: Array[float]=[.600,.600,.600,.600,.600,.650]
 var thicknesses: Array[float]=[.063,.060,.070,.060,.060,.060]
 var heights: Array[float]=[.600,.600,.600,.400,.540,.600]
 var width: float=widths[v];var depth: float=depths[v];var thickness: float=thicknesses[v]
 var height: float=heights[v];var x: float=HOOD_CENTER_X;var bottom: float=HOOD_BOTTOM
 var rear: float=MOUNT_WALL_FRONT;var z: float=rear+depth*.5
 var color:=Color("252b2e") if v==1 else Color("c4cdd0")
 hood.set_meta("mount_wall_front",rear);hood.set_meta("mount_top",bottom+height);hood.set_meta("mount_center_x",x)
 hood.set_meta("construction",["hotto_clean","smart","stylish","thin","boot_sirocco","side"][v])
 hood.set_meta("canopy_thickness",thickness)
 hood.set_meta("reference_dimensions",Vector3(width,height+thickness,depth))
 _hood_piece(hood,"MountedHoodCanopy",Vector3(width,thickness,depth),Vector3(x,bottom-thickness*.5,z),color,.003)
 if v in [0,1,3]:
  var cover_depth: float=.350 if v==3 else .375
  var cover_width: float=width-.040
  _hood_piece(hood,"ThinHoodShallowCover" if v==3 else "WallHoodBroadCover",Vector3(cover_width,height,cover_depth),Vector3(x,bottom+height*.5,rear+cover_depth*.5),color,.002)
  hood.set_meta("single_canopy",true)
 elif v in [2,5]:
  var duct_width: float=.300 if v==2 else .420
  var duct_depth: float=.320 if v==2 else .330
  _hood_piece(hood,"CenterHoodNarrowChimney" if v==2 else "SideHoodFullDuct",Vector3(duct_width,height,duct_depth),Vector3(x,bottom+height*.5,rear+duct_depth*.5),color,.002)
  # Flush seam marks the telescoping sleeve without a second bulky box.
  _detail(hood,Vector3(duct_width-.006,.002,.001),Vector3(x,bottom+height-.110,rear+duct_depth+.001),color.darkened(.22),.5)
  if v==2:
   for side in [-1,1]:
    for row in range(3):
     _detail(hood,Vector3(.082,.004,.001),Vector3(x+side*.085,bottom+height-.040-row*.012,rear+duct_depth+.001),Color("485356"),.2)
 else:
  _hood_boot_body(hood,x,bottom,color)
 var underside: float=bottom-thickness
 _hood_piece(hood,"HoodIntakeRecess",Vector3(width-.065,.006,depth-.070),Vector3(x,underside-.001,z),Color("20292e"),.001)
 # Two recessed filters, their surrounding frame and release tabs.
 var filter_width: float=(width-.120)*.5
 var filter_depth: float=depth-.180
 for side in [-1,1]:
  var px: float=x+side*(filter_width*.5+.008)
  _hood_piece(hood,"HoodFilterFrame",Vector3(filter_width,.010,filter_depth),Vector3(px,underside-.006,z+.025),Color("aeb9bc"),.002)
  _hood_piece(hood,"HoodFilterMesh",Vector3(filter_width-.018,.003,filter_depth-.018),Vector3(px,underside-.012,z+.025),Color("59676d"),.001)
  for row in range(22):
   _detail(hood,Vector3(filter_width-.024,.0015,.002),Vector3(px,underside-.014,z+.025-filter_depth*.45+row*filter_depth*.90/21.0),Color("bac3c6"),.45)
  for column in range(14):
   _detail(hood,Vector3(.0015,.0015,filter_depth-.024),Vector3(px-filter_width*.44+column*filter_width*.88/13.0,underside-.015,z+.025),Color("87969c"),.45)
  _hood_piece(hood,"FilterReleaseTab",Vector3(.035,.006,.012),Vector3(px,underside-.015,z+filter_depth*.5+.010),color,.001)
 for px in [-width*.5+.014,width*.5-.014]:
  _hood_piece(hood,"IntakeSideRail",Vector3(.028,.016,depth),Vector3(x+px,underside-.004,z),color,.002)
 for pz in [-depth*.5+.014,depth*.5-.014]:
  _hood_piece(hood,"IntakeEdgeRail",Vector3(width-.056,.016,.028),Vector3(x,underside-.004,z+pz),color,.002)
 var control_position:=Vector3(x,bottom-thickness*.5,rear+depth+.002)
 if v==4:control_position=Vector3(x+.190,bottom+.060,rear+.535)
 var control:=_hood_piece(hood,"HoodControlPanel",Vector3(.160,.022,.003),control_position,Color("18272e"),.001)
 if v==4:control.rotation.x=-.75
 for i in range(5):
  var dot:=_hood_piece(hood,"HoodControlKey",Vector3(.007,.005,.002),Vector3.ZERO,Color("e4edf0"),.0005)
  dot.reparent(control,false);dot.position=Vector3(-.052+i*.026,0,.003)
 for side in [-1,1]:
  var pos:=Vector3(x+side*width*.33,underside-.015,rear+.075)
  var lamp: MeshInstance3D
  if v in [2,5]:
   lamp=MeshInstance3D.new();lamp.name="HoodTaskLight";var disc:=CylinderMesh.new();disc.top_radius=.026;disc.bottom_radius=.026;disc.height=.004;disc.radial_segments=32;lamp.mesh=disc;lamp.position=pos;hood.add_child(lamp)
  else:lamp=_hood_piece(hood,"HoodTaskLight",Vector3(.075,.004,.032),pos,Color("fff0cb"),.002)
  lamp.name="HoodTaskLightLeft" if side<0 else "HoodTaskLightRight"
  var light_material:=_material(Color("fff0cb"),0.0,.3);light_material.emission_enabled=true;light_material.emission=Color("fff0cb");light_material.emission_energy_multiplier=.4;lamp.material_override=light_material

func _hood_boot_body(parent: Node3D, x: float, bottom: float, color: Color) -> void:
 var z: float=MOUNT_WALL_FRONT
 var points:=PackedVector3Array([
  Vector3(x-.375,bottom,z),Vector3(x+.375,bottom,z),Vector3(x+.375,bottom,z+.600),Vector3(x-.375,bottom,z+.600),
  Vector3(x-.360,bottom+.380,z),Vector3(x+.360,bottom+.380,z),Vector3(x+.360,bottom+.380,z+.190),Vector3(x-.360,bottom+.380,z+.190)])
 var surface:=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES);surface.set_smooth_group(-1)
 for index in [0,2,1,0,3,2,4,5,6,4,6,7,0,1,5,0,5,4,3,7,6,3,6,2,0,4,7,0,7,3,1,2,6,1,6,5]:surface.add_vertex(points[index])
 surface.generate_normals()
 var body:=MeshInstance3D.new();body.name="BootHoodSlopingBody";body.mesh=surface.commit()
 var material:=_material(color,.65,.30);material.cull_mode=BaseMaterial3D.CULL_DISABLED;body.material_override=material;parent.add_child(body);_materials[2].append({"material":material,"color":color})
 _hood_piece(parent,"BootHoodVentHousing",Vector3(.720,.160,.190),Vector3(x,bottom+.460,z+.095),color,.002)
 for slot in range(6):
  for row in range(2):_detail(parent,Vector3(.060,.005,.002),Vector3(x-.285+slot*.114,bottom+.510-row*.015,z+.192),Color("485356"),.2)

func _ring(parent: Node3D, point: Vector3, radius: float, gas: bool, mark_color: Color = Color("555e61")) -> void:
 var mesh := MeshInstance3D.new()
 var ring := TorusMesh.new()
 ring.inner_radius=radius-0.003
 ring.outer_radius=radius
 ring.rings=48
 ring.ring_segments=12
 mesh.mesh=ring
 mesh.position=point
 mesh.material_override=_material(mark_color,0.25,0.4)
 parent.add_child(mesh)
 if gas:
  _cylinder(parent,point+Vector3(0,0.008,0),radius*0.47,0.018,Color("303638"))
  for angle in [0.0,PI/3,2*PI/3]:
   var support := _box(parent,Vector3(radius*2.3,0.014,0.012),point+Vector3(0,0.018,0),Color("2c3234"),-1,0.35,false)
   support.rotation.y=angle

func _build_cooktop(v: int) -> void:
 var hob: Node3D = _groups[6]
 var profile: Dictionary = COOKTOP_PROFILES[Catalog.CATEGORIES[3].options[v][0]]
 var gas: bool = profile.gas
 var width: float = COOKTOP_WIDTH
 var center_x: float = COOKTOP_CENTER_X
 var steel := Color("bdc7cb")
 var surface := Color(str(profile.color))
 var rear_edge: float = -0.263
 var rear_fill := _box(_groups[0],Vector3(width,0.006,rear_edge-MOUNT_WALL_FRONT+0.002),Vector3(center_x,0.8585,(rear_edge+MOUNT_WALL_FRONT)*0.5),Color("f7f7f3"),0,0.0,false)
 rear_fill.name = "CooktopRearCounterFill"
 hob.set_meta("mount_wall_front",MOUNT_WALL_FRONT)
 hob.set_meta("mount_center_x",center_x)
 hob.set_meta("installed_width",width)
 hob.set_meta("burner_count",profile.zones)
 var surround := _box(_groups[0],Vector3(width,0.018,0.49),Vector3(center_x,0.8585,-0.018),Color("f7f7f3"),0,0.0,false)
 surround.name = "CooktopCounterSurround"
 _detail(hob,Vector3(width-0.016,0.004,0.466),Vector3(center_x,0.888,-0.018),surface,0.25)
 _detail(hob,Vector3(width-0.035,0.008,0.045),Vector3(center_x,0.894,-0.225),Color("343b40") if v in [0,3,4,6] else steel,0.35)
 for i in range(30):
  _detail(hob,Vector3(0.004,0.002,0.028),Vector3(center_x-width*0.44+width*0.88*float(i)/29.0,0.899,-0.225),Color("343e42"))
 if not gas:
  var mark: Color = [Color("c73636"),Color("b67e7e"),Color("6c7577"),Color("596164")][v]
  for side in [-1,1]: _ring(hob,Vector3(center_x+side*0.19,0.898,0.018),0.095,false,mark)
  _detail(hob,Vector3(width-0.09,0.003,0.032),Vector3(center_x,0.895,0.179),Color("21282d"))
  for side in [-1,1]:
   for i in range(4): _detail(hob,Vector3(0.017,0.001,0.002),Vector3(center_x+side*0.19-0.045+i*0.03,0.898,0.178),Color("9ca7ac"))
 elif profile.wide:
  for i in range(3): _ring(hob,Vector3(center_x+(i-1)*0.255,0.898,0.005),0.078,true)
 else:
  for side in [-1,1]:_ring(hob,Vector3(center_x+side*0.19,0.898,0.085),0.084,true)
  _ring(hob,Vector3(center_x,0.898,-0.125),0.065,true)

func _build_fixed_grill() -> void:
 # Same cabinet opening and mount for all eight appliances; only the fascia changes.
 var group := Node3D.new()
 group.name = "FixedGrillModule"
 scene.add_child(group)
 var v: int = _variant(3)
 group.set_meta("stove_id",choices[3])
 var x: float = COOKTOP_CENTER_X
 var steel := Color("b8c0c3")
 var fascia: Color = [Color("25282a"),Color("b5bab9"),Color("bdc2c1"),Color("222629"),Color("292623"),Color("738087"),Color("a6a49c"),Color("c4bfb3")][v]
 var front := _box(group,Vector3(COOKTOP_WIDTH-0.025,0.180,0.050),Vector3(x,0.715,0.292),fascia,-1,0.40,false)
 front.name = "FixedGrillFront"
 var oven_width: float = [0.315,0.315,0.43,0.43,0.35,0.35,0.37,0.37][v]
 var oven_x: float = x+(-0.115 if v < 2 else (0.0 if v >= 4 else -0.06))
 var oven := _box(group,Vector3(oven_width+0.035,0.130,0.007),Vector3(oven_x,0.716,0.321),Color("1c242a"),-1,0.1,false)
 oven.name = "GrillWindowFrame"
 _box(group,Vector3(oven_width,0.078,0.004),Vector3(oven_x,0.729,0.327),Color("3d2b17") if v < 2 else Color("111b22"),-1,0.1,false)
 if v < 2:
  _box(group,Vector3(oven_width-0.045,0.010,0.002),Vector3(oven_x,0.703,0.330),Color("98703b"),-1,0.15,false)
 _box(group,Vector3(oven_width,0.010,0.014),Vector3(oven_x,0.662,0.330),steel if v in [1,2,5,6,7] else Color("42484b"),-1,0.60,false)
 if v in [0,1]:
  _box(group,Vector3(0.18,0.089,0.006),Vector3(x+0.22,0.726,0.322),Color("151d23"),-1,0.1,false)
  for row in range(2):
   for i in range(4):_box(group,Vector3(0.012,0.003,0.002),Vector3(x+0.16+i*0.037,0.704+row*0.027,0.327),Color("b2b7b8"),-1,0.2,false)
 elif v in [2,3]:
  _box(group,Vector3(0.13,0.043,0.006),Vector3(x+0.28,0.738,0.322),Color("5c6468") if v == 2 else Color("343c42"),-1,0.15,false)
  for i in range(3):_box(group,Vector3(0.016,0.003,0.002),Vector3(x+0.24+i*0.037,0.688,0.326),steel,-1,0.2,false)
 elif v == 4:
  for side in [-1,1]:
   _cylinder(group,Vector3(x+side*0.31,0.72,0.331),0.021,0.013,steel,PI*0.5)
 elif v == 5:
  for side in [-1,1]:
   _box(group,Vector3(0.11,0.070,0.006),Vector3(x+side*0.30,0.725,0.322),Color("38474e"),-1,0.2,false)
   for i in range(3):_box(group,Vector3(0.012,0.003,0.002),Vector3(x+side*0.30-0.03+i*0.03,0.70,0.327),steel,-1,0.2,false)
 else:
  for side in [-1,1]:
   for i in range(3):
    _cylinder(group,Vector3(x+side*(0.27+i*0.038),0.722,0.328),0.010 if v == 6 else 0.008,0.009,steel if v == 6 else Color("62645e"),PI*0.5)


var _error_tween: Tween
var _error_meshes: Array[MeshInstance3D] = []

func set_error_categories(categories: Array) -> void:
 if _error_tween != null: _error_tween.kill()
 for mesh in _error_meshes:
  if is_instance_valid(mesh): mesh.material_overlay = null
 _error_meshes.clear()
 if categories.is_empty(): return
 var red := StandardMaterial3D.new()
 red.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 red.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 red.albedo_color = Color(1.0,0.04,0.03,0.85)
 red.no_depth_test = false
 red.cull_mode = BaseMaterial3D.CULL_DISABLED
 for category in categories:
  for mesh in _groups[Catalog.PART_INDICES[category]].find_children("*","MeshInstance3D",true,false):
   mesh.material_overlay = red
   _error_meshes.append(mesh)
 _error_tween = create_tween().set_loops()
 _error_tween.tween_callback(_show_error_overlay.bind(red))
 _error_tween.tween_interval(0.5)
 _error_tween.tween_callback(_show_error_overlay.bind(null))
 _error_tween.tween_interval(0.5)

func _show_error_overlay(material: Material) -> void:
 for mesh in _error_meshes:
  if is_instance_valid(mesh):mesh.material_overlay=material
 viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
