extends Control
const Mission=preload("res://Levels/Level5/DishwasherMission.gd")
const Model=preload("res://Levels/Level4/EquipmentKitchenModel.gd")
const UI=preload("res://KitchenUI.gd")
const COLUMN_WIDTHS=[1.050,0.450,1.050]
const DISHWASHER_WIDTH: float=0.450
const GRILL_OPENING_SIZE=Vector2(105,23)
const GRILL_CONTROL_SPACING: float=15.0
var specification: Dictionary=Mission.requested_spec()
var _drawing_scale: float=1.0
var _font: Font=UI.font(false,"en")
func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 resized.connect(queue_redraw)
func _text(value: String,point: Vector2,font_size: int=19) -> void:
 draw_string(_font,point,value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("465359"))
# Keep continuous strokes at least one screen pixel wide in the small choice cards.
func _stroke(width: float) -> float:return maxf(width,1.15/maxf(_drawing_scale,.01))
func _line(a: Vector2,b: Vector2,color: Color,width: float=1.0,antialiased: bool=true) -> void:
 draw_line(a,b,color,_stroke(width),antialiased)
func _polyline(points: PackedVector2Array,color: Color,width: float=1.0,antialiased: bool=true) -> void:
 draw_polyline(points,color,_stroke(width),antialiased)
