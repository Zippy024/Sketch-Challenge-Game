extends Control
signal language_chosen(language: String)
const Progress=preload("res://GameProgress.gd")
const UI=preload("res://KitchenUI.gd")
const Look=preload("res://CrystalAquaStyle.gd")
const Header=preload("res://ModernHeader.gd")
var _layout: Control
var _selected: String
var _picker: OptionButton
var _continue: Button
var _confirmed: bool=false
const LANGUAGES=["jp","mm","en"]
func put(parent: Node,n: Control,r: Rect2):
 parent.add_child(n);n.position=r.position;n.size=r.size
func _ready() -> void:
 name="LanguageSelectionScreen";set_meta("locale_ignore",true);theme=UI.make_theme();set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var photo=TextureRect.new();photo.texture=preload("res://UIAssets/AquaHome.png");photo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;photo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;photo.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var grade=ShaderMaterial.new();grade.shader=preload("res://UIAssets/loading-blue.gdshader");photo.material=grade;add_child(photo);photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var wash=ColorRect.new();wash.color=Color(0,.62,1,.14);wash.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(wash);wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 _selected=Progress.get_language();_layout=Control.new();_layout.size=Vector2(1440,810);add_child(_layout)
 var logo=UI.logo(380,150);put(_layout,logo,Rect2(530,28,380,150))
 var panel=Panel.new();panel.name="LanguageCard";panel.add_theme_stylebox_override("panel",Look.skin("card",500,326));put(_layout,panel,Rect2(470,274,500,326))
 var heading=Panel.new();heading.add_theme_stylebox_override("panel",Look.skin("blue",472,54));put(panel,heading,Rect2(14,12,472,54))
 var heading_label=Look.label(heading,"Choose your language",Rect2(8,0,456,48),25,true,Color.WHITE);heading_label.text="Choose your language"
 Look.label(panel,"Change this later in Settings.",Rect2(28,88,444,30),15,false,UI.MUTED)
 _picker=OptionButton.new();_picker.name="LanguageDropdown";_picker.alignment=HORIZONTAL_ALIGNMENT_LEFT;_picker.add_theme_font_override("font",UI.font(true,"en"));_picker.add_theme_font_size_override("font_size",17)
 for state in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color","font_focus_color"]:_picker.add_theme_color_override(state,UI.INK)
 for state in ["icon_normal_color","icon_hover_color","icon_pressed_color","icon_hover_pressed_color","icon_focus_color"]:_picker.add_theme_color_override(state,Color.WHITE)
 _picker.add_theme_constant_override("icon_max_width",28);_picker.add_theme_constant_override("h_separation",12);_picker.add_theme_constant_override("modulate_arrow",1)
 for state in ["normal","hover","pressed","disabled"]:
  var skin=UI.box(Color("effaff") if state!="hover" else Color("dff5ff"),Color("79c6e2"),14,0);skin.shadow_size=0;skin.content_margin_left=18;skin.content_margin_right=18;skin.content_margin_top=2;skin.content_margin_bottom=5;_picker.add_theme_stylebox_override(state,skin)
 var focus_skin=UI.box(Color.TRANSPARENT,Color("0082bb"),14,0);focus_skin.set_border_width_all(2);focus_skin.shadow_size=0;_picker.add_theme_stylebox_override("focus",focus_skin)
 for i in range(3):_picker.add_icon_item(Header.flag(LANGUAGES[i]),["日本語","မြန်မာ","English"][i],i)
 _picker.select(LANGUAGES.find(_selected));_picker.item_selected.connect(func(index):_choose(LANGUAGES[index]));put(panel,_picker,Rect2(30,140,440,58))
 var menu=_picker.get_popup();UI.style_language_popup(menu);menu.add_theme_font_override("font",UI.font(false,"en"));menu.add_theme_font_size_override("font_size",17);var list_skin=UI.box(Color("f2fbff"),Color("79c6e2"),12,8);list_skin.shadow_size=3;list_skin.shadow_color=Color(0.03,0.3,0.5,.12);menu.add_theme_stylebox_override("panel",list_skin);menu.add_theme_constant_override("v_separation",6)
 menu.add_theme_icon_override("radio_checked",UI.Gloss.vector('<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16"><path d="M3 8l3 3 7-7" fill="none" stroke="#008fbe" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/></svg>'))
 menu.add_theme_icon_override("radio_unchecked",UI.Gloss.vector('<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16"><path d="M0 0h16v16H0Z" fill="#ffffff" fill-opacity="0"/></svg>'))
 _continue=UI.button("",_confirm,true,0,22);_continue.text="Continue";_continue.name="LanguageContinue";_continue.custom_minimum_size=Vector2.ZERO;put(panel,_continue,Rect2(30,230,440,60));Look.style_button(_continue,"blue");Look.center_content(_continue,null,Color.WHITE)
 resized.connect(_fit);_fit()
func _fit() -> void:
 var factor=minf(size.x/1440.0,size.y/810.0);_layout.scale=Vector2.ONE*factor;_layout.position=((size-Vector2(1440,810)*factor)*.5).round()
func _choose(language: String) -> void:
 _selected=language;_picker.select(LANGUAGES.find(language))
func _confirm() -> void:
 if _confirmed:return
 _confirmed=true;_continue.disabled=true;language_chosen.emit(_selected);queue_free()
