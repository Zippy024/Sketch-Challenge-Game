extends Control
const Progress=preload("res://GameProgress.gd")
const UI=preload("res://KitchenUI.gd")
const Mission=preload("res://Levels/Level5/DishwasherMission.gd")
const ReferenceOverlay=preload("res://Stage4Assets/ReferencePlanOverlay.gd")
const ReasoningDrawing=preload("res://Levels/Level5/ReasoningDrawing.gd")
const Dimensions=preload("res://Levels/Level5/DimensionMission.gd")
const Drawing=preload("res://Levels/Level5/KitchenDrawing.gd")
var _voice: AudioStreamPlayer
var _restart_confirmation:ConfirmationDialog
var _restart_was_paused:bool=false
var _editor_preview: bool=false
var _session_save_suspended: bool=false
var phase: int=1
var drawing: String=""
var dimension_values: Dictionary={}
var _dimension_fields: Dictionary={}
var _dimension_review: Dictionary={}
var _calculation_step: int=0
var _dimension_total: Label
var _dimension_plan: Control
var seed_value: int=1
var mistakes: int=0
var _bubble: PanelContainer
var _question: Label
var _feedback: Label
var _failure_rows: VBoxContainer
var _reference_index: int=0
var _reference_image: TextureRect
var _reference_title: Label
var _action: Button
var _cards: Array[Button]=[]
var _gate_buttons: Array[Button]=[]
var _speech_hint: Label
var _speech_ready: bool=false
var _pause_menu: Control

func _ready() -> void:
 theme=UI.make_theme()
 if not _editor_preview:
  Progress._ensure_loaded()
  if Progress.resume_stage()!=5:Progress.open_stage(5,true)
  var saved:=Progress.dishwasher_state()
  _start_visit(saved)
  _save_session()
 _build()
func _start_visit(saved: Dictionary) -> void:
 # A new entry always presents the dishwasher question before the floor-plan quiz.
 phase=1;drawing="";dimension_values.clear();_dimension_review.clear();_calculation_step=0;mistakes=0
 seed_value=Mission.next_visit_seed(int(saved.get("seed",1)))
func _tr(en: String, mm: String, jp: String) -> String:return {"en":en,"mm":mm,"jp":jp}.get(Progress.get_language(),jp)
func _label(text: String,font_size: int=16,bold: bool=false) -> Label:
 var label:=UI.label(text,font_size,bold);label.set_meta("locale_ignore",true);return label
