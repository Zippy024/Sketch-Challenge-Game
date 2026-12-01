extends Control
signal finished
const UI=preload("res://KitchenUI.gd")
const Look=preload("res://CrystalAquaStyle.gd")
const Aqua=preload("res://AquaStyle.gd")
var _design: Control
var _caption: Label
var _percent: Label
var _logo: TextureRect
var _footer: Panel
var _progress: ProgressBar
var _elapsed: float=0.0
func put(parent: Node,n: Control,r: Rect2):
 parent.add_child(n);n.position=r.position;n.size=r.size
func _ready() -> void:
 name="KitchenLoadingScreen";set_meta("locale_ignore",true);theme=UI.make_theme();set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var photo=TextureRect.new();photo.name="OriginalLoadingKitchen";photo.texture=Aqua.artwork("res://LoadingAssets/AquaBuilder.png",preload("res://LoadingAssets/TealKitchen.webp"));var grade=ShaderMaterial.new();grade.shader=preload("res://UIAssets/loading-blue.gdshader");photo.material=grade;photo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;photo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;add_child(photo);photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var wash=ColorRect.new();wash.color=Color(0,.62,1,.11);wash.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(wash);wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 _design=Control.new();_design.size=Vector2(1440,810);add_child(_design);_logo=UI.logo(420,158);put(_design,_logo,Rect2(510,28,420,158))
 _footer=Panel.new();_footer.add_theme_stylebox_override("panel",Look.skin("loading",660,150));put(_design,_footer,Rect2(390,627,660,150))
 _caption=Look.label(_footer,"Your kitchen is taking shape",Rect2(28,16,604,38),23);_caption.name="LoadingCaption"
 _progress=ProgressBar.new();_progress.name="LoadingProgressBar";_progress.show_percentage=false;_progress.mouse_filter=Control.MOUSE_FILTER_IGNORE;put(_footer,_progress,Rect2(28,68,494,32));Look.style_progress(_progress)
 var badge=Panel.new();badge.add_theme_stylebox_override("panel",Look.skin("blue",84,84,42));put(_footer,badge,Rect2(543,48,84,84))
 _percent=Look.label(badge,"0%",Rect2(2,0,80,78),24,true,Color.WHITE);_percent.name="LoadingPercent"
 for i in range(3):
  var icon=TextureRect.new();icon.texture=UI.icon(["plan","cabinet","cube"][i],22);icon.modulate=UI.TEAL;icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.mouse_filter=Control.MOUSE_FILTER_IGNORE;put(_footer,icon,Rect2(125+i*122,113,22,22));Look.label(_footer,["Plan","Choose","Create"][i],Rect2(155+i*122,110,92,28),13,true,UI.MUTED,false)
 resized.connect(_fit);_fit()
func _fit() -> void:
 var f=minf(size.x/1440.0,size.y/810.0);_design.scale=Vector2.ONE*f;_design.position=((size-Vector2(1440,810)*f)*.5).round()
func _process(delta: float) -> void:
 _elapsed+=delta;var fraction=minf(_elapsed/2.1,1.0);_percent.text="%d%%"%roundi(fraction*100);_progress.value=fraction*100;Look.style_progress(_progress)
 if fraction>=1:set_process(false);finished.emit();queue_free()
