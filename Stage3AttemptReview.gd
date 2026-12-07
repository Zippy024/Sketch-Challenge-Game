extends Control
signal retry_requested
signal levels_requested
const UI=preload("res://KitchenUI.gd")
const P=preload("res://GameProgress.gd")
const OPTIONS=[['I型','L型','対面','II型','アイランド'],['フルフラット','耐力壁','フロート','ラウンドアクセス']]
func tr_text(en: String,mm: String,jp: String) -> String:
 return {"en":en,"mm":mm,"jp":jp}[P.get_language()]
func _ready() -> void:
 name="Stage3AttemptReview"
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 theme=UI.make_theme()
 var margin:=MarginContainer.new();add_child(margin);margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for side in ["left","right"]:margin.add_theme_constant_override("margin_"+side,80)
 for side in ["top","bottom"]:margin.add_theme_constant_override("margin_"+side,50)
 var center:=CenterContainer.new();margin.add_child(center)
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
  var caption:=UI.label(("✓ " if status[i] else "✕ ")+str(i+1)+" · "+titles[i],18,true,color);column.add_child(caption)
  if i<2:
   var selected: String=UI.text(OPTIONS[i][choices[i]]) if choices[i]>=0 else "—"
   var correct: String=UI.text(OPTIONS[i][P.KITCHEN_CORRECT[i]])
   var details:=UI.label(tr_text("Your answer: ","သင်ရွေးခဲ့သည့်အဖြေ — ","あなたの回答：")+selected+("" if status[i] else "  →  "+tr_text("Correct answer: ","အဖြေမှန် — ","正解：")+correct),16)
   details.name="KitchenChoiceResult%d"%i;column.add_child(details)
  else:column.add_child(UI.label("%d / 8"%P.kitchen_parts().solved.count(true),16))
 var next:=UI.button(tr_text("Continue to Stage 4","အဆင့် ၄ သို့ ဆက်သွားမည်","ステージ4へ進む"),func():pass,true,0,17)
 next.name="Stage3BlockedContinue";next.disabled=true;stack.add_child(next)
 var actions:=HBoxContainer.new();actions.add_theme_constant_override("separation",12);stack.add_child(actions)
 var retry:=UI.button(tr_text("Retry incorrect sections","မှားခဲ့သည့်အပိုင်းကို ပြန်ဖြေမည်","間違えた項目をやり直す"),func():retry_requested.emit(),true,0,16)
 retry.name="RetryIncorrectSections";retry.size_flags_horizontal=Control.SIZE_EXPAND_FILL;actions.add_child(retry)
 actions.add_child(UI.button("View Levels",func():levels_requested.emit(),false,160,16))
