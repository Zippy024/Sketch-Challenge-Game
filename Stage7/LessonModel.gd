extends VBoxContainer
const HOOD_TOP:=1.845
const ROOM_HEIGHT:=2.68
const FRAME="a8b7c5"
const CAMERA_DISTANCE:=12.0
const WALL="f8f8f6"
var pulse_time:=0.0
var last_tint:=-1.0
var side_wall:MeshInstance3D
var rear_wall:MeshInstance3D
var frame_width:=5.0
# All dimensions in metres. Each run is built in local coordinates facing +Z.
var lesson:=0
var highlight_walls:=false
var scene:Node3D
var camera:Camera3D
var viewport:SubViewport
var yaw:=0.0
var pitch:=0.0
var zoom:=1.0
var focus:=Vector3(0,1.25,0)
var extent:=3.78
signal open_requested
var dragging:=false
var tap_pending:=false
var origin:=Vector2.ZERO
var fingers:={}
var materials:={}
const STEEL="889397"
const INK="222935"
const TOP="e7e4dc"
const BLUE="71b0db"
const GREEN="71cf9d"
const COOKSCREEN="a6d7ef66"
const SCREEN_HIGHLIGHT="ff8e18df"
const FINISH=["363941","254973","e3b783","c4bfb1","e6bb84","754328","615351","b6c7a4"]

func _ready():
 var area:=TextureRect.new()
 area.name="OrbitArea"
 area.size_flags_vertical=SIZE_EXPAND_FILL
 area.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 area.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 area.mouse_filter=Control.MOUSE_FILTER_STOP
 area.mouse_default_cursor_shape=CURSOR_DRAG
 add_child(area)
 viewport=SubViewport.new()
 viewport.own_world_3d=true
 viewport.msaa_3d=Viewport.MSAA_4X
 add_child(viewport)
 area.texture=viewport.get_texture()
 scene=Node3D.new()
 viewport.add_child(scene)
 camera=Camera3D.new()
 scene.add_child(camera)
 camera.projection=Camera3D.PROJECTION_PERSPECTIVE
 camera.environment=Environment.new()
 camera.environment.background_mode=Environment.BG_COLOR
 camera.environment.background_color=Color.WHITE
 camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 camera.environment.ambient_light_color=Color.WHITE
 camera.environment.ambient_light_energy=.65
 var sun:=DirectionalLight3D.new()
 scene.add_child(sun)
 sun.rotation_degrees=Vector3(-60,-18,0)
 sun.light_energy=.30
 sun.shadow_enabled=false

 var fill:=DirectionalLight3D.new()
 scene.add_child(fill)
 fill.rotation_degrees=Vector3(-30,115,0)
 fill.light_energy=.11
 _build()
 set_process(highlight_walls and (materials.has(BLUE) or materials.has(GREEN) or materials.has(COOKSCREEN)))
 area.gui_input.connect(_input_view)
 area.resized.connect(_resize.bind(area))
 _resize(area)
 _action("Reset")

func _resize(area:TextureRect):
 if area.size.x<1 or area.size.y<1:return
 # Supersample inside the lesson, cap the larger viewer for mobile GPUs.
 var ratio:=minf(3.0,minf(2048.0/area.size.x,1440.0/area.size.y))
 viewport.size=Vector2i((area.size*ratio).round())
 _update()

func _action(action:String):
 match action:
  "In":zoom*=1.18
  "Out":zoom/=1.18
  "Reset":
   yaw=0.0
   pitch=.11 if lesson<5 else .14
   zoom=1
 _update()

func _begin_view(pos:Vector2):
 origin=pos
 tap_pending=true

func _finish_view(pos:Vector2):
 var tapped:=tap_pending and pos.distance_to(origin)<8
 tap_pending=false
 if tapped:open_requested.emit()

func _orbit(pos:Vector2,delta:Vector2):
 if tap_pending and pos.distance_to(origin)<8:return
 tap_pending=false
 yaw-=delta.x*.009
 pitch=clampf(pitch+delta.y*.009,.08,1.54)
 _update()

