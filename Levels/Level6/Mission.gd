extends RefCounted
const RULES=preload("res://Levels/Level6/ConfiguratorRules.gd")
const CATALOG=preload("res://Levels/Level4/EquipmentCatalog.gd")
const FIELDS=[
 ["layout","Kitchen Layout",["I-Type","L-Type","Face-to-face","II-Type","Island"],1,"layout"],
 ["details","Layout Details",["Standard","Floor + Hood","Side Hood","Center Hood","Floor Only","Wall Units Only","Full Flat","End Wall","Float","Sink-side Facing","Wall-mounted","Sink-side Island"],0,"details"],
 ["plan","Plan Type",["Basic","Essential","Simple","Not applicable","Table Type","All Storage Type","Semi-storage Type","Rear-wall Hood","Side-wall Hood","Ceiling Hood"],3,"plan"],
 ["depth","Counter Depth",["650 mm","750 mm","933 mm"],0,""],
 ["floor","Floor Unit",["High Stocker","Front Open Low Dishwasher Type"],0,"floor"],
 ["unit","Unit Specification",["Door Pattern Stocker","Low Type Stocker"],0,"unit"],
 ["sink","Sink Position",["Left","Right"],1,"sink"],
 ["a","Dimensions (A)",["2250 mm", "2400 mm", "2550 mm", "2700 mm", "1650 mm", "1800 mm", "1950 mm", "2100 mm", "2600 mm", "2423 mm", "2573 mm", "2723 mm", "2446 mm", "2596 mm", "2746 mm", "1200 mm", "1350 mm", "1500 mm", "1523 mm", "1673 mm", "1823 mm", "1843 mm", "1546 mm", "1696 mm", "1846 mm", "1820 mm","Change size"],1,""],
 ["b","Dimensions (B)",["Not applicable","1800 mm","2400 mm","1650 mm","1200 mm","1350 mm","1500 mm"],1,""],
 ["upper","Wall Cabinet Height",["None","500 mm","600 mm","700 mm"],3,""],
 ["counter","Counter Height",["800 mm","850 mm","900 mm"],1,""],
 ["dishwasher","Dishwasher",["Install","Do not install"],0,"dishwasher"],
 ["heating","Heating Equipment",["Elect","Gas"],0,"heating"],
 ["width","Equipment Width",["W600","W750","Triple / Multi-wide"],1,"width"],
 ["wall","Room Height",["2200 mm","2400 mm","2500 mm"],1,""]]
const DISHWASHER_REQUEST={"install":true,"opening":"pull_out","width_mm":450}
const DISHWASHER_RULES=preload("res://Levels/Level6/DishwasherRules.gd")
const ITEMS: Array[String]=["sk006","mf004","rh006","es0002","mb0001","th0002","mw0001","go0001"]
static func defaults() -> Dictionary:
 var values:Dictionary={}
 for field in FIELDS:values[field[0]]=field[3]
 return values
static func complete(values:Dictionary) -> bool:
 for f in FIELDS:
  if f[0] in ["plan","unit"]:continue
  if not values.has(f[0]) or int(values[f[0]])<0 or int(values[f[0]])>=f[2].size():return false
  if not RULES.legal(f[0],int(values[f[0]]),values):return false
 var source=preload("res://Levels/Level6/SourceOptions.gd")
 if not source.valid(source.details(int(values.layout)),int(values.details)):return false

 if not source.valid(source.plans(values),int(values.get("plan",3))):return false
 if int(values.layout) in [1,3] and int(values.b)==0:return false
 if not RULES.custom_a_valid(values):return false
 if not fit_message(values).is_empty():return false
 return true
static func fit_message(values:Dictionary) -> String:
 var spec:=preload("res://Levels/Level6/LayoutGeometry.gd").describe(values)
 if spec.layout==1 and spec.dishwasher:
  var corner_width:float=spec.runs[0].modules[int(spec.runs[0].corner_module)]
  if corner_width<spec.depth:return "This length does not leave enough room for the corner and dishwasher. Increase A or omit the dishwasher."
 if spec.layout in [0,2,4]:
  var run:Dictionary=spec.runs[0]
  var bay:float=run.modules[int(run.stove_module)]
  if bay<spec.appliance-.025:return "The cooker bay is too short beside the dishwasher. Increase A or choose a narrower cooker."
 if spec.layout==1 and spec.runs[1].length<spec.appliance:
  return "The return counter is too short for this cooktop. Increase B or choose a narrower cooktop."
 return ""
static func evaluate(values:Dictionary,items:Array) -> Dictionary:
 var errors:Array[String]=[]
 var mismatches:Array[int]=[]
 for f in FIELDS:
  if f[0] not in ["plan","unit","floor"] and values.get(f[0],-1)!=f[3]:errors.append(f[1])
 if not DISHWASHER_RULES.matches(DISHWASHER_REQUEST,int(values.get("floor",-1))):errors.append("Floor Unit")
 if not preload("res://Levels/Level6/SourceOptions.gd").valid(preload("res://Levels/Level6/SourceOptions.gd").plans(values),int(values.get("plan",3))):errors.append("Plan Type")
 var required:Array=required_categories(values)
 for i in required:
  if i>=items.size() or items[i]!=ITEMS[i]:mismatches.append(i)
 if 2 in required and items.size()>2 and not preload("res://Levels/Level6/HoodCompatibility.gd").allowed(values,str(items[2])) and 2 not in mismatches:mismatches.append(2)
 return {"correct":errors.is_empty() and mismatches.is_empty(),"mismatches":mismatches,"configuration":errors,"matched":required.size()-mismatches.size()}
static func options(category:int,values:Dictionary) -> Array:
 if category not in required_categories(values):return []
 if category==2 and not values.get("consultation",false):return preload("res://Levels/Level6/HoodProducts.gd").options(preload("res://Levels/Level6/LayoutGeometry.gd").describe(values))
 var source:Array=CATALOG.CATEGORIES[category].options
 if category!=3:return source
 var prefix:String="gs" if values.get("heating",0)==1 else "es"
 return source.filter(func(option:Array):
  var id:String=str(option[0])
  if not id.begins_with(prefix):return false
  if prefix=="gs":return (id in ["gs0003","gs0004"])==(int(values.get("width",1))==2)
  return true)

static func required_categories(values:Dictionary) -> Array:
 var spec:=preload("res://Levels/Level6/LayoutGeometry.gd").describe(values)
 var result:Array=[]
 for category in range(8):
  if category==2 and spec.hood_mount=="none":continue
  if not spec.floor_visible and category in [0,1,3,4,5]:continue
  result.append(category)
 return result

static func request_issues(values:Dictionary) -> Array[String]:
 var issues:Array[String]=[]
 if not complete(values):issues.append("Configuration is incomplete or incompatible")
 for category in required_categories(values):
  var id:String=ITEMS[category]
  if not id in options(category,values).map(func(option:Array):return str(option[0])):issues.append("Unavailable request item: "+id)
  if category==2 and not preload("res://Levels/Level6/HoodCompatibility.gd").allowed(values,id):issues.append("Incompatible hood mounting: "+id)
 return issues
