extends "res://Levels/Level6/Level6.gd"
const Review=preload("res://Levels/Level9/Consultation.gd")
const Sheets=[preload("res://Levels/Level9/FloorPlan.png"),preload("res://Levels/Level9/KitchenDrawing.png"),preload("res://Levels/Level9/Request.png")]
var hood_confirmed:=false
var _reason_panel:PanelContainer
var _reason_hint:Label
var _tabs:=[]

func _stage_number() -> int:return 9

func _ready() -> void:
	theme=UI.make_theme()
	Progress.open_stage(9,true)
	Progress.Rating.begin(9)
	_kitchen_model_script=preload("res://Levels/Level6/KitchenModel.gd")
	configuration=Review.island()
	in_room=true
	_view_mode="3d"
	var state:=Progress.consultation
	selections.assign(Catalog.migrate_choices(state.get("items",[]),7))
	hood_confirmed=state.get("hood",false)
	if not hood_confirmed or selections[2]!=Review.ITEMS[2]:selections[2]=""
	step=clampi(state.get("step",0),0,7)
	reference_index=clampi(state.get("reference",2),0,2)
	_mistakes=maxi(0,state.get("mistakes",0))
	_elapsed=maxf(0,state.get("elapsed",0))
	_build()

func _process(delta:float) -> void:
	super._process(delta)
	if _speech_ready and _last_result.is_empty():Progress.Rating.advance(9,delta)

func _save_session() -> void:
	if _session_save_suspended or Progress.resume_stage()!=9:return
	Progress.consultation={"items":selections.duplicate(),"step":step,"reference":reference_index,"hood":hood_confirmed,"mistakes":_mistakes,"elapsed":_elapsed}
	Progress._save()

func _reference_texture() -> Texture2D:
	return Sheets[reference_index]

func _change_reference(index:int) -> void:
	super._change_reference(index)
	for i in _tabs.size():
		UI.style_button(_tabs[i],index==i,13)
	_save_session()

func _set_front_3d_pose() -> void:
	if not is_instance_valid(_review_model):return
	_review_model.yaw=.36
	_review_model.pitch=.31
	_review_model.zoom=2.55
	_review_model._update_camera()

func _configure_model(model:Control) -> void:
	model.configuration=configuration.duplicate()

func _equipment_unavailable_reason(_category_id:int,_option_id:String) -> String:
	return ""

func _equipment_options(category:int) -> Array:
	return Mission.options(category,configuration)

func _option_label(option:Array) -> String:
	if option[0]=="rh003":return "AUJS46BFZWH · Standard"
	if str(option[0]).begins_with("rh"):return super._option_label(option)+" · "+_tr("Wall","နံရံကပ်","壁付")
	return super._option_label(option)

func _build() -> void:
	_tabs.clear()
	_build_equipment()
	var open:=find_child("EquipmentReferenceOpen",true,false)
	var brief:=open.get_parent()
	var title:=brief.get_node("ReferencePlanHeading") as Label
	title.text=_tr("Reference documents","ကိုးကားရန် ပုံများ","参考資料")
	title.language=UI.language_code(title.text)
	title.add_theme_font_override("font",UI.font_for_text(title.text,true))
	var tabs:=HFlowContainer.new()
	brief.add_child(tabs)
	brief.move_child(tabs,open.get_index())
	var titles:=["Floor Plan","2D Drawing",_tr("Request","တောင်းဆိုချက်","依頼書")]
	for i in 3:
		var item:=UI.button(titles[i],_change_reference.bind(i),reference_index==i,88,13)
		item.name="ReferenceTab%d"%i
		tabs.add_child(item)
		_tabs.append(item)
	var tip:=find_child("Stage4TopInstruction",true,false) as Label
	tip.text=_tr("Match the request and identify details that need clarification.","တောင်းဆိုချက်နဲ့ တိုက်စစ်ပြီး ဝယ်ယူသူကို ပြန်မေးဖို့လိုတဲ့ အချက်ကို ရှာပါ။","依頼書と照らし合わせ、お客様に確認が必要な点を探してください。")
	_build_reasons()
	if hood_confirmed:_reply()
	_update_completion()

func _build_reasons() -> void:
	_reason_panel=PanelContainer.new()
	_reason_panel.name="HoodReasons"
	_reason_panel.add_theme_stylebox_override("panel",UI.box(Color("eef7ff"),Color("a3cefc"),12,10))
	var footer:=_finish_button.get_parent()
	footer.get_parent().add_child(_reason_panel)
	var stack:=VBoxContainer.new()
	_reason_panel.add_child(stack)
	stack.add_child(UI.label(_tr("Hood   •   Why do you need to check with the customer?","Hood   •   ဝယ်ယူသူကို ဘာကြောင့် ပြန်မေးဖို့ လိုတာလဲ။","フード   •   お客様に確認する理由は何ですか？"),17,true))
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	stack.add_child(row)
	var choices:=[
		_tr("No model specified","အမျိုးအစား မသတ်မှတ်ထားလို့","機種の指定がない"),
		_tr("Two products conflict","ပစ္စည်းနှစ်မျိုး တွဲတပ်မရလို့","設備が併用できない"),
		_tr("Plan and request differ","ပုံနဲ့ စာရင်း မတူလို့","図面と依頼書が異なる")]
	for i in choices.size():
		var button:=UI.button(choices[i],_choose_reason.bind(i),false,0,15)
		button.name="HoodReason%d"%i
		button.size_flags_horizontal=SIZE_EXPAND_FILL
		button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size.y=46
		row.add_child(button)
	_reason_hint=UI.label(_tr("Compare the drawing with the request, then choose a reason.","ပုံနဲ့ တောင်းဆိုချက်ကို တိုက်စစ်ပြီး အကြောင်းရင်း ရွေးပါ။","図面と依頼書を比較して理由を選んでください。"),14,false,UI.MUTED)
	stack.add_child(_reason_hint)

