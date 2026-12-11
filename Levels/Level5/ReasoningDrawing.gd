extends Control
const GIVEN_LENGTH: int=2550
const CANVAS=Vector2(1200,1180)
const POINTS={"left_cabinet":Vector2(337.5,1040),"right_cabinet":Vector2(787.5,1040),"hood_width":Vector2(315,72),"wall_from_floor":Vector2(93,800),"overall_height":Vector2(1090,620)}
const STEP_COLORS={
 "right_cabinet":Color("0284c7"),
 "left_cabinet":Color("0d9488"),
 "hood_width":Color("d97706"),
 "wall_from_floor":Color("7c3aed"),
 "overall_height":Color("dc2626"),
}
var active: String=""
var answers: Dictionary={}
var reviewed: bool=false
var highlight_errors: bool=false
var incorrect: Array[String]=[]
var font: Font=preload("res://KitchenUI.gd").font(false,"en")
var _scale: float=1.0
var _guide_time: float=0.0
var _guides_visible: bool=false
const INK=Color("263943")
const DIM=Color("526973")
func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE;resized.connect(queue_redraw);start_guides()
func start_guides() -> void:
 _guides_visible=not active.is_empty();_guide_time=0.0;set_process(_guides_visible);queue_redraw()
func stop_guides() -> void:
 _guides_visible=false;set_process(false);queue_redraw()
func _process(delta: float) -> void:
 if active.is_empty() or not is_visible_in_tree():return
 _guide_time=fmod(_guide_time+delta,1.4);queue_redraw()
static func guide_paths(key: String) -> Array[PackedVector2Array]:
 var paths: Array[PackedVector2Array]=[]
 match key:
  "right_cabinet":
   paths.append(PackedVector2Array([Vector2(495,1015),Vector2(495,100),Vector2(945,100),Vector2(945,1015)]))
   paths.append(PackedVector2Array([Vector2(495,1015),Vector2(945,1015)]))
  "left_cabinet":
   paths.append(PackedVector2Array([Vector2(180,1090),Vector2(945,1090)]))
   paths.append(PackedVector2Array([Vector2(495,1015),Vector2(630,1015),Vector2(945,1015)]))
   for x in [180,495,630,945]:paths.append(PackedVector2Array([Vector2(x,980),Vector2(x,1090)]))
  "hood_width":
   paths.append(PackedVector2Array([Vector2(180,1015),Vector2(180,100),Vector2(495,100),Vector2(495,1015)]))
   paths.append(PackedVector2Array([Vector2(450,100),Vector2(450,453)]))
  "wall_from_floor":
   paths.append(PackedVector2Array([Vector2(123,980),Vector2(123,620),Vector2(987,620),Vector2(987,980)]))
   paths.append(PackedVector2Array([Vector2(945,725),Vector2(987,725)]))
  "overall_height":
   paths.append(PackedVector2Array([Vector2(1047,980),Vector2(1047,260),Vector2(987,260),Vector2(987,980)]))
   for y in [620,725]:paths.append(PackedVector2Array([Vector2(987,y),Vector2(1047,y)]))
 return paths
static func answer_paths(key: String) -> Array[PackedVector2Array]:
 var paths: Array[PackedVector2Array]=[]
 match key:
  "right_cabinet", "left_cabinet":
   var x0: float=630 if key=="right_cabinet" else 180
   var x1: float=945 if key=="right_cabinet" else 495
   paths.append(PackedVector2Array([Vector2(x0,737),Vector2(x1,737),Vector2(x1,956),Vector2(x0,956),Vector2(x0,737)]))
   paths.append(PackedVector2Array([Vector2(x0,1015),Vector2(x1,1015)]))
  "hood_width":
   paths.append(PackedVector2Array([Vector2(180,449),Vector2(180,100),Vector2(450,100),Vector2(450,449)]))
  "wall_from_floor":
   paths.append(PackedVector2Array([Vector2(180,620),Vector2(123,620),Vector2(123,980),Vector2(180,980)]))
  "overall_height":
   paths.append(PackedVector2Array([Vector2(987,260),Vector2(1047,260),Vector2(1047,980),Vector2(987,980)]))
 return paths
static func guide_color(answer: bool,alpha: float=1.0,key: String="") -> Color:
 var base: Color=STEP_COLORS.get(key,Color(.02,.48,.88)) if answer else Color(0,0,0)
 return Color(base.r,base.g,base.b,alpha)
