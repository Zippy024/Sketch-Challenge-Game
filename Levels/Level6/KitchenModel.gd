extends "res://Levels/Level4/EquipmentKitchenModel.gd"
const Profiles=preload("res://Levels/Level6/ProductProfiles.gd")
const Geometry=preload("res://Levels/Level6/LayoutGeometry.gd")
var configuration:Dictionary={}
var dishwasher_open:bool=false
var specification:Dictionary={}
var upper_band:Dictionary={}
var run_nodes:Array[Node3D]=[]
var room_bounds:=AABB(Vector3(-2,0,-1),Vector3(4,2.65,4))
var fixture_anchors:Dictionary={}
func _ready() -> void:
 super._ready()
 var old=get_node_or_null("EquipmentDimensions")
 if old!=null:old.hide()
 var dimensions:=ConfigurationDimensions.new();dimensions.model=self;add_child(dimensions);dimensions.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
 view_changed.connect(dimensions.queue_redraw);resized.connect(dimensions.queue_redraw)
func _build_kitchen() -> void:
 specification=Geometry.apply_product_mount(Geometry.describe(configuration),choices[2])
 var spec:=specification
 upper_band=Geometry.hood_band(spec,choices[2] if not choices[2].is_empty() else "rh001")
 _installation=Node3D.new();_installation.name="ConfiguredInstallation";scene.add_child(_installation)
 for i in range(_groups.size()):
  if i!=3:_groups[i].reparent(_installation,false)
 for index in range(spec.runs.size()):_build_run(index)
 _build_sink(_sink_variant());_build_faucet(_variant(1));_finish_faucet_materials(_variant(1))
 _place_fixture(_groups[4],spec.sink,0.75)
 _place_fixture(_groups[5],spec.sink,0.75)
 _build_cooktop(_variant(3))
 # The legacy cooktop adds counter patches at a fixed coordinate; these are replaced by the dimensioned run surface.
 for child in _groups[0].get_children():
  if child.name in ["CooktopRearCounterFill","CooktopCounterSurround"]:child.queue_free();child.hide()
 _place_fixture(_groups[6],spec.stove,COOKTOP_CENTER_X)
 var grill:Node3D=null
 if int(configuration.get("width",1))!=2:
  _build_fixed_grill()
  grill=scene.get_node("FixedGrillModule")
  _place_fixture(grill,spec.stove,COOKTOP_CENTER_X,1.0,true)
 if preload("res://Levels/Level6/HoodCompatibility.gd").allowed(configuration,choices[2]):
  _build_hood(_variant(2));_place_fixture(_groups[2],spec.stove,HOOD_CENTER_X)
  if not preload("res://Levels/Level6/HoodProducts.gd").EXTRA.has(choices[2]):_build_hood_support()
 if not spec.floor_visible:
  for group in [_groups[0],_groups[1],_groups[4],_groups[5],_groups[6]]:group.hide()
  for run_node in run_nodes:run_node.hide()
  if is_instance_valid(grill):grill.hide()
 if not spec.upper_runs.is_empty():_build_upper_units()
 _build_room()
 _apply_finishes()
 for category in range(Catalog.COUNT):_groups[Catalog.PART_INDICES[category]].set_meta("equipment_id",choices[category])
