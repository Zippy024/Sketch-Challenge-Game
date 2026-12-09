extends Control
const UI=preload("res://KitchenUI.gd")
var specification: Dictionary={}
var _font: Font=UI.font(false,"en")
func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE;resized.connect(queue_redraw)
func _text(value: String,point: Vector2,font_size: int=16) -> void:
 draw_string(_font,point,value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("243c4a"))
func _dim(a: Vector2,b: Vector2,text: String) -> void:
 var ink:=Color("415f70");draw_line(a,b,ink,1.3,true)
 var tick:=Vector2(0,5) if absf(a.y-b.y)<1 else Vector2(5,0)
 for point in [a,b]:draw_line(point-tick,point+tick,ink,1.3,true)
 var offset:=Vector2(-_font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x*.5,-8)
 if absf(a.x-b.x)<1:offset=Vector2(-_font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x-8 if a.x<size.x*.5 else 8,5)
 _text(text,(a+b)*.5+offset,18)
func _draw() -> void:
 if size.x<20 or specification.is_empty():return
 var length: float=specification.length;var depth: float=specification.depth
 var kind: String=specification.type
 var envelope_depth: float=depth if kind=="I" else (depth*2+900 if kind=="II" else specification.return_length)
 var scale: float=minf((size.x-105)/length,(size.y-75)/envelope_depth)
 var w: float=length*scale;var d: float=depth*scale;var h: float=envelope_depth*scale
 var origin:=Vector2((size.x-w)*.5-18,42+(size.y-75-h)*.5)
 var main:=Rect2(origin,Vector2(w,d));_counter(main)
 if kind in ["L","U"]:_counter(Rect2(origin+Vector2(0,d),Vector2(d,h-d)))
 if kind=="U":_counter(Rect2(origin+Vector2(w-d,d),Vector2(d,h-d)))
 if kind=="II":_counter(Rect2(origin+Vector2(0,h-d),Vector2(w,d)))
 var sink_x: float=.77 if not specification.mirrored else .23
 var stove_x: float=.23 if not specification.mirrored else .77
 var sink:=Rect2(origin+Vector2(w*sink_x-26,d*.5-15),Vector2(52,30))
 draw_style_box(_rounded(Color("dae7eb")),sink);draw_rect(sink,Color("405e6d"),false,1.4)
 var stove:=Rect2(origin+Vector2(w*stove_x-25,d*.5-15),Vector2(50,30))
 draw_rect(stove,Color("344954"))
 for offset in [Vector2(12,10),Vector2(35,10),Vector2(24,23)]:draw_arc(stove.position+offset,5,0,TAU,20,Color.WHITE,1,true)
 _dim(origin+Vector2(0,-18),origin+Vector2(w,-18),"%d mm"%length)
 if kind!="I":_dim(origin+Vector2(-16,0),origin+Vector2(-16,h),str(int(envelope_depth)))
 _text("2D / TOP VIEW",Vector2(8,size.y-5),12)
func _counter(rect: Rect2) -> void:
 draw_rect(rect,Color("f2eee5"));draw_rect(rect,Color("243c4a"),false,1.7,true)
func _rounded(color: Color) -> StyleBoxFlat:
 var style:=StyleBoxFlat.new();style.bg_color=color;style.set_corner_radius_all(5);return style
