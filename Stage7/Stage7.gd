extends Control
const UI=preload("res://KitchenUI.gd")
const P=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
const Data=preload("res://Stage7/Stage7Data.gd")
const Diagram=preload("res://Stage7/Stage7View.gd")
const Compare=preload("res://Stage7/Stage7LayoutCompare.gd")
var language: String="en"
var state: Dictionary={}
var _pause_menu: Control
var _zoom_overlay: Control
var _session_save_suspended: bool=false

func tr_text(en: String, mm: String, jp: String) -> String:
 return {"en":en,"mm":mm,"jp":jp}.get(language,en)
func label(value: String, font_size: int=16, bold: bool=false, color: Color=UI.INK) -> Label:
 var result:=UI.label(value,font_size,bold,color)
 result.set_meta("locale_ignore",true)
 result.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 return result
func _ready() -> void:
 name="Stage7"
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 theme=UI.make_theme()
 if P.resume_stage()!=7:P.open_stage(7,true)
 language=P.get_language()
 if int(P.awareness_state().phase)!=2:Rating.begin(7)
 _build()
func _process(delta: float) -> void:
 if not state.is_empty() and int(state.phase)!=2:Rating.advance(7,delta)

func _build() -> void:
 _zoom_overlay=null
 for child in get_children():
  remove_child(child);child.queue_free()
 state=P.awareness_state()
 if int(state.phase)==0:
  P.awareness_visit(int(state.lesson));state=P.awareness_state()
 if int(state.phase)==2 and P.awareness_passed():
  P.complete(7);Rating.finish(7)
 var page:=UI.page(self,7,tr_text("Kitchen Layout Awareness","မီးဖိုချောင်ပုံစံများ လေ့လာမယ်","キッチンレイアウト学習"),_open_game_menu,_change_language,_retry_all)
 var heading:=HBoxContainer.new();heading.add_theme_constant_override("separation",10);page.add_child(heading)
 var title:=label(tr_text("Stage 7 · Kitchen Layout Awareness","အဆင့် ၇ · မီးဖိုချောင်ပုံစံများ လေ့လာမယ်","ステージ7 · キッチンレイアウトを学ぼう"),21,true)
 title.name="Stage7Title";title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;heading.add_child(title)
 var learn:=UI.button(tr_text("1 · Learn","၁ · လေ့လာမယ်","1 · 学習"),_show_lessons,int(state.phase)==0,0,14)
 learn.name="Stage7LearnTab";heading.add_child(learn)
 var quiz:=UI.button(tr_text("2 · Knowledge check","၂ · ပြန်စစ်မယ်","2 · 確認問題"),_start_quiz,int(state.phase)>0,0,14)
 quiz.name="Stage7QuizTab";quiz.disabled=state.visited.count(true)!=8;heading.add_child(quiz)
 if int(state.phase)==0:_learning(page)
 elif int(state.phase)==1:_quiz(page)
 else:_results(page)
 _footer()

func _card(parent: Node,title: String) -> VBoxContainer:
 var stack:=UI.card_stack(parent,true)
 stack.add_theme_constant_override("separation",8)
 var text:=label(title,17,true);UI.decorate_heading(text);UI.inset_text(text)
 stack.add_child(text)
 return stack
