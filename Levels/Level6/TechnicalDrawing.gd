extends Control
const Profiles=preload("res://Levels/Level6/ProductProfiles.gd")
const Geometry=preload("res://Levels/Level6/LayoutGeometry.gd")
var configuration:Dictionary={}
var choices:Array[String]=[]
var elevation_side:int=0
var specification:Dictionary={}
var _ink:=Color("353b3e")
var _font:Font=preload("res://Font/NotoSans-Latin.ttf")
var _pen:float=1.4
func _ready() -> void:
 name="ConfiguredTechnicalDrawing";specification=Geometry.apply_product_mount(Geometry.describe(configuration),choices[2] if choices.size()>2 else "");mouse_filter=Control.MOUSE_FILTER_IGNORE;resized.connect(queue_redraw)
func line(a:Vector2,b:Vector2,dashed:bool=false) -> void:
 if dashed:draw_dashed_line(a,b,_ink,_pen,7,true,true)
 else:draw_line(a,b,_ink,_pen,true)
func rectangle(rect:Rect2) -> void:
 draw_rect(rect,Color.WHITE);draw_rect(rect,_ink,false,_pen,true)
func label(value:String,point:Vector2,font_size:int=17) -> void:
 var width:float=_font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
 draw_string(_font,point-Vector2(width*.5,0),value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,_ink)
func dimension(a:Vector2,b:Vector2,value:String,text_side:int=1) -> void:
 line(a,b)
 var tick:=Vector2(0,6) if absf(a.y-b.y)<1 else Vector2(6,0)
 for p in [a,b]:line(p-tick,p+tick)
 if absf(a.y-b.y)<1:label(value,(a+b)*.5+Vector2(0,-8),18)
 else:
  var center:Vector2=(a+b)*.5
  _vertical_label(value,center+Vector2(-10,0))
func _vertical_label(value:String,point:Vector2) -> void:
 var transform:=Transform2D(-PI*.5,point)
 var canvas:=Vector2(1500,850)
 var factor:float=minf(size.x/canvas.x,size.y/canvas.y)
 var base:=Transform2D(0,Vector2.ONE*factor,0,(size-canvas*factor)*.5)
 draw_set_transform_matrix(base*transform)
 label(value,Vector2.ZERO,18)
 draw_set_transform_matrix(base)
func _draw() -> void:
 # Show the same initial preview hood as the 3D room without selecting an answer.
 if choices.size()>2 and choices[2].is_empty():
  for id in ["rh001","rh003"]:
   if preload("res://Levels/Level6/HoodCompatibility.gd").allowed(configuration,id):choices[2]=id;break
 if size.x<=0 or size.y<=0:return
 specification=Geometry.apply_product_mount(Geometry.describe(configuration),choices[2] if choices.size()>2 else "")
 var spec:=specification
 var canvas:=Vector2(1500,850)
 var factor:float=minf(size.x/canvas.x,size.y/canvas.y)
 _pen=maxf(1.25,1.0/maxf(factor,.01))
 draw_set_transform((size-canvas*factor)*.5,0,Vector2.ONE*factor)
 draw_rect(Rect2(Vector2.ZERO,canvas),Color.WHITE)
 # Keep Stage 4's single, large elevation presentation. Arrows select another side.
 if spec.runs.size()>1 and ((spec.layout==1 and elevation_side==1) or (spec.layout==3 and elevation_side==2)):
  _front(1,Rect2(110,170,1200,540),false)
 elif elevation_side%2==1:_section(Rect2(400,170,620,540))
 else:_front(0,Rect2(110,170,1200,540),elevation_side==2)

