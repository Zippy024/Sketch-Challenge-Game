extends Control
# Fit the entire source image; never crop kitchen features to fill a thumbnail.
var texture: Texture2D
var display_rect: Rect2
var _thumbnail: ImageTexture
func _ready() -> void:
 if lesson>=0:_prepare_masks()
 resized.connect(_render)
 _render.call_deferred()
func _render() -> void:
 if texture==null or size.x<1 or size.y<1:return
 var source:=texture.get_image()
 if source==null or source.is_empty():return
 if source.is_compressed():source.decompress()
 var scale_factor: float=minf(size.x/source.get_width(),size.y/source.get_height())
 var fitted:=Vector2(source.get_width(),source.get_height())*scale_factor
 display_rect=Rect2((size-fitted)*.5,fitted)
 var factor: Vector2=get_viewport_transform().get_scale().abs()
 source.resize(maxi(1,roundi(fitted.x*factor.x)),maxi(1,roundi(fitted.y*factor.y)),Image.INTERPOLATE_LANCZOS)
 _thumbnail=ImageTexture.create_from_image(source);queue_redraw()

# Coordinates on a 400 by 300 reference copy of each uncropped photograph.
# Concave masks go around the hood, window, sink and hob.
const WALL=Color("47b1ff")
const HALF=Color("37df98")
const SCREEN=Color("ff992d")
const COUNTER=Color("2ed9f4")
const ARROW=Color("168df9")
const MASKS=[
 [
  [WALL,[48,0,159,0,225,25,225,86,278,94,278,155,223,158,223,102,164,94,164,129,222,130,222,158,144,161,141,145,132,141,116,143,114,148,121,146,134,148,137,162,48,166]]
 ],
 [
  [WALL,[0,50,120,70,120,114,103,117,103,122,146,128,190,124,190,174,106,183,106,241,92,245,92,240,0,260,0,206,90,193,90,93,14,85,14,199,0,201]],
  [HALF,[190,172,309,179,309,274,299,278,299,192,191,178]]
 ],
 [
  [WALL,[0,2,51,15,51,84,38,85,38,91,79,94,79,145,72,145,72,163,31,175,32,260,0,275]],
  [HALF,[72,145,366,152,365,274,353,300,330,300,330,171,246,169,244,157,236,154,229,157,231,161,238,159,240,169,72,163]]
 ],
 [
  [HALF,[20,147,77,139,373,148,373,263,356,300,336,300,336,169,246,167,244,153,237,149,229,152,230,156,238,154,240,167,78,160,32,174,32,254,21,256]]
 ],
 [
  [WALL,[0,2,80,13,80,80,71,80,71,86,108,87,108,157,67,169,68,248,0,278]],
  [SCREEN,[108,130,185,133,185,157,108,157]]
 ],
 [],[],
 [
  [COUNTER,[25,111,35,86,46,85,39,107,133,96,121,79,214,69,214,78,231,85,184,97,234,135,286,121,234,86,340,132,246,157,169,93,25,115]],
  [COUNTER,[46,85,117,78,121,79,46,89]],
 ]
]
var lesson: int=-1
var _elapsed:=0.0
var _fills: Array=[]
func _prepare_masks() -> void:
 _fills.clear()
 for entry in MASKS[lesson]:
  var polygon:=PackedVector2Array()
  var coords: Array=entry[1]
  for i in range(0,coords.size(),2):
   polygon.append(Vector2(coords[i],coords[i+1]))
  _fills.append([entry[0],polygon])

func _process(delta: float) -> void:
 if lesson>=0 and is_visible_in_tree():
  _elapsed=fmod(_elapsed+delta,2.4)
  queue_redraw()

func _draw() -> void:
 if _thumbnail==null:return
 draw_texture_rect(_thumbnail,display_rect,false)
 if lesson<0:return
 draw_set_transform(display_rect.position,0,display_rect.size/Vector2(400,300))
 var phase:=_elapsed*TAU/2.4
 var pulse:=.5+.5*cos(phase)
 if lesson==5:
  _orbit(phase)
 elif lesson==6:
  var reach:=24.0+7.0*pulse
  var left:=Vector2(195-reach,182)
  var right:=Vector2(195+reach,182)
  draw_line(left,right,Color.WHITE,7,true)
  draw_line(left,right,ARROW,4,true)
  _head(left,Vector2.LEFT)
  _head(right,Vector2.RIGHT)
 else:
  for fill in _fills:
   draw_colored_polygon(fill[1],Color(fill[0],.09+.43*pulse))

func _head(tip: Vector2,direction: Vector2) -> void:
 var normal:=direction.orthogonal()
 for extra: float in [1.6,0.0]:
  var base:=tip-direction*(9+extra)
  var side:=normal*(5.5+extra)
  draw_colored_polygon(PackedVector2Array([tip+direction*extra*1.6,base+side,base-side]),Color.WHITE if extra>0 else ARROW)

func _floor(angle: float) -> Vector2:
 var x:=201+184*cos(angle)
 var y:=232+55*sin(angle)+25*cos(angle)
 if sin(angle)>0:
  y+=10.0*exp(-pow((x-63.0)/44.0,2.0))
 return Vector2(x,y)

func _orbit(phase: float) -> void:
 # Only the exposed floor is visible. The island occludes the rear arc.
 for step in range(36):
  var angle:=fposmod((step+phase/TAU)*TAU/36,TAU)
  if angle>3.82 and angle<5.58:continue
  var a:=_floor(angle)
  var b:=_floor(angle+.09)
  # The near right corner almost touches the photo edge.
  if a.x>307 and a.x<344 and a.y>260:continue
  if step in [1,10,18,33]:
   _head(b,(b-a).normalized())
  else:
   draw_line(a,b,Color(ARROW,.78),3.3,true)
