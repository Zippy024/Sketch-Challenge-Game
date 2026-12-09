extends Control
const Progress = preload("res://GameProgress.gd")
const UI = preload("res://KitchenUI.gd")
const Sidebar = preload("res://Stage4Assets/SlideSidebar.gd")
const Catalog = preload("res://Levels/Level4/EquipmentCatalog.gd")
const Preview = preload("res://Levels/Level4/EquipmentPreview.gd")
const Request = preload("res://Levels/Level4/EquipmentRequest.gd")
const KITCHEN_MODEL_PATH := "res://Levels/Level4/EquipmentKitchenModel.gd"
var _kitchen_model_script: Script
var _voice: AudioStreamPlayer
var _last_result: Dictionary = {}
var _customer_bubble: PanelContainer
var _customer_question: Label
var _feedback: Label
var _feedback_history: Array[bool] = []
var _feedback_rows: VBoxContainer
var _feedback_scroll: ScrollContainer
var _question_reveal: Tween
var _result_reveal: Tween
var _blink: Tween
var step: int = 0
var selections: Array[String] = Catalog.empty_choices()
var _session_save_suspended: bool = false
var _pause_menu: Control
var _editor_preview: bool = false
var _preview_completed: bool = false
var _review_model: Control
var _review_pose: Dictionary = {}
var _sidebar_open: bool = true
var _sidebar: Sidebar
var _choice_content: VBoxContainer
var _model_host: VBoxContainer
var _progress_label: Label
var _view_mode: String = "2d"
var _technical_mode: bool=true
var _elevation_side: int=0
var _technical_plan: Control
var _technical_controls: HBoxContainer
var _elevation_controls: HBoxContainer
var _elevation_label: Label
var _view_hint: Label
var _finish_button: Button
var _elapsed: float = 0.0
var _mistakes: int = 0
var _launching_next: bool = false
var _speech_ready: bool = false

func _process(delta: float) -> void:
	if _speech_ready and not _last_result.get("correct", false):
		_elapsed += maxf(0.0, delta)

func _ready() -> void:
	theme = UI.make_theme()
	Progress._ensure_loaded()
	if not Progress.is_level_unlocked(4):
		# F6 in the editor can preview a locked level without unlocking or saving it.
		if OS.has_feature("editor"):
			_editor_preview = true
			_build()
		else:
			_go_levels()
		return
	if Progress.resume_stage() != 4: Progress.open_stage(4, true)
	var saved := Progress.equipment_choices()
	selections.assign(saved.choices)
	step = saved.step
	_build()

func _tr(en: String, mm: String, jp: String) -> String:
	return [en,mm,jp][Catalog.language_index(Progress.get_language())]

func _category(index: int) -> String:
	return Catalog.CATEGORIES[index].title[Catalog.language_index(Progress.get_language())]

func _option_label(option: Array) -> String:
	# Item names use the supplied English names in every UI language.
	return str(option[3])