# Awareness focuses on enclosure, wall connections and kitchen layout, not appliance names.
func _layout_insight(index: int) -> String:
 match index:
  0:return tr_text("A full-height rear wall makes this a wall-backed arrangement. Removing that wall opens the kitchen to the adjoining space.","ကျောဘက်တွင် နံရံအပြည့်ရှိလို့ နံရံကပ်ပုံစံ ဖြစ်ပါတယ်။ ထိုနံရံမရှိရင် အနီးရှိနေရာဘက်ကို ပိုပွင့်သွားပါတယ်။","背面全体に壁があるため壁付けの構成になります。その壁がなくなると隣接空間に開放されます。")
  1:return tr_text("Full walls enclose the stove area, while a low partition keeps the sink side visually open.","မီးဖိုဘက်ကို နံရံအပြည့်က ကာထားပြီး ရေဆေးကန်ဘက် နံရံအနိမ့်ကြောင့် အပေါ်ပိုင်း မြင်ကွင်းပွင့်နေပါတယ်။","コンロ側は壁で囲まれ、シンク側は腰壁なので上部の視界が開けています。")
  2:return tr_text("A side wall remains beside the stove. The low partition elsewhere gives a more open view than a full-height wall.","မီးဖိုဘေးမှာ နံရံအပြည့်ရှိပြီး ကျန်နေရာမှာ နံရံအနိမ့်ရှိလို့ နံရံအပြည့်ထက် မြင်ကွင်းပိုပွင့်ပါတယ်။","コンロ横には壁が残り、その他は腰壁なので全面が壁の場合より視界が開けます。")
  3:return tr_text("Low partitions surround the counter without enclosing the upper space. The hood is centered over the counter.","ကောင်တာပတ်လည်မှာ နံရံအနိမ့်ရှိလို့ အပေါ်ပိုင်း ပွင့်နေပါတယ်။ အငွေ့စုပ်စက်ကို ကောင်တာအလယ်ဘက်မှာ တပ်ထားပါတယ်။","カウンター周囲は腰壁で、上部空間は開放されています。フードはカウンター中央側に配置されています。")
  4:return tr_text("One counter end connects to a wall: this is a peninsula. If the counter stands clear of every wall with circulation around it, it becomes an island arrangement.","ကောင်တာတစ်ဖက် နံရံနဲ့ဆက်နေလို့ Peninsula ပုံစံဖြစ်ပါတယ်။ နံရံအားလုံးနဲ့ ကင်းပြီး ပတ်လည်သွားလာနိုင်ရင် Island ပုံစံဖြစ်ပါတယ်။","カウンターの片側が壁につながるためペニンシュラ型です。全ての壁から離れ、周囲を通れる配置ならアイランド型になります。")
  5:return tr_text("The counter is independent of the room walls and accessible around all sides. Connecting one end to a wall changes it toward a peninsula arrangement.","ကောင်တာက နံရံနဲ့မဆက်ဘဲ ပတ်လည်သွားလာနိုင်လို့ Island ပုံစံဖြစ်ပါတယ်။ တစ်ဖက်ကို နံရံနဲ့ဆက်လိုက်ရင် Peninsula ပုံစံဘက် ပြောင်းသွားပါတယ်။","カウンターが壁から独立し、四方を通れるためアイランド型です。片側を壁につなぐとペニンシュラ型の構成になります。")
  6:return tr_text("Two opposing counter runs define a parallel layout. Wall presence alone does not determine this type.","မျက်နှာချင်းဆိုင် ကောင်တာနှစ်တန်းရှိလို့ II ပုံစံဖြစ်ပါတယ်။ နံရံရှိခြင်း၊ မရှိခြင်းတစ်ခုတည်းနဲ့ ဒီအမျိုးအစားကို မသတ်မှတ်ပါဘူး။","向かい合う2列のカウンターでⅡ型になります。壁の有無だけでこの型は決まりません。")
  7:return tr_text("Two connected counter runs meet at a right angle to form an L. The counter geometry, rather than wall presence alone, defines the type.","ကောင်တာနှစ်ဖက် ထောင့်မှန်ဆက်နေလို့ L ပုံစံဖြစ်ပါတယ်။ နံရံရှိမရှိထက် ကောင်တာဖွဲ့စည်းပုံက ဒီအမျိုးအစားကို သတ်မှတ်ပါတယ်။","2列のカウンターが直角につながるためL型になります。壁の有無だけでなく、カウンターの形状が型を決めます。")
 return ""

