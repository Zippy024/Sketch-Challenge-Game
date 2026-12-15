extends Control
const Progress=preload("res://GameProgress.gd")
const UI=preload("res://KitchenUI.gd")
const Mission=preload("res://Levels/Level5/DishwasherMission.gd")
const ReferenceOverlay=preload("res://Stage4Assets/ReferencePlanOverlay.gd")
const ReasoningDrawing=preload("res://Levels/Level5/ReasoningDrawing.gd")
const Dimensions=preload("res://Levels/Level5/DimensionMission.gd")
const Drawing=preload("res://Levels/Level5/KitchenDrawing.gd")
const STUDIO_KITCHEN_PATH:="res://Levels/Level5/Assets/StudioKitchenComplete.png"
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
var _elapsed: float=0.0
var _launching_next: bool=false
var _completion_shown: bool=false
var _bubble: PanelContainer
var _question: Label
var _feedback: Label
var _dialogue_scroll: ScrollContainer
var _feedback_rows: VBoxContainer
var _feedback_history: Array[Dictionary]=[]
var _question_reveal: Tween
var _result_reveal: Tween
var _pending_verdict_animate: bool=false
var _dialogue_language: String=""
var _reference_index: int=0
var _reference_image: TextureRect
var _reference_title: Label
var _action: Button
var _cards: Array[Button]=[]
var _gate_buttons: Array[Button]=[]
var _speech_ready: bool=false
var _retry_feedback_pending: bool=false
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
func _process(delta: float) -> void:
 if _speech_ready and phase<3:_elapsed+=maxf(0.0,delta)
func _start_visit(saved: Dictionary) -> void:
 # A new entry always presents the dishwasher question before the floor-plan quiz.
 phase=1;drawing="";dimension_values.clear();_dimension_review.clear();_calculation_step=0;mistakes=0
 seed_value=Mission.next_visit_seed(int(saved.get("seed",1)))
func _tr(en: String, mm: String, jp: String) -> String:return {"en":en,"mm":mm,"jp":jp}.get(Progress.get_language(),jp)
func _label(text: String,font_size: int=16,bold: bool=false) -> Label:
 var label:=UI.label(text,font_size,bold);label.set_meta("locale_ignore",true);return label
func _build() -> void:
 UI.refresh_language_theme(self)
 var previous_question: String=_question.text if is_instance_valid(_question) else ""
 var shown: int=_question.visible_characters if is_instance_valid(_question) else 0
 var prev_lang: String=_dialogue_language
 _dialogue_language=Progress.get_language()
 if _question_reveal!=null:_question_reveal.kill()
 if _result_reveal!=null:_result_reveal.kill()
 if not is_instance_valid(_voice):
  _voice=preload("res://Levels/Narration/CustomerNarration.gd").new();_voice.finished.connect(_on_voice_finished);add_child(_voice)
 for child in get_children():
  if child==_voice:continue
  remove_child(child);child.queue_free()
 _cards.clear()
 _gate_buttons.clear()
 _dimension_fields.clear()
 _completion_shown=false
 var page:=UI.page(self,5,_tr("Dishwasher & Kitchen Dimensions","Dishwasher နှင့် မီးဖိုချောင် အတိုင်းအတာ","食洗機とキッチン寸法"),_open_game_menu,_language,_request_restart)
 var frame_root:=page.get_meta("frame_root",null) as Control
 var footer_bounds:=frame_root.get_node_or_null("GameFooterBounds") as Control if frame_root!=null else null
 if footer_bounds!=null:
  footer_bounds.hide()
  for child in footer_bounds.get_children():
   footer_bounds.remove_child(child);child.queue_free()
 var split:=UI.workspace_split(page)
 var left:=VBoxContainer.new();left.size_flags_horizontal=Control.SIZE_EXPAND_FILL;left.add_theme_constant_override("separation",18);split.add_child(left)
 var customer:=UI.customer(left);_bubble=customer.bubble;_question=customer.question;_bubble.custom_minimum_size.y=0
 _dialogue_scroll=customer.dialogue.get_parent() as ScrollContainer
 var verdict_badge:=_bubble.get_meta("feedback_badge",null) as PanelContainer
 if is_instance_valid(verdict_badge):
  verdict_badge.get_parent().remove_child(verdict_badge)
  _bubble.remove_child(_dialogue_scroll)
  var dialogue_shell:=VBoxContainer.new();dialogue_shell.add_theme_constant_override("separation",8)
  _bubble.add_child(dialogue_shell);dialogue_shell.add_child(verdict_badge);dialogue_shell.add_child(_dialogue_scroll)
 _feedback_rows=VBoxContainer.new();_feedback_rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL;_feedback_rows.add_theme_constant_override("separation",6)
 _feedback_rows.visible=not _feedback_history.is_empty()
 customer.dialogue.add_child(_feedback_rows)
 customer.dialogue.move_child(_feedback_rows,customer.voice.get_index())
 _question.text=UI.bullet_text(_tr("How should the kitchen be drawn to show that it includes a dishwasher?","မီးဖိုချောင်ထဲမှာ ပန်းကန်ဆေးစက် ပါတာကို သိစေချင်တဲ့အခါ ဘယ်လိုပုံစံမျိုးနဲ့ ဆွဲပြထားလေ့ရှိပါသလဲ။","キッチンに食洗機を設置することを伝えるには、図面にどのような記号を描けばよいですか？"))
 if phase==2:
  var prompt: Array=Dimensions.prompt(Dimensions.KEYS[_calculation_step])
  _question.text=UI.bullet_text(_tr(prompt[0],prompt[1],prompt[2]))
 elif phase in [3,4]:
  var final_prompt: Array=Dimensions.prompt(Dimensions.KEYS[-1])
  _question.text=UI.bullet_text(_tr(final_prompt[0],final_prompt[1],final_prompt[2]))
 var is_verdict_phase: bool=phase in [3,4]
 if _pending_verdict_animate:
  _question_reveal=_reveal_caption(_question,-1)
 elif is_verdict_phase:
  _question_reveal=_reveal_caption(_question,-1)
  if prev_lang!=_dialogue_language:_voice.speak(_verdict_text(phase==3),Progress.get_language())
  _speech_ready=not _voice.playing
 else:
  _question_reveal=_reveal_caption(_question,shown if previous_question==_question.text else 0)
  if previous_question!=_question.text:
   _speech_ready=not _voice.speak(_question.text,Progress.get_language())
  else:
   _speech_ready=not _voice.playing
 var meter:=preload("res://SpeakingMeter.gd").new()
 meter.audio_player=_voice;meter.size_flags_horizontal=Control.SIZE_SHRINK_END;customer.voice.add_child(meter)
 _feedback=null
 if _pending_verdict_animate:
  _pending_verdict_animate=false
  _show_result(true)
 elif not _feedback_history.is_empty():
  _render_feedback_history(false)
  _restore_customer_verdict()
 _build_reference(left)
 var right:=UI.card_stack(split,true);UI.frame_card(right,"workspace")
 var title_row:=HBoxContainer.new();title_row.size_flags_horizontal=Control.SIZE_EXPAND_FILL;title_row.add_theme_constant_override("separation",10);right.add_child(title_row)
 var title:=_label(_tr("Dishwasher & Kitchen Dimensions","Dishwasher နှင့် မီးဖိုချောင် အတိုင်းအတာ","食洗機とキッチン寸法"),20,true);title.name="Stage5WorkspaceHeading";UI.decorate_heading(title,"plan");UI.inset_text(title);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;title.size_flags_vertical=Control.SIZE_SHRINK_CENTER;title_row.add_child(title)
 var attempts:=_label(Progress.failure_text(5,mistakes if _editor_preview else -1),14,true)
 attempts.name="FailedCheckCount"
 attempts.autowrap_mode=TextServer.AUTOWRAP_OFF
 title_row.add_child(attempts)
 if phase==3:
  var done_pill:=PanelContainer.new();done_pill.name="Stage5DoneBadge"
  var pill_style:=UI.box(Color("def7ec"),Color("85d7a7"),14,0);pill_style.set_border_width_all(1);pill_style.content_margin_left=12;pill_style.content_margin_right=12;pill_style.content_margin_top=4;pill_style.content_margin_bottom=4;pill_style.shadow_size=0
  done_pill.add_theme_stylebox_override("panel",pill_style);done_pill.size_flags_horizontal=Control.SIZE_SHRINK_END;done_pill.size_flags_vertical=Control.SIZE_SHRINK_CENTER;title_row.add_child(done_pill)
  var done_text:=_label("✓ 2 / 2 · "+_tr("Done","ပြီးစီး","完了"),12,true);done_text.autowrap_mode=TextServer.AUTOWRAP_OFF;done_text.add_theme_color_override("font_color",Color("146c43"));done_pill.add_child(done_text)
 elif phase==4:
  pass
 else:
  var step_label:=_label("%d / 2"%mini(phase,2),16,true);step_label.autowrap_mode=TextServer.AUTOWRAP_OFF;step_label.custom_minimum_size.x=55;step_label.size_flags_horizontal=Control.SIZE_SHRINK_END;title_row.add_child(step_label)
 if phase==3:
  _build_complete(right)
 elif phase==4:
  _build_error_review(right)
 elif phase==2:
  _build_dimension_exercise(right)
 else:
  _build_choices(right)
