extends Control

# Stage 3: two image choices, then eight directly selected Japanese component names.
# Completion requires both layout questions and all eight component answers.
const UI = preload("res://KitchenUI.gd")
const Progress = preload("res://GameProgress.gd")
const StageRating = preload("res://StageRating.gd")
const UI_THEME: Theme = preload("res://WebBilingualTheme.tres")
const PORTRAIT: Texture2D = preload("res://customer_portrait_ui.png")
const IMAGES_Q1: Array[Texture2D] = [preload("res://Stage3Assets/Original/type_0.jpeg"), preload("res://Stage3Assets/Original/type_1.jpeg"), preload("res://Stage3Assets/Original/type_2.jpeg"), preload("res://Stage3Assets/Original/type_3.jpeg"), preload("res://Stage3Assets/Original/type_4.jpeg")]
const IMAGES_Q2: Array[Texture2D] = [preload("res://Stage3Assets/Original/detail_0.jpeg"), preload("res://Stage3Assets/Original/detail_1.jpeg"), preload("res://Stage3Assets/Clear/float.webp"), preload("res://Stage3Assets/Original/detail_3.jpeg")]
const BG := Color("dff7ff")
const PANEL := UI.PANEL
const TEXT := UI.INK
const SUBTEXT := UI.MUTED
const BLUE := Color("00bfff")
const GREEN := Color("00bfff")
const OUTLINE := Color("b9e5f3")
const Parts = preload("res://Stage3Assets/Model/JapaneseParts.gd")
const Model = preload("res://Stage3Assets/Model/KitchenModel.gd")
const AnswerPopover = preload("res://Stage3Assets/Model/PartAnswerPopover.gd")
const Speech = preload("res://CustomerSpeech.gd")
const PlanOverlay=preload("res://Stage3Assets/ReferencePlanOverlay.gd")
const QUESTIONS := {
	"jp":["図面のとおりにキッチンを設置する場合、どのレイアウトが適していますか？","コンロの後ろに壁がある場合、レンジフードはどのように設置されますか？","それぞれのパーツの名前を教えてもらえますか？"],
	"mm":["Drawing ထဲကအတိုင်း မီးဖိုချောင်တပ်ဆင်မယ်ဆိုရင် ဘယ်ပုံစံက သင့်တော်မလဲ။","မီးဖိုအနောက်မှာ နံရံရှိမယ်ဆိုရင် အငွေ့စုပ်စက်က ဘယ်လိုအနေအထားရှိမလဲ။","အစိတ်အပိုင်းတစ်ခုချင်းစီရဲ့ နာမည်တွေကို ပြောပြပေးနိုင်မလား။"],
	"en":["If we install the kitchen as shown in the drawing, which kitchen layout would be suitable?","If there is a wall behind the stove, how would the range hood be positioned?","Could you tell me the names of the individual parts?"]
}


var current_lang: String = "jp"
var step: int = 0 # 0 = S-Class type, 1 = wall layout, 2..9 = identify eight components, 10 = completed
var last_wrong: bool = false
var _launching_next: bool = false
var _session_save_suspended: bool = false
var _left_dialogue: VBoxContainer
var _answer_area: VBoxContainer
var _pause_menu: Control
var _progress_bar: ProgressBar
var _feedback: Label
var _feedback_panel: PanelContainer
var _customer_bubble: PanelContainer
var _answer_state: String="neutral"
var _card_texture_cache: Dictionary = {}
var _last_phase: int=-1
var _transitioning: bool=false
var _transition_tween: Tween
var _parts_answers: Array[String]=["","","","","","","",""]
var _parts_solved: Array[bool]=[false,false,false,false,false,false,false,false]
var _parts_submitted: Array[bool]=[false,false,false,false,false,false,false,false]
var _parts_states: Array[String]=["","","","","","","",""]
var _answer_popover: Control
var _feedback_revision: int=0
var _popup_revision: int=0
var _hover_block_until: int=0
var _hover_revision: int=0
var _parts_count_label: Label
var _finish_parts_button: Button
var _awaiting_confirmation: bool=false
var _part_checklist: Array[Button]=[]
var _challenge_count: Label
var _parts_model: Control
var _parts_selected: int=0
var _model_pose: Dictionary={}
var _parts_message: String=""
var _speech_ready: bool=false
var _stage_choice_buttons: Array[Button]=[]
var _speech: Control


func _process(delta: float) -> void:
	if _speech_ready and not _transitioning:StageRating.advance(3,delta)


func _ready() -> void:
	theme = UI.make_theme()
	current_lang = Progress.get_language()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if Progress.resume_stage()!=3: Progress.open_stage(3)
	step=Progress.kitchen_step()
	_awaiting_confirmation=Progress.kitchen_confirmation_pending()
	var saved:=Progress.kitchen_parts()
	_parts_answers.assign(saved.answers)
	_parts_solved.assign(saved.solved)
	_parts_submitted.assign(saved.submitted)
	for i in range(Parts.COUNT):
		if _parts_submitted[i]:_parts_states[i]="saved"
	if step<Parts.CHALLENGE_STEPS or _awaiting_confirmation:StageRating.begin(3)
	_refresh()


