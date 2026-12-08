extends Control
# Conceptual teaching diagrams, deliberately separate from the original reference plans.
var lesson: int=0
var alternate: bool=false
const WALL=Color("285979")
const LOW=Color("77b4d7")
const COUNTER=Color("f2dfc4")
func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 resized.connect(queue_redraw)
func set_alternate(value: bool) -> void:
 alternate=value
 queue_redraw()
func _draw() -> void:
 var scale_factor: float=minf(size.x/320.0,size.y/145.0)
 var offset: Vector2=(size-Vector2(320,145)*scale_factor)*.5
 draw_set_transform(offset,0,Vector2.ONE*scale_factor)
 draw_rect(Rect2(0,0,320,145),Color("f7fbfe"))
 draw_rect(Rect2(12,12,296,121),Color("c2d8e5"),false,1.0)
 if lesson in [4,5]:
  var connected: bool=(lesson==4)!=alternate
  var left: float=24.0 if connected else 77.0
  _counter(Rect2(left,56,174,34))
  if connected:
   _wall(Vector2(24,25),Vector2(24,120),false)
   _arrow(Vector2(211,73),Vector2(279,73))
  else:
   _arrow(Vector2(90,43),Vector2(235,43))
   _arrow(Vector2(235,103),Vector2(90,103))
   _arrow(Vector2(63,94),Vector2(63,48))
   _arrow(Vector2(265,48),Vector2(265,94))
 elif lesson==6:
  _counter(Rect2(62,35,195,24))
  _counter(Rect2(62,88,195,24))
  if not alternate:_wall(Vector2(62,33),Vector2(257,33),false)
  _arrow(Vector2(79,73),Vector2(241,73))
 elif lesson==7:
  _counter(Rect2(62,35,195,25))
  _counter(Rect2(62,60,29,52))
  if not alternate:
   _wall(Vector2(61,33),Vector2(257,33),false)
   _wall(Vector2(61,33),Vector2(61,112),false)
  _arrow(Vector2(111,91),Vector2(241,91))
 else:
  _counter(Rect2(62,57,195,37))
  if not alternate:
   match lesson:
    0:_wall(Vector2(62,54),Vector2(257,54),false)
    1:
     _wall(Vector2(62,54),Vector2(145,54),false)
     _wall(Vector2(145,54),Vector2(257,54),true)
     _wall(Vector2(62,54),Vector2(62,94),false)
    2:
     _wall(Vector2(62,54),Vector2(62,94),false)
     _wall(Vector2(62,54),Vector2(257,54),true)
    3:
     _wall(Vector2(62,54),Vector2(257,54),true)
     _wall(Vector2(62,54),Vector2(62,94),true)
     _wall(Vector2(257,54),Vector2(257,94),true)
  else:
   _arrow(Vector2(160,51),Vector2(160,23))
  _arrow(Vector2(90,110),Vector2(230,110))
func _counter(r: Rect2) -> void:
 draw_rect(r,COUNTER)
 draw_rect(r,WALL,false,1.5)
func _wall(a: Vector2,b: Vector2,low: bool) -> void:
 if low:
  draw_dashed_line(a,b,LOW,5.0,9.0,true,true)
 else:
  draw_line(a,b,WALL,8.0,true)
func _arrow(a: Vector2,b: Vector2) -> void:
 var ink=Color("168baf")
 var d: Vector2=(b-a).normalized()
 var side:=Vector2(-d.y,d.x)
 draw_line(a,b,ink,2.0,true)
 draw_colored_polygon(PackedVector2Array([b,b-d*9+side*4,b-d*9-side*4]),ink)