func _top_view(area:Rect2) -> void:
 var spec:=specification
 var span:Vector2=spec.maximum-spec.minimum
 var factor:float=minf(area.size.x/span.x,area.size.y/span.y)
 var offset:Vector2=area.position+(area.size-span*factor)*.5-spec.minimum*factor
 for index in range(spec.runs.size()):
  var run:Dictionary=spec.runs[index]
  var polygon:=Geometry.footprint(spec,index)
  for i in range(polygon.size()):polygon[i]=offset+polygon[i]*factor
  draw_colored_polygon(polygon,Color("f7fafb"));draw_polyline(PackedVector2Array([polygon[0],polygon[1],polygon[2],polygon[3],polygon[0]]),_ink,_pen,true)
  var cursor:float=-run.length*.5
  for width in Geometry.modules(spec,index):
   cursor+=width
   line(offset+Geometry.point_on(run,Vector2(cursor,-run.depth*.5))*factor,offset+Geometry.point_on(run,Vector2(cursor,run.depth*.5))*factor)
  var x0:Vector2=offset+Geometry.point_on(run,Vector2(-run.length*.5,-run.depth*.5))*factor
  var x1:Vector2=offset+Geometry.point_on(run,Vector2(run.length*.5,-run.depth*.5))*factor
  if index==0:
   var y:float=minf(polygon[0].y,polygon[1].y)-30
   dimension(Vector2(minf(x0.x,x1.x),y),Vector2(maxf(x0.x,x1.x),y),"A · %d mm"%roundi(spec.a*1000))
  elif spec.layout==3:
   dimension(Vector2(minf(x0.x,x1.x),maxf(polygon[2].y,polygon[3].y)+27),Vector2(maxf(x0.x,x1.x),maxf(polygon[2].y,polygon[3].y)+27),"B · %d mm"%roundi(spec.b*1000))
 if spec.layout==1:
  var left:float=offset.x+spec.minimum.x*factor-28
  dimension(Vector2(left,offset.y+spec.minimum.y*factor),Vector2(left,offset.y+spec.maximum.y*factor),"B · %d"%roundi(spec.b*1000),-1)
 var right:float=offset.x+spec.maximum.x*factor+27
 dimension(Vector2(right,offset.y-spec.depth*.5*factor),Vector2(right,offset.y+spec.depth*.5*factor),str(roundi(spec.depth*1000)))
 for fixture in ["sink","stove"]:
  var placement:Dictionary=spec[fixture];var run:Dictionary=spec.runs[placement.run]
  var width:float=float(Profiles.sink(choices).size.x) if fixture=="sink" else spec.appliance
  var depth:float=.47
  var points:=PackedVector2Array()
  for corner in [Vector2(-width*.5,-depth*.5),Vector2(width*.5,-depth*.5),Vector2(width*.5,depth*.5),Vector2(-width*.5,depth*.5)]:points.append(offset+Geometry.point_on(run,corner+Vector2(placement.offset,0))*factor)
  if fixture=="stove":
   draw_colored_polygon(points,Color.WHITE);draw_polyline(PackedVector2Array([points[0],points[1],points[2],points[3],points[0]]),_ink,_pen,true)
  var center:Vector2=offset+Geometry.fixture_point(spec,fixture)*factor
  if fixture=="stove":
   for shift in Profiles.burner_points(choices,configuration,width):
    var point:Vector2=offset+Geometry.point_on(run,Vector2(placement.offset,0)+shift)*factor
    draw_arc(point,minf(.08*factor,18),0,TAU,28,_ink,_pen,true)
  else:
   for inner in [false,true]:
    var outline:=PackedVector2Array()
    for point in Profiles.sink_outline(choices,inner):outline.append(offset+Geometry.point_on(run,point+Vector2(placement.offset,0))*factor)
    outline.append(outline[0]);draw_polyline(outline,_ink,_pen,true)
   var drain:Vector2=offset+Geometry.point_on(run,Vector2(placement.offset,Profiles.sink(choices).drain_z))*factor
   draw_arc(drain,.04*factor,0,TAU,28,_ink,_pen,true)
 label("TOP VIEW",Vector2(area.get_center().x,area.end.y+55),15)
