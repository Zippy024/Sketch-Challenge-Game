extends Control
const UI=preload("res://KitchenUI.gd")
const P=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
const Data=preload("res://Stage7/Stage7Data.gd")
const Questions=preload("res://Stage7/Stage7Questions.gd")
const Diagram=preload("res://Stage7/Stage7View.gd")
var language: String="en"
var state: Dictionary={}
var _reviewing:=false
var _spoken_key: String=""
var _navigation_parent: VBoxContainer
var _part_heading: HBoxContainer
var _part_title: Label
var _pause_menu: Control
var _show_model:=false
var _zoom_overlay: Control
var _session_save_suspended: bool=false

func tr_text(en: String, mm: String, jp: String) -> String:
 return {"en":en,"mm":mm,"jp":jp}.get(language,en)
func label(value: String, font_size: int=16, bold: bool=false, color: Color=UI.INK) -> Label:
 var result:=UI.label(value,font_size,bold,color)
 # Keep the reference glyph size while removing excess Myanmar line leading.
 # The font's ascent/descent still reserves room for stacked marks.
 if UI.text_locale(value)=="mm":
  var face:=result.get_theme_font("font").duplicate() as FontVariation
  face.spacing_top=-roundi(font_size*.22);face.spacing_bottom=-roundi(font_size*.25)
  result.add_theme_font_override("font",face)
 result.set_meta("locale_ignore",true)
 result.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 return result
func _learning_font(reference_size: float) -> int:
 return roundi(reference_size*clampf(get_viewport_rect().size.x/1672.0,.82,1.15))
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
 UI.refresh_language_theme(self)
 _zoom_overlay=null
 _navigation_parent=null
 for child in get_children():
  remove_child(child);child.queue_free()
 state=P.awareness_state()
 if int(state.phase)!=2:_reviewing=false
 if int(state.phase)==0:
  P.awareness_visit(int(state.lesson));state=P.awareness_state()
 if int(state.phase)==2 and P.awareness_passed() and not _reviewing:
  P.complete(7)
 var page:=UI.page(self,7,tr_text("Kitchen Layout Awareness","မီးဖိုချောင်ပုံစံများ လေ့လာမယ်","キッチンレイアウト学習"),_open_game_menu,_change_language,_retry_all)
 var heading:=HBoxContainer.new();heading.name="Stage7PartHeading";heading.add_theme_constant_override("separation",10);_part_heading=heading
 var title:=label(tr_text("Stage 1 · Kitchen Layout Awareness","အဆင့် ၁ · မီးဖိုချောင်ပုံစံများ လေ့လာမယ်","ステージ1 · キッチンレイアウトを学ぼう"),21,true)
 title.name="Stage7Title";title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;heading.add_child(title);_part_title=title;UI.decorate_heading(title,"plan")
 var quiz:=UI.button(tr_text("2 · Knowledge check","2 · ပြန်စစ်မယ်","2 · 確認問題"),_start_quiz,int(state.phase)>0,0,14)
 quiz.name="Stage7QuizTab";quiz.disabled=state.visited.count(true)!=8;quiz.visible=false;heading.add_child(quiz)
 if int(state.phase)==0:
  title.text=tr_text("Part 1 · Learn about kitchen layouts","Part 1 · မီးဖိုချောင်ပုံစံများ လေ့လာမယ်","パート1 · キッチンの配置を学ぼう")
  title.name="Stage7LearningHeading";title.add_theme_font_size_override("font_size",20)
 if int(state.phase)==0:_learning(page)
 elif int(state.phase)==1:_quiz(page)
 else:
  var results:=UI.card_stack(page,true);UI.frame_card(results,"workspace");results.get_parent().name="Stage7ResultPanel";results.add_child(_part_heading);_navigation_parent=results
  _result_screen(results)
 if int(state.phase)!=2:_footer()
 if int(state.phase)==2 and P.awareness_passed() and not _reviewing:
  var popup:=preload("res://StageCompleteOverlay.gd").new()
  popup.name="Stage7CompleteOverlay"
  popup.stage_index=7
  popup.next_text=tr_text("Review answers","အဖြေများ ကြည့်မည်","回答を確認")
  popup.next_requested.connect(func():
   _reviewing=true
   popup.queue_free()
   find_child("Stage7NextStage",true,false).call_deferred("grab_focus"))
  popup.home_requested.connect(UI.go_home.bind(self))
  popup.retry_requested.connect(_retry_all)
  popup.levels_requested.connect(_go_levels)
  add_child(popup)

func _next_stage() -> void:
 if int(state.phase)!=2 or not P.awareness_passed():return
 var target: int=P.STAGE_IDS[1]
 P.launch_from_level_menu=true
 var error:=get_tree().change_scene_to_file(P.scene_for_stage(target))
 if error==OK:
  P.open_stage(target,true)
 else:
  P.launch_from_level_menu=false

func _clean_box(fill: Color=UI.INPUT) -> StyleBoxFlat:
 var style:=UI.box(fill,Color("b8d3e5"),8,10)
 style.shadow_size=0;style.set_border_width_all(1)
 return style
func _card(parent: Node,title: String) -> VBoxContainer:
 var panel:=PanelContainer.new();panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL;panel.size_flags_vertical=Control.SIZE_EXPAND_FILL
 panel.add_theme_stylebox_override("panel",_clean_box());parent.add_child(panel)
 var stack:=VBoxContainer.new();stack.add_theme_constant_override("separation",8);panel.add_child(stack)
 var text:=label(title,17,true);text.autowrap_mode=TextServer.AUTOWRAP_OFF;UI.decorate_heading(text);UI.inset_text(text);stack.add_child(text)
 return stack