func _build_reference(parent: VBoxContainer) -> void:
 var reference:=UI.card_stack(parent,true);UI.frame_card(reference,"sidebar");reference.get_parent().name="Level5ReferenceFrame"
 var heading:=HBoxContainer.new();reference.add_child(heading)
 _reference_title=_label("",20,true);UI.reference_heading(_reference_title);_reference_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;heading.add_child(_reference_title)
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
 var grid:=GridContainer.new();grid.name="Level5DrawingChoices";grid.columns=3;grid.size_flags_vertical=Control.SIZE_EXPAND_FILL;grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL;grid.add_theme_constant_override("h_separation",12);grid.add_theme_constant_override("v_separation",9);parent.add_child(grid)
 var options: Array[Dictionary]=Mission.candidates(seed_value)
 for i in range(options.size()):
  var option: Dictionary=options[i]
  var button:=Button.new();button.name="Drawing_"+str(option.id);button.text="";button.size_flags_horizontal=Control.SIZE_EXPAND_FILL;button.size_flags_vertical=Control.SIZE_EXPAND_FILL;button.custom_minimum_size=Vector2(150,260);button.disabled=not _speech_ready;_style_card(button,drawing==option.id);button.pressed.connect(_choose_drawing.bind(str(option.id)));grid.add_child(button);_cards.append(button)
  var stack:=VBoxContainer.new();stack.mouse_filter=Control.MOUSE_FILTER_IGNORE;button.add_child(stack);stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);stack.offset_left=12;stack.offset_right=-12;stack.offset_top=12;stack.offset_bottom=-12;stack.add_theme_constant_override("separation",2)
  var badge:=_label("0%d"%(i+1),18,true);badge.mouse_filter=Control.MOUSE_FILTER_IGNORE;badge.add_theme_color_override("font_color",UI.TEAL);stack.add_child(badge)
  var plan:=Drawing.new();plan.specification=option.duplicate();plan.specification["hide_measurements"]=true;plan.size_flags_vertical=Control.SIZE_EXPAND_FILL;stack.add_child(plan)
  var foot:=HBoxContainer.new();foot.mouse_filter=Control.MOUSE_FILTER_IGNORE;stack.add_child(foot)
  var caption:=_label(_tr("Picture %d","ပုံ %d","図 %d")%(i+1),15,true);caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL;foot.add_child(caption)
  var indicator:=_label("○",22,true);indicator.name="SelectionIndicator";indicator.autowrap_mode=TextServer.AUTOWRAP_OFF;indicator.size_flags_horizontal=Control.SIZE_SHRINK_END;indicator.custom_minimum_size.x=28;indicator.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;indicator.mouse_filter=Control.MOUSE_FILTER_IGNORE;foot.add_child(indicator)
  _style_card(button,drawing==option.id)

