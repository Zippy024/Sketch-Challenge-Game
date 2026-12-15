extends VBoxContainer
const UI=preload("res://KitchenUI.gd")
# All dimensions in metres. Each run is built in local coordinates facing +Z.
var lesson:=0
var scene:Node3D
var camera:Camera3D
var viewport:SubViewport
var yaw:=0.0
var pitch:=0.0
var zoom:=1.0
var focus:=Vector3(0,1,0)
var extent:=3.94
var dragging:=false
var materials:={}
const STEEL="a4b1bd"
const INK="222935"
const TOP="e7e4dc"
const BLUE="71b0db"
const GREEN="71cf9d"
const FINISH=["363941","254973","e3b783","c4bfb1","e6bb84","754328","615351","b6c7a4"]

func _ready():
 var area:=SubViewportContainer.new()
 area.name="OrbitArea"
 area.size_flags_vertical=SIZE_EXPAND_FILL
 area.stretch=true
 area.mouse_default_cursor_shape=CURSOR_DRAG
 add_child(area)
 viewport=SubViewport.new()
 viewport.own_world_3d=true
 viewport.msaa_3d=Viewport.MSAA_4X
 area.add_child(viewport)
 scene=Node3D.new()
 viewport.add_child(scene)
 camera=Camera3D.new()
 scene.add_child(camera)
 camera.projection=Camera3D.PROJECTION_ORTHOGONAL
 camera.environment=Environment.new()
 camera.environment.background_mode=Environment.BG_COLOR
 camera.environment.background_color=Color("edf6ff")
 camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 camera.environment.ambient_light_color=Color("eff5ff")
 camera.environment.ambient_light_energy=.32
 var sun:=DirectionalLight3D.new()
 scene.add_child(sun)
 sun.rotation_degrees=Vector3(-48,-32,0)
 sun.light_energy=.49
 sun.shadow_enabled=true
 sun.shadow_bias=.025
 var fill:=DirectionalLight3D.new()
 scene.add_child(fill)
 fill.rotation_degrees=Vector3(-30,115,0)
 fill.light_energy=.10
 _build()
 var bar:=HBoxContainer.new()
 bar.alignment=BoxContainer.ALIGNMENT_CENTER
 add_child(bar)
 for action in ["Left","Right","Out","In","Reset"]:
  var button:=Button.new()
  button.name=action
  button.text={"Left":"◀","Right":"▶","Out":"−","In":"+","Reset":"↺"}[action]
  button.custom_minimum_size=Vector2(48,34)
  UI.style_button(button,false,18)
  button.add_theme_font_override("font",UI.font(true,"en"))
  button.add_theme_color_override("font_color",Color("12366a"))
  for key in ["normal","hover","pressed","focus"]:
   var skin:=UI.box(Color.WHITE if key=="normal" else Color("ceeaff"),Color("93bee6"),10,4)
   skin.shadow_size=0
   button.add_theme_stylebox_override(key,skin)
  button.mouse_default_cursor_shape=CURSOR_POINTING_HAND
  button.pressed.connect(_action.bind(action))
  bar.add_child(button)
 area.gui_input.connect(_input_view)
 viewport.size_changed.connect(_update)
 _action("Reset")

func _action(action:String):
 match action:
  "Left":yaw-=PI/8
  "Right":yaw+=PI/8
  "In":zoom*=1.18
  "Out":zoom/=1.18
  "Reset":
   yaw=-.34 if lesson!=6 else -.12
   pitch=.43 if lesson<5 else .64
   zoom=1
 _update()

func _input_view(e:InputEvent):
 if e is InputEventMouseButton:
  if e.button_index==MOUSE_BUTTON_LEFT:dragging=e.pressed
  if e.pressed and e.button_index==MOUSE_BUTTON_WHEEL_UP:_action("In")
  if e.pressed and e.button_index==MOUSE_BUTTON_WHEEL_DOWN:_action("Out")
 elif (e is InputEventMouseMotion and dragging and e.button_mask&MOUSE_BUTTON_MASK_LEFT) or e is InputEventScreenDrag:
  yaw-=e.relative.x*.009
  pitch=clampf(pitch+e.relative.y*.009,.08,1.54)
  _update()
 elif e is InputEventMagnifyGesture:
  zoom*=e.factor
  _update()

