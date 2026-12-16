extends RefCounted
# Values retain the mission's original IDs; labels and images follow the recorded configurator.
const ROOT="res://Levels/Level6/Assets/VideoOptions/"
static func field_visible(_key:String,_values:Dictionary) -> bool:
 # Keep the full form visible from first open; selection only changes its options.
 return true

static func texture_for(stem:String,key:String,value:int,values:Dictionary) -> Texture2D:
 var source_path:String="res://Levels/Level6/Assets/SourceOptions/"+stem+".jpeg"
 if ResourceLoader.exists(source_path):return load(source_path)
 if key=="heating":return preload("res://Levels/Level4/EquipmentPreview.gd").product_texture(3,0 if value==0 else 5)
 if key=="width":return preload("res://Levels/Level4/EquipmentPreview.gd").product_texture(3,(7 if value==2 else 5) if int(values.get("heating",0))==1 else 0)
 if stem=="unit-low":return load(ROOT+"unit-0.png")
 return load(ROOT+stem+".png")
static func details(layout:int) -> Array:
 match layout:
  1:return [[0,"Wall Units","details-layout-1-0"],[4,"Floor Only","details-layout-1-1"],[5,"Wall Units Only","details-layout-1-2"]]
  2:return [[6,"Full Flat","details-layout-2-0"],[7,"End Wall","details-layout-2-1"],[8,"Float","details-layout-2-2"]]
  3:return [[9,"Sink-side Facing","details-layout-3-0"],[10,"Wall-mounted","details-layout-3-1"],[11,"Sink-side Island","details-layout-3-2"]]
  4:return [[6,"Full Flat","details-layout-4-0"],[8,"Float","details-layout-4-1"]]
 return [[0,"Standard","details-0"],[1,"Floor + Hood","details-1"],[2,"Side Hood","details-2"],[3,"Center Hood","details-3"],[4,"Floor Only","details-4"],[5,"Wall Units Only","details-5"]]
# Package tiers and rear-storage plans are distinct source branches.
static func plans(values:Dictionary) -> Array:
 var layout:int=int(values.get("layout",0));var detail:int=int(values.get("details",1))
 if layout==1 or (layout==0 and detail in [2,3,5]) or (layout==2 and detail in [7,8]) or (layout==4 and detail==8):return [[3,"Not applicable",""]]
 if layout==0:return [[1,"Essential","plan-0"],[2,"Simple","plan-1"],[0,"Basic","plan-2"]]
 if layout==3:
  if detail==10:return [[7,"Rear-wall Hood","plan-ii-wall-0"],[8,"Side-wall Hood","plan-ii-wall-1"],[9,"Ceiling Hood","plan-ii-wall-2"]]
  return [[4,"Table Type","plan-ii-island-0" if detail==11 else "plan-ii-0"],[5,"All Storage Type","plan-ii-island-1" if detail==11 else "plan-ii-1"]]
 var prefix:String="plan-island-" if layout==4 else "plan-face-"
 return [[4,"Table Type",prefix+"0"],[6,"Semi-storage Type",prefix+"1"],[5,"All Storage Type",prefix+"2"]]
static func entries(field:Array,values:Dictionary) -> Array:
 if field[0]=="details":return details(int(values.get("layout",0)))
 if field[0]=="plan":return plans(values)
 if field[0]=="sink" and int(values.get("layout",0))==1:
  return [[0,"Left","sink-l-0"],[1,"Right","sink-l-1"]]
 if field[0]=="unit":
  var low:bool=int(values.get("floor",0))==1
  return [[1 if low else 0,"Low Type Stocker" if low else "Door Pattern Stocker","unit-low" if low else "unit-0"]]
 if field[0]=="width":
  var gas:bool=int(values.get("heating",0))==1
  var result:Array=[]
  for id in range(3):
   result.append([id,(["60 cm / W600 Gas","75 cm / W750 Gas","90 cm / Triple Wide Gas"] if gas else ["60 cm / W600 IH","75 cm / W750 IH","90 cm / Triple / Multi-wide IH"])[id],("width-gas-" if gas else "width-ih-")+str(id)])
  return result
 var options:Array=[]
 var allowed:Array=preload("res://Levels/Level6/ConfiguratorRules.gd").choices(str(field[0]),values)
 for i in range(field[2].size()):
  if not allowed.is_empty() and i not in allowed:continue
  options.append([i,field[2][i],"%s-%d"%[field[4],i]])
 return options
