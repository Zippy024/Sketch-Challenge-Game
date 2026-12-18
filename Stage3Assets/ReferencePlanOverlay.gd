extends "res://ReferencePopup.gd"
class PlanView extends Control:
 const ViewUI=preload("res://KitchenUI.gd")
 var texture: Texture2D=preload("res://Refrence image.png")
 # Counter footprint marked by the user on the original 1231 × 673 plan.
 const KITCHEN_OUTLINE: Array[Vector2]=[
  Vector2(600.0/1231.0,382.0/673.0),Vector2(669.0/1231.0,382.0/673.0),
  Vector2(669.0/1231.0,541.0/673.0),Vector2(600.0/1231.0,541.0/673.0)
 ]
 const HINT_DURATION: float=2.5
 var show_boundary: bool=true
 var passive: bool=false
 var _hint_active: bool=false
 var _hint_elapsed: float=0.0
 var zoom: float=1.0
 var pan: Vector2=Vector2.ZERO
 var dragging: bool=false
 func _ready() -> void:
  mouse_filter=Control.MOUSE_FILTER_IGNORE if passive else Control.MOUSE_FILTER_STOP
  mouse_default_cursor_shape=Control.CURSOR_ARROW if passive else Control.CURSOR_DRAG
  clip_contents=true
  texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST if passive else CanvasItem.TEXTURE_FILTER_LINEAR
  resized.connect(queue_redraw)
  get_viewport().size_changed.connect(queue_redraw)
  play_boundary_hint()
 func play_boundary_hint() -> void:
  _hint_elapsed=0.0
  _hint_active=true
  set_process(true)
  queue_redraw()
 func _process(delta: float) -> void:
  _hint_elapsed+=delta
  if _hint_elapsed>=HINT_DURATION:
   _hint_active=false
   set_process(false)
  queue_redraw()
 func reset_view() -> void:
  zoom=1.0
  pan=Vector2.ZERO
  queue_redraw()
 func zoom_by(factor: float, point: Vector2=Vector2(-1,-1)) -> void:
  if point.x<0:point=size*0.5
  var previous: float=zoom
  zoom=clampf(zoom*factor,1.0,6.0)
  pan=point-size*0.5-(point-size*0.5-pan)*zoom/previous
  if is_equal_approx(zoom,1.0):pan=Vector2.ZERO
  queue_redraw()
 func _gui_input(event: InputEvent) -> void:
  if passive:return
  if event is InputEventMouseButton:
   if event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_UP:zoom_by(1.2,event.position)
   elif event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_DOWN:zoom_by(1.0/1.2,event.position)
   elif event.button_index==MOUSE_BUTTON_LEFT:
    dragging=event.pressed
   accept_event()
  elif event is InputEventMouseMotion and dragging:
   if zoom>1.0:pan+=event.relative
   queue_redraw()
   accept_event()
  elif event is InputEventScreenDrag:
   if zoom>1.0:pan+=event.relative
   queue_redraw()
   accept_event()
  elif event is InputEventMagnifyGesture:
   zoom_by(event.factor,event.position)
   accept_event()
 func _draw() -> void:
  draw_rect(Rect2(Vector2.ZERO,size),Color.WHITE)
  if texture==null or texture.get_width()<=0 or texture.get_height()<=0:return
  var fit: float=minf(size.x/texture.get_width(),size.y/texture.get_height())
  var drawn: Vector2=texture.get_size()*fit*zoom
  var pos: Vector2=(size-drawn)*0.5+pan
  var pixel_aligned:=ViewUI.Gloss.pixel_rect(self,Rect2(pos,drawn))
  pos=pixel_aligned.position
  drawn=pixel_aligned.size
  draw_texture_rect(ViewUI.Gloss.reference_sample(self,texture,pixel_aligned.size),pixel_aligned,false)
  if not show_boundary:return
  # Only a thin line is overlaid. Preserve the supplied reference image.
  var alpha: float=0.75
  if _hint_active:alpha=0.15+0.85*maxf(0.0,sin(fposmod(_hint_elapsed,0.82)/0.82*PI))
  var outline:=PackedVector2Array()
  for uv in KITCHEN_OUTLINE:outline.append(pos+uv*drawn)
  outline.append(outline[0])
  draw_polyline(outline,Color(0.06,0.36,1.0,alpha),1.2,true)
var viewer: PlanView
func _ready() -> void:
 super._ready()
 name="Stage3ReferenceOverlay"
 viewer=PlanView.new()
 viewer.name="EnlargedReferencePlan"
 build(viewer)