func _learning(parent: VBoxContainer) -> void:
 var index: int=int(state.lesson)
 var workspace:=HBoxContainer.new();workspace.name="AwarenessWorkspace";workspace.size_flags_vertical=Control.SIZE_EXPAND_FILL;workspace.add_theme_constant_override("separation",12);parent.add_child(workspace)
 var sidebar:=PanelContainer.new();sidebar.custom_minimum_size.x=220
 sidebar.add_theme_stylebox_override("panel",UI.box(Color("f8fcff"),Color("a9cce0"),10,8));workspace.add_child(sidebar)
 var side:=VBoxContainer.new();side.add_theme_constant_override("separation",5);sidebar.add_child(side)
 side.add_child(label(tr_text("8 lessons","သင်ခန်းစာ ၈ ခု","8つのレッスン"),18,true))
 var scroll:=ScrollContainer.new();scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;side.add_child(scroll)
 var tabs:=VBoxContainer.new();tabs.name="AwarenessLessons";tabs.size_flags_horizontal=Control.SIZE_EXPAND_FILL;tabs.add_theme_constant_override("separation",5);scroll.add_child(tabs)
 for i in range(8):
  var caption: String="%02d  "%(i+1)+Data.text(Data.LESSONS[i].title,language)+(" ✓" if state.visited[i] else "")
  var button:=UI.button(caption,_visit_lesson.bind(i),i==index,0,15)
  button.name="AwarenessLesson%02d"%(i+1);button.tooltip_text=Data.text(Data.LESSONS[i].title,language)
  button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;button.alignment=HORIZONTAL_ALIGNMENT_LEFT
  button.custom_minimum_size.y=44;button.size_flags_horizontal=Control.SIZE_EXPAND_FILL;tabs.add_child(button)
 var main:=VBoxContainer.new();main.size_flags_horizontal=Control.SIZE_EXPAND_FILL;main.add_theme_constant_override("separation",8);workspace.add_child(main)
 var line:=HBoxContainer.new();line.add_theme_constant_override("separation",10);main.add_child(line)
 var title:=label("%02d · "%[index+1]+Data.text(Data.LESSONS[index].title,language),21,true)
 title.name="AwarenessLessonTitle";title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;line.add_child(title)
 var count:=label(tr_text("Lesson %d of 8","သင်ခန်းစာ %d / ၈","レッスン %d / 8")%[index+1],14,false,UI.MUTED)
 count.autowrap_mode=TextServer.AUTOWRAP_OFF;line.add_child(count)
 main.add_child(label(tr_text("Compare wall placement, openness and counter layout.","နံရံရှိပုံ၊ ပွင့်နေသည့်နေရာနှင့် ကောင်တာပုံစံကို နှိုင်းယှဉ်ပါ။","壁の位置・開放性・カウンター配置を比較しましょう。"),15,false,UI.MUTED))
 var split:=HBoxContainer.new();split.name="AwarenessVisuals";split.size_flags_vertical=Control.SIZE_EXPAND_FILL;split.add_theme_constant_override("separation",10);main.add_child(split)
 var photo_card:=_card(split,tr_text("Installation example","တပ်ဆင်ပုံ ဥပမာ","設置例"))
 photo_card.get_parent().name="AwarenessPhotoCard"
 photo_card.get_parent().size_flags_stretch_ratio=1.35
 var original: Texture2D=Diagram.texture(Data.LESSONS[index].photo)
 var crop: Array=Data.LESSONS[index].crop
 var atlas:=AtlasTexture.new();atlas.atlas=original
 atlas.region=Rect2(original.get_width()*float(crop[0]),original.get_height()*float(crop[1]),original.get_width()*(1-float(crop[0])-float(crop[2])),original.get_height()*(1-float(crop[1])-float(crop[3])))
 atlas.filter_clip=true
 var photo:=TextureRect.new();photo.name="AwarenessOriginalPhoto";photo.texture=atlas
 photo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;photo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 photo.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 photo.size_flags_vertical=Control.SIZE_EXPAND_FILL;photo.custom_minimum_size=Vector2(240,170);photo_card.add_child(photo)
 var plan_card:=_card(split,tr_text("Plan view","အပေါ်စီးပုံ","平面図"));plan_card.get_parent().name="AwarenessPlanCard"
 var drawing:=Diagram.new();drawing.name="AwarenessOriginalPlan";drawing.lesson=index;drawing.language=language
 drawing.custom_minimum_size=Vector2(240,170);drawing.size_flags_vertical=Control.SIZE_EXPAND_FILL;plan_card.add_child(drawing)
 var note:=PanelContainer.new();note.add_theme_stylebox_override("panel",UI.box(Color("fff8e5"),Color("d9c88c"),10,9));main.add_child(note)
 var stack:=VBoxContainer.new();stack.add_theme_constant_override("separation",4);note.add_child(stack)
 var key:=label(tr_text("Key point","သတိပြုလေ့လာရန်","注目するポイント"),16,true);stack.add_child(key)
 var body:=label(Data.text(Data.LESSONS[index].note,language),15)
 body.name="AwarenessLessonNote";stack.add_child(body)
 var detail:=label(_layout_insight(index),15,true,UI.TEAL)
 detail.name="AwarenessFeatureDetail";detail.hide();stack.add_child(detail)
 var explore:=UI.button(tr_text("① Why this layout?","① ဘာကြောင့် ဒီပုံစံဖြစ်တာလဲ","① この配置になる理由"),Callable(),true,0,15)
 explore.name="AwarenessPhotoHotspot";photo_card.add_child(explore)
 var reveal:=func():
  detail.show()
  drawing.feature_highlighted=true
  drawing.queue_redraw()
  explore.text=tr_text("① Layout explained ✓","① ပုံစံဖြစ်ရသည့်အကြောင်း ✓","① 配置の理由を表示 ✓")
 explore.pressed.connect(reveal)
 drawing.open_requested.connect(reveal)
 # The original photo remains unchanged; its overlay is a general explore affordance,
 # not a guessed coordinate for a particular wall or appliance.
 photo.mouse_filter=Control.MOUSE_FILTER_STOP
 photo.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 var hotspot:=Button.new();hotspot.name="AwarenessImageHotspot";hotspot.text="①";hotspot.tooltip_text=explore.text
 UI.style_button(hotspot,true,18);hotspot.custom_minimum_size=Vector2(44,38)
 photo.add_child(hotspot);hotspot.position=Vector2(12,12);hotspot.pressed.connect(reveal)
 photo.gui_input.connect(func(event: InputEvent):
  if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
   reveal.call()
  elif event is InputEventScreenTouch and event.pressed:
   reveal.call()
 )
 var compare_button:=UI.button(tr_text("Compare wall / layout","နံရံနှင့် ပုံစံ နှိုင်းယှဉ်မယ်","壁と配置を比較"),_open_layout_compare.bind(index),false,0,15)
 compare_button.name="AwarenessCompareButton";plan_card.add_child(compare_button)

