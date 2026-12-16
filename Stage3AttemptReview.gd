extends Control
signal retry_requested
signal home_requested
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
 for side in ["left","right"]:margin.add_theme_constant_override("margin_"+side,40)
 for side in ["top","bottom"]:margin.add_theme_constant_override("margin_"+side,24)
 var card:=PanelContainer.new();card.name="Stage3ReviewCard";margin.add_child(card)
 card.add_theme_stylebox_override("panel",UI.box(UI.PANEL,UI.EDGE,20,20))
 var stack:=VBoxContainer.new();stack.add_theme_constant_override("separation",12);card.add_child(stack)
 var title:=UI.label(tr_text("Stage 4 · Answer review","အဆင့် ၄ · အဖြေစစ်ဆေးချက်","ステージ4・回答結果"),25,true)
 title.text+="   ·   "+P.failure_text(3)
 title.name="Stage3ReviewTitle";stack.add_child(title)
 UI.review_summary(stack,false,UI.label(tr_text("All three sections must be correct to pass.","အပိုင်းသုံးခုလုံး မှန်ကန်မှ အဆင့် ၄ အောင်မြင်ပါမည်။","3つの項目すべて正解するとクリアです。"),16))
 var scroll:=ScrollContainer.new();scroll.name="Stage3ReviewScroll";scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;stack.add_child(scroll)
 var results:=VBoxContainer.new();results.size_flags_horizontal=Control.SIZE_EXPAND_FILL;results.add_theme_constant_override("separation",10);scroll.add_child(results)
 var status:=P.kitchen_section_status();var choices:=P.kitchen_choices();var parts:=P.kitchen_parts()
 var titles=[tr_text("Kitchen type","မီးဖိုချောင်ပုံစံ","キッチンタイプ"),tr_text("Layout detail","ပုံစံအသေးစိတ်","レイアウト詳細"),tr_text("Components","အစိတ်အပိုင်းများ","部材の名前")]
 for i in range(3):
  var column:=_result_panel(results,"SectionResult%d"%i,status[i])
  var heading:=HBoxContainer.new()
  heading.add_theme_constant_override("separation",7)
  column.add_child(heading)
  heading.add_child(UI.verdict_icon(status[i]))
  var section:=UI.label(str(i+1)+" · "+titles[i],18,true,_ink(status[i]))
  section.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  heading.add_child(section)
  if i<2:
   var selected: String=UI.text(OPTIONS[i][choices[i]]) if choices[i]>=0 else "—"
   var correct: String=UI.text(OPTIONS[i][P.KITCHEN_CORRECT[i]])
   var details:=UI.label(_details(selected,correct,status[i]),16)
   details.name="KitchenChoiceResult%d"%i;column.add_child(details)
  else:
   var grid:=GridContainer.new();grid.columns=2;grid.add_theme_constant_override("h_separation",10);grid.add_theme_constant_override("v_separation",8);column.add_child(grid)
   for part in range(Parts.COUNT):
    var correct: bool=Parts.is_correct(part,parts.answers[part])
    var item:=_result_panel(grid,"ComponentResult%d"%part,correct)
    item.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL
    var row:=HBoxContainer.new()
    row.add_theme_constant_override("separation",7)
    item.add_child(row)
    row.add_child(UI.verdict_icon(correct))
    var caption:=UI.label(str(part+1)+" · "+_details(parts.answers[part],Parts.NAMES[part],correct),15,false,_ink(correct))
    caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    row.add_child(caption)
 var actions:=HBoxContainer.new();actions.add_theme_constant_override("separation",12);stack.add_child(actions)
 var retry:=UI.button(tr_text("Replay","ပြန်ကစားမည်","もう一度プレイ"),func():retry_requested.emit(),true,0,17)
 retry.name="Stage3Replay";retry.size_flags_horizontal=Control.SIZE_EXPAND_FILL;actions.add_child(retry)
 var home:=UI.button(tr_text("Main Menu","ပင်မစာမျက်နှာ","メインメニュー"),func():home_requested.emit(),false,0,17)
 home.name="Stage3MainMenu";home.size_flags_horizontal=Control.SIZE_EXPAND_FILL;actions.add_child(home)
func _ink(passed: bool) -> Color:return Color("23754e") if passed else Color("b63b50")
func _result_panel(parent: Control,node_name: String,passed: bool) -> VBoxContainer:
 var row:=PanelContainer.new();row.name=node_name;row.set_meta("passed",passed);parent.add_child(row)
 row.add_theme_stylebox_override("panel",UI.box(Color("edf9f1") if passed else Color("fff1f3"),_ink(passed),10,10))
 var column:=VBoxContainer.new();column.add_theme_constant_override("separation",4);row.add_child(column);return column
func _details(selected: String,correct: String,passed: bool) -> String:
 return tr_text("Your answer: ","သင့်အဖြေ — ","あなたの回答：")+selected+("" if passed else "\n"+tr_text("Correct answer: ","အဖြေမှန် — ","正解：")+correct)