func _draw_guides() -> void:
 if not _guides_visible or active.is_empty():return
 var alpha: float=.20+.75*(.5+.5*cos(_guide_time*TAU/1.4))
 for kind in [false,true]:
  var paths: Array[PackedVector2Array]=answer_paths(active) if kind else guide_paths(active)
  for path in paths:
   for i in range(path.size()-1):draw_dashed_line(path[i],path[i+1],guide_color(kind,alpha,active),2.0/_scale,10.0/_scale,true,true)
func drawing_rect() -> Rect2:
 var factor: float=maxf(.01,minf((size.x-30)/CANVAS.x,(size.y-20)/CANVAS.y))
 var extent:=CANVAS*factor
 return Rect2((size-extent)*.5,extent)
func field_center(key: String) -> Vector2:
 var rect:=drawing_rect()
 return rect.position+POINTS[key]*rect.size/CANVAS
func _line(a: Vector2,b: Vector2,color: Color=INK,width: float=1.8) -> void:draw_line(a,b,color,maxf(width,1.15/_scale),true)
func _rect(rect: Rect2,fill: Color=Color.WHITE) -> void:
 draw_rect(rect,fill);draw_rect(rect,INK,false,maxf(1.8,1.15/_scale),true)
func _text(value: String,point: Vector2,color: Color=DIM) -> void:
 var fs: int=maxi(23,ceili(13.0/_scale))
 var w: float=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
 draw_string(font,point+Vector2(-w*.5,fs*.32),value,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,color)
func _mark(key: String) -> void:
 if key==active:return
 var color: Color=DIM if reviewed else STEP_COLORS.get(key,DIM)
 if reviewed and answers.has(key):color=Color("c64050") if key in incorrect else Color("15744e")
 if reviewed and highlight_errors and key in incorrect:
  var center: Vector2=POINTS[key]
  var box_rect:=Rect2(center-Vector2(66,26),Vector2(132,52))
  draw_rect(box_rect,Color(0.94,0.27,0.27,0.13),true)
  draw_rect(box_rect,Color("ef4444"),false,2.2/_scale,true)
  var step_idx: int=["right_cabinet","left_cabinet","hood_width","wall_from_floor","overall_height"].find(key)
  if step_idx>=0:
   var badge_pos:=box_rect.position+Vector2(box_rect.size.x,0)
   draw_circle(badge_pos,18,Color("ef4444"))
   var bfs: int=maxi(20,ceili(11.0/_scale))
   var btxt:=str(step_idx+1)
   var bw: float=font.get_string_size(btxt,HORIZONTAL_ALIGNMENT_LEFT,-1,bfs).x
   draw_string(font,badge_pos+Vector2(-bw*.5,bfs*.34),btxt,HORIZONTAL_ALIGNMENT_LEFT,-1,bfs,Color.WHITE)
 _text(str(answers[key]) if answers.has(key) else "?",POINTS[key],color)
func _dim(a: Vector2,b: Vector2,value: String="",label: Vector2=Vector2.INF,color: Color=DIM) -> void:
 _line(a,b,color,1.3 if color==DIM else 1.7)
 var tick:=Vector2(0,9) if absf(a.y-b.y)<1 else Vector2(9,0)
 for point in [a,b]:_line(point-tick,point+tick,color,1.3 if color==DIM else 1.7)
 if not value.is_empty():_text(value,label if label!=Vector2.INF else (a+b)*.5+Vector2(0,-22),color)