func _build() -> void:
 var previous_question: String=_question.text if is_instance_valid(_question) else ""
 var shown: int=_question.visible_characters if is_instance_valid(_question) else 0
 if not is_instance_valid(_voice):
  _voice=preload("res://Levels/Narration/CustomerNarration.gd").new();_voice.finished.connect(_on_voice_finished);add_child(_voice)
 for child in get_children():
  if child==_voice:continue
  remove_child(child);child.queue_free()
 _cards.clear()
 _gate_buttons.clear()
 _dimension_fields.clear()
 var page:=UI.page(self,5,_tr("Dishwasher drawing match","Dishwasher Drawing ရွေးချယ်ခြင်း","食洗機の配置図を選ぶ"),_open_game_menu,_language,_request_restart)
 var split:=HBoxContainer.new();split.size_flags_vertical=Control.SIZE_EXPAND_FILL;split.add_theme_constant_override("separation",16);page.add_child(split)
 var left:=VBoxContainer.new();left.size_flags_horizontal=Control.SIZE_EXPAND_FILL;left.size_flags_stretch_ratio=7;left.add_theme_constant_override("separation",12);split.add_child(left)
 var customer:=UI.customer(left);_bubble=customer.bubble;_question=customer.question;_bubble.custom_minimum_size.y=135
 _question.text=UI.bullet_text(_tr("How should the kitchen be drawn to show that it includes a dishwasher?","မီးဖိုချောင်ထဲမှာ ပန်းကန်ဆေးစက် ပါတာကို သိစေချင်တဲ့အခါ ဘယ်လိုပုံစံမျိုးနဲ့ ဆွဲပြထားလေ့ရှိပါသလဲ။","キッチンに食洗機を設置することを伝えるには、図面にどのような記号を描けばよいですか？"))
 if phase==2:
  var prompt: Array=Dimensions.prompt(Dimensions.KEYS[_calculation_step])
  _question.text=UI.bullet_text(_tr(prompt[0],prompt[1],prompt[2]))
 elif phase==3:_question.text=UI.bullet_text(_tr("Thank you for working out my kitchen plan.","ကျွန်မ မီးဖိုချောင်အတွက် တွက်ချက်ပေးလို့ ကျေးဇူးတင်ပါတယ်။","キッチンの計画を考えてくださってありがとうございます。"))
 if previous_question!=_question.text:
  shown=0
  _speech_ready=not _voice.speak(_question.text,Progress.get_language())
 else:
  _speech_ready=not _voice.playing
 var meter:=preload("res://SpeakingMeter.gd").new()
 meter.audio_player=_voice;meter.size_flags_horizontal=Control.SIZE_SHRINK_END;customer.voice.add_child(meter)
 if shown<0:_question.visible_characters=-1
 else:_reveal_label(_question,shown)
 _failure_rows=VBoxContainer.new();_failure_rows.name="Level5FailureHistory";_failure_rows.add_theme_constant_override("separation",8);customer.dialogue.add_child(_failure_rows)
 _render_failure_history()
 _feedback=_label("",14);customer.dialogue.add_child(_feedback)
 _build_reference(left)
 var right:=UI.card_stack(split,true);right.get_parent().size_flags_stretch_ratio=13
 var title_row:=HBoxContainer.new();right.add_child(title_row)
 var title:=_label(_tr("Your kitchen","သင့်မီးဖိုချောင်","あなたのキッチン"),23,true);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;title_row.add_child(title)
 var step_label:=_label("%d / 2"%mini(phase,2),16,true);step_label.autowrap_mode=TextServer.AUTOWRAP_OFF;step_label.custom_minimum_size.x=55;step_label.size_flags_horizontal=Control.SIZE_SHRINK_END;title_row.add_child(step_label)
 if phase==3:_build_complete(right)
 elif phase==2:_build_dimension_exercise(right)
 else:_build_choices(right)
 _speech_hint=_label(_tr("Please wait for Ms. Hosokawa to finish speaking.","ဟိုဆိုကာဝါစံ စကားပြောပြီးသည်အထိ ခဏစောင့်ပါ။","細川さんのお話が終わるまでお待ちください。"),12)
 _speech_hint.add_theme_color_override("font_color",UI.MUTED)
 _speech_hint.visible=not _speech_ready and phase!=3
 right.add_child(_speech_hint)
func _build_reference(parent: VBoxContainer) -> void:
 var reference:=UI.card_stack(parent,true);reference.get_parent().name="Level5ReferenceFrame"
 var heading:=HBoxContainer.new();reference.add_child(heading)
 _reference_title=_label("",16,true);_reference_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;heading.add_child(_reference_title)
 _action=UI.button("→",func():_reference_index=(_reference_index+1)%2;_update_reference(),false,36,20);_action.name="Level5Next";heading.add_child(_action)
 _reference_image=TextureRect.new();_reference_image.name="Level5ReferenceImage";_reference_image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;_reference_image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;_reference_image.size_flags_vertical=Control.SIZE_EXPAND_FILL;_reference_image.custom_minimum_size.y=220;reference.add_child(_reference_image)
 _reference_image.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 _reference_image.gui_input.connect(func(event: InputEvent):
  if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:_open_reference()
 )
 _update_reference()
func _update_reference() -> void:
 _reference_index=0
 _action.hide()
 _reference_image.texture=load("res://Levels/Level5/Assets/BuildingPlan.png") as Texture2D
 _reference_title.text="Reference Plan"
 _reference_title.set_meta("locale_ignore",true)
 _reference_title.add_theme_font_override("font",UI.font(true,"en"))
func _open_reference() -> void:
 if find_child("Level5ReferenceOverlay",true,false)!=null:return
 var overlay:=ReferenceOverlay.new();overlay.name="Level5ReferenceOverlay";add_child(overlay)
 overlay.viewer.texture=_reference_image.texture;overlay.viewer.show_boundary=false;overlay.viewer._hint_active=false;overlay.viewer.set_process(false);overlay.viewer.reset_view()
 overlay.name="Level5ReferenceOverlay"
 overlay.tree_exited.connect(func():_focus_answer.call_deferred())