func _front(index:int,area:Rect2,reversed:bool) -> void:
 var spec:=specification;var run:Dictionary=spec.runs[index]
 var band:Dictionary=Geometry.hood_band(spec,choices[2] if choices.size()>2 else "rh001")
 var room_span:Vector2=spec.room_maximum-spec.room_minimum
 var wall_length:float=maxf(run.length,room_span.x if absf(cos(run.angle))>.5 else room_span.y)
 var factor:float=minf(area.size.x/wall_length,area.size.y/spec.wall)
 var left:float=area.position.x
 var right:float=left+run.length*factor
 var floor_y:float=area.end.y;var top:float=floor_y-spec.height*factor
 var ceiling:float=floor_y-spec.wall*factor
 var wall_right:float=left+wall_length*factor
 draw_rect(Rect2(left,ceiling,wall_right-left,floor_y-ceiling),Color("f3f4f6"))
 line(Vector2(left,ceiling),Vector2(wall_right,ceiling))
 line(Vector2(left,ceiling),Vector2(left,floor_y));line(Vector2(wall_right,ceiling),Vector2(wall_right,floor_y));line(Vector2(left,floor_y),Vector2(wall_right,floor_y))
 if spec.detail_variant==7 and index==int(spec.stove.run):
  var bay_width:float=run.modules[int(run.stove_module)]
  rectangle(Rect2(left+(spec.stove.offset+run.length*.5-bay_width*.5)*factor,ceiling,bay_width*factor,spec.wall*factor))
 if spec.floor_visible:
  rectangle(Rect2(left,top,run.length*factor,spec.height*factor))
  line(Vector2(left,top+.04*factor),Vector2(right,top+.04*factor))
  var widths:Array=Geometry.modules(spec,index);var cursor:float=left
  for i in range(widths.size()):
   var width:float=float(widths[i])*factor
   var bottom:float=.16 if spec.floating else .09
   var stove_bay:bool=index==int(spec.stove.run) and i==int(run.get("stove_module",-1))
   var sink_bay:bool=index==int(spec.sink.run) and i==(0 if spec.sink.offset<0 else widths.size()-1)
   if reversed:
    var storage:bool=not run.back_wall and (spec.rear_storage=="all" or (spec.rear_storage=="partial" and (cursor+width*.5)<(left+right)*.5))
    var count:int=maxi(1,ceili(float(widths[i])/.6)) if storage else 1
    for door in range(count):rectangle(Rect2(cursor+door*width/count,top+.04*factor,width/count,(spec.height-bottom-.04)*factor))
   elif spec.layout==1 and index==0 and i==int(run.corner_module):
    var corner:float=minf(spec.depth,float(widths[i]))*factor
    var corner_x:float=cursor if int(run.corner_side)<0 else cursor+width-corner
    var drawer_x:float=cursor+corner if int(run.corner_side)<0 else cursor
    rectangle(Rect2(corner_x,top+.04*factor,corner,(spec.height-bottom-.04)*factor))
    label("Corner",Vector2(corner_x+corner*.5,top+.35*factor),15)
    var remaining:float=width-corner
    var middle:float=floor_y-(bottom+Geometry.stocker_height(spec))*factor
    for limits in [[top+.045*factor,middle],[middle,floor_y-bottom*factor]]:
     if remaining>5:
      rectangle(Rect2(drawer_x,limits[0],remaining,limits[1]-limits[0]))
      line(Vector2(drawer_x+3,limits[1]-3),Vector2(drawer_x+remaining-3,limits[0]+3))
      if limits[0]<middle-1:line(Vector2(drawer_x+3,limits[0]+3),Vector2(drawer_x+remaining-3,limits[1]-3))
   elif index==0 and i==int(run.get("dishwasher_module",1)) and spec.dishwasher:
    var low:float=Geometry.dishwasher_bottom(spec,bottom)
    var y0:float=top+.055*factor;var y1:float=floor_y-low*factor
    rectangle(Rect2(cursor,y0,width,y1-y0))
    line(Vector2(cursor,y0),Vector2(cursor+width*.5,y1));line(Vector2(cursor+width*.5,y1),Vector2(cursor+width,y0))
    label("M",Vector2(cursor+width*.5,y0+22),18)
    var stocker_y:float=floor_y-(bottom+Geometry.stocker_height(spec))*factor
    var stocker_bottom:float=floor_y-bottom*factor
    rectangle(Rect2(cursor,stocker_y,width,stocker_bottom-stocker_y))
    line(Vector2(cursor+3,stocker_bottom-2),Vector2(cursor+width-3,stocker_y+2))
   else:
    var low:float=bottom
    var drawer_top:float=spec.height-.225 if stove_bay and int(configuration.get("width",1))!=2 else (spec.height-.20 if sink_bay else spec.height-.045)
    var available:float=drawer_top-bottom
    var stocker:float=minf(Geometry.stocker_height(spec),available*.35)
    var ratios:Array=[stocker/available,1.0-stocker/available] if stove_bay or sink_bay else [stocker/available,(available-stocker-.14)/available,.14/available]
    for ratio in ratios:
     var height:float=(drawer_top-bottom)*float(ratio)
     var limit:float=spec.height-.225 if stove_bay and int(configuration.get("width",1))!=2 else (spec.height-.20 if sink_bay else spec.height-.045)
     var high:float=minf(low+height,limit)
     if high>low+.025:
      var y0:float=floor_y-high*factor;var y1:float=floor_y-low*factor
      if sink_bay and spec.layout==1 and float(widths[i])>=.95:
       var utility:float=.300*factor
       var main_width:float=width-utility
       var main_x:float=cursor+utility if spec.sink.offset<0 else cursor
       var utility_x:float=cursor if spec.sink.offset<0 else cursor+main_width
       rectangle(Rect2(main_x,y0,main_width,y1-y0));line(Vector2(main_x+3,y1-3),Vector2(main_x+main_width-3,y0+3))
       var divisions:int=1 if is_equal_approx(low,bottom) else 2
       for drawer in range(divisions):
        var dy:float=(y1-y0)/divisions
        var uy:float=y0+drawer*dy
        rectangle(Rect2(utility_x,uy,utility,dy));line(Vector2(utility_x+3,uy+dy-3),Vector2(utility_x+utility-3,uy+3))
      else:
       rectangle(Rect2(cursor,y0,width,y1-y0));line(Vector2(cursor+3,y1-3),Vector2(cursor+width-3,y0+3))
     low+=height
    if sink_bay:rectangle(Rect2(cursor,top+.045*factor,width,.155*factor))
    if stove_bay and int(configuration.get("width",1))!=2:
     rectangle(Rect2(cursor,top+.045*factor,width,.18*factor))
   line(Vector2(cursor,floor_y),Vector2(cursor,floor_y+35))
   line(Vector2(cursor+width,floor_y),Vector2(cursor+width,floor_y+35))
   dimension(Vector2(cursor,floor_y+27),Vector2(cursor+width,floor_y+27),str(roundi(float(widths[i])*1000)))
   cursor+=width
  dimension(Vector2(left,floor_y+60),Vector2(right,floor_y+60),str(roundi(run.length*1000))+" mm")
  dimension(Vector2(left-45,top),Vector2(left-45,top+.04*factor),"40",-1)
  dimension(Vector2(left-45,top+.04*factor),Vector2(left-45,floor_y),str(roundi((spec.height-.04)*1000)),-1)
 if not reversed and spec.floor_visible:
  if spec.sink.run==index:
   var sink_x:float=left+(spec.sink.offset+run.length*.5)*factor
   var basin:Dictionary=Profiles.sink(choices)
   line(Vector2(sink_x-basin.size.x*.5*factor,top-2),Vector2(sink_x+basin.size.x*.5*factor,top-2))
   var tap_x:float=sink_x+float(basin.tap_x)*factor
   var tap_index:int=Profiles.index(choices,1)
   var tap_h:float=.35 if tap_index in [2,3,4] else (.26 if tap_index==6 else (.18 if tap_index==0 else .15))
   line(Vector2(tap_x,top),Vector2(tap_x,top-tap_h*factor))
   line(Vector2(tap_x-.012*factor,top-tap_h*factor),Vector2(tap_x+.012*factor,top-tap_h*factor))
  if spec.stove.run==index:
   var stove_x:float=left+(spec.stove.offset+run.length*.5)*factor
   rectangle(Rect2(stove_x-spec.appliance*.5*factor,top-.012*factor,spec.appliance*factor,.012*factor))
   if int(configuration.get("width",1))!=2:
    var fascia_y:float=top+.045*factor
    rectangle(Rect2(stove_x-(spec.appliance-.025)*.5*factor,fascia_y,(spec.appliance-.025)*factor,.18*factor))
    var window_width:float=minf(.35,spec.appliance*.48)
    var window_x:float=stove_x-spec.appliance*.5*factor+.055*factor
    rectangle(Rect2(window_x,fascia_y+.025*factor,window_width*factor,.11*factor))
    for dot in range(3):draw_circle(Vector2(stove_x+(spec.appliance*.5-.13+.025*dot)*factor,fascia_y+.075*factor),.007*factor,_ink)
   dimension(Vector2(stove_x-spec.appliance*.5*factor,top-.10*factor),Vector2(stove_x+spec.appliance*.5*factor,top-.10*factor),str(roundi(spec.appliance*1000)))
   if choices.size()>2 and preload("res://Levels/Level6/HoodCompatibility.gd").allowed(configuration,choices[2]):
    var hood_x:float=stove_x
    if spec.hood_mount=="side":
     var wall_x:float=spec.room_minimum.x if run.end_wall<0 else spec.room_maximum.x
     hood_x=left+(wall_x-float(run.end_wall)*band.hood_width*.5-run.center.x+run.length*.5)*factor
    var hood_bottom:float=floor_y-(band.bottom+band.canopy_thickness)*factor
    var hood_width:float=band.hood_width
    var hood_profile:Dictionary=Profiles.hood(choices)
    var canopy_rect:=Rect2(hood_x-hood_width*.5*factor,hood_bottom,hood_width*factor,band.canopy_thickness*factor)
    draw_rect(canopy_rect,hood_profile.color);draw_rect(canopy_rect,_ink,false,_pen,true)
    var cover_half:float=float(hood_profile.cover_width)*.5
    var hood_top:float=floor_y-band.top*factor
    var cover_rect:=Rect2(hood_x-cover_half*factor,hood_top,cover_half*2*factor,hood_bottom-hood_top)
    draw_rect(cover_rect,hood_profile.color);draw_rect(cover_rect,_ink,false,_pen,true)
    if hood_profile.boot:
     var body:=Rect2(hood_x-hood_width*.5*factor,hood_bottom-.320*factor,hood_width*factor,.320*factor)
     draw_rect(body,hood_profile.color);draw_rect(body,_ink,false,_pen,true)
     line(Vector2(body.position.x,hood_bottom-.001*factor),Vector2(body.end.x,hood_bottom-.001*factor))
     rectangle(Rect2(hood_x+.11*factor,hood_bottom-.13*factor,.16*factor,.025*factor))
    if spec.hood_mount=="ceiling":
     var seam_y:float=ceiling+minf(.18,(spec.wall-spec.height-.8)*.3)*factor
     line(Vector2(hood_x-cover_half*factor,seam_y),Vector2(hood_x+cover_half*factor,seam_y))
    line(Vector2(hood_x-.045*factor,hood_bottom+band.canopy_thickness*factor),Vector2(hood_x+.045*factor,hood_bottom+band.canopy_thickness*factor))
    for level in [ceiling,hood_top,hood_bottom]:
     line(Vector2(left-53,level),Vector2(hood_x-cover_half*factor,level))
    if spec.hood_mount!="ceiling":dimension(Vector2(left-45,ceiling),Vector2(left-45,hood_top),str(roundi((spec.wall-band.top)*1000)),-1)
    dimension(Vector2(left-45,hood_top),Vector2(left-45,floor_y-band.bottom*factor),str(roundi(band.height*1000)),-1)
    dimension(Vector2(left-45,floor_y-band.bottom*factor),Vector2(left-45,top),str(roundi((band.bottom-spec.height)*1000)),-1)
 if index in spec.upper_runs:
  var cabinet_band:Dictionary=Geometry.cabinet_band(spec,choices[2] if choices.size()>2 else "rh001")
  var bounds:Vector2=Geometry.upper_interval(spec,index,band.front_depth)
  var intervals:Array=[[bounds.x,bounds.y]]
  if index==int(spec.stove.run) and spec.hood_mount!="none":
   var half_gap:float=band.hood_width*.5+.006
   intervals=[[bounds.x,spec.stove.offset-half_gap],[spec.stove.offset+half_gap,bounds.y]]
  for interval in intervals:
   var span:float=float(interval[1])-float(interval[0])
   if span<.12:continue
   var count:int=maxi(1,ceili(span/.75))
   for i in range(count):
    var leaves:int=2 if span/count>.60 else 1
    for leaf in range(leaves):rectangle(Rect2(left+(float(interval[0])+run.length*.5+(i+float(leaf)/leaves)*span/count+.003)*factor,floor_y-cabinet_band.top*factor,(span/count/leaves-.006)*factor,cabinet_band.height*factor))
  var cabinet_top:float=floor_y-cabinet_band.top*factor
  var cabinet_bottom:float=floor_y-cabinet_band.bottom*factor
  for y in [cabinet_top,cabinet_bottom]:line(Vector2(right,y),Vector2(right+25,y))
  dimension(Vector2(right+18,cabinet_top),Vector2(right+18,cabinet_bottom),str(roundi(cabinet_band.height*1000)))
 # Two stacked wall-width chains, matching the reference sheet.
 var has_hood:bool=spec.stove.run==index and choices.size()>2 and preload("res://Levels/Level6/HoodCompatibility.gd").allowed(configuration,choices[2])
 var hood_center:float=left+(spec.stove.offset+run.length*.5)*factor
 if spec.hood_mount=="side":
  var wall_x:float=spec.room_minimum.x if run.end_wall<0 else spec.room_maximum.x
  hood_center=left+(wall_x-float(run.end_wall)*band.hood_width*.5-run.center.x+run.length*.5)*factor
 var hood_left:float=hood_center-band.hood_width*.5*factor
 var hood_right:float=hood_center+band.hood_width*.5*factor
 for y in [ceiling-55,ceiling-25]:
  if has_hood:
   if hood_left>left+.5:dimension(Vector2(left,y),Vector2(hood_left,y),str(roundi((hood_left-left)/factor*1000)))
   dimension(Vector2(hood_left,y),Vector2(hood_right,y),str(roundi(band.hood_width*1000)))
   if wall_right>hood_right+.5:dimension(Vector2(hood_right,y),Vector2(wall_right,y),str(roundi((wall_right-hood_right)/factor*1000)))
  else:dimension(Vector2(left,y),Vector2(wall_right,y),str(roundi(wall_length*1000)))
 for x in ([left,hood_left,hood_right,wall_right] if has_hood else [left,wall_right]):line(Vector2(x,ceiling-78),Vector2(x,ceiling))
 for y in [ceiling,top,top+.04*factor,floor_y]:line(Vector2(wall_right,y),Vector2(wall_right+65,y))
 for x in [left,right,wall_right]:line(Vector2(x,floor_y),Vector2(x,floor_y+68))
 if wall_right>right+1:
  dimension(Vector2(right,floor_y+27),Vector2(wall_right,floor_y+27),str(roundi((wall_length-run.length)*1000)))
  dimension(Vector2(right,floor_y+60),Vector2(wall_right,floor_y+60),str(roundi((wall_length-run.length)*1000)))
 for level in [ceiling,top,top+.04*factor,floor_y]:line(Vector2(left-88,level),Vector2(left,level))
 dimension(Vector2(left-80,ceiling),Vector2(left-80,floor_y),str(roundi(spec.wall*1000)),-1)
 dimension(Vector2(wall_right+30,ceiling),Vector2(wall_right+30,top),str(roundi((spec.wall-spec.height)*1000)))
 dimension(Vector2(wall_right+30,top),Vector2(wall_right+30,top+.04*factor),"40")
 dimension(Vector2(wall_right+30,top+.04*factor),Vector2(wall_right+30,floor_y),str(roundi((spec.height-.04)*1000)))
 dimension(Vector2(wall_right+60,floor_y),Vector2(wall_right+60,ceiling),str(roundi(spec.wall*1000)))