static func valid(options:Array,value:int) -> bool:
 for option in options:
  if int(option[0])==value:return true
 return false

static func display_name(value:String,language:String) -> String:
 if language!="jp":return value
 var names:Dictionary={"I-Type":"Ｉ型","L-Type":"Ｌ型","Face-to-face":"対面","II-Type":"Ⅱ型","Island":"アイランド","Standard":"Ｉ型","Wall Units":"Ｌ型（ウォールあり）","Floor + Hood":"Ｉ型（フロア＆フード）","Side Hood":"サイドフード","Center Hood":"センターフード","Floor Only":"フロアのみ","Wall Units Only":"ウォールのみ","Full Flat":"フルフラット","End Wall":"耐力壁","Float":"フロート","Sink-side Facing":"シンク側対面","Wall-mounted":"壁付け","Sink-side Island":"シンク側アイランド","Left":"シンク左勝手","Right":"シンク右勝手","Elect":"IH機器","Gas":"ガス機器","Install":"設置する","Do not install":"設置しない","W600 IH":"Ｗ６００ IH機器","W750 IH":"Ｗ７５０ IH機器","Triple / Multi-wide IH":"トリプル・マルチワイドIH","W600 Gas":"Ｗ６００ ガス機器","W750 Gas":"Ｗ７５０ ガス機器","Triple Wide Gas":"トリプルワイドガス"}
 if value.begins_with("60 cm / ") or value.begins_with("75 cm / ") or value.begins_with("90 cm / "):
  var suffix:String=value.substr(8)
  return value.substr(0,8)+str(names.get(suffix,suffix))
 if names.has(value):return names[value]
 return {"Essential":"エッセンシャル","Simple":"シンプル","Basic":"ベーシック","High Stocker":"ハイストッカータイプ","Front Open Low Dishwasher Type":"フロントオープン食洗用ロータイプ","Door Pattern Stocker":"扉柄ストッカー","Low Type Stocker":"ロータイプストッカー","Table Type":"テーブルタイプ","Semi-storage Type":"セミ収納タイプ","All Storage Type":"オール収納タイプ","Rear-wall Hood":"壁付けフードタイプ","Side-wall Hood":"サイドフードタイプ","Ceiling Hood":"センターフードタイプ"}.get(value,value)
static func instruction_hint(key:String,language:String) -> String:
 var jp:bool=language=="jp"
 if key=="plan":return ""
 if key=="floor":return "依頼書の食洗機の開き方と、下部の収納スペースを確認して選んでください。" if jp else "Look at how the requested dishwasher opens, then compare the base-unit arrangements."
 if key=="unit":return "フロアユニットに合わせて自動で設定されます。" if jp else "Set automatically from the floor unit."
 return ""

static func option_hint(key:String,value:int,language:String) -> String:
 if key!="floor":return ""
 if language=="jp":return "背の高い下部収納引出し" if value==0 else "前開き食洗機＋低い下部収納引出し"
 return "Higher bottom storage drawer" if value==0 else "Front-opening dishwasher + lower bottom storage drawer"

static func field_name(key:String,en:String,language:String) -> String:
 if language!="jp":return en
 return {"layout":"プランレイアウト","details":"プランレイアウト詳細","plan":"プラン種類","depth":"カウンター奥行き","floor":"フロアユニット","unit":"ユニット仕様（自動）","sink":"シンク位置","a":"キッチン間口 A","b":"キッチン間口 B","upper":"ウォール高さ","counter":"カウンター高さ","dishwasher":"食器洗い乾燥機","heating":"加熱機器","width":"加熱機器のサイズ","wall":"室内の天井高さ"}.get(key,en)