func _all_dimensions_entered() -> bool:
 for k in Dimensions.KEYS:
  if not str(dimension_values.get(k,"")).strip_edges().is_valid_int():return false
 return true
func _first_unfilled_step(after_index: int) -> int:
 for offset in range(1,Dimensions.KEYS.size()):
  var idx: int=(after_index+offset)%Dimensions.KEYS.size()
  if not str(dimension_values.get(Dimensions.KEYS[idx],"")).strip_edges().is_valid_int():return idx
 return -1
func _build_dimension_exercise(parent: VBoxContainer) -> void:
 var key: String=Dimensions.KEYS[_calculation_step]
 var active_color: Color=ReasoningDrawing.STEP_COLORS.get(key,UI.TEAL)
 var tools:=HBoxContainer.new();tools.add_theme_constant_override("separation",10);parent.add_child(tools)
 var hint:=_label(_tr("Calculation %d / 5 · mm","တွက်ချက်မှု %d / 5 · mm","計算 %d / 5 · mm")%(_calculation_step+1),16,true);hint.size_flags_horizontal=Control.SIZE_EXPAND_FILL;hint.size_flags_vertical=Control.SIZE_SHRINK_CENTER;tools.add_child(hint)
 var body:=HBoxContainer.new();body.name="Phase2ExerciseBody";body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.size_flags_vertical=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",14);parent.add_child(body)
 _dimension_plan=ReasoningDrawing.new();_dimension_plan.name="Level5DimensionDrawing";_dimension_plan.active=key;_dimension_plan.answers=dimension_values.duplicate();_dimension_plan.reviewed=false;_dimension_plan.incorrect.clear();_dimension_plan.size_flags_horizontal=Control.SIZE_EXPAND_FILL;_dimension_plan.size_flags_vertical=Control.SIZE_EXPAND_FILL;body.add_child(_dimension_plan)
 var field:=LineEdit.new();field.name="Dimension_"+key;field.placeholder_text="? mm";field.text=str(dimension_values.get(key,""));field.editable=_speech_ready;field.alignment=HORIZONTAL_ALIGNMENT_CENTER;field.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_NUMBER;field.max_length=5;field.add_theme_font_override("font",UI.font(false,"en"));field.add_theme_font_size_override("font_size",18);field.add_theme_color_override("font_color",active_color);field.add_theme_color_override("font_placeholder_color",active_color.lerp(Color.WHITE,0.35));field.add_theme_stylebox_override("normal",UI.box(Color.WHITE,active_color,5,4));field.add_theme_stylebox_override("focus",UI.box(Color.WHITE,active_color,5,4));_dimension_plan.add_child(field);_dimension_fields[key]=field
 var summary_panel:=PanelContainer.new();summary_panel.name="Phase2SummaryPanel";summary_panel.custom_minimum_size=Vector2(188,0);summary_panel.size_flags_vertical=Control.SIZE_SHRINK_CENTER;summary_panel.add_theme_stylebox_override("panel",UI.box(Color("f7fbff"),Color("c4d9e8"),14,12));body.add_child(summary_panel)
 var summary_list:=VBoxContainer.new();summary_list.add_theme_constant_override("separation",8);summary_panel.add_child(summary_list)
 var summary_title:=_label("Your Answer",15,true);summary_title.name="Phase2SummaryHeading";summary_title.text="Your Answer";summary_title.add_theme_font_override("font",UI.font(true,"en"));summary_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;summary_list.add_child(summary_title)
 var summary_rule:=HSeparator.new();var summary_line:=StyleBoxLine.new();summary_line.color=Color("d5e4ef");summary_line.thickness=1;summary_rule.add_theme_stylebox_override("separator",summary_line);summary_list.add_child(summary_rule)
 var summary_labels: Dictionary={}
 for i in range(Dimensions.KEYS.size()):
  var step_key: String=Dimensions.KEYS[i]
  var step_color: Color=ReasoningDrawing.STEP_COLORS.get(step_key,UI.TEAL)
  var raw_val: String=str(dimension_values.get(step_key,"")).strip_edges()
  var is_current: bool=i==_calculation_step
  var row_btn:=Button.new();row_btn.name="Phase2SummaryRow_%d"%(i+1);row_btn.custom_minimum_size=Vector2(0,48);row_btn.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row_btn.disabled=not _speech_ready;row_btn.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND;row_btn.pressed.connect(_go_calculation.bind(i));summary_list.add_child(row_btn);_gate_buttons.append(row_btn)
  var row_fill:=step_color.lerp(Color.WHITE,0.91) if is_current else Color.WHITE
  var row_edge:=step_color if is_current else Color("9bb6d0")
  for st in ["normal","hover","pressed","focus","disabled"]:
   var s:=UI.box(step_color.lerp(Color.WHITE,0.92) if (st=="hover" and not is_current) else row_fill,step_color if (st=="hover" and not is_current) else row_edge,8,8);s.set_border_width_all(2 if is_current else 1);s.anti_aliasing=true;s.anti_aliasing_size=.65;s.shadow_size=0;row_btn.add_theme_stylebox_override(st,s)
  var row_box:=HBoxContainer.new();row_box.mouse_filter=Control.MOUSE_FILTER_IGNORE;row_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);row_box.offset_left=10;row_box.offset_right=-10;row_box.add_theme_constant_override("separation",10);row_btn.add_child(row_box)
  var badge:=CenterContainer.new()
  badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
  badge.custom_minimum_size=Vector2(32,32)
  badge.size_flags_vertical=Control.SIZE_SHRINK_CENTER
  row_box.add_child(badge)
  var fill:=step_color if is_current else step_color.lerp(Color.WHITE,.91)
  var circle:=TextureRect.new()
  circle.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
  circle.custom_minimum_size=Vector2(32,32)
  circle.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
  var disc:=Image.new()
  disc.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32"><circle cx="16" cy="16" r="14.75" fill="#%s" stroke="#%s" stroke-width="1.5"/></svg>'%[fill.to_html(false),step_color.to_html(false)],4)
  disc.generate_mipmaps()
  circle.texture=ImageTexture.create_from_image(disc)
  circle.mouse_filter=Control.MOUSE_FILTER_IGNORE
  badge.add_child(circle)
  var num:=_label(str(i+1),15,true)
  num.autowrap_mode=TextServer.AUTOWRAP_OFF
  num.custom_minimum_size=Vector2(32,32)
  num.mouse_filter=Control.MOUSE_FILTER_IGNORE
  num.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  num.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  num.add_theme_font_override("font",UI.font(true,"en"))
  num.add_theme_color_override("font_color",Color.WHITE if is_current else step_color.darkened(.2))
  badge.add_child(num)
  var val_lbl:=_label(raw_val if not raw_val.is_empty() else "—",17,true);val_lbl.name="Phase2SummaryValue_%d"%(i+1);val_lbl.mouse_filter=Control.MOUSE_FILTER_IGNORE;val_lbl.autowrap_mode=TextServer.AUTOWRAP_OFF;val_lbl.size_flags_horizontal=Control.SIZE_EXPAND_FILL;val_lbl.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;val_lbl.add_theme_color_override("font_color",step_color if not raw_val.is_empty() else Color("94a7b5"));row_box.add_child(val_lbl)
  summary_labels[step_key]=val_lbl
 var bottom_bar:=HBoxContainer.new();bottom_bar.name="Phase2BottomBar";bottom_bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL;bottom_bar.add_theme_constant_override("separation",10);parent.add_child(bottom_bar)
 var spacer:=Control.new();spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL;bottom_bar.add_child(spacer)
 var actions:=HBoxContainer.new();actions.name="Phase2ActionButtons";actions.size_flags_horizontal=Control.SIZE_SHRINK_END;actions.alignment=BoxContainer.ALIGNMENT_END;actions.add_theme_constant_override("separation",8);bottom_bar.add_child(actions)
 var action_btn:=UI.answer_button(_check_dimensions)
 action_btn.name="Phase2ActionButton";action_btn.disabled=not _speech_ready
 actions.add_child(action_btn);_gate_buttons.append(action_btn)
 field.text_changed.connect(func(value: String):
  var normalized:=_normalize_measurement(field,value)
  dimension_values[key]=normalized;_dimension_plan.answers=dimension_values.duplicate();_dimension_review.clear();_dimension_plan.reviewed=false;_dimension_plan.queue_redraw()
  field.add_theme_stylebox_override("normal",UI.box(Color.WHITE,active_color,5,4))
  var lbl: Label=summary_labels.get(key)
  if is_instance_valid(lbl):
   lbl.text=normalized if not normalized.is_empty() else "—"
   lbl.add_theme_color_override("font_color",active_color if not normalized.is_empty() else Color("94a7b5"))
  UI.style_answer_button(action_btn)
  _save_session()
 )
 field.text_submitted.connect(func(_value: String):_check_dimensions())
 _dimension_plan.resized.connect(_position_dimension_fields);_position_dimension_fields.call_deferred();_focus_answer.call_deferred()