func _open_layout_compare(index: int) -> void:
 if is_instance_valid(_zoom_overlay):return
 var overlay:=Control.new();overlay.name="AwarenessCompareOverlay";overlay.z_index=100;add_child(overlay);overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);_zoom_overlay=overlay
 var shade:=ColorRect.new();shade.color=Color(0.03,0.10,0.17,0.64);overlay.add_child(shade);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var margin:=MarginContainer.new();overlay.add_child(margin);margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for side in ["left","right"]:margin.add_theme_constant_override("margin_"+side,45)
 for side in ["top","bottom"]:margin.add_theme_constant_override("margin_"+side,32)
 var card:=PanelContainer.new();card.add_theme_stylebox_override("panel",UI.box(Color("f8fcff"),UI.EDGE,12,16));margin.add_child(card)
 var stack:=VBoxContainer.new();stack.add_theme_constant_override("separation",10);card.add_child(stack)
 var heading:=HBoxContainer.new();stack.add_child(heading)
 var title:=label(tr_text("Compare kitchen layouts","မီးဖိုချောင်ပုံစံ နှိုင်းယှဉ်ခြင်း","キッチン配置の比較"),22,true);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;heading.add_child(title)
 heading.add_child(UI.button(tr_text("Close","ပိတ်မယ်","閉じる"),overlay.queue_free,false,90,15))
 stack.add_child(label(tr_text("Concept diagram · not a construction plan","နားလည်ရန် နမူနာပုံ · ဆောက်လုပ်ရေးပုံမဟုတ်ပါ","学習用模式図・施工図ではありません"),14,false,UI.MUTED))
 var view:=Compare.new();view.name="AwarenessCompareDiagram";view.lesson=index;view.size_flags_vertical=Control.SIZE_EXPAND_FILL;view.custom_minimum_size.y=180;stack.add_child(view)
 var status:=label("",18,true,UI.INK);status.name="AwarenessCompareStatus";stack.add_child(status)
 var controls:=HBoxContainer.new();stack.add_child(controls)
 var original:=UI.button(tr_text("Original concept","မူလပုံစံ","元の構成"),Callable(),false,0,15);original.name="AwarenessCompareOriginal";original.size_flags_horizontal=Control.SIZE_EXPAND_FILL;controls.add_child(original)
 var alternate:=UI.button(tr_text("Change wall / connection","နံရံ / ဆက်သွယ်ပုံ ပြောင်းမယ်","壁・接続を変更"),Callable(),true,0,15);alternate.name="AwarenessCompareAlternate";alternate.size_flags_horizontal=Control.SIZE_EXPAND_FILL;controls.add_child(alternate)
 var update:=func(value: bool):
  view.set_alternate(value)
  if index in [4,5]:
   var connected: bool=(index==4)!=value
   status.text=tr_text("Peninsula · one end connected","Peninsula · တစ်ဖက်နံရံနှင့်ဆက်","ペニンシュラ・片側が壁に接続") if connected else tr_text("Island · open circulation on all sides","Island · ပတ်လည်သွားလာနိုင်","アイランド・四方を通行可能")
  elif index in [6,7]:
   status.text=Data.text(Data.LESSONS[index].title,language)+" · "+tr_text("counter geometry unchanged","ကောင်တာပုံစံ မပြောင်းပါ","カウンター形状は同じ")
  else:
   status.text=tr_text("Partitions removed · more open space","အကာနံရံဖယ်ထား၍ နေရာပိုပွင့်သည်","間仕切りなし・より開放的") if value else Data.text(Data.LESSONS[index].title,language)
 original.pressed.connect(update.bind(false));alternate.pressed.connect(update.bind(true));update.call(false)
 stack.add_child(label(tr_text("Dark solid = full wall · light dashed = low partition · arrows = open direction","အပြာရင့် = နံရံအပြည့် · အပြာဖျော့ပြတ်လိုင်း = နံရံအနိမ့် · မြား = ပွင့်နေသည့်ဘက်","濃色実線＝壁・淡色破線＝腰壁・矢印＝開放方向"),14,false,UI.MUTED))
 stack.add_child(label(_layout_insight(index),16,true))