func _build() -> void:
	# Match the other stages: no scene-level inset outside the shared page.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var previous_text: String = _customer_question.text if is_instance_valid(_customer_question) else ""
	var previous_shown: int = _customer_question.visible_characters if is_instance_valid(_customer_question) else 0
	if _question_reveal != null: _question_reveal.kill()
	if _result_reveal != null: _result_reveal.kill()
	if is_instance_valid(_review_model): _review_pose = _review_model.view_state()
	_review_model = null
	_technical_plan = null
	if not is_instance_valid(_voice):
		_voice = preload("res://Levels/Narration/CustomerNarration.gd").new()
		_voice.finished.connect(_on_voice_finished)
		add_child(_voice)
	for child in get_children():
		if child == _voice: continue
		remove_child(child)
		child.queue_free()
	var page := UI.page(self,4,_tr("Equipment selection","ပစ္စည်းအမျိုးအစား ရွေးချယ်ခြင်း","設備の種類を選択"),_open_game_menu,_change_lang,_retry)
	var split := UI.workspace_split(page)
	split.name = "EquipmentLayout"
	# Use the same one-third sidebar and shared spacing as Stage 3.
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 6.5
	left.add_theme_constant_override("separation",18)
	split.add_child(left)
	var customer := UI.customer(left)
	customer.bubble.custom_minimum_size.y = 0
	_customer_bubble = customer.bubble
	_customer_question = customer.question
	_feedback_scroll = ScrollContainer.new()
	_feedback_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_feedback_scroll.custom_minimum_size.y = 108
	_feedback_scroll.visible = false
	customer.dialogue.add_child(_feedback_scroll)
	_feedback_rows = VBoxContainer.new()
	_feedback_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_feedback_rows.add_theme_constant_override("separation",6)
	_feedback_scroll.add_child(_feedback_rows)

	customer.question.text = UI.bullet_text(_tr("I'll provide a list of items for my kitchen. Could you draw the design accurately and show it to me?","ကျွန်မရဲ့ မီးဖိုချောင်အတွက် လိုအပ်တဲ့ ပစ္စည်း စာရင်းပေးပါ့မယ်၊ ဒီဇိုင်းလေး မှန်မှန်ကန်ကန်ဆွဲပြီး ပြပေးနိုင်လားရှင့်။","キッチンに必要な設備のリストをお渡しします。内容に合わせて正確にデザインして、見せていただけますか？"))
	_question_reveal = _reveal_caption(_customer_question,previous_shown if previous_text == _customer_question.text else 0)
	if previous_text != _customer_question.text:
		_speech_ready = not _voice.speak(_customer_question.text,Progress.get_language())
	else:
		_speech_ready = not _voice.playing
	var meter:=preload("res://SpeakingMeter.gd").new()
	meter.audio_player=_voice
	meter.size_flags_horizontal=Control.SIZE_SHRINK_END
	customer.voice.add_child(meter)

	var brief := UI.card_stack(left,true)
	UI.frame_card(brief,"sidebar")
	brief.get_parent().name = "EquipmentReferenceCard"
	brief.add_theme_constant_override("separation",5)
	var reference_title:=UI.label("Reference Plan",18,true)
	UI.reference_heading(reference_title)
	brief.add_child(reference_title)
	var open := Button.new()
	open.pressed.connect(_open_reference)
	open.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	open.tooltip_text = _tr("Click to enlarge","နှိပ်၍ အကြီးချဲ့ကြည့်ပါ","クリックして拡大")
	for state in ["normal", "hover", "pressed", "focus"]:
		var frame := UI.reference_surface()
		open.add_theme_stylebox_override(state,frame)
	open.name = "EquipmentReferenceOpen"
	open.size_flags_vertical = Control.SIZE_EXPAND_FILL
	open.custom_minimum_size.y = 100
	brief.add_child(open)
	var plan := TextureRect.new()
	plan.name = "EquipmentReferencePlan"
	plan.texture = preload("res://Levels/Level4/Assets/Stage4Request.png")
	plan.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plan.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	plan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	open.add_child(plan)
	plan.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plan.offset_left = 6
	plan.offset_top = 6
	plan.offset_right = -6
	plan.offset_bottom = -6
	var right := UI.card_stack(split,true)
	UI.frame_card(right,"workspace")
	right.get_parent().name = "EquipmentAnswerCard"
	right.get_parent().size_flags_stretch_ratio = 13.5
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation",12)
	right.add_child(header)
	var heading := UI.label(_tr("Your kitchen","သင့်မီးဖိုချောင်","キッチンをつくろう"),20,true)
	heading.name="Stage4WorkspaceHeading"
	UI.decorate_heading(heading)
	UI.inset_text(heading)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)
	_progress_label = UI.label("",14,true)
	_progress_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_progress_label.custom_minimum_size.x = 56
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(_progress_label)
	var workspace := HBoxContainer.new()
	workspace.name = "EquipmentWorkspace"
	workspace.size_flags_vertical = Control.SIZE_EXPAND_FILL
	workspace.add_theme_constant_override("separation",8)
	right.add_child(workspace)
	_sidebar = Sidebar.new()
	_sidebar.name = "EquipmentSidebar"
	workspace.add_child(_sidebar)
	_sidebar.set_open(_sidebar_open,false)
	_sidebar.toggled.connect(func(value: bool): _sidebar_open = value)
	for i in Catalog.MENU_ORDER:
		var category: int = i
		var tab := UI.button("",func():
			_go_step(category)
			_sidebar.set_open(true)
		,false,26,11)
		tab.name = "EquipmentCategory%d"%i
		tab.tooltip_text = _category(i)
		tab.accessibility_name = _category(i)
		tab.icon = load("res://Levels/Level4/Assets/Icons/%s.svg"%Catalog.ICONS[i])
		tab.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tab.expand_icon = true
		tab.add_theme_constant_override("icon_max_width",20)
		tab.custom_minimum_size = Vector2(26,28)
		tab.disabled = not _speech_ready
		for state in ["normal","hover","pressed","focus"]:
			var style := UI.box(UI.INPUT,UI.EDGE,8,2)
			style.shadow_size = 0
			tab.add_theme_stylebox_override(state,style)
		_sidebar.rail.add_child(tab)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_sidebar.content.add_child(scroll)
	var scrollbar:=scroll.get_v_scroll_bar()
	var track:=UI.box(Color("e3f0fa"),Color.TRANSPARENT,4,3)
	track.set_border_width_all(0);track.shadow_size=0
	scrollbar.add_theme_stylebox_override("scroll",track)
	for state in ["grabber","grabber_highlight","grabber_pressed"]:
		var thumb:=UI.box(Color("79bce4") if state=="grabber" else UI.TEAL,Color.TRANSPARENT,4,3)
		thumb.set_border_width_all(0);thumb.shadow_size=0
		scrollbar.add_theme_stylebox_override(state,thumb)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_choice_content = VBoxContainer.new()
	_choice_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choice_content.add_theme_constant_override("separation",8)
	scroll.add_child(_choice_content)
	var kitchen := VBoxContainer.new()
	kitchen.name = "LiveKitchenArea"
	kitchen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kitchen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	workspace.add_child(kitchen)
	var toolbar := HFlowContainer.new()
	toolbar.add_theme_constant_override("h_separation",4)
	toolbar.add_theme_constant_override("v_separation",4)
	kitchen.add_child(toolbar)
	var views := ButtonGroup.new()
	for mode in ["2d","3d"]:
		var choice: String = mode
		var view_button := UI.button(mode.to_upper(),func():
			_switch_view(choice)
		,false,52,12)
		view_button.name = "KitchenView"+mode.to_upper()
		view_button.toggle_mode = true
		view_button.button_group = views
		view_button.button_pressed = mode == _view_mode
		toolbar.add_child(view_button)
	_technical_controls = HBoxContainer.new()
	_technical_controls.name = "TwoDStyleControls"
	_technical_controls.add_theme_constant_override("separation",4)
	toolbar.add_child(_technical_controls)
	var styles := ButtonGroup.new()
	for item in [["Rendered","လက်ရှိပုံစံ","現在の表示",false],["Drawing","Drawing","図面",true]]:
		var drawing_style: bool=item[3]
		var style_button:=UI.button(_tr(item[0],item[1],item[2]),func():
			_technical_mode=drawing_style
			if not drawing_style and not is_instance_valid(_review_model): _refresh_model()
			_update_elevation_controls()
		,false,66,12)
		style_button.name="TechnicalDrawing" if drawing_style else "RenderedElevation"
		style_button.toggle_mode=true;style_button.button_group=styles
		style_button.button_pressed=_technical_mode==drawing_style
		_technical_controls.add_child(style_button)
	_elevation_controls = HBoxContainer.new()
	_elevation_controls.add_theme_constant_override("separation",4)
	toolbar.add_child(_elevation_controls)
	_elevation_controls.add_child(UI.button("‹",func():
		_turn_elevation(-1)
	,false,32,14))
	_elevation_label = UI.label("",12)
	_elevation_label.custom_minimum_size.x = 64
	_elevation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_elevation_controls.add_child(_elevation_label)
	_elevation_controls.add_child(UI.button("›",func():
		_turn_elevation(1)
	,false,32,14))
	_model_host = VBoxContainer.new()
	_model_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kitchen.add_child(_model_host)
	_refresh_model()
	_refresh_choices()
	var footer := HBoxContainer.new()
	right.add_child(footer)
	var hint := UI.label(_tr("Drag: rotate · Middle drag: pan · Scroll: zoom","ဆွဲ၍လှည့်ပါ · အလယ်ခလုတ်ဆွဲ၍ရွှေ့ပါ · Scroll ဖြင့်ချဲ့ပါ","ドラッグで回転・中ボタンで移動・スクロールで拡大"),12,false,UI.MUTED)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(hint)
	_view_hint=hint
	_update_elevation_controls()
	_finish_button = UI.button("Finish",_finish,true,100,14)
	_finish_button.name = "EquipmentSave"
	footer.add_child(_finish_button)
	_update_completion()
	if not _last_result.is_empty(): _show_result()