func _normalize_measurement(field:LineEdit,value:String) -> String:
 var normalized:=value
 if value.is_valid_int():
  while normalized.length()>1 and normalized.begins_with("0"):normalized=normalized.substr(1)
 if normalized!=value:
  var caret:int=maxi(0,field.caret_column-(value.length()-normalized.length()))
  field.set_text(normalized);field.caret_column=caret
 return normalized
func _focus_answer() -> void:
 if phase!=2 or not _speech_ready or get_tree().paused:return
 var key: String=Dimensions.KEYS[_calculation_step]
 var field: LineEdit=_dimension_fields.get(key)
 if not is_instance_valid(field):return
 field.grab_focus()
 if not field.text.is_empty():field.select_all()
func _on_voice_finished() -> void:
 _set_speech_ready(true)
 if phase==3 and not _completion_shown:_complete_after_speech()
func _complete_after_speech() -> void:
 if _result_reveal!=null and _result_reveal.is_running():await _result_reveal.finished
 if not is_inside_tree() or phase!=3 or _completion_shown:return
 _show_completion()
func _set_speech_ready(ready: bool) -> void:
 _speech_ready=ready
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
func _clear_invalid_feedback() -> void:
 _feedback_history=_feedback_history.filter(func(item: Dictionary) -> bool:return str(item.get("kind",""))!="invalid")
func _go_calculation(index: int) -> void:
 if phase!=2 or not _speech_ready:return
 _clear_invalid_feedback()
 if is_instance_valid(_dimension_plan):_dimension_plan.stop_guides()
 _calculation_step=clampi(index,0,Dimensions.KEYS.size()-1);_save_session();_build()
func _validate_current_dimension() -> bool:
 var key: String=Dimensions.KEYS[_calculation_step]
 var value: String=str(dimension_values.get(key,"")).strip_edges()
 if not value.is_valid_int():
  _clear_invalid_feedback()
  _feedback_history.append({"correct":false,"kind":"invalid"})
  _show_result(true)
  _focus_answer();return false
 return true
func _check_dimensions() -> void:
 if phase!=2 or not _speech_ready:return
 # Commit the active field on the first click, including a pending IME edit.
 var active_key:String=Dimensions.KEYS[_calculation_step]
 var active:LineEdit=_dimension_fields[active_key]
 active.apply_ime()
 dimension_values[active_key]=active.text.strip_edges()
 if not _validate_current_dimension():return
 if _all_dimensions_entered():
  _evaluate_all_answers();return
 var next_missing: int=_first_unfilled_step(_calculation_step)
 if next_missing>=0:
  _go_calculation(next_missing);return
 _evaluate_all_answers()
