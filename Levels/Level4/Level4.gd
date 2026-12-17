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
var _view_toolbar:HFlowContainer
var _feedback: Label
var _feedback_history: Array[bool] = []
var _dialogue_scroll: ScrollContainer
var _missing_panel: PanelContainer
const GUIDANCE_NAMES := ["Basin","Faucet","Hood","Cooktop","Counter","Handle","Floor","Cabinet"]
var _missing_label: Label
var _missing_glow: Tween
var _missing_glow_skins: Array[StyleBoxFlat] = []
var _missing_glow_categories: Array[int] = []
var _pending_review_categories: Array[int] = []
var _missing_prompt_requested: bool=false
var _floor_prompt_armed: bool=false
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
var _model_spinner: Control
var _spinner_tween: Tween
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
var _feedback_pending := false
var _completion_pending: bool = false
var _feedback_opening: bool = false
signal feedback_preview_ready
var _feedback_preparing: bool=false
var _feedback_cache_key: String=""
var _feedback_texture: Texture2D
var _feedback_texture_size:=Vector2.ONE
var _feedback_anchor_cache: Array[Vector2]=[]
var _feedback_capture_count:int=0
var _restart_confirmation: ConfirmationDialog
var _restart_was_paused: bool=false
class LoadingSpinner:
	extends Control
	func _draw() -> void:
		var center:=size*0.5
		draw_circle(center,24.0,Color(1.0,1.0,1.0,0.9))
		draw_arc(center,16.0,0.0,TAU,32,Color("d8e6f0"),3.2,true)
		draw_arc(center,16.0,-PI*0.5,PI*0.85,28,Color("2678b2"),3.4,true)
class ReviewPins:
	extends Control
	var anchors:Array[Vector2]=[]
	var texture_size:=Vector2.ONE
	var categories:Array[int]=[]
	var label_names:Array[String]=[]
	var spread_all:bool=false
	func _draw() -> void:
		var factor:float=minf(size.x/texture_size.x,size.y/texture_size.y)
		var drawn:Vector2=texture_size*factor
		var offset:Vector2=(size-drawn)*0.5
		var red:=Color("d75c4d")
		var slots={2:Vector2(0.02,0.22),3:Vector2(0.02,0.57),4:Vector2(0.02,0.69),5:Vector2(0.02,0.81),1:Vector2(0.78,0.47),0:Vector2(0.78,0.59),7:Vector2(0.78,0.80),6:Vector2(0.78,0.94)}
		var names=["Sink","Faucet","Hood","Cooktop","Counter","Handle","Floor","Drawer"]
		for i in range(anchors.size()):
			var category:int=categories[i]
			var target:Vector2=offset+anchors[i]*factor
			var right:bool=(i%2==1) if spread_all else category in [0,1,6,7]
			var label_width:float=116 if spread_all else 94
			var pos:Vector2=offset+slots[category]*drawn
			if spread_all:
				var rows:int=ceili(anchors.size()/2.0)
				pos=Vector2(size.x-label_width-8 if right else 8,40+floori(i/2.0)*maxf(30,(size.y-86)/maxi(1,rows)))
			var rect:=Rect2(pos,Vector2(label_width,26))
			var edge:Vector2=rect.position+Vector2(0 if right else rect.size.x,13)
			draw_line(edge,target,Color(0.84,0.36,0.30,0.7),1.2,true)
			draw_circle(target,3,red)
			var style:=StyleBoxFlat.new();style.bg_color=Color("263f51");style.border_color=Color("263f51");style.set_border_width_all(1);style.set_corner_radius_all(8)
			draw_style_box(style,rect)
			draw_rect(Rect2(pos,Vector2(3,26)),red)
			draw_string(ThemeDB.fallback_font,pos+Vector2(7,18),str(i+1).pad_zeros(2)+"  "+(label_names[i] if i<label_names.size() else names[category]),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color.WHITE)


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
	return Catalog.display_name(option,Progress.get_language())

func _configure_model(_model: Control) -> void:
	pass

func _create_technical_drawing() -> Control:
	return preload("res://Levels/Level4/EquipmentTechnicalDrawing.gd").new()

var _preview_retries:=0

func _retry_count() -> int:
	return _preview_retries if _editor_preview else Progress.retry_count(_stage_number())

func _record_retry_if_failed() -> void:
	if _last_result.is_empty() or _last_result.correct:return
	if _editor_preview:_preview_retries+=1
	else:Progress.record_retry(_stage_number())

func _stage_number() -> int:
	return 4

func _customer_prompt() -> String:
	return _tr("I'll provide a list of items for my kitchen. Could you draw the design accurately and show it to me?","ကျွန်မရဲ့ မီးဖိုချောင်အတွက် လိုအပ်တဲ့ ပစ္စည်း စာရင်းပေးပါ့မယ်၊ ဒီဇိုင်းလေး မှန်မှန်ကန်ကန်ဆွဲပြီး ပြပေးနိုင်လားရှင့်။","キッチンに必要な設備のリストをお渡しします。内容に合わせて正確にデザインして、見せていただけますか？")

func _reference_texture() -> Texture2D:
	return Catalog.request_texture(Progress.get_language())

func _equipment_options(category: int) -> Array:
	return Catalog.CATEGORIES[category].options

func _build() -> void:
	_build_equipment()