func _lesson_card(parent: Control,caption: String,is_photo: bool) -> VBoxContainer:
 var panel:=PanelContainer.new();panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL;panel.size_flags_vertical=Control.SIZE_EXPAND_FILL
 var skin:=_clean_box(Color.WHITE);skin.set_content_margin_all(7)
 panel.add_theme_stylebox_override("panel",skin);parent.add_child(panel)
 var stack:=VBoxContainer.new();stack.add_theme_constant_override("separation",4);panel.add_child(stack)
 var header:=PanelContainer.new();var header_skin:=UI.box(Color("d6f1ff"),Color.TRANSPARENT,6,0);header_skin.shadow_size=0;header_skin.set_border_width_all(0);header.add_theme_stylebox_override("panel",header_skin);stack.add_child(header)
 var row:=HBoxContainer.new();row.add_theme_constant_override("separation",4);header.add_child(row)
 var icon:=TextureRect.new();icon.custom_minimum_size=Vector2(22,22);icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;icon.size_flags_vertical=Control.SIZE_SHRINK_CENTER
 var artwork: String='<rect x="3" y="5" width="26" height="22" rx="2"/><circle cx="10" cy="12" r="2"/><path d="M4 24L12 16L17 21L23 14L29 21"/>' if is_photo else '<path d="M4 3H23V23H4ZM10 9H29V29H10ZM4 10H23M10 16H29M16 9V29M10 21H29"/>'
 icon.texture=UI.Gloss.icon('<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32"><g fill="none" stroke="#173453" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+artwork+'</g></svg>');row.add_child(icon)
 var heading:=label(caption,_learning_font(21),true);heading.autowrap_mode=TextServer.AUTOWRAP_OFF;heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(heading)
 if is_photo:
  heading.name="KitchenViewTitle"
  var toggle:=UI.button("3D",_toggle_model,false,90,16)
  toggle.name="LessonViewToggle"
  row.add_child(toggle)
  _crisp_navigation(toggle,true)
 else:_wall_legend(row)
 var enlarge:=UI.button("↗",_open_lesson_image.bind(is_photo),false,38,17)
 enlarge.add_theme_font_override("font",UI.font(true,"en"))
 enlarge.name="Stage7EnlargePhoto" if is_photo else "Stage7EnlargePlan"
 enlarge.tooltip_text=tr_text("Enlarge image","ပုံကို အကြီးချဲ့ကြည့်မယ်","画像を拡大")
 row.add_child(enlarge);_crisp_navigation(enlarge,false)
 return stack

func _wall_legend(row: HBoxContainer) -> void:
 var legend:=HBoxContainer.new();legend.name="AwarenessWallLegend";legend.add_theme_constant_override("separation",3);row.add_child(legend)
 var names: Array[String]=[tr_text("Full wall","နံရံအပြည့်","壁"),tr_text("Half wall","ခါးတဝက်နံရံ","腰壁"),"Cookscreen"]
 var colors: Array[Color]=[Color("1677b8"),Color("00977b"),Color("d97a16")]
 for i in range(3):
  var chip:=PanelContainer.new();var skin:=_clean_box(UI.INPUT);skin.set_border_width_all(1);skin.set_content_margin_all(2);chip.add_theme_stylebox_override("panel",skin);chip.size_flags_vertical=Control.SIZE_SHRINK_CENTER;legend.add_child(chip)
  var group:=HBoxContainer.new();group.add_theme_constant_override("separation",2);chip.add_child(group)
  var swatch:=PanelContainer.new();swatch.custom_minimum_size=Vector2(10,10);swatch.size_flags_vertical=Control.SIZE_SHRINK_CENTER
  var sample:=UI.box(Color("97d4ff") if i==0 else (Color("97efc7") if i==1 else colors[i]),colors[i],2,0);sample.shadow_size=0;sample.set_border_width_all(1);swatch.add_theme_stylebox_override("panel",sample);group.add_child(swatch)
  var chip_text:=label(names[i],_learning_font(16),true);chip_text.autowrap_mode=TextServer.AUTOWRAP_OFF;group.add_child(chip_text)


func _learning(parent: VBoxContainer) -> void:
 var index: int=int(state.lesson)
 var workspace:=UI.workspace_split(parent);workspace.name="AwarenessWorkspace"
 var side:=UI.card_stack(workspace,true)
 UI.frame_card(side,"sidebar")
 var sidebar: PanelContainer=side.get_parent() as PanelContainer;sidebar.name="AwarenessSidebar"
 side.add_theme_constant_override("separation",5)
 var contents_heading:=label(tr_text("LESSONS · 8 layouts","သင်ခန်းစာခေါင်းစဉ်များ · ၈ မျိုး","レッスン一覧 · 8種類"),_learning_font(20),true)
 contents_heading.name="Stage7LessonsHeading"
 var banner:=PanelContainer.new()
 var banner_style:=_clean_box(Color("d6f1ff"))
 banner_style.set_border_width_all(0)
 banner_style.set_content_margin_all(10)
 banner.add_theme_stylebox_override("panel",banner_style)
 contents_heading.add_theme_color_override("font_color",UI.INK)
 banner.add_child(contents_heading)
 side.add_child(banner)
 var scroll:=ScrollContainer.new();scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;side.add_child(scroll)
 var tabs:=VBoxContainer.new();tabs.name="AwarenessLessons";tabs.size_flags_horizontal=Control.SIZE_EXPAND_FILL;tabs.add_theme_constant_override("separation",5);scroll.add_child(tabs)
 for i in range(8):
  var active:=i==index
  var indicator:=PanelContainer.new();indicator.name="AwarenessLesson%02d"%(i+1)
  var style:=_clean_box(Color("066ce6") if active else Color.WHITE)
  style.set_content_margin_all(7)
  style.content_margin_right=14
  style.set_border_width_all(2 if active else 1)
  style.border_color=Color("0876c5") if active else Color("b9d6eb")
  indicator.add_theme_stylebox_override("panel",style);indicator.mouse_filter=Control.MOUSE_FILTER_IGNORE
  var row:=HBoxContainer.new();row.add_theme_constant_override("separation",8);indicator.add_child(row)
  var badge:=PanelContainer.new()
  var badge_style:=_clean_box(Color("0755bf") if active else Color("e4f1fb"))
  badge_style.set_border_width_all(0);badge_style.set_content_margin_all(0)
  badge.add_theme_stylebox_override("panel",badge_style)
  badge.custom_minimum_size=Vector2(34,32);badge.size_flags_vertical=Control.SIZE_SHRINK_CENTER
  var number:=label("%02d"%(i+1),15,true,Color.WHITE if active else Color("185688"))
  number.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  badge.add_child(number);row.add_child(badge)
  var caption_label:=label(Data.text(Data.LESSONS[i].title,language),_learning_font(17),active,Color.WHITE if active else UI.INK)
  caption_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  caption_label.name="AwarenessLessonCaption"
  caption_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  caption_label.add_theme_constant_override("line_spacing",1)
  row.add_child(caption_label)
  if state.visited[i] and not active:
   var check:=TextureRect.new()
   check.name="LessonVisited"
   check.texture=UI.Gloss.icon('<svg xmlns="http://www.w3.org/2000/svg" width="72" height="72" viewBox="0 0 24 24"><circle cx="12" cy="12" r="11" fill="#087949"/><path d="M6.5 12l3.7 3.7 7.3-7.5" fill="none" stroke="white" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/></svg>')
   check.custom_minimum_size=Vector2(24,24)
   check.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
   check.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
   check.size_flags_vertical=Control.SIZE_SHRINK_CENTER
   check.mouse_filter=Control.MOUSE_FILTER_IGNORE
   row.add_child(check)
  indicator.custom_minimum_size.y=54;tabs.add_child(indicator)
  if active:scroll.ensure_control_visible.call_deferred(indicator)
 var instruction:=UI.workspace_guidance(tr_text("Compare the actual photo with the plan view. Read and understand the explanation before continuing.","လက်တွေ့ဓာတ်ပုံနဲ့ အပေါ်စီးပုံကို ယှဉ်ကြည့်ပါ။ ရှင်းလင်းချက်များ ဖတ်ပြီး နားလည်ပါမှ နောက်တစ်ခုကို ဆက်ပါ။","実際の写真と平面図を見比べ、説明を読んで理解してから次へ進みましょう。"),_learning_font(18))
 instruction.name="Stage7LearningInstruction"
 var main:=UI.card_stack(workspace,true)
 UI.frame_card(main,"workspace")
 var detail: PanelContainer=main.get_parent() as PanelContainer;detail.name="AwarenessDetailPanel"
 main.add_theme_constant_override("separation",8)
 main.add_child(_part_heading);_navigation_parent=main
 var line:=HBoxContainer.new();line.add_theme_constant_override("separation",10);main.add_child(line)
 # Use a consistent title font and one line for all eight lessons in this language.
 var title_size: int=mini(18,_learning_font(19))
 var title_room: float=maxf(220.0,get_viewport_rect().size.x*2.0/3.0-155.0)
 for entry in Data.LESSONS:
  var candidate: String="08. "+Data.text(entry.title,language)
  title_size=mini(title_size,UI.fitted_caption_size(candidate,UI.font_for_text(candidate,true),title_size,title_room,15))
 # Overlay the eight possible headings in one container. Invisible alternatives
 # participate in minimum-size calculation but never draw or receive input.
 var titles:=MarginContainer.new();titles.name="AwarenessTitleSlot";titles.size_flags_horizontal=Control.SIZE_EXPAND_FILL;line.add_child(titles)
 for lesson_index in range(Data.LESSONS.size()):
  var title:=label("%02d. "%[lesson_index+1]+Data.text(Data.LESSONS[lesson_index].title,language),title_size,true)
  title.autowrap_mode=TextServer.AUTOWRAP_OFF
  if lesson_index==index:title.name="AwarenessLessonTitle"
  else:title.modulate.a=0.0
  titles.add_child(title)
 var count:=label("%d / 8"%[index+1],_learning_font(21),true)
 count.name="AwarenessLessonCount";count.autowrap_mode=TextServer.AUTOWRAP_OFF;line.add_child(count)

 var split:=HBoxContainer.new();split.name="AwarenessVisuals";split.size_flags_vertical=Control.SIZE_EXPAND_FILL;split.add_theme_constant_override("separation",10);main.add_child(split)
 var photo_card:=_lesson_card(split,tr_text("Kitchen photograph","မီးဖိုချောင်ဓာတ်ပုံ","キッチン写真"),true)
 photo_card.get_parent().name="AwarenessPhotoCard"
 photo_card.get_parent().size_flags_stretch_ratio=1.0
 var original: Texture2D=load(Data.LESSONS[index].photo)
 var crop: Array=Data.LESSONS[index].crop
 var atlas:=AtlasTexture.new();atlas.atlas=original
 atlas.region=Rect2(original.get_width()*float(crop[0]),original.get_height()*float(crop[1]),original.get_width()*(1-float(crop[0])-float(crop[2])),original.get_height()*(1-float(crop[1])-float(crop[3])))
 atlas.filter_clip=true
 var photo:=preload("res://Stage7/Stage7Photo.gd").new();photo.name="AwarenessOriginalPhoto";photo.texture=atlas;photo.lesson=index
 photo.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 photo.size_flags_vertical=Control.SIZE_EXPAND_FILL;photo.custom_minimum_size=Vector2(240,180);photo_card.add_child(photo)
 photo.mouse_filter=Control.MOUSE_FILTER_STOP;photo.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 photo.tooltip_text=tr_text("Click to view the full photo","ပုံအပြည့်ကို အကြီးချဲ့ကြည့်ရန် ထောက်ပါ","クリックで写真全体を拡大")
 photo.gui_input.connect(func(event: InputEvent):
  if (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed):_open_lesson_image(true)
 )
 _sync_model()
 var plan_card:=_lesson_card(split,tr_text("Plan view","အပေါ်စီးပုံ","平面図"),false);plan_card.get_parent().name="AwarenessPlanCard"
 var drawing:=Diagram.new();drawing.name="AwarenessOriginalPlan";drawing.lesson=index;drawing.language=language
 drawing.custom_minimum_size=Vector2(240,180);drawing.size_flags_vertical=Control.SIZE_EXPAND_FILL;plan_card.add_child(drawing)
 drawing.open_requested.connect(_open_lesson_image.bind(false))
 # Both panels share the whole available row, instead of shrinking to a centered 4:3 pair.
 # Stage7Photo preserves the full image aspect ratio inside its panel.
 var photo_panel: Control=photo_card.get_parent();var plan_panel: Control=plan_card.get_parent()
 for panel in [photo_panel,plan_panel]:
  panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  panel.size_flags_vertical=Control.SIZE_EXPAND_FILL
  panel.size_flags_stretch_ratio=1.0
 main.add_child(instruction)
 var note:=PanelContainer.new();note.name="AwarenessExplanationCard"
 var note_skin:=_clean_box(Color.WHITE);note_skin.content_margin_top=4;note_skin.content_margin_bottom=4
 note.add_theme_stylebox_override("panel",note_skin);main.add_child(note);main.move_child(note,split.get_index())
 var row:=HBoxContainer.new();row.add_theme_constant_override("separation",10);note.add_child(row)
 var idea:=TextureRect.new();idea.custom_minimum_size=Vector2(28,32);idea.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;idea.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;idea.size_flags_vertical=Control.SIZE_SHRINK_CENTER
 idea.texture=UI.Gloss.icon('<svg xmlns="http://www.w3.org/2000/svg" width="28" height="32" viewBox="0 0 28 32"><path d="M8 20C0 11 7 3 14 3S28 11 20 20L18 24H10Z" fill="#ffe18a" stroke="#d89c15" stroke-width="1.8"/><path d="M10 27H18M11 30H17M11 12L14 16L17 12M14 16V24" fill="none" stroke="#d89c15" stroke-width="1.8"/></svg>');row.add_child(idea)
 # Let Godot's actual wrapped Label layout reserve the longest note's height.
 # All eight labels share one slot, so selecting another lesson cannot change
 # the image row height. No per-label font estimates or resize feedback.
 var notes:=MarginContainer.new();notes.name="AwarenessNoteSlot";notes.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(notes)
 for lesson_index in range(Data.LESSONS.size()):
  var body:=label(Data.text(Data.LESSONS[lesson_index].note,language),_learning_font(18))
  if lesson_index==index:
   body.name="AwarenessLessonNote"
  else:body.modulate.a=0.0
  notes.add_child(body)
func _quiz(parent: VBoxContainer) -> void:
 var position: int=int(state.question)
 var index: int=int(state.order[position])
 var reference: bool=Questions.QUESTIONS[index].get("reference",false)
 var heading: Label=_part_title
 heading.text=tr_text("Part 2 · Questions","Part 2 · မေးခွန်းများ","パート2 · 確認問題")
 var split:=UI.workspace_split(parent);split.name="Stage7QuizColumns"
 var left:=VBoxContainer.new();left.size_flags_horizontal=Control.SIZE_FILL;split.add_child(left)
 var customer:=UI.customer(left)
 var request_title: Label=customer.request_title
 request_title.set_meta("locale_ignore",true)
 request_title.text=tr_text("Questions","မေးခွန်းများ","問題")
 # Stage 1 quiz has a trainer, not the customer from the other stages.
 var trainer_name: Label=customer.name
 trainer_name.set_meta("locale_ignore",true)
 trainer_name.text=tr_text("Trainer","သင်ကြားသူ","トレーナー")
 UI.style_customer_name(trainer_name)
 customer.name.get_parent().get_parent().get_child(0).name="Stage7CustomerPortrait"
 var question: Label=customer.question;question.name="Stage7CustomerQuestion"
 question.text=UI.bullet_text(Data.text(Questions.QUESTIONS[index].request,language));question.visible_characters=-1
 customer.voice.hide()
 var speech:=preload("res://Stage7/Stage7CustomerVoice.gd").new();left.add_child(speech);speech.name="Stage7CustomerSpeech";speech.hide()
 var path: String="res://Stage7/Assets/Quiz/%s-%s.mp3"%["reference" if reference else "common",language]
 var key: String="%d:%s"%[index,language]
 if _spoken_key!=key:
  _spoken_key=key;speech.start.call_deferred(question,path)
 else:
  speech.caption=question;speech.player.stream=load(path);question.visible_characters=-1
 var right:=UI.card_stack(split,true);UI.frame_card(right,"workspace");right.get_parent().name="Stage7QuestionPanel";right.add_child(_part_heading);_navigation_parent=right
 var count:=label(tr_text("Question %d / 6","မေးခွန်း %d / 6","問題 %d / 6")%[position+1],16,true);count.name="Stage7QuestionCount";count.autowrap_mode=TextServer.AUTOWRAP_OFF;_part_heading.add_child(count)
 var hint:=UI.workspace_guidance(tr_text("Study the reference plan, then choose the kitchen type.","မူရင်း Reference Plan ကိုကြည့်ပြီး Kitchen type ရွေးပါ။","参考図面を見て、キッチンタイプを選んでください。") if reference else tr_text("Compare the photograph and top view, then choose one answer.","ဓာတ်ပုံနှင့် အပေါ်စီးပုံကို ယှဉ်ကြည့်ပြီး အဖြေရွေးပါ။","写真と平面図を見比べ、答えを選んでください。"));hint.name="Stage7QuestionGuidance";right.add_child(hint)
 var pair:=MarginContainer.new();pair.name="Stage7QuestionCard";pair.size_flags_vertical=Control.SIZE_EXPAND_FILL;right.add_child(pair)
 var visuals:=HBoxContainer.new();visuals.name="Stage7QuestionPair";visuals.add_theme_constant_override("separation",14);pair.add_child(visuals)
 for photo in ([false] if reference else [true,false]):
  var image_panel:=PanelContainer.new();image_panel.name="Stage7QuizPhotoCard" if photo else "Stage7QuizPlanCard";image_panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  var image_skin:=_clean_box(Color.WHITE);image_skin.border_color=UI.EDGE;image_panel.add_theme_stylebox_override("panel",image_skin);visuals.add_child(image_panel)
  var column:=VBoxContainer.new();column.add_theme_constant_override("separation",6);image_panel.add_child(column)
  var tools:=HBoxContainer.new();column.add_child(tools)
  var title:=label(tr_text("Kitchen photograph","မီးဖိုချောင်ဓာတ်ပုံ","キッチン写真") if photo else tr_text("Plan view","အပေါ်စီးပုံ","平面図"),17,true);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;tools.add_child(title)
  var enlarge:=UI.button("↗",_open_question_image.bind(index,photo),false,38,17);enlarge.name="Stage7EnlargeQuestionPhoto" if photo else "Stage7EnlargeDrawing";tools.add_child(enlarge);_crisp_navigation(enlarge,false)
  if photo:
   var image:=TextureRect.new();image.name="Stage7QuizPhoto";image.texture=Questions.image(index,true);image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;image.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS;image.size_flags_vertical=Control.SIZE_EXPAND_FILL;column.add_child(image)
   image.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
   image.gui_input.connect(func(event: InputEvent):
    if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:_open_question_image(index,true)
   )
  else:
   var drawing:=Diagram.new();drawing.name="Stage7QuizDrawing";drawing.question=index;drawing.language=language;drawing.custom_minimum_size=Vector2(180,180);drawing.size_flags_vertical=Control.SIZE_EXPAND_FILL;drawing.open_requested.connect(_open_zoom.bind(index));column.add_child(drawing)
 if reference:
  var reference_title:=visuals.get_child(0).get_child(0).get_child(0).get_child(0) as Label
  reference_title.text=tr_text("Reference Plan","မူရင်း Reference Plan","参考図面")
 var choices:=GridContainer.new();choices.name="Stage7AnswerChoices";choices.columns=2;choices.add_theme_constant_override("h_separation",10);choices.add_theme_constant_override("v_separation",8);right.add_child(choices)
 for i in range(4):
  var type_index: int=Data.QUIZ_OPTIONS[index][i]
  var selected: bool=int(state.answers[index])==type_index
  var choice:=UI.button("",_answer.bind(type_index),selected,0,16)
  choice.name="Stage7Answer%d"%i;choice.set_meta("type_index",type_index);choice.set_meta("selected",selected);choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  _crisp_navigation(choice,selected);choice.custom_minimum_size.y=58
  for style_key in ["normal","hover","pressed","disabled"]:
   var style:=_clean_box(Color("dcefff") if selected else Color.WHITE);style.border_color=UI.TEAL if selected else Color("a8c9df");choice.add_theme_stylebox_override(style_key,style)
  var margin:=MarginContainer.new();margin.mouse_filter=Control.MOUSE_FILTER_IGNORE;choice.add_child(margin);margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  margin.add_theme_constant_override("margin_left",10);margin.add_theme_constant_override("margin_right",10)
  var row:=HBoxContainer.new();row.mouse_filter=Control.MOUSE_FILTER_IGNORE;row.add_theme_constant_override("separation",10);margin.add_child(row)
  var badge_box:=PanelContainer.new();badge_box.custom_minimum_size=Vector2(30,32);badge_box.size_flags_vertical=Control.SIZE_SHRINK_CENTER;badge_box.mouse_filter=Control.MOUSE_FILTER_IGNORE;badge_box.add_theme_stylebox_override("panel",UI.box(UI.TEAL if selected else Color("e4f3ff"),Color("b3d5ed"),4,2));row.add_child(badge_box)
  var badge:=label(char(65+i),18,true,Color.WHITE if selected else UI.INK);badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;badge.mouse_filter=Control.MOUSE_FILTER_IGNORE;badge_box.add_child(badge)
  var caption:=label(Data.answer_name(type_index,language),16,true);caption.text=Data.answer_name(type_index,language);caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL;caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;row.add_child(caption)
  if selected:
   var tick:=label("✓",18,true,UI.TEAL);tick.mouse_filter=Control.MOUSE_FILTER_IGNORE;row.add_child(tick)
  choice.tooltip_text=caption.text
  choices.add_child(choice)
 var saved:=label(tr_text("Answer saved. Results appear after all 6 questions." if int(state.answers[index])>=0 else "Select one answer.","အဖြေမှတ်ထားပြီးပါပြီ။ ၆ ခုလုံးဖြေပြီးမှ ရလဒ်ပြပါမယ်။" if int(state.answers[index])>=0 else "အဖြေတစ်ခု ရွေးပါ။","回答を保存しました。6問の回答後に結果を表示します。" if int(state.answers[index])>=0 else "答えを1つ選んでください。"),14,false,UI.MUTED);saved.name="Stage7SavedAnswerHint";right.add_child(saved)

func _open_question_image(index: int, photo: bool) -> void:
 if not photo:_open_zoom(index);return
 if is_instance_valid(_zoom_overlay):return
 var overlay:=Control.new();overlay.name="Stage7QuestionPhotoOverlay";overlay.z_index=100;add_child(overlay);overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);_zoom_overlay=overlay
 var shade:=ColorRect.new();shade.color=Color(.02,.07,.12,.94);overlay.add_child(shade);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var margin:=MarginContainer.new();overlay.add_child(margin);margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for edge in ["left","right","top","bottom"]:margin.add_theme_constant_override("margin_"+edge,24)
 var stack:=VBoxContainer.new();margin.add_child(stack)
 var close:=UI.button(tr_text("Close ×","ပိတ်မယ် ×","閉じる ×"),overlay.queue_free,false,110,16);close.name="Stage7CloseQuestionPhoto";close.size_flags_horizontal=Control.SIZE_SHRINK_END;stack.add_child(close);_crisp_navigation(close,false)
 var image:=TextureRect.new();image.name="Stage7FullQuestionPhoto";image.texture=Questions.image(index,true);image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;image.size_flags_vertical=Control.SIZE_EXPAND_FILL;stack.add_child(image)