func _evaluate_all_answers() -> void:
 _clear_invalid_feedback()
 _dimension_plan.stop_guides()
 _dimension_review=Dimensions.evaluate(dimension_values)
 if Mission.drawing_correct(drawing) and _dimension_review.correct:
  phase=3;_feedback_history.append({"correct":true,"kind":"plan"});_pending_verdict_animate=true;_save_session()
  if not _editor_preview:Progress.complete(5)
  _build()
 else:
  mistakes+=1
  if not _editor_preview:Progress.record_failed_check(5)
  phase=4;_feedback_history.append({"correct":false,"kind":"diff"});_pending_verdict_animate=true
  _save_session()
  _build()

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
 if phase!=1:return
 var choice: String=drawing
 if choice.is_empty():return
 phase=2
 _calculation_step=0
 _reference_index=0
 _save_session()
 _build()
func _error_item_title(index: int) -> String:
 match index:
  0:return _tr("1. Right cabinet","၁။ ညာဘက်ဗီရို","1. 右キャビネット")
  1:return _tr("2. Left cabinet","၂။ ဘယ်ဘက်ဗီရို","2. 左キャビネット")
  2:return _tr("3. Range hood","၃။ Hood အကျယ်","3. フード幅")
  3:return _tr("4. Half-wall","၄။ ခါးတစ်ဝက်နံရံ","4. 腰壁高さ")
  _:return _tr("5. Total wall height","၅။ နံရံ စုစုပေါင်းအမြင့်","5. 壁全体高さ")
func _make_error_item_card(index: int,key: String,wrong: bool,inline: bool=false) -> PanelContainer:
 var card:=PanelContainer.new();card.name="Level5ErrorCard_%s"%key;card.size_flags_horizontal=Control.SIZE_EXPAND_FILL;card.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
 var style:=UI.box(Color("fef2f2") if wrong else Color("ecfdf5"),Color("ef4444") if wrong else Color("86efac"),12,8)
 style.set_border_width_all(2 if wrong else 1);style.content_margin_left=12;style.content_margin_right=12;style.content_margin_top=8;style.content_margin_bottom=8;style.shadow_size=0
 card.add_theme_stylebox_override("panel",style)
 var entered: String=str(dimension_values.get(key,"")).strip_edges()
 var val_text: String="%s  %s"%[entered if not entered.is_empty() else "-","✕" if wrong else "✓"]
 var title:=_label(_error_item_title(index),12,true)
 title.add_theme_color_override("font_color",Color("991b1b") if wrong else Color("065f46"))
 var val_label:=_label(val_text,16,true)
 val_label.autowrap_mode=TextServer.AUTOWRAP_OFF
 val_label.add_theme_color_override("font_color",Color("dc2626") if wrong else Color("059669"))
 if inline:
  card.custom_minimum_size.y=50
  var row:=HBoxContainer.new();row.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.size_flags_vertical=Control.SIZE_SHRINK_CENTER;row.add_theme_constant_override("separation",8);card.add_child(row)
  title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;title.size_flags_vertical=Control.SIZE_SHRINK_CENTER;row.add_child(title)
  val_label.size_flags_horizontal=Control.SIZE_SHRINK_END;val_label.size_flags_vertical=Control.SIZE_SHRINK_CENTER;row.add_child(val_label)
 else:
  card.custom_minimum_size.y=68
  var col:=VBoxContainer.new();col.size_flags_vertical=Control.SIZE_SHRINK_CENTER;col.add_theme_constant_override("separation",4);card.add_child(col)
  col.add_child(title)
  col.add_child(val_label)
 return card
