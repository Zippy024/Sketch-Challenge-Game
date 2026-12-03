extends Control
# Front elevation dimensions are projected from the actual installed geometry.
func _draw() -> void:
 var model = get_parent()
 if not model.flat_view or not is_instance_valid(model.camera): return
 var ink := Color("59636a")
 var font := ThemeDB.fallback_font
 var fs: int = 12
 var origin: Vector3 = model.INSTALL_OFFSET
 var left: float = -model.WORKTOP_WIDTH*0.5
 var right: float = model.WORKTOP_WIDTH*0.5
 var segments := [
  [Vector3(left-0.18,0,0.34),Vector3(left-0.18,model.WORKTOP_HEIGHT,0.34),"846 mm"],
  [Vector3(right+0.18,0,0.34),Vector3(right+0.18,model.DRAWING_TOP,0.34),"2500 mm"]]
 for segment in segments:
  var a: Vector2 = model.camera.unproject_position(origin+segment[0])*size/Vector2(model.viewport.size)
  var b: Vector2 = model.camera.unproject_position(origin+segment[1])*size/Vector2(model.viewport.size)
  draw_line(a,b,ink,1.0,true)
  var tick := Vector2(0,4) if absf(a.y-b.y)<1 else Vector2(4,0)
  draw_line(a-tick,a+tick,ink,1.0,true)
  draw_line(b-tick,b+tick,ink,1.0,true)
  var label_pos: Vector2 = (a+b)*0.5+Vector2(4,-5)
  if absf(a.x-b.x)<1: label_pos.x -= 60
  if segment[2] == "2565 mm": label_pos.y += 20
  draw_string(font,label_pos,str(segment[2]),HORIZONTAL_ALIGNMENT_LEFT,-1,fs,ink)
 # Screen-space bands keep both labels clear of the toe kick at every viewport size.
 var foot: Vector2 = model.camera.unproject_position(origin+Vector3(left,0,0.34))*size/Vector2(model.viewport.size)
 var end: Vector2 = model.camera.unproject_position(origin+Vector3(right,0,0.34))*size/Vector2(model.viewport.size)
 var x: float = left+0.015
 var column_y: float = foot.y+26
 var total_y: float = foot.y+51
 for width in model.LOWER_WIDTHS:
  var a: Vector2 = model.camera.unproject_position(origin+Vector3(x,0,0.34))*size/Vector2(model.viewport.size)
  var b: Vector2 = model.camera.unproject_position(origin+Vector3(x+width,0,0.34))*size/Vector2(model.viewport.size)
  draw_line(Vector2(a.x,column_y),Vector2(b.x,column_y),ink,1,true)
  for px in [a.x,b.x]: draw_line(Vector2(px,foot.y+5),Vector2(px,column_y+4),ink,1,true)
  var text: String = "%d"%roundi(width*1000)
  draw_string(font,Vector2((a.x+b.x-font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x)*0.5,column_y-6),text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,ink)
  x += width
 draw_line(Vector2(foot.x,total_y),Vector2(end.x,total_y),ink,1,true)
 for px in [foot.x,end.x]: draw_line(Vector2(px,foot.y+5),Vector2(px,total_y+4),ink,1,true)
 var total := "2565 mm"
 draw_string(font,Vector2((foot.x+end.x-font.get_string_size(total,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x)*0.5,total_y-6),total,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,ink)
 draw_string(font,Vector2(12,20),"I型 2565 mm   H:846 mm   D:652 mm",HORIZONTAL_ALIGNMENT_LEFT,-1,fs,ink)