func _result_screen(parent: VBoxContainer) -> void:
 var correct:=0
 for i in range(6):
  if int(state.answers[i])==int(Data.CORRECT[i]):correct+=1
 var score:=label(tr_text("%d / 6 correct","၆ ခုမှာ %d ခု မှန်ပါတယ်။","6問中 %d 問正解")%correct,20,true)
 score.name="Stage7ResultScore"
 parent.add_child(score)
 var scroll:=ScrollContainer.new()
 scroll.name="Stage7ResultReview"
 scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 parent.add_child(scroll)
 var rows:=VBoxContainer.new()
 rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 rows.add_theme_constant_override("separation",8)
 scroll.add_child(rows)
 for position in range(state.order.size()):
  var index:=int(state.order[position])
  var valid:=int(state.answers[index])==int(Data.CORRECT[index])
  var ink:=Color("12643d") if valid else Color("a12636")
  var card:=PanelContainer.new()
  card.name="Stage7QuestionResult%d"%position
  card.set_meta("correct",valid)
  card.add_theme_stylebox_override("panel",UI.box(Color("edfaf2") if valid else Color("fff2f2"),ink,10,10))
  rows.add_child(card)
  var stack:=VBoxContainer.new()
  card.add_child(stack)
  var line:=HBoxContainer.new()
  stack.add_child(line)
  var question:=label(tr_text("Question %d","မေးခွန်း %d","問題 %d")%(position+1),17,true,ink)
  question.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  line.add_child(question)
  var mark:=TextureRect.new()
  mark.custom_minimum_size=Vector2(21,21)
  mark.size_flags_vertical=Control.SIZE_SHRINK_CENTER
  mark.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
  mark.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
  mark.mouse_filter=Control.MOUSE_FILTER_IGNORE
  mark.texture=UI.icon("check" if valid else "close",64)
  mark.modulate=ink
  line.add_child(mark)
  var verdict:=tr_text("Correct","မှန်","正解") if valid else tr_text("Incorrect","မှား","不正解")
  var status:=label(verdict,17,true,ink)
  status.autowrap_mode=TextServer.AUTOWRAP_OFF
  line.add_child(status)
  var selected:=Data.answer_name(int(state.answers[index]),language)
  var answer:=label(tr_text("Your answer: ","သင်ရွေးခဲ့တဲ့အဖြေ — ","あなたの回答：")+selected,16)
  answer.name="SelectedAnswer"
  stack.add_child(answer)
 var actions:=CenterContainer.new()
 parent.add_child(actions)
 if P.awareness_passed():
  var advance:=UI.button(tr_text("Next Stage","နောက်အဆင့်","次のステージ"),_next_stage,true,240,18)
  advance.name="Stage7NextStage"
  advance.custom_minimum_size.y=54
  actions.add_child(advance)
  return
 var retry:=UI.button(tr_text("Retry","ပြန်ကစားမည်","もう一度"),_retry_all,true,240,18)
 retry.name="Stage7RetryAll"
 retry.custom_minimum_size.y=54
 retry.tooltip_text=tr_text("Restart Stage 1 from lesson 1","အဆင့် ၁ ကို ပထမသင်ခန်းစာကနေ ပြန်စမယ်။","ステージ1を最初のレッスンからやり直します。")
 actions.add_child(retry)
 retry.call_deferred("grab_focus")

