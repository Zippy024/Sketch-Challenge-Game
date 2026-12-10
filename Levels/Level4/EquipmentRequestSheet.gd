extends Control
const Catalog=preload("res://Levels/Level4/EquipmentCatalog.gd")
const Request=preload("res://Levels/Level4/EquipmentRequest.gd")
const Art=preload("res://Levels/Level4/EquipmentPreview.gd")
const Model=preload("res://Levels/Level4/EquipmentKitchenModel.gd")
const UI=preload("res://KitchenUI.gd")
const BASE=preload("res://Levels/Level4/Assets/Request/ApprovedBase.png")
const CANVAS=Vector2i(2400,1440)
const PRODUCTS=[Rect2(1060,208,642,328),Rect2(1722,208,654,328),Rect2(1060,604,642,328),Rect2(1722,604,654,328)]
const FINISHES=[Rect2(24,1064,570,300),Rect2(618,1064,570,300),Rect2(1212,1064,570,300),Rect2(1806,1064,570,300)]
const JP_SINKS=["ステンレス（標準）","ステンレス（高品質）","人工大理石","セラミック（ライト）","セラミック（ホワイト）","複合素材"]
const JP_FLOORS=["ダークウッド","ホワイトウッド","ミディアムウッド","グレーストーンウッド","ライトウッド"]
const EN_TITLES=["Sink","Faucet","Range hood","Cooktop","Counter finish","Handle","Floor finish","Cabinet finish"]
class CheckMark:
 extends Control
 var checked:bool=false
 func _draw() -> void:
  var ink:=Color("007ec8") if checked else Color("718999")
  draw_rect(Rect2(1,1,15,15),ink if checked else Color.WHITE)
  draw_rect(Rect2(1,1,15,15),ink,false,1.5)
  if checked:
   draw_polyline(PackedVector2Array([Vector2(4,8),Vector2(7,12),Vector2(13,5)]),Color.WHITE,2.2,true)

var language:String="en"
func wording(en:String,jp:String) -> String:return jp if language=="jp" else en
func option_name(category:int,index:int) -> String:
 var original:String=Catalog.CATEGORIES[category].options[index][1]
 if category in [2,3]:
  var parts:=original.split(" ",false)
  var code:String=parts[0]
  if parts.size()>1 and parts[1] in ["3H3","3S3"]:code+=" "+parts[1]
  return code
 if language=="jp":
  if category==0:return JP_SINKS[index]
  if category==6:return JP_FLOORS[index]
  if category==7:return original.replace(" SERIES (","シリーズ（").replace(")","）")
 return original
func text_at(value:String,rect:Rect2,font_size:int=20,bold:bool=false,color:Color=Color("17354a")) -> Label:
 var label:=Label.new();label.set_meta("locale_ignore",true);label.text=value
 label.position=rect.position;label.size=rect.size;label.clip_text=true
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 label.add_theme_font_override("font",UI.font(bold,language));label.add_theme_font_size_override("font_size",font_size)
 label.add_theme_color_override("font_color",color);add_child(label);return label
func art_at(category:int,rect:Rect2) -> void:
 var frame:=Control.new();frame.position=rect.position;frame.size=rect.size;frame.clip_contents=true
 add_child(frame)
 var image:=TextureRect.new();image.texture=Art.product_texture(category,0)
 image.name="RequestProduct_%d"%category
 image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 frame.add_child(image)
 image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func choices(category:int,rect:Rect2,finish:bool) -> void:
 var options:Array=Catalog.CATEGORIES[category].options
 var double_column:bool=options.size()>8
 var origin:Vector2=rect.position+Vector2(20,84 if double_column else (16 if finish else 112))
 if finish and not double_column:origin.x+=154
 var width:float=(rect.size.x-40)*.5 if double_column else (rect.size.x-194 if finish else rect.size.x-40)
 var row_height:int=22 if double_column else (29 if finish else 23)
 for index in range(options.size()):
  var row:int=index%8 if double_column else index
  var column:int=index/8 if double_column else 0
  var pos:Vector2=origin+Vector2(column*width,row*row_height)
  var mark:=CheckMark.new();mark.checked=index==Request.variant(category)
  mark.position=pos+Vector2(0,3);mark.size=Vector2(18,18)
  mark.name="RequestCheck_%d_%d"%[category,index];add_child(mark)
  var label:=text_at(option_name(category,index),Rect2(pos+Vector2(26,0),Vector2(width-30,row_height+4)),17 if double_column else 19,false,Color.BLACK)
  label.name="RequestOption_%d_%d"%[category,index]
 var note:=wording("Use the checked option.","チェックされた種類をご使用ください。")
 text_at(note,Rect2(rect.position+Vector2(20,270 if finish else 302),Vector2(rect.size.x-40,24)),16)
func _ready() -> void:
 set_meta("locale_ignore",true);size=Vector2(CANVAS)
 text_at(wording("Kitchen Specification / STAGE 4","キッチン仕様シート / STAGE 4"),Rect2(400,34,1560,52),34,true,Color.WHITE)
 text_at(wording("Requested equipment and finishes","ご希望の設備と仕上げ"),Rect2(400,91,1560,34),21,false,Color.WHITE)
 text_at("REQUEST 01",Rect2(2150,56,210,40),23,true,Color.WHITE)
 var model:=Model.new();model.position=Vector2(24,160);model.size=Vector2(1012,772);add_child(model);model.set_view("3d")
 text_at(wording("Current kitchen / Initial 3D view","現在のキッチン / 3D 初期表示"),Rect2(40,944,990,46),25,true)
 for i in range(4):
  var category:int=Catalog.MENU_ORDER[i];var rect:Rect2=PRODUCTS[i]
  text_at(wording(EN_TITLES[category],Catalog.CATEGORIES[category].title[2]),Rect2(rect.position+Vector2(18,-45),Vector2(rect.size.x-36,42)),27,true,Color.WHITE)
  art_at(category,Rect2(rect.position+Vector2(20,8),Vector2(rect.size.x-40,96)))
  choices(category,rect,false)
 for i in range(4):
  var category:int=Catalog.MENU_ORDER[i+4];var rect:Rect2=FINISHES[i]
  text_at(wording(EN_TITLES[category],Catalog.CATEGORIES[category].title[2]),Rect2(rect.position+Vector2(18,-45),Vector2(rect.size.x-36,42)),25,true,Color.WHITE)
  if Catalog.CATEGORIES[category].options.size()>8:
   art_at(category,Rect2(rect.position+Vector2(20,8),Vector2(rect.size.x-40,64)))
  else:art_at(category,Rect2(rect.position+Vector2(20,40),Vector2(130,130)))
  choices(category,rect,true)
 text_at(wording("Check all eight specifications before selecting your items.","8項目のチェックされた仕様を確認して選んでください。"),Rect2(32,1390,2260,38),22)
func _draw() -> void:
 draw_rect(Rect2(Vector2.ZERO,Vector2(CANVAS)),Color("f7fafc"))
 draw_style_box(UI.box(Color("414548"),Color("414548"),12,0),Rect2(24,16,2352,120))
 draw_texture_rect_region(BASE,Rect2(24,16,340,120),Rect2(0,0,302,110))
 for rect:Rect2 in PRODUCTS+FINISHES:
  draw_style_box(UI.box(Color.WHITE,Color("b5cad8"),12,0),rect)
  draw_rect(Rect2(rect.position-Vector2(0,48),Vector2(rect.size.x,48)),Color("747b7f"))
