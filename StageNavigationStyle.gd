extends RefCounted
# Shared circular stage badges; numbers stay native text above the lock.
const UI=preload("res://KitchenUI.gd")
const Look=preload("res://CrystalAquaStyle.gd")
static var _cache: Dictionary={}
static func skin(kind: String,w: int,h: int) -> StyleBoxTexture:
 var key="%s/%d/%d"%[kind,w,h]
 if _cache.has(key):return _cache[key].duplicate()
 var top="#ffffff";var middle="#edf8ff";var bottom="#cbe5ff"
 var edge="#e8f6ff"
 if kind=="active":
  top="#b9e9ff";middle="#59b8ed";bottom="#1681d2";edge="#e9ae24"
 if kind=="done":top="#d4ff8a";middle="#90e349";bottom="#51c62d"
 elif kind=="locked":top="#b6d0e6";middle="#7c9ec3";bottom="#547598"
 elif kind=="available":top="#f0fdff";middle="#d3ebff";bottom="#a4cfff"
 var cx=w*.5;var cy=(h-4)*.5;var r=minf(w-5,h-7)*.5
 var defs='<defs><linearGradient id="face" x2="0" y2="1"><stop stop-color="%s"/><stop offset=".48" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient><linearGradient id="shine" x2="0" y2="1"><stop stop-color="#fff" stop-opacity=".48"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient></defs>'%[top,middle,bottom]
 var body='<circle cx="%s" cy="%s" r="%s" fill="#006d99" opacity=".2"/><circle cx="%s" cy="%s" r="%s" fill="url(#face)" stroke="%s" stroke-width="1.7"/>'%[cx,cy+2.5,r,cx,cy,r,edge]
 body+='<path d="M%s %sQ%s %s %s %sQ%s %s %s %sZ" fill="url(#shine)"/>'%[cx-r*.86,cy-r*.44,cx,cy-r*1.34,cx+r*.86,cy-r*.44,cx,cy-r*.12,cx-r*.86,cy-r*.44]
 if kind=="active":body+='<circle cx="%s" cy="%s" r="%s" fill="none" stroke="#fff5c9" stroke-width="1.1"/>'%[cx,cy,r-2.2]
 var s=StyleBoxTexture.new();s.texture=UI.Gloss.vector('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">'%[w,h]+defs+body+'</svg>',3.0);s.set_content_margin_all(0)
 if _cache.size()>128:_cache.clear()
 _cache[key]=s;return s.duplicate()
static func style_button(b: Button,kind: String) -> void:
 Look.style_button(b,"blue")
 for state in ["normal","hover","pressed","disabled"]:
  var s=skin(kind,roundi(b.size.x),roundi(b.size.y))
  if state=="hover":s.modulate_color=Color(1.04,1.04,1.04)
  elif state=="pressed":s.modulate_color=Color("c1ecff")
  b.add_theme_stylebox_override(state,s)
 var w=roundi(b.size.x);var h=roundi(b.size.y);var focus=StyleBoxTexture.new()
 focus.texture=UI.Gloss.vector('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d"><circle cx="%s" cy="%s" r="%s" fill="none" stroke="#0076b8" stroke-width="2.5"/></svg>'%[w,h,w*.5,(h-4)*.5,minf(w-5,h-7)*.5]);focus.set_content_margin_all(0);b.add_theme_stylebox_override("focus",focus)
static func lock_icon() -> Texture2D:
 return UI.Gloss.vector('<svg xmlns="http://www.w3.org/2000/svg" width="18" height="20" viewBox="0 0 18 20"><path d="M5 8V5a4 4 0 0 1 8 0v3" fill="none" stroke="#fff" stroke-width="2"/><rect x="2" y="8" width="14" height="11" rx="2" fill="#fff"/><path d="M9 11v5" stroke="#5f8fa9" stroke-width="2" stroke-linecap="round"/></svg>')