func _build_run(index:int) -> void:
 var spec:=specification;var run:Dictionary=spec.runs[index]
 var node:=Node3D.new();node.name="CabinetRun_%d"%index;node.position=Vector3(run.center.x,0,run.center.y);node.rotation.y=run.angle;_groups[7].add_child(node);run_nodes.append(node)
 node.set_meta("length_mm",roundi(run.length*1000));node.set_meta("depth_mm",roundi(run.depth*1000));node.set_meta("counter_height_mm",roundi(spec.height*1000))
 var d:float=run.depth;var h:float=spec.height;var length:float=run.length
 var bottom:float=.16 if spec.floating else .09
 var plinth:=_box(node,Vector3(length,.08,d-.12),Vector3(0,.04,.025),Color("37464d"),-1,0,false)
 plinth.name="RecessedPlinth"
 if spec.floating:
  plinth.hide()
  for x_foot in [-length*.5+.10,length*.5-.10]:
   for z_foot in [-d*.5+.12,d*.5-.12]:_box(node,Vector3(.035,bottom,.035),Vector3(x_foot,bottom*.5,z_foot),Color("535e64"),-1,.6,false)
 var widths:Array=Geometry.modules(spec,index);var x:float=-length*.5
 for module in range(widths.size()):
  var width:float=widths[module];var center:float=x+width*.5;x+=width
  var dishwasher:bool=index==0 and module==int(run.get("dishwasher_module",1)) and spec.dishwasher
  var stove_bay:bool=index==int(spec.stove.run) and module==int(run.get("stove_module",-1))
  var sink_bay:bool=index==int(spec.sink.run) and module==(0 if spec.sink.offset<0 else widths.size()-1)
  var gap:float=.004
  var unit:=Node3D.new();unit.name="BaseUnit_%d_%d"%[index,module];node.add_child(unit)
  unit.set_meta("width_mm",roundi(width*1000));unit.set_meta("unit_specification",spec.unit);unit.set_meta("stove_bay",stove_bay);unit.set_meta("sink_bay",sink_bay);unit.set_meta("dishwasher_bay",dishwasher)
  var rear_depth:float=0.0
  if not run.back_wall and not dishwasher and (spec.rear_storage=="all" or (spec.rear_storage=="partial" and center<0)):rear_depth=minf(.22,maxf(0.0,d-.55))
  unit.set_meta("rear_depth",rear_depth)
  # Actual separate side, bottom and rear boards, with usable internal space.
  var board:float=.018
  var body_h:float=h-.04-bottom
  for side in [-1,1]:_box(unit,Vector3(board,body_h,d-.04),Vector3(center+side*(width*.5-board*.5-gap),bottom+body_h*.5,0),Color("e3e6df"),7,0,false)
  _box(unit,Vector3(maxf(.01,width-board*2),board,d-.04),Vector3(center,bottom+board*.5,0),Color("e3e6df"),7,0,false)
  if sink_bay:
   # An open-top sink cabinet supports the counter only at its perimeter.
   # A full carcass lid here would cut straight through the visible basin cavity.
   for side in [-1,1]:_box(unit,Vector3(width-gap,.018,.030),Vector3(center,h-.050,side*(d*.5-.030)),Color("e3e6df"),7,0,false).name="SinkPerimeterBrace"
  else:_box(unit,Vector3(width-gap,.005,d-.04),Vector3(center,h-.045,0),Color("e3e6df"),7,0,false).name="CarcassTop"
  if rear_depth<=0 and not dishwasher:_box(unit,Vector3(width-gap,body_h,.009),Vector3(center,bottom+body_h*.5,-d*.5+.015),Color("e3e6df"),7,0,false).name="CarcassBack"
  elif rear_depth>0:
   var partition_z:float=-d*.5+.02+rear_depth+.009
   if sink_bay:
    var partition_h:float=maxf(.02,h-.22-bottom)
    for side in [-1,1]:_box(unit,Vector3((width-.20)*.5,partition_h,.018),Vector3(center+side*(width+.20)*.25,bottom+partition_h*.5,partition_z),Color("e3e6df"),7,0,false).name="SinkServicePartition"
   else:_box(unit,Vector3(width-.04,body_h,.018),Vector3(center,bottom+body_h*.5,partition_z),Color("e3e6df"),7,0,false).name="RearStoragePartition"
  if not run.back_wall:_build_rear_storage(unit,center,width,d,h,bottom,module)
  if dishwasher:
   _build_dishwasher(unit,center,width,d,h,bottom)
   continue
  if width<.25:
   _box(unit,Vector3(width-gap,body_h,.022),Vector3(center,bottom+body_h*.5,d*.5),Color("f0f0e9"),7,0,false).name="FillerPanel"
   continue
  # The return occupies the first depth of an L run. It is a blind corner,
  # not a drawer box extending through the perpendicular cabinet.
  if spec.layout==1 and index==0 and module==int(run.corner_module):
   var corner:float=minf(d,width)
   var usable:float=width-corner
   unit.set_meta("corner_mm",roundi(corner*1000));unit.set_meta("drawer_width_mm",roundi(usable*1000))
   _box(unit,Vector3(corner-.006,body_h,.022),Vector3(center+float(run.corner_side)*(width-corner)*.5,bottom+body_h*.5,d*.5),Color("f0f0e9"),7,0,false).name="BlindCornerPanel"
   if usable>.10:
    var drawer_x:float=center-float(run.corner_side)*corner*.5
    var drawer_top:float=h-.045
    var available:float=drawer_top-bottom
    var low:float=bottom
    for row in range(2):
     var stocker:float=Geometry.stocker_height(spec)
     var height:float=stocker if row==0 else available-stocker
     if row==0:
      _drawer(unit,run,drawer_x,low,height,usable,d,row)
     else:
      var door:=_box(unit,Vector3(usable-.006,height-.005,.022),Vector3(drawer_x,low+height*.5,d*.5),Color("f0f0e9"),7,0,false)
      door.name="CornerAccessDoor";door.set_meta("opening","hinged")
      var edge:float=maxf(0,usable*.5-.110)
      _build_handle(drawer_x+float(run.corner_side)*edge,low+height-.045,d*.5+.010,run,usable,door)
     low+=height
   continue
  var drawer_top:float=h-.225 if stove_bay and int(configuration.get("width",1))!=2 else (h-.20 if sink_bay else h-.045)
  var available:float=drawer_top-bottom
  var stocker:float=minf(Geometry.stocker_height(spec),available*.35)
  var ratios:Array=[stocker/available,1.0-stocker/available] if stove_bay or sink_bay else [stocker/available,(available-stocker-.14)/available,.14/available]
  var lower:float=bottom
  for row in range(ratios.size()):
   var face_h:float=(drawer_top-bottom)*float(ratios[row])
   var top:float=lower+face_h
   # Service bays reserve their entire upper opening for the grill / sink apron.
   if sink_bay and spec.layout==1 and width>=.95:
    # Panasonic L front: a wide sink drawer plus a separate narrow utensil
    # stack at the exposed end. The blind corner and dishwasher stay separate.
    var utility:float=.300
    var hand:float=-1.0 if spec.sink.offset<0 else 1.0
    var main_width:float=width-utility
    var main_x:float=center-hand*utility*.5
    var utility_x:float=center+hand*main_width*.5
    _drawer(unit,run,main_x,lower,face_h,main_width,d,row)
    if row==0:
     _drawer(unit,run,utility_x,lower,face_h,utility,d,10)
    else:
     var split:float=face_h*.5
     _drawer(unit,run,utility_x,lower,split,utility,d,11)
     _drawer(unit,run,utility_x,lower+split,face_h-split,utility,d,12)
    unit.set_meta("utility_width_mm",300)
   else:
    _drawer(unit,run,center,lower,face_h,width,d,row)
   lower=top
  if stove_bay and int(configuration.get("width",1))!=2:
   var filler_w:float=(width-spec.appliance)*.5
   if filler_w>.006:
    for side in [-1,1]:_box(unit,Vector3(filler_w-.003,.18,.022),Vector3(center+side*(spec.appliance+filler_w)*.5,h-.135,d*.5),Color("f0f0e9"),7,0,false).name="CookerFasciaSideFiller"
  if sink_bay:
   _box(unit,Vector3(width-.006,.155,.022),Vector3(center,h-.1225,d*.5),Color("f0f0e9"),7,0,false).name="SinkFixedServiceFront"
   _pipe(unit,Vector3(center,h-.18,-d*.15),Vector3(center,h-.43,-d*.15),.018,Color("aab6bb"))
   _pipe(unit,Vector3(center,h-.43,-d*.15),Vector3(center,h-.43,-d*.37),.018,Color("aab6bb"))
 # Accurate worktop depth, with a real opening for the selected sink.
 var counter:=Node3D.new();counter.name="WorktopRun_%d"%index;counter.transform=node.transform;_groups[0].add_child(counter)
 if index==0:_sink_worktop(counter,length,d,h,float(spec.sink.offset))
 else:_slab(counter,-length*.5,length*.5,-d*.5,d*.5,h)
 # A peninsula has a low rear wall; a wall layout retains the hood pier.
 if spec.detail_variant==7:
  var bay_width:float=float(widths[int(run.stove_module)])
  var panel:=_box(node,Vector3(bay_width,spec.wall,.055),Vector3(spec.stove.offset,spec.wall*.5,-d*.5-.0275),Color("edece6"),-1,0,false)
  panel.name="PeninsulaEndWall"
  panel.set_meta("mount_face_z",-d*.5)
 elif spec.floating:
  _box(node,Vector3(length,.13,.022),Vector3(0,h+.065,-d*.5-.011),Color("edece6"),-1,0,false).name="LowSplashback"
