extends Node
const Rules=preload("res://Levels/Level6/ConfiguratorRules.gd")
const Source=preload("res://Levels/Level6/SourceOptions.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
const Geometry=preload("res://Levels/Level6/LayoutGeometry.gd")
func _ready() -> void:
 var v:=Mission.defaults()
 assert(Rules.choices("floor",v)==[0] and Rules.choices("depth",v)==[0])
 assert(Rules.choices("b",v)==[3,1] and Source.plans(v)[0][0]==3)
 v.layout=0;v.details=1;v.plan=0
 assert(Source.plans(v).map(func(o):return o[1])==["Essential","Simple","Basic"])
 assert(Rules.choices("floor",v)==[0,1])
 var normal_widths:=Rules.choices("a",v)
 assert(Rules.A_MM.find(1650) in normal_widths)
 v.plan=1
 assert(Rules.choices("floor",v)==[0] and Rules.choices("width",v)==[2])
 assert(Rules.choices("a",v).map(func(id):return Rules.A_MM[id])==[2400,2550,0])
 v.plan=2
 assert(Rules.choices("floor",v)==[0] and Rules.choices("width",v)==[0,1])
 assert(Rules.A_MM.find(1950) not in Rules.choices("a",v))
 v.a=26;v.a_mm=2530
 assert(Rules.custom_a_valid(v) and Geometry.describe(v).a==2.53)
 v.a_mm=2090;assert(not Rules.custom_a_valid(v))
 v=Mission.defaults();v.layout=0;v.details=1;v.plan=0
 v.floor=1
 assert(Rules.choices("counter",v)==[1,2] and Rules.choices("dishwasher",v)==[0])
 assert(Rules.A_MM.find(1650) not in Rules.choices("a",v))
 assert(Rules.unit_name(v)=="Low Type Stocker")
 v.layout=2;v.details=6;v.plan=5
 assert(Source.plans(v).map(func(o):return o[1])==["Table Type","Semi-storage Type","All Storage Type"])
 assert(Geometry.describe(v).rear_storage=="all")
 v.plan=6;assert(Geometry.describe(v).rear_storage=="partial")
 v.layout=0;v.details=0;v.plan=0;assert(Geometry.describe(v).rear_storage=="plain","I-type Basic is not dining storage")
 v.layout=3;v.details=10
 for pair in [[7,"back"],[8,"side"],[9,"ceiling"]]:
  v.plan=pair[0];assert(Geometry.describe(v).hood_mount==pair[1])
 v.layout=4;v.details=8
 assert(Rules.choices("floor",v)==[0] and Rules.choices("depth",v)==[2] and Rules.choices("dishwasher",v)==[1])
 v=Mission.defaults()
 for upper in [1,2,3]:
  v.upper=upper
  var spec:=Geometry.describe(v);var band:=Geometry.cabinet_band(spec,Mission.ITEMS[2])
  assert(is_equal_approx(band.height,float(Rules.UPPER_MM[upper])/1000.0))
  assert(spec.wall==2.4,"Cabinet height cannot change the room envelope")
 var left:=Mission.defaults();left.sink=0
 var right:=Mission.defaults()
 var sl:=Geometry.describe(left);var sr:=Geometry.describe(right)
 assert(sl.runs[1].center.x==-sr.runs[1].center.x)
 assert(sl.runs[0].corner_module==2 and sr.runs[0].corner_module==0)
 assert(Mission.complete(left) and Mission.complete(right),"Both source L sink hands are selectable")
 print("LEVEL6_CONFIGURATOR_PASS: source branches, numeric restrictions, automatic unit system, independent cabinet height, mirrored L")
 get_tree().quit()