func _build_choices(parent: VBoxContainer) -> void:
 var grid:=GridContainer.new();grid.name="Level5DrawingChoices";grid.columns=3;grid.size_flags_vertical=Control.SIZE_SHRINK_CENTER;grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL;grid.add_theme_constant_override("h_separation",12);grid.add_theme_constant_override("v_separation",9);parent.add_child(grid)
 var options: Array[Dictionary]=Mission.candidates(seed_value)
 for i in range(options.size()):
  var option: Dictionary=options[i]
  var button:=Button.new();button.name="Drawing_"+str(option.id);button.text="";button.size_flags_horizontal=Control.SIZE_EXPAND_FILL;button.size_flags_vertical=Control.SIZE_EXPAND_FILL;button.custom_minimum_size=Vector2(150,350);button.disabled=not _speech_ready;_style_card(button,drawing==option.id);button.pressed.connect(_choose_drawing.bind(str(option.id)));grid.add_child(button);_cards.append(button)
  var stack:=VBoxContainer.new();stack.mouse_filter=Control.MOUSE_FILTER_IGNORE;button.add_child(stack);stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);stack.offset_left=12;stack.offset_right=-12;stack.offset_top=12;stack.offset_bottom=-12;stack.add_theme_constant_override("separation",2)
  var badge:=_label("0%d"%(i+1),18,true);badge.mouse_filter=Control.MOUSE_FILTER_IGNORE;badge.add_theme_color_override("font_color",UI.TEAL);stack.add_child(badge)
  var plan:=Drawing.new();plan.specification=option.duplicate();plan.specification["hide_measurements"]=true;plan.size_flags_vertical=Control.SIZE_EXPAND_FILL;stack.add_child(plan)
  var foot:=HBoxContainer.new();foot.mouse_filter=Control.MOUSE_FILTER_IGNORE;stack.add_child(foot)
  var caption:=_label(_tr("Picture %d","ပုံ %d","図 %d")%(i+1),15,true);caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL;foot.add_child(caption)
  var indicator:=_label("○",22,true);indicator.name="SelectionIndicator";indicator.autowrap_mode=TextServer.AUTOWRAP_OFF;indicator.size_flags_horizontal=Control.SIZE_SHRINK_END;indicator.custom_minimum_size.x=28;indicator.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;indicator.mouse_filter=Control.MOUSE_FILTER_IGNORE;foot.add_child(indicator)
  _style_card(button,drawing==option.id)

func _build_dimension_exercise(parent: VBoxContainer) -> void:
 var key: String=Dimensions.KEYS[_calculation_step]
 var tools:=HBoxContainer.new();parent.add_child(tools)
 var hint:=_label(_tr("Calculation %d / 5 · mm","တွက်ချက်မှု %d / 5 · mm","計算 %d / 5 · mm")%(_calculation_step+1),16,true);hint.size_flags_horizontal=Control.SIZE_EXPAND_FILL;tools.add_child(hint)
 if _calculation_step>0:
  var back:=UI.button("←",func():_go_calculation(_calculation_step-1),false,38,16)
  back.disabled=not _speech_ready;tools.add_child(back);_gate_buttons.append(back)
 var submit:=UI.button(_tr("Check all answers","အဖြေအားလုံး စစ်မယ်","すべて確認") if _calculation_step==Dimensions.KEYS.size()-1 else _tr("Next →","ရှေ့ဆက်မယ် →","次へ →"),_check_dimensions,true,140,15)
 submit.disabled=not _speech_ready;tools.add_child(submit);_gate_buttons.append(submit)
 var navigation:=HBoxContainer.new();navigation.add_theme_constant_override("separation",7);parent.add_child(navigation)
 for i in range(Dimensions.KEYS.size()):
  var jump:=UI.button(str(i+1),_go_calculation.bind(i),i==_calculation_step,36,14)
  jump.disabled=not _speech_ready;_gate_buttons.append(jump)
  if not _dimension_review.is_empty() and Dimensions.KEYS[i] in _dimension_review.mismatches:jump.add_theme_stylebox_override("normal",UI.box(Color("fff0f0"),Color("d34d59"),6,3))
  navigation.add_child(jump)
 _dimension_plan=ReasoningDrawing.new();_dimension_plan.name="Level5DimensionDrawing";_dimension_plan.active=key;_dimension_plan.answers=dimension_values.duplicate();_dimension_plan.reviewed=not _dimension_review.is_empty();_dimension_plan.incorrect.assign(_dimension_review.get("mismatches",[]));_dimension_plan.size_flags_vertical=Control.SIZE_EXPAND_FILL;parent.add_child(_dimension_plan)
 var field:=LineEdit.new();field.name="Dimension_"+key;field.placeholder_text="? mm";field.text=str(dimension_values.get(key,""));field.editable=_speech_ready;field.alignment=HORIZONTAL_ALIGNMENT_CENTER;field.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_NUMBER;field.max_length=5;field.add_theme_font_override("font",UI.font(false,"en"));field.add_theme_font_size_override("font_size",18);field.add_theme_color_override("font_color",UI.INK);field.add_theme_color_override("font_placeholder_color",Color("718999"));field.add_theme_stylebox_override("normal",UI.box(Color.WHITE,UI.EDGE,5,4));field.add_theme_stylebox_override("focus",UI.box(Color.WHITE,UI.TEAL,5,4));_dimension_plan.add_child(field);_dimension_fields[key]=field
 field.text_changed.connect(func(value: String):dimension_values[key]=_normalize_measurement(field,value);_dimension_review.clear();_dimension_plan.reviewed=false;_dimension_plan.queue_redraw();field.add_theme_stylebox_override("normal",UI.box(Color.WHITE,UI.EDGE,5,4));_save_session())
 field.text_submitted.connect(func(_value: String):_check_dimensions())
 _dimension_plan.resized.connect(_position_dimension_fields);_position_dimension_fields.call_deferred();_focus_answer.call_deferred()
