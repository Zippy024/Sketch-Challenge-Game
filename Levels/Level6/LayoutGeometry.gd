extends RefCounted
const Rules=preload("res://Levels/Level6/ConfiguratorRules.gd")
const ROOM_SIZE:=Vector2(6.0,4.0)
# One dimensioned installation description, shared by the model and drawings.
static func number(values:Dictionary,key:String,choices:Array,fallback:int) -> float:
 var index:int=int(values.get(key,fallback))
 return float(choices[clampi(index,0,choices.size()-1)])/1000.0
static func describe(values:Dictionary) -> Dictionary:
 var a:float=number(values,"a",Rules.A_MM,1)
 if int(values.get("a",-1))==26:a=float(values.get("a_mm",2550))/1000.0
 var b:float=number(values,"b",[1800,1800,2400,1650,1200,1350,1500],1)
 var d:float=number(values,"depth",[650,750,933],0)
 var h:float=number(values,"counter",[800,850,900],1)
 var wall:float=number(values,"wall",[2200,2400,2500],1)
 var appliance:float=number(values,"width",[600,750,900],1)
 var kind:int=clampi(int(values.get("layout",0)),0,4)
 var detail:int=int(values.get("details",1))
 var style:int={6:3,7:2,8:3,9:0,10:0,11:3}.get(detail,detail)
 var sink_left:bool=int(values.get("sink",1))==0
 var runs:Array=[{"length":a,"depth":d,"center":Vector2.ZERO,"angle":0.0}]
 if kind==1:
  runs.append({"length":b-d,"depth":d,"center":Vector2((a*.5-d*.5) if sink_left else (-a*.5+d*.5),b*.5),"angle":-PI*.5 if sink_left else PI*.5})
 elif kind==3:
  runs.append({"length":b,"depth":d,"center":Vector2(0,d+1.0),"angle":PI})
 # Each run owns its real module widths, fixture bays and wall attachments.
 var dishwasher:bool=int(values.get("dishwasher",1))==0
 var main_modules:Array=[]
 if dishwasher:
  var side:float=(a-.45)*.5
  main_modules=[side,.45,side]
  if side<.77:
   main_modules=[.77,.45,a-.45-.77] if sink_left else [a-.45-.77,.45,.77]
 else:
  var stove_bay:float=maxf(.75,appliance)
  var sink_bay:float=maxf(.77,minf(1.05,a-stove_bay-.30))
  main_modules=[stove_bay,a-stove_bay-sink_bay,sink_bay]
  if sink_left:main_modules.reverse()
 # Fixed island from the Stage 9 drawing, including its two 15 mm ends.
 if values.get("consultation",false):
  main_modules=[.765,.30,.45,1.065]
  runs[0].dishwasher_module=2
 runs[0].modules=main_modules
 for index in range(runs.size()):
  runs[index].back_wall=false;runs[index].end_wall=0;runs[index].upper=false
  if index>0:
   var span:float=runs[index].length
   var bay:float=minf(span,appliance)
   var rest:float=span-bay
   var rest_modules:Array=[]
   if rest>.001:
    var count:int=maxi(1,roundi(rest/.75))
    for part in range(count):rest_modules.append(rest/count)
   var stove_at_start:bool=not sink_left if kind==1 else sink_left
   runs[index].modules=([bay]+rest_modules) if stove_at_start else (rest_modules+[bay])
   runs[index].stove_module=0 if stove_at_start else runs[index].modules.size()-1
 if kind==1:
  runs[0].corner_module=main_modules.size()-1 if sink_left else 0
  runs[0].corner_side=1 if sink_left else -1
 var sink_offset:float=-a*.5+float(main_modules[0])*.5 if sink_left else a*.5-float(main_modules[-1])*.5
 var stove_run:int=1 if kind in [1,3] else 0
 var stove_offset:float=0.0
 if stove_run==0:
  stove_offset=a*.5-float(main_modules[-1])*.5 if sink_left else -a*.5+float(main_modules[0])*.5
  runs[0].stove_module=main_modules.size()-1 if sink_left else 0
 else:
  var stove_modules:Array=runs[stove_run].modules
  stove_offset=-float(runs[stove_run].length)*.5+float(stove_modules[0])*.5 if int(runs[stove_run].stove_module)==0 else float(runs[stove_run].length)*.5-float(stove_modules[-1])*.5
 if values.get("consultation",false):
  stove_offset=-.9
  sink_offset=.75
 var sink:Dictionary={"run":0,"offset":sink_offset}
 var stove:Dictionary={"run":stove_run,"offset":stove_offset}
 var hood_mount:String="back"
 var upper_runs:Array[int]=[]
 var floor_visible:bool=detail!=5
 var floating:bool=detail==8
 if kind==0:
  if detail in [0,1,4,5]:runs[0].back_wall=true
  elif detail==2:runs[0].end_wall=-1 if stove_offset<=0 else 1;hood_mount="side"
  elif detail==3:hood_mount="ceiling"
  if detail in [0,5]:upper_runs.append(0)
 elif kind==1:
  runs[0].back_wall=true;runs[1].back_wall=true
  if detail in [0,5]:upper_runs.assign([0,1])
 elif kind==2:
  runs[0].end_wall=-1 if stove_offset<=0 else 1
  hood_mount="side" if detail==6 else ("back" if detail==7 else "ceiling")
 elif kind==3:
  runs[1].back_wall=true
  if detail==10:runs[0].back_wall=true
  elif detail==9:
   runs[0].end_wall=-1
   # A shorter sink run still ends at the same side wall as the cooker run.
   runs[0].center.x=(a-maxf(a,b))*.5
  hood_mount={7:"back",8:"side",9:"ceiling"}.get(int(values.get("plan",7)),"back") if detail==10 else "back";upper_runs.append(1)
 else:hood_mount="ceiling"
 # Opposing wall-mounted runs use the same fixed room depth.
 if kind==3:runs[1].center.y=ROOM_SIZE.y-d-(0.0 if detail==10 else 1.0)
 if detail in [4,5]:hood_mount="none"
 var upper_height:float=number(values,"upper",Rules.UPPER_MM,3)
 if upper_height<=0:upper_runs.clear()
 for index in upper_runs:runs[index].upper=true
 var minimum:=Vector2(INF,INF);var maximum:=Vector2(-INF,-INF)
 for run in runs:
  for x in [-run.length*.5,run.length*.5]:
   for z in [-d*.5,d*.5]:
    var point:=point_on(run,Vector2(x,z))
    minimum=minimum.min(point);maximum=maximum.max(point)
 var room_min:Vector2=minimum-Vector2(1.0,1.0)
 var room_max:Vector2=maximum+Vector2(1.0,1.0)
 # Wall coordinates are derived from cabinet backs / ends, never arbitrary padding.
 for run in runs:
  if run.back_wall:
   var rear:Vector2=point_on(run,Vector2(0,-d*.5))
   var normal:=Vector2(sin(float(run.angle)),cos(float(run.angle)))
   if normal.y>.5:room_min.y=rear.y
   elif normal.y<-.5:room_max.y=rear.y
   elif normal.x>.5:room_min.x=rear.x
   elif normal.x<-.5:room_max.x=rear.x
  if int(run.end_wall)!=0:
   var endpoint:Vector2=point_on(run,Vector2(float(run.end_wall)*float(run.length)*.5,0))
   if int(run.end_wall)<0:room_min.x=endpoint.x
   else:room_max.x=endpoint.x
 # Keep the floor footprint fixed for every kitchen size/type. Anchor the
 # envelope to the installation wall so wall-backed units remain attached.
 var fixed_min:=room_min
 if kind==3 and detail==10:fixed_min.y=-d*.5
 for run in runs:
  if run.back_wall:
   var normal:=Vector2(sin(float(run.angle)),cos(float(run.angle)))
   if normal.x<-.5:fixed_min.x=room_max.x-ROOM_SIZE.x
   if normal.y<-.5:fixed_min.y=room_max.y-ROOM_SIZE.y
  if int(run.end_wall)>0:fixed_min.x=room_max.x-ROOM_SIZE.x
 room_min=fixed_min
 room_max=room_min+ROOM_SIZE
 var plan:int=int(values.get("plan",0))
 # Source branches distinguish I-type equipment packages from rear-storage plans.
 var storage_layout:bool=kind in [2,4] or (kind==3 and detail in [9,11])
 var rear_storage:String=("all" if plan==5 else ("partial" if plan==6 else "plain")) if storage_layout else "plain"
 return {"layout":kind,"a":a,"b":b if kind in [1,3] else 0.0,"depth":d,"height":h,"wall":wall,"appliance":appliance,"runs":runs,"sink":sink,"stove":stove,"minimum":minimum,"maximum":maximum,"room_minimum":room_min,"room_maximum":room_max,"dishwasher":dishwasher,"details":style,"detail_variant":detail,"plan":plan,"rear_storage":rear_storage,"floor":int(values.get("floor",0)),"heating":int(values.get("heating",0)),"hood_mount":hood_mount,"hood_mount_family":"none" if hood_mount=="none" else ("ceiling" if hood_mount=="ceiling" else "wall"),"upper_runs":upper_runs,"floor_visible":floor_visible,"floating":floating,"unit":"low_type_stocker" if int(values.get("floor",0))==1 else "door_pattern_stocker","upper_height":upper_height}