func _build_error_review(parent: VBoxContainer) -> void:
 var mismatches: Array=_dimension_review.get("mismatches",[])
 var drawing_ok: bool=Mission.drawing_correct(drawing)
 var ok_count: int=Dimensions.KEYS.size()-mismatches.size()
 var summary:=PanelContainer.new();summary.name="Level5ErrorSummaryCard"
 var sum_style:=UI.box(Color.WHITE,Color("cbe4f3"),14,10);sum_style.set_border_width_all(1);sum_style.content_margin_left=14;sum_style.content_margin_right=14;sum_style.shadow_size=0
 summary.add_theme_stylebox_override("panel",sum_style);parent.add_child(summary)
 var sum_row:=HBoxContainer.new();sum_row.add_theme_constant_override("separation",14);summary.add_child(sum_row)
 var sum_left:=VBoxContainer.new();sum_left.size_flags_horizontal=Control.SIZE_EXPAND_FILL;sum_left.add_theme_constant_override("separation",2);sum_row.add_child(sum_left)
 var sum_title:=_label(_tr("Check Result · %d / 5 Correct","စစ်ဆေးမှုရလဒ် · %d / 5 မှန်ကန်","確認結果 · %d / 5 正解")%ok_count,16,true)
 sum_title.add_theme_color_override("font_color",Color("123863"));sum_left.add_child(sum_title)
 var sub_text: String=_tr("The items highlighted in red need another look.","အနီရောင်ပြထားတဲ့ အကွက်တွေမှာ အတိုင်းအတာ လွဲနေပါတယ်။","赤色で示された項目を見直してください。")
 if not drawing_ok and mismatches.is_empty():
  sub_text=_tr("The selected dishwasher drawing needs another look.","ရွေးချယ်ထားတဲ့ Dishwasher ပုံစံ လွဲနေပါတယ်။","選択した食洗機の図面記号を見直してください。")
 elif not drawing_ok:
  sub_text=_tr("Both the dishwasher symbol and red measurements need another look.","Dishwasher ပုံစံနဲ့ အနီရောင်ပြထားတဲ့ အတိုင်းအတာတွေ လွဲနေပါတယ်။","食洗機の図面と赤色の寸法を見直してください。")
 var sum_sub:=_label(sub_text,13,false);sum_sub.add_theme_color_override("font_color",Color("64748b"));sum_left.add_child(sum_sub)
 var sum_right:=VBoxContainer.new();sum_right.size_flags_horizontal=Control.SIZE_SHRINK_END;sum_right.size_flags_vertical=Control.SIZE_SHRINK_CENTER;sum_right.add_theme_constant_override("separation",6);sum_row.add_child(sum_right)
 var dw_pill:=PanelContainer.new();dw_pill.name="Level5ErrorDishwasherBadge"
 var dw_style:=UI.box(Color("ecfdf5") if drawing_ok else Color("fef2f2"),Color("86efac") if drawing_ok else Color("ef4444"),10,0)
 dw_style.set_border_width_all(1);dw_style.content_margin_left=10;dw_style.content_margin_right=10;dw_style.content_margin_top=2;dw_style.content_margin_bottom=2;dw_style.shadow_size=0
 dw_pill.add_theme_stylebox_override("panel",dw_style);dw_pill.size_flags_horizontal=Control.SIZE_SHRINK_END;sum_right.add_child(dw_pill)
 var dw_lbl:=_label(_tr("Dishwasher symbol: %s","Dishwasher ပုံစံ: %s","食洗機図面: %s")%("✓" if drawing_ok else "✕"),12,true)
 dw_lbl.autowrap_mode=TextServer.AUTOWRAP_OFF;dw_lbl.add_theme_color_override("font_color",Color("059669") if drawing_ok else Color("dc2626"));dw_pill.add_child(dw_lbl)
 var track:=PanelContainer.new();track.custom_minimum_size=Vector2(210,12)
 var track_style:=UI.box(Color("fee2e2"),Color("fca5a5"),6,0);track_style.set_border_width_all(1);track_style.shadow_size=0
 track.add_theme_stylebox_override("panel",track_style);sum_right.add_child(track)
 var fill:=ColorRect.new();fill.color=Color("10b981");fill.size_flags_vertical=Control.SIZE_EXPAND_FILL;fill.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN;fill.custom_minimum_size.x=roundf(208.0*float(ok_count)/5.0)
 if ok_count>0:track.add_child(fill)
 var body:=HBoxContainer.new();body.name="Level5ErrorBody";body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.size_flags_vertical=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",14);parent.add_child(body)
 var cad_card:=PanelContainer.new();cad_card.name="Level5ErrorCadCard";cad_card.size_flags_horizontal=Control.SIZE_EXPAND_FILL;cad_card.size_flags_vertical=Control.SIZE_EXPAND_FILL;cad_card.size_flags_stretch_ratio=1.35
 var cad_style:=UI.box(Color.WHITE,Color("cbe4f3"),16,10);cad_style.set_border_width_all(1);cad_style.shadow_size=0
 cad_card.add_theme_stylebox_override("panel",cad_style);body.add_child(cad_card)
 var cad_col:=VBoxContainer.new();cad_col.size_flags_horizontal=Control.SIZE_EXPAND_FILL;cad_col.size_flags_vertical=Control.SIZE_EXPAND_FILL;cad_col.add_theme_constant_override("separation",4);cad_card.add_child(cad_col)
 var cad_head:=_label(_tr("Areas to review (red highlight)","မှားနေသော အပိုင်းများ (အနီရောင်ပြကွက်)","確認箇所（赤枠）"),13,true)
 cad_head.add_theme_color_override("font_color",Color("475569"));cad_col.add_child(cad_head)
 var plan:=ReasoningDrawing.new();plan.name="Level5ErrorDrawing";plan.answers=dimension_values.duplicate();plan.reviewed=true;plan.highlight_errors=true;plan.incorrect.assign(mismatches);plan.size_flags_horizontal=Control.SIZE_EXPAND_FILL;plan.size_flags_vertical=Control.SIZE_EXPAND_FILL;cad_col.add_child(plan)
 var cards_col:=VBoxContainer.new();cards_col.name="Level5ErrorGrid";cards_col.size_flags_horizontal=Control.SIZE_EXPAND_FILL;cards_col.size_flags_vertical=Control.SIZE_EXPAND_FILL;cards_col.size_flags_stretch_ratio=0.75;cards_col.alignment=BoxContainer.ALIGNMENT_BEGIN;cards_col.add_theme_constant_override("separation",8);body.add_child(cards_col)
 var grid:=GridContainer.new();grid.columns=2;grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL;grid.size_flags_vertical=Control.SIZE_SHRINK_BEGIN;grid.add_theme_constant_override("h_separation",8);grid.add_theme_constant_override("v_separation",8);cards_col.add_child(grid)
 for i in range(4):
  var k: String=Dimensions.KEYS[i]
  grid.add_child(_make_error_item_card(i,k,k in mismatches,false))
 var last_key: String=Dimensions.KEYS[4]
 cards_col.add_child(_make_error_item_card(4,last_key,last_key in mismatches,true))
 var bottom_bar:=HBoxContainer.new();bottom_bar.name="Level5ErrorBottomBar";bottom_bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL;bottom_bar.add_theme_constant_override("separation",10);parent.add_child(bottom_bar)
 var spacer:=Control.new();spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL;bottom_bar.add_child(spacer)
 var play_again:=UI.button(_tr("Play Again","ပြန်ကစားမည်","もう一度遊ぶ"),_restart_from_review,true,175,15)
 play_again.name="Level5PlayAgainButton";play_again.disabled=not _speech_ready;bottom_bar.add_child(play_again);_gate_buttons.append(play_again)
func _restart_from_review() -> void:
 if is_instance_valid(_voice):_voice.stop()
 if is_instance_valid(_question):_question.text=""
 _feedback_history.clear()
 _feedback=null
 _reference_index=0
 phase=1;drawing="";dimension_values.clear();_dimension_review.clear();_calculation_step=0;_elapsed=0.0;_launching_next=false;_completion_shown=false;_retry_feedback_pending=false;_pending_verdict_animate=false;seed_value=Mission.next_visit_seed(seed_value);_save_session();_build()