func _drawer(parent:Node3D,run:Dictionary,x:float,bottom:float,height:float,width:float,depth:float,row:int) -> void:
 if height<.025:return
 var drawer:=Node3D.new();drawer.name="Drawer_%d"%row;parent.add_child(drawer)
 drawer.set_meta("unit_system",specification.unit);drawer.set_meta("height_mm",roundi(height*1000))
 var face:=_box(drawer,Vector3(width-.006,height-.005,.022),Vector3(x,bottom+height*.5,depth*.5),Color("f0f0e9"),7,0,false)
 face.name="DrawerFront"
 # Drawer box, bottom and two independent slide rails remain dimensionally correct.
 var inside_h:float=maxf(.025,height-.035)
 var inside_w:float=maxf(.03,width-.070)
 var rear_depth:float=float(parent.get_meta("rear_depth",0.0))
 var inside_d:float=minf(.55,maxf(.10,depth-.095-rear_depth))
 var center_z:float=depth*.5-.035-inside_d*.5
 var rear_z:float=center_z-inside_d*.5;var front_z:float=center_z+inside_d*.5
 var channel_stop:float=-depth*.15+.035
 var plumbing_cut:bool=bool(parent.get_meta("sink_bay",false)) and bottom+height>specification.height-.43 and channel_stop>rear_z+.025
 drawer.set_meta("plumbing_clearance",plumbing_cut)
 var channel:float=.16
 if plumbing_cut:
  var side_w:float=(inside_w-channel)*.5
  for side in [-1,1]:_box(drawer,Vector3(side_w,.012,inside_d),Vector3(x+side*(channel+side_w)*.5,bottom+.018,center_z),Color("b8c2c5"),-1,.45,false).name="UShapeDrawerBottom"
  _box(drawer,Vector3(channel,.012,front_z-channel_stop),Vector3(x,bottom+.018,(front_z+channel_stop)*.5),Color("b8c2c5"),-1,.45,false).name="UShapeDrawerBridge"
  for side in [-1,1]:_box(drawer,Vector3(.012,inside_h,channel_stop-rear_z),Vector3(x+side*channel*.5,bottom+.020+inside_h*.5,(rear_z+channel_stop)*.5),Color("b8c2c5"),-1,.45,false).name="PlumbingChannelSide"
 else:_box(drawer,Vector3(inside_w,.012,inside_d),Vector3(x,bottom+.018,center_z),Color("b8c2c5"),-1,.45,false).name="DrawerBottom"
 for side in [-1,1]:
  _box(drawer,Vector3(.012,inside_h,inside_d),Vector3(x+side*(inside_w*.5-.006),bottom+.020+inside_h*.5,center_z),Color("b8c2c5"),-1,.45,false).name="DrawerSide"
  _box(drawer,Vector3(.009,.020,inside_d-.02),Vector3(x+side*(inside_w*.5+.012),bottom+.04,center_z),Color("798b94"),-1,.65,false).name="DrawerSlideRail"
 if plumbing_cut:
  var side_w:float=(inside_w-channel)*.5
  for side in [-1,1]:_box(drawer,Vector3(side_w,inside_h,.012),Vector3(x+side*(channel+side_w)*.5,bottom+.020+inside_h*.5,rear_z),Color("b8c2c5"),-1,.45,false).name="SplitDrawerBack"
 else:_box(drawer,Vector3(inside_w,inside_h,.012),Vector3(x,bottom+.020+inside_h*.5,rear_z),Color("b8c2c5"),-1,.45,false).name="DrawerBack"
 # Bottom stocker uses an integrated recessed grip, never an applied bar.
 if row>0 and row!=10:_build_handle(x,bottom+height-minf(.045,height*.25),depth*.5+.010,run,width,face)
 else:
  _box(drawer,Vector3(width-.035,.008,.008),Vector3(x,bottom+height-.009,depth*.5-.004),Color("344047"),-1,0,false).name="IntegratedStockerGrip"
func _build_dishwasher(parent:Node3D,x:float,width:float,depth:float,height:float,bottom:float) -> void:
 var existing_meshes:Array=parent.find_children("*","MeshInstance3D",true,false)
 var spec:=specification
 var low:float=Geometry.dishwasher_bottom(spec,bottom)
 # Source drawings show an actual stocker under the dishwasher, including the
 # shorter stocker used with front-opening units. It is not a service plinth.
 _drawer(parent,spec.runs[0],x,bottom,Geometry.stocker_height(spec),width,depth,0)
 parent.get_node("Drawer_0").set_meta("under_dishwasher",true)
 var cabinet_h:float=height-.055-low
 var body:=_box(parent,Vector3(.440,cabinet_h,depth-.07),Vector3(x,low+cabinet_h*.5,0),Color("9ba9af"),-1,.5,false)
 body.name="DishwasherBody";body.set_meta("system","front_open" if spec.floor==1 else "drawer")
 var panel:=_box(parent,Vector3(.442,cabinet_h-.045,.024),Vector3(x,low+(cabinet_h-.045)*.5,depth*.5+.009),Color("c3ccd0"),-1,.35,false)
 panel.name="Dishwasher450";panel.set_meta("width_mm",450);panel.set_meta("door_type","front_open" if spec.floor==1 else "drawer")
 var strip:=_box(parent,Vector3(.442,.045,.030),Vector3(x,low+cabinet_h-.0225,depth*.5+.012),Color("44545e"),-1,.25,false)
 strip.name="DishwasherControlStrip"
 for i in range(4):_box(parent,Vector3(.012,.006,.002),Vector3(x-.14+i*.035,low+cabinet_h-.021,depth*.5+.029),Color("cedce2"),-1,.3,false).name="DishwasherControl_%d"%i
 _box(parent,Vector3(.22,.012,.026),Vector3(x,low+cabinet_h-.063,depth*.5+.030),Color("707f87"),-1,.6,false).name="DishwasherRecessedPull"
 if spec.floor==1:
  for side in [-1,1]:_box(parent,Vector3(.018,.018,.035),Vector3(x+side*.19,low+.009,depth*.5-.01),Color("56676e"),-1,.6,false).name="DoorHinge"
 if dishwasher_open:
  body.hide()
  # Open-door demonstration for the request image; the game starts closed.
  var door:=Node3D.new();door.name="DishwasherOpenDoor";parent.add_child(door)
  door.position=Vector3(x,low,depth*.5+.009)
  var door_parts:Array[Node3D]=[panel,strip,parent.get_node("DishwasherRecessedPull")]
  for child in parent.get_children():
   if str(child.name).begins_with("DishwasherControl_"):door_parts.append(child)
  for part in door_parts:part.reparent(door,true)
  _box(door,Vector3(.408,cabinet_h-.065,.012),Vector3(0,(cabinet_h-.065)*.5,-.020),Color("9aabb1"),-1,.6,false).name="DoorInnerLiner"
  if spec.floor==1:door.rotation.x=PI*.5
  else:door.position.z+=.35
  for y in [low+.006,low+cabinet_h-.006]:_box(parent,Vector3(.440,.012,depth-.07),Vector3(x,y,0),Color("87969d"),-1,.5,false).name="DishwasherInnerCap"
  for side in [-1,1]:_box(parent,Vector3(.012,cabinet_h,depth-.07),Vector3(x+side*.214,low+cabinet_h*.5,0),Color("87969d"),-1,.5,false).name="DishwasherInnerSide"
  _box(parent,Vector3(.416,cabinet_h,.012),Vector3(x,low+cabinet_h*.5,-depth*.5+.05),Color("87969d"),-1,.5,false)
  for rack in range(2):
   var ry:float=low+.12+rack*.22
   for side in [-1,1]:_pipe(parent,Vector3(x+side*.185,ry,-depth*.28),Vector3(x+side*.185,ry,depth*.5+(.04 if spec.floor==1 else .35)),.004,Color("b5c2c8"))
   for z in range(7):
    var rz:float=-depth*.28+z*(depth*.78+(.04 if spec.floor==1 else .35))/6
    _pipe(parent,Vector3(x-.185,ry,rz),Vector3(x+.185,ry,rz),.003,Color("c5cdd0"))
   if rack==0:
    for i in range(5):
     var plate:=MeshInstance3D.new();var shape:=CylinderMesh.new();shape.top_radius=.065;shape.bottom_radius=.065;shape.height=.008;shape.radial_segments=24;plate.mesh=shape
     var mat:=StandardMaterial3D.new();mat.albedo_color=Color("f5f6f2");plate.material_override=mat
     parent.add_child(plate);plate.position=Vector3(x-.13+i*.06,ry+.065,depth*.18);plate.rotation.z=PI*.5
 for mesh in parent.find_children("*","MeshInstance3D",true,false):
  if mesh not in existing_meshes:mesh.set_meta("dishwasher_visual",true)