func _footer() -> void:
 if not is_instance_valid(_navigation_parent):return
 var row:=HBoxContainer.new();row.name="Stage7Navigation";row.add_theme_constant_override("separation",12);_navigation_parent.add_child(row)
 var back:=UI.button(tr_text("← Back","← နောက်သို့","← 戻る"),_back,false,110,14);back.add_theme_font_size_override("font_size",_learning_font(18));back.name="Stage7Back";row.add_child(back);_crisp_navigation(back,false)
 back.visible=int(state.phase)==0
 back.disabled=int(state.lesson)==0
 var progress_column:=VBoxContainer.new();progress_column.size_flags_horizontal=Control.SIZE_EXPAND_FILL;progress_column.add_theme_constant_override("separation",2);row.add_child(progress_column)
 var bar:=ProgressBar.new();bar.name="Stage7Progress";bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL;bar.size_flags_vertical=Control.SIZE_SHRINK_CENTER;bar.custom_minimum_size.y=8
 bar.show_percentage=false;bar.max_value=8 if int(state.phase)==0 else 6
 bar.value=state.visited.count(true) if int(state.phase)==0 else 6-state.answers.count(-1)
 bar.add_theme_stylebox_override("background",UI.box(Color("c3dce9"),Color.TRANSPARENT,4,0));bar.add_theme_stylebox_override("fill",UI.box(UI.TEAL,Color.TRANSPARENT,4,0));progress_column.add_child(bar)
 var status: String=tr_text("%d / 8 explored","%d / 8 ခု လေ့လာပြီး","8件中 %d 件学習済み")%state.visited.count(true) if int(state.phase)==0 else tr_text("%d / 6 answered","%d / 6 ခု ဖြေပြီး","6問中 %d 問回答済み")%(6-state.answers.count(-1))
 var status_label:=label("%d / %d"%[int(bar.value),int(bar.max_value)],_learning_font(18),true);status_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;status_label.autowrap_mode=TextServer.AUTOWRAP_OFF;progress_column.add_child(status_label)
 var caption: String
 if int(state.phase)==0:
  caption=tr_text("Next lesson →","နောက်တစ်ခု →","次のレッスン →") if int(state.lesson)<7 else tr_text("Start quiz →","မေးခွန်း ဖြေမယ် →","確認問題へ →")
 else:
  caption=tr_text("Next question →","နောက်မေးခွန်း →","次の問題 →") if int(state.question)<5 else tr_text("Submit answers","အဖြေများ စစ်မယ်","回答を送信")
 var next:=UI.button(caption,_next,true,0,15);next.add_theme_font_size_override("font_size",_learning_font(18));next.name="Stage7Next";row.add_child(next);_crisp_navigation(next,true)
 next.custom_minimum_size=Vector2(176,46)
 if int(state.phase)==1 and int(state.question)==5:UI.style_answer_button(next)
 if int(state.phase)==0 and int(state.lesson)==7:next.disabled=state.visited.count(true)<8
 elif int(state.phase)==1:next.disabled=int(state.answers[int(state.order[int(state.question)])])<0

