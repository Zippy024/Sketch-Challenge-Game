extends Control
const Catalog=preload("res://Levels/Level4/EquipmentCatalog.gd")
const WORKTOP_WIDTH := 2.550
const WORKTOP_DEPTH := 0.652
const WORKTOP_HEIGHT := 0.850
const COUNTER_THICKNESS := 0.040
const LOW_WALL_HEIGHT := 0.349
const SINK_CENTER_X := 0.750
const COOKTOP_WIDTH := 0.750
const COOKTOP_CENTER_X := -WORKTOP_WIDTH*0.5+COOKTOP_WIDTH*0.5
const HOOD_CENTER_X := -0.825
const DRAWING_TOP := 2.400
const LOWER_WIDTHS := [0.750,0.750,1.050]
const HOOD_BOTTOM := 1.650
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
var choices: Array[String]=Catalog.empty_choices()
var elevation_side: int=0
var module_widths: Array=LOWER_WIDTHS.duplicate()
# Stage 4 has drawers here. A V is drawn only for an actual 450 mm dishwasher.
var dishwasher_column: int=-1
var _scale: float=1.0
var _ink:=Color("253c47")
var _font: Font=ThemeDB.fallback_font
func _ready() -> void:
 name="EquipmentTechnicalDrawing";mouse_filter=Control.MOUSE_FILTER_IGNORE
 resized.connect(queue_redraw)
func _line(a: Vector2,b: Vector2,width: float=1.2,dashed: bool=false) -> void:
 var stroke:=maxf(width,1.0/maxf(_scale,.01))
 if dashed:draw_dashed_line(a,b,_ink,stroke,7.0,true,true)
 else:draw_line(a,b,_ink,stroke,true)
func _rect(rect: Rect2) -> void:
 draw_rect(rect,Color.WHITE)
 draw_rect(rect,_ink,false,maxf(1.2,1.0/maxf(_scale,.01)),true)
func _text(value: String,point: Vector2) -> void:
 var width:=_font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
 draw_string(_font,point-Vector2(width*.5,0),value,HORIZONTAL_ALIGNMENT_LEFT,-1,18,_ink)
func _dim(a: Vector2,b: Vector2,value: String) -> void:
 _line(a,b,.8)
 var tick:=Vector2(0,6) if is_equal_approx(a.y,b.y) else Vector2(6,0)
 for p in [a,b]:_line(p-tick,p+tick,.8)
 _text(value,(a+b)*.5+Vector2(0,-9) if is_equal_approx(a.y,b.y) else (a+b)*.5+Vector2(29,5))
func _choice(category: int) -> String:
 return choices[category] if category<choices.size() and not choices[category].is_empty() else str(Catalog.CATEGORIES[category].options[0][0])
