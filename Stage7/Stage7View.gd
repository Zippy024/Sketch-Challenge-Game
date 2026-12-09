extends Control
signal open_requested
const UI=preload("res://KitchenUI.gd")
const Data=preload("res://Stage7/Stage7Data.gd")
const INK=Color("155c9c")
const PAPER=Color("fff1d6")
var _pulse_time: float=0.0
var lesson: int=0
var question: int=-1
var language: String="en"
var interactive: bool=false
var feature_highlighted: bool=false
var view_zoom: float=1.0
var pan: Vector2=Vector2.ZERO
var _dragging: bool=false
var _texture: Texture2D
var _annotation: PanelContainer
var _caption: Label
var _annotations: Array[PanelContainer]=[]
var plot_rect: Rect2
static var _textures: Dictionary={}

static func texture(path: String) -> Texture2D:
 if not _textures.has(path):
  var source=load(path) as Texture2D
  var img=source.get_image()
  if img!=null and not img.is_empty():
   img.generate_mipmaps()
   _textures[path]=ImageTexture.create_from_image(img)
  else:_textures[path]=source
 return _textures[path]

func _process(delta: float) -> void:
 if question>=0 or lesson>=6:return
 _pulse_time=fmod(_pulse_time+delta,2.4)
 queue_redraw()

func _ready() -> void:
 clip_contents=true
 mouse_filter=Control.MOUSE_FILTER_STOP
 mouse_default_cursor_shape=Control.CURSOR_DRAG if interactive else Control.CURSOR_POINTING_HAND
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 if question<0:
  _texture=texture(Data.LESSONS[lesson].plan)
  for entry in Data.LESSONS[lesson].annotations:
   var annotation:=PanelContainer.new();annotation.name="AwarenessArrowLabel" if _annotations.is_empty() else "AwarenessArrowLabel2"
   var callout_color:=Color("00977b") if str(entry.text[0]).contains("Half-height") else (Color("d97a16") if str(entry.text[0])=="Cookscreen" else INK)
   var frame=UI.box(Color.WHITE,callout_color,8,6);frame.shadow_size=0
   annotation.add_theme_stylebox_override("panel",frame)
   annotation.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(annotation)
   var caption:=UI.label(Data.text(entry.text,language),roundi(22*clampf(get_viewport_rect().size.x/1672.0,.82,1.15)),true,callout_color)
   caption.name="AwarenessArrowText";caption.set_meta("locale_ignore",true)
   caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
   caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;annotation.add_child(caption)
   annotation.minimum_size_changed.connect(_layout.call_deferred)
   _annotations.append(annotation)
  if not _annotations.is_empty():_annotation=_annotations[0]
 elif question>=0 and question<preload("res://Stage7/Stage7Questions.gd").COUNT:
  _texture=texture(preload("res://Stage7/Stage7Questions.gd").QUESTIONS[question].plan)
 resized.connect(_layout)
 _layout.call_deferred()

