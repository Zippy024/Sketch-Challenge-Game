extends Control
const Catalog=preload("res://Levels/Level4/EquipmentCatalog.gd")
const Request=preload("res://Levels/Level4/EquipmentRequest.gd")
const Preview=preload("res://Levels/Level4/EquipmentPreview.gd")
const Model=preload("res://Levels/Level4/EquipmentKitchenModel.gd")
const UI=preload("res://KitchenUI.gd")
const BASE=preload("res://Levels/Level4/Assets/Request/ApprovedBase.png")
const CANVAS=Vector2i(1800,1080)
const PRODUCTS=[Rect2(782,160,487,236),Rect2(1293,160,487,236),Rect2(782,446,487,236),Rect2(1293,446,487,236)]
const FINISHES=[Rect2(20,778,422,212),Rect2(466,778,422,212),Rect2(912,778,422,212),Rect2(1358,778,422,212)]
const JP={0:"毎日使うため、シンクは %s を使いたいです。",1:"毎日使いやすい水栓には %s を希望します。",2:"壁に取り付けるため、フードは %s にしてください。",3:"普段の料理に使うため、加熱機器は %s を希望します。",7:"落ち着いた印象にしたいので、扉は %s を使いたいです。",5:"開けやすさを考えて、取っ手には %s を使いたいです。",4:"清潔感のある仕上げにしたいので、カウンターは %s を希望します。",6:"木の温かみが好きなので、床は %s にしてください。"}
func text_at(value: String,rect: Rect2,font_size: int,language: String="jp",bold: bool=false,color: Color=Color("17354a"),valign: VerticalAlignment=VERTICAL_ALIGNMENT_TOP) -> Label:
 var label:=Label.new();label.set_meta("locale_ignore",true)
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;label.text=value
 label.position=rect.position;label.size=rect.size;label.clip_text=true
 label.vertical_alignment=valign
 label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var face:=UI.font(bold,language).duplicate() as FontVariation
 face.spacing_top=-4;face.spacing_bottom=-4
 label.add_theme_font_override("font",face);label.add_theme_font_size_override("font_size",font_size)
 label.add_theme_color_override("font_color",color);add_child(label);return label
func art_at(category: int,rect: Rect2) -> void:
 var art:=TextureRect.new();art.name="RequestProduct_%d"%category
 art.texture=Preview.product_texture(category,Request.variant(category))
 art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 art.position=rect.position;art.size=rect.size;art.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(art)
func captions(category: int,rect: Rect2,finish: bool=false) -> void:
 var value: String=Catalog.CATEGORIES[category].options[Request.variant(category)][1]
 var jp_rect:=Rect2(rect.position+Vector2(190,28),Vector2(rect.size.x-208,156)) if finish else Rect2(rect.position+Vector2(20,138),Vector2(rect.size.x-40,90))
 text_at(JP[category]%value,jp_rect,19 if finish else 18,"jp",false,Color("17354a"),VERTICAL_ALIGNMENT_CENTER if finish else VERTICAL_ALIGNMENT_TOP).name="RequestJapanese_%d"%category
func _ready() -> void:
 set_meta("locale_ignore",true);size=Vector2(CANVAS)
 text_at("キッチン仕様シート / STAGE 4",Rect2(320,10,1180,60),25,"jp",true,Color.WHITE)
 text_at("ご希望の設備と仕上げ",Rect2(320,70,1180,32),18,"jp",false,Color.WHITE)
 var model:=Model.new();model.choices.assign(Request.CHOICES)
 model.position=Vector2(20,122);model.size=Vector2(740,554);model.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(model)
 model.set_view("3d");model.yaw=.5;model.pitch=.34;model._update_camera()
 text_at("3D キッチン完成イメージ",Rect2(32,680,708,42),23,"jp",true)
 for i in range(4):
  var category: int=Catalog.MENU_ORDER[i];var rect: Rect2=PRODUCTS[i]
  text_at(Catalog.CATEGORIES[category].title[2],Rect2(rect.position+Vector2(14,-40),Vector2(rect.size.x-20,40)),22,"jp",true,Color.WHITE,VERTICAL_ALIGNMENT_CENTER)
  art_at(category,Rect2(rect.position+Vector2(18,8),Vector2(rect.size.x-36,124)))
  captions(category,rect)
 for i in range(4):
  var category: int=Catalog.MENU_ORDER[i+4];var rect: Rect2=FINISHES[i]
  text_at(Catalog.CATEGORIES[category].title[2],Rect2(rect.position+Vector2(14,-38),Vector2(rect.size.x-20,38)),20,"jp",true,Color.WHITE,VERTICAL_ALIGNMENT_CENTER)
  art_at(category,Rect2(rect.position+Vector2(18,36),Vector2(156,118)))
  captions(category,rect,true)
 text_at("8つの仕様を確認して選んでください。",Rect2(24,1014,1000,46),21,"jp")
func _draw() -> void:
 draw_rect(Rect2(Vector2.ZERO,Vector2(CANVAS)),Color("f7fafc"))
 draw_texture_rect_region(BASE,Rect2(0,0,302,110),Rect2(0,0,302,110))
 draw_texture_rect_region(BASE,Rect2(302,0,CANVAS.x-528,110),Rect2(1040,0,200,110))
 draw_texture_rect_region(BASE,Rect2(CANVAS.x-226,0,226,110),Rect2(1310,0,226,110))
 draw_rect(Rect2(302,13,CANVAS.x-528,86),Color("414548"))
 for i in range(PRODUCTS.size()):
  var rect: Rect2=PRODUCTS[i]
  draw_style_box(UI.box(Color.WHITE,Color("b5cad8"),10,0),rect)
  draw_rect(Rect2(rect.position-Vector2(0,40),Vector2(rect.size.x,40)),Color("747b7f"))
 for i in range(FINISHES.size()):
  var rect: Rect2=FINISHES[i]
  draw_style_box(UI.box(Color.WHITE,Color("b5cad8"),10,0),rect)
  draw_rect(Rect2(rect.position-Vector2(0,38),Vector2(rect.size.x,38)),Color("747b7f"))
