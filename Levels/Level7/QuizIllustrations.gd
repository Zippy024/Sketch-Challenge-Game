extends "res://Levels/Level7/DoorDiagrams.gd"
## Eight illustrated questions. Correctness is shown only in review.
func _draw()->void:
 _hitboxes.clear()
 var visual_width:float=500.0 if question_id in ["v2_cupboard","v2_priority"] else 860.0
 var scale_f:float=minf(size.x/visual_width,size.y/410.0)
 _last_scale=scale_f;_last_origin=(size-Vector2(visual_width,410)*scale_f)*.5
 draw_set_transform(_last_origin,0,Vector2.ONE*scale_f)
 draw_style_box(UI.box(Color("f8fbff"),Color("bed7e9"),12,0),Rect2(12,8,visual_width-24,394))
 match question_id:
  "v2_count":_count_plan()
  "v2_cupboard":_cupboard_room()
  "v2_priority":_kitchen_conflict()
  "v2_direction":_direction_plan()
  "v2_compare":_compare_ruler()
  "v2_person":_person()
  _: _conversion()
 if mode==Mode.REVIEW_CANVAS:
  _txt(Vector2(visual_width*.5,390),_unit_text("Review the illustration and explanation","ပုံနှင့် ရှင်းလင်းချက်ကို ပြန်ကြည့်ပါ","図と解説を確認しましょう"),13,Color("47677e"),true)
func _line(a:Vector2,b:Vector2)->void:draw_line(a,b,Color("344d60"),4,true)
func _door(h:Vector2,r:float,start:float,end:float)->void:
 _draw_door_swing(h,r,start,end,1,Color("1774b4"),Color(.1,.55,.8,.08))
func _count_plan()->void:
 _txt(Vector2(430,37),_unit_text("PRACTICE FLOOR PLAN","လေ့ကျင့်ခန်း Floor Plan","練習用平面図"),20,Color("25485f"),true)
 var area:=Rect2(180,75,500,270)
 draw_rect(area,Color.WHITE);draw_rect(area,Color("344d60"),false,4)
 _line(Vector2(180,210),Vector2(680,210));_line(Vector2(430,75),Vector2(430,345))
 # Four openings, one per room, with matching leaves and arcs.
 for x in [260,510]:
  draw_line(Vector2(x,210),Vector2(x+65,210),Color.WHITE,7)
  _door(Vector2(x+65,210),65,PI,PI*1.5)
 for y in [260]:
  draw_line(Vector2(430,y),Vector2(430,y+60),Color.WHITE,7)
  _door(Vector2(430,y+60),60,-PI*.5,-PI)
 draw_line(Vector2(570,345),Vector2(630,345),Color.WHITE,7)
 _door(Vector2(630,345),60,PI,PI*1.5)
 for p in [Vector2(300,112),Vector2(555,112),Vector2(285,310),Vector2(545,275)]:
  _txt(p,_unit_text("Room","အခန်း","室"),16,Color("607d90"),true)
func _direction_plan()->void:
 _txt(Vector2(430,44),_unit_text("VIEW FROM THE CORRIDOR","စင်္ကြံဘက်မှ ကြည့်ပါ","廊下側から見る"),20,Color("25485f"),true)
 draw_rect(Rect2(190,83,480,200),Color("edf5fb"));draw_rect(Rect2(190,83,480,200),Color("526b7c"),false,4)
 draw_line(Vector2(400,283),Vector2(500,283),Color("edf5fb"),7)
 _door(Vector2(500,283),100,PI,PI*1.5)
 _txt(Vector2(320,125),_unit_text("INSIDE ROOM","အခန်းအတွင်း","室内"),19,Color("37637f"),true)
 _txt(Vector2(430,331),_unit_text("YOU · CORRIDOR","သင်ရပ်နေရာ · စင်္ကြံ","あなた・廊下"),18,Color("37637f"),true)
 draw_circle(Vector2(450,307),6,Color("294c65"))