func _refresh_choices() -> void:
	for child in _choice_content.get_children():
		_choice_content.remove_child(child)
		child.queue_free()
	var heading := VBoxContainer.new()
	heading.name = "EquipmentCategoryHeading"
	heading.add_theme_constant_override("separation",5)
	_choice_content.add_child(heading)
	var title := UI.label(_category(mini(step,Catalog.COUNT-1)),15,true)
	title.custom_minimum_size.y = 28
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.add_child(title)
	var divider := HSeparator.new()
	var line := StyleBoxLine.new()
	line.color = Color("b4d2e3")
	line.thickness = 1
	divider.add_theme_stylebox_override("separator",line)
	heading.add_child(divider)
	_build_choices(_choice_content)

func _switch_view(which: String) -> void:
	_view_mode=which
	if (which=="3d" or not _technical_mode) and not is_instance_valid(_review_model):
		_refresh_model()
	elif is_instance_valid(_review_model):
		_review_model.set_view(which)
	_update_elevation_controls()

func _turn_elevation(direction: int) -> void:
	_elevation_side=posmod(_elevation_side+direction,4)
	if is_instance_valid(_review_model):
		_review_model.elevation_side=_elevation_side
		if _review_model.flat_view: _review_model.set_view("2d")
	_update_elevation_controls()

