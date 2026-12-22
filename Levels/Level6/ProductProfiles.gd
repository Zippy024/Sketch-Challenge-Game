extends RefCounted
# The drawing and installed meshes share the same approved product geometry.
const Base=preload("res://Levels/Level4/EquipmentKitchenModel.gd")
const Catalog=preload("res://Levels/Level4/EquipmentCatalog.gd")
static var _outlines:Dictionary={}
static func index(choices:Array,category:int) -> int:
 if choices.size()>category:
  for i in range(Catalog.CATEGORIES[category].options.size()):
   if choices[category]==Catalog.CATEGORIES[category].options[i][0]:return i
 return 0
static func sink(choices:Array) -> Dictionary:
 var i:int=index(choices,0);var variant:int=[0,3,5,4,1,2][i]
 return {"variant":variant,"size":Base.SINK_SIZES[variant],"tap_x":[.21,-.21,-.23,-.23,-.23,.18][i],"drain_z":-.12 if variant==3 else -.145}
static func sink_outline(choices:Array,inner:bool=false) -> PackedVector2Array:
 var variant:int=sink(choices).variant;var key:String="%d:%s"%[variant,str(inner)]
 if not _outlines.has(key):
  var helper:=Base.new()
  var points:PackedVector3Array=helper._sink_outline(.600 if inner else .636,.420 if inner else .456,.044,0,variant,inner)
  var result:=PackedVector2Array()
  # Dense source outlines are sampled, preserving their shaped rear ledges.
  for i in range(0,points.size(),maxi(1,points.size()/256)):result.append(Vector2(points[i].x-.75,points[i].z))
  helper.free();_outlines[key]=result
 return _outlines[key]
static func cooker(choices:Array,configuration:Dictionary) -> Dictionary:
 var id:String=str(Catalog.CATEGORIES[3].options[index(choices,3)][0])
 var result:Dictionary=Base.COOKTOP_PROFILES[id].duplicate()
 result.wide=bool(result.wide) or int(configuration.get("width",1))==2
 return result
static func burner_points(choices:Array,configuration:Dictionary,width:float) -> Array[Vector2]:
 var profile:=cooker(choices,configuration)
 var points:Array[Vector2]=[]
 if profile.wide:
  for i in range(3):points.append(Vector2((i-1)*width*.29,.005))
 elif profile.gas:points.assign([Vector2(-width*(.19/.75),.085),Vector2(width*(.19/.75),.085),Vector2(0,-.125)])
 else:points.assign([Vector2(-width*(.19/.75),.018),Vector2(width*(.19/.75),.018)])
 return points
static func hood(choices:Array) -> Dictionary:
 if choices.size()>2 and preload("res://Levels/Level6/HoodProducts.gd").EXTRA.has(choices[2]):return preload("res://Levels/Level6/HoodProducts.gd").profile(choices[2])
 var i:int=index(choices,2)
 return {"index":i,"cover_width":[.86,.86,.30,.86,.75,.42][i],"depth":.65 if i==5 else (.605 if i==4 else .60),"cover_depth":[.375,.343,.28,.343,.345,.33][i],"color":Color("252b2e") if i in [1,4] else Color("aebbc0"),"boot":i==4}