func _visit_lesson(index: int) -> void:
 if int(state.get("phase",0))!=0:return
 P.awareness_visit(index);_build()
func _show_lessons() -> void:
 if int(state.phase)!=0:return
 P.awareness_show_lessons();_build()
func _start_quiz() -> void:
 if P.awareness_begin_quiz():_build()
func _answer(type_index: int) -> void:
 if P.awareness_answer(int(state.order[int(state.question)]),type_index):_build()
func _back() -> void:
 if int(state.phase)!=0:return
 _visit_lesson(maxi(0,int(state.lesson)-1))
func _next() -> void:
 if int(state.phase)==0:
  if int(state.lesson)<7:_visit_lesson(int(state.lesson)+1)
  else:_start_quiz()
 elif int(state.phase)==1:
  if int(state.answers[int(state.order[int(state.question)])])<0:return
  if int(state.question)<5:
   P.awareness_set_question(int(state.question)+1);_build()
  elif P.awareness_submit():_build()
func _retry_all() -> void:
 _spoken_key="";P.open_stage(7);_build()
func _change_language(lang: String) -> void:
 language=lang;P.set_language(lang);_build()
func _go_levels() -> void:
 P.show_levels_on_open=true;get_tree().change_scene_to_file("res://GameMenu.tscn")