func _style(background: Color, border: Color = OUTLINE, radius: int = 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = background
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.anti_aliasing=true
	s.anti_aliasing_size=1.0
	s.corner_detail=20
	s.set_content_margin_all(11)
	return s


func _label(t: String, font_size: int = 17, color: Color = TEXT, wrap_text: bool = true) -> Label:
	var l := Label.new()
	l.text = LocaleManager.text(t)
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap_text else TextServer.AUTOWRAP_OFF
	return l


func _clear() -> void:
	if is_instance_valid(_speech):_speech.stop()
	_speech=null
	_speech_ready=false
	_stage_choice_buttons.clear()
	if is_instance_valid(_parts_model):_model_pose=_parts_model.view_state()
	_parts_model=null
	_answer_popover=null
	_finish_parts_button=null
	_part_checklist.clear()
	_feedback_revision+=1
	_popup_revision+=1
	_hover_revision+=1
	_answer_state="neutral"
	last_wrong=false
	if _transition_tween and _transition_tween.is_valid():_transition_tween.kill()
	_transitioning=false
	for child in get_children():
		remove_child(child)
		child.queue_free()


func _refresh(resume:=false) -> void:
	UI.refresh_language_theme(self)
	_clear()
	var completed: bool=step>=Parts.CHALLENGE_STEPS and not _awaiting_confirmation
	if completed:
		_settle_attempt()
		if not Progress.kitchen_attempt_passed():
			UI.background(self,true)
			_show_attempt_review()
			return
	var page := UI.page(self,3,"S-Class Kitchen Selection",_open_game_menu,_change_lang,_retry_stage)
	var split:=UI.workspace_split(page)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 6.5
	left.add_theme_constant_override("separation",18)
	split.add_child(left)
	var customer := UI.customer(left)
	_customer_bubble=customer.bubble
	customer.question.text = UI.bullet_text(_question_text())
	customer.bubble.custom_minimum_size.y = 0
	_speech=Speech.new()
	customer.voice.add_child(_speech)
	_speech.dialogue_started.connect(func():_set_speech_ready(false))
	_speech.dialogue_finished.connect(func():_set_speech_ready(true))
	customer.question.visible_characters_behavior=TextServer.VC_CHARS_AFTER_SHAPING
	customer.question.visible_characters=-1 if completed or resume else 0
	if not completed and not resume:_begin_question_speech.call_deferred(_speech,customer.question,Speech.voice_path(current_lang,mini(step,2)))
	UI.set_customer_feedback(_customer_bubble,_answer_state)
	var reference := UI.card_stack(left,true)
	UI.frame_card(reference,"sidebar")
	reference.get_parent().name="Stage3ReferenceCard"
	reference.add_theme_constant_override("separation",5)
	_reference_tile(reference)
	if step>=2:
		var checklist:=GridContainer.new()
		checklist.columns=4
		checklist.name="Stage3PartChecklist"
		checklist.add_theme_constant_override("h_separation",8)
		checklist.add_theme_constant_override("v_separation",3)
		reference.add_child(checklist)
		for i in range(Parts.COUNT):
			var item:=Button.new()
			item.pressed.connect(_select_part.bind(i))
			item.custom_minimum_size=Vector2(0,30)
			item.alignment=HORIZONTAL_ALIGNMENT_LEFT
			item.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
			item.set_meta("custom_surface",true)
			item.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			item.icon=UI.icon("pencil",18)
			item.icon_alignment=HORIZONTAL_ALIGNMENT_RIGHT
			item.expand_icon=true
			item.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			item.add_theme_constant_override("icon_max_width",15)
			item.add_theme_constant_override("h_separation",5)
			item.clip_text=true
			item.toggle_mode=true
			item.disabled=not _speech_ready
			item.mouse_entered.connect(_hover_checklist_part.bind(i))
			item.mouse_exited.connect(_hover_checklist_part.bind(-1))
			item.name="Stage3PartProgress%d"%(i+1)
			item.set_meta("locale_ignore",true)
			item.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			checklist.add_child(item)
			_part_checklist.append(item)
			_style_part_entry(i)
	var right := UI.card_stack(split,true)
	UI.frame_card(right,"workspace")
	right.get_parent().name="Stage3AnswerCard"
	right.get_parent().size_flags_stretch_ratio = 13.5
	var heading:=HBoxContainer.new()
	heading.add_theme_constant_override("separation",12)
	right.add_child(heading)
	var title:=UI.label("Kitchen Selection" if step<2 else "Kitchen Parts",20,true)
	title.name="Stage3WorkspaceHeading"
	UI.decorate_heading(title)
	UI.inset_text(title)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	heading.add_child(UI.retry_badge(3))
	_feedback_panel=PanelContainer.new()
	_feedback_panel.name="Stage3AnswerFeedback"
	_feedback_panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_feedback_panel.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	heading.add_child(_feedback_panel)
	_feedback=UI.label("",16,true)
	_feedback.name="Stage3AnswerFeedbackText"
	_feedback.set_meta("locale_ignore",true)
	_feedback.autowrap_mode=TextServer.AUTOWRAP_OFF
	_feedback.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_feedback_panel.add_child(_feedback)
	_feedback_panel.hide()
	var guidance:=UI.workspace_guidance("Select a kitchen and identify its components.")
	guidance.name="Stage3WorkspaceGuidance"
	right.add_child(guidance)
	var phase:=mini(step,2)
	var phases:=HBoxContainer.new()
	phases.name="Stage3Sections"
	phases.add_theme_constant_override("separation",8)
	right.add_child(phases)
	for i in range(3):
		var chip:=PanelContainer.new()
		chip.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		chip.custom_minimum_size.y=46
		var active:=i==phase
		var blue:=Color("086be3")
		var face:=UI.box(blue if active else Color.WHITE,blue if active else Color("b4cfeb"),8,3)
		face.set_border_width_all(2)
		face.shadow_size=0
		chip.add_theme_stylebox_override("panel",face)
		phases.add_child(chip)
		var row:=HBoxContainer.new()
		row.alignment=BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation",10)
		chip.add_child(row)
		var number:=UI.inline_label(str(i+1),15,true)
		number.custom_minimum_size=Vector2(28,28)
		number.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		number.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		number.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		var badge:=UI.box(Color.WHITE if active else Color("e0edfa"),Color.TRANSPARENT,5,0)
		badge.set_border_width_all(0)
		badge.shadow_size=0
		number.add_theme_stylebox_override("normal",badge)
		number.add_theme_color_override("font_color",blue if active else Color("395b82"))
		row.add_child(number)
		var caption:=UI.label(_phase_name(i),15,true)
		caption.name="Stage3SectionCaption%d"%i
		caption.autowrap_mode=TextServer.AUTOWRAP_OFF
		caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		if i==phase:caption.add_theme_color_override("font_color",Color.WHITE)
		row.add_child(caption)
	_answer_area = VBoxContainer.new()
	_answer_area.add_theme_constant_override("separation",14)
	_answer_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(_answer_area)
	if step<2: _draw_choices()
	else: _draw_parts()
	var progress := HBoxContainer.new()
	progress.add_theme_constant_override("separation",12)
	right.add_child(progress)
	progress.add_child(UI.inline_label("Challenge progress",14,true))
	_progress_bar = ProgressBar.new()
	_progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_progress_bar.custom_minimum_size.y = 10
	_progress_bar.max_value = Parts.CHALLENGE_STEPS
	_progress_bar.value = maxi(0,Progress.kitchen_answered_count()-1) if _answer_state=="correct" else Progress.kitchen_answered_count()
	_progress_bar.show_percentage = false
	_progress_bar.add_theme_stylebox_override("background",UI.box(Color("aeddf1"),Color.TRANSPARENT,5,0))
	_progress_bar.add_theme_stylebox_override("fill",UI.box(UI.TEAL,Color.TRANSPARENT,5,0))
	progress.add_child(_progress_bar)
	if _answer_state=="correct":create_tween().tween_property(_progress_bar,"value",step,0.42).set_trans(Tween.TRANS_SINE)
	_challenge_count=UI.inline_label("%d / %d"%[Progress.kitchen_answered_count(),Parts.CHALLENGE_STEPS],14,true)
	progress.add_child(_challenge_count)
	if _last_phase>=0 and _last_phase!=phase:_enter_phase(right.get_parent())
	_last_phase=phase
	if resume:_set_speech_ready(true)
	if completed:
		_set_speech_ready(false)
		_show_completion()

func _style_part_entry(index: int) -> void:
	var item: Button=_part_checklist[index]
	var saved: bool=_parts_submitted[index]
	item.text=str(index+1)+" · "+(_parts_answers[index] if saved else "—")
	item.tooltip_text=item.text if saved else str(index+1)+" · "+UI.text("Not answered")
	item.add_theme_font_override("font",UI.font_for_text(item.text,true))
	item.add_theme_font_size_override("font_size",14)
	var ink: Color=Color("175b43") if saved else Color("174c6b")
	var edge: Color=Color("32876a") if saved else Color("508cb0")
	var base: Color=Color("dff4e9") if saved else Color("f5fbff")
	for state in ["normal","hover","pressed","disabled"]:
		var fill: Color=base
		var border: Color=edge
		match state:
			"hover":
				fill=Color("c7eddb") if saved else Color("dbeffc")
				border=Color("187354") if saved else Color("087eae")
			"pressed":
				fill=Color("b3e1cc") if saved else Color("c1e5fa")
				border=Color("17684d") if saved else Color("066590")
			"disabled":
				fill=base.lerp(Color("e7edf0"),.28)
		var frame:=UI.box(fill,border,7,0)
		frame.set_border_width_all(2)
		frame.shadow_size=0
		frame.anti_aliasing=true
		frame.anti_aliasing_size=1.0
		frame.corner_detail=16
		frame.content_margin_left=7;frame.content_margin_right=7
		frame.content_margin_top=2;frame.content_margin_bottom=2
		item.add_theme_stylebox_override(state,frame)
	var focus:=UI.box(Color.TRANSPARENT,Color("087eae"),7,0)
	focus.set_border_width_all(2)
	focus.shadow_size=0
	item.add_theme_stylebox_override("focus",focus)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
		item.add_theme_color_override(state,ink)
	item.add_theme_color_override("font_disabled_color",ink.lerp(UI.MUTED,.25))
	for state in ["icon_normal_color","icon_hover_color","icon_pressed_color","icon_focus_color","icon_hover_pressed_color","icon_disabled_color"]:
		item.add_theme_color_override(state,edge)
	# Keep full answer text and a distinct edit affordance without growing the grid.
	var item_ref: WeakRef=weakref(item)
	var fit:=func():
		var live_item: Button=item_ref.get_ref() as Button
		if live_item==null or live_item.size.x<30:return
		live_item.add_theme_font_size_override("font_size",UI.fitted_caption_size(live_item.text,live_item.get_theme_font("font"),14,live_item.size.x-36,10))
	if not item.has_meta("answer_fit"):
		item.set_meta("answer_fit",true)
		item.resized.connect(fit)
	fit.call_deferred()

func _set_speech_ready(ready: bool) -> void:
	_speech_ready=ready
	for button in _stage_choice_buttons:
		if is_instance_valid(button):button.disabled=not ready
	for i in range(_part_checklist.size()):
		var button:=_part_checklist[i]
		if is_instance_valid(button):button.disabled=not ready
	if is_instance_valid(_finish_parts_button):_finish_parts_button.disabled=not ready

func _hover_checklist_part(which: int) -> void:
	if not is_instance_valid(_parts_model) or not _speech_ready:return
	if which<0:
		_hover_revision+=1
		if not is_instance_valid(_answer_popover) or not _answer_popover.visible:
			_parts_model.review_part(-1)
			_sync_checklist_selection(-1)
		_parts_model.set_hovered(-1)
	elif _parts_submitted[which]:
		if not is_instance_valid(_answer_popover) or not _answer_popover.visible:_review_part_location(which)
	else:
		_parts_model.review_part(-1)
		var same: bool=_parts_model.hovered==which
		_parts_model.set_hovered(which)
		if same:_hover_model_part(which)

func _hover_model_part(which: int) -> void:
	_hover_revision+=1
	if which<0 or which>=Parts.COUNT or _parts_submitted[which]:return
	if not _speech_ready or _transitioning or Time.get_ticks_msec()<_hover_block_until:return
	if not is_instance_valid(_parts_model) or _parts_model._pressed or _parts_model._panning or _parts_model.reviewed_part>=0:return
	var revision:=_hover_revision
	get_tree().create_timer(0.15,false).timeout.connect(func():
		if revision==_hover_revision and _speech_ready and not _transitioning:_open_answer(which,true)
	)

func _review_part_location(which: int) -> void:
	if not _speech_ready or _transitioning or not is_instance_valid(_parts_model):return
	_close_answer()
	_parts_model.review_part(which)
	_sync_checklist_selection(which)

func _sync_checklist_selection(which: int) -> void:
	for i in range(_part_checklist.size()):
		_part_checklist[i].set_pressed_no_signal(i==which)

func _begin_question_speech(speech: Control, caption: Label, path: String) -> void:
	if not is_inside_tree():return
	await get_tree().process_frame
	while is_instance_valid(speech) and speech==_speech and _transitioning:
		await get_tree().process_frame
	if not is_instance_valid(speech) or speech!=_speech or not speech.is_inside_tree():return
	speech.start(caption,path)

func _reference_tile(parent: VBoxContainer) -> void:
	var title:=UI.label("Reference Plan",18,true)
	UI.reference_heading(title)
	parent.add_child(title)
	var plan:=PlanOverlay.PlanView.new()
	plan.passive=true
	plan.name="Stage3ReferencePlan"
	plan.texture=preload("res://Refrence image.png")
	plan.size_flags_vertical=Control.SIZE_EXPAND_FILL
	plan.custom_minimum_size=Vector2(160,100)
	plan.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var open:=UI.button("",_open_reference,false,160,12)
	open.name="Stage3ReferenceOpen"
	open.set_meta("custom_surface",true)
	open.tooltip_text=_tr("Click to enlarge","နှိပ်၍ အကြီးချဲ့ကြည့်ပါ","クリックして拡大")
	open.custom_minimum_size.y=100
	UI.Gloss.disable_button(open)
	for state in ["normal","hover","pressed","focus"]:
		var frame:=UI.reference_surface()
		open.add_theme_stylebox_override(state,frame)
	open.add_theme_stylebox_override("focus",StyleBoxEmpty.new())
	open.size_flags_vertical=Control.SIZE_EXPAND_FILL
	parent.add_child(open)
	open.add_child(plan)
	plan.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plan.offset_left=7;plan.offset_top=7;plan.offset_right=-7;plan.offset_bottom=-7

func _open_reference() -> void:
	if find_child("Stage3ReferenceOverlay",true,false)!=null:return
	var overlay:=PlanOverlay.new()
	add_child(overlay)

func _tr(en: String, mm: String, jp: String) -> String:
	return {"en":en,"mm":mm,"jp":jp}.get(current_lang,en)

func _phase_name(index: int) -> String:
	return [
		_tr("Kitchen type","မီးဖိုချောင်ပုံစံ","キッチンタイプ"),
		_tr("Layout detail","ပုံစံအသေးစိတ်","レイアウト詳細"),
		_tr("Components","အစိတ်အပိုင်းများ","部材の選択")
	][index]

func _retry_stage() -> void:
	if Progress.kitchen_retry_available():Progress.record_retry(3)
	StageRating.begin(3,true)
	Progress.open_stage(3)
	step=0
	_awaiting_confirmation=false
	last_wrong=false
	_answer_state="neutral"
	_last_phase=-1
	_parts_answers.assign(["","","","","","","",""])
	_parts_solved.assign([false,false,false,false,false,false,false,false])
	_parts_submitted.assign([false,false,false,false,false,false,false,false])
	_parts_states.assign(["","","","","","","",""])
	_parts_message=""
	_parts_model=null
	_model_pose.clear()
	_refresh()

func _enter_phase(card: Control) -> void:
	# Keep the workspace visible; no blocking section announcement or extra labels.
	_transitioning=true
	card.modulate.a=0.65
	_transition_tween=create_tween()
	_transition_tween.tween_property(card,"modulate:a",1.0,0.18)
	_transition_tween.finished.connect(func():_transitioning=false)


func _question_text() -> String:
	return QUESTIONS[current_lang][mini(step,2)]

# Card artwork is deliberately prepared at modest native resolution rather than
# shrinking 1448px line art to ~210px with only one bilinear sample. Generate
# mipmaps at runtime so small diagonal lines stay continuous on Godot desktop/Web.
# Cached across question transitions; does not affect selection or answer logic.
func _card_texture_for_screen(source: Texture2D) -> Texture2D:
	var id: int = source.get_instance_id()
	if _card_texture_cache.has(id):
		return _card_texture_cache[id] as Texture2D
	var img: Image = source.get_image()
	if img != null and not img.is_empty():
		if not img.has_mipmaps():
			var result: Error = img.generate_mipmaps()
			if result != OK:
				_card_texture_cache[id] = source
				return source
		var mipped: ImageTexture = ImageTexture.create_from_image(img)
		_card_texture_cache[id] = mipped
		return mipped
	_card_texture_cache[id] = source
	return source


func _draw_choices() -> void:
	# Use the original source illustrations in the supplied reference order.
	var labels: Array[String] = []
	var textures: Array[Texture2D] = []
	if step == 0:
		labels = ["I型", "L型", "対面", "II型", "アイランド"]
		textures = IMAGES_Q1
	else:
		labels = ["フルフラット", "耐力壁", "フロート", "ラウンドアクセス"]
		textures = IMAGES_Q2

	var surface := PanelContainer.new()
	surface.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	surface.add_theme_stylebox_override("panel", _style(Color.WHITE, OUTLINE, 12))
	_answer_area.add_child(surface)

	var cards := GridContainer.new()
	# Desktop: all the choices on one row. Small windows wrap rather than scroll sideways.
	var viewport_width: float = get_viewport_rect().size.x
	cards.columns = labels.size() if viewport_width >= 1100.0 else mini(3, labels.size())
	cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards.add_theme_constant_override("h_separation", 11)
	cards.add_theme_constant_override("v_separation", 12)
	surface.add_child(cards)

	for i in range(labels.size()):
		var option := Button.new()
		option.text = ""
		option.custom_minimum_size = Vector2(128, 260 if step==1 else 240)
		option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		option.add_theme_stylebox_override("normal", _style(Color.WHITE, OUTLINE, 9))
		var hover_style:=_style(Color("eef9f5"),UI.TEAL,9)
		hover_style.set_border_width_all(2)
		option.add_theme_stylebox_override("hover",hover_style)
		option.add_theme_stylebox_override("pressed", _style(Color("f7faff"), Color("b5c6d9"), 9))
		option.add_theme_stylebox_override("focus",UI.box(Color.TRANSPARENT,UI.TEAL,12,0))
		option.focus_mode = Control.FOCUS_ALL
		option.name = "KitchenChoice%d" % i
		option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		cards.add_child(option)

		var option_col := VBoxContainer.new()
		option_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		option_col.add_theme_constant_override("separation", 6)
		option.add_child(option_col)
		option_col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		option_col.offset_left = 5
		option_col.offset_top = 5
		option_col.offset_right = -5
		option_col.offset_bottom = -6

		var pic := TextureRect.new()
		pic.texture = _card_texture_for_screen(textures[i])
		pic.custom_minimum_size.y = 188
		pic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pic.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		# Show the whole image; DO NOT stretch-cover or cut away the hood/cabinets.
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if step==1:
			# Keep low-resolution originals at a readable, bounded display size.
			var slot:=Control.new()
			slot.mouse_filter=Control.MOUSE_FILTER_IGNORE
			slot.custom_minimum_size.y=188
			slot.size_flags_vertical=Control.SIZE_EXPAND_FILL
			option_col.add_child(slot)
			pic.custom_minimum_size=Vector2.ZERO
			slot.add_child(pic)
			var fit:=func():
				if not is_instance_valid(pic) or not is_instance_valid(slot):return
				var aspect:=float(pic.texture.get_width())/float(pic.texture.get_height())
				var width:=minf(minf(slot.size.x,220.0),minf(slot.size.y,147.0)*aspect)
				pic.size=Vector2(width,width/aspect)
				pic.position=(slot.size-pic.size)*0.5
			slot.resized.connect(fit)
			fit.call_deferred()
			var clarity:=ShaderMaterial.new()
			clarity.shader=preload("res://UIAssets/diagram-clarity.gdshader")
			if i==2:
				clarity.set_shader_parameter("strength",0.45)
				clarity.set_shader_parameter("ink_boost",0.06)
			pic.material=clarity
			var frame:=Panel.new()
			frame.name="DiagramFrame"
			frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
			var frame_style:=UI.box(Color.TRANSPARENT,Color("d7dbd9"),0,0)
			frame_style.shadow_size=0
			frame.add_theme_stylebox_override("panel",frame_style)
			pic.add_child(frame)
			frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		else:
			option_col.add_child(pic)

		var caption := _label(labels[i], 14, TEXT, step==1)
		if step==1:caption.custom_minimum_size.y=44
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		option_col.add_child(caption)
		option.disabled=not _speech_ready
		_stage_choice_buttons.append(option)
		option.pressed.connect(_choose.bind(i))


func _choose(index: int) -> void:
	if not _speech_ready or _transitioning or step>=2:return
	if not Progress.record_kitchen_choice(step,index):return
	step=Progress.next_kitchen_step()
	Progress.save_kitchen_step(step)
	# Store one answer without a correctness cue or a second guessing opportunity.
	_answer_state="neutral"
	last_wrong=false
	_transitioning=true
	_set_speech_ready(false)
	var revision:=_feedback_revision
	get_tree().create_timer(0.80,false).timeout.connect(_advance_choice.bind(step,revision))

func _advance_choice(expected_step: int, revision: int) -> void:
	if step==expected_step and revision==_feedback_revision:_refresh()

func _show_verdict(state: String) -> void:
	_feedback_revision+=1
	_answer_state=state
	last_wrong=state=="incorrect"
	UI.set_customer_feedback(_customer_bubble,state)
	if is_instance_valid(_feedback) and not is_instance_valid(_answer_popover):
		var correct:=state=="correct"
		var ink:=Color("167044") if correct else Color("a51f38")
		_feedback.text=("✓  " if correct else "✕  ")+UI.text("Correct" if correct else "Incorrect")
		_feedback.add_theme_color_override("font_color",ink)
		var frame:=UI.box(Color("e7f6ee") if correct else Color("fff0f2"),ink,10,8)
		frame.set_border_width_all(2)
		frame.shadow_size=0
		_feedback_panel.add_theme_stylebox_override("panel",frame)
		_feedback_panel.show()
	get_tree().create_timer(1.0,false).timeout.connect(_expire_verdict.bind(_feedback_revision))

func _expire_verdict(revision: int) -> void:
	if revision!=_feedback_revision:return
	_answer_state="neutral"
	last_wrong=false
	if is_instance_valid(_customer_bubble):UI.set_customer_feedback(_customer_bubble,"neutral")
	if is_instance_valid(_feedback):_feedback.text=""
	if is_instance_valid(_feedback_panel):_feedback_panel.hide()

func _style_view_tool(tool:Button) -> void:
	UI.Gloss.disable_button(tool)
	tool.set_meta("custom_surface",true)
	tool.custom_minimum_size.y=40
	for state in ["normal","hover","pressed","hover_pressed","focus"]:
		var selected:bool=state in ["pressed","hover_pressed"]
		var fill:=Color("086be3") if selected else (Color("edf6ff") if state=="hover" else Color.WHITE)
		var edge:=Color("086be3") if selected or state=="focus" else Color("bdd5ef")
		var frame:=UI.box(fill,edge,6,0)
		frame.shadow_size=0
		frame.set_border_width_all(1)
		frame.draw_center=state!="focus"
		frame.content_margin_left=10 if tool.toggle_mode else 5
		frame.content_margin_right=frame.content_margin_left
		tool.add_theme_stylebox_override(state,frame)
		var suffix:String="" if state=="normal" else "_"+state
		for role in ["font","icon"]:
			tool.add_theme_color_override(role+suffix+"_color",Color.WHITE if selected else Color("10447b"))

func _draw_parts() -> void:
	_answer_area.add_theme_constant_override("separation",6)
	var toolbar:=HBoxContainer.new()
	toolbar.add_theme_constant_override("separation",5)
	_answer_area.add_child(toolbar)
	var model:=Model.new()
	model.name="KitchenPartsDiagram"
	model.custom_minimum_size=Vector2(300,220)
	model.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	model.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var views:=ButtonGroup.new()
	for preset in ["perspective","front","rear"]:
		var view:=UI.button({"perspective":"3D","front":"Front view","rear":"Rear view"}[preset],model.set_view.bind(preset),false,56,15)
		view.toggle_mode=true
		view.button_group=views
		view.button_pressed=preset=="perspective"
		_style_view_tool(view)
		toolbar.add_child(view)
	toolbar.add_child(VSeparator.new())
	for direction in [-1,1]:
		var orbit:=UI.button("",model.rotate_by.bind(float(direction)*PI/4),false,40,18)
		orbit.icon=UI.icon("undo" if direction==-1 else "redo")
		orbit.expand_icon=true
		orbit.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		orbit.add_theme_constant_override("icon_max_width",20)
		orbit.name="OrbitLeft" if direction==-1 else "OrbitRight"
		orbit.tooltip_text=UI.text("Rotate left" if direction==-1 else "Rotate right")
		_style_view_tool(orbit)
		toolbar.add_child(orbit)
	toolbar.add_child(VSeparator.new())
	for direction in [-1,1]:
		var zoom:=UI.button("+" if direction==-1 else "−",model.zoom_by.bind(float(direction)*0.2),false,40,19)
		_style_view_tool(zoom)
		toolbar.add_child(zoom)
	_parts_count_label=UI.label(_tr("%d / %d answered","%d / %d ခု ဖြေပြီး","%d / %d 回答済み")%[_parts_submitted.count(true),Parts.COUNT],12,true,UI.TEAL)
	_parts_count_label.autowrap_mode=TextServer.AUTOWRAP_OFF
	_parts_count_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	_finish_parts_button=UI.answer_button(_finish_written_parts)
	_finish_parts_button.name="Stage3SubmitParts"
	_finish_parts_button.visible=_awaiting_confirmation
	_finish_parts_button.disabled=not _speech_ready
	_finish_parts_button.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	model.part_selected.connect(_select_part)
	model.part_hovered.connect(_hover_model_part)
	model.interaction_started.connect(_close_answer)
	_answer_area.add_child(model)
	_parts_model=model
	model.apply_view_state(_model_pose)
	model.set_solved(_parts_submitted)
	model.set_selected(-1)
	var footer:=HBoxContainer.new()
	footer.name="PartsFooter"
	footer.custom_minimum_size.y=44
	footer.add_theme_constant_override("separation",12)
	_answer_area.add_child(footer)
	var hint:=UI.label(_tr("Click a part · Drag to rotate · Right-drag to move · Scroll to zoom","ပစ္စည်းကို နှိပ်၍ဖြေ · ဆွဲ၍လှည့် · ညာမောက်ဖိဆွဲ၍ရွှေ့ · Scroll ဖြင့်ချဲ့","パーツをクリックして回答・ドラッグで回転・右ドラッグで移動・スクロールで拡大"),12,false,UI.MUTED)
	hint.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	footer.add_child(hint)
	footer.add_child(_parts_count_label)
	footer.add_child(_finish_parts_button)
	var editor:=AnswerPopover.new()
	# A sibling overlay must not bubble form input into the model orbit handler.
	add_child(editor)
	_answer_popover=editor
	editor.draft_changed.connect(_popover_draft_changed)
	editor.answer_submitted.connect(_submit_part_answer)
	editor.close_requested.connect(_close_answer)
	editor.resized.connect(_position_answer)
	model.view_changed.connect(_position_answer)

func _select_part(which: int) -> void:
	_open_answer(which,true)

func _open_answer(which: int, focus_input: bool=true) -> void:
	if not _speech_ready or _transitioning or step<2 or (step>=Parts.CHALLENGE_STEPS and not _awaiting_confirmation) or which<0 or which>=Parts.COUNT:return
	if not is_instance_valid(_answer_popover):return
	_hover_revision+=1
	_parts_model.review_part(-1)
	_parts_selected=which
	_popup_revision+=1
	_feedback_revision+=1
	_expire_verdict(_feedback_revision)
	if _parts_submitted[which]:
		_parts_model.review_part(which)
	else:_parts_model.set_selected(which)
	_sync_checklist_selection(which)
	if _answer_popover.part_index!=which or not _answer_popover.visible or _answer_popover.is_showing_result():
		_answer_popover.configure(which,_parts_answers[which],false)
	_answer_popover.show()
	_position_answer.call_deferred()
	if focus_input:_answer_popover.input.grab_focus()

func _position_answer() -> void:
	if not is_instance_valid(_answer_popover) or not is_instance_valid(_parts_model) or not _answer_popover.visible or not _parts_model.is_inside_tree():return
	# Keep the full-width viewport; float the editor in the vacant upper-right area.
	var limit: Vector2=(_parts_model.size-_answer_popover.size-Vector2(12,12)).max(Vector2(12,12))
	_answer_popover.position=get_global_transform().affine_inverse()*(_parts_model.get_global_transform()*Vector2(limit.x,12))
	_answer_popover.anchor_point=Vector2.ZERO

func _close_answer() -> void:
	_hover_revision+=1
	_popup_revision+=1
	_hover_block_until=Time.get_ticks_msec()+250
	if is_instance_valid(_answer_popover):
		_answer_popover.hide()
		_answer_popover.input.release_focus()
	if is_instance_valid(_parts_model):
		_parts_model.review_part(-1)
		_parts_model.set_selected(-1)
	_sync_checklist_selection(-1)

func _popover_draft_changed(value: String) -> void:
	if _parts_selected<0 or _parts_selected>=Parts.COUNT or _parts_submitted[_parts_selected]:return
	if _answer_state!="neutral":
		_feedback_revision+=1
		_expire_verdict(_feedback_revision)
	_parts_answers[_parts_selected]=value
	Progress.save_kitchen_parts(_parts_answers,_parts_solved,_parts_submitted)

func _submit_part_answer(value: String) -> void:
	if not _speech_ready or _transitioning or step<2 or (step>=Parts.CHALLENGE_STEPS and not _awaiting_confirmation):return
	var index: int=_parts_selected
	if index<0 or index>=Parts.COUNT or Parts.normalize(value).is_empty():return
	if not is_instance_valid(_answer_popover) or not _answer_popover.visible or _answer_popover.part_index!=index:return
	if Parts.needs_conversion(value) and not Parts.conversion_candidates(value).is_empty():
		_answer_popover.request_conversion()
		return
	_parts_answers[index]=value
	_parts_submitted[index]=true
	_parts_solved[index]=Parts.is_correct(index,value)
	_parts_states[index]="saved"
	step=2+_parts_submitted.count(true)
	_awaiting_confirmation=step==Parts.CHALLENGE_STEPS
	Progress.save_kitchen_parts(_parts_answers,_parts_solved,_parts_submitted,_awaiting_confirmation)
	_parts_model.set_solved(_parts_submitted)
	_style_part_entry(index)
	_part_checklist[index].set_pressed_no_signal(false)
	_close_answer()
	_parts_count_label.text=_tr("%d / %d answered","%d / %d ခု ဖြေပြီး","%d / %d 回答済み")%[_parts_submitted.count(true),Parts.COUNT]
	_progress_bar.value=Progress.kitchen_answered_count()
	_challenge_count.text="%d / %d"%[Progress.kitchen_answered_count(),Parts.CHALLENGE_STEPS]
	_finish_parts_button.visible=_awaiting_confirmation

func _after_part_correct(revision: int) -> void:
	if revision==_popup_revision:_close_answer()

func _finish_written_parts() -> void:
	if not _awaiting_confirmation or not _speech_ready or _transitioning or _parts_submitted.count(true)!=Parts.COUNT:return
	_awaiting_confirmation=false
	_close_answer()
	_set_speech_ready(false)
	_finish_parts_button.hide()
	Progress.save_kitchen_parts(_parts_answers,_parts_solved,_parts_submitted,false)
	_settle_attempt()
	# Keep the completed workspace behind the shared translucent success overlay.
	if Progress.kitchen_attempt_passed():_show_completion()
	else:_refresh()


func _change_lang(lang: String) -> void:
	current_lang = lang
	Progress.set_language(lang)
	_refresh()


func _go_levels() -> void:
	Progress.show_levels_on_open = true
	get_tree().change_scene_to_file("res://GameMenu.tscn")


func _open_game_menu() -> void:
	StageRating.checkpoint(true)
	_save_session()
	if is_instance_valid(_pause_menu):
		return
	if is_instance_valid(_speech):_speech.pause_for_menu()
	var overlay := preload("res://GameMenu.tscn").instantiate() as Control
	overlay.set("is_pause_overlay", true)
	overlay.set("pause_level", 3)
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.connect("resume_requested", Callable(self, "_resume_from_game_menu"))
	_pause_menu = overlay
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_tree().paused = true


func _resume_from_game_menu() -> void:
	get_tree().paused = false
	if is_instance_valid(_pause_menu):
		_pause_menu.queue_free()
	_pause_menu = null
	if current_lang != Progress.get_language():
		current_lang = Progress.get_language()
		_refresh()
	elif is_instance_valid(_speech):_speech.resume_from_menu()


func _settle_attempt() -> void:
	Progress.score_kitchen_choices()
	Progress.score_kitchen_parts()
	if Progress.kitchen_attempt_passed():
		StageRating.finish(3)
		Progress.complete(3)
	else:StageRating.checkpoint(true)

func _go_home() -> void:
	Progress.show_home_on_open=true
	Progress.show_levels_on_open=false
	get_tree().change_scene_to_file("res://GameMenu.tscn")

func _show_attempt_review() -> void:
	var review:=preload("res://Stage3AttemptReview.gd").new()
	review.retry_requested.connect(_retry_failed_sections)
	review.home_requested.connect(_go_home)
	add_child(review)

func _retry_failed_sections() -> void:
	if Progress.kitchen_retry_available():Progress.record_retry(3)
	step=Progress.retry_failed_kitchen_sections()
	_awaiting_confirmation=false
	_parts_answers.assign(Progress.kitchen_parts().answers)
	_parts_solved.assign(Progress.kitchen_parts().solved)
	_parts_submitted.assign(Progress.kitchen_parts().submitted)
	_last_phase=-1
	_refresh(true)

func _show_completion() -> void:
	if not Progress.kitchen_attempt_passed():
		_show_attempt_review()
		return
	var popup := preload("res://StageCompleteOverlay.gd").new()
	popup.name="Stage3CompleteOverlay"
	popup.stage_index=3
	popup.configure("","",_tr("Continue to Stage 5","အဆင့် ၅ သို့ ဆက်သွားမည်","ステージ5へ進む"),"View Levels")
	popup.next_requested.connect(_go_stage_four)
	popup.home_requested.connect(func():
		Progress.show_home_on_open=true
		Progress.show_levels_on_open=false
		get_tree().change_scene_to_file("res://GameMenu.tscn")
	)
	popup.levels_requested.connect(_go_levels)
	popup.retry_requested.connect(_retry_stage)
	add_child(popup)

func _go_stage_four() -> void:
	if _launching_next or not Progress.kitchen_attempt_passed() or not Progress.is_level_unlocked(4):return
	_launching_next=true
	var next_button=find_child("CompletionNext",true,false)
	if next_button!=null:next_button.disabled=true
	var scene: PackedScene=await StageWarmup.obtain(Progress.scene_for_stage(4))
	if scene==null:
		_launching_next=false
		if next_button!=null:next_button.disabled=false
		return
	_session_save_suspended=true
	Progress.open_stage(4)
	get_tree().change_scene_to_packed(scene)


func _save_session() -> void:
	if _session_save_suspended or Progress.resume_stage()!=3:return
	if is_instance_valid(_answer_popover) and _answer_popover.visible and _answer_popover.part_index>=0 and not _parts_submitted[_answer_popover.part_index]:
		_parts_answers[_answer_popover.part_index]=_answer_popover.input.text
	if step>=2:Progress.save_kitchen_parts(_parts_answers,_parts_solved,_parts_submitted,_awaiting_confirmation)
	Progress.save_kitchen_step(step)

func _suspend_session_save() -> void:
	_session_save_suspended=true

func _exit_tree() -> void:
	StageRating.checkpoint(true)
	_save_session()