func _quiz(parent: VBoxContainer) -> void:
 var index: int=int(state.question)
 var row:=HBoxContainer.new();parent.add_child(row)
 var title:=label(tr_text("Question %d of 3","မေးခွန်း %d / ၃","問題 %d / 3")%[index+1],21,true);title.name="Stage7QuestionCount";title.autowrap_mode=TextServer.AUTOWRAP_OFF;row.add_child(title)
 var source:=label(tr_text("New drawing" if index<2 else "Original Reference Plan","Drawing အသစ်" if index<2 else "မူရင်း Reference Plan","新しい図面" if index<2 else "元の参考図面"),14,false,UI.MUTED)
 source.size_flags_horizontal=Control.SIZE_EXPAND_FILL;source.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT;row.add_child(source)
 var question:=label(tr_text("Which kitchen layout is shown in this drawing?","ဒီ drawing မှာ ပြထားတဲ့ မီးဖိုချောင်က ဘယ်အမျိုးအစားလဲ။","この図面に示されたキッチンは、どのレイアウトですか？"),20,true)
 question.name="Stage7QuestionText";parent.add_child(question)
 var split:=HBoxContainer.new();split.name="Stage7QuizColumns";split.size_flags_vertical=Control.SIZE_EXPAND_FILL;split.add_theme_constant_override("separation",16);parent.add_child(split)
 var image_card:=_card(split,tr_text("Drawing","Drawing ပုံ","図面"));image_card.get_parent().name="Stage7QuestionCard"
 var drawing:=Diagram.new();drawing.name="Stage7QuizDrawing";drawing.question=index;drawing.language=language
 drawing.custom_minimum_size=Vector2(280,210);drawing.size_flags_vertical=Control.SIZE_EXPAND_FILL;drawing.open_requested.connect(_open_zoom.bind(index));image_card.add_child(drawing)
 var enlarge:=UI.button(tr_text("Enlarge drawing","ပုံကို အကြီးချဲ့ကြည့်မယ်","図面を拡大"),_open_zoom.bind(index),false,0,14);enlarge.name="Stage7EnlargeDrawing";image_card.add_child(enlarge)
 var choices:=VBoxContainer.new();choices.size_flags_horizontal=Control.SIZE_EXPAND_FILL;choices.add_theme_constant_override("separation",12);split.add_child(choices)
 var spacer:=Control.new();spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL;choices.add_child(spacer)
 for i in range(4):
  var type_index: int=Data.QUIZ_OPTIONS[index][i]
  var selected: bool=int(state.answers[index])==type_index
  var text: String=char(65+i)+" · "+Data.text(Data.TYPES[type_index],language)
  var choice:=UI.button(text,_answer.bind(type_index),selected,0,18)
  choice.name="Stage7Answer%d"%i;choice.set_meta("type_index",type_index);choice.set_meta("selected",selected)
  choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL;choice.custom_minimum_size.y=62
  if int(state.answers[index])>=0:
   choice.disabled=true
   choice.add_theme_stylebox_override("disabled",UI.box(UI.TEAL if selected else UI.INPUT,UI.TEAL if selected else UI.EDGE,12,10))
   choice.add_theme_color_override("font_disabled_color",Color.WHITE if selected else UI.INK)
  choices.add_child(choice)
 var saved:=label(tr_text("Answer saved. Results appear after all 3 questions." if int(state.answers[index])>=0 else "Select one answer. Results appear at the end.","အဖြေမှတ်ထားပြီးပါပြီ။ ၃ ခုလုံးဖြေပြီးမှ result ပြပါမယ်။" if int(state.answers[index])>=0 else "အဖြေတစ်ခု ရွေးပါ။ နောက်ဆုံးမှ result ပြပါမယ်။","回答を保存しました。3問すべての回答後に結果を表示します。" if int(state.answers[index])>=0 else "答えを1つ選んでください。結果は最後に表示します。"),14,false,UI.MUTED)
 saved.name="Stage7SavedAnswerHint";choices.add_child(saved)
 var end_spacer:=Control.new();end_spacer.size_flags_vertical=Control.SIZE_EXPAND_FILL;choices.add_child(end_spacer)