func _draw() -> void:
 var rect:=drawing_rect();_scale=rect.size.x/CANVAS.x
 draw_set_transform(rect.position,0,Vector2.ONE*_scale)
 draw_rect(Rect2(Vector2.ZERO,CANVAS),Color.WHITE)
 # Continuous extension lines and short transverse end ticks, as on a technical sheet.
 for x in [180,450,495,945]:_line(Vector2(x,82),Vector2(x,165),Color("b4c0c5"),1.0)
 _dim(Vector2(180,100),Vector2(450,100),"",Vector2.INF,DIM if reviewed else STEP_COLORS["hood_width"])
 _dim(Vector2(450,100),Vector2(495,100),"150",Vector2(472.5,62))
 _dim(Vector2(495,100),Vector2(945,100),"1500",Vector2(720,72))
 # Wall-mounted hood, its side wall, and the half-height return.
 _rect(Rect2(180,260,270,175))
 _rect(Rect2(173,435,284,14))
 _rect(Rect2(282,439,66,6),Color("43535b"))
 for i in range(5):draw_circle(Vector2(291+i*12,442),1.5,Color.WHITE)
 _line(Vector2(181,453),Vector2(449,453))
 _line(Vector2(450,449),Vector2(450,620))
 _line(Vector2(450,620),Vector2(945,620))
 _line(Vector2(450,625),Vector2(945,625),Color("9aabb2"),1.0)
 _line(Vector2(945,620),Vector2(945,725))
 # Fixed-size cooker details inside the wide cabinet fascia.
 _rect(Rect2(180,725,765,12))
 _rect(Rect2(190,715,225,8),Color("e9edef"))
 for x in [232,302,372]:
  draw_arc(Vector2(x,715),12,PI,TAU,32,INK,maxf(1.8,1.1/_scale),true)
  _line(Vector2(x-16,715),Vector2(x+16,715))
 _line(Vector2(689,722),Vector2(916,722),INK,2.4)
 _line(Vector2(699,717),Vector2(906,717),DIM,1.3)
 _rect(Rect2(750,670,8,49),Color("eef2f4"))
 _line(Vector2(754,676),Vector2(720,687),INK,4)
 _line(Vector2(720,687),Vector2(718,696),INK,3)
 _line(Vector2(753,667),Vector2(731,667),INK,2)
 for module in [[180,315],[630,315]]:
  var x: float=module[0];var w: float=module[1]
  _rect(Rect2(x,737,w,219))
  for row in [[785,896],[896,956]]:
   var y0: float=row[0];var y1: float=row[1]
   _rect(Rect2(x+2,y0,w-4,y1-y0))
   _line(Vector2(x+6,y1-5),Vector2(x+w-6,y0+5),DIM,1.5)
 _rect(Rect2(184,741,307,40))
 _rect(Rect2(236,744,203,34))
 _rect(Rect2(250,749,106,23),Color("45565d"))
 for i in range(3):draw_circle(Vector2(379+i*17,760),3,INK)
 for y in [774,778]:_line(Vector2(250,y),Vector2(423,y),DIM,1.1)
 _line(Vector2(187,778),Vector2(231,745),DIM,1.3)
 _line(Vector2(443,778),Vector2(489,745),DIM,1.3)
 _rect(Rect2(495,737,135,219))
 _line(Vector2(501,744),Vector2(562.5,949))
 _line(Vector2(562.5,949),Vector2(624,744))
 _rect(Rect2(180,956,765,24))
 # Heights use the same baseline: 850 counter, 350 return, 1200 upper section.
 for y in [260,620,980]:_line(Vector2(115,y),Vector2(163,y),Color("acbbc2"),1.0)
 _dim(Vector2(123,260),Vector2(123,620),"1200",Vector2(82,440))
 _dim(Vector2(123,620),Vector2(123,980),"",Vector2.INF,DIM if reviewed else STEP_COLORS["wall_from_floor"])
 for y in [260,620,725,980]:_line(Vector2(951,y),Vector2(1060,y),Color("acbbc2"),1.0)
 _dim(Vector2(1047,260),Vector2(1047,980),"",Vector2.INF,DIM if reviewed else STEP_COLORS["overall_height"])
 _dim(Vector2(987,260),Vector2(987,620),"1200",Vector2(1017,440))
 _dim(Vector2(987,620),Vector2(987,725),"350",Vector2(1017,672.5))
 _dim(Vector2(987,725),Vector2(987,980),"850",Vector2(1017,852.5))
 # Lower module chain and separate overall length line.
 for x in [180,495,630,945]:_line(Vector2(x,985),Vector2(x,1108),Color("acbbc2"),1.0)
 _dim(Vector2(180,1015),Vector2(495,1015),"",Vector2.INF,DIM if reviewed else STEP_COLORS["left_cabinet"])
 _dim(Vector2(495,1015),Vector2(630,1015),"450",Vector2(562.5,1040))
 _dim(Vector2(630,1015),Vector2(945,1015),"",Vector2.INF,DIM if reviewed else STEP_COLORS["right_cabinet"])
 _dim(Vector2(180,1090),Vector2(945,1090),str(GIVEN_LENGTH),Vector2(562.5,1120))
 for key in POINTS:_mark(key)
 _draw_guides()