func _refresh_model() -> void:
	if is_instance_valid(_technical_plan):
		_model_host.remove_child(_technical_plan)
		_technical_plan.queue_free()
	if is_instance_valid(_review_model):
		_review_pose=_review_model.view_state()
		_model_host.remove_child(_review_model)
		_review_model.queue_free()
	_review_model=null
	_technical_plan=preload("res://Levels/Level4/EquipmentTechnicalDrawing.gd").new()
	_technical_plan.choices.assign(selections)
	_technical_plan.custom_minimum_size=Vector2(150,220)
	_technical_plan.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_technical_plan.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_model_host.add_child(_technical_plan)
	# First entry stays entirely in 2D; no 3D viewport/mesh work until requested.
	if _view_mode=="3d" or not _technical_mode:
		if _kitchen_model_script == null:
			_kitchen_model_script = load(KITCHEN_MODEL_PATH)
		var model: Control = _kitchen_model_script.new()
		model.name="EquipmentKitchenReview";model.choices.assign(selections)
		model.custom_minimum_size=Vector2(150,220)
		model.size_flags_vertical=Control.SIZE_EXPAND_FILL
		model.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		_model_host.add_child(model);_review_model=model
		model.apply_view_state(_review_pose);model.elevation_side=_elevation_side
		model.set_view(_view_mode)
		if not _last_result.is_empty():model.set_error_categories(_last_result.mismatches)
	_update_elevation_controls()

func _update_elevation_controls() -> void:
	if not is_instance_valid(_elevation_controls):return
	_elevation_controls.visible=_view_mode=="2d"
	_technical_controls.visible=_view_mode=="2d"
	var show_drawing: bool=_view_mode=="2d" and _technical_mode
	if is_instance_valid(_review_model):_review_model.visible=not show_drawing
	if is_instance_valid(_view_hint) and not _speech_ready:
		_view_hint.text=_tr("Please wait for Ms. Hosokawa to finish speaking.","ဟိုဆိုကာဝါစံ စကားပြောပြီးသည်အထိ ခဏစောင့်ပါ။","細川さんのお話が終わるまでお待ちください。")
	elif is_instance_valid(_view_hint) and show_drawing:
		_view_hint.text=_tr("Drawer opening lines · Arrows: change elevation","အံဆွဲဖွင့်ပုံမျဉ်း · မြှားဖြင့် မြင်ကွင်းပြောင်းပါ","引き出しの開き方・矢印で立面を切替")
	elif is_instance_valid(_view_hint):
		_view_hint.text=_tr("Drag: rotate · Middle drag: pan · Scroll: zoom","ဆွဲ၍လှည့်ပါ · အလယ်ခလုတ်ဆွဲ၍ရွှေ့ပါ · Scroll ဖြင့်ချဲ့ပါ","ドラッグで回転・中ボタンで移動・スクロールで拡大")
	if is_instance_valid(_technical_plan):
		_technical_plan.visible=show_drawing
		_technical_plan.elevation_side=_elevation_side;_technical_plan.queue_redraw()
	var sides: Array=[_tr("Front","ရှေ့","正面"),_tr("Right","ညာ","右側面"),_tr("Rear","နောက်","背面"),_tr("Left","ဘယ်","左側面")]
	_elevation_label.text=sides[_elevation_side]