func _build_rear_storage(parent:Node3D,x:float,width:float,depth:float,height:float,bottom:float,module:int) -> void:
 var style:String=specification.rear_storage
 var rear_d:float=float(parent.get_meta("rear_depth",0.0))
 var service:bool=bool(parent.get_meta("dishwasher_bay",false))
 var storage:bool=rear_d>.001 and not service
 var node:=Node3D.new();node.name="RearStorage" if storage else ("RearApplianceServicePanel" if service else "RearPlainPanel");parent.add_child(node)
 node.set_meta("rear_face","storage_doors" if storage else "closed_service_panel");node.set_meta("storage_type",style);node.set_meta("usable_depth_mm",roundi(rear_d*1000) if storage else 0)
 var panel_h:float=height-bottom-.045
 if storage:
  var count:int=maxi(1,ceili(width/.6))
  for i in range(count):
   var door_w:float=width/count
   var door_x:float=x-width*.5+(i+.5)*door_w
   _box(node,Vector3(door_w-.006,panel_h,.018),Vector3(door_x,bottom+panel_h*.5,-depth*.5-.006),Color("f0f0e9"),7,0,false).name="DiningSideDoor"
   _box(node,Vector3(.10,.010,.018),Vector3(door_x,height-.10,-depth*.5-.024),Color("58686f"),-1,.5,false).name="DiningSidePull"
  _box(node,Vector3(width-.04,.018,rear_d),Vector3(x,bottom+.20,-depth*.5+.02+rear_d*.5),Color("e3e6df"),7,0,false).name="RearStorageShelf"
 else:_box(node,Vector3(width-.004,panel_h,.018),Vector3(x,bottom+panel_h*.5,-depth*.5-.006),Color("f0f0e9"),7,0,false).name="DiningSideServicePanel" if service else "DiningSidePlainPanel"
func _build_cooktop(v:int) -> void:
 if int(configuration.get("width",1))!=2:
  # Standard W600/W750 heaters share Stage 4's exact product meshes and controls.
  super._build_cooktop(v)
  var hob:Node3D=_groups[6]
  var ratio:float=specification.appliance/COOKTOP_WIDTH
  for part in hob.get_children():
   part.position.x=COOKTOP_CENTER_X+(part.position.x-COOKTOP_CENTER_X)*ratio
   part.scale.x*=ratio
  # Keep a stable surface reference for all three nominal equipment widths.
  # The glass inset remains 8 mm per side instead of scaling with the appliance.
  var plate:MeshInstance3D=hob.get_child(0)
  plate.name="CooktopPlate"
  plate.scale.x=(specification.appliance-.016)/(COOKTOP_WIDTH-.016)
  plate.set_meta("nominal_width_mm",roundi(specification.appliance*1000))
  hob.set_meta("installed_width",specification.appliance)
  var points:Array[Vector2]=Profiles.burner_points(choices,configuration,specification.appliance)
  hob.set_meta("burner_points",points);hob.set_meta("burner_count",points.size());hob.set_meta("shared_stage4_product",true)
  return
 var hob:Node3D=_groups[6]
 var profile:Dictionary=COOKTOP_PROFILES[Catalog.CATEGORIES[3].options[v][0]]
 var width:float=specification.appliance
 var center:float=COOKTOP_CENTER_X
 var surface:=Color(str(profile.color))
 var plate:=_box(hob,Vector3(width-.016,.012,.466),Vector3(center,.892,-.018),surface,-1,.25,false)
 plate.name="CooktopPlate";plate.set_meta("nominal_width_mm",roundi(width*1000))
 _detail(hob,Vector3(width-.035,.008,.045),Vector3(center,.900,-.225),Color("343b40"),.35)
 for i in range(24):_detail(hob,Vector3(.004,.002,.028),Vector3(center-width*.43+width*.86*i/23.0,.905,-.225),Color("343e42"))
 var gas:bool=bool(profile.gas)
 var points:Array[Vector2]=Profiles.burner_points(choices,configuration,width)
 for point in points:
  var radius:float=.078 if bool(Profiles.cooker(choices,configuration).wide) else (.065 if gas and point.y<0 else (.084 if gas else .095))
  _ring(hob,Vector3(center+point.x,.901,point.y),radius,gas,Color("914a4a") if not gas else Color("343b40"))
 hob.set_meta("installed_width",width);hob.set_meta("burner_count",points.size());hob.set_meta("burner_points",points)
func _build_fixed_grill() -> void:
 if int(configuration.get("width",1))!=2:
  super._build_fixed_grill()
  var fascia:Node3D=scene.get_node("FixedGrillModule")
  var ratio:float=specification.appliance/COOKTOP_WIDTH
  for part in fascia.get_children():
   part.position.x=COOKTOP_CENTER_X+(part.position.x-COOKTOP_CENTER_X)*ratio;part.scale.x*=ratio
  fascia.set_meta("shared_stage4_product",true)
  var front:MeshInstance3D=fascia.get_node("FixedGrillFront")
  var dimensions:Vector3=front.get_aabb().size;dimensions.x=specification.appliance-.025
  front.mesh=BeveledBox.create(dimensions,.001);front.scale.x=1.0
  fascia.get_node("FixedGrillFront").set_meta("nominal_width_mm",roundi(specification.appliance*1000))
  return
 var group:=Node3D.new();group.name="FixedGrillModule";scene.add_child(group)
 var width:float=specification.appliance
 var x:float=COOKTOP_CENTER_X
 var color:=Color("75848b") if _variant(3) in [1,2,5,6,7] else Color("28353b")
 var front:=_box(group,Vector3(width-.025,.180,.050),Vector3(x,.715,.292),color,-1,.40,false)
 front.name="FixedGrillFront";front.set_meta("nominal_width_mm",roundi(width*1000))
 _box(group,Vector3(width-.045,.16,.42),Vector3(x,.715,.07),Color("343b3f"),-1,.2,false).name="GrillHousing"
 var window_w:float=minf(.35,width*.48)
 var window_x:float=x-width*.5+window_w*.5+.055
 _box(group,Vector3(window_w+.025,.11,.008),Vector3(window_x,.723,.321),Color("172128"),-1,.1,false).name="GrillWindowFrame"
 _box(group,Vector3(window_w,.070,.004),Vector3(window_x,.728,.328),Color("1d262c"),-1,.15,false).name="GrillGlass"
 _box(group,Vector3(window_w,.010,.014),Vector3(window_x,.662,.330),Color("9eafb7"),-1,.6,false).name="GrillPull"
 var control_x:float=x+width*.5-.085
 if specification.heating==1:
  for side in [-1,1]:_cylinder(group,Vector3(control_x+side*.028,.722,.332),.014,.014,Color("b9c6cd"),PI*.5)
 else:
  _box(group,Vector3(.11,.065,.005),Vector3(control_x-.01,.725,.323),Color("172128"),-1,.1,false).name="CookerDisplay"
  for i in range(3):_box(group,Vector3(.012,.003,.002),Vector3(control_x-.045+i*.026,.705,.327),Color("b9c6cd"),-1,.4,false)