func copy_view(other):
 yaw=other.yaw
 pitch=other.pitch
 zoom=other.zoom
 _update()

func _update():
 zoom=clampf(zoom,.65,2.8)
 camera.position=focus+Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*8
 camera.look_at(focus)
 camera.size=maxf(extent,(4.8 if lesson<5 else 5.65)/maxf(.1,viewport.size.aspect()))/zoom
 viewport.render_target_update_mode=SubViewport.UPDATE_ONCE

func _part(parent:Node3D,mesh:Mesh,pos:Vector3,color:String)->MeshInstance3D:
 if not materials.has(color):
  var mat:=StandardMaterial3D.new()
  mat.albedo_color=Color(color)
  mat.roughness=.65
  mat.metallic_specular=.22
  if color==STEEL:mat.metallic=.32
  if mat.albedo_color.a<1:mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  materials[color]=mat
 var node:=MeshInstance3D.new()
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
 mesh.radial_segments=24
 return _part(p,mesh,Vector3(x,y,z),c)

func _run(x,z,angle,width,finish):
 var p:=Node3D.new()
 scene.add_child(p)
 p.position=Vector3(x,0,z)
 p.rotation_degrees.y=angle
 _box(p,0,.06,0,width-.08,.12,.55,INK)
 _box(p,0,.48,0,width,.75,.61,finish)
 _box(p,0,.88,0,width+.035,.055,.68,TOP)
 _box(p,0,.48,.307,width-.005,.75,.003,"493e36")
 var count:=roundi(width/.62)
 var unit:float=width/count
 for i in range(count):
  var cx:float=-width/2+unit*(i+.5)
  for y in [.29,.66]:
   _box(p,cx,y,.321,unit-.012,.356,.024,finish)
   _box(p,cx,y+.132,.344,unit*.56,.021,.036,INK if lesson==0 else STEEL)
 return p

func _sink(p,x):
 _box(p,x,.914,.02,.83,.014,.44,STEEL)
 _box(p,x,.923,.02,.76,.008,.38,"465362")
 _box(p,x,.929,.04,.70,.006,.33,"74828c")
 for k in range(6):_box(p,x-.325+k*.036,.936,.04,.009,.01,.32,STEEL)
 _round(p,x,.934,.06,.04,.005,"46515a")
 _round(p,x,1.06,-.25,.022,.32,STEEL)
 _round(p,x,1.21,-.14,.019,.24,STEEL).rotation.x=PI/2
 _round(p,x,1.18,-.02,.021,.09,STEEL)
 _round(p,x+.09,.975,-.25,.023,.14,STEEL)

func _hob(p,x):
 _box(p,x,.917,0,.78,.018,.50,"171d26")
 for dx in [-.204,.204]:
  for dz in [-.123,.123]:
   _round(p,x+dx,.93,dz,.106,.009,"53616c")
   _round(p,x+dx,.936,dz,.097,.008,"222932")
 _box(p,x,1.81,0,.93,.07,.61,STEEL)
 _box(p,x,1.77,0,.84,.02,.5,INK)
 _box(p,x,2.135,-.08,.56,.59,.4,STEEL)
 if lesson in [0,6,7]:
  _box(p,x,.67,.344,.59,.29,.032,STEEL)
  _box(p,x,.67,.365,.43,.195,.018,INK)

