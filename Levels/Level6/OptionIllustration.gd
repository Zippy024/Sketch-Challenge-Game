extends Control
const Geometry=preload("res://Levels/Level6/LayoutGeometry.gd")
var configuration:Dictionary={}
var detail:int=0
var _scale:float=1.0
var _offset:=Vector2.ZERO
var _ink:=Color("8a969c")
func _ready() -> void:mouse_filter=Control.MOUSE_FILTER_IGNORE;resized.connect(queue_redraw)
func project(point:Vector3) -> Vector2:return Vector2(point.x-point.z,(point.x+point.z)*.40-point.y*1.7)*_scale+_offset
func polygon(points:Array,color:Color) -> void:
 var vertices:=PackedVector2Array()
 for point in points:vertices.append(project(point))
 draw_colored_polygon(vertices,color);vertices.append(vertices[0]);draw_polyline(vertices,_ink,1,true)
func box(center:Vector3,dimensions:Vector3,front:Color=Color("eef1f1")) -> void:
 var a:=center-dimensions*.5;var b:=center+dimensions*.5
 polygon([Vector3(a.x,a.y,b.z),Vector3(b.x,a.y,b.z),Vector3(b.x,b.y,b.z),Vector3(a.x,b.y,b.z)],front)
 polygon([Vector3(b.x,a.y,a.z),Vector3(b.x,a.y,b.z),Vector3(b.x,b.y,b.z),Vector3(b.x,b.y,a.z)],Color("e5e9e9"))
 polygon([Vector3(a.x,b.y,a.z),Vector3(b.x,b.y,a.z),Vector3(b.x,b.y,b.z),Vector3(a.x,b.y,b.z)],Color.WHITE)
func run_point(run:Dictionary,x:float,y:float,z:float) -> Vector3:
 var p:=Geometry.point_on(run,Vector2(x,z));return Vector3(p.x,y,p.y)
func _draw() -> void:
 var values:=configuration.duplicate();values.details=detail
 var spec:=Geometry.describe(values)
 var low:=Vector2(INF,INF);var high:=Vector2(-INF,-INF)
 for x in [spec.minimum.x-.15,spec.maximum.x+.15]:
  for z in [spec.minimum.y-.15,spec.maximum.y+.15]:
   for y in [0.0,spec.wall]:
    var p:=Vector2(x-z,(x+z)*.40-y*1.7);low=low.min(p);high=high.max(p)
 _scale=minf((size.x-10)/(high.x-low.x),(size.y-8)/(high.y-low.y));_offset=(size-(high-low)*_scale)*.5-low*_scale
 polygon([Vector3(spec.minimum.x-.15,0,spec.minimum.y-.15),Vector3(spec.maximum.x+.15,0,spec.minimum.y-.15),Vector3(spec.maximum.x+.15,0,spec.maximum.y+.15),Vector3(spec.minimum.x-.15,0,spec.maximum.y+.15)],Color("ead7bc"))
 for run in spec.runs:
  var d:float=run.depth;var length:float=run.length
  var dimensions:=Vector3(length,spec.height,d) if is_zero_approx(run.angle) or is_equal_approx(absf(run.angle),PI) else Vector3(d,spec.height,length)
  if detail!=5:
   box(Vector3(run.center.x,spec.height*.5,run.center.y),dimensions)
   var blue:=Color("c3e5ed")
   var plinth:=dimensions;plinth.y=.10
   box(Vector3(run.center.x,.05,run.center.y),plinth,blue)
   var slab:=dimensions;slab.y=.04;slab.x+=.025;slab.z+=.025
   box(Vector3(run.center.x,spec.height+.015,run.center.y),slab)
   for i in range(1,3):
    var p:=run_point(run,-length*.5+i*length/3,.12,d*.5+.005)
    var q:=run_point(run,-length*.5+i*length/3,spec.height-.02,d*.5+.005)
    draw_line(project(p),project(q),_ink,1,true)
  if detail in [0,5]:box(run_point(run,0,spec.wall-.3,-d*.5+.12),Vector3(length,.5,.27))
 if detail!=5:
  var sink:Vector2=Geometry.fixture_point(spec,"sink")
  box(Vector3(sink.x,spec.height+.04,sink.y),Vector3(.7,.015,.42),Color("bdcbd1"))
  var stove:Vector2=Geometry.fixture_point(spec,"stove")
  box(Vector3(stove.x,spec.height+.04,stove.y),Vector3(spec.appliance,.018,.44),Color("687b83"))
  if detail!=4:
   box(Vector3(stove.x,spec.height+.85,stove.y),Vector3(.85,.065,.55))
   box(Vector3(stove.x,spec.height+1.1,stove.y-.1),Vector3(.3,.5,.28))
   if detail==2:box(Vector3(stove.x-.5,spec.wall*.5,stove.y),Vector3(.025,spec.wall,.7),Color("e3e8e8"))