func _sink_worktop(parent:Node3D,length:float,depth:float,height:float,sink_x:float) -> void:
 var boundary:PackedVector3Array=_sink_outline(.628,.448,.04,height,_sink_variant(),false)
 var center:=Vector2(sink_x,.02)
 var outline:Array[Vector2]=[]
 for point in boundary:outline.append(Vector2(point.x-.75+sink_x,point.z))
 for corner in [Vector2(-length*.5,-depth*.5),Vector2(length*.5,-depth*.5),Vector2(length*.5,depth*.5),Vector2(-length*.5,depth*.5)]:
  for i in range(boundary.size()):
   var a:=Vector2(boundary[i].x-.75+sink_x,boundary[i].z)
   var b:=Vector2(boundary[(i+1)%boundary.size()].x-.75+sink_x,boundary[(i+1)%boundary.size()].z)
   var hit:Variant=Geometry2D.segment_intersects_segment(center,corner,a,b)
   if hit!=null:outline.append(hit);break
 outline.sort_custom(func(a:Vector2,b:Vector2):return (a-center).angle()<(b-center).angle())
 var vertices:=PackedVector3Array();var normals:=PackedVector3Array();var indices:=PackedInt32Array();var uv:=PackedVector2Array()
 var outer_points:Array[Vector2]=[]
 for point in outline:
  var direction:Vector2=point-center
  var tx:float=((length*.5 if direction.x>0 else -length*.5)-center.x)/direction.x if absf(direction.x)>.000001 else INF
  var tz:float=((depth*.5 if direction.y>0 else -depth*.5)-center.y)/direction.y if absf(direction.y)>.000001 else INF
  var outer:Vector2=center+direction*minf(tx,tz);outer_points.append(outer)
  for p in [point,outer]:vertices.append(Vector3(p.x,height,p.y));normals.append(Vector3.UP);uv.append(Vector2(p.x/length+.5,p.y/depth+.5))
 for i in range(outline.size()):
  var next:int=(i+1)%outline.size()
  indices.append_array([i*2,i*2+1,next*2,i*2+1,next*2+1,next*2])
  # Four-millimetre visual bevel is avoided here: the full 40 mm counter edge is actual geometry.
  var first:int=vertices.size()
  var a:Vector2=outer_points[i];var b:Vector2=outer_points[next]
  var normal:=Vector3((a+b).x*.5-center.x,0,(a+b).y*.5-center.y).normalized()
  for p in [Vector3(a.x,height,a.y),Vector3(b.x,height,b.y),Vector3(a.x,height-.04,a.y),Vector3(b.x,height-.04,b.y)]:vertices.append(p);normals.append(normal);uv.append(Vector2(p.x/length+.5,p.z/depth+.5))
  indices.append_array([first,first+2,first+1,first+1,first+2,first+3])
 var arrays:Array=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_TEX_UV]=uv;arrays[Mesh.ARRAY_INDEX]=indices
 var mesh:=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var surface:=MeshInstance3D.new();surface.name="ShapedSinkWorktop";surface.mesh=mesh
 var material:=_material(Color("f3eee5"),0,.4);material.cull_mode=BaseMaterial3D.CULL_DISABLED;surface.material_override=material;parent.add_child(surface);_materials[0].append({"material":material,"color":Color("f3eee5")})
func _slab(parent:Node3D,x0:float,x1:float,z0:float,z1:float,height:float) -> void:
 if x1-x0<.001 or z1-z0<.001:return
 _box(parent,Vector3(x1-x0,.04,z1-z0),Vector3((x0+x1)*.5,height-.02,(z0+z1)*.5),Color("f3eee5"),0,0,false)
func _build_handle(x:float,y:float,z:float,run:Dictionary,drawer_width:float,face:MeshInstance3D) -> void:
 var start:int=_groups[1].get_child_count()
 var pull_width:float=minf(.160 if drawer_width<.45 else .240,maxf(.04,drawer_width-.055))
 _drawing_pull(_groups[1],x,y,z,pull_width)
 var pivot:=Node3D.new();pivot.position=Vector3(run.center.x,0,run.center.y);pivot.rotation.y=run.angle;_groups[1].add_child(pivot)
 pivot.name="DrawerHandleMount";pivot.set_meta("drawer_face_path",face.get_path());pivot.set_meta("drawer_width",drawer_width)
 var handles:Array=_groups[1].get_children().slice(start,-1)
 for handle in handles:handle.reparent(pivot,false)
func _place_fixture(group:Node3D,placement:Dictionary,source_x:float,width_scale:float=1.0,fascia:bool=false) -> void:
 var run:Dictionary=specification.runs[placement.run]
 var point:Vector2=Geometry.point_on(run,Vector2(placement.offset,0))
 var mount:=Node3D.new();mount.name="FixtureMount_"+group.name;mount.position=Vector3(point.x,0,point.y);mount.rotation.y=run.angle;_installation.add_child(mount)
 group.reparent(mount,false);group.scale.x=width_scale;group.position=Vector3(-source_x*width_scale,specification.height-.85,0)
 if group==_groups[4] or group==_groups[5]:group.position.y-=.025
 if group==_groups[6]:group.position.y-=.034
 if fascia:group.position.z=run.depth*.5-.292
 if group==_groups[2]:
  group.position.y=upper_band.bottom+upper_band.canopy_thickness-HOOD_BOTTOM
  if specification.hood_mount=="side":
   group.position.x+=run.end_wall*(run.length-upper_band.hood_width)*.5-placement.offset
   group.position.z=.026
  elif specification.hood_mount=="ceiling":
   group.position.z=.026
   # Remove only the wall cover: the canopy, filters, lights and controls remain the selected product profile.
   for child in group.get_children():
    if child.name in ["WallHoodBroadCover","ThinHoodShallowCover","CenterHoodNarrowChimney","SideHoodFullDuct","BootHoodVentHousing"]:child.hide()
  else:group.position.z=-run.depth*.5+.326
 group.set_meta("configuration_mount",point)
 if group==_groups[2]:group.set_meta("mount_family",specification.hood_mount_family)
