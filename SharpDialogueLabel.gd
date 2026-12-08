extends Label
# Keep native Label layout/reveal semantics. Each shaped visual line gets its
# own Label with a pixel-aligned baseline, so successive baselines do not drift
# onto different fractional physical pixels at desktop scaling/zoom.
const Pixels=preload("res://GlossSurfaces.gd")
var _ink: Color
var _signature: Array=[]
var _lines: Array[Label]=[]
var _ranges: Array[Vector2i]=[]
var _baselines: Array[float]=[]
var _paragraph: TextParagraph

func _ready() -> void:
 _ink=get_theme_color("font_color")
 add_theme_color_override("font_color",Color(_ink,0.0))
 add_theme_color_override("font_outline_color",Color.TRANSPARENT)
 add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 _update_lines()

func _process(_delta: float) -> void:
 _update_lines()

func _update_lines() -> void:
 if size.x<1:return
 var font:=get_theme_font("font")
 var font_size:=get_theme_font_size("font_size")
 var next: Array=[text,size.x,font.get_instance_id(),font_size,language,autowrap_mode,visible_characters_behavior]
 if next!=_signature:
  _signature=next
  _paragraph=TextParagraph.new()
  _paragraph.width=size.x
  _paragraph.break_flags=TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE
  if autowrap_mode==TextServer.AUTOWRAP_ARBITRARY:
   _paragraph.break_flags=TextServer.BREAK_MANDATORY|TextServer.BREAK_GRAPHEME_BOUND
  _paragraph.add_string(text,font,font_size,language)
  _ranges.clear()
  _baselines.clear()
  for i in range(_paragraph.get_line_count()):
   _ranges.append(_paragraph.get_line_range(i))
   var ascent:=_paragraph.get_line_ascent(i)
   var descent:=_paragraph.get_line_descent(i)
   var native_height:=int(font.get_height(font_size))
   if ascent+descent<native_height:ascent+=(native_height-ascent-descent)*0.5
   _baselines.append(ascent)
   if i>=_lines.size():
    var row:=Label.new()
    row.name="CrispDialogueLine%d"%i
    # Visual rows are shaped fragments, never separate translation messages.
    row.set_meta("locale_ignore",true)
    row.mouse_filter=Control.MOUSE_FILTER_IGNORE
    row.autowrap_mode=TextServer.AUTOWRAP_OFF
    row.vertical_alignment=VERTICAL_ALIGNMENT_TOP
    add_child(row)
    _lines.append(row)
   var row:=_lines[i]
   row.add_theme_font_override("font",font)
   row.add_theme_font_size_override("font_size",font_size)
   row.add_theme_color_override("font_color",_ink)
   row.add_theme_color_override("font_outline_color",Color.TRANSPARENT)
   row.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
   row.language=language
   row.text=text.substr(_ranges[i].x,_ranges[i].y-_ranges[i].x).trim_suffix("\n").trim_suffix("\r")
   row.visible_characters_behavior=visible_characters_behavior
   row.show()
  for i in range(_ranges.size(),_lines.size()):_lines[i].hide()
 var spacing:=get_theme_constant("line_spacing")
 var block_height:=0.0
 for i in range(_ranges.size()):block_height+=get_line_height(i)
 block_height+=maxi(0,_ranges.size()-1)*spacing
 var y:=maxf(0.0,(size.y-block_height)*0.5) if vertical_alignment==VERTICAL_ALIGNMENT_CENTER else 0.0
 for i in range(_ranges.size()):
  var row:=_lines[i]
  var h:=float(get_line_height(i))
  var baseline:=Vector2(0,y+_baselines[i])
  row.position=Pixels.pixel_rect(self,Rect2(baseline,Vector2.ZERO)).position-Vector2(0,_baselines[i])
  row.set_meta("crisp_baseline",_baselines[i])
  row.size=Vector2(size.x,maxf(h,row.get_minimum_size().y))
  row.visible_characters=-1 if visible_characters<0 else clampi(visible_characters-_ranges[i].x,0,_ranges[i].y-_ranges[i].x)
  y+=h+spacing