static func point_on(run:Dictionary,local:Vector2) -> Vector2:
 var angle:float=run.angle
 return run.center+Vector2(cos(angle)*local.x+sin(angle)*local.y,-sin(angle)*local.x+cos(angle)*local.y)
static func modules(spec:Dictionary,run_index:int) -> Array:
 return spec.runs[run_index].modules.duplicate()

static func footprint(spec:Dictionary,run_index:int) -> PackedVector2Array:
 var run:Dictionary=spec.runs[run_index]
 var points:=PackedVector2Array()
 for corner in [Vector2(-run.length*.5,-run.depth*.5),Vector2(run.length*.5,-run.depth*.5),Vector2(run.length*.5,run.depth*.5),Vector2(-run.length*.5,run.depth*.5)]:points.append(point_on(run,corner))
 return points
static func fixture_point(spec:Dictionary,fixture:String) -> Vector2:
 var placement:Dictionary=spec[fixture]
 return point_on(spec.runs[placement.run],Vector2(placement.offset,0))

static func hood_band(spec:Dictionary,hood_id:String) -> Dictionary:
 var index:int=["rh001","rh002","rh003","rh004","rh005","rh006"].find(hood_id)
 if index<0:index=0
 var thickness:float=[.035,.035,.045,.035,.080,.030][index]
 var bottom:float=spec.wall-.75 if spec.hood_mount=="ceiling" else spec.height+.8-thickness
 var top:float=spec.wall if spec.hood_mount=="ceiling" else minf(spec.wall-.05,bottom+.75)
 # The boot body is 400 mm including its 80 mm lip; the upper fascia
 # adds 200 mm without stretching the sloping body.
 # Keep the shared upper installation line while retaining this shorter body.
 if index==4:bottom=top-.600
 var height:float=top-bottom
 var front:float=[.375,.343,.320,.343,.345,.330][index]
 return {"top":top,"bottom":bottom,"height":top-bottom,"front_depth":front,"hood_width":.75 if index==4 else .9,"canopy_thickness":thickness}

