extends Node
const Model=preload("res://Levels/Level6/KitchenModel.gd")
const Geometry=preload("res://Levels/Level6/LayoutGeometry.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
const Request=preload("res://Levels/Level4/EquipmentRequest.gd")
const Catalog=preload("res://Levels/Level4/EquipmentCatalog.gd")
const Art=preload("res://Levels/Level4/EquipmentPreview.gd")
const Sheet=preload("res://Levels/Level4/EquipmentRequestSheet.gd")
const UI=preload("res://KitchenUI.gd")
const ROOT="res://Levels/Level6/Assets/"
static func config() -> Dictionary:
 return Mission.defaults()
class Drawing:
 extends "res://Levels/Level6/TechnicalDrawing.gd"
 var sheet_transform:=Transform2D.IDENTITY
 func p(v:Vector2) -> Vector2:return Vector2(280,690)+Vector2(v.y,-v.x)*240.0
 func _draw() -> void:
  specification=Geometry.describe(configuration)
  _pen=1.8;draw_rect(Rect2(0,0,2400,1440),Color.WHITE)
  label("KITCHEN DRAWING / LEVEL 10",Vector2(1200,62),34)
  label("DIMENSIONS / mm",Vector2(1200,108),21)
  line(Vector2(55,140),Vector2(2345,140))
  sheet_transform=Transform2D(0,Vector2(0,180)).scaled_local(Vector2(.70,.70))
  draw_set_transform_matrix(sheet_transform)
  label("TOP VIEW",Vector2(565,202),23)
  for index in range(specification.runs.size()):
   var run:Dictionary=specification.runs[index];var points:=Geometry.footprint(specification,index)
   var polygon:=PackedVector2Array()
   for v in points:polygon.append(p(v))
   draw_colored_polygon(polygon,Color("f4f5f6"));polygon.append(polygon[0]);draw_polyline(polygon,_ink,_pen,true)
   var cursor:float=-run.length*.5
   for width in Geometry.modules(specification,index):
    cursor+=float(width)
    line(p(Geometry.point_on(run,Vector2(cursor,-run.depth*.5))),p(Geometry.point_on(run,Vector2(cursor,run.depth*.5))))
  for fixture in ["sink","stove"]:
   var placement:Dictionary=specification[fixture];var run:Dictionary=specification.runs[placement.run]
   var w:float=.64 if fixture=="sink" else specification.appliance
   var points:=PackedVector2Array()
   for corner in [Vector2(-w*.5,-.23),Vector2(w*.5,-.23),Vector2(w*.5,.23),Vector2(-w*.5,.23)]:points.append(p(Geometry.point_on(run,corner+Vector2(placement.offset,0))))
   draw_colored_polygon(points,Color.WHITE);points.append(points[0]);draw_polyline(points,_ink,_pen,true)
   var center:Vector2=p(Geometry.fixture_point(specification,fixture))
   if fixture=="sink":
    draw_arc(center,10,0,TAU,24,_ink,_pen,true)
    label("Sink",center+Vector2(0,65),23)
   else:
    for shift in [Vector2(-.16,0),Vector2(.16,0)]:draw_arc(p(Geometry.point_on(run,Vector2(placement.offset,0)+shift)),20,0,TAU,32,_ink,_pen,true)
    label("IH",center+Vector2(0,-30),23)
    var min_x:float=INF;var max_x:float=-INF;var min_y:float=INF
    for point in points:min_x=minf(min_x,point.x);max_x=maxf(max_x,point.x);min_y=minf(min_y,point.y)
    var dimension_y:float=min_y-48
    for x in [min_x,max_x]:line(Vector2(x,dimension_y-7),Vector2(x,min_y))
    dimension(Vector2(min_x,dimension_y),Vector2(max_x,dimension_y),str(roundi(specification.appliance*1000)))
  var dw0:Vector2=p(Vector2(-.225,-.325));var dw1:Vector2=p(Vector2(.225,.325))
  label("M",(dw0+dw1)*.5+Vector2(0,-5),25);label("450",(dw0+dw1)*.5+Vector2(0,27),20)
  var corner_a:Vector2=p(Vector2(-1.2,-.325));var corner_b:Vector2=p(Vector2(-.55,.325))
  var corner_box:=Rect2(Vector2(minf(corner_a.x,corner_b.x),minf(corner_a.y,corner_b.y)),Vector2(absf(corner_b.x-corner_a.x),absf(corner_b.y-corner_a.y)))
  draw_rect(corner_box,Color("e6e8e9"));rectangle(corner_box)
  label("Corner",corner_box.get_center()+Vector2(0,8),20)
  var x0:float=p(Vector2(0,-.325)).x;var x1:float=p(Vector2(0,1.475)).x
  var y0:float=p(Vector2(1.2,0)).y;var y1:float=p(Vector2(-1.2,0)).y
  for y in [y0,y1]:line(Vector2(110,y),Vector2(x0,y))
  dimension(Vector2(135,y0),Vector2(135,y1),"2400")
  for x in [x0,x1]:line(Vector2(x,y1),Vector2(x,y1+60))
  dimension(Vector2(x0,y1+45),Vector2(x1,y1+45),"1800")
  dimension(Vector2(x0,y0-30),Vector2(x0+.65*240,y0-30),"650")
  specification.room_minimum=Vector2.ZERO;specification.room_maximum=Vector2(2.4,1.8)
  label("SINK-SIDE ELEVATION",Vector2(1250,202),25)
  elevation(0,Vector2(1000,1100))
  label("COOKTOP-SIDE ELEVATION",Vector2(1975,202),25)
  elevation(1,Vector2(1800,1100))
  label("L-TYPE",Vector2(410,1180),28)
  label("Sink",Vector2(1480,835),24)
  line(Vector2(1480,845),Vector2(1440,890))
  sheet_transform=Transform2D.IDENTITY
  draw_set_transform_matrix(sheet_transform)
  var rows=[
   ["Kitchen Layout","L-Type"],
   ["Sink-side Length","2400 mm"],
   ["Cooktop-side Length","1800 mm"],
   ["Counter Depth / Height","650 / 850 mm"],
   ["Room Height","2400 mm"],
   ["M / Dishwasher","Install / W450 mm"],
   ["IH Equipment Width","750 mm"],
   ["Wall Cabinet","Full L / H%d mm"%roundi(specification.upper_height*1000)],
   ["Hood Mounting","Rear wall"],
   ["Hood Width / Height","900 / 750 mm"]
  ]
  draw_set_transform_matrix(Transform2D(0,Vector2(330,75)).scaled_local(Vector2(.82,.82)))
  label("KITCHEN SPECIFICATIONS",Vector2(1980,240),27)
  for r in range(rows.size()):
   var y:float=270+r*82
   draw_rect(Rect2(1640,y,315,82),Color("eef1f3"))
   rectangle(Rect2(1640,y,315,82));rectangle(Rect2(1955,y,385,82))
   label(rows[r][0],Vector2(1797,y+47),22)
   var parts:String=rows[r][1]
   var lines=parts.split("\n")
   for j in range(lines.size()):label(lines[j],Vector2(2147,y+47+(j-(lines.size()-1)*.5)*27),22)
  draw_set_transform_matrix(Transform2D.IDENTITY)
 func elevation(index:int,origin:Vector2) -> void:
  var spec:Dictionary=specification;var run:Dictionary=spec.runs[index];var scale:float=230
  var left:float=origin.x;var base:float=origin.y;var top:float=base-spec.height*scale;var total:float=run.length*scale
  var ceiling:float=base-2.4*scale
  label("Wall Cabinet",Vector2(left+total*.70,ceiling-60),25)
  line(Vector2(left+total*.70,ceiling-48),Vector2(left+total*.70,ceiling+65))
  if index==1:label("IH",Vector2(left+95,top-35),24)
  var overall_x:float=left+total+105
  for y in [ceiling,base]:line(Vector2(left,y),Vector2(overall_x+12,y))
  dimension(Vector2(overall_x,ceiling),Vector2(overall_x,base),"2400")
  rectangle(Rect2(left,top,total,spec.height*scale));line(Vector2(left,top+.04*scale),Vector2(left+total,top+.04*scale));line(Vector2(left,base-.09*scale),Vector2(left+total,base-.09*scale))
  var cursor:float=left
  for module in range(run.modules.size()):
   var width:float=run.modules[module]*scale
   var dw:bool=index==0 and module==1
   var stove:bool=index==int(spec.stove.run) and module==int(run.stove_module)
   var upper_y:float=top+.045*scale
   if index==0 and module==0:
    var corner_width:float=.65*scale
    rectangle(Rect2(cursor+2,upper_y,corner_width-4,base-.098*scale-upper_y))
    label("Corner",Vector2(cursor+corner_width*.5,upper_y+65),20)
    var drawer_x:float=cursor+corner_width
    var drawer_width:float=width-corner_width
    for limits in [[upper_y,base-(.09+Geometry.stocker_height(spec))*scale],[base-(.09+Geometry.stocker_height(spec))*scale,base-.098*scale]]:
     rectangle(Rect2(drawer_x+2,limits[0],drawer_width-4,limits[1]-limits[0]))
     line(Vector2(drawer_x+3,limits[1]-2),Vector2(cursor+width-3,limits[0]+2))
    line(Vector2(drawer_x,base),Vector2(drawer_x,base+110))
    for bounds in [[cursor,drawer_x,"650"],[drawer_x,cursor+width,"325"]]:
     dimension(Vector2(bounds[0],base+100),Vector2(bounds[1],base+100),bounds[2])
   elif dw:
    var stocker_y:float=base-(.09+Geometry.stocker_height(spec))*scale
    rectangle(Rect2(cursor+2,upper_y,width-4,stocker_y-upper_y-.008*scale))
    rectangle(Rect2(cursor+2,stocker_y,width-4,Geometry.stocker_height(spec)*scale))
    line(Vector2(cursor+3,base-.09*scale),Vector2(cursor+width-3,stocker_y))
    line(Vector2(cursor+2,upper_y),Vector2(cursor+width*.5,base-(.09+Geometry.stocker_height(spec)+.008)*scale))
    line(Vector2(cursor+width*.5,base-(.09+Geometry.stocker_height(spec)+.008)*scale),Vector2(cursor+width-2,upper_y))
    label("M",Vector2(cursor+width*.5,upper_y+32),24)
   else:
    var reserve:float=.225 if stove else .20
    rectangle(Rect2(cursor+2,top+.045*scale,width-4,(reserve-.045)*scale))
    var high:float=top+reserve*scale
    var split:float=base-(.09+Geometry.stocker_height(spec))*scale
    for limits in [[high,split],[split,base-.09*scale]]:
     rectangle(Rect2(cursor+2,limits[0],width-4,limits[1]-limits[0]))
     line(Vector2(cursor+4,limits[1]-2),Vector2(cursor+width-4,limits[0]+2))
   for x in [cursor,cursor+width]:line(Vector2(x,base),Vector2(x,base+55))
   dimension(Vector2(cursor,base+30),Vector2(cursor+width,base+30),str(roundi(run.modules[module]*1000)))
   cursor+=width
  dimension(Vector2(left,base+65),Vector2(left+total,base+65),str(roundi(run.length*1000)))
  for y in [top,base]:line(Vector2(left-55,y),Vector2(left,y))
  dimension(Vector2(left-45,top),Vector2(left-45,base),"850")
  if index in spec.upper_runs:
   var band:Dictionary=Geometry.cabinet_band(spec,choices[2])
   var extra:float=spec.depth-band.front_depth if index==1 else 0.0
   var intervals:Array=[[-run.length*.5,run.length*.5+extra]]
   if index==int(spec.stove.run):
    var gap:float=band.hood_width*.5+.006
    intervals=[[-run.length*.5,minf(run.length*.5+extra,spec.stove.offset-gap)],[maxf(-run.length*.5,spec.stove.offset+gap),run.length*.5+extra]]
   for interval in intervals:
    var span:float=interval[1]-interval[0]
    if span<.12:continue
    var count:int=maxi(1,ceili(span/.75));var unit_width:float=span/count
    for unit in range(count):
     var leaves:int=2 if unit_width>.60 else 1
     for leaf in range(leaves):
      var start:float=interval[0]+unit*unit_width+leaf*unit_width/leaves
      rectangle(Rect2(left+(start+run.length*.5+.003)*scale,base-band.top*scale,(unit_width/leaves-.006)*scale,band.height*scale))
   if index==0:
    var top_y:float=base-band.top*scale;var low_y:float=base-band.bottom*scale
    for y in [top_y,low_y]:line(Vector2(left-55,y),Vector2(left,y))
    dimension(Vector2(left-45,top_y),Vector2(left-45,low_y),str(roundi(spec.upper_height*1000)))
  if index==0:
   var sink_x:float=left+(spec.sink.offset+run.length*.5)*scale
   line(Vector2(sink_x-.3*scale,top),Vector2(sink_x+.3*scale,top));line(Vector2(sink_x,top),Vector2(sink_x,top-.24*scale));line(Vector2(sink_x,top-.24*scale),Vector2(sink_x-.08*scale,top-.24*scale))

  else:
   var stove_x:float=left+(spec.stove.offset+run.length*.5)*scale
   rectangle(Rect2(stove_x-.375*scale,top-.012*scale,.75*scale,.012*scale))
   rectangle(Rect2(stove_x-.35*scale,top+.065*scale,.70*scale,.11*scale))
   rectangle(Rect2(stove_x-.30*scale,top+.082*scale,.25*scale,.075*scale))
   var band:Dictionary=Geometry.hood_band(spec,choices[2]);var hood_top:float=base-band.top*scale;var hood_bottom:float=base-band.bottom*scale
   var box:=Rect2(stove_x-.45*scale,hood_top,.9*scale,.75*scale)
   draw_rect(box,Color("919493"));draw_rect(box,_ink,false,_pen,true)
   label("Hood",box.get_center(),26)
   line(Vector2(box.position.x,hood_bottom-.06*scale),Vector2(box.end.x,hood_bottom-.06*scale))
   for x in [box.position.x,box.end.x]:line(Vector2(x,hood_top-35),Vector2(x,hood_top))
   dimension(Vector2(box.position.x,hood_top-30),Vector2(box.end.x,hood_top-30),"900")
   for y in [hood_top,hood_bottom]:line(Vector2(left-55,y),Vector2(box.position.x,y))
   dimension(Vector2(left-45,hood_top),Vector2(left-45,hood_bottom),"750")
   dimension(Vector2(left-45,hood_bottom),Vector2(left-45,top),str(roundi((band.bottom-spec.height)*1000)))
 func _vertical_label(value:String,point:Vector2) -> void:
  draw_set_transform_matrix(sheet_transform*Transform2D(-PI*.5,point));label(value,Vector2.ZERO,19);draw_set_transform_matrix(sheet_transform)
class Letter:
 extends Control
 var language:String="en"
 var configuration:Dictionary={}
 var model:Control
 const CATEGORIES=[0,1,3,2,7,5,4,6,-1]
 func w(en:String,jp:String) -> String:return jp if language=="jp" else en
 func card_rect(slot:int) -> Rect2:
  if slot<4:return Rect2(1090+(slot%2)*645,185+(slot/2)*415,620,395)
  return Rect2(30+(slot-4)*472,1055,446,350)
 func text(value:String,rect:Rect2,font_size:int=23,bold:bool=false,color:Color=Color("17354a")) -> Label:
  var l:=Label.new();l.set_meta("locale_ignore",true);l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;l.clip_text=true;l.text=value
  l.add_theme_font_override("font",UI.font(bold,language));l.add_theme_font_size_override("font_size",font_size);l.add_theme_color_override("font_color",color);l.add_theme_constant_override("paragraph_spacing",0);l.add_theme_constant_override("line_spacing",0);add_child(l);l.position=rect.position;l.size=rect.size;return l
 func _ready() -> void:
  auto_translate_mode=Node.AUTO_TRANSLATE_MODE_DISABLED
  text(w("CUSTOMER REQUEST","お客様のご要望"),Rect2(52,24,1700,46),20,true,Color("1378b5"))
  text(w("KITCHEN SPECIFICATION / LEVEL 10","キッチン仕様シート / LEVEL 10"),Rect2(52,70,1850,55),36,true,Color("17354a"))
  text("REQUEST 01",Rect2(2050,52,290,45),24,true,Color("1378b5"))
  # Original landscape image frame: no resizing or stretching of the kitchen mesh.
  model=Model.new();model.configuration=configuration;model.choices.assign(Catalog.empty_choices());model.choices[2]="rh001";model.position=Vector2(35,190);model.size=Vector2(1020,815);add_child(model)
  text(w("KITCHEN REFERENCE","キッチン参考イメージ"),Rect2(48,1016,990,30),20,true)
  var names=Sheet.new();names.language=language
  for slot in range(9):
   var category:int=CATEGORIES[slot];var rect:=card_rect(slot);var origin:Vector2=rect.position;var bottom:bool=slot>=4
   var title:String=w("Dishwasher","食器洗い乾燥機") if category<0 else w(Sheet.EN_TITLES[category],Catalog.CATEGORIES[category].title[2])
   text(title,Rect2(origin+Vector2(18,3),Vector2(rect.size.x-32,46)),22 if bottom else 26,true,Color("17354a"))
   if category<0:
    var machine:=TextureRect.new();machine.position=origin+Vector2(12,75);machine.size=Vector2(165,220)
    machine.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;machine.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    machine.texture=ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(ROOT+"Dishwasher.png")));add_child(machine)
    check(origin+Vector2(170,110),true);text(w("Install","設置する"),Rect2(origin+Vector2(197,100),Vector2(232,92)),19)
    check(origin+Vector2(170,225),false);text(w("Do not install","設置しない"),Rect2(origin+Vector2(197,215),Vector2(232,65)),19)
    text(w("Use the checked option.","チェックされた種類をご使用ください。"),Rect2(origin+Vector2(15,326),Vector2(rect.size.x-30,24)),14)
    continue
   var art:=TextureRect.new();art.name="RequestProduct_%d"%category;art.position=origin+Vector2(12,82);art.size=Vector2(110,205) if bottom else Vector2(235,240)
   art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;art.texture=Art.product_texture(category,0);add_child(art)
   var options:Array=Catalog.CATEGORIES[category].options;var double:bool=options.size()>8
   var row_h:float=27 if bottom else 34
   var option_top:float=68 if bottom else 82
   var option_left:float=140 if bottom else 270
   var text_width:float=rect.size.x-option_left-12
   var column_width:float=text_width*.5 if double else text_width
   for index in range(options.size()):
    var row:int=index%8 if double else index;var column:int=index/8 if double else 0
    var pos:=origin+Vector2(option_left+column*column_width,option_top+row*row_h)
    check(pos+Vector2(0,3),str(options[index][0])==Mission.ITEMS[category])
    text(names.option_name(category,index),Rect2(pos+Vector2(25,-2),Vector2(column_width-27,row_h+5)),14 if double else (17 if bottom else 19))
   text(w("Use the checked option.","チェックされた種類をご使用ください。"),Rect2(origin+Vector2(15,326 if bottom else 370),Vector2(rect.size.x-30,24)),14)
  names.free()
  text(w("Read the checked equipment and the drawings before making your selections.","チェックされた設備と図面を確認してから選択してください。"),Rect2(40,1410,2310,28),18)
 func check(pos:Vector2,checked:bool) -> void:
  var mark:=Sheet.CheckMark.new();mark.checked=checked;mark.position=pos;mark.size=Vector2(18,18);add_child(mark)
 func _draw() -> void:
  draw_rect(Rect2(0,0,2400,1440),Color("f4f9fc"));draw_style_box(UI.box(Color("e4f2fc"),Color("93bfdc"),12,0),Rect2(24,16,2352,135))
  draw_line(Vector2(32,151),Vector2(2368,151),Color("168cce"),4,true)
  draw_style_box(UI.box(Color.WHITE,Color("bfd5e3"),12,0),Rect2(30,185,1030,825))
  for slot in range(9):
   var rect:=card_rect(slot)
   draw_style_box(UI.box(Color.WHITE,Color("bfd5e3"),10,0),rect);draw_rect(Rect2(rect.position,Vector2(rect.size.x,50)),Color("dfedf5"));draw_rect(Rect2(rect.position,Vector2(5,50)),Color("168cce"))