func _build_hood(v:int) -> void:
 if preload("res://Levels/Level6/HoodProducts.gd").EXTRA.has(choices[2]):
  _build_catalog_hood(Profiles.hood(choices));return
 super._build_hood(v)
 if v in [0,1,2,3,4,5]:
  var canopy:MeshInstance3D=_groups[2].get_node("MountedHoodCanopy")
  var old_thickness:float=canopy.get_aabb().size.y
  var thickness:float=upper_band.canopy_thickness
  var dimensions:Vector3=canopy.get_aabb().size;dimensions.y=thickness
  if v==4:
   dimensions.z=.605;canopy.position.z=MOUNT_WALL_FRONT+dimensions.z*.5
  canopy.mesh=BeveledBox.create(dimensions,.002);canopy.position.y=HOOD_BOTTOM-thickness*.5
  for part in _groups[2].get_children():
   if part.name.begins_with("HoodFilter") or part.name.begins_with("Intake") or part.name.begins_with("HoodTaskLight") or part.name in ["HoodIntakeRecess","FilterReleaseTab"]:part.position.y+=old_thickness-thickness
 # Reference underside families: smooth rectifier panels for flat/slim
 # hoods, visible paired filters for the centre hood, dark recessed boot inlet.
 var underside:float=HOOD_BOTTOM-upper_band.canopy_thickness
 for part in _groups[2].get_children():
  if not part is MeshInstance3D or part.name.begins_with("HoodTaskLight"):continue
  if part.position.y<underside-.0005:
   if v==2:part.position.y+=.018
   else:part.hide()
 if v!=2:
  var depth:float=.605 if v==4 else (.650 if v==5 else .600)
  var width:float=.750 if v==4 else .900
  var plate_color:=Color("10191e") if v in [1,4] else Color("89979d")
  _hood_piece(_groups[2],"HoodRectifierPanel",Vector3(width-.075,.006,depth-.110),Vector3(HOOD_CENTER_X,underside+(.030 if v==4 else -.002),MOUNT_WALL_FRONT+depth*.5),plate_color,.003)
 if v!=4:
  var canopy:MeshInstance3D=_groups[2].get_node("MountedHoodCanopy")
  var dimensions:Vector3=canopy.get_aabb().size
  var trim_h:float=.014 if v==5 else .006
  _hood_piece(_groups[2],"HoodFrontBlackTrim",Vector3(dimensions.x-.016,trim_h,.003),Vector3(HOOD_CENTER_X,HOOD_BOTTOM-upper_band.canopy_thickness*.5,MOUNT_WALL_FRONT+dimensions.z+.002),Color("162025"),.001)
  var controls:Node3D=_groups[2].get_node("HoodControlPanel")
  controls.position.y=HOOD_BOTTOM-upper_band.canopy_thickness*.5
 if v==4:
  for child in _groups[2].get_children():
   if child is MeshInstance3D and (child.name in ["MountedHoodCanopy","BootHoodSlopingBody","BootHoodVentHousing","IntakeSideRail","IntakeEdgeRail"]):
    child.material_override=_material(Color("252b2e"),.65,.30)
 if v==4:
  var control:Node3D=_groups[2].get_node("HoodControlPanel")
  control.position=Vector3(HOOD_CENTER_X+.19,HOOD_BOTTOM+.080,MOUNT_WALL_FRONT+.540)
  control.rotation.x=-.682
 var limit:float=HOOD_BOTTOM+upper_band.height-upper_band.canopy_thickness
 for child in _groups[2].get_children():
  if not child is MeshInstance3D:continue
  var bounds:AABB=child.get_aabb()
  var bottom:float=child.position.y+bounds.position.y
  var top:float=child.position.y+bounds.end.y
  if child.name in ["WallHoodBroadCover","ThinHoodShallowCover","CenterHoodNarrowChimney","SideHoodFullDuct","BootHoodVentHousing"]:
   var height:float=maxf(.02,limit-bottom)
   if v in [0,1,3]:
    # Flat-front hood: the 274 mm fan housing and thin upper fascia are
    # separate parts. Never stretch the full-depth fan box up to the ceiling.
    var body_h:float=minf(.274-upper_band.canopy_thickness,height)
    child.mesh=BeveledBox.create(Vector3(.570,body_h,upper_band.front_depth),.002)
    child.position=Vector3(HOOD_CENTER_X,bottom+body_h*.5,MOUNT_WALL_FRONT+upper_band.front_depth*.5)
    # The 570 mm fan housing is internal. The visible front and end
    # panels continue down to the canopy: no exposed narrow pedestal.
    var shell_color:=Color("252b2e") if v==1 else Color("c4cdd0")
    _hood_piece(_groups[2],"SmartHoodUpperFascia",Vector3(.860,height,.018),Vector3(HOOD_CENTER_X,bottom+height*.5,MOUNT_WALL_FRONT+upper_band.front_depth-.009),shell_color,.001)
    for side in [-1,1]:
     _hood_piece(_groups[2],"SmartHoodEndPanelLeft" if side<0 else "SmartHoodEndPanelRight",Vector3(.012,height,.028),Vector3(HOOD_CENTER_X+side*.424,bottom+height*.5,MOUNT_WALL_FRONT+upper_band.front_depth-.014),shell_color,.001)
    _hood_piece(_groups[2],"SmartHoodTopPanel",Vector3(.860,.012,.028),Vector3(HOOD_CENTER_X,limit-.006,MOUNT_WALL_FRONT+upper_band.front_depth-.014),shell_color,.001)
    # A broad shallow lower case sits behind the panel. Only this lower
    # region has the full mounting depth; the upper screen stays sheet-like.
    for side in [-1,1]:
     _hood_piece(_groups[2],"FanCaseSideLeft" if side<0 else "FanCaseSideRight",Vector3(.012,body_h,upper_band.front_depth),Vector3(HOOD_CENTER_X+side*.424,bottom+body_h*.5,MOUNT_WALL_FRONT+upper_band.front_depth*.5),shell_color,.001)
    _hood_piece(_groups[2],"FanCaseTop",Vector3(.860,.012,upper_band.front_depth),Vector3(HOOD_CENTER_X,bottom+body_h-.006,MOUNT_WALL_FRONT+upper_band.front_depth*.5),shell_color,.001)
   else:
    child.mesh=BeveledBox.create(Vector3(bounds.size.x,height,bounds.size.z),.002)
    child.position.y=bottom+height*.5
  elif bottom>=limit:child.hide()

func _hood_boot_body(parent:Node3D,x:float,bottom:float,_color:Color) -> void:
 var color:=Color("252b2e");var rear:float=MOUNT_WALL_FRONT
 # E73AH manual: body H400, depth605, rear345, front lip80 (mm).
 # bottom is above the separate 80 mm intake lip.
 var levels:Array=[Vector3(.375,0,.605),Vector3(.375,.001,.605),Vector3(.375,.320,.345)]
 var vertices:=PackedVector3Array()
 for level in levels:vertices.append_array([Vector3(x-level.x,bottom+level.y,rear),Vector3(x+level.x,bottom+level.y,rear),Vector3(x+level.x,bottom+level.y,rear+level.z),Vector3(x-level.x,bottom+level.y,rear+level.z)])
 var surface:=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES);surface.set_smooth_group(-1)
 for row in range(2):
  for side in range(4):
   var a:int=row*4+side;var b:int=row*4+(side+1)%4;var c:int=a+4;var d:int=b+4
   for index in [a,b,c,b,d,c]:surface.add_vertex(vertices[index])
 for index in [8,9,10,8,10,11]:surface.add_vertex(vertices[index])
 surface.generate_normals()
 var body:=MeshInstance3D.new();body.name="BootHoodSlopingBody";body.mesh=surface.commit()
 var material:=_material(color,.65,.3);material.cull_mode=BaseMaterial3D.CULL_DISABLED;body.material_override=material;parent.add_child(body);_materials[2].append({"material":material,"color":color})
 _hood_piece(parent,"BootHoodVentHousing",Vector3(.750,.200,.345),Vector3(x,bottom+.420,rear+.1725),color,.002)
 for column in range(9):
  for row in range(3):
   _hood_piece(parent,"BootVentSlot",Vector3(.043,.004,.002),Vector3(x-.288+column*.072,bottom+.485-row*.012,rear+.346),Color("101719"),.0005)
