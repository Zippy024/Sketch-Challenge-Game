extends Control
signal closed
const UI=preload("res://KitchenUI.gd")
const Progress=preload("res://GameProgress.gd")
class PlanCanvas:
 extends Control
 var texture:Texture2D
 var zoom:float=1.0
 var pan:=Vector2.ZERO
 var dragging:=false
 func _ready()->void:
  clip_contents=true;mouse_default_cursor_shape=Control.CURSOR_DRAG
  texture=load("res://Levels/Level7/Assets/reference-door-plan.png") as Texture2D;resized.connect(queue_redraw)
 func _draw()->void:
  draw_rect(Rect2(Vector2.ZERO,size),Color.WHITE)
  if texture==null:return
  var original:=Vector2(texture.get_width(),texture.get_height())
  var fit:float=minf((size.x-36)/original.x,(size.y-36)/original.y)
  var dimensions:Vector2=original*fit*zoom
  draw_texture_rect(texture,Rect2((size-dimensions)*.5+pan,dimensions),false)
 func set_zoom(value:float)->void:
  var previous:float=zoom;zoom=clampf(value,1,4);pan*=zoom/previous
  if zoom==1:pan=Vector2.ZERO
  queue_redraw()
 func _gui_input(event:InputEvent)->void:
  if event is InputEventMouseButton:
   if event.button_index==MOUSE_BUTTON_WHEEL_UP and event.pressed:set_zoom(zoom*1.2);accept_event()
   elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN and event.pressed:set_zoom(zoom/1.2);accept_event()
   elif event.button_index==MOUSE_BUTTON_LEFT:dragging=event.pressed;accept_event()
  elif event is InputEventMouseMotion and dragging:
   pan+=event.relative;queue_redraw();accept_event()
var canvas:PlanCanvas
func tr3(en:String,mm:String,jp:String)->String:return {"en":en,"mm":mm,"jp":jp}.get(Progress.get_language(),en)
func _ready()->void:
 name="Stage8DrawingZoom";set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);z_index=80
 var panel:=PanelContainer.new();panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);panel.add_theme_stylebox_override("panel",UI.box(Color("f4faff"),Color("5ca1d2"),14,16));add_child(panel)
 var stack:=VBoxContainer.new();stack.add_theme_constant_override("separation",10);panel.add_child(stack)
 var top:=HBoxContainer.new();stack.add_child(top)
 var title:=UI.label(tr3("Floor plan · enlarged","Floor Plan · အကြီးချဲ့မြင်ကွင်း","平面図・拡大表示"),18,true);title.set_meta("locale_ignore",true);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;top.add_child(title)
 var close:=UI.button(tr3("Back to question","မေးခွန်းသို့ ပြန်မည်","問題へ戻る"),func():closed.emit();queue_free(),true,160,14);close.name="Stage8DrawingZoomClose";top.add_child(close)
 var tools:=HBoxContainer.new();tools.add_theme_constant_override("separation",8);stack.add_child(tools)
 canvas=PlanCanvas.new();canvas.name="Stage8ZoomedPlan";canvas.size_flags_horizontal=Control.SIZE_EXPAND_FILL;canvas.size_flags_vertical=Control.SIZE_EXPAND_FILL
 tools.add_child(UI.button("−",func():canvas.set_zoom(canvas.zoom/1.2),false,40,20))
 tools.add_child(UI.button("+",func():canvas.set_zoom(canvas.zoom*1.2),false,40,20))
 tools.add_child(UI.button(tr3("Fit drawing","ပုံအပြည့်","全体表示"),func():canvas.set_zoom(1),false,105,14))
 var hint:=UI.label(tr3("Wheel to zoom · Drag to pan","မောက်စ်ဘီးဖြင့် ချဲ့/ချုံ့ · ဖိဆွဲ၍ ရွှေ့ကြည့်ပါ","ホイールで拡大・ドラッグで移動"),13);hint.set_meta("locale_ignore",true);hint.size_flags_horizontal=Control.SIZE_EXPAND_FILL;tools.add_child(hint)
 stack.add_child(canvas)
func _unhandled_key_input(event:InputEvent)->void:
 if event.is_action_pressed("ui_cancel"):closed.emit();queue_free();get_viewport().set_input_as_handled()