func _results(parent: VBoxContainer) -> void:
 var passed: bool=P.awareness_passed()
 var correct: int=0
 for i in range(3):
  if int(state.answers[i])==int(Data.CORRECT[i]):correct+=1
 var title:=label(tr_text("Stage 7 complete!" if passed else "Review your answers","အဆင့် ၇ အောင်မြင်ပါပြီ။" if passed else "အဖြေများကို ပြန်ကြည့်မယ်","ステージ7クリア！" if passed else "回答を確認しよう"),25,true,Color("167044") if passed else UI.INK)
 title.name="Stage7ResultTitle";parent.add_child(title)
 var score:=label(tr_text("%d / 3 correct","%d / ၃ ခု မှန်ကန်ပါတယ်။","3問中 %d 問正解")%correct,19,true)
 score.name="Stage7ResultScore";parent.add_child(score)
 if not passed:parent.add_child(label(tr_text("Answer all 3 correctly to complete Stage 7. Retry only the incorrect questions.","အဆင့် ၇ အောင်ရန် ၃ ခုလုံး မှန်ရပါမယ်။ မှားခဲ့တဲ့မေးခွန်းကိုပဲ ပြန်ဖြေနိုင်ပါတယ်။","3問すべて正解するとクリアです。間違えた問題だけやり直せます。"),15))
 var scroll:=ScrollContainer.new();scroll.name="Stage7ResultReview";scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;parent.add_child(scroll)
 var rows:=VBoxContainer.new();rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL;rows.add_theme_constant_override("separation",10);scroll.add_child(rows)
 for i in range(3):
  var valid: bool=int(state.answers[i])==int(Data.CORRECT[i]);var ink:=Color("167044") if valid else Color("a92d46")
  var card:=PanelContainer.new();card.name="Stage7QuestionResult%d"%i;card.set_meta("correct",valid)
  card.add_theme_stylebox_override("panel",UI.box(Color("e8f7ef") if valid else Color("fff0f3"),ink,12,12));rows.add_child(card)
  var stack:=VBoxContainer.new();stack.add_theme_constant_override("separation",5);card.add_child(stack)
  stack.add_child(label(("✓ " if valid else "× ")+tr_text("Question %d","မေးခွန်း %d","問題 %d")%[i+1],17,true,ink))
  var selected: String=Data.text(Data.TYPES[int(state.answers[i])],language)
  var correct_name: String=Data.text(Data.TYPES[int(Data.CORRECT[i])],language)
  stack.add_child(label(tr_text("Your answer: ","သင်ရွေးခဲ့သည့်အဖြေ — ","あなたの回答：")+selected,15))
  if not valid:stack.add_child(label(tr_text("Correct answer: ","အဖြေမှန် — ","正解：")+correct_name,15,true))
  stack.add_child(label(Data.text(Data.EXPLANATIONS[i],language),15))
 var levels:=UI.button(tr_text("View levels","အဆင့်များကို ကြည့်မယ်","ステージ選択へ"),_go_levels,false,0,15);levels.name="Stage7ViewLevels";parent.add_child(levels)