func _build_hood_support() -> void:
 var spec:=specification
 var run:Dictionary=spec.runs[spec.stove.run]
 var canopy_bottom:float=upper_band.bottom+upper_band.canopy_thickness
 var support:=Node3D.new();support.name="HoodMountSupport";_installation.add_child(support)
 var center:Vector2=Geometry.fixture_point(spec,"stove")
 if spec.hood_mount=="ceiling":
  var variant:int=_variant(2)
  var chimney_bottom:float=canopy_bottom+(.40 if variant==4 else 0.0)
  var duct_color:=Color("252b2e") if variant in [1,4] else Color("aebbc0")
  var duct_z:float=center.y-.19 if variant==4 else center.y
  var duct_depth:float=.22 if variant==4 else .28
  var length:float=maxf(.02,spec.wall-chimney_bottom)
  var duct:=_box(support,Vector3(.3,length,duct_depth),Vector3(center.x,chimney_bottom+length*.5,duct_z),duct_color,-1,.5,false)
  duct.name="CeilingHoodDuct";duct.set_meta("mount_plane",spec.wall)
  duct.set_meta("installation_height_mm",roundi((spec.wall-(canopy_bottom-upper_band.canopy_thickness))*1000))
  # Overlapping telescopic upper sleeve makes the adjustable cover construction visible.
  var sleeve_h:float=minf(.18,length*.30)
  _box(support,Vector3(.312,sleeve_h,duct_depth+.012),Vector3(center.x,spec.wall-sleeve_h*.5,duct_z),duct_color,-1,.5,false).name="TelescopicDuctSleeve"
  _box(support,Vector3(.313,.002,duct_depth+.013),Vector3(center.x,spec.wall-sleeve_h,duct_z),duct_color.darkened(.22),-1,.4,false).name="DuctSleeveJoint"
  _box(support,Vector3(.34,.012,.32),Vector3(center.x,spec.wall-.006,duct_z),duct_color,-1,.5,false).name="CeilingMountPlate"
 else:
  # Rear covers already contact the wall directly; an exposed support plate is unnecessary.
  support.set_meta("mount_plane",Geometry.point_on(run,Vector2(spec.stove.offset,-spec.depth*.5)))
func _build_upper_units() -> void:
 var spec:=specification
 var cabinet_band:=Geometry.cabinet_band(spec,choices[2])
 for index in spec.upper_runs:
  var run:Dictionary=spec.runs[index]
  var front_depth:float=upper_band.front_depth
  var body_depth:float=front_depth-.018
  var interval_bounds:Vector2=Geometry.upper_interval(spec,index,front_depth)
  var start:float=interval_bounds.x
  var finish:float=interval_bounds.y
  var intervals:Array=[[start,finish]]
  if int(index)==int(spec.stove.run) and spec.hood_mount!="none":
   var half_gap:float=upper_band.hood_width*.5+.006
   intervals=[[start,minf(finish,spec.stove.offset-half_gap)],[maxf(start,spec.stove.offset+half_gap),finish]]
  var pivot:=Node3D.new();pivot.name="WallUnitsRun_%d"%index;_groups[7].add_child(pivot);pivot.position=Vector3(run.center.x,0,run.center.y);pivot.rotation.y=run.angle
  var upper_height:float=cabinet_band.height;var bottom:float=cabinet_band.bottom
  for interval in intervals:
   var span:float=float(interval[1])-float(interval[0])
   if span<.12:continue
   var count:int=maxi(1,ceili(span/.75))
   var width:float=span/count
   for i in range(count):
    var x:float=float(interval[0])+(i+.5)*width
    var cabinet:=Node3D.new();cabinet.name="UpperCabinet_%d_%d"%[index,pivot.get_child_count()];pivot.add_child(cabinet)
    var z:float=-spec.depth*.5+body_depth*.5
    for side in [-1,1]:_box(cabinet,Vector3(.018,upper_height,body_depth),Vector3(x+side*(width*.5-.009),bottom+upper_height*.5,z),Color("e6e8e1"),7,0,false)
    for y in [bottom+.009,cabinet_band.top-.009,bottom+upper_height*.5]:_box(cabinet,Vector3(width-.036,.018,body_depth-.01),Vector3(x,y,z),Color("e6e8e1"),7,0,false)
    # Recessed dark reveal remains visible between distinct door leaves.
    _box(cabinet,Vector3(width-.002,upper_height-.002,.003),Vector3(x,bottom+upper_height*.5,-spec.depth*.5+body_depth+.0015),Color("43494a"),-1,0,false).name="DoorRevealBacking"
    var leaves:int=2 if width>.60 else 1
    cabinet.set_meta("door_count",leaves)
    for leaf in range(leaves):
     var leaf_width:float=width/leaves
     var leaf_x:float=x-width*.5+(leaf+.5)*leaf_width
     var door:=_box(cabinet,Vector3(leaf_width-.006,upper_height-.006,.018),Vector3(leaf_x,bottom+upper_height*.5,-spec.depth*.5+body_depth+.009),Color("f0f0e9"),7,0,false)
     door.name="UpperDoor" if leaf==0 else "UpperDoorRight"
     door.set_meta("leaf_width_mm",roundi(leaf_width*1000))
    _box(cabinet,Vector3(width-.004,upper_height,.008),Vector3(x,bottom+upper_height*.5,-spec.depth*.5+.004),Color("e6e8e1"),7,0,false).name="WallContactBack"
    cabinet.set_meta("handleless",true)
    cabinet.set_meta("wall_contact",true)
func _apply_finishes() -> void:
 var replacements:Dictionary={}
 for category in [4,6,7]:
  if category!=6 and choices[category].is_empty():continue
  var part:int=Catalog.PART_INDICES[category]
  var material:=ShaderMaterial.new()
  material.shader=preload("res://Levels/Level4/Assets/floor-finish.gdshader") if category==6 else preload("res://Levels/Level4/Assets/door-finish.gdshader")
  if category==4:
   material.shader=preload("res://Levels/Level6/CounterFinish.gdshader")
   material.set_shader_parameter("finish_color",Catalog.FINISH_COLORS[_variant(category)])
  if category==6:
   material.set_shader_parameter("wood",_variant(category)<4);material.set_shader_parameter("use_source",true);material.set_shader_parameter("finish_color",Catalog.FLOOR_COLORS[_variant(category)])
  material.set_shader_parameter("surface_texture",preload("res://Levels/Level4/EquipmentSelectionArt.gd").material_texture(category,_variant(category)))
  for entry in _materials[part]:replacements[entry.material]=material
 for mesh in scene.find_children("*","MeshInstance3D",true,false):
  if replacements.has(mesh.material_override):mesh.material_override=replacements[mesh.material_override]
func _build_room() -> void:
 var spec:=specification
 var minimum:Vector2=spec.room_minimum;var maximum:Vector2=spec.room_maximum
 room_bounds=AABB(Vector3(minimum.x,0,minimum.y),Vector3(maximum.x-minimum.x,spec.wall+.08,maximum.y-minimum.y))
 var floor_mesh:=_box(_groups[3],Vector3(room_bounds.size.x,.04,room_bounds.size.z),Vector3((minimum.x+maximum.x)*.5,-.020,(minimum.y+maximum.y)*.5),Color("cba87f"),3,0,false);floor_mesh.name="RoomOakFloor"
 var outline:=Node3D.new();outline.name="ConfiguredRoomOutline";scene.add_child(outline)
 var points:Array=[]
 for y in [0.0,spec.wall]:
  for corner in [Vector2(minimum.x,minimum.y),Vector2(maximum.x,minimum.y),Vector2(maximum.x,maximum.y),Vector2(minimum.x,maximum.y)]:points.append(Vector3(corner.x,y,corner.y))
 var edges:Array=[[0,1],[1,2],[2,3],[3,0],[4,5],[5,6],[6,7],[7,4],[0,4],[1,5],[2,6],[3,7]]
 for pair in edges:
  var delta:Vector3=points[pair[1]]-points[pair[0]]
  _box(outline,Vector3(maxf(absf(delta.x),.003),maxf(absf(delta.y),.003),maxf(absf(delta.z),.003)),(points[pair[0]]+points[pair[1]])*.5,Color("b1bdc3"),-1,0,false)
 for env in scene.find_children("*","WorldEnvironment",true,false):env.environment.background_color=Color.WHITE