func _build_complete(parent: VBoxContainer) -> void:
 var banner:=PanelContainer.new();banner.name="Level5CompleteBanner"
 var banner_style:=UI.box(Color("e6f8ef"),Color("8fd7b6"),12,0);banner_style.set_border_width_all(1);banner_style.content_margin_left=12;banner_style.content_margin_right=12;banner_style.content_margin_top=6;banner_style.content_margin_bottom=6;banner_style.shadow_size=0
 banner.add_theme_stylebox_override("panel",banner_style);parent.add_child(banner)
 var banner_row:=HBoxContainer.new();banner_row.add_theme_constant_override("separation",10);banner.add_child(banner_row)
 var check_badge:=PanelContainer.new();var check_style:=UI.box(Color("197a43"),Color.TRANSPARENT,13,0);check_style.set_border_width_all(0);check_style.shadow_size=0;check_style.content_margin_left=0;check_style.content_margin_right=0;check_style.content_margin_top=0;check_style.content_margin_bottom=0
 check_badge.add_theme_stylebox_override("panel",check_style);check_badge.custom_minimum_size=Vector2(26,26);check_badge.size_flags_vertical=Control.SIZE_SHRINK_CENTER;banner_row.add_child(check_badge)
 var check_mark:=_label("✓",14,true);check_mark.add_theme_color_override("font_color",Color.WHITE);check_mark.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;check_mark.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;check_badge.add_child(check_mark)
 var complete_title:=_label(_tr("Stage 6 complete!","အဆင့် ၆ အောင်မြင်ပါပြီ။","ステージ6 クリア！"),18,true);complete_title.add_theme_color_override("font_color",Color("0f5132"));complete_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;complete_title.size_flags_vertical=Control.SIZE_SHRINK_CENTER;banner_row.add_child(complete_title)
 var cards_row:=HBoxContainer.new();cards_row.name="Level5CompleteCards";cards_row.size_flags_horizontal=Control.SIZE_EXPAND_FILL;cards_row.size_flags_vertical=Control.SIZE_EXPAND_FILL;cards_row.add_theme_constant_override("separation",14);parent.add_child(cards_row)
 var card_style:=UI.box(Color.WHITE,Color("cbe4f3"),16,8);card_style.set_border_width_all(1);card_style.shadow_size=4;card_style.shadow_offset=Vector2(0,3);card_style.shadow_color=Color(0.04,0.25,0.42,0.08)
 var drawing_card:=PanelContainer.new();drawing_card.name="Level5CompleteDrawingCard";drawing_card.size_flags_horizontal=Control.SIZE_EXPAND_FILL;drawing_card.size_flags_vertical=Control.SIZE_EXPAND_FILL;drawing_card.add_theme_stylebox_override("panel",card_style);cards_row.add_child(drawing_card)
 var plan:=ReasoningDrawing.new();plan.answers=dimension_values.duplicate();plan.reviewed=true;plan.size_flags_horizontal=Control.SIZE_EXPAND_FILL;plan.size_flags_vertical=Control.SIZE_EXPAND_FILL;drawing_card.add_child(plan)
 var studio_card:=PanelContainer.new();studio_card.name="Level5CompleteStudioCard";studio_card.size_flags_horizontal=Control.SIZE_EXPAND_FILL;studio_card.size_flags_vertical=Control.SIZE_EXPAND_FILL;studio_card.add_theme_stylebox_override("panel",card_style.duplicate());cards_row.add_child(studio_card)
 var studio_image:=TextureRect.new();studio_image.name="Level5StudioKitchenImage";studio_image.texture=load(STUDIO_KITCHEN_PATH) as Texture2D;studio_image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;studio_image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;studio_image.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS;studio_image.size_flags_horizontal=Control.SIZE_EXPAND_FILL;studio_image.size_flags_vertical=Control.SIZE_EXPAND_FILL;studio_card.add_child(studio_image)
 var summary:=PanelContainer.new();summary.name="Level5CompleteSummary"
 var summary_style:=UI.box(Color("f5fbff"),Color("c6e2f2"),10,0);summary_style.set_border_width_all(1);summary_style.content_margin_left=12;summary_style.content_margin_right=12;summary_style.content_margin_top=6;summary_style.content_margin_bottom=6;summary_style.shadow_size=0
 summary.add_theme_stylebox_override("panel",summary_style);parent.add_child(summary)
 var summary_label:=_label(_tr("✓ Correct! Both the dishwasher symbol and kitchen dimensions are correct.","✓ မှန်ပါတယ်။ Dishwasher သင်္ကေတနဲ့ မီးဖိုချောင်အတိုင်းအတာ နှစ်ခုလုံးကို မှန်ကန်စွာ ဖြေဆိုနိုင်ပါပြီ။","✓ 正解です。食洗機の記号とキッチンの寸法を正しく読み取れました。"),13,true);summary_label.add_theme_color_override("font_color",Color("174667"));summary.add_child(summary_label)
 var results:=UI.button(_tr("Show results","ရလဒ်ကြည့်မည်","結果を見る"),func():
  var award=find_child("Stage5CompleteOverlay",true,false)
  if award:award.show_award(),true,185,16)
 results.name="Level5ShowResults"
 results.disabled=true
 banner_row.add_child(results)
 UI.set_customer_feedback(_bubble,"correct")
 if not _voice.playing and (_result_reveal==null or not _result_reveal.is_running()):_complete_after_speech.call_deferred()
func _show_completion() -> void:
 if phase!=3 or _completion_shown or find_child("Stage5CompleteOverlay",true,false)!=null:return
 _completion_shown=true
 var popup:=preload("res://StageCompleteOverlay.gd").new()
 popup.name="Stage5CompleteOverlay"
 popup.stage_index=5
 var stars: int=3 if mistakes==0 else (2 if mistakes<=2 else 1)
 popup.result_override={"stars":stars,"seconds":maxi(1,ceili(_elapsed)),"mistakes":mistakes}
 popup.configure("","","View Levels","View Levels")
 popup.next_requested.connect(_go_levels)
 popup.home_requested.connect(_go_home)
 popup.levels_requested.connect(_go_levels)
 popup.retry_requested.connect(_retry)
 add_child(popup)
 find_child("Level5ShowResults",true,false).disabled=false
