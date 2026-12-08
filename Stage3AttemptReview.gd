extends Control
signal retry_requested
signal levels_requested
const UI=preload("res://KitchenUI.gd")
const P=preload("res://GameProgress.gd")
const Parts=preload("res://Stage3Assets/Model/JapaneseParts.gd")
const OPTIONS=[['I型','L型','対面','II型','アイランド'],['フルフラット','耐力壁','フロート','ラウンドアクセス']]
func tr_text(en: String,mm: String,jp: String) -> String:
 return {"en":en,"mm":mm,"jp":jp}[P.get_language()]
func _ready() -> void:
 name="Stage3AttemptReview"
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 theme=UI.make_theme()
 var margin:=MarginContainer.new();add_child(margin);margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for side in ["left","right"]:margin.add_theme_constant_override("margin_"+side,80)
 for side in ["top","bottom"]:margin.add_theme_constant_override("margin_"+side,20)
 var scroll:=ScrollContainer.new();scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;margin.add_child(scroll)
 var center:=CenterContainer.new();center.size_flags_horizontal=Control.SIZE_EXPAND_FILL;center.size_flags_vertical=Control.SIZE_EXPAND_FILL;scroll.add_child(center)
 var card:=PanelContainer.new();card.name="Stage3ReviewCard";card.custom_minimum_size.x=760
 card.add_theme_stylebox_override("panel",UI.box(UI.PANEL,UI.EDGE,20,22));center.add_child(card)
 var stack:=VBoxContainer.new();stack.add_theme_constant_override("separation",15);card.add_child(stack)
 var title:=UI.label(tr_text("Stage 3 is not passed yet","အဆင့် ၃ မအောင်သေးပါ","ステージ3は未クリアです"),26,true)
 title.name="Stage3ReviewTitle";stack.add_child(title)
 stack.add_child(UI.label(tr_text("Pass all three sections to continue to Stage 4.","အဆင့် ၄ သို့ ဆက်သွားရန် အပိုင်းသုံးခုလုံး မှန်ကန်ရပါမည်။","3つの項目すべてに合格すると、ステージ4へ進めます。"),16))
 var status:=P.kitchen_section_status();var choices:=P.kitchen_choices()
 var titles=[tr_text("Kitchen type","မီးဖိုချောင်ပုံစံ","キッチンタイプ"),tr_text("Layout detail","ပုံစံအသေးစိတ်","レイアウト詳細"),tr_text("Components","အစိတ်အပိုင်းများ","部材の名前")]
 for i in range(3):
  var row:=PanelContainer.new();row.name="SectionResult%d"%i;row.set_meta("passed",status[i])
  var color: Color=Color("23754e") if status[i] else Color("b63b50")
  row.add_theme_stylebox_override("panel",UI.box(Color("edf9f1") if status[i] else Color("fff1f3"),color,10,10));stack.add_child(row)
  var column:=VBoxContainer.new();column.add_theme_constant_override("separation",4);row.add_child(column)
  var caption:=UI.label(("✓ " if status[i] else "× ")+str(i+1)+" · "+titles[i],18,true,color);column.add_child(caption)
  if i<2:
   var selected: String=UI.text(OPTIONS[i][choices[i]]) if choices[i]>=0 else "—"
   var correct: String=UI.text(OPTIONS[i][P.KITCHEN_CORRECT[i]])
   var details:=UI.label(tr_text("Your answer: ","သင်ရွေးခဲ့သည့်အဖြေ — ","あなたの回答：")+selected+("" if status[i] else "  →  "+tr_text("Correct answer: ","အဖြေမှန် — ","正解：")+correct),16)
   details.name="KitchenChoiceResult%d"%i;column.add_child(details)
  else:
   var parts:=P.kitchen_parts()
   var correct_count:=0
   for part in range(Parts.COUNT):
    if Parts.is_correct(part,parts.answers[part]):correct_count+=1
   column.add_child(UI.label("%d / 8"%correct_count,16))
   var grid:=GridContainer.new();grid.columns=2;grid.add_theme_constant_override("h_separation",16);grid.add_theme_constant_override("v_separation",4);column.add_child(grid)
   for part in range(Parts.COUNT):
    var valid: bool=Parts.is_correct(part,parts.answers[part])
    var answer: String=str(parts.answers[part])
    var text: String=("%02d  "%(part+1))+("✓ " if valid else "× ")+answer
    if not valid:text+=" → "+Parts.NAMES[part]
    var detail:=UI.label(text,15,false,Color("23754e") if valid else Color("b63b50"))
    detail.name="ComponentResult%d"%part;detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL;detail.set_meta("locale_ignore",true);grid.add_child(detail)
 var actions:=HBoxContainer.new();actions.add_theme_constant_override("separation",12);stack.add_child(actions)
 var retry:=UI.button(tr_text("Play again","ပြန်ကစားမည်","もう一度プレイ"),func():retry_requested.emit(),true,0,16)
 retry.name="RetryIncorrectSections";retry.size_flags_horizontal=Control.SIZE_EXPAND_FILL;actions.add_child(retry)
 actions.add_child(UI.button(tr_text("Main Menu","ပင်မမီနူး","メインメニュー"),func():levels_requested.emit(),false,160,16))
