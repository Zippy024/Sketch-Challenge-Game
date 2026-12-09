extends Control
const UI=preload("res://KitchenUI.gd")
const Model=preload("res://Levels/Level4/EquipmentKitchenModel.gd")
const MODULE_WIDTHS=[1.050,0.450,1.050]
const Front=preload("res://Levels/Level5/KitchenDrawing.gd")
class TopProjection extends Control:
 const Model=preload("res://Levels/Level4/EquipmentKitchenModel.gd")
 var font: Font=preload("res://KitchenUI.gd").font(false,"en")
 var outlines: Array[PackedVector3Array]=[]
 func _ready() -> void:
  var source:=Model.new()
  outlines.append(source._sink_outline(.636,.456,.044,0,3,false))
  outlines.append(source._sink_outline(.604,.424,.039,0,3,true))
  source.free();mouse_filter=Control.MOUSE_FILTER_IGNORE;resized.connect(queue_redraw)
 func text(value: String,p: Vector2) -> void:draw_string(font,p,("L" if value=="2550 mm" else ("A" if value=="1050" else value)),HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color("29343b"))
 func dim(a: Vector2,b: Vector2,value: String) -> void:
  var ink:=Color("59646b");draw_line(a,b,ink,1.7,true)
  var tick:=Vector2(0,7) if absf(a.y-b.y)<1 else Vector2(7,0)
  for point in [a,b]:draw_line(point-tick,point+tick,ink,1.7,true)
  var offset:=Vector2(-font.get_string_size(("L" if value=="2550 mm" else ("A" if value=="1050" else value)),HORIZONTAL_ALIGNMENT_LEFT,-1,25).x*.5,-12)
  if absf(a.x-b.x)<1:offset=Vector2(12,8)
  text(value,(a+b)*.5+offset)
 func _draw() -> void:
  if outlines.is_empty() or size.x<100:return
  var scale: float=(size.x-150)/Model.WORKTOP_WIDTH
  var w: float=Model.WORKTOP_WIDTH*scale;var d: float=Model.WORKTOP_DEPTH*scale
  var origin:=Vector2(35,(size.y-d)*.46)
  var project:=func(point: Vector3) -> Vector2:return origin+Vector2(point.x+Model.WORKTOP_WIDTH*.5,point.z+Model.WORKTOP_DEPTH*.5)*scale
  var ink:=Color("29343b")
  draw_rect(Rect2(origin,Vector2(w,d)),Color.WHITE);draw_rect(Rect2(origin,Vector2(w,d)),ink,false,2.3,true)
  for outline in outlines:
   var points:=PackedVector2Array()
   for i in range(0,outline.size(),8):points.append(project.call(outline[i]))
   points.append(points[0]);draw_polyline(points,ink,2,true)
  var drain: Vector2=project.call(Vector3(Model.SINK_CENTER_X,0,-.12))
  draw_arc(drain,.043*scale,0,TAU,64,ink,2,true)
  var tap: Vector2=project.call(Vector3(Model.SINK_CENTER_X-.19,0,-.21))
  draw_circle(tap,.018*scale,Color.WHITE);draw_arc(tap,.018*scale,0,TAU,32,ink,1.7,true)
  draw_line(tap,tap+Vector2(0,.19*scale),ink,5,true)
  var cooker:=Rect2(project.call(Vector3(Model.COOKTOP_CENTER_X-.375,0,-.255)),Vector2(.750,.510)*scale)
  draw_rect(cooker,Color("f4f5f5"));draw_rect(cooker,ink,false,2,true)
  for offset in [Vector2(.20,.31),Vector2(.55,.31),Vector2(.375,.13)]:
   var center: Vector2=cooker.position+offset*scale
   draw_arc(center,.054*scale,0,TAU,48,ink,2,true)
   for angle in [0,PI*.5,PI,PI*1.5]:draw_line(center+Vector2(cos(angle),sin(angle))*.025*scale,center+Vector2(cos(angle),sin(angle))*.070*scale,ink,2,true)
  # Dishwasher is below the worktop: hidden outline and the supplied M designation.
  var dishwasher:=Rect2(project.call(Vector3(-.225,0,-.28)),Vector2(.450,.560)*scale)
  var corners: Array[Vector2]=[dishwasher.position,dishwasher.position+Vector2(dishwasher.size.x,0),dishwasher.end,dishwasher.position+Vector2(0,dishwasher.size.y)]
  for i in range(4):draw_dashed_line(corners[i],corners[(i+1)%4],ink,1.7,8,true,true)
  text("M",dishwasher.get_center()+Vector2(-10,9))
  var y: float=origin.y-38
  dim(Vector2(origin.x,y),Vector2(origin.x+w,y),"2550 mm")
  dim(origin+Vector2(w+25,0),origin+Vector2(w+25,d),"652")
  var edge: float=origin.x
  for width: float in [1.050,0.450,1.050]:
   var next: float=edge+width*scale
   dim(Vector2(edge,origin.y+d+46),Vector2(next,origin.y+d+46),str(roundi(width*1000)))
   draw_line(Vector2(edge,origin.y+d+5),Vector2(edge,origin.y+d+55),Color("9aa3a8"),1.2,true)
   edge=next
  draw_line(Vector2(edge,origin.y+d+5),Vector2(edge,origin.y+d+55),Color("9aa3a8"),1.2,true)
func caption(value: String,font_size: int,bold: bool=false) -> Label:
 var label:=Label.new();label.text=value;label.set_meta("locale_ignore",true);label.add_theme_font_override("font",UI.font(bold,"en"));label.add_theme_font_size_override("font_size",font_size);label.add_theme_color_override("font_color",Color("29343b"));return label

func _ready() -> void:
 var background:=ColorRect.new();background.color=Color.WHITE;add_child(background);background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var margin:=MarginContainer.new();add_child(margin);margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for side in ["left","right","top","bottom"]:margin.add_theme_constant_override("margin_"+side,36)
 var stack:=VBoxContainer.new();stack.add_theme_constant_override("separation",18);margin.add_child(stack)
 var title:=caption("KITCHEN REFERENCE DRAWING / DISHWASHER",38,true);stack.add_child(title)
 stack.add_child(caption("I TYPE   |   A / 450 / A   |   UNIT: mm",25))
 var separator:=HSeparator.new();stack.add_child(separator)
 var row:=HBoxContainer.new();row.size_flags_vertical=Control.SIZE_EXPAND_FILL;row.add_theme_constant_override("separation",32);stack.add_child(row)
 for i in range(2):
  var panel:=PanelContainer.new();panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL;panel.size_flags_stretch_ratio=1;panel.add_theme_stylebox_override("panel",UI.box(Color.WHITE,Color("abb4b8"),0,18));row.add_child(panel)
  var column:=VBoxContainer.new();panel.add_child(column)
  column.add_child(caption("TOP VIEW" if i==0 else "FRONT VIEW",30,true))
  if i==0:
   var top:=TopProjection.new();top.size_flags_vertical=Control.SIZE_EXPAND_FILL;column.add_child(top)
  else:
   var front:=Front.new();front.specification={"layout_quiz":true,"widths":MODULE_WIDTHS.duplicate(),"height":Model.WORKTOP_HEIGHT,"depth":Model.WORKTOP_DEPTH,"middle_symbol":"v","hide_depth":true,"technical_dimensions":true,"reasoning_reference":true};front.size_flags_vertical=Control.SIZE_EXPAND_FILL;column.add_child(front)