func _go_home() -> void:
 _save_session();get_tree().paused=false;Progress.show_home_on_open=true;Progress.show_levels_on_open=false;get_tree().change_scene_to_file("res://GameMenu.tscn")
func _verdict_text(correct: bool,kind: String="") -> String:
 if kind=="invalid":
  return _tr("Please enter a measurement in mm.","အတိုင်းအတာကို ဂဏန်းနဲ့ ဖြည့်ပေးပါ။","寸法を数字で入力してください。")
 if correct:
  return _tr("Thank you for working out my kitchen plan.","ကျွန်မ မီးဖိုချောင်အတွက် တွက်ချက်ပေးလို့ ကျေးဇူးတင်ပါတယ်။","キッチンの計画を考えてくださってありがとうございます。")
 return _tr("Something is a little different.","နည်းနည်းလေးလွဲနေသလိုပဲနော်။","少し違うところがありますね。")
func _show_result(animate_new: bool=false) -> void:
 if _feedback_history.is_empty():return
 var entry: Dictionary=_feedback_history.back()
 var correct: bool=bool(entry.get("correct",false))
 var kind: String=str(entry.get("kind",""))
 if _result_reveal!=null:_result_reveal.kill()
 _render_feedback_history(animate_new)
 if animate_new:
  var message:=_verdict_text(correct,kind)
  _speech_ready=not _voice.speak(message,Progress.get_language())
  if correct and _speech_ready:_complete_after_speech.call_deferred()
  if correct:
   get_tree().create_timer(1.0,false).timeout.connect(func():
    if is_instance_valid(_bubble):UI.set_customer_feedback(_bubble,"neutral"))
 UI.set_customer_feedback(_bubble,"correct" if correct else "incorrect")
func _restore_customer_verdict() -> void:
 var state: String="neutral"
 if phase in [3,4] and not _feedback_history.is_empty():state="correct" if bool(_feedback_history.back().get("correct",false)) else "incorrect"
 UI.set_customer_feedback(_bubble,state,false)
func _render_feedback_history(animate_new: bool) -> void:
 if not is_instance_valid(_feedback_rows):return
 for child in _feedback_rows.get_children():
  _feedback_rows.remove_child(child);child.queue_free()
 _feedback_rows.visible=not _feedback_history.is_empty()
 for i in range(_feedback_history.size()):
  var item: Dictionary=_feedback_history[i]
  var correct: bool=bool(item.get("correct",false))
  var message:=_verdict_text(correct,str(item.get("kind","")))
  _feedback=UI.label(message,16,false)
  _feedback.name="Level5ResultMessage_%d"%i
  _feedback.set_meta("locale_ignore",true)
  UI.style_dialogue_label(_feedback,Progress.get_language())
  _feedback.add_theme_color_override("font_color",Color("167044") if correct else Color("b91c1c"))
  var entry:=VBoxContainer.new();entry.add_theme_constant_override("separation",8)
  _feedback_rows.add_child(entry)
  var separator:=HSeparator.new();separator.name="Level5FeedbackDivider_%d"%i
  var rule:=StyleBoxLine.new();rule.color=Color("75bd9a") if correct else Color("eb6a77");rule.thickness=1
  separator.add_theme_stylebox_override("separator",rule);entry.add_child(separator);entry.add_child(_feedback)
  if animate_new and i==_feedback_history.size()-1:_result_reveal=_reveal_caption(_feedback)
 if is_instance_valid(_feedback) and is_instance_valid(_dialogue_scroll):
  _scroll_latest_feedback.call_deferred()
func _scroll_latest_feedback() -> void:
 var scroller:=_dialogue_scroll
 await get_tree().process_frame
 await get_tree().process_frame
 if not is_instance_valid(scroller) or scroller!=_dialogue_scroll:return
 if phase not in [3,4]:
  scroller.scroll_vertical=0
  return
 var bar:=scroller.get_v_scroll_bar()
 var target: int=maxi(0,int(bar.max_value-bar.page))
 create_tween().tween_property(scroller,"scroll_vertical",target,0.25).set_trans(Tween.TRANS_SINE)
func _reveal_caption(caption: Label,shown: int=0) -> Tween:
 caption.visible_characters_behavior=TextServer.VC_CHARS_AFTER_SHAPING
 var total: int=caption.get_total_character_count()
 if shown<0 or shown>=total:
  caption.visible_characters=-1
  return null
 caption.visible_characters=shown
 var reveal:=create_tween().bind_node(caption)
 reveal.tween_property(caption,"visible_characters",total,clampf(float(total-shown)/34.0,0.25,6.0))
 reveal.tween_callback(func():
  if is_instance_valid(caption):caption.visible_characters=-1
 )
 return reveal
func _save_session() -> void:
 if _editor_preview or _session_save_suspended:return
 var save_phase: int=1 if phase==4 else phase
 var save_drawing: String="" if phase==4 else drawing
 var save_dims: Dictionary={} if phase==4 else dimension_values
 Progress.save_dishwasher_state({"version":7,"phase":save_phase,"drawing":save_drawing,"dimensions":save_dims,"seed":seed_value,"mistakes":mistakes})
func _suspend_session_save() -> void:_session_save_suspended=true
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
 _retry()
func _retry() -> void:
 if is_instance_valid(_voice):_voice.stop()
 if is_instance_valid(_question):_question.text=""
 phase=1;drawing="";dimension_values.clear();_dimension_review.clear();_feedback_history.clear();_calculation_step=0;mistakes=0;_elapsed=0.0;_launching_next=false;_completion_shown=false;_retry_feedback_pending=false;_pending_verdict_animate=false;seed_value=Mission.next_visit_seed(seed_value);_save_session();_build()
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
 menu.resume_requested.connect(func():
  get_tree().paused=false
  menu.queue_free()
  _pause_menu=null
  if _dialogue_language!=Progress.get_language():_build()
  _focus_answer.call_deferred())
 _pause_menu=menu;add_child(menu);get_tree().paused=true