func _build_equipment() -> void:
	UI.refresh_language_theme(self)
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
	var page := UI.page(self,_stage_number(),_tr("Equipment selection","ပစ္စည်းအမျိုးအစား ရွေးချယ်ခြင်း","設備の種類を選択"),_open_game_menu,_change_lang,_request_restart)
	var shared_footer:=page.get_meta("frame_root").get_node_or_null("GameFooterBounds") as Control
	if shared_footer!=null:shared_footer.hide()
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
	_dialogue_scroll=customer.dialogue.get_parent() as ScrollContainer
	_feedback_scroll = ScrollContainer.new()
	_feedback_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_feedback_scroll.custom_minimum_size.y = 108
	_feedback_scroll.visible = false
	customer.dialogue.add_child(_feedback_scroll)
	_feedback_rows = VBoxContainer.new()
	_feedback_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_feedback_rows.add_theme_constant_override("separation",6)
	customer.dialogue.add_child(_feedback_rows)
	customer.dialogue.move_child(_feedback_rows,customer.voice.get_index())

	customer.question.text = UI.bullet_text(_customer_prompt())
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
	var reference_title:=UI.label("Customer Request Form",18,true)
	UI.reference_heading(reference_title)
	reference_title.text = "Customer Request Form"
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
	plan.texture = _reference_texture()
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
	header.add_child(UI.retry_badge(_stage_number(),_retry_count()))
	header.add_child(_progress_label)
	var top_instruction := UI.label(_tr("Read the request, choose an item in each category, then press Check Answer.","တောင်းဆိုချက်ကိုကြည့်ပြီး menu မှ ပစ္စည်းအမျိုးအစားတစ်ခုစီကို ရွေးပါ။ အားလုံးရွေးပြီးလျှင် အဖြေစစ်မည် ကိုနှိပ်ပါ။","ご依頼の内容を確認し、各カテゴリーから設備を選んでください。選び終えたら 「回答を確認」を押してください。"),13,false,UI.MUTED)
	top_instruction.name = "Stage4TopInstruction"
	top_instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(top_instruction)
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
		UI.Gloss.disable_button(tab)
		tab.tooltip_text = _category(i)
		tab.accessibility_name = _category(i)
		tab.icon = load("res://Levels/Level4/Assets/Icons/%s.svg"%Catalog.ICONS[i])
		tab.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tab.expand_icon = true
		tab.add_theme_constant_override("icon_max_width",20)
		tab.custom_minimum_size = Vector2(26,28)
		tab.disabled = not _speech_ready
		tab.add_theme_color_override("icon_disabled_color",Color("607f99"))
		for state in ["normal","hover","pressed","focus","disabled"]:
			var style := UI.box(Color("e3eff8") if state=="disabled" else UI.INPUT,UI.EDGE,8,2)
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
	_view_toolbar=toolbar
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
	,false,38,14))
	_elevation_label = UI.label("",14,true)
	_elevation_label.custom_minimum_size.x = 64
	_elevation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_elevation_controls.add_child(_elevation_label)
	_elevation_controls.add_child(UI.button("›",func():
		_turn_elevation(1)
	,false,38,14))
	var model_stage := Control.new()
	model_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	model_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kitchen.add_child(model_stage)
	_model_host = VBoxContainer.new()
	_model_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	model_stage.add_child(_model_host)
	_model_spinner = LoadingSpinner.new()
	_model_spinner.name = "Kitchen3DSpinner"
	_model_spinner.custom_minimum_size = Vector2(54,54)
	_model_spinner.size = Vector2(54,54)
	_model_spinner.pivot_offset = Vector2(27,27)
	_model_spinner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_model_spinner.visible = false
	_model_spinner.z_index = 20
	model_stage.add_child(_model_spinner)
	_model_spinner.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_model_spinner.offset_left = -27
	_model_spinner.offset_top = -27
	_model_spinner.offset_right = 27
	_model_spinner.offset_bottom = 27
	_refresh_model()
	_refresh_choices()
	var footer := HBoxContainer.new()
	right.add_child(footer)
	var hint := UI.label(_tr("Drag: rotate · Middle drag: pan · Scroll: zoom","ဆွဲ၍လှည့်ပါ · အလယ်ခလုတ်ဆွဲ၍ရွှေ့ပါ · Scroll ဖြင့်ချဲ့ပါ","ドラッグで回転・中ボタンで移動・スクロールで拡大"),12,false,UI.MUTED)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var footer_text:=VBoxContainer.new();footer_text.size_flags_horizontal=Control.SIZE_EXPAND_FILL;footer_text.add_theme_constant_override("separation",6);footer.add_child(footer_text)
	footer_text.add_child(hint);hint.hide()
	var guidance_skin:=UI.box(Color("eaf5ff"),Color("b4d2e3"),8,6)
	guidance_skin.content_margin_left=10
	guidance_skin.content_margin_right=10
	_missing_panel=PanelContainer.new();_missing_panel.name="EquipmentMissingSelections";_missing_panel.custom_minimum_size.y=54;_missing_panel.add_theme_stylebox_override("panel",guidance_skin);footer_text.add_child(_missing_panel)
	var guidance_area:=Control.new();guidance_area.custom_minimum_size.y=42;guidance_area.clip_contents=true;_missing_panel.add_child(guidance_area)
	_missing_label=UI.label("",13,false);_missing_label.name="EquipmentMissingSelectionText";_missing_label.set_meta("locale_ignore",true);guidance_area.add_child(_missing_label)
	_missing_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_missing_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;_missing_label.clip_text=true;_missing_label.max_lines_visible=2
	_view_hint=hint
	_update_elevation_controls()
	_finish_button = UI.answer_button(_finish)
	_finish_button.name = "EquipmentSave"
	_finish_button.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	UI.style_answer_button(_finish_button)
	footer.add_child(_finish_button)
	_update_completion()
	if not _last_result.is_empty():
		_show_result()
		if not _last_result.correct:_queue_feedback()
		else:
			_completion_pending=true
			if _speech_ready:_complete_after_speech.call_deferred()
	else:
		_render_feedback_history(false)
		_restore_customer_verdict()

	_set_speech_ready(_speech_ready)