func _choose_reason(index:int) -> void:
	if step!=2 or hood_confirmed or not _speech_ready:return
	if index!=0:
		_reason_hint.text=_tr("Check which hood the customer marked on the request.","တောင်းဆိုချက်မှာ ဘယ် Hood ကို အမှန်ခြစ်ထားလဲ ပြန်စစ်ကြည့်ပါ။","依頼書のフード欄にチェックがあるか見直してください。")
		return
	hood_confirmed=true
	_change_reference(2)
	_reply()

func _reply() -> void:
	if _question_reveal:_question_reveal.kill()
	_voice.stop()
	_customer_question.text=UI.bullet_text(_tr("Please choose a suitable hood for the island. I want to keep it in the middle of the room.","အခန်းအလယ်မှာပဲ Island ထားချင်ပါတယ်။ လိုက်ဖက်မယ့် Hood ကို ရွေးတပ်ပေးပါရှင့်။","アイランドに合うフードを選んでください。キッチンは部屋の中央のままが希望です。"))
	_question_reveal=_reveal_caption(_customer_question)
	_set_speech_ready(true)

func _select(option_id:String) -> void:
	if not _speech_ready or not _last_result.is_empty():return
	if step==2:
		if not hood_confirmed:
			_reason_hint.text=_tr("Choose a reason below to confirm the hood with the customer.","ဝယ်ယူသူကို ပြန်မေးဖို့ အကြောင်းရင်းတစ်ခု ရွေးပါ။","確認する理由を選んでください。")
			return
		if not super._equipment_unavailable_reason(2,option_id).is_empty():
			_missing_label.text=_tr("There is no mounting wall behind this cooktop.","မီးဖိုနောက်မှာ တပ်ဆင်ဖို့ နံရံမရှိပါ။","コンロの背面に取付用の壁がありません。")
			return
	super._select(option_id)

func _update_completion() -> void:
	super._update_completion()
	if not is_instance_valid(_reason_panel):return
	var needs_reason:=step==2 and not hood_confirmed
	_reason_panel.visible=needs_reason
	_finish_button.get_parent().visible=not needs_reason
	if _speech_ready and hood_confirmed and step==2 and selections[2].is_empty():
		_missing_label.text=_tr("You asked which hood to install. Choose one that suits the island.","သင် မေးထားသည်  •  ဘယ်လို Hood တပ်ပေးရမလဲရှင့်။","あなたの質問  •  どのフードをご希望ですか？")
		_missing_label.tooltip_text=_missing_label.text

func _finish() -> void:
	if not _speech_ready or _feedback_pending or _feedback_opening or not _last_result.is_empty():return
	if _first_unselected()<Catalog.COUNT or not hood_confirmed:
		_missing_prompt_requested=true
		_update_completion()
		return
	var wrong:Array[int]=[]
	for i in Catalog.COUNT:
		if selections[i]!=Review.ITEMS[i]:wrong.append(i)
	_save_session()
	if wrong.is_empty():
		if not Review.passed(Progress.consultation):return
		Progress.complete(9)
	else:
		_mistakes+=1
		Progress.Rating.mistake(9)
		_save_session()
	_last_result={"correct":wrong.is_empty(),"mismatches":wrong}
	_feedback_history.append(wrong.is_empty())
	_update_completion()
	_show_result(true)
	if not wrong.is_empty():_queue_feedback()

func _feedback_configuration_entries() -> Array[Dictionary]:
	return []

func _try_again() -> void:
	if not _last_result.is_empty() and not _last_result.mismatches.is_empty():step=_last_result.mismatches[0]
	_clear_attempt_feedback()
	_save_session()
	_build()

func _retry() -> void:
	_clear_attempt_feedback()
	Progress.open_stage(9)
	hood_confirmed=false
	selections.assign(Catalog.empty_choices())
	step=0
	reference_index=2
	_mistakes=0
	_elapsed=0
	_review_pose={}
	_save_session()
	_build()

func _show_completion() -> void:
	if has_node("ConsultationComplete"):return
	var popup:=preload("res://StageCompleteOverlay.gd").new()
	popup.name="ConsultationComplete"
	popup.stage_index=9
	popup.feedback_items.append(_tr("All eight equipment choices match the confirmed request.","ရွေးထားတဲ့ ပစ္စည်း ၈ မျိုးလုံး ဝယ်ယူသူနဲ့ အတည်ပြုထားတဲ့အတိုင်း ကိုက်ညီပါတယ်။","8点すべて確認後のご希望に合っています。"))
	popup.feedback_items.append(_tr("The island has no rear wall. The standard hood mounts to the ceiling.","Island နောက်မှာ နံရံမရှိလို့ မျက်နှာကြက်မှာ တပ်နိုင်တဲ့ Standard Hood ကို ရွေးတာ မှန်ပါတယ်။","背面に壁がないアイランドには天井取付の標準フードが適しています。"))
	popup.configure("","","Stage 10","Level Menu")
	popup.next_requested.connect(_next9)
	popup.home_requested.connect(_go_home)
	popup.levels_requested.connect(_go_levels)
	popup.retry_requested.connect(_retry)
	add_child(popup)

func _next9() -> void:
	Progress.open_stage(10)
	get_tree().change_scene_to_file(Progress.scene_for_stage(10))
