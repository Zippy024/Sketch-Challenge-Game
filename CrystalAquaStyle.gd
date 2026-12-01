extends RefCounted
# The selected 01-B Aqua Jewel finish, scoped to entry screens and the level popup.
const UI=preload("res://KitchenUI.gd")
const Center=preload("res://StagePickerStyle.gd")
const FINISH=2
static var _skins: Dictionary={}
static func surface(w: int,h: int,kind: String="card",radius: int=24) -> StyleBoxTexture:
 var key="%s/%d/%d/%d"%[kind,w,h,radius]
 if _skins.has(key):return _skins[key].duplicate()
 var is_card=kind=="card";var inset=([6.0,9.0,7.0][FINISH-1] if is_card else [5.0,6.0,5.0][FINISH-1]);var x=inset;var y=4.0;var fw=w-inset*2;var fh=h-12.0;var rr=minf(radius,fh*.5)
 var top="#a5f7ff";var up="#26c3fa";var mid="#0088e8";var end="#0062cb";var edge="#068dc9";var rim="#5adfff"
 if FINISH==2:top="#b7ffff";up="#27defd";mid="#00a7e6";end="#0075c8";edge="#007fba";rim="#33eaff"
 elif FINISH==3:top="#8cdcff";up="#35acfa";mid="#0869dc";end="#0644b2";edge="#1353a5";rim="#65c9ff"
 if kind=="green":
  top="#b4ffdb";up="#36e794";mid="#00bc67";end="#00974f";edge="#00804f";rim="#80ffc5"
  if FINISH==2:top="#b5ffde";up="#38f5ba";mid="#00bc85";end="#009e71";edge="#008c66";rim="#72ffe0"
 elif kind in ["button","locked","done"]:
  top="#ffffff";up="#e0faff";mid="#b1e9fa";end="#d4f3ff";edge="#54acd3";rim="#d3faff"
  if FINISH==2:top="#f7ffff";up="#cafaff";mid="#8ddfed";end="#bbf4ff";edge="#37a5cf";rim="#96efff"
  elif FINISH==3:top="#f8fdff";up="#dceeff";mid="#accff0";end="#d7edff";edge="#6c9fce";rim="#d5efff"
  if kind=="locked":top="#dfedf7";up="#bad6e7";mid="#91b6d0";end="#b5d1e5";rim="#cde7f8";edge="#82a9c8"
  elif kind=="done":top="#f3ffdb";up="#d3f5b2";mid="#92d862";end="#c2eda0";rim="#e2ffc6";edge="#7bb851"
 elif kind=="dark":top="#349bd7";up="#176eac";mid="#0b528e";end="#123d71";rim="#5ddcff";edge="#185a8c"
 elif is_card:
  top="#effdff";up="#dbf8ff";mid="#c3efff";end="#a6dff8";rim="#48d9f4";edge="#159bd0"
  if FINISH==2:top="#eaffff";up="#c8f6ff";mid="#a5e9f8";end="#83d3f0";rim="#1bd8fa";edge="#008ebd"
  elif FINISH==3:top="#edf8ff";up="#d8efff";mid="#b9ddfa";end="#99c9ee";rim="#62baf5";edge="#1764b2"
 var upper=[.39,.44,.36][FINISH-1];var line=[1.4,2.3,2.1][FINISH-1];var shine=[.58,.72,.60][FINISH-1]
 var defs='<defs><linearGradient id="face" gradientUnits="userSpaceOnUse" x1="0" y1="4" x2="0" y2="%s"><stop stop-color="%s"/><stop offset="%s" stop-color="%s"/><stop offset="%s" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient><linearGradient id="rim" x2="0" y2="1"><stop stop-color="#ecffff"/><stop offset=".24" stop-color="%s"/><stop offset=".66" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient><linearGradient id="shine" x2="0" y2="1"><stop stop-color="#ffffff" stop-opacity=".88"/><stop offset="1" stop-color="#ffffff" stop-opacity=".06"/></linearGradient></defs>'%[h-7,top,str(upper),up,str(upper+.04),mid,end,rim,edge,"#005ba4" if FINISH!=3 else "#123f89"]
 var body='<rect x="2" y="7" width="%d" height="%d" rx="%s" fill="#074f86" opacity="%s"/><rect x="2" y="2" width="%d" height="%d" rx="%s" fill="url(#rim)" stroke="%s" stroke-width="%s"/><rect x="4" y="4" width="%d" height="%d" rx="%s" fill="none" stroke="#e2fcff" stroke-width="%s" opacity=".92"/>'%[w-4,h-9,str(rr+4),".25" if FINISH==1 else ".38",w-4,h-8,str(rr+4),edge,line,w-8,h-12,str(maxf(3,rr+1)),".9" if FINISH==1 else "1.6"]
 body+='<rect x="%s" y="%s" width="%s" height="%s" rx="%s" fill="url(#face)" stroke="%s" stroke-width="1.2"/>'%[x,y+3,fw,fh-5,maxf(3,rr-3),rim]
 var sy=y+5;var sx=x+2;var sr=maxf(3,minf(rr-6,(fh-8)*.2));var sh=minf(fh*.43,100.0 if is_card else fh)
 if is_card:sh=minf(fh*.31,110)
 body+='<path d="M%s %sH%sQ%s %s %s %sV%sQ%s %s %s %sV%sQ%s %s %s %sZ" fill="url(#shine)" opacity="%s"/>'%[sx+sr,sy,w-sx-sr,w-sx,sy,w-sx,sy+sr,sy+sh,w*.5,sy+sh*.74,sx,sy+sh,sy+sr,sx,sy,sx+sr,sy,str(shine if not is_card else .23)]
 body+='<path d="M%s 9H%s" stroke="#edffff" stroke-width="1.5" stroke-linecap="round" opacity=".82"/>'%[inset+rr,w-inset-rr]
 if is_card and FINISH==2:body+='<path d="M15 50L25 22H62M%d %dL%d %dH%d" fill="none" stroke="#eaffff" stroke-width="1.5" opacity=".6"/>'%[w-15,h-48,w-25,h-20,w-62]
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
 var f=UI.font(true).duplicate();f.spacing_top=-6;f.spacing_bottom=-6;b.add_theme_font_override("font",f)
 for state in ["normal","hover","pressed","disabled"]:
  var s=skin("locked" if state=="disabled" else kind,roundi(b.size.x),roundi(b.size.y))
  s.content_margin_left=0 if b.size.x<=50 else 12;s.content_margin_right=s.content_margin_left;s.content_margin_top=2;s.content_margin_bottom=5
  if state=="hover":s.modulate_color=Color(1.02,1.02,1.02)
  elif state=="pressed":s.modulate_color=Color("c8e9ff")
  b.add_theme_stylebox_override(state,s)
 var focus=UI.box(Color.TRANSPARENT,Color("0076b8"),22,0);focus.set_border_width_all(2);focus.shadow_size=0;b.add_theme_stylebox_override("focus",focus)
static func center_content(b: Button,icon: Texture2D,color: Color) -> void:
 Center.center_content(b,icon,color)
 b.add_theme_color_override("font_hover_pressed_color",Color.TRANSPARENT)
 b.get_node("CenteredButtonContent/ActionCaption").visible=not b.text.is_empty()
static func label(parent: Node,value: String,r: Rect2,font_size: int=20,bold: bool=true,color: Color=UI.INK,center: bool=true) -> Label:
 var n=UI.inline_label(value,font_size,bold);n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT;n.add_theme_color_override("font_color",color);parent.add_child(n);n.position=r.position;n.size=r.size
 var align_line=func():n.position.y=roundf(r.get_center().y-n.size.y*.5)
 n.resized.connect(align_line);align_line.call();return n
static func style_progress(progress: ProgressBar) -> void:
 progress.add_theme_stylebox_override("background",skin("dark",roundi(progress.size.x),roundi(progress.size.y)))
 progress.add_theme_stylebox_override("fill",skin("blue",maxi(24,roundi(progress.size.x*progress.value/100.0)),roundi(progress.size.y)))