func _style_toolbar() -> void:
	if not is_instance_valid(_view_toolbar):return
	for button in _view_toolbar.find_children("*","Button",true,false):
		var active:bool=button.toggle_mode and button.button_pressed
		UI.Gloss.disable_button(button)
		button.set_meta("smooth_capsule",true)
		preload("res://WelcomeStyle.gd").button(button,active,38,false,Color("0677c8"))
		button.add_theme_font_size_override("font_size",15 if UI.text_locale(button.text)=="mm" else 14)
		button.add_theme_font_override("font",UI.font_for_text(button.text,true))
		for state in ["normal","pressed","hover","disabled"]:
			var skin:=button.get_theme_stylebox(state) as StyleBoxFlat
			if skin:
				skin.set_corner_radius_all(19)
				skin.set_border_width_all(1)
				skin.border_color=Color("91b7dd") if state=="disabled" else (Color("0754cd") if active else Color("1568e2"))
				skin.content_margin_left=11
				skin.content_margin_right=11
		for key in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color","font_focus_color"]:
			button.add_theme_color_override(key,Color.WHITE if active else UI.INK)
		button.add_theme_stylebox_override("hover_pressed",button.get_theme_stylebox("pressed"))
		button.disabled=not _speech_ready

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
	if which=="3d":
		_review_pose.clear()
		_refresh_model(true)
		return
	if (which=="3d" or not _technical_mode) and not is_instance_valid(_review_model):
		_refresh_model()
	elif is_instance_valid(_review_model):
		_review_model.set_view(which)
	_update_elevation_controls()

func _set_front_3d_pose() -> void:
	if not is_instance_valid(_review_model): return
	_review_model.yaw=0.04
	_review_model.pitch=0.12
	_review_model._update_camera()

func _turn_elevation(direction: int) -> void:
	_elevation_side=posmod(_elevation_side+direction,4)
	if is_instance_valid(_review_model):
		_review_model.elevation_side=_elevation_side
		if _review_model.flat_view: _review_model.set_view("2d")
	_update_elevation_controls()

