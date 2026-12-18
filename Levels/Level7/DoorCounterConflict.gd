extends Control
## Top-view teaching diagram: the door sweep visibly intersects the counter.
const UI=preload("res://KitchenUI.gd")
const Progress=preload("res://GameProgress.gd")
func _ready()->void:resized.connect(queue_redraw);mouse_filter=Control.MOUSE_FILTER_IGNORE
func tr3(en:String,my:String,jp:String)->String:return {"en":en,"mm":my,"jp":jp}.get(Progress.get_language(),en)
func caption(rect:Rect2,value:String,color:Color=Color("173b58"),font_size:int=20)->void:
 var text:=TextParagraph.new();text.width=rect.size.x;text.alignment=HORIZONTAL_ALIGNMENT_CENTER
 text.break_flags=TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE
 text.add_string(value,UI.font_for_text(value,true),font_size,UI.language_code(value))
 text.draw(get_canvas_item(),rect.position,color)
func dimension(x:float,top:float,bottom:float,label:String)->void:
 var ink:=Color("6c9cbd")
 draw_line(Vector2(460,top),Vector2(x+12,top),ink,1,true);draw_line(Vector2(460,bottom),Vector2(x+12,bottom),ink,1,true)
 draw_line(Vector2(x,top),Vector2(x,bottom),ink,1,true)
 for y in [top,bottom]:draw_line(Vector2(x-4,y+4),Vector2(x+4,y-4),ink,1,true)
 caption(Rect2(x+8,(top+bottom)*.5-12,120,40),label,Color("173b58"),17)
func _draw()->void:
 var scale_factor:=minf(size.x/650.0,size.y/580.0)
 draw_set_transform((size-Vector2(650,580)*scale_factor)*.5,0,Vector2.ONE*scale_factor)
 draw_rect(Rect2(70,100,390,384),Color("f5fbff"))
 for x in range(70,461,20):draw_line(Vector2(x,100),Vector2(x,484),Color("e5f0f8"),1,true)
 for y in range(100,485,20):draw_line(Vector2(70,y),Vector2(460,y),Color("e5f0f8"),1,true)
 var hinge:=Vector2(460,484);var radius:=90.0
 var sweep:=PackedVector2Array([hinge])
 for i in range(41):sweep.append(hinge+Vector2.from_angle(PI+PI*.5*i/40.0)*radius)
 draw_colored_polygon(sweep,Color("d7efff"))
 draw_rect(Rect2(385,124,75,288),Color("deebf6"));draw_rect(Rect2(385,124,75,288),Color("27628c"),false,2)
 draw_style_box(UI.box(Color.WHITE,Color("81a9c4"),5,0),Rect2(399,160,47,43))
 draw_style_box(UI.box(Color("f0f8ff"),Color("81a9c4"),5,0),Rect2(406,167,33,29))
 draw_line(Vector2(421,160),Vector2(421,154),Color("527d9b"),2);draw_line(Vector2(421,154),Vector2(431,154),Color("527d9b"),2)
 draw_style_box(UI.box(Color.WHITE,Color("81a9c4"),5,0),Rect2(399,275,47,50))
 for point in [Vector2(413,290),Vector2(432,290),Vector2(423,309)]:draw_circle(point,7,Color("81a9c4"),false,1,true)
 var overlap:=PackedVector2Array([Vector2(406,412)])
 var start:=PI+atan2(72.0,54.0)
 for i in range(25):overlap.append(hinge+Vector2.from_angle(start+(PI*1.5-start)*i/24.0)*radius)
 overlap.append(Vector2(460,412));draw_colored_polygon(overlap,Color("ffd47b"));draw_polyline(overlap,Color("cf961e"),1.5,true)
 for i in range(7):
  var x:=410.0+i*7
  draw_line(Vector2(x,411),Vector2(minf(460,x+13),398),Color("cf961e"),1,true)
 draw_line(Vector2(70,100),Vector2(460,100),Color("416880"),4,true)
 draw_line(Vector2(70,100),Vector2(70,484),Color("416880"),4,true)
 draw_line(Vector2(70,484),Vector2(370,484),Color("416880"),4,true)
 draw_line(Vector2(460,100),hinge,Color("416880"),3,true)
 draw_line(hinge,Vector2(370,484),Color("1381c3"),2,true)
 draw_line(hinge,Vector2(460,394),Color("1381c3"),3,true)
 draw_arc(hinge,radius,PI,PI*1.5,60,Color("1381c3"),3,true);draw_circle(hinge,4,Color("1381c3"))
 dimension(490,100,124,"200 mm")
 dimension(495,124,412,"2,400 mm")
 dimension(535,394,412,"150 mm")
 draw_style_box(UI.box(Color("e8eff5"),Color("81a9c4"),4,0),Rect2(468,439,45,43))
 caption(Rect2(470,445,40,30),"PS",Color("173b58"),15)