func _build():
 var w:=3.9 if lesson<6 else 4.25
 var d:=2.3 if lesson<5 else 3.5
 var floor_panel=_box(scene,0,-.065,0,w,.13,d,"dba977")
 var wood:=ShaderMaterial.new()
 wood.shader=preload("res://Stage3Assets/Model/wood-floor.gdshader")
 floor_panel.material_override=wood
 var finish=FINISH[lesson]
 if lesson==5:extent=4.45
 if lesson==6:
  var left=_run(-.95,0,90,2.8,finish)
  var right=_run(.95,0,-90,2.8,finish)
  _hob(left,0)
  _sink(right,0)
  _box(scene,0,1.2,-1.55,3.28,2.4,.1,"605756")
  _box(scene,-1.34,1.2,0,.1,2.4,3.1,"776963")
  _box(scene,1.34,.57,0,.1,1.14,3.1,"776963")
  for x in [-.6,.6]:_box(scene,x,1.57,-1.37,.86,.05,.3,"c79c73")
  extent=5.36
  return
 if lesson==7:
  var back=_run(-.31,-1,0,2.7,finish)
  var arm=_run(1.36,.365,-90,2.04,finish)
  _hob(back,-.64)
  _sink(arm,0)
  _box(scene,0,1.2,-1.4,3.43,2.4,.1,"dedcd4")
  _box(scene,1.63,.97,.36,.03,.52,1.95,"bbecff88")
  _box(scene,-.31,.911,-1,2.7,.005,.68,"6adceb")
  _box(scene,1.36,.911,.365,.68,.005,2.04,"6adceb")
  extent=5.05
  return
 var z:=0.0 if lesson==5 else -.34
 var run=_run(0,z,0,3.12,finish)
 _sink(run,-.91 if lesson==0 else .91)
 _hob(run,1.03 if lesson==0 else -1.03)
 if lesson==0:
  _box(run,0,1.22,-.395,3.31,2.44,.1,BLUE)
  for i in range(1,16):
   _box(run,0,i*.15,-.343,3.12,.006,.004,"6897b8")
   for j in range(7):
    _box(run,-1.44+j*.44+(i%2)*.22,i*.15-.075,-.343,.005,.145,.004,"6897b8")
  for x in [-1.62,1.62]:_box(run,x,1.22,.03,.10,2.44,.85,"ded7cd")
  _box(run,-.14,1.48,-.31,.85,.4,.08,"c18a50")
  _box(run,-.14,1.48,-.26,.79,.34,.03,INK)
  _box(run,-.14,1.48,-.24,.74,.28,.02,"eaf9ff")
  _box(run,.19,.51,.345,.54,.71,.04,"43474e")
  _box(run,.19,.836,.37,.54,.067,.014,STEEL)
  _box(run,.19,.838,.38,.16,.034,.015,INK)
  _round(run,-.83,1.98,-.20,.069,.19,INK).rotation.x=-.7
  _round(run,-.83,1.9,-.13,.057,.012,"ffda91").rotation.x=-.7
  var lamp:=OmniLight3D.new()
  run.add_child(lamp)
  lamp.position=Vector3(-.83,1.72,-.12)
  lamp.light_color=Color("ffe4b6")
  lamp.light_energy=.16
  lamp.omni_range=.55
  for i in range(3):
   _round(run,-.25+i*.17,1.012,-.16,.064,.21,"d69442" if i==2 else INK)
   _round(run,-.25+i*.17,1.128,-.16,.067,.022,STEEL)
 elif lesson<5:
  var full:=lesson in [1,2,4]
  _box(run,-1.63,1.21 if full else .57,0,.11,2.42 if full else 1.14,.72,BLUE if full else GREEN)
  if lesson==1:
   _box(run,-.99,1.21,-.40,1.16,2.42,.11,BLUE)
   _box(run,.58,.57,-.40,1.98,1.14,.11,GREEN)
   for i in range(4):
    _box(run,-.35+.55*i,2.11,-.15,.54,.61,.39,finish)
    _box(run,-.35+.55*i,1.83,.055,.24,.015,.024,STEEL)
  elif lesson<4:
   _box(run,0,.57,-.40,3.2,1.14,.11,GREEN)
  if lesson<4:_box(run,1.63,.57,0,.11,1.14,.72,GREEN)
 if lesson in [4,5]:
  _box(run,-1.03,1.08,-.304,.84,.35,.022,"ff9a3088" if lesson==4 else "a6d7ef66")