func _update_camera() -> void:
 if not is_instance_valid(camera) or specification.is_empty():return
 var bounds:=room_bounds
 var target:=bounds.get_center()
 target.y=specification.wall*.48
 if specification.layout==3:target.z=specification.depth*.5+.5
 if flat_view:target=Vector3(0,specification.wall*.5,0)
 camera.position=target+Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*8
 camera.look_at(target,Vector3.UP);camera.h_offset=_pan_offset.x;camera.v_offset=_pan_offset.y
 var aspect:float=float(viewport.size.x)/maxf(1.0,viewport.size.y)
 if flat_view:
  camera.projection=Camera3D.PROJECTION_ORTHOGONAL
  camera.size=maxf(specification.wall+.45,(bounds.size.x+.2)/aspect)*(zoom/DEFAULT_ZOOM)
 else:
  camera.projection=Camera3D.PROJECTION_PERSPECTIVE
  var fit:float=.1
  for i in range(8):
   var point:Vector3=camera.to_local(bounds.get_endpoint(i))
   var distance:float=maxf(.1,-point.z)
   fit=maxf(fit,maxf(absf(point.y)/distance,absf(point.x)/(distance*aspect)))
  camera.fov=rad_to_deg(2*atan(fit*1.08*(zoom/DEFAULT_ZOOM)))
 _groups[3].visible=not flat_view
 viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
 queue_redraw();view_changed.emit()
class ConfigurationDimensions extends Control:
 var model:Control
 func _ready() -> void:mouse_filter=Control.MOUSE_FILTER_IGNORE
 func point(world:Vector3) -> Vector2:return model.camera.unproject_position(world)*size/Vector2(model.viewport.size)
 func dimension(a:Vector3,b:Vector3,value:String) -> void:
  var start:=point(a);var end:=point(b);var color:=Color("263d4d")
  draw_line(start,end,color,1.1,true)
  var tick:=Vector2(0,5) if absf(end.x-start.x)>absf(end.y-start.y) else Vector2(5,0)
  for p in [start,end]:draw_line(p-tick,p+tick,color,1,true)
  draw_string(ThemeDB.fallback_font,(start+end)*.5+Vector2(4,-7),value,HORIZONTAL_ALIGNMENT_LEFT,-1,13,color)
 func _draw() -> void:
  if not is_instance_valid(model) or not model.flat_view:return
  var spec:Dictionary=model.specification
  for run in spec.runs:
   var a:Vector2=Geometry.point_on(run,Vector2(-run.length*.5,run.depth*.5))
   var b:Vector2=Geometry.point_on(run,Vector2(run.length*.5,run.depth*.5))
   dimension(Vector3(a.x,-.13,a.y),Vector3(b.x,-.13,b.y),str(roundi(run.length*1000))+" mm")
  dimension(Vector3(spec.maximum.x+.18,0,0),Vector3(spec.maximum.x+.18,spec.height,0),str(roundi(spec.height*1000)))
  dimension(Vector3(spec.maximum.x+.38,0,0),Vector3(spec.maximum.x+.38,spec.wall,0),str(roundi(spec.wall*1000)))

# Additional Stage 10 products use the same canopy datum as the six original meshes.
func _build_catalog_hood(p:Dictionary) -> void:
 var group:Node3D=_groups[2]
 var run:Dictionary=specification.runs[specification.stove.run]
 var side:int=run.end_wall if specification.hood_mount=="side" else 0
 var x:float=HOOD_CENTER_X
 var z:float=MOUNT_WALL_FRONT+p.depth*.5
 var y:float=HOOD_BOTTOM
 var metal:Color=p.color
 var dark:=Color("212b31")
 var trim:Color=dark if p.style in ["ring","thin","direct","upper"] else metal.darkened(.22)
 group.set_meta("product",choices[2])
 _hood_piece(group,"MountedHoodCanopy",Vector3(.9,p.lip,p.depth),Vector3(x,y-p.lip*.5,z),metal)
 _hood_piece(group,"HoodRim",Vector3(.894,.009,.598),Vector3(x,y-p.lip+.004,z),trim)
 _hood_piece(group,"Intake",Vector3(.81,.006,.51),Vector3(x,y-p.lip-.003,z),dark)
 _hood_piece(group,"Rectifier",Vector3(.735,.008,.448),Vector3(x,y-p.lip-.008,z),trim)
 var dx:float=x+side*(.9-p.cover_width)*.5
 var dz:float=MOUNT_WALL_FRONT+p.cover_depth*.5 if specification.hood_mount=="back" else z
 var height:float=upper_band.height-p.lip
 var w:float=p.cover_width
 var d:float=p.cover_depth
 var ceiling:bool=specification.hood_mount=="ceiling"
 _hood_piece(group,"CeilingHoodDuct" if ceiling else "HoodCover",Vector3(w,height,d),Vector3(dx,y+height*.5,dz),metal)
 if p.style in ["ring","square","hvr","federica"]:
  var sleeve:float=height*(.54 if p.style=="hvr" else .26)
  _hood_piece(group,"Sleeve",Vector3(w+(.004 if side!=0 else .006),sleeve,d+(.004 if specification.hood_mount=="back" else .006)),Vector3(dx-side*.003,y+height-sleeve*.5,dz+(.003 if specification.hood_mount=="back" else 0.0)),metal.lightened(.16))
 if p.style=="square":
  _hood_piece(group,"SquareCollar",Vector3(w+(.058 if side!=0 else .06),.064,d+.06),Vector3(dx-side*.03,y+.032,dz),metal)
 if p.style=="upper":
  _hood_piece(group,"UpperOutlet",Vector3(.21,.16,.10),Vector3(x,y+height-.08,dz+d*.5+.05),metal.darkened(.12))
 var cx:float=x+(.24 if p.style=="hvr" else 0.0)
 var cy:float=y-p.lip*.5
 _hood_piece(group,"HoodControlPanel",Vector3(.18,minf(.024,p.lip*.65),.004),Vector3(cx,cy,z+.302),dark)
 for i in 5:
  _hood_piece(group,"Button",Vector3(.014,.006,.002),Vector3(cx+(i-2)*.027,cy,z+.305),Color("53dbfc") if i==4 else Color.WHITE)
 for sign_x in [-1,1]:
  _hood_piece(group,"TaskLight",Vector3(.11,.003,.018),Vector3(x+sign_x*.26,y-p.lip-.002,z+.27),Color("fff6d6"))
  if p.style=="release":
   _hood_piece(group,"ReleaseTab",Vector3(.045,.015,.014),Vector3(x+sign_x*.33,cy,z+.30),trim)