func _spin_model_loader() -> void:
	if not is_instance_valid(_model_spinner): return
	if _spinner_tween != null: _spinner_tween.kill()
	_model_spinner.visible = true
	_model_spinner.rotation = 0.0
	_spinner_tween = create_tween().bind_node(_model_spinner)
	_spinner_tween.tween_property(_model_spinner,"rotation",TAU,0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_spinner_tween.tween_callback(func():
		if is_instance_valid(_model_spinner):
			_model_spinner.visible = false
			_model_spinner.rotation = 0.0
	)

func _refresh_model(spin: bool = false) -> void:
	var had_pose: bool = not _review_pose.is_empty()
	if is_instance_valid(_technical_plan):
		_model_host.remove_child(_technical_plan)
		_technical_plan.queue_free()
	if is_instance_valid(_review_model):
		_review_pose=_review_model.view_state()
		had_pose=true
		_model_host.remove_child(_review_model)
		_review_model.queue_free()
	_review_model=null
	_technical_plan=_create_technical_drawing()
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
		_configure_model(model)
		_model_host.add_child(model);_review_model=model
		model.elevation_side=_elevation_side
		if _view_mode=="3d" and had_pose and not bool(_review_pose.get("flat_view",false)):
			model.apply_view_state(_review_pose)
		else:
			model.set_view(_view_mode)
			if _view_mode=="3d":
				_set_front_3d_pose()
				_review_pose=model.view_state()
		model.set_error_categories([])
		if spin and _view_mode=="3d":
			_spin_model_loader()
	_update_elevation_controls()

func _update_elevation_controls() -> void:
	if not is_instance_valid(_elevation_controls):return
	_style_toolbar()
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
	_elevation_label.language=UI.language_code(_elevation_label.text)
	_elevation_label.add_theme_font_override("font",UI.font_for_text(_elevation_label.text,true))

func _update_completion() -> void:
	if _missing_glow != null:_missing_glow.kill()
	_missing_glow=null
	_missing_glow_skins.clear()
	_missing_glow_categories.clear()
	if is_instance_valid(_missing_panel):
		var missing:PackedStringArray=[]
		for category in range(Catalog.COUNT):
			if selections[category].is_empty():missing.append(GUIDANCE_NAMES[category])
		_missing_panel.visible=true
		if missing.size()==Catalog.COUNT:
			_missing_label.text=_tr("Read the request, choose an item in each category, then press Check Answer.","တောင်းဆိုချက်ကိုကြည့်ပြီး menu မှ ပစ္စည်းအမျိုးအစားတစ်ခုစီကို ရွေးပါ။ အားလုံးရွေးပြီးလျှင် အဖြေစစ်မည် ကိုနှိပ်ပါ။","ご依頼の内容を確認し、各カテゴリーから設備を選んでください。選び終えたら「回答を確認」を押してください。")
		elif not missing.is_empty():
			_missing_label.text=_tr("Not changed: ","မပြောင်းလဲရသေးသော — ","未変更：")+" | ".join(missing)
		elif not _pending_review_categories.is_empty():
			var review:PackedStringArray=[]
			for category in _pending_review_categories:review.append(GUIDANCE_NAMES[category])
			_missing_label.text=_tr("Review these selections: ","ပြန်စစ်ရန် အမျိုးအစားများ — ","再確認する項目：")+" | ".join(review)
		else:
			_missing_label.text=_tr("All items selected. Review your choices, then press Check Answer.","ပစ္စည်းအားလုံး ရွေးပြီးပါပြီ။ ရွေးထားသည်များကို ပြန်စစ်ပြီး အဖြေစစ်မည် ကိုနှိပ်ပါ။","すべて選択しました。内容を確認して「回答を確認」を押してください。")
		_missing_label.tooltip_text=_missing_label.text
	_progress_label.text = "%d / %d"%[Catalog.COUNT-selections.count(""),Catalog.COUNT]
	var incomplete:bool=selections.has("")
	if not incomplete:
		_missing_prompt_requested=false;_floor_prompt_armed=false
	_finish_button.disabled = not _speech_ready
	UI.style_answer_button(_finish_button)

	for i in range(Catalog.COUNT):
		var tab := _sidebar.rail.get_node("EquipmentCategory%d"%i) as Button
		var selected:=i == mini(step,Catalog.COUNT-1)
		tab.modulate=Color.WHITE
		for state in ["normal","hover","pressed","focus"]:
			var skin:=UI.box(Color("cceaff") if selected else UI.INPUT,UI.TEAL if selected else UI.EDGE,8,2)
			skin.shadow_size=0
			tab.add_theme_stylebox_override(state,skin)
			# The last menu item is Floor (catalog index 6). Only prompt for
			# unfinished categories once a floor choice has actually been made.
			if (_missing_prompt_requested or _floor_prompt_armed) and selections[i].is_empty():
				_missing_glow_skins.append(skin)
		if (_missing_prompt_requested or _floor_prompt_armed) and selections[i].is_empty():_missing_glow_categories.append(i)
	if not _missing_glow_skins.is_empty():
		_missing_glow=create_tween().set_loops()
		_missing_glow.tween_method(_paint_missing_glow,0.0,1.0,0.6).set_trans(Tween.TRANS_SINE)
		_missing_glow.tween_method(_paint_missing_glow,1.0,0.0,0.6).set_trans(Tween.TRANS_SINE)

func _paint_missing_glow(amount: float) -> void:
	# UIRenderQuality duplicates style resources after layout/theme changes.
	# Animate the styles currently installed on each button, not stale copies.
	_missing_glow_skins.clear()
	if not is_instance_valid(_sidebar):return
	for category in _missing_glow_categories:
		var tab:=_sidebar.rail.get_node_or_null("EquipmentCategory%d"%category) as Button
		if tab==null:continue
		for state in ["normal","hover","pressed","focus"]:
			var current:=tab.get_theme_stylebox(state) as StyleBoxFlat
			if current!=null:_missing_glow_skins.append(current)
	for skin in _missing_glow_skins:
		skin.bg_color=Color("f1fff5").lerp(Color("64ee96"),amount)
		skin.border_color=Color("86cfa0").lerp(Color("00a64b"),amount)
		skin.shadow_color=Color(0.02,0.85,0.32,0.65*amount)
		skin.shadow_size=roundi(7*amount)
		skin.set_corner_radius_all(14)

func _equipment_unavailable_reason(_category:int,_option_id:String) -> String:
	return ""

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
	var options: Array = _equipment_options(active)
	for i in range(options.size()):
		var option: Array = options[i]
		var option_id: String = option[0]
		var card := Button.new()
		card.name = "EquipmentOption_"+option_id
		card.custom_minimum_size = Vector2(80,162)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.tooltip_text = _option_label(option)
		var unavailable:String=_equipment_unavailable_reason(active,option_id)
		card.set_meta("unavailable_reason",unavailable)
		card.disabled = not _speech_ready or not unavailable.is_empty()
		if not unavailable.is_empty():
			card.tooltip_text=unavailable
			card.custom_minimum_size.y=220
			card.add_theme_stylebox_override("disabled",UI.box(Color("f0f5f8"),Color("bacbd7"),12,0))
		card.pressed.connect(_select.bind(option_id))
		var selected:=selections[active]==option_id
		card.set_meta("selected",selected)
		if selected:
			for state in ["normal","hover","pressed","disabled"]:
				var skin:=UI.box(Color("daf7ed") if state=="normal" else Color("c1f1e0"),Color("079564"),12,0)
				skin.set_border_width_all(2)
				skin.shadow_size=0
				card.add_theme_stylebox_override(state,skin)
		else:
			card.add_theme_stylebox_override("normal",UI.box(Color.WHITE,UI.EDGE,12,0))
			card.add_theme_stylebox_override("disabled",UI.box(Color("eff5fa"),UI.EDGE,12,0))
			card.add_theme_stylebox_override("hover",UI.box(Color("e9f5ff"),UI.TEAL,12,0))
			card.add_theme_stylebox_override("pressed",UI.box(Color("d6ebff"),UI.TEAL,12,0))
		card.add_theme_stylebox_override("focus",UI.box(Color.TRANSPARENT,UI.TEAL,12,0))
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
		art.variant = Catalog.CATEGORIES[active].options.find(option)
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
		if selected:
			caption.add_theme_color_override("font_color",Color("006546"))
			caption.add_theme_font_override("font",UI.font(true,"en"))
		if not unavailable.is_empty():
			var notice:=UI.label(unavailable,10,false,Color("a14343"))
			notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			notice.mouse_filter=Control.MOUSE_FILTER_IGNORE
			stack.add_child(notice)
	_apply_error_blink()

func _open_reference() -> void:
	if find_child("Stage4RequestOverlay",true,false) != null: return
	add_child(preload("res://Levels/Level4/EquipmentRequestOverlay.gd").new())

func _request_restart() -> void:
	if is_instance_valid(_restart_confirmation):return
	_restart_was_paused=get_tree().paused
	_restart_confirmation=preload("res://Stage4Assets/RestartConfirmation.gd").new()
	_restart_confirmation.configure(_stage_number(),Progress.get_language())
	_restart_confirmation.confirmed.connect(_confirm_restart)
	_restart_confirmation.canceled.connect(_cancel_restart)
	add_child(_restart_confirmation)
	get_tree().paused=true
	_restart_confirmation.popup_centered(Vector2i(520,240))

func _close_restart_confirmation() -> void:
	get_tree().paused=_restart_was_paused
	if is_instance_valid(_restart_confirmation):_restart_confirmation.queue_free()
	_restart_confirmation=null

func _cancel_restart() -> void:
	_close_restart_confirmation()

func _confirm_restart() -> void:
	_close_restart_confirmation()
	_retry()

func _retry() -> void:
	_record_retry_if_failed()
	# Header Retry is a completely new Stage 5 attempt.
	_view_mode="2d";_technical_mode=true;_elevation_side=0;_sidebar_open=true
	_review_pose={};_review_model=null
	_feedback_cache_key="";_feedback_texture=null;_feedback_anchor_cache.clear()
	if is_instance_valid(_voice):_voice.stop()
	if is_instance_valid(_customer_question):_customer_question.text=""
	_missing_prompt_requested=false;_floor_prompt_armed=false
	_pending_review_categories.clear()
	_feedback_pending=false
	_completion_pending=false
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

func _clear_attempt_feedback() -> void:
	_record_retry_if_failed()
	_feedback_history.clear()
	_feedback=null
	_missing_prompt_requested=false;_floor_prompt_armed=false
	_feedback_pending=false
	_completion_pending=false;_launching_next=false
	_pending_review_categories.clear();_last_result.clear()
	if is_instance_valid(_voice):_voice.stop()
	if is_instance_valid(_customer_question):_customer_question.text=""
	if _result_reveal!=null:_result_reveal.kill()

func _try_again() -> void:
	_clear_attempt_feedback()
	selections.assign(Catalog.empty_choices());step=0;_preview_completed=false
	_save_session();_build()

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
	if category==6:_floor_prompt_armed=true
	_pending_review_categories.erase(category)
	_preview_completed = false
	_last_result.clear()
	_customer_question.visible = true
	_restore_customer_verdict()
	_save_session()
	_refresh_choices()
	_refresh_model(true)
	_update_completion()

func _go_step(target: int) -> void:
	if not _speech_ready: return
	step = clampi(target,0,Catalog.COUNT-1)
	_save_session()
	_refresh_choices()
	_update_completion()

func _finish() -> void:
	if not _speech_ready:return
	if _first_unselected()<Catalog.COUNT:
		_missing_prompt_requested=true
		_update_completion()
		return
	if _completion_pending or _last_result.get("correct",false):return
	if not _last_result.is_empty() and not _last_result.get("correct",false):
		_open_feedback();return
	if not _speech_ready or _first_unselected() < Catalog.COUNT: return
	_last_result = Request.evaluate(selections)
	_pending_review_categories.assign(_last_result.mismatches)
	_feedback_history.append(bool(_last_result.correct))
	if _last_result.correct: step = Catalog.COUNT
	else:
		_mistakes += 1
	_save_session()
	if _editor_preview:
		_preview_completed = _last_result.correct
	elif _last_result.correct:
		Progress.complete(4)
	_update_completion()
	_show_result(true)
	if not _last_result.correct:_queue_feedback()

func _show_result(animate_new: bool = false) -> void:
	var correct: bool = _last_result.correct
	_customer_question.visible = true
	_feedback_scroll.visible = false
	if _result_reveal != null: _result_reveal.kill()
	if not animate_new:_render_feedback_history(false)
	if animate_new:
		var verdict_text:=_tr("You understood it well!","ကောင်းကောင်းနားလည်သွားပါပြီ။","よく理解できました。") if correct else _tr("Something is a little different.","နည်းနည်းလေးလွဲနေသလိုပဲနော်။","少し違うところがありますね。")
		_render_feedback_history(true)
		_completion_pending=correct
		_set_speech_ready(not _voice.speak(verdict_text,Progress.get_language()))
		if correct and _speech_ready:_complete_after_speech.call_deferred()
	if is_instance_valid(_review_model): _review_model.set_error_categories([])

	UI.set_customer_feedback(_customer_bubble,"correct" if correct else "incorrect")
	if correct:
		_progress_label.text = UI.text("Stage %d complete!") % Progress.display_number(_stage_number())
		# Show the review after the verdict narration finishes.
	elif not _last_result.mismatches.is_empty():
		_go_step(int(_last_result.mismatches[0]))
	_apply_error_blink()

func _restore_customer_verdict() -> void:
	var state:String="neutral"
	if not _last_result.is_empty():state="correct" if bool(_last_result.get("correct",false)) else "incorrect"
	UI.set_customer_feedback(_customer_bubble,state,false)

func _render_feedback_history(animate_new: bool) -> void:
	if not is_instance_valid(_feedback_rows):return
	for child in _feedback_rows.get_children():
		_feedback_rows.remove_child(child);child.queue_free()
	_feedback_rows.visible=not _feedback_history.is_empty()
	for i in range(_feedback_history.size()):
		var correct:bool=_feedback_history[i]
		var message:=_tr("You understood it well!","ကောင်းကောင်းနားလည်သွားပါပြီ။","よく理解できました。") if correct else _tr("Something is a little different.","နည်းနည်းလေးလွဲနေသလိုပဲနော်။","少し違うところがありますね。")
		_feedback=UI.label(message,16,false)
		_feedback.name="EquipmentResultMessage_%d"%i
		_feedback.set_meta("locale_ignore",true)
		UI.style_verdict_text(_feedback,correct)
		var entry:=VBoxContainer.new();entry.add_theme_constant_override("separation",4)
		_feedback_rows.add_child(entry)
		var separator:=HSeparator.new();separator.name="FeedbackDivider_%d"%i
		var rule:=StyleBoxLine.new();rule.color=UI.verdict_rule(correct);rule.thickness=1
		separator.add_theme_stylebox_override("separator",rule);entry.add_child(separator);entry.add_child(_feedback)
		if animate_new and i==_feedback_history.size()-1:_result_reveal=_reveal_caption(_feedback)
	if is_instance_valid(_feedback) and is_instance_valid(_dialogue_scroll):
		_scroll_latest_feedback.call_deferred()

func _scroll_latest_feedback() -> void:
	var scroller:=_dialogue_scroll
	# Wait for wrapped text and the dialogue container to finish layout.
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(scroller) or scroller!=_dialogue_scroll or _last_result.is_empty():return
	var bar:=scroller.get_v_scroll_bar()
	var target:int=maxi(0,int(bar.max_value-bar.page))
	create_tween().tween_property(scroller,"scroll_vertical",target,0.25).set_trans(Tween.TRANS_SINE)

func _show_completion() -> void:
	if find_child("Stage4CompleteOverlay",true,false) != null: return
	var popup := preload("res://StageCompleteOverlay.gd").new()
	popup.name = "Stage4CompleteOverlay"
	popup.stage_index = 4
	for category in Catalog.MENU_ORDER:
		for option in Catalog.CATEGORIES[category].options:
			if option[0]==selections[category]:
				popup.feedback_items.append(_category(category)+"   —   "+_option_label(option))
	var stars: int = 3 if _mistakes == 0 else (2 if _mistakes <= 2 else 1)
	popup.result_override = {"stars":stars,"seconds":maxi(1,ceili(_elapsed)),"mistakes":_mistakes}
	popup.configure("","",_tr("Continue to Stage 6","အဆင့် ၆ သို့ ဆက်သွားမည်","ステージ6へ進む"),"View Levels")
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

func _queue_feedback() -> void:
	# Prepare the 3D image during narration, keeping the customer visible.
	_feedback_pending=true
	_prepare_feedback_preview()
	if _speech_ready:
		_set_speech_ready(false)
		_on_voice_finished.call_deferred()

func _on_voice_finished() -> void:
	if _feedback_pending:
		if _result_reveal != null and _result_reveal.is_running():await _result_reveal.finished
		if not is_inside_tree() or not _feedback_pending:return
		_feedback_pending=false
		_set_speech_ready(true)
		_open_feedback()
		return
	_set_speech_ready(true)
	if _completion_pending:_complete_after_speech()

func _complete_after_speech() -> void:
	if _result_reveal != null and _result_reveal.is_running():await _result_reveal.finished
	if not is_inside_tree() or not _completion_pending or not _last_result.get("correct",false):return
	_completion_pending=false
	_show_completion()

func _set_speech_ready(ready: bool) -> void:
	_speech_ready = ready
	for id in ["EquipmentReferenceOpen","SidebarToggle","FeedbackTryAgain","FeedbackMenu"]:
		var action:=find_child(id,true,false) as Button
		if action:action.disabled=not ready
	if is_instance_valid(_sidebar):
		for i in Catalog.MENU_ORDER:
			var tab := _sidebar.rail.get_node_or_null("EquipmentCategory%d"%i) as Button
			if tab != null: tab.disabled = not ready
	if is_instance_valid(_choice_content):
		for button in _choice_content.find_children("EquipmentOption_*","Button",true,false):
			(button as Button).disabled = not ready or not str(button.get_meta("unavailable_reason","")).is_empty()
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
	# Errors are detailed in Feedback; category guidance uses the green pulse.
	if _blink != null:_blink.kill()
	_blink=null
	if not is_instance_valid(_sidebar):return
	for category in range(Catalog.COUNT):
		var tab:=_sidebar.rail.get_node_or_null("EquipmentCategory%d"%category) as Control
		if tab!=null:tab.modulate=Color.WHITE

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
	menu.pause_level = _stage_number()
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

func _feedback_anchors_for(model: Control) -> Array[Vector2]:
	var points=[Vector3(.75,.86,.03),model._faucet_mount()+Vector3(0,.07,0),Vector3(-.9,1.96,-.1),Vector3(-.9,.86,.02),Vector3(-.12,.85,.21),Vector3(-.15,.547,.35),Vector3(1.10,0,.55),Vector3(.75,.445,.318)]
	var anchors:Array[Vector2]=[]
	for category in range(Catalog.COUNT):
		var world:Vector3=points[category]+model.INSTALL_OFFSET
		if category in [5,7]:
			var nearest:float=INF
			var group:Node3D=model._groups[Catalog.PART_INDICES[category]]
			for mesh in group.find_children("*","MeshInstance3D",true,false):
				if category==7 and not mesh.has_meta("drawer_column"):continue
				var center:Vector3=mesh.global_transform*mesh.get_aabb().get_center()
				var distance:float=center.distance_squared_to(points[category]+model.INSTALL_OFFSET)
				if distance<nearest:nearest=distance;world=center
		anchors.append(model.camera.unproject_position(world))
	return anchors

func _prepare_feedback_preview() -> void:
	var key:String=str(selections)
	if _feedback_cache_key==key:return
	if _feedback_preparing:
		await feedback_preview_ready
		if not is_inside_tree():return
		if _feedback_cache_key==str(selections):return
	_feedback_preparing=true
	var model:Control=_review_model
	var temporary:bool=not is_instance_valid(model) or model.flat_view
	if temporary:
		if _kitchen_model_script==null:_kitchen_model_script=load(KITCHEN_MODEL_PATH)
		model=_kitchen_model_script.new();model.choices.assign(selections)
		_configure_model(model)
		model.size=Vector2(760,570);model.position=Vector2(-5000,0)
		add_child(model);model.set_view("3d")
	var anchors:=_feedback_anchors_for(model)
	var texture_size:=Vector2(model.viewport.size)
	var texture:Texture2D
	if DisplayServer.get_name()!="headless":
		model.viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		if not is_instance_valid(model):
			_feedback_preparing=false;feedback_preview_ready.emit();return
		var image:Image=model.viewport.get_texture().get_image()
		if image!=null and not image.is_empty():texture=ImageTexture.create_from_image(image)
	if temporary:model.queue_free()
	if key==str(selections):
		_feedback_cache_key=key;_feedback_texture=texture
		_feedback_texture_size=texture_size;_feedback_anchor_cache=anchors
		_feedback_capture_count+=1
	_feedback_preparing=false;feedback_preview_ready.emit()

func _feedback_configuration_entries() -> Array[Dictionary]:
	return []

func _open_feedback() -> void:
	if _last_result.is_empty() or _last_result.correct or _feedback_opening or find_child("EquipmentFeedbackOverlay",true,false)!=null:return
	_feedback_opening=true
	await _prepare_feedback_preview()
	if not is_inside_tree() or _last_result.is_empty() or _last_result.correct:_feedback_opening=false;return
	_feedback_opening=false
	var layer:=CanvasLayer.new();layer.name="EquipmentFeedbackOverlay";layer.layer=30;add_child(layer)
	var shade:=ColorRect.new();shade.color=Color(0,0,0,0.6);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layer.add_child(shade)
	var margin:=MarginContainer.new();margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]:margin.add_theme_constant_override("margin_"+side,40)
	shade.add_child(margin)
	var panel:=PanelContainer.new();panel.name="FeedbackPanel";panel.add_theme_stylebox_override("panel",UI.box(Color("f5f9fc"),UI.EDGE,20,24));margin.add_child(panel)
	var stack:=VBoxContainer.new();stack.add_theme_constant_override("separation",16);panel.add_child(stack)
	var header:=HBoxContainer.new();stack.add_child(header)
	var icon_frame:=PanelContainer.new();icon_frame.add_theme_stylebox_override("panel",UI.box(Color("fff0eb"),Color("efc7bb"),12,10));header.add_child(icon_frame)
	var review_icon:=UI.label("!",22,true);review_icon.add_theme_color_override("font_color",Color("ba5949"));review_icon.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;review_icon.custom_minimum_size=Vector2(22,26);icon_frame.add_child(review_icon)
	header.add_theme_constant_override("separation",14)
	var title:=UI.label(_tr("Feedback","အဖြေစစ်ဆေးချက်","回答の確認")+"   ·   "+Progress.retry_text(_stage_number(),_retry_count()),21,true);title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;header.add_child(title)
	var configuration_entries:Array[Dictionary]=_feedback_configuration_entries()
	var review_count:int=_last_result.mismatches.size()+configuration_entries.size()
	var count:=UI.label(_tr("%d items to review","ပြန်စစ်ရန် %d မျိုး","確認が必要な項目：%d")%review_count,16,true)
	count.autowrap_mode=TextServer.AUTOWRAP_OFF
	count.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	count.add_theme_color_override("font_color",Color("a55243"))
	var count_badge:=PanelContainer.new();count_badge.size_flags_vertical=Control.SIZE_SHRINK_CENTER;count_badge.add_theme_stylebox_override("panel",UI.box(Color("fff2ed"),Color("ebc8bd"),16,12));header.add_child(count_badge);count_badge.add_child(count)
	stack.add_child(UI.label(_tr("These selected types differ from the request. Please check them carefully.","အောက်ပါနေရာတွေမှာ ရွေးထားတဲ့အမျိုးအစားက တောင်းဆိုထားတာနဲ့ လွဲနေပါတယ်။ သေချာပြန်စစ်ပေးပါ။","次の箇所で、選んだ種類がご希望の種類と異なっています。もう一度よく確認してください。"),16,false))
	var columns:=HBoxContainer.new();columns.size_flags_vertical=Control.SIZE_EXPAND_FILL;columns.add_theme_constant_override("separation",24);stack.add_child(columns)
	var image_card:=PanelContainer.new();image_card.size_flags_horizontal=Control.SIZE_EXPAND_FILL;image_card.size_flags_stretch_ratio=1.1
	image_card.add_theme_stylebox_override("panel",UI.box(Color.WHITE,Color("dbe6ee"),14,14));columns.add_child(image_card)
	var image_stack:=VBoxContainer.new();image_card.add_child(image_stack)
	image_stack.add_child(UI.label(_tr("Your kitchen plan","သင်ရွေးထားသော မီးဖိုချောင်","選択したキッチンプラン"),18,true))
	var picture:=TextureRect.new();picture.name="FeedbackKitchenPicture";picture.size_flags_horizontal=Control.SIZE_EXPAND_FILL;picture.size_flags_stretch_ratio=1;picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;image_stack.add_child(picture);picture.size_flags_vertical=Control.SIZE_EXPAND_FILL
	picture.texture=_feedback_texture
	var pins:=ReviewPins.new();pins.name="FeedbackImagePins";pins.spread_all=not configuration_entries.is_empty();pins.mouse_filter=Control.MOUSE_FILTER_IGNORE;pins.texture_size=_feedback_texture_size
	for category in _last_result.mismatches:
		pins.categories.append(category)
		pins.anchors.append(_feedback_anchor_cache[category])
	for entry in configuration_entries:
		var anchor_index:int=int(entry.get("anchor_index",-1))
		if anchor_index<0 or anchor_index>=_feedback_anchor_cache.size():continue
		while pins.label_names.size()<pins.anchors.size():
			pins.label_names.append(["Sink","Faucet","Hood","Cooktop","Counter","Handle","Floor","Drawer"][pins.categories[pins.label_names.size()]])
		pins.categories.append(0);pins.anchors.append(_feedback_anchor_cache[anchor_index]);pins.label_names.append(str(entry.get("pin_label",entry.title)))
	picture.add_child(pins);pins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);pins.resized.connect(pins.queue_redraw)
	var scroll:=ScrollContainer.new();scroll.name="FeedbackItemsList";scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL;columns.add_child(scroll)
	var list:=VBoxContainer.new();list.size_flags_horizontal=Control.SIZE_EXPAND_FILL;list.add_theme_constant_override("separation",16);scroll.add_child(list)
	for category in _last_result.get("mismatches",[]):
		var selected_name: String=""
		for option in Catalog.CATEGORIES[category].options:
			if option[0]==selections[category]:selected_name=str(option[1])
		var card:=PanelContainer.new();card.add_theme_stylebox_override("panel",UI.box(Color.WHITE,Color("dbe6ee"),12,14));list.add_child(card)
		var row:=HBoxContainer.new();row.add_theme_constant_override("separation",12);card.add_child(row)
		var marker:=UI.label(str(_last_result.mismatches.find(category)+1).pad_zeros(2),20,true);marker.add_theme_color_override("font_color",Color("c15a49"));marker.custom_minimum_size.x=24;row.add_child(marker)
		var body:=VBoxContainer.new();body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",5);row.add_child(body)
		body.add_child(UI.label(_category(category),17,true))
		body.add_child(UI.label(selected_name,15,false))
		var note:=UI.label(_tr("Type differs from the request. Please check again.","တောင်းဆိုထားသောအမျိုးအစားနှင့် လွဲနေပါတယ်။ ပြန်စစ်ပေးပါ။","ご希望の種類と異なります。再確認してください。"),13,false)
		note.add_theme_color_override("font_color",Color("8c5b54"));body.add_child(note)
	for index in range(configuration_entries.size()):
		var entry:Dictionary=configuration_entries[index]
		var card:=PanelContainer.new();card.add_theme_stylebox_override("panel",UI.box(Color.WHITE,Color("dbe6ee"),12,14));list.add_child(card)
		var row:=HBoxContainer.new();row.add_theme_constant_override("separation",12);card.add_child(row)
		var marker:=UI.label(str(_last_result.mismatches.size()+index+1).pad_zeros(2),20,true);marker.add_theme_color_override("font_color",Color("c15a49"));marker.custom_minimum_size.x=24;row.add_child(marker)
		var body:=VBoxContainer.new();body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",5);row.add_child(body)
		body.add_child(UI.label(str(entry.title),17,true))
		if not str(entry.selected).is_empty():body.add_child(UI.label(str(entry.selected),15))
		var note:=UI.label(str(entry.note),13);note.add_theme_color_override("font_color",Color("8c5b54"));body.add_child(note)
	var divider:=HSeparator.new();divider.add_theme_color_override("separator",Color("dce6ed"));stack.add_child(divider)
	var buttons:=HBoxContainer.new();buttons.alignment=BoxContainer.ALIGNMENT_END;buttons.add_theme_constant_override("separation",12);stack.add_child(buttons)
	var menu_button:=UI.button(_tr("Level Menu","အဆင့်များ","ステージ一覧"),_go_levels,false,160,16);buttons.add_child(menu_button)
	var retry_button:=UI.button(_tr("Try Again","ပြန်စမည်","もう一度"),func():
		layer.queue_free();_try_again(),true,170,16);buttons.add_child(retry_button)
	retry_button.name="FeedbackTryAgain"
	menu_button.name="FeedbackMenu"
	menu_button.disabled=not _speech_ready
	retry_button.disabled=not _speech_ready
	for button in [menu_button,retry_button]:
		button.custom_minimum_size.y=48
		for state in ["normal","hover","pressed","focus"]:
			var primary:bool=button==retry_button
			var fill:=Color("263f51") if primary else Color.WHITE
			if state=="hover":fill=Color("35566d") if primary else Color("edf4fa")
			var style:=UI.box(fill,Color("263f51") if primary else Color("c7d7e3"),12,12);style.shadow_size=0;button.add_theme_stylebox_override(state,style)
		button.add_theme_color_override("font_color",Color.WHITE if button==retry_button else Color("263f51"))
		button.add_theme_color_override("font_hover_color",Color.WHITE if button==retry_button else Color("263f51"))