func _focus_answer() -> void:
 if phase!=2 or not _speech_ready or get_tree().paused:return
 var key: String=Dimensions.KEYS[_calculation_step]
 var field: LineEdit=_dimension_fields.get(key)
 if not is_instance_valid(field):return
 field.grab_focus()
 if not field.text.is_empty():field.select_all()
func _on_voice_finished() -> void:
 _set_speech_ready(true)
func _set_speech_ready(ready: bool) -> void:
 _speech_ready=ready
 if is_instance_valid(_speech_hint):_speech_hint.visible=not ready and phase!=3
 for card in _cards:
  if is_instance_valid(card):card.disabled=not ready
 for button in _gate_buttons:
  if is_instance_valid(button):button.disabled=not ready
 for field in _dimension_fields.values():
  if is_instance_valid(field):field.editable=ready
 if ready and phase==2:_focus_answer.call_deferred()
func _position_dimension_fields() -> void:
 if not is_instance_valid(_dimension_plan) or _dimension_fields.is_empty():return
 var key: String=Dimensions.KEYS[_calculation_step]
 var field: LineEdit=_dimension_fields[key];field.size=Vector2(90,34);field.position=_dimension_plan.field_center(key)-field.size*.5
func _go_calculation(index: int) -> void:
 if phase!=2 or not _speech_ready:return
 if is_instance_valid(_dimension_plan):_dimension_plan.stop_guides()
 _calculation_step=clampi(index,0,Dimensions.KEYS.size()-1);_save_session();_build()
func _check_dimensions() -> void:
 if phase!=2 or not _speech_ready:return
 var key: String=Dimensions.KEYS[_calculation_step]
 var value: String=str(dimension_values.get(key,"")).strip_edges()
 if not value.is_valid_int():
  _feedback.text=_tr("Please enter a measurement in mm.","အတိုင်းအတာကို ဂဏန်းနဲ့ ဖြည့်ပေးပါ။","寸法を数字で入力してください。")
  _reveal_label(_feedback);_voice.speak(_feedback.text,Progress.get_language());_focus_answer();return
 if _calculation_step<Dimensions.KEYS.size()-1:
  _go_calculation(_calculation_step+1);return
 _dimension_plan.stop_guides()
 _dimension_review=Dimensions.evaluate(dimension_values)
 if _dimension_review.correct:
  phase=3;_save_session()
  if not _editor_preview:Progress.complete(5)
  _build()
 else:
  mistakes+=1
  phase=1
  drawing=""
  dimension_values.clear()
  _dimension_review.clear()
  _calculation_step=0
  seed_value=Mission.next_visit_seed(seed_value)
  _save_session()
  _build()
  _show_feedback(_tr("Something is a little different.","နည်းနည်းလေးလွဲနေသလိုပဲနော်။","少し違うところがありますね。"),false)