func _footer() -> void:
 var old=find_child("GameFooterInstruction",true,false)
 if old==null:return
 var panel: Node=old.get_parent();panel.remove_child(old);old.queue_free()
 var row:=HBoxContainer.new();row.add_theme_constant_override("separation",12);panel.add_child(row)
 var back:=UI.button(tr_text("← Back","← နောက်သို့","← 戻る"),_back,false,110,14);back.name="Stage7Back";row.add_child(back)
 back.disabled=int(state.phase)==0 and int(state.lesson)==0
 var bar:=ProgressBar.new();bar.name="Stage7Progress";bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL;bar.size_flags_vertical=Control.SIZE_SHRINK_CENTER;bar.custom_minimum_size.y=8
 bar.show_percentage=false;bar.max_value=8 if int(state.phase)==0 else 3
 bar.value=state.visited.count(true) if int(state.phase)==0 else 3-state.answers.count(-1)
 bar.add_theme_stylebox_override("background",UI.box(Color("c3dce9"),Color.TRANSPARENT,4,0));bar.add_theme_stylebox_override("fill",UI.box(UI.TEAL,Color.TRANSPARENT,4,0));row.add_child(bar)
 var status: String=tr_text("%d / 8 explored","%d / ၈ ခု လေ့လာပြီး","8件中 %d 件学習済み")%state.visited.count(true) if int(state.phase)==0 else tr_text("%d / 3 answered","%d / ၃ ခု ဖြေပြီး","3問中 %d 問回答済み")%(3-state.answers.count(-1))
 var status_label:=label(status,14);status_label.autowrap_mode=TextServer.AUTOWRAP_OFF;row.add_child(status_label)
 var caption: String
 if int(state.phase)==0:
  caption=tr_text("Next lesson →","နောက်တစ်ခု →","次のレッスン →") if int(state.lesson)<7 else tr_text("Start quiz →","မေးခွန်း ဖြေမယ် →","確認問題へ →")
 elif int(state.phase)==1:
  caption=tr_text("Next question →","နောက်မေးခွန်း →","次の問題 →") if int(state.question)<2 else tr_text("Submit answers","အဖြေများ စစ်မယ်","回答を送信")
 else:caption=tr_text("Finish learning","လေ့လာမှု ပြီးဆုံးမယ်","学習を終了") if P.awareness_passed() else tr_text("Retry incorrect questions","မှားခဲ့တာ ပြန်ဖြေမယ်","間違えた問題をやり直す")
 var next:=UI.button(caption,_next,true,0,15);next.name="Stage7Next";row.add_child(next)
 if int(state.phase)==0 and int(state.lesson)==7:next.disabled=state.visited.count(true)<8
 elif int(state.phase)==1:next.disabled=int(state.answers[int(state.question)])<0

func _visit_lesson(index: int) -> void:
 P.awareness_visit(index);_build()
func _show_lessons() -> void:
 P.awareness_show_lessons();_build()
func _start_quiz() -> void:
 if P.awareness_begin_quiz():_build()
