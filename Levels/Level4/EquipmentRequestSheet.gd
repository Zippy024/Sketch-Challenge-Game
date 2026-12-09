extends Control
const Catalog=preload("res://Levels/Level4/EquipmentCatalog.gd")
const Request=preload("res://Levels/Level4/EquipmentRequest.gd")
const UI=preload("res://KitchenUI.gd")
const BASE=preload("res://Levels/Level4/Assets/Request/ApprovedBase.png")
# English item names stay embedded in the customer’s Japanese requirements.
const BRIEF={
 0:"毎日使うシンクは丈夫さと質感を大切にしたいので、Stainless steel-High Quality を希望します。奥中央の丸い排水部分と、なめらかな内側の形も確認してください。",
 1:"調理用の水も使いやすくしたいため、水栓は浄水器一体型の AUJ03ZENSQF を選んでください。クロム仕上げで、横に伸びる吐水口と上部のレバーがあるものをお願いします。",
 3:"普段の料理では三つの鍋を使うため、加熱機器には AUJGS32V3V を希望します。横一列のワイド型ではなく、コンパクトに三口を配置したガスタイプにしてください。",
 2:"壁に取り付ける計画なので、AUJE43ZHC1/2/3ML SMART HOOD BLACK をお願いします。細い煙突型やブーツ型ではなく、幅のある黒い本体と薄い水平のひさしを合わせたいです。",
 7:"落ち着いた印象にしたいため、扉の仕上げは BA SERIES (Z) を希望します。木目ではなく、細かな石目のある濃いグレーにして、明るいカウンターと組み合わせてください。",
 5:"扉を開けやすくしたいので、取っ手は ECH を使ってください。直線のレールや角張ったバーではなく、丸い取付部と弓なりの黒い形を希望します。",
 4:"扉の濃い色に対して、カウンターにはやわらかい暖色の OH を合わせたいです。白や冷たいグレー、金属のような銀色にはせず、淡いベージュでまとめてください。",
 6:"部屋全体を温かい雰囲気にしたいので、床は Dark Wood を希望します。白っぽい木や石目ではなく、木目が見える濃い茶色を選んでください。"
}
const ORDER=[0,1,3,2,7,5,4,6]
func text_at(value: String,rect: Rect2,font_size: int,bold: bool=false,color: Color=Color("17354a")) -> Label:
 var label:=Label.new()
 label.set_meta("locale_ignore",true)
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 label.text=value;label.position=rect.position;label.size=rect.size
 label.clip_text=true;label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var face:=UI.font(bold,"jp").duplicate() as FontVariation
 face.spacing_top=-8;face.spacing_bottom=-8
 label.add_theme_font_override("font",face)
 label.add_theme_font_size_override("font_size",font_size)
 label.add_theme_color_override("font_color",color)
 add_child(label);return label
func _ready() -> void:
 set_meta("locale_ignore",true);size=Vector2(1536,1024)
 text_at("キッチンリフォームのご相談 / STAGE 4",Rect2(310,10,960,64),24,true,Color.WHITE)
 text_at("希望する理由と仕様を読み、必要な設備を選んでください。",Rect2(310,69,960,30),20,false,Color.WHITE)
 text_at("次の希望に合わせて、キッチンを計画していただけますか。",Rect2(30,114,1470,64),24,true)
 text_at("似た製品もありますので、素材・形・取付方法まで確認をお願いします。",Rect2(30,175,1470,30),20)
 for index in range(ORDER.size()):
  var category: int=ORDER[index]
  var origin:=Vector2(24+(index%2)*756,222+floori(index/2.0)*182)
  text_at("%02d  %s"%[index+1,Catalog.CATEGORIES[category].title[2]],Rect2(origin+Vector2(20,10),Vector2(690,36)),24,true,Color("0759a0"))
  var description:=text_at(BRIEF[category],Rect2(origin+Vector2(20,53),Vector2(690,112)),21)
  description.name="RequestRequirement_%d"%category
 text_at("全体の組み合わせを確認してから、プランを提出してください。",Rect2(30,967,1470,38),21,true)
func _draw() -> void:
 draw_rect(Rect2(0,0,1536,1024),Color("f6fafd"))
 draw_texture_rect_region(BASE,Rect2(0,0,1536,110),Rect2(0,0,1536,110))
 draw_rect(Rect2(302,13,980,86),Color("414548"))
 for index in range(ORDER.size()):
  var rect:=Rect2(Vector2(24+(index%2)*756,222+floori(index/2.0)*182),Vector2(732,172))
  draw_style_box(UI.box(Color.WHITE,Color("b6d4e5"),12,0),rect)