func _update_completion() -> void:
	_progress_label.text = "%d / %d"%[Catalog.COUNT-selections.count(""),Catalog.COUNT]
	_finish_button.disabled = (not _speech_ready) or selections.has("")
	var done: bool = _preview_completed if _editor_preview else Progress.is_completed(4)
	_finish_button.text = _tr("Saved","သိမ်းပြီး","保存済み") if done else "Finish"
	for i in range(Catalog.COUNT):
		var tab := _sidebar.rail.get_node("EquipmentCategory%d"%i) as Button
		var selected:=i == mini(step,Catalog.COUNT-1)
		tab.modulate=Color.WHITE
		for state in ["normal","hover","pressed","focus"]:
			var skin:=UI.box(Color("cceaff") if selected else UI.INPUT,UI.TEAL if selected else UI.EDGE,8,2)
			skin.shadow_size=0
			tab.add_theme_stylebox_override(state,skin)

func _build_choices(parent: Control) -> void:
	var surface := PanelContainer.new()
	surface.add_theme_stylebox_override("panel",UI.box(UI.INPUT,Color("b4d2e3"),8,4))
	parent.add_child(surface)
	var cards := GridContainer.new()
	cards.name = "EquipmentChoices"
	cards.columns = 2
	cards.add_theme_constant_override("h_separation",8)
	cards.add_theme_constant_override("v_separation",8)
	surface.add_child(cards)
	var active: int = mini(step,Catalog.COUNT-1)
	var options: Array = Catalog.CATEGORIES[active].options
	for i in range(options.size()):
		var option: Array = options[i]
		var option_id: String = option[0]
		var card := Button.new()
		card.name = "EquipmentOption_"+option_id
		card.custom_minimum_size = Vector2(80,162)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.tooltip_text = _option_label(option)
		card.disabled = not _speech_ready
		card.pressed.connect(_select.bind(option_id))
		card.add_theme_stylebox_override("normal",UI.box(Color.WHITE,UI.TEAL if selections[mini(step,Catalog.COUNT-1)] == option_id else UI.EDGE,12,0))
		card.add_theme_stylebox_override("hover",UI.box(Color("e9f5ff"),UI.TEAL,9,5))
		card.add_theme_stylebox_override("pressed",UI.box(Color("d6ebff"),UI.TEAL,9,5))
		card.add_theme_stylebox_override("focus",UI.box(Color.TRANSPARENT,UI.TEAL,9,0))
		cards.add_child(card)
		var stack := VBoxContainer.new()
		stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(stack)
		stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		stack.offset_left = 8
		stack.offset_right = -8
		stack.offset_top = 8
		stack.offset_bottom = -8
		stack.add_theme_constant_override("separation",8)
		var art := Preview.new()
		art.category = mini(step,Catalog.COUNT-1)
		art.variant = i
		art.custom_minimum_size.y = 64
		art.size_flags_vertical = Control.SIZE_EXPAND_FILL
		stack.add_child(art)
		var caption := UI.label(_option_label(option),11,false,UI.INK)
		caption.text = _option_label(option)
		caption.set_meta("locale_ignore",true)
		caption.add_theme_font_override("font",UI.font(false,"en"))
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.custom_minimum_size.y = 62
		caption.max_lines_visible = 4
		caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		caption.name = "EquipmentCaption_"+option_id
		stack.add_child(caption)
	_apply_error_blink()

func _open_reference() -> void:
	if find_child("Stage4RequestOverlay",true,false) != null: return
	add_child(preload("res://Levels/Level4/EquipmentRequestOverlay.gd").new())