func _style_card(button: Button,selected: bool) -> void:
 var indicator:=button.find_child("SelectionIndicator",true,false) as Label
 if indicator!=null:
  indicator.text="●" if selected else "○"
  indicator.add_theme_color_override("font_color",UI.TEAL if selected else Color("9aadb9"))
 for state in ["normal","hover","pressed","focus"]:
  var highlight: bool=selected or state in ["hover","pressed"]
  button.add_theme_stylebox_override(state,UI.box(Color("e9f7ff") if highlight else Color.WHITE,UI.TEAL if highlight else Color("c2d5e3"),16,8))
func _choose_drawing(value: String) -> void:
 if phase!=1 or not _speech_ready:return
 drawing=value
 _save_session()
 for card in _cards:_style_card(card,card.name=="Drawing_"+value)
 _finish()
func _finish() -> void:
 if phase==3:return
 if phase!=1:return
 var choice: String=drawing
 if choice.is_empty():return
 var correct: bool=Mission.drawing_correct(choice)
 if correct:
  phase+=1
  _reference_index=0
  _save_session()
  if phase==3 and not _editor_preview:Progress.complete(5)
  _build()

 else:
  mistakes+=1
  drawing=""
  _save_session()
  _show_feedback(_tr("Not quite. Look at how the middle door is represented in the other drawing.","နည်းနည်းလေး လွဲနေသလိုပဲ နော်။ နောက်တစ်ပုံရဲ့ အလယ်တံခါး ဖော်ပြထားပုံကို ပြန်ကြည့်ပါ။","少し違うようです。もう一方の図の中央の扉の表し方を見てください。"),false)
  var card:=find_child("Drawing_"+choice,true,false) as Button
  if card!=null:
   _style_card(card,false)
   var pulse:=create_tween().set_loops(3);pulse.tween_property(card,"modulate",Color("ff8888"),.25);pulse.tween_property(card,"modulate",Color.WHITE,.25)
func _build_complete(parent: VBoxContainer) -> void:
 parent.add_child(_label(_tr("Stage 5 complete!","အဆင့် ၅ အောင်မြင်ပါပြီ။","ステージ5 クリア！"),27,true))
 var plan:=ReasoningDrawing.new();plan.answers=dimension_values.duplicate();plan.reviewed=true;plan.size_flags_vertical=Control.SIZE_EXPAND_FILL;parent.add_child(plan)
 parent.add_child(_label(_tr("Correct! Both the dishwasher symbol and kitchen dimensions are correct.","မှန်ပါတယ်။ Dishwasher သင်္ကေတနဲ့ မီးဖိုချောင်အတိုင်းအတာ နှစ်ခုလုံးကို မှန်ကန်စွာ ဖြေဆိုနိုင်ပါပြီ။","正解です。食洗機の記号とキッチンの寸法を正しく読み取れました。"),17,true))
 parent.add_child(UI.button(_tr("Level select","Level ရွေးမယ်","ステージ選択"),_go_levels,true));parent.add_child(UI.button(_tr("Play again","ပြန်ကစားမယ်","もう一度"),_retry))
 _show_feedback(_tr("You understood it well!","ကောင်းကောင်းနားလည်သွားပါပြီ။","よく理解できました。"),true)
func _reveal_label(label: Label,shown: int=0) -> void:
 label.visible_characters_behavior=TextServer.VC_CHARS_AFTER_SHAPING;label.visible_characters=shown
 var reveal:=create_tween().bind_node(label);reveal.tween_property(label,"visible_characters",label.get_total_character_count(),clampf((label.get_total_character_count()-shown)/36.0,.4,6.0));reveal.tween_callback(func():label.visible_characters=-1)
func _failure_text() -> String:
 return _tr("Something is a little different.","နည်းနည်းလေးလွဲနေသလိုပဲနော်။","少し違うところがありますね。")