func _ready() -> void:run.call_deferred()
func run() -> void:
 assert(Mission.request_issues(config()).is_empty(),"Never publish checked items unavailable to the specified layout")
 var values:=config();assert(Mission.complete(values));var spec:=Geometry.describe(values)
 assert(spec.a==2.4 and spec.b==1.8 and spec.dishwasher and absf(spec.runs[1].length-1.15)<.001)
 assert(spec.appliance==.75 and spec.runs[0].modules==[.975,.45,.975],"Drawing must match automatic dishwasher allocation and selected IH width")
 var original:=Image.load_from_file(ProjectSettings.globalize_path(ROOT+"SourceFloorPlan.png"))
 assert(not original.is_empty())
 original.save_png(ROOT+"FloorPlan.png")
 var viewport:=SubViewport.new();viewport.size=Vector2i(2400,1440);viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(viewport)
 var drawing:=Drawing.new();drawing.configuration=values;drawing.choices.assign(Mission.ITEMS);viewport.add_child(drawing);drawing.size=Vector2(2400,1440)
 for frame in range(7):await get_tree().process_frame
 await RenderingServer.frame_post_draw
 viewport.get_texture().get_image().save_png(ROOT+"KitchenDrawing.png")
 viewport.remove_child(drawing);drawing.queue_free();viewport.size=Vector2i(2400,1440)
 # Native 3D product illustration, matching the actual front-opening appliance.
 var product_view:=SubViewport.new();product_view.size=Vector2i(600,500);product_view.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(product_view)
 var appliance:=Model.new();appliance.dishwasher_open=true;appliance.configuration=values;appliance.choices.assign(Mission.ITEMS);product_view.add_child(appliance);appliance.size=Vector2(600,500)
 for frame in range(6):await get_tree().process_frame
 var unit:Node=appliance.run_nodes[0].get_node("BaseUnit_0_1")
 var stocker:Node=unit.get_node("Drawer_0")
 for mesh in appliance.scene.find_children("*","MeshInstance3D",true,false):mesh.visible=unit.is_ancestor_of(mesh) and bool(mesh.get_meta("dishwasher_visual",false)) and not stocker.is_ancestor_of(mesh)
 unit.get_node("DishwasherBody").hide()
 appliance.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;appliance.camera.size=.95
 var appliance_target:=Vector3(0,.47,.22)
 appliance.camera.look_at_from_position(appliance_target+Vector3(.65,.48,2.4),appliance_target,Vector3.UP);appliance.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 for frame in range(6):await get_tree().process_frame
 await RenderingServer.frame_post_draw
 product_view.get_texture().get_image().save_png(ROOT+"Dishwasher.png")
 product_view.queue_free();await get_tree().process_frame
 viewport.size=Vector2i(2400,1440)
 for language in ["en","jp"]:
  var letter:=Letter.new();letter.language=language;letter.configuration=values;viewport.add_child(letter);letter.size=Vector2(2400,1440)
  for frame in range(7):await get_tree().process_frame
  for label_node in letter.find_children("*","Label",true,false):
   assert(not "Floor Unit" in label_node.text and not "Stocker" in label_node.text and not "ストッカー" in label_node.text,"The request must show the appliance, not the derived floor-unit answer")
  var model:Control=letter.model
  assert(model.specification.upper_runs==[0,1],"Preview must use the game's complete L wall-unit option")
  assert(model._groups[7].has_node("WallUnitsRun_0") and model._groups[7].has_node("WallUnitsRun_1"))
  var target:=Vector3(0,1.15,.55)
  model.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;model.camera.size=3.5
  model.camera.look_at_from_position(target+Vector3(3,2.3,4),target,Vector3.UP);model.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  for frame in range(7):await get_tree().process_frame
  await RenderingServer.frame_post_draw
  viewport.get_texture().get_image().save_png(ROOT+("RequestJP.png" if language=="jp" else "RequestEN.png"))
  viewport.remove_child(letter);letter.queue_free()
 print("LEVEL6_TRAINING_DOCUMENTS_PASS: shared L2400x1800 mission, bilingual request, M dishwasher and corner clearance")
 get_tree().quit()