func _retry() -> void:
	_last_result.clear()
	_feedback_history.clear()
	selections.assign(Catalog.empty_choices())
	step = 0
	_preview_completed = false
	_elapsed = 0.0
	_mistakes = 0
	_launching_next = false
	_save_session()
	_build()

func _first_unselected() -> int:
	for i in range(Catalog.COUNT):
		if selections[i].is_empty(): return i
	return Catalog.COUNT

func _select(option_id: String) -> void:
	if not _speech_ready: return
	var category: int = mini(step,Catalog.COUNT-1)
	if not Catalog.valid_selection(category,option_id): return
	step = category
	selections[category] = option_id
	_preview_completed = false
	_last_result.clear()
	_customer_question.visible = true
	UI.set_customer_feedback(_customer_bubble,"neutral")
	_save_session()
	_refresh_choices()
	_refresh_model()
	_update_completion()

func _go_step(target: int) -> void:
	if not _speech_ready: return
	step = clampi(target,0,Catalog.COUNT-1)
	_save_session()
	_refresh_choices()
	_update_completion()

func _finish() -> void:
	if not _speech_ready or _first_unselected() < Catalog.COUNT: return
	_last_result = Request.evaluate(selections)
	_feedback_history.append(bool(_last_result.correct))
	if _last_result.correct: step = Catalog.COUNT
	else: _mistakes += 1
	_save_session()
	if _editor_preview:
		_preview_completed = _last_result.correct
	elif _last_result.correct:
		Progress.complete(4)
	_update_completion()
	_show_result(true)

func _show_result(animate_new: bool = false) -> void:
	var correct: bool = _last_result.correct
	_customer_question.visible = not correct
	_feedback_scroll.visible = not _feedback_history.is_empty()
	for child in _feedback_rows.get_children():
		_feedback_rows.remove_child(child)
		child.queue_free()
	if _result_reveal != null: _result_reveal.kill()
	for row in range(_feedback_history.size()):
		var verdict: bool = _feedback_history[row]
		_feedback = UI.label(_tr("You understood it well!","ကောင်းကောင်းနားလည်သွားပါပြီ။","よく理解できました。") if verdict else _tr("Something is a little different.","နည်းနည်းလေးလွဲနေသလိုပဲ နော်။","少し違うところがありますね。"),14,false)
		_feedback.name = "EquipmentResultMessage"
		_feedback.custom_minimum_size.y = 32
		_feedback.autowrap_mode = TextServer.AUTOWRAP_OFF
		_feedback.add_theme_font_size_override("font_size",_customer_question.get_theme_font_size("font_size"))
		_feedback.add_theme_font_override("font",_customer_question.get_theme_font("font"))
		_feedback.add_theme_color_override("font_color",Color("14532d") if verdict else Color("b91c1c"))
		_feedback_rows.add_child(_feedback)
		if animate_new and row == _feedback_history.size()-1:
			_result_reveal = _reveal_caption(_feedback)
			_voice.speak(_feedback.text,Progress.get_language())
	_feedback_scroll.custom_minimum_size.y = mini(3,_feedback_history.size())*32+maxi(0,mini(3,_feedback_history.size())-1)*6
	_feedback_scroll.set_deferred("scroll_vertical",100000)
	if is_instance_valid(_review_model): _review_model.set_error_categories(_last_result.mismatches)

	UI.set_customer_feedback(_customer_bubble,"correct" if correct else "incorrect")
	if correct:
		_progress_label.text = _tr("Stage 4 complete!","အဆင့် ၄ အောင်မြင်ပါပြီ။","ステージ4 クリア！")
		if animate_new: _show_completion()
	else:
		_go_step(int(_last_result.mismatches[0]))
	_apply_error_blink()

func _show_completion() -> void:
	if find_child("Stage4CompleteOverlay",true,false) != null: return
	var popup := preload("res://StageCompleteOverlay.gd").new()
	popup.name = "Stage4CompleteOverlay"
	popup.stage_index = 4
	var stars: int = 3 if _mistakes == 0 else (2 if _mistakes <= 2 else 1)
	popup.result_override = {"stars":stars,"seconds":maxi(1,ceili(_elapsed)),"mistakes":_mistakes}
	popup.configure("","",_tr("Continue to Stage 5","အဆင့် ၅ သို့ ဆက်သွားမည်","ステージ5へ進む"),"View Levels")
	popup.next_requested.connect(_go_stage_five)
	popup.home_requested.connect(_go_home)
	popup.levels_requested.connect(_go_levels)
	popup.retry_requested.connect(_retry)
	add_child(popup)