func _draw() -> void:
 if size.x<=0 or size.y<=0:return
 var canvas:=Vector2(1100,1060)
 _scale=minf(size.x/canvas.x,size.y/canvas.y)
 draw_set_transform((size-canvas*_scale)*.5,0,Vector2.ONE*_scale)
 draw_rect(Rect2(Vector2.ZERO,canvas),Color.WHITE)
 var u:=.29
 var left:=150.0
 var floor_y:=925.0
 var ceiling:=floor_y-DRAWING_TOP*1000*u
 var top:=floor_y-WORKTOP_HEIGHT*1000*u
 var toe:=floor_y-80*u
 var side: bool=elevation_side%2==1
 var width: float=(WORKTOP_DEPTH if side else WORKTOP_WIDTH)*1000*u
 var right:=left+width
 var low:=floor_y-(WORKTOP_HEIGHT+LOW_WALL_HEIGHT)*1000*u
 var hood_bottom:=floor_y-HOOD_BOTTOM*1000*u
 if side:
  left=450;right=left+width
  _rect(Rect2(left,top,width,floor_y-top))
  _line(Vector2(left,top-LOW_WALL_HEIGHT*1000*u),Vector2(left,top))
  _line(Vector2(left,low),Vector2(left+12,low))
  if elevation_side==1:
   # Sink section and waste pipe at the sink end.
   _line(Vector2(left+24,top+8),Vector2(left+35,top+66))
   _line(Vector2(left+35,top+66),Vector2(right-24,top+66))
   _line(Vector2(right-24,top+66),Vector2(right-12,top+8))
   _line(Vector2((left+right)*.5,top+66),Vector2((left+right)*.5,top+115))
   _line(Vector2((left+right)*.5,top+115),Vector2(left+35,top+115))
  else:_rect(Rect2(left+24,top+15,width-40,35))
  for y in [floor_y-190*u,floor_y-450*u]:
   _rect(Rect2(left+15,y,width-30,25))
  _rect(Rect2(left,hood_bottom,600*u,18))
  _rect(Rect2(left,ceiling,350*u,hood_bottom-ceiling))
 else:
  var reversed: bool=elevation_side==2
  var hood_x:=left+(HOOD_CENTER_X+WORKTOP_WIDTH*.5)*1000*u
  if reversed:hood_x=right-(hood_x-left)
  var hood_half:=450*u
  var hood_left:=hood_x-hood_half
  var hood_right:=hood_x+hood_half
  var hood_id:=_choice(2)
  var chimney: bool=hood_id in ["rh003","rh006"]
  var cover_width:=300*u if chimney else 850*u
  if hood_id=="rh005":
   var shoulder:=hood_bottom-360*u
   _rect(Rect2(hood_x-95*u,ceiling,190*u,shoulder-ceiling))
   draw_polyline(PackedVector2Array([Vector2(hood_left,hood_bottom),Vector2(hood_x-95*u,shoulder),Vector2(hood_x+95*u,shoulder),Vector2(hood_right,hood_bottom)]),_ink,maxf(1.4,1.0/_scale),true)
  else:_rect(Rect2(hood_x-cover_width*.5,ceiling,cover_width,hood_bottom-ceiling))
  _rect(Rect2(hood_left,hood_bottom,900*u,18))
  _rect(Rect2(hood_x-28,hood_bottom+6,56,5))
  _line(Vector2(hood_right if not reversed else hood_left,ceiling),Vector2(hood_right if not reversed else hood_left,low))
  _line(Vector2(hood_right if not reversed else left,low),Vector2(right if not reversed else hood_left,low))
  _line(Vector2(left,low) if reversed else Vector2(right,low),Vector2(left,top) if reversed else Vector2(right,top))
  _rect(Rect2(left,top,width,COUNTER_THICKNESS*1000*u))
  var edges: Array[float]=[left]
  var modules: Array=module_widths.duplicate()
  if reversed:modules.reverse()
  for module: float in modules:edges.append(edges[-1]+module*1000*u)
  var row_top:=top+COUNTER_THICKNESS*1000*u
  for i in range(modules.size()):
   var x: float=edges[i];var w: float=edges[i+1]-x
   if i==dishwasher_column and is_equal_approx(float(modules[i]),.450):
    _rect(Rect2(x,row_top,w,toe-row_top))
    _line(Vector2(x+3,row_top+3),Vector2(x+w*.5,toe-3))
    _line(Vector2(x+w*.5,toe-3),Vector2(x+w-3,row_top+3))
   else:
    var rows: Array[float]=[row_top,floor_y-.620*1000*u,floor_y-.270*1000*u,toe]
    for row in range(3):
     _rect(Rect2(x,rows[row],w,rows[row+1]-rows[row]))
     if not reversed:_line(Vector2(x+3,rows[row+1]-3),Vector2(x+w-3,rows[row]+3),.9,true)
   _line(Vector2(x,floor_y+6),Vector2(x,floor_y+72),.7)
   _dim(Vector2(x,floor_y+30),Vector2(x+w,floor_y+30),str(roundi(modules[i]*1000)))
  _rect(Rect2(left,toe,width,floor_y-toe))
  var sink_x:=left+(SINK_CENTER_X+WORKTOP_WIDTH*.5)*1000*u
  var stove_x:=left+(COOKTOP_CENTER_X+WORKTOP_WIDTH*.5)*1000*u
  if reversed:sink_x=right-(sink_x-left);stove_x=right-(stove_x-left)
  _line(Vector2(sink_x-80,top-3),Vector2(sink_x+80,top-3))
  _line(Vector2(sink_x+20,top-3),Vector2(sink_x+20,top-48))
  _line(Vector2(sink_x+20,top-48),Vector2(sink_x-5,top-48))
  _line(Vector2(sink_x-5,top-48),Vector2(sink_x-5,top-39))
  var profile: Dictionary=COOKTOP_PROFILES.get(_choice(3),COOKTOP_PROFILES.gs0001)
  var stove_width:=900*u if profile.wide else 600*u
  _rect(Rect2(stove_x-stove_width*.5,top-6,stove_width,5))
  for zone in range(int(profile.zones)):
   var p:=Vector2(stove_x-stove_width*.35+zone*stove_width*.7/maxi(1,int(profile.zones)-1),top-7)
   draw_arc(p,11,PI,TAU,20,_ink,maxf(1.0,1.0/_scale),true)
  if not reversed:
   # Fixed-size grill/control opening does not stretch with its cabinet.
   _rect(Rect2(stove_x-78,row_top+3,156,35))
   _rect(Rect2(stove_x-68,row_top+9,94,20))
   for i in range(3):draw_circle(Vector2(stove_x+42+i*11,row_top+19),2,_ink)
  _dim(Vector2(left,ceiling-45),Vector2(right,ceiling-45),"2550 mm")
  _dim(Vector2(hood_left,ceiling-20),Vector2(hood_right,ceiling-20),"900")
 _line(Vector2(left,floor_y),Vector2(left,floor_y+76),.7)
 _line(Vector2(right,floor_y),Vector2(right,floor_y+76),.7)
 _dim(Vector2(left,floor_y+67),Vector2(right,floor_y+67),"%d mm"%roundi((WORKTOP_DEPTH if side else WORKTOP_WIDTH)*1000))
 _dim(Vector2(left-45,top),Vector2(left-45,floor_y),"850")
 _dim(Vector2(right+44,ceiling),Vector2(right+44,floor_y),"2400")
 _dim(Vector2(left-45,ceiling),Vector2(left-45,hood_bottom),"750")
 _dim(Vector2(left-45,hood_bottom),Vector2(left-45,top),"800")
 _dim(Vector2(right+4,low),Vector2(right+4,top),str(roundi(LOW_WALL_HEIGHT*1000)))
