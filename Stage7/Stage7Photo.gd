extends Control
# Fit the entire source image; never crop kitchen features to fill a thumbnail.
var texture: Texture2D
var display_rect: Rect2
var _thumbnail: ImageTexture
func _ready() -> void:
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
func _draw() -> void:
 if _thumbnail!=null:draw_texture_rect(_thumbnail,display_rect,false)
 if lesson<0 or _thumbnail==null:return
 var alpha:=.16+.84*(.5+.5*cos(_elapsed*TAU/2.4))
 var width:=clampf(display_rect.size.x/145.0,2.5,6.0)
 for path in TRACES[lesson]:
  var points:=PackedVector2Array()
  for point in path[1]:
   points.append(display_rect.position+display_rect.size*point/Vector2(300,225))
  draw_polyline(points,Color(Color.WHITE,alpha*.95),width+2.5,true)
  draw_polyline(points,Color(COLORS[path[0]],alpha),width,true)

# Polylines measured in a 300 x 225 reference frame on each supplied photo.
# Blue = wall, green = half wall, orange = screen, cyan = counter.
const COLORS=[Color("066ce6"),Color("00977b"),Color("eb7900"),Color("008cbd")]
const TRACES=[
 [[0,[Vector2(168,18),Vector2(101,6),Vector2(36,6),Vector2(36,124),Vector2(82,122)]],[0,[Vector2(110,121),Vector2(210,116),Vector2(210,99)]]],
 [[0,[Vector2(90,94),Vector2(90,133),Vector2(143,132),Vector2(143,94)]],[1,[Vector2(144,131),Vector2(230,135),Vector2(230,203)]]],
 [[0,[Vector2(4,36),Vector2(4,126),Vector2(53,108),Vector2(53,70)]],[1,[Vector2(54,108),Vector2(271,114),Vector2(259,122),Vector2(259,221)]]],
 [[1,[Vector2(18,189),Vector2(18,110),Vector2(59,104),Vector2(278,111),Vector2(259,121),Vector2(259,221)]]],
 [[0,[Vector2(6,40),Vector2(6,142),Vector2(50,127),Vector2(50,68)]],[2,[Vector2(82,119),Vector2(82,98),Vector2(139,100),Vector2(139,119)]]],
 [[3,[Vector2(47,129),Vector2(80,119),Vector2(257,128),Vector2(244,146),Vector2(47,129)]]],
 [[3,[Vector2(2,132),Vector2(112,111),Vector2(122,117),Vector2(49,169),Vector2(2,169)]],[3,[Vector2(298,169),Vector2(249,169),Vector2(170,117),Vector2(202,113),Vector2(298,134)]]],
 [[3,[Vector2(19,86),Vector2(124,70),Vector2(182,122),Vector2(253,102),Vector2(151,54),Vector2(22,65)]]]
]
var lesson: int=-1
var _elapsed:=0.0
func _process(delta: float) -> void:
 if lesson>=0 and is_visible_in_tree():
  _elapsed=fmod(_elapsed+delta,2.4)
  queue_redraw()