func _answer(type_index: int) -> void:
 if P.awareness_answer(int(state.question),type_index):_build()
func _back() -> void:
 if int(state.phase)==0:_visit_lesson(maxi(0,int(state.lesson)-1))
 elif int(state.phase)==1 and int(state.question)>0:
  P.awareness_set_question(int(state.question)-1);_build()
 else:_show_lessons()
func _next() -> void:
 if int(state.phase)==0:
  if int(state.lesson)<7:_visit_lesson(int(state.lesson)+1)
  else:_start_quiz()
 elif int(state.phase)==1:
  if int(state.answers[int(state.question)])<0:return
  if int(state.question)<2:
   P.awareness_set_question(int(state.question)+1);_build()
  elif P.awareness_submit():_build()
 elif P.awareness_passed():_go_levels()
 elif P.awareness_retry_incorrect():_build()
func _retry_all() -> void:
 P.open_stage(7);_build()
func _change_language(lang: String) -> void:
 language=lang;P.set_language(lang);_build()
func _go_levels() -> void:
 P.show_levels_on_open=true;get_tree().change_scene_to_file("res://GameMenu.tscn")

func _open_zoom(index: int) -> void:
 if is_instance_valid(_zoom_overlay):return
 var overlay:=Control.new();overlay.name="Stage7DrawingOverlay";overlay.z_index=100;add_child(overlay);overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);_zoom_overlay=overlay
 var shade:=ColorRect.new();shade.color=Color(0.03,0.10,0.17,0.64);overlay.add_child(shade);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var margin:=MarginContainer.new();overlay.add_child(margin);margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for side in ["left","right"]:margin.add_theme_constant_override("margin_"+side,35)
 for side in ["top","bottom"]:margin.add_theme_constant_override("margin_"+side,25)
 var card:=PanelContainer.new();card.add_theme_stylebox_override("panel",UI.box(UI.PANEL,UI.EDGE,16,12));margin.add_child(card)
 var stack:=VBoxContainer.new();card.add_child(stack)
 var tools:=HBoxContainer.new();stack.add_child(tools)
 var title:=label(tr_text("Reference Plan" if index==2 else "Drawing","မူရင်း Reference Plan" if index==2 else "Drawing ပုံ","参考図面" if index==2 else "図面"),19,true);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;tools.add_child(title)
 var view:=Diagram.new();view.name="Stage7EnlargedDrawing";view.question=index;view.language=language;view.interactive=true;view.size_flags_vertical=Control.SIZE_EXPAND_FILL
 tools.add_child(UI.button("+",view.zoom_by.bind(1.25),false,40,19));tools.add_child(UI.button("−",view.zoom_by.bind(.8),false,40,19))
 tools.add_child(UI.button(tr_text("Reset","မူလအတိုင်း","リセット"),view.reset_view,false,90,14))
 var close:=UI.button(tr_text("Close","ပိတ်မယ်","閉じる"),overlay.queue_free,false,90,14);close.name="Stage7CloseDrawing";tools.add_child(close)
 stack.add_child(view);close.grab_focus()
func _unhandled_key_input(event: InputEvent) -> void:
 if event.is_action_pressed("ui_cancel") and is_instance_valid(_zoom_overlay):
  _zoom_overlay.queue_free();get_viewport().set_input_as_handled()
func _open_game_menu() -> void:
 if is_instance_valid(_pause_menu):return
 Rating.checkpoint(true)
 var menu:=preload("res://GameMenu.tscn").instantiate() as Control
 menu.set("is_pause_overlay",true);menu.set("pause_level",7);menu.process_mode=Node.PROCESS_MODE_ALWAYS
 menu.connect("resume_requested",_resume_from_menu);_pause_menu=menu;add_child(menu);menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);get_tree().paused=true
func _resume_from_menu() -> void:
 get_tree().paused=false
 if is_instance_valid(_pause_menu):_pause_menu.queue_free()
 _pause_menu=null
 if language!=P.get_language():language=P.get_language();_build()
func _save_session() -> void:
 if not _session_save_suspended:Rating.checkpoint(true)
func _suspend_session_save() -> void:
 _session_save_suspended=true
func _exit_tree() -> void:
 _save_session()