func _input_view(e:InputEvent):
 # Touch devices also synthesize mouse events.
 if e.device==InputEvent.DEVICE_ID_EMULATION:return
 if e is InputEventScreenTouch:
  if e.pressed:
   fingers[e.index]=e.position
   if fingers.size()==1:_begin_view(e.position)
   else:tap_pending=false
  else:
   fingers.erase(e.index)
   if e.canceled:tap_pending=false
   if fingers.is_empty():_finish_view(e.position)
 elif e is InputEventScreenDrag and fingers.has(e.index):
  if fingers.size()==2:
   var other:Vector2=fingers.values()[1 if fingers.keys()[0]==e.index else 0]
   var previous:float=other.distance_to(fingers[e.index])
   if previous>1:
    zoom*=other.distance_to(e.position)/previous
    _update()
  elif fingers.size()==1:_orbit(e.position,e.relative)
  fingers[e.index]=e.position
 elif e is InputEventMouseButton:
  if e.button_index==MOUSE_BUTTON_LEFT:
   if e.pressed:_begin_view(e.position)
   elif dragging:_finish_view(e.position)
   dragging=e.pressed
  elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
   tap_pending=false
   _action("In" if e.button_index==MOUSE_BUTTON_WHEEL_UP else "Out")
 elif e is InputEventMouseMotion and dragging and e.button_mask&MOUSE_BUTTON_MASK_LEFT:
  _orbit(e.position,e.relative)
 elif e is InputEventMagnifyGesture and fingers.is_empty():
  tap_pending=false
  zoom*=e.factor
  _update()

func copy_view(other):
 yaw=other.yaw
 pitch=other.pitch
 zoom=other.zoom
 _update()

func _update():
 zoom=clampf(zoom,.65,2.8)
 camera.position=focus+Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*CAMERA_DISTANCE
 camera.look_at(focus)
 # Cut away the room shell only when viewing it from outside.
 if side_wall:side_wall.visible=camera.position.x>=side_wall.position.x
 if rear_wall:rear_wall.visible=camera.position.z>=rear_wall.position.z
 var span:=maxf(extent,frame_width/maxf(.1,viewport.size.aspect()))
 camera.fov=rad_to_deg(2*atan(span/(2.0*CAMERA_DISTANCE*zoom)))
 viewport.render_target_update_mode=SubViewport.UPDATE_ONCE

func _part(parent:Node3D,mesh:Mesh,pos:Vector3,color:String)->MeshInstance3D:
 if not materials.has(color):
  var mat:=StandardMaterial3D.new()
  mat.albedo_color=Color(WALL if color in [BLUE,GREEN] else color)
  mat.roughness=.65
  mat.metallic_specular=.22
  if color==STEEL:mat.metallic=.32
  if color in [BLUE,GREEN,WALL]:
   mat.emission_enabled=true
   mat.emission=Color("414141")
  if mat.albedo_color.a<1:mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  materials[color]=mat
 var node:=MeshInstance3D.new()
 if color==FRAME:node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 node.mesh=mesh
 node.material_override=materials[color]
 parent.add_child(node)
 node.position=pos
 return node

func _box(p,x,y,z,w,h,d,c):
 var mesh:=BoxMesh.new()
 mesh.size=Vector3(w,h,d)
 return _part(p,mesh,Vector3(x,y,z),c)

func _round(p,x,y,z,r,h,c):
 var mesh:=CylinderMesh.new()
 mesh.top_radius=r
 mesh.bottom_radius=r
 mesh.height=h
 mesh.radial_segments=40
 return _part(p,mesh,Vector3(x,y,z),c)

func _run(x,z,angle,width,finish,basin=null):
 var p:=Node3D.new()
 scene.add_child(p)
 p.position=Vector3(x,0,z)
 p.rotation_degrees.y=angle
 _box(p,0,.06,0,width-.08,.12,.55,INK)
 _box(p,0,.39,0,width,.57,.61,finish)
 _box(p,0,.76,-.28,width,.19,.05,finish)
 if basin==null:
  _box(p,0,.88,0,width+.035,.055,.68,TOP)
 else:
  # Worktop sections leave an open well for the recessed steel bowl.
  for side in [-1,1]:
   var span:float=width*.5-.39-side*basin
   var center:float=basin+side*(.39+span*.5)
   _box(p,center,.76,0,span,.19,.61,finish)
   _box(p,center+side*.008,.88,0,span+.016,.055,.68,TOP)
  _box(p,basin,.88,-.26,.78,.055,.16,TOP)
  _box(p,basin,.88,.28,.78,.055,.12,TOP)
 _box(p,0,.48,.307,width-.005,.75,.003,"493e36")
 if lesson==0:
  for section in [[-.91,1.29],[.61,.34],[1.17,.75]]:
   for y in [.29,.66]:
    _box(p,section[0],y,.321,section[1],.356,.024,finish)
    if y<.5 or section[0]==.61:
     _box(p,section[0],y+.13,.35,section[1]*.53,.018,.034,"12171c")
  return p
 var count:=roundi(width/.78)
 var unit:float=width/count
 for i in range(count):
  var cx:float=-width/2+unit*(i+.5)
  for y in [.29,.66]:
   _box(p,cx,y,.321,unit-.009,.36,.024,finish)
   if basin==null and y>.5 and ((lesson==7 and i==0) or (lesson==6 and i==1) or (lesson<5 and i==0)):continue
   _box(p,cx,y+.132,.344,unit*.66,.022,.035,STEEL if lesson>=2 else "24292c")
 return p

