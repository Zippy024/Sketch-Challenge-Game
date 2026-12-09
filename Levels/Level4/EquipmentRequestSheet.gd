extends Control
const Catalog=preload("res://Levels/Level4/EquipmentCatalog.gd")
const Request=preload("res://Levels/Level4/EquipmentRequest.gd")
const Preview=preload("res://Levels/Level4/EquipmentPreview.gd")
const Model=preload("res://Levels/Level4/EquipmentKitchenModel.gd")
const UI=preload("res://KitchenUI.gd")
const BASE=preload("res://Levels/Level4/Assets/Request/ApprovedBase.png")
const CANVAS=Vector2i(1536,1280)
const PRODUCTS=[Rect2(734,158,371,340),Rect2(1127,158,391,340),Rect2(734,554,371,340),Rect2(1127,554,391,340)]
const FINISHES=[Rect2(20,958,363,250),Rect2(404,958,359,250),Rect2(778,958,354,250),Rect2(1149,958,369,250)]
const JP={0:"毎日使うため、シンクは %s を使いたいです。",1:"毎日使いやすい水栓には %s を希望します。",2:"壁に取り付けるため、フードは %s にしてください。",3:"普段の料理に使うため、加熱機器は %s を希望します。",7:"落ち着いた印象にしたいので、扉は %s を使いたいです。",5:"開けやすさを考えて、取っ手には %s を使いたいです。",4:"清潔感のある仕上げにしたいので、カウンターは %s を希望します。",6:"木の温かみが好きなので、床は %s にしてください。"}
const EN={0:"For the sink, I would like to use %s.",1:"For the faucet, please use %s.",2:"For the wall-mounted hood, I would like %s.",3:"For the cooktop, please use %s.",7:"For the cabinet fronts, I would like %s.",5:"For the handles, please use %s.",4:"For the worktop finish, I would like %s.",6:"For the flooring, please use %s."}
func text_at(value: String,rect: Rect2,font_size: int,language: String="jp",bold: bool=false,color: Color=Color("17354a")) -> Label:
 var label:=Label.new();label.set_meta("locale_ignore",true)
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;label.text=value
 label.position=rect.position;label.size=rect.size;label.clip_text=true
 label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var face:=UI.font(bold,language).duplicate() as FontVariation
 face.spacing_top=-6;face.spacing_bottom=-6
 label.add_theme_font_override("font",face);label.add_theme_font_size_override("font_size",font_size)
 label.add_theme_color_override("font_color",color);add_child(label);return label
func art_at(category: int,rect: Rect2) -> void:
 var art:=TextureRect.new();art.name="RequestProduct_%d"%category
 art.texture=Preview.product_texture(category,Request.variant(category))
 art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 art.position=rect.position;art.size=rect.size;art.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(art)
func captions(category: int,rect: Rect2,finish: bool=false) -> void:
 var value: String=Catalog.CATEGORIES[category].options[Request.variant(category)][1]
 var jp_rect:=Rect2(rect.position+Vector2(165,12),Vector2(rect.size.x-179,118)) if finish else Rect2(rect.position+Vector2(18,153),Vector2(rect.size.x-36,77))
 var en_rect:=Rect2(rect.position+Vector2(12,135),Vector2(rect.size.x-24,106)) if finish else Rect2(rect.position+Vector2(18,232),Vector2(rect.size.x-36,100))
 text_at(JP[category]%value,jp_rect,16 if finish else 18,"jp").name="RequestJapanese_%d"%category
 text_at(EN[category]%value,en_rect,16 if finish else 17,"en").name="RequestEnglish_%d"%category
func _ready() -> void:
 set_meta("locale_ignore",true);size=Vector2(CANVAS)
 text_at("キッチン仕様シート / STAGE 4",Rect2(310,10,960,64),24,"jp",true,Color.WHITE)
 text_at("ご希望の設備と仕上げ / Requested equipment and finishes",Rect2(310,72,960,33),17,"jp",false,Color.WHITE)
 var model:=Model.new();model.choices.assign(Request.CHOICES)
 model.position=Vector2(16,120);model.size=Vector2(696,730);model.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(model)
 model.set_view("3d");model.yaw=.5;model.pitch=.34;model._update_camera()
 text_at("3D キッチン完成イメージ",Rect2(32,854,660,48),23,"jp",true)
 for i in range(4):
  var category: int=Catalog.MENU_ORDER[i];var rect: Rect2=PRODUCTS[i]
  text_at(Catalog.CATEGORIES[category].title[2],Rect2(rect.position-Vector2(0,40),Vector2(rect.size.x,40)),22,"jp",true,Color.WHITE)
  art_at(category,Rect2(rect.position+Vector2(15,5),Vector2(rect.size.x-30,141)))
  captions(category,rect)
 for i in range(4):
  var category: int=Catalog.MENU_ORDER[i+4];var rect: Rect2=FINISHES[i]
  text_at(Catalog.CATEGORIES[category].title[2],Rect2(rect.position-Vector2(0,40),Vector2(rect.size.x,40)),20,"jp",true,Color.WHITE)
  art_at(category,Rect2(rect.position+Vector2(12,16),Vector2(139,78)))
  captions(category,rect,true)
 text_at("8つの仕様を確認して選んでください。",Rect2(24,1230,720,40),19,"jp")
 text_at("Please select all eight requested items.",Rect2(778,1226,734,48),18,"en")
func _draw() -> void:
 draw_rect(Rect2(Vector2.ZERO,Vector2(CANVAS)),Color("f7fafc"))
 draw_texture_rect_region(BASE,Rect2(0,0,1536,110),Rect2(0,0,1536,110))
 draw_rect(Rect2(302,13,980,86),Color("414548"))
 for rect in PRODUCTS+FINISHES:
  draw_style_box(UI.box(Color.WHITE,Color("b5cad8"),10,0),rect)
  draw_rect(Rect2(rect.position-Vector2(0,40),Vector2(rect.size.x,40)),Color("747b7f"))