func _crisp_navigation(button: Button,primary: bool) -> void:
 UI.Gloss.disable_button(button)
 button.custom_minimum_size.y=38
 button.add_theme_font_size_override("font_size",16)
 for key in ["normal","hover","pressed","disabled","focus"]:
  var fill:=Color("075eea") if primary else Color("e5f0f8")
  if key=="hover":fill=Color("006ab4") if primary else Color("d5e7f4")
  if key=="disabled":fill=Color("dbe5ed")
  var style:=UI.box(fill,Color.TRANSPARENT,6,10)
  style.set_border_width_all(0);style.shadow_size=0
  style.content_margin_top=4;style.content_margin_bottom=4
  button.add_theme_stylebox_override(key,style)
 button.add_theme_color_override("font_color",Color.WHITE if primary else UI.INK)

func _toggle_model():
 _show_model=not _show_model
 _sync_model()

func _add_model(parent:Control):
 var model:=preload("res://Stage7/LessonModel.gd").new()
 model.name="Kitchen3D"
 model.lesson=int(state.lesson)
 model.size_flags_vertical=Control.SIZE_EXPAND_FILL
 parent.add_child(model)
 return model

func _sync_model():
 var photo:=find_child("AwarenessOriginalPhoto",true,false) as Control
 var button:=find_child("LessonViewToggle",true,false) as Button
 var title:=find_child("KitchenViewTitle",true,false) as Label
 title.text=tr_text("3D Kitchen","မီးဖိုချောင် 3D ပုံ","キッチン3D") if _show_model else tr_text("Kitchen photograph","မီးဖိုချောင်ဓာတ်ပုံ","キッチン写真")
 photo.visible=not _show_model
 button.text=tr_text("Photo","ဓာတ်ပုံ","写真") if _show_model else tr_text("3D View","3D ပုံ","3D表示")
 var parent:=photo.get_parent()
 var previous:=parent.get_node_or_null("Kitchen3D")
 if previous:
  parent.remove_child(previous)
  previous.queue_free()
 if _show_model:_add_model(parent)