func _sink(p,x):
 _box(p,x,.69,.02,.78,.016,.40,"788792")
 for side in [-1,1]:
  _box(p,x+side*.38,.8,.02,.02,.22,.40,"8e9faa")
  _box(p,x,.8,.02+side*.19,.78,.22,.02,"71818e")
  _box(p,x+side*.391,.912,.02,.05,.014,.45,STEEL)
  _box(p,x,.912,.02+side*.2,.74,.014,.05,STEEL)
 
 _round(p,x+.08,.701,.06,.045,.005,"394759")
 if lesson==7:x-=.27
 _round(p,x,.93,-.25,.045,.05,STEEL)
 _round(p,x,1.04,-.25,.023,.23,STEEL)
 for k in range(25):
  var t:=PI*k/24
  var pipe=_round(p,x,1.15+.118*sin(t),-.132-.118*cos(t),.02,.018,STEEL)
  pipe.rotation.x=t
 _round(p,x,1.12,-.014,.025,.07,STEEL)
 _round(p,x+.09,.975,-.25,.023,.14,STEEL)

func _hob(p,x):
 _box(p,x,.917,0,.78,.018,.50,"171d26")
 for dx in [-.204,.204]:
  for dz in [-.123,.123]:
   _round(p,x+dx,.93,dz,.106,.009,"53616c")
   _round(p,x+dx,.936,dz,.097,.008,"222932")
 # The integrated hood meets the wall behind the cabinet and projects at the front.
 var hood_back:=-.34 if lesson==1 else -.305
 _box(p,x,HOOD_TOP-.035,(.305+hood_back)/2,.93,.07,.305-hood_back,"c6cdd0" if lesson==1 else STEEL)
 _box(p,x,1.77,0,.84,.02,.5,INK)
 if lesson!=1:_box(p,x,2.135,-.145,.54,.59,.4,STEEL)
 _box(p,x,1.804,.31,.91,.014,.012,"67717d")
 _box(p,x+.29,1.823,.312,.20,.027,.009,INK)
 for j in range(4):_round(p,x+.23+j*.04,1.823,.32,.008,.011,TOP).rotation.x=PI/2
 if lesson in [2,3,4,5,6]:
  _box(p,x,2.457,-.12,.8,.054,.61,"b2b9be")
 for i in range(8):_box(p,x-.32+.09*i,1.755,0,.015,.012,.42,STEEL)
 if lesson in [0,1,2,3,4,6,7]:
  _box(p,x,.67,.354,.59,.29,.04,STEEL)
  _box(p,x,.67,.375,.53,.225,.018,INK)
  _box(p,x-.07,.67,.386,.34,.13,.009,"10181d")
  _box(p,x-.07,.64,.39,.30,.009,.008,"d79240")
  for i in range(3):
   _round(p,x+.14+.045*i,.69,.39,.009,.014,STEEL).rotation.x=PI/2

func _process(delta:float):
 if not highlight_walls or not is_visible_in_tree():return
 pulse_time=fmod(pulse_time+delta,3.4)
 var tint:=snappedf(smoothstep(.6,1.55,minf(pulse_time,3.4-pulse_time)),.0625)
 if tint==last_tint:return
 last_tint=tint
 for key in [BLUE,GREEN]:
  if materials.has(key):
   materials[key].albedo_color=Color(WALL).lerp(Color(key),tint*.68)
 if materials.has(COOKSCREEN):
  materials[COOKSCREEN].albedo_color=Color(COOKSCREEN).lerp(Color(SCREEN_HIGHLIGHT),tint)
 viewport.render_target_update_mode=SubViewport.UPDATE_ONCE

func _room(w:float,d:float):
 var ink:=FRAME
 var line:=.007
 var h:=ROOM_HEIGHT
 for side in [-1,1]:
  _box(scene,0,h,side*d/2,w,line,line,ink)
  _box(scene,side*w/2,h,0,line,line,d,ink)
  for end in [-1,1]:
   _box(scene,side*w/2,h/2,end*d/2,line,h,line,ink)
 var edge:StandardMaterial3D=materials[ink]
 edge.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 frame_width=w*(1.22 if lesson<5 else 1.30)