func _dim(a: Vector2,b: Vector2,value: String) -> void:
 if specification.get("hide_measurements",false):return
 if specification.get("reasoning_reference",false):
  if value in ["2550","2550 mm"]:value="L"
  elif value=="1050":value="A"
 if specification.get("dimension_exercise",false):
  var measure: String=specification.get("active_measure","")
  if measure=="total" and value!="2550 mm":return
  elif measure=="remaining" and value not in ["1050","450"]:return
  elif measure not in ["total","remaining"]:return
 if specification.get("dimension_exercise",false) and value=="2550 mm":a.y+=55;b.y+=55
 var ink:=Color("68787f");var tick:=Vector2(0,6) if is_equal_approx(a.y,b.y) else Vector2(6,0)
 _line(a,b,ink,1.2,true);_line(a-tick,a+tick,ink,1.2,true);_line(b-tick,b+tick,ink,1.2,true)
 if not specification.get("dimension_exercise",false):_text(value,(a+b)*.5+Vector2(-_font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x*.5,-9))
 elif specification.get("active_measure","")=="remaining":
  var mark: String="450" if value=="450" else "A"
  _text(mark,(a+b)*.5+Vector2(-_font.get_string_size(mark,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x*.5,-9))
func _panel(rect: Rect2,fill: Color=Color.WHITE) -> void:
 draw_rect(rect,fill);draw_rect(rect,Color("364349"),false,_stroke(1.6),true)
func _draw() -> void:
 if size.x<=0 or size.y<=0:return
 var technical: bool=specification.get("technical_dimensions",false)
 var canvas_height: float=1000.0 if technical else (940.0 if specification.get("dimension_exercise",false) else (850.0 if specification.get("layout_quiz",false) else 800.0))
 var canvas_width: float=1060.0 if technical else (1040.0 if specification.get("dimension_exercise",false) else 860.0)
 var canvas_origin:=Vector2(80,-110) if technical else (Vector2(80,-70) if specification.get("dimension_exercise",false) else Vector2(100,0))
 var factor: float=minf(size.x/canvas_width,size.y/canvas_height)
 _drawing_scale=factor
 draw_set_transform((size-Vector2(canvas_width,canvas_height)*factor)*.5-canvas_origin*factor,0,Vector2.ONE*factor)
 draw_rect(Rect2(canvas_origin,Vector2(canvas_width,canvas_height)),Color.WHITE)
 var layout: bool=specification.get("layout_quiz",false)
 var module_widths: Array=specification.get("widths",COLUMN_WIDTHS)
 var overall_width: float=0.0
 for module: float in module_widths:overall_width+=module
 var counter_height: float=specification.get("height",Model.WORKTOP_HEIGHT)
 var counter_depth: float=specification.get("depth",Model.WORKTOP_DEPTH)
 var unit: float=.28
 var left: float=165
 var baseline: float=670
 var width: float=overall_width*1000*unit
 var top: float=baseline-counter_height*1000*unit
 var ink:=Color("364349");var light:=Color.WHITE
 var columns: Array[float]=[left]
 for module: float in module_widths:columns.append(columns[-1]+module*1000*unit)
 var mirrored: bool=specification.get("mirrored",false)
 var hood_x: float=left+(Model.HOOD_CENTER_X+Model.WORKTOP_WIDTH*.5)*1000*unit
 var hood_bottom: float=baseline-Model.HOOD_BOTTOM*1000*unit
 var hood_top: float=hood_bottom-.600*1000*unit
 if mirrored:hood_x=left+width-(hood_x-left)
 var hood_half: float=float(specification.get("hood_width",.900))*1000*unit*.5
 # Actual wall-mounted smart hood: broad cover and a thin lower canopy.
 _line(Vector2(hood_x-hood_half,hood_top),Vector2(hood_x-hood_half,baseline),Color("b4bec0"),1.2,true)
 _line(Vector2(hood_x+hood_half,hood_top),Vector2(hood_x+hood_half,baseline-(Model.WORKTOP_HEIGHT+Model.LOW_WALL_HEIGHT)*1000*unit),Color("b4bec0"),1.2,true)
 _panel(Rect2(hood_x-hood_half+6,hood_top,hood_half*2-12,168),Color.WHITE)
 _panel(Rect2(hood_x-hood_half,hood_bottom,hood_half*2,17),Color.WHITE)
 _panel(Rect2(hood_x-28,hood_bottom+5,56,6),Color("43535a"))
 for i in range(5):draw_circle(Vector2(hood_x-19+i*9.5,hood_bottom+8),1.2,Color.WHITE)
 _line(Vector2(hood_x-112,hood_bottom+20),Vector2(hood_x+112,hood_bottom+20),ink,1.4,true)
 # Low capped return wall behind the existing sink.
 var low_top: float=baseline-(Model.WORKTOP_HEIGHT+Model.LOW_WALL_HEIGHT)*1000*unit
 _line(Vector2(hood_x+hood_half,low_top),Vector2(left+width,low_top),Color("a4b1b6"),1.5,true)
 _line(Vector2(hood_x+hood_half,low_top-5),Vector2(left+width+5,low_top-5),Color("a4b1b6"),1.5,true)
 _line(Vector2(left+width,low_top),Vector2(left+width,top),Color("a4b1b6"),1.3,true)
 # Countertop thickness, gas cooktop and the fixed grill fascia.
 _panel(Rect2(left-3,top,width+6,Model.COUNTER_THICKNESS*1000*unit),Color.WHITE)
 var stove_x: float=left+(Model.COOKTOP_CENTER_X+Model.WORKTOP_WIDTH*.5)*1000*unit
 if mirrored:stove_x=left+width-(stove_x-left)
 _panel(Rect2(stove_x-100,top-8,200,7),Color("9ca9ac"))
 if specification.get("stove_type","gas")=="electric":
  for x in [stove_x-45,stove_x+45]:draw_arc(Vector2(x,top-8),14,PI,TAU,28,ink,_stroke(1.7),true)
 for x in ([] if specification.get("stove_type","gas")=="electric" else [stove_x-48,stove_x,stove_x+48]):
  draw_arc(Vector2(x,top-7),11,PI,TAU,20,ink,1.7,true)
  _line(Vector2(x-14,top-7),Vector2(x+14,top-7),ink,1.5,true)
 # Sink rim and its offset purifier faucet, matching the selected kitchen.
 var sink_x: float=left+(Model.SINK_CENTER_X+Model.WORKTOP_WIDTH*.5)*1000*unit
 if mirrored:sink_x=left+width-(sink_x-left)
 _line(Vector2(sink_x-100,top-3),Vector2(sink_x+100,top-3),ink,2,true)
 _line(Vector2(sink_x-90,top-6),Vector2(sink_x+90,top-6),Color("86989e"),1.2,true)
 var tap_x: float=sink_x-58
 _panel(Rect2(tap_x-4,top-46,8,42),Color("e2e8e9"))
 _line(Vector2(tap_x,top-42),Vector2(tap_x-29,top-36),ink,4,true)
 _line(Vector2(tap_x-29,top-36),Vector2(tap_x-31,top-29),ink,3,true)
 _line(Vector2(tap_x-2,top-48),Vector2(tap_x-20,top-48),ink,2,true)
 var face_top: float=top+12
 var toe_top: float=baseline-22
 var lower_split: float=toe_top-49
 var upper_split: float=face_top+53
 _panel(Rect2(left,face_top,width,toe_top-face_top),light)
 for i in range(3):
  if i==1:continue
  var x: float=columns[i];var w: float=columns[i+1]-x
  _panel(Rect2(x+2,face_top+1,w-4,toe_top-face_top-2),Color.WHITE)
  # Each drawer has its own front boundary and opening diagonal, including the bottom row.
  var drawer_rows: Array[float]=[upper_split,lower_split,toe_top-1]
  for row in range(drawer_rows.size()-1):
   var y0: float=drawer_rows[row];var y1: float=drawer_rows[row+1]
   _panel(Rect2(x+2,y0,w-4,y1-y0),light)
   _line(Vector2(x+5,y1-4),Vector2(x+w-5,y0+4),Color("526168"),1.3,true)
 # Fixed-size appliance assembly inside the wider cabinet fascia.
 var fascia_left: float=columns[0]+6
 var fascia_right: float=columns[1]-6
 var appliance_left: float=(fascia_left+fascia_right)*.5-100
 _panel(Rect2(fascia_left,face_top+5,fascia_right-fascia_left,45),Color.WHITE)
 _line(Vector2(fascia_left+2,face_top+47),Vector2(appliance_left-3,face_top+8),ink,1.3,true)
 _line(Vector2(appliance_left+203,face_top+47),Vector2(fascia_right-2,face_top+8),ink,1.3,true)
 _panel(Rect2(appliance_left,face_top+6,200,43),Color.WHITE)
 _panel(Rect2(appliance_left+19,face_top+10,162,31),Color.WHITE)
 _panel(Rect2(Vector2(appliance_left+23,face_top+13),GRILL_OPENING_SIZE),Color("45565d"))
 for i in range(3):draw_circle(Vector2(appliance_left+142+i*GRILL_CONTROL_SPACING,face_top+24),3,ink)
 for y in [face_top+43,face_top+47]:_line(Vector2(appliance_left+19,y),Vector2(appliance_left+181,y),ink,1.0,true)
 _panel(Rect2(left,toe_top,width,22),Color.WHITE)
 _line(Vector2(left-15,baseline+2),Vector2(left+width+15,baseline+2),Color("929fa5"),1,true)
 # Three modules: 1050 mm cooker cabinet, 450 mm dishwasher, 1050 mm sink cabinet.
 var dishwasher_left: float=columns[1]
 _panel(Rect2(dishwasher_left+2,face_top+1,module_widths[1]*1000*unit-4,toe_top-face_top-2),light)
 # Only the 450 mm appliance-door opening symbol differs between the options.
 var a:=Vector2(dishwasher_left+5,face_top+5)
 var b:=Vector2(columns[2]-5,face_top+5)
 var bottom: float=toe_top-5
 if specification.middle_symbol=="v":
  _polyline(PackedVector2Array([a,Vector2((a.x+b.x)*.5,bottom),b]),ink,1.8,true)
 elif specification.middle_symbol=="drawers":
  var rows: Array[float]=[face_top+1,upper_split,lower_split,toe_top-1]
  for row in range(rows.size()-1):
   _panel(Rect2(dishwasher_left+2,rows[row],module_widths[1]*1000*unit-4,rows[row+1]-rows[row]),light)
   _line(Vector2(a.x,rows[row+1]-4),Vector2(b.x,rows[row]+4),ink,1.3,true)
 else:_line(Vector2(a.x,bottom),b,ink,1.8,true)
 # Dimensions come from the same local kitchen model for both options.
 _dim(Vector2(left-43,top),Vector2(left-43,baseline),str(roundi(counter_height*1000)))
 var measured_edges: Array[float]=columns
 var measured_widths: Array=module_widths
 for i in range(measured_widths.size()):_dim(Vector2(measured_edges[i],baseline+29),Vector2(measured_edges[i+1],baseline+29),str(roundi(measured_widths[i]*1000)))
 _dim(Vector2(left,baseline+65),Vector2(left+width,baseline+65),str(roundi(overall_width*1000))+" mm")
 _dim(Vector2(hood_x-hood_half,hood_top-14),Vector2(hood_x+hood_half,hood_top-14),str(roundi(hood_half*2/unit)))

 # Extension lines and numbered leaders mirror the technical-sheet style.
 for x in measured_edges:_line(Vector2(x,baseline+2),Vector2(x,baseline+(135 if specification.get("dimension_exercise",false) else 75)),Color("a6afb3"),.9,true)
 if not technical:
  _dim(Vector2(left+width+48,top),Vector2(left+width+48,toe_top),str(roundi(counter_height*1000)-80))
  _dim(Vector2(left+width+48,toe_top),Vector2(left+width+48,baseline),"80")
 for item in [[Vector2(hood_x,hood_bottom+9),Vector2(hood_x+180,hood_bottom-55),"1"],[Vector2(stove_x,face_top+26),Vector2(stove_x-90,top-105),"2"],[Vector2(sink_x,top-4),Vector2(sink_x+30,top-95),"3"]]:
  var anchor: Vector2=item[0];var note: Vector2=item[1]
  _line(anchor,note,Color("69767b"),1.0,true);draw_circle(anchor,2,ink)
  draw_circle(note,13,Color.WHITE);draw_arc(note,13,0,TAU,32,ink,1,true)
  _text(item[2],note+Vector2(-5,6),17)

 if layout and not specification.get("hide_depth",false):_text("D: %d mm"%roundi(counter_depth*1000),Vector2(left+width*.5-55,baseline+140),21)

 if specification.get("dimension_exercise",false):
  var ceiling_y: float=baseline-Model.DRAWING_TOP*1000*unit
  _line(Vector2(left-15,ceiling_y),Vector2(left+width+110,ceiling_y),Color("8a969b"),1.0,true)
  var measure: String=specification.get("active_measure","")
  if measure=="wall_from_floor":
   _vertical_dimension(left+width+60,baseline-(counter_height+Model.LOW_WALL_HEIGHT)*1000*unit,baseline,"")
  elif measure=="hood_gap":_vertical_dimension(left+width+60,hood_bottom,top,"")
  elif measure=="overall_height":_vertical_dimension(left+width+80,ceiling_y,baseline,"")
  var low_y: float=baseline-(counter_height+Model.LOW_WALL_HEIGHT)*1000*unit


 if technical:
  var ceiling_y: float=baseline-Model.DRAWING_TOP*1000*unit
  _line(Vector2(left-25,ceiling_y),Vector2(left+width+150,ceiling_y),Color("8a969b"),1.0,true)
  _text("CEILING",Vector2(left+width*.68,ceiling_y-12),16)
  _dim(Vector2(left,-78),Vector2(left+width,-78),"2550")
  var hood_edge: float=left+.900*1000*unit
  _dim(Vector2(left,-43),Vector2(hood_edge,-43),"900")
  _dim(Vector2(hood_edge,-43),Vector2(left+width,-43),"1650")
  for x in [left,hood_edge,left+width]:_line(Vector2(x,-85),Vector2(x,ceiling_y),Color("a6afb3"),.9,true)
  var levels: Array[float]=[ceiling_y,hood_top,hood_bottom,top,top+.040*1000*unit,baseline-.080*1000*unit,baseline]
  var values: Array[String]=["150","600","800","40","730","80"]
  var chain_x: float=left+width+48
  for i in range(values.size()):_vertical_dimension(chain_x,levels[i],levels[i+1],values[i])
  _vertical_dimension(left+width+132,ceiling_y,baseline,"2400")
  if specification.get("reasoning_reference",false):_vertical_dimension(left-90,hood_bottom,baseline,"1650")
  var wall_top: float=baseline-(counter_height+Model.LOW_WALL_HEIGHT)*1000*unit
  _vertical_dimension(left+width-32,wall_top,top,"349")
func _vertical_dimension(x: float,y0: float,y1: float,value: String) -> void:
 var ink:=Color("59646b")
 _line(Vector2(x,y0),Vector2(x,y1),ink,1.1,true)
 for y in [y0,y1]:_line(Vector2(x-5,y),Vector2(x+5,y),ink,1.1,true)
 _text(("G" if value=="800" else ("H" if value=="2400" else value)) if specification.get("reasoning_reference",false) else value,Vector2(x+9,(y0+y1)*.5+5),16)
