extends RefCounted
# Aqua Jewel colors with one outline and a restrained glass highlight.
const UI=preload("res://KitchenUI.gd")
const Center=preload("res://StagePickerStyle.gd")
static var _skins: Dictionary={}
static func surface(w: int,h: int,kind: String="card",radius: int=24) -> StyleBoxTexture:
 var key="%s/%d/%d/%d"%[kind,w,h,radius]
 if _skins.has(key):return _skins[key].duplicate()
 var top="#22cdec";var middle="#0098d9";var bottom="#007cc7";var edge="#0082bb"
 if kind=="green":top="#24dfa8";middle="#00aa77";bottom="#008c61";edge="#008b67"
 elif kind=="button":top="#edfaff";middle="#dbf4fc";bottom="#c2eafa";edge="#79c6e2"
 elif kind=="locked":top="#dcebf4";middle="#c7dce9";bottom="#b4cedf";edge="#91b5cc"
 elif kind=="done":top="#e5f9d4";middle="#c9eda8";bottom="#b0df83";edge="#83bc5d"
 elif kind=="dark":top="#2588bd";middle="#12689e";bottom="#10558c";edge="#155c8d"
 elif kind=="card":top="#e8fbff";middle="#caeffb";bottom="#ade3f7";edge="#55bfdc"
 var rr=minf(radius,(h-5)*.5)
 var defs='<defs><linearGradient id="face" x2="0" y2="1"><stop stop-color="%s"/><stop offset=".45" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient><linearGradient id="shine" x2="0" y2="1"><stop stop-color="#ffffff" stop-opacity=".42"/><stop offset="1" stop-color="#ffffff" stop-opacity="0"/></linearGradient></defs>'%[top,middle,bottom]
 var body='<rect x="1" y="4" width="%d" height="%d" rx="%s" fill="#075789" opacity=".16"/><rect x="1" y="1" width="%d" height="%d" rx="%s" fill="url(#face)" stroke="%s" stroke-width="1.4"/>'%[w-2,h-5,str(rr),w-2,h-5,str(rr),edge]
 # One reflection belongs to the face; no extra rings, bevels or corner ornaments.
 if kind in ["blue","green"]:
  var sx=3.0;var sy=3.0;var curve=maxf(3,minf(rr-2,(h-9)*.22));var shine_h=(h-8)*.33
  body+='<path d="M%s %sH%sQ%s %s %s %sV%sQ%s %s %s %sV%sQ%s %s %s %sZ" fill="url(#shine)"/>'%[sx+curve,sy,w-sx-curve,w-sx,sy,w-sx,sy+curve,sy+shine_h,w*.5,sy+shine_h*.7,sx,sy+shine_h,sy+curve,sx,sy,sx+curve,sy]
 var style=StyleBoxTexture.new();style.texture=UI.Gloss.vector('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">'%[w,h]+defs+body+'</svg>');style.set_content_margin_all(0)
 if _skins.size()>128:_skins.clear()
 _skins[key]=style
 return style.duplicate()

static func skin(kind: String,w: int,h: int,radius: int=-1) -> StyleBoxTexture:
 var mapped="card" if kind in ["home","outer","loading"] else ("blue" if kind=="heading" else ("button" if kind=="bar" else kind))
 if radius<0:radius=30 if mapped=="card" else mini(22,maxi(4,(h-10)/2))
 return surface(maxi(24,w),maxi(24,h),mapped,radius)
static func style_button(b: Button,kind: String) -> void:
 UI.Gloss.disable_button(b)
 var f=UI.font(true).duplicate();f.spacing_top=0 if preload("res://GameProgress.gd").get_language() in ["mm","jp"] else -6;f.spacing_bottom=f.spacing_top;b.add_theme_font_override("font",f)
 for state in ["normal","hover","pressed","disabled"]:
  var s=skin("locked" if state=="disabled" else kind,roundi(b.size.x),roundi(b.size.y))
  s.content_margin_left=0 if b.size.x<=50 else 12;s.content_margin_right=s.content_margin_left;s.content_margin_top=2;s.content_margin_bottom=5
  if state=="hover":s.modulate_color=Color(1.02,1.02,1.02)
  elif state=="pressed":s.modulate_color=Color("c8e9ff")
  b.add_theme_stylebox_override(state,s)
 var w=roundi(b.size.x);var h=roundi(b.size.y);var radius=mini(22,maxi(4,(h-10)/2))
 var focus=StyleBoxTexture.new();focus.texture=UI.Gloss.vector('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d"><rect x="1" y="1" width="%d" height="%d" rx="%d" fill="none" stroke="#0076b8" stroke-width="2.6"/></svg>'%[w,h,w-2,h-5,radius]);focus.set_content_margin_all(0);b.add_theme_stylebox_override("focus",focus)
static func center_content(b: Button,icon: Texture2D,color: Color) -> void:
 Center.center_content(b,icon,color)
 b.add_theme_color_override("font_hover_pressed_color",Color.TRANSPARENT)
 b.get_node("CenteredButtonContent/ActionCaption").visible=not b.text.is_empty()
 b.get_node("CenteredButtonContent/ActionIcon").visible=icon!=null
static func label(parent: Node,value: String,r: Rect2,font_size: int=20,bold: bool=true,color: Color=UI.INK,center: bool=true) -> Label:
 var n=UI.inline_label(value,font_size,bold);n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT;n.add_theme_color_override("font_color",color);parent.add_child(n);n.position=r.position;n.size=r.size
 var align_line=func():n.position.y=roundf(r.get_center().y-n.size.y*.5)
 n.resized.connect(align_line);align_line.call();return n
static func style_progress(progress: ProgressBar) -> void:
 progress.add_theme_stylebox_override("background",skin("dark",roundi(progress.size.x),roundi(progress.size.y)))
 progress.add_theme_stylebox_override("fill",skin("blue",maxi(24,roundi(progress.size.x*progress.value/100.0)),roundi(progress.size.y)))