func _build():
 var w:=5.4 if lesson==5 else 5.1
 var d:=3.0 if lesson<5 else 4.0
 _room(w,d)
 _box(scene,0,-.057,0,w,.09,d,"976349")
 for i in range(16):
  _box(scene,0,-.008,(i-7.5)*d/16,w,.016,d/16-.001,["a86d50","a36b4d","ab7254","a96f52"][i%4])
 # Anchor the outside faces to the same coordinates as the room outline.
 var west:float=-w/2
 var rear:float=-d/2
 var h:=ROOM_HEIGHT
 var finish=FINISH[lesson]
 if lesson>=5:extent=4.55
 if lesson==6:
  # The galley is viewed along its aisle. Only the hob run touches a room wall.
  var hob_x:=west+.1+.34
  var sink_x:=hob_x+1.90
  var left=_run(hob_x,0,90,2.8,finish)
  var right=_run(sink_x,0,-90,2.8,finish,0.0)
  _hob(left,0)
  _sink(right,0)
  side_wall=_box(scene,west+.05,h/2,0,.1,h,d,BLUE)
  _box(scene,sink_x+.39,.57,0,.1,1.14,3.1,GREEN)
  return
 if lesson==7:
  # Both arms share the inside corner of the two perimeter walls.
  var x0:=west+.10
  var z0:=rear+.11
  var center:=x0+.0175+1.24
  var back=_run(center,z0+.34,0,2.48,finish)
  _box(scene,center+1.4025,.88,z0+.34,.29,.055,.68,TOP)
  _box(scene,center+1.37,.43,z0+.34,.29,.85,.61,finish)
  var arm=_run(center+1.2075,z0+1.6165,-90,1.838,finish,-.06)
  _hob(back,-.82667)
  _sink(arm,-.06)
  rear_wall=_box(scene,0,h/2,rear+.055,w,h,.11,BLUE)
  side_wall=_box(scene,west+.05,h/2,.055,.10,h,d-.11,BLUE)
  # Short frosted splash guard behind the basin.
  _box(arm,.10,1.074,-.316,.86,.29,.012,"b7ccd6ec")
  for x in [-.32,.52]:
   _box(arm,x,.96,-.316,.025,.105,.036,STEEL)
  for i in range(1,10):
   _box(rear_wall,.05,.91+.148*i-h/2,.057,w-.10,.003,.002,"cac8c4")
  return
 var x:=0.0
 var z:=0.0
 if lesson==0:
  x=west+.10+1.5775
  z=rear+.10+.34
 elif lesson in [1,2,4]:
  x=west+.11+1.5775
 var run=_run(x,z,0,3.12,finish,-.91 if lesson==0 else .91)
 _sink(run,-.91 if lesson==0 else .91)
 _hob(run,1.03 if lesson==0 else -1.03)
 if lesson==0:
  rear_wall=_box(scene,0,h/2,rear+.05,w,h,.1,BLUE)
  for i in range(1,18):
   _box(rear_wall,.05,i*.15-h/2,.052,w-.10,.006,.004,"d0d6da")
   for j in range(11):
    _box(rear_wall,west+.24+j*.44+(i%2)*.22,i*.15-.075-h/2,.052,.005,.145,.004,"d0d6da")
  side_wall=_box(scene,west+.05,h/2,.05,.10,h,d-.10,WALL)
  _box(run,.085,.49,.33,.68,.74,.04,"43474e")
  _box(run,.085,.836,.37,.68,.067,.014,STEEL)
  _box(run,.085,.838,.38,.16,.034,.015,INK)
 elif lesson<5:
  var full:=lesson in [1,2,4]
  if full:side_wall=_box(scene,west+.055,h/2,0,.11,h,d,BLUE)
  else:_box(run,-1.63,.57,0,.11,1.14,.72,GREEN)
  if lesson==1:
   _box(run,-.99375,h/2,-.395,1.1675,h,.11,BLUE)
   # Ceiling drop behind the upper units, leaving the opening above the sink.
   var bottom:=HOOD_TOP
   var height:=h-bottom
   var center_y:=bottom+height/2
   var wall_face:=-.34
   var thickness:=.11
   var wall_z:=wall_face-thickness/2
   _box(run,.58,.57,wall_z,1.98,1.14,thickness,GREEN)
   _box(run,.58,center_y,wall_z,1.98,height,thickness,WALL)
   var depth:=.39
   # Two flush doors hide the duct. The other four continue to the sink end.
   var hood_edge:=-1.03+.93/2
   var door_width:=(hood_edge+1.5775)/2
   var module_width:=(1.57-hood_edge)/4
   _box(run,-.00375,center_y,wall_face+.01,3.1475,height,.02,INK)
   for i in range(6):
    var width:=door_width if i<2 else module_width
    var cx:=hood_edge+width*(i-1.5)
    _box(run,cx,center_y,wall_face+(depth+.02)/2,width-.009,height,depth-.02,finish)
    if i>=2:_box(run,cx,bottom+.035,wall_face+depth+.012,.24,.015,.024,STEEL)
  elif lesson<4:
   _box(run,0,.57,-.395,3.2,1.14,.11,GREEN)
  if lesson<4:_box(run,1.63,.57,0,.11,1.14,.72,GREEN)
 if lesson in [4,5]:
  _box(run,-1.03,1.08,-.304,.84,.35,.022,COOKSCREEN)

