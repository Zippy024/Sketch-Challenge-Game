extends Control
var _ink := Color("59636a")
var _font: Font
const FS := 12
func _text(text: String, point: Vector2) -> void:
 var width: float = _font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,FS).x
 draw_string(_font,point-Vector2(width*0.5,0),text,HORIZONTAL_ALIGNMENT_LEFT,-1,FS,_ink)
func _horizontal(a: Vector2,b: Vector2,y: float,text: String) -> void:
 draw_line(Vector2(a.x,y),Vector2(b.x,y),_ink,1,true)
 for x in [a.x,b.x]: draw_line(Vector2(x,y-4),Vector2(x,y+4),_ink,1,true)
 _text(text,Vector2((a.x+b.x)*0.5,y-6))
func _draw() -> void:
 var m = get_parent()
 if not m.flat_view or not is_instance_valid(m.camera):return
 _font=ThemeDB.fallback_font
 var side: bool = m.elevation_side%2 == 1
 var axis := Vector3.FORWARD if side else Vector3.RIGHT
 var extent: float = m.WORKTOP_DEPTH if side else m.WORKTOP_WIDTH
 var origin: Vector3 = m.INSTALL_OFFSET
 var project := func(point: Vector3) -> Vector2:return m.camera.unproject_position(origin+point)*size/Vector2(m.viewport.size)
 var a: Vector2 = project.call(-axis*extent*0.5)
 var b: Vector2 = project.call(axis*extent*0.5)
 var left: float = minf(a.x,b.x)
 var right: float = maxf(a.x,b.x)
 var floor_y: float = maxf(a.y,b.y)
 var top_y: float = project.call(Vector3(0,m.DRAWING_TOP,0)).y
 var counter_y: float = project.call(Vector3(0,m.WORKTOP_HEIGHT,0)).y
 for measure in [[left-20,counter_y,floor_y,str(roundi(m.WORKTOP_HEIGHT*1000))],[right+20,top_y,floor_y,str(roundi(m.DRAWING_TOP*1000))]]:
  var x: float = measure[0]
  draw_line(Vector2(x,measure[1]),Vector2(x,measure[2]),_ink,1,true)
  for y in [measure[1],measure[2]]: draw_line(Vector2(x-4,y),Vector2(x+4,y),_ink,1,true)
  _text(str(measure[3]),Vector2(x+(-25 if x<left else 25),(measure[1]+measure[2])*0.5))
 # Hood mounting chain and the low return wall have their own measured heights.
 var hood_y: float = project.call(Vector3(0,m.HOOD_BOTTOM,0)).y
 for section in [[top_y,hood_y,m.DRAWING_TOP-m.HOOD_BOTTOM],[hood_y,counter_y,m.HOOD_BOTTOM-m.WORKTOP_HEIGHT]]:
  var x: float = left-20
  draw_line(Vector2(x,section[0]),Vector2(x,section[1]),_ink,1,true)
  for y in [section[0],section[1]]:draw_line(Vector2(x-4,y),Vector2(x+4,y),_ink,1,true)
  _text(str(roundi(section[2]*1000)),Vector2(x-25,(section[0]+section[1])*0.5))
 var low_y: float = project.call(Vector3(0,m.WORKTOP_HEIGHT+m.LOW_WALL_HEIGHT,0)).y
 var wall_x: float = right-8
 draw_line(Vector2(wall_x,low_y),Vector2(wall_x,counter_y),_ink,1,true)
 for y in [low_y,counter_y]:draw_line(Vector2(wall_x-4,y),Vector2(wall_x+4,y),_ink,1,true)
 _text(str(roundi(m.LOW_WALL_HEIGHT*1000)),Vector2(wall_x-24,(low_y+counter_y)*0.5))
 if not side:
  var x: float = -extent*0.5
  for width in m.LOWER_WIDTHS:
   var p: Vector2=project.call(axis*x)
   var q: Vector2=project.call(axis*(x+width))
   _horizontal(p,q,floor_y+26,"%d"%roundi(width*1000))
   draw_line(Vector2(p.x,floor_y+5),Vector2(p.x,floor_y+30),_ink,1,true)
   x+=width
  var upper_y: float = top_y-24
  var divisions: Array = [0.900,extent-0.900]
  x=-extent*0.5
  for width in divisions:
   var p: Vector2=project.call(axis*x)
   var q: Vector2=project.call(axis*(x+width))
   _horizontal(p,q,upper_y,"%d"%roundi(width*1000))
   x+=width
  _horizontal(a,b,top_y-49,"%d mm"%roundi(extent*1000))
 _horizontal(a,b,floor_y+51,"%d mm"%roundi(extent*1000))
 for x in [left,right]:draw_line(Vector2(x,floor_y+5),Vector2(x,floor_y+55),_ink,1,true)