func _compare_ruler()->void:
 _txt(Vector2(430,42),_unit_text("CHECK THE UNITS, THEN COMPARE","ယူနစ်ကို ကြည့်ပြီး နှိုင်းယှဉ်ပါ","単位を確認して比べよう"),20,Color("25485f"),true)
 if mode==Mode.REVIEW_CANVAS:
  for i in range(2):
   var length:float=(10.0 if i==0 else 25.4)*18
   var box:=Rect2(180,105+i*125,length,45)
   draw_rect(box,Color("eddcb3"));draw_rect(box,Color("847654"),false,1.5)
   _txt(Vector2(box.get_center().x,box.end.y+24),"10 mm" if i==0 else "1 inch = 25.4 mm",22,Color("1d6da4"),true)
 else:
  for i in range(2):
   var x:float=80+i*390
   draw_style_box(UI.box(Color.WHITE,Color("a9c8dc"),12,0),Rect2(x,93,310,213))
   draw_line(Vector2(x+60,160),Vector2(x+250,160),Color("6b8ca5"),3)
   for px in [x+60,x+250]:draw_line(Vector2(px,148),Vector2(px,172),Color("6b8ca5"),2)
   _txt(Vector2(x+155,229),"10 mm" if i==0 else "1 inch",34,Color("1d6da4"),true)
  _txt(Vector2(430,340),_unit_text("Sketches are not to scale.","ပုံများသည် စကေးအတိုင်း ဆွဲထားခြင်း မဟုတ်ပါ။","模式図は実際の縮尺ではありません。"),13,Color("58738a"),true)
func _person()->void:
 _txt(Vector2(430,42),_unit_text("PERSON'S HEIGHT","လူတစ်ယောက်၏ အရပ်","人の身長"),20,Color("25485f"),true)
 var col:=Color("5a7e98")
 draw_circle(Vector2(430,112),23,col);draw_line(Vector2(430,145),Vector2(430,239),col,15,true)
 for side in [-1,1]:
  draw_line(Vector2(430,163),Vector2(430+side*48,210),col,10,true)
  draw_line(Vector2(430,235),Vector2(430+side*32,321),col,12,true)
 draw_line(Vector2(300,90),Vector2(300,326),Color("1676ba"),3,true)
 for y in [90,326]:draw_line(Vector2(285,y),Vector2(395,y),Color("1676ba"),1.5)
 _txt(Vector2(245,204),"5 ft",28,Color("1676ba"),true)

func _conversion()->void:
 var inch:bool=question_id=="v2_inch"
 _txt(Vector2(430,45),_unit_text("CONVERT THE UNIT","ယူနစ်ပြောင်းကြည့်ပါ","単位を換算しよう"),20,Color("25485f"),true)
 draw_style_box(UI.box(Color("e6f2ff"),Color("97bee1"),12,0),Rect2(170,100,520,125))
 _txt(Vector2(430,159),"1 inch" if inch else "3400 mm",42,Color("126bb0"),true)
 _txt(Vector2(430,275),"=  ? mm" if inch else "=  ? inches",32,Color("326681"),true)
 if mode==Mode.REVIEW_CANVAS:
  _txt(Vector2(430,332),"1 inch = 25.4 mm" if inch else "3400 ÷ 25.4 ≈ 133.86 inches",22,Color("16805b"),true)

func _cupboard_room()->void:
 var placed:=_draw_fitted_crop("res://Levels/Level7/Assets/bedroom-placement.png",Rect2(22,24,456,352),Rect2(0,0,362,290))
 var scale_f:float=placed.size.x/362.0
 var regions=[Rect2(50,244,80,40),Rect2(318,120,42,105),Rect2(222,40,80,42)]
 for i in range(3):
  var region:Rect2=regions[i]
  var target:=Rect2(placed.position+region.position*scale_f,region.size*scale_f)
  if mode==Mode.REVIEW_CANVAS and i==correct_option:draw_rect(target.grow(3),Color("16805b"),false,3)
  _hitboxes.append({"id":"place_%d"%i,"rect":target.grow(6),"kind":"option","idx":i})

func _kitchen_conflict()->void:
 _draw_fitted_crop("res://Levels/Level7/Assets/kitchen-door-conflict.png",Rect2(22,24,456,352),Rect2(0,0,279,220))