func _section(area:Rect2) -> void:
 var spec:=specification
 var factor:float=minf(area.size.y/spec.wall,area.size.x/spec.depth)
 var width:float=spec.depth*factor
 var left:float=area.get_center().x-width*.5
 var floor_y:float=area.end.y;var top:float=floor_y-spec.height*factor
 rectangle(Rect2(left,top,width,spec.height*factor))
 line(Vector2(left,top+.04*factor),Vector2(left+width,top+.04*factor))
 line(Vector2(left,floor_y-.09*factor),Vector2(left+width,floor_y-.09*factor))
 if choices.size()>2 and preload("res://Levels/Level6/HoodCompatibility.gd").allowed(configuration,choices[2]):
  var band:=Geometry.hood_band(spec,choices[2]);var profile:=Profiles.hood(choices)
  var rear:float=left if spec.hood_mount!="ceiling" else left+spec.depth*.5*factor-float(profile.depth)*.5*factor
  var bottom:float=floor_y-(band.bottom+band.canopy_thickness)*factor
  var cover_top:float=floor_y-band.top*factor
  var canopy:=Rect2(rear,bottom,float(profile.depth)*factor,band.canopy_thickness*factor)
  draw_rect(canopy,profile.color);draw_rect(canopy,_ink,false,_pen,true)
  var cover:=Rect2(rear,cover_top,float(profile.cover_depth)*factor,bottom-cover_top)
  draw_rect(cover,profile.color);draw_rect(cover,_ink,false,_pen,true)
  if profile.boot:
   var shape:=PackedVector2Array([Vector2(rear,bottom),Vector2(rear+.605*factor,bottom),Vector2(rear+.345*factor,bottom-.320*factor),Vector2(rear,bottom-.320*factor)])
   draw_colored_polygon(shape,profile.color);shape.append(shape[0]);draw_polyline(shape,_ink,_pen,true)
  dimension(Vector2(rear,bottom-25),Vector2(rear+float(profile.depth)*factor,bottom-25),str(roundi(float(profile.depth)*1000)))
 dimension(Vector2(left,floor_y+30),Vector2(left+width,floor_y+30),str(roundi(spec.depth*1000))+" mm")
 dimension(Vector2(left+width+35,floor_y),Vector2(left+width+35,top),str(roundi(spec.height*1000)))
 dimension(Vector2(left+width+90,floor_y),Vector2(left+width+90,floor_y-spec.wall*factor),str(roundi(spec.wall*1000)))
