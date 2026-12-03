extends Control
const Catalog = preload("res://Levels/Level4/EquipmentCatalog.gd")
const Request = preload("res://Levels/Level4/EquipmentRequest.gd")
const Preview = preload("res://Levels/Level4/EquipmentPreview.gd")
const UI = preload("res://KitchenUI.gd")
const Model = preload("res://Levels/Level4/EquipmentKitchenModel.gd")
const BASE = preload("res://Levels/Level4/Assets/Request/ApprovedBase.png")
const PRODUCTS := [Rect2(734,158,371,262),Rect2(1127,158,391,262),Rect2(734,477,371,280),Rect2(1127,477,391,280)]
const FINISHES := [Rect2(20,823,363,135),Rect2(404,823,359,135),Rect2(778,823,354,135),Rect2(1149,823,369,135)]

func text_at(value: String, rect: Rect2, size_px: int, bold: bool = false, white: bool = false) -> Label:
 var label := Label.new()
 label.text=value;label.position=rect.position;label.size=rect.size
 var font := UI.font(bold,"jp").duplicate() as FontVariation
 font.spacing_top=-4;font.spacing_bottom=-4
 label.add_theme_font_override("font",font)
 label.add_theme_font_size_override("font_size",size_px)
 label.add_theme_color_override("font_color",Color.WHITE if white else Color("15232c"))
 label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 label.autowrap_mode=TextServer.AUTOWRAP_OFF
 label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(label)
 return label

func art_at(category: int, rect: Rect2) -> void:
 var art := TextureRect.new()
 art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 art.texture=Preview.product_texture(category,Request.variant(category))
 art.position=rect.position;art.size=rect.size
 art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 art.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(art)

func caption(category: int, position: Vector2, width: float, font_size: int) -> void:
 var lines := str(Catalog.CATEGORIES[category].options[Request.variant(category)][3]).split("\n")
 while font_size>13 and UI.font(true,"jp").get_string_size(lines[0],HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>width:font_size-=1
 var name_label := text_at(lines[0],Rect2(position,Vector2(width,32)),font_size,true)
 name_label.name="RequestName_%d"%category
 var code_label := text_at(lines[1] if lines.size()>1 else "",Rect2(position+Vector2(0,32),Vector2(width,26)),18,true)
 code_label.name="RequestCode_%d"%category

func _ready() -> void:
 set_meta("locale_ignore",true)
 size=Vector2(1536,1024)
 text_at("キッチン仕様シート / STAGE 4",Rect2(310,16,970,43),30,true,true)
 text_at("扉：ダークグレー ｜ カウンター：ミストベージュ ｜ 床：ダークウッド",Rect2(310,64,970,29),20,true,true)
 var model := Model.new()
 model.choices.assign(Request.CHOICES)
 model.position=Vector2(16,120);model.size=Vector2(696,590)
 model.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(model)
 model.set_view("3d");model.yaw=0.5;model.pitch=0.34;model._update_camera()
 var notes := ["ステンレスシンク","浄水器一体 ／ クロム","ガスコンロ ／ 3口","壁付けタイプ ／ ブラック"]
 for i in range(4):
  var category: int=Catalog.MENU_ORDER[i]
  var rect: Rect2=PRODUCTS[i]
  art_at(category,Rect2(rect.position+Vector2(15,4),Vector2(rect.size.x-30,166)))
  caption(category,rect.position+Vector2(18,173),rect.size.x-36,22)
  text_at(notes[i],Rect2(rect.position+Vector2(18,rect.size.y-29),Vector2(rect.size.x-36,25)),16)
 for i in range(4):
  var category: int=Catalog.MENU_ORDER[i+4]
  var rect: Rect2=FINISHES[i]
  art_at(category,Rect2(rect.position+Vector2(10,9),Vector2(139,78)))
  caption(category,rect.position+Vector2(165,9),rect.size.x-177,18)
  text_at(["扉・引き出し・側板共通","バータイプ","ワークトップ仕上げ","木目仕上げ"][i],Rect2(rect.position+Vector2(12,104),Vector2(rect.size.x-24,27)),16)

func _draw() -> void:
 draw_texture_rect(BASE,Rect2(0,0,1536,1024),false)
 draw_rect(Rect2(302,13,980,86),Color("414548"))
 draw_rect(Rect2(16,120,696,590),Color.WHITE)
 for rect in PRODUCTS:draw_rect(rect,Color("fcfcfc"))
 for rect in FINISHES:draw_rect(rect,Color("fcfcfc"))