# Installation type is an explicit product capability. Never change the selected
# layout's mounting method to make an incompatible product fit.
const HOOD_MOUNTS={"rh001":"back","rh002":"back","rh003":"ceiling","rh004":"back","rh005":"back","rh006":"back"}
static func product_mount(spec:Dictionary,id:String) -> String:
 var required:String=str(HOOD_MOUNTS.get(id,""))
 if required.is_empty() or required!=spec.hood_mount:return ""
 if required=="back":
  var run:Dictionary=spec.runs[int(spec.stove.run)]
  if not run.back_wall and spec.detail_variant!=7:return ""
 return required
static func apply_product_mount(spec:Dictionary,_id:String) -> Dictionary:
 # Both 2D and 3D preserve the user's mounting selection.
 return spec

# Illustrative training dimensions: source references show the relative stocker
# heights, but do not provide millimetre values. Keep both views on one rule.
static func stocker_height(spec:Dictionary) -> float:
 return .10 if int(spec.get("floor",0))==1 else .16
static func dishwasher_bottom(spec:Dictionary,bottom:float) -> float:
 return bottom+stocker_height(spec)+.008

static func cabinet_band(spec:Dictionary,hood_id:String) -> Dictionary:
 var band:=hood_band(spec,hood_id).duplicate()
 band.height=float(spec.get("upper_height",.7));band.bottom=band.top-band.height
 return band
static func upper_interval(spec:Dictionary,index:int,front_depth:float) -> Vector2:
 var run:Dictionary=spec.runs[index]
 var extra:float=spec.depth-front_depth if spec.layout==1 and index==1 else 0.0
 var mirrored:bool=spec.layout==1 and index==1 and float(run.angle)<0
 return Vector2(-run.length*.5-(extra if mirrored else 0.0),run.length*.5+(0.0 if mirrored else extra))
