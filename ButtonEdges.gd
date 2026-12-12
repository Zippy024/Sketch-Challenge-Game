extends RefCounted
# Native outlines avoid filtering a thin border out of a scaled SVG surface.
static var _face_colors: Dictionary={}
static func _texture_face(style: StyleBoxTexture) -> Color:
 var key: int=style.texture.get_instance_id() if style.texture!=null else 0
 if not _face_colors.has(key):
  var color:=Color("edf7ff")
  if style.texture!=null:
   var pixels:=style.texture.get_image()
   if pixels!=null and not pixels.is_empty():
    if pixels.is_compressed():pixels.decompress()
    color=pixels.get_pixel(pixels.get_width()/2,pixels.get_height()/2)
  if _face_colors.size()>256:_face_colors.clear()
  _face_colors[key]=color
 return (_face_colors[key] as Color)*style.modulate_color

static func outline(control: Control,state: String,source: StyleBox) -> StyleBoxFlat:
 var result: StyleBoxFlat
 if source is StyleBoxFlat:
  result=source.duplicate() as StyleBoxFlat
 elif source is StyleBoxTexture:
  result=StyleBoxFlat.new();result.bg_color=_texture_face(source)
  result.set_corner_radius_all(mini(22,roundi(minf(control.size.x,control.size.y)*.5)))
  result.draw_center=result.bg_color.a>.01
  for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:result.set_content_margin(side,source.get_content_margin(side))
 else:return null
 if source is StyleBoxFlat and state!="focus" and result.bg_color.a<.01 and max(result.border_width_left,result.border_width_right,result.border_width_top,result.border_width_bottom)==0:
  result.shadow_size=0;result.set_meta("native_button_edge",true);return result
 var original_edge: Color=result.border_color
 var fill: Color=result.bg_color
 var surface: Node=control
 while surface!=null and not surface.is_in_group("classic_menu_surface"):
  surface=surface.get_parent()
 var edge:=Color("0963ac") if surface!=null else Color("1568e2")
 if control is TextEdit or control is LineEdit:
  edge=Color("0877cf") if state=="focus" else Color("174780")
 elif state=="disabled":edge=Color("789bb8")
 elif state=="focus":edge=Color("0868b4")
 elif fill.g>fill.r*1.4 and fill.g>fill.b*1.05:edge=fill.darkened(.28)
 elif original_edge.a>.1 and original_edge.s>.25 and (original_edge.h<.08 or original_edge.h>.78 or (original_edge.h>.10 and original_edge.h<.43)):edge=original_edge.darkened(.12)
 elif fill.a>.1 and fill.r<.30 and fill.g<.70 and fill.b>fill.r*1.2:edge=Color("064888") if surface!=null else Color("0754cd")
 edge.a=1.0
 result.border_color=edge;result.set_border_width_all(3 if state=="focus" else 2)
 result.shadow_size=0;result.shadow_color=Color.TRANSPARENT;result.shadow_offset=Vector2.ZERO
 result.set_expand_margin_all(0)
 if state=="focus":
  result.draw_center=false
  var normal:=control.get_theme_stylebox("normal")
  if normal is StyleBoxFlat:
   for corner in [CORNER_TOP_LEFT,CORNER_TOP_RIGHT,CORNER_BOTTOM_LEFT,CORNER_BOTTOM_RIGHT]:result.set_corner_radius(corner,normal.get_corner_radius(corner))
 result.set_meta("native_button_edge",true)
 return result