func _go_stage_five() -> void:
	if _launching_next or not _last_result.get("correct",false) or not Progress.is_level_unlocked(5): return
	_launching_next = true
	var next_button = find_child("CompletionNext",true,false)
	if next_button != null: next_button.disabled = true
	var scene: PackedScene = await StageWarmup.obtain(Progress.scene_for_stage(5))
	if scene == null:
		_launching_next = false
		if next_button != null: next_button.disabled = false
		return
	_session_save_suspended = true
	Progress.open_stage(5)
	get_tree().change_scene_to_packed(scene)

func _go_home() -> void:
	_save_session()
	Progress.show_home_on_open = true
	Progress.show_levels_on_open = false
	get_tree().change_scene_to_file("res://GameMenu.tscn")

func _on_voice_finished() -> void:
	_set_speech_ready(true)

func _set_speech_ready(ready: bool) -> void:
	_speech_ready = ready
	if is_instance_valid(_sidebar):
		for i in Catalog.MENU_ORDER:
			var tab := _sidebar.rail.get_node_or_null("EquipmentCategory%d"%i) as Button
			if tab != null: tab.disabled = not ready
	if is_instance_valid(_choice_content):
		for button in _choice_content.find_children("EquipmentOption_*","Button",true,false):
			(button as Button).disabled = not ready
	if is_instance_valid(_finish_button): _update_completion()
	_update_elevation_controls()

func _reveal_caption(caption: Label, shown: int = 0) -> Tween:
	# Reveal the shaped text without changing wrapping or Burmese glyph layout.
	caption.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	var total: int = caption.get_total_character_count()
	if shown < 0 or shown >= total:
		caption.visible_characters = -1
		return null
	caption.visible_characters = shown
	var reveal := create_tween().bind_node(caption)
	reveal.tween_property(caption,"visible_characters",total,clampf(float(total-shown)/34.0,0.25,6.0))
	reveal.tween_callback(func():
		if is_instance_valid(caption): caption.visible_characters = -1
	)
	return reveal

func _apply_error_blink() -> void:
	if _blink != null: _blink.kill()
	if _last_result.is_empty() or _last_result.correct: return
	_blink = create_tween().set_loops()
	var targets: Array[Control] = []
	for category in _last_result.mismatches:
		var tab := _sidebar.rail.get_node("EquipmentCategory%d"%category) as Control
		targets.append(tab)
		if category == mini(step,Catalog.COUNT-1):
			var card = _choice_content.find_child("EquipmentOption_"+selections[category],true,false)
			if card != null:
				var caption = card.find_child("EquipmentCaption_*",true,false)
				if caption != null: targets.append(caption)
	for target in targets:
		_blink.parallel().tween_property(target,"modulate",Color("ff5252"),0.5)
	_blink.chain()
	for target in targets:
		_blink.parallel().tween_property(target,"modulate",Color.WHITE,0.5)

func _change_lang(language: String) -> void:
	Progress.set_language(language)
	_build()

func _save_session() -> void:
	if not _editor_preview and not _session_save_suspended and Progress.resume_stage() == 4:
		Progress.save_equipment_choices(selections,step)

func _suspend_session_save() -> void:
	_session_save_suspended = true

func _go_levels() -> void:
	_save_session()
	Progress.show_levels_on_open = true
	get_tree().change_scene_to_file("res://GameMenu.tscn")

func _open_game_menu() -> void:
	_save_session()
	var menu := preload("res://GameMenu.gd").new()
	menu.is_pause_overlay = true
	menu.pause_level = 4
	menu.process_mode = Node.PROCESS_MODE_ALWAYS
	menu.resume_requested.connect(func():
		get_tree().paused = false
		menu.queue_free()
		_pause_menu = null
		_build()
	)
	_pause_menu = menu
	add_child(menu)
	get_tree().paused = true