func _render_failure_history() -> Label:
 if not is_instance_valid(_failure_rows):return null
 for child in _failure_rows.get_children():
  _failure_rows.remove_child(child);child.queue_free()
 var last:Label=null
 for index in range(mistakes):
  var entry:=VBoxContainer.new();entry.add_theme_constant_override("separation",6);_failure_rows.add_child(entry)
  var line:=HSeparator.new();entry.add_child(line)
  last=_label(_failure_text(),16);last.name="Level5Failure_%d"%index
  last.set_meta("failure_history",true)
  UI.style_dialogue_label(last,Progress.get_language())
  last.add_theme_color_override("font_color",Color("b23c4e"));entry.add_child(last)
 if mistakes>0:_scroll_failure_history.call_deferred()
 return last
func _scroll_failure_history() -> void:
 await get_tree().process_frame
 await get_tree().process_frame
 if not is_instance_valid(_failure_rows):return
 var scroll:=_failure_rows.get_parent().get_parent() as ScrollContainer
 if scroll!=null:scroll.scroll_vertical=int(scroll.get_v_scroll_bar().max_value)
func _normalize_measurement(field:LineEdit,value:String) -> String:
 var normalized:=value
 if value.is_valid_int():
  while normalized.length()>1 and normalized.begins_with("0"):normalized=normalized.substr(1)
 if normalized!=value:
  var caret:int=maxi(0,field.caret_column-(value.length()-normalized.length()))
  field.set_text(normalized);field.caret_column=caret
 return normalized
func _show_feedback(text: String,correct: bool,voice_text: String="") -> void:
 if not correct:
  if is_instance_valid(_feedback) and not _feedback.has_meta("failure_history"):_feedback.hide()
  _feedback=_render_failure_history()
  text=_failure_text();voice_text=text
 elif _feedback.has_meta("failure_history"):
  _feedback=_label("",14);_failure_rows.get_parent().add_child(_feedback)
 _feedback.text=text;_feedback.add_theme_color_override("font_color",Color("16704d") if correct else Color("b23c4e"));UI.set_customer_feedback(_bubble,"correct" if correct else "incorrect");_reveal_label(_feedback);_voice.speak(text if voice_text.is_empty() else voice_text,Progress.get_language())
func _save_session() -> void:
 if _editor_preview or _session_save_suspended:return
 Progress.save_dishwasher_state({"version":7,"phase":phase,"drawing":drawing,"dimensions":dimension_values,"seed":seed_value,"mistakes":mistakes})
func _suspend_session_save() -> void:_session_save_suspended=true
func _restart() -> void:
 mistakes=0
 _retry()
func _request_restart() -> void:
 if is_instance_valid(_restart_confirmation):return
 _restart_was_paused=get_tree().paused
 _restart_confirmation=preload("res://Stage4Assets/RestartConfirmation.gd").new()
 _restart_confirmation.configure(5,Progress.get_language())
 _restart_confirmation.confirmed.connect(_confirm_restart)
 _restart_confirmation.canceled.connect(_cancel_restart)
 add_child(_restart_confirmation)
 get_tree().paused=true
 _restart_confirmation.popup_centered(Vector2i(520,240))
func _close_restart_confirmation() -> void:
 get_tree().paused=_restart_was_paused
 if is_instance_valid(_restart_confirmation):_restart_confirmation.queue_free()
 _restart_confirmation=null
func _cancel_restart() -> void:_close_restart_confirmation()
func _confirm_restart() -> void:
 _close_restart_confirmation()
 _restart()
func _retry() -> void:
 phase=1;drawing="";dimension_values.clear();_dimension_review.clear();_calculation_step=0;seed_value=Mission.next_visit_seed(seed_value);_save_session();_build()
func _language(value: String) -> void:
 if _editor_preview:Progress._language=value
 else:Progress.set_language(value)
 _build()
func _go_levels() -> void:
 _save_session();get_tree().paused=false;Progress.show_levels_on_open=true;get_tree().change_scene_to_file("res://GameMenu.tscn")
func _open_game_menu() -> void:
 if is_instance_valid(_pause_menu):return
 _save_session()
 var menu:=preload("res://GameMenu.gd").new();menu.is_pause_overlay=true;menu.pause_level=5;menu.process_mode=Node.PROCESS_MODE_ALWAYS
 menu.resume_requested.connect(func():get_tree().paused=false;menu.queue_free();_pause_menu=null;_focus_answer.call_deferred())
 _pause_menu=menu;add_child(menu);get_tree().paused=true