func _layout() -> void:
 if size.x<100 or size.y<1:return
 var compact: bool=question<0 and not interactive
 var inset: float=6.0 if compact else 12.0
 var top: float=inset
 if not _annotations.is_empty():
  var available: float=(size.x-inset*2.0)/float(_annotations.size())
  var height: float=(46.0 if _annotations.size()==1 else 64.0) if language=="mm" else (36.0 if _annotations.size()==1 else 48.0)
  for i in range(_annotations.size()):
   var annotation: PanelContainer=_annotations[i]
   var caption: Label=annotation.get_child(0)
   var font_size: int=caption.get_theme_font_size("font_size")
   height=maxf(height,46*float(font_size)/15)
   var text_width: float=caption.get_theme_font("font").get_string_size(caption.text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
   var width: float=minf(available-6,maxf(160,text_width+24))
   annotation.position=Vector2(roundf(inset+i*available+(available-width)*.5),4 if compact else 8)
   annotation.size=Vector2(maxf(60,width),height)
  top=height+(12 if compact else 20)
 var area:=Rect2(inset,top,maxf(1,size.x-inset*2.0),maxf(1,size.y-top-inset))
 var aspect: float=1.30
 if _texture!=null:aspect=float(_texture.get_width())/float(_texture.get_height())
 var fitted:=Vector2(minf(area.size.x,area.size.y*aspect),minf(area.size.y,area.size.x/aspect))
 plot_rect=Rect2(area.get_center()-fitted*.5+pan,fitted*view_zoom)
 if view_zoom>1:plot_rect.position=area.get_center()-plot_rect.size*.5+pan
 queue_redraw()

func zoom_by(factor: float) -> void:
 view_zoom=clampf(view_zoom*factor,1.0,5.0)
 if is_equal_approx(view_zoom,1):pan=Vector2.ZERO
 _layout()
func reset_view() -> void:
 view_zoom=1;pan=Vector2.ZERO;_layout()
func _gui_input(event: InputEvent) -> void:
 if event is InputEventMouseButton:
  if interactive:
   if event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_UP:zoom_by(1.2)
   elif event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_DOWN:zoom_by(1.0/1.2)
   elif event.button_index==MOUSE_BUTTON_LEFT:_dragging=event.pressed
  elif event.pressed and event.button_index==MOUSE_BUTTON_LEFT:open_requested.emit()
  accept_event()
 elif interactive and event is InputEventMouseMotion and _dragging:
  pan+=event.relative;_layout();accept_event()
 elif interactive and event is InputEventScreenDrag:
  pan+=event.relative;_layout();accept_event()
 elif interactive and event is InputEventMagnifyGesture:zoom_by(event.factor);accept_event()

func _draw() -> void:
 draw_rect(Rect2(Vector2.ZERO,size),Color.WHITE)
 if _texture!=null:
  draw_texture_rect(_texture,UI.Gloss.pixel_rect(self,plot_rect),false)
 else:_draw_quiz()
 if question<0:
  var wall_colors: Array[Color]=[Color("1677b8"),Color("00977b"),Color("d97a16")]
  for region in Data.LESSONS[lesson].wall_regions:
   var polygon:=PackedVector2Array()
   for uv in region.points:polygon.append(plot_rect.position+plot_rect.size*Vector2(float(uv[0]),float(uv[1])))
   var pulse: float=.04+.96*(.5+.5*cos(_pulse_time/2.4*TAU))
   var ink: Color=wall_colors[int(region.kind)]
   draw_colored_polygon(polygon,Color(ink,pulse*.58))
   var outline:=polygon.duplicate();outline.append(polygon[0])
   draw_polyline(outline,Color(ink,pulse),2.5,true)
  for wall in Data.LESSONS[lesson].walls:
   if int(wall[0])!=2:continue
   var points:=PackedVector2Array()
   for uv in wall[1]:points.append(plot_rect.position+plot_rect.size*Vector2(float(uv[0]),float(uv[1])))
   var pulse: float=.12+.88*(.5+.5*cos(_pulse_time/2.4*TAU))
   var ink: Color=wall_colors[int(wall[0])]
   draw_polyline(points,Color(ink,pulse*.25),12,true)
   draw_polyline(points,Color(ink,pulse),6,true)
  if lesson==5:
   for pair in [[Vector2(.22,.22),Vector2(.72,.22)],[Vector2(.78,.57),Vector2(.22,.57)],[Vector2(.13,.50),Vector2(.13,.27)],[Vector2(.84,.27),Vector2(.84,.51)]]:
    _arrow(plot_rect.position+plot_rect.size*pair[0],plot_rect.position+plot_rect.size*pair[1],Color(Color("138bb3"),.45+.55*(.5+.5*cos(_pulse_time/2.4*TAU))))
  for i in range(_annotations.size()):
   var uv: Array=Data.LESSONS[lesson].annotations[i].target
   var tip:=plot_rect.position+plot_rect.size*Vector2(float(uv[0]),float(uv[1]))
   var annotation: PanelContainer=_annotations[i]
   var start:=annotation.position+Vector2(annotation.size.x*.5,annotation.size.y)
   _arrow(start,tip,INK)

func _arrow(start: Vector2,tip: Vector2,ink: Color) -> void:
 draw_line(start,tip,ink,1.8,true)
 var direction: Vector2=(tip-start).normalized()
 var side:=Vector2(-direction.y,direction.x)
 draw_colored_polygon(PackedVector2Array([tip,tip-direction*9+side*3.8,tip-direction*9-side*3.8]),ink)

func _rect(rect: Rect2, fill: Color=Color.WHITE, width: float=1.4, radius: int=0) -> void:
 var style:=StyleBoxFlat.new();style.bg_color=fill;style.border_color=INK;style.set_border_width_all(roundi(width));style.set_corner_radius_all(radius);style.anti_aliasing=true;style.corner_detail=16
 draw_style_box(style,rect)
func _sink(p: Vector2, dimensions: Vector2) -> void:
 _rect(Rect2(p,dimensions),Color("eef3f7"),1.4,5)
 draw_circle(p+dimensions*Vector2(.5,.2),2.2,INK,false,1.2,true)
func _hob(p: Vector2, dimensions: Vector2) -> void:
 _rect(Rect2(p,dimensions),Color("f4f8fb"))
 for uv in [Vector2(.5,.27),Vector2(.27,.69),Vector2(.73,.69)]:draw_circle(p+dimensions*uv,minf(dimensions.x,dimensions.y)*.16,INK,false,1.4,true)
func _draw_quiz() -> void:
 # New drawing examples are independent from the eight awareness drawings.
 var p: Vector2=plot_rect.position;var s: Vector2=plot_rect.size
 _rect(Rect2(p,s),Color.WHITE,2)
 _rect(Rect2(p+Vector2(6,6),s-Vector2(12,12)),Color.WHITE,1)
 if question==0:
  _rect(Rect2(p+s*Vector2(.035,.035),s*Vector2(.93,.19)),PAPER)
  _sink(p+s*Vector2(.16,.07),s*Vector2(.19,.12))
  _hob(p+s*Vector2(.56,.065),s*Vector2(.16,.125))
  _rect(Rect2(p+s*Vector2(.80,.035),s*Vector2(.165,.19)),Color("f5f8fb"))
  _table(p+s*Vector2(.54,.64),s*Vector2(.25,.16))
 else:
  _rect(Rect2(p+s*Vector2(.25,.35),s*Vector2(.50,.20)),PAPER)
  _sink(p+s*Vector2(.30,.39),s*Vector2(.16,.12))
  _hob(p+s*Vector2(.56,.39),s*Vector2(.15,.12))
  _rect(Rect2(p+s*Vector2(.035,.035),s*Vector2(.155,.19)),Color("f5f8fb"))
  _table(p+s*Vector2(.13,.73),s*Vector2(.22,.13))
 # Standard refrigerator mark, consistent with the supplied PPT; no answer label.
 var fridge: Vector2=p+s*(Vector2(.835,.17) if question==0 else Vector2(.065,.17))
 draw_string(UI.font(true,"jp"),fridge,"冷",HORIZONTAL_ALIGNMENT_LEFT,-1,clampi(roundi(s.y*.065),12,27),Color("e5262f"))
 var door_x: float=.10 if question==0 else .78
 var door_origin: Vector2=p+s*Vector2(door_x,1)
 draw_line(door_origin,door_origin+Vector2(s.x*.13,0),Color.WHITE,10,true)
 draw_line(door_origin,door_origin-Vector2(0,s.x*.13),INK,1.4,true)
 draw_arc(door_origin, s.x*.13,-PI*.5,0,40,INK,1.2,true)
 # Window remains separate from the worktop.
 var window:=Rect2(p+s*Vector2(.39,0)-Vector2(0,3),Vector2(s.x*.22,7))
 _rect(window,Color("e7f6ff"),1)
func _table(p: Vector2,s: Vector2) -> void:
 _rect(Rect2(p,s),Color("fffaf1"),1)
 for x in [.15,.65]:
  _rect(Rect2(p+Vector2(s.x*x,-s.y*.25),Vector2(s.x*.23,s.y*.25)),Color.WHITE,1,3)
  _rect(Rect2(p+Vector2(s.x*x,s.y),Vector2(s.x*.23,s.y*.25)),Color.WHITE,1,3)