func _open_lesson_image(is_photo: bool) -> void:
 if is_instance_valid(_zoom_overlay):return
 var overlay:=Control.new();overlay.name="Stage7LessonImageOverlay";overlay.z_index=100;add_child(overlay);overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);_zoom_overlay=overlay
 var shade:=ColorRect.new();shade.color=Color(0.02,0.07,0.12,.94);overlay.add_child(shade);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var margin:=MarginContainer.new();overlay.add_child(margin);margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for edge in ["left","right","top","bottom"]:margin.add_theme_constant_override("margin_"+edge,24)
 var stack:=VBoxContainer.new();margin.add_child(stack)
 var close:=UI.button(tr_text("Close ×","ပိတ်မယ် ×","閉じる ×"),overlay.queue_free,false,110,16);close.name="Stage7CloseLessonImage";close.size_flags_horizontal=Control.SIZE_SHRINK_END;stack.add_child(close);_crisp_navigation(close,false)
 if is_photo and _show_model:
  var original=find_child("Kitchen3D",true,false)
  var enlarged=_add_model(stack)
  enlarged.copy_view(original)
  overlay.tree_exiting.connect(func():
   if is_instance_valid(original) and is_instance_valid(enlarged) and original.is_inside_tree():original.copy_view(enlarged))
 elif is_photo:
  var view:=preload("res://Stage7/Stage7Photo.gd").new();view.name="Stage7FullPhoto";view.lesson=int(state.lesson)
  view.texture=find_child("AwarenessOriginalPhoto",true,false).texture
  view.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;view.size_flags_vertical=Control.SIZE_EXPAND_FILL;stack.add_child(view)
 else:
  var legend:=label(tr_text("Gray block — full-height wall   |   White band — half-height wall   |   Orange — cookscreen","မီးခိုး/အမဲအကွက် — နံရံအပြည့်   |   အဖြူဘောင် — ခါးတဝက်နံရံ   |   လိမ္မော် — Cookscreen","灰色の部分＝壁   |   白い帯＝腰壁   |   オレンジ＝クックスクリーン"),18,true,Color.WHITE)
  legend.name="Stage7ExpandedWallLegend";stack.add_child(legend)
  var view:=Diagram.new();view.name="Stage7FullLessonPlan";view.lesson=int(state.lesson);view.language=language;view.interactive=true;view.size_flags_vertical=Control.SIZE_EXPAND_FILL;stack.add_child(view)
 close.grab_focus()

func _open_zoom(index: int) -> void:
 if is_instance_valid(_zoom_overlay):return
 var overlay:=preload("res://ReferencePopup.gd").new()
 overlay.name="Stage7DrawingOverlay"
 add_child(overlay)
 _zoom_overlay=overlay
 var view:=Diagram.new()
 view.name="Stage7EnlargedDrawing"
 view.question=index
 view.language=language
 view.interactive=true
 overlay.build(view,"Stage7CloseDrawing")
 if not Questions.QUESTIONS[index].get("reference",false):
  var title:=overlay.find_child("ReferencePopupTitle",true,false) as Label
  title.text=tr_text("Plan view","အပေါ်စီးပုံ","平面図")
  title.language=language
  title.add_theme_font_override("font",UI.font(true,language))
 overlay.close_button.grab_focus()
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

