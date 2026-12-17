extends "res://Levels/Level6/Level6.gd"
const Review=preload("res://Levels/Level9/Consultation.gd")
const Sheets=[preload("res://Levels/Level9/FloorPlan.png"),preload("res://Levels/Level9/KitchenDrawing.png"),preload("res://Levels/Level9/Request.png"),preload("res://Levels/Level9/RequestConfirmed.png")]
var hood_confirmed:=false
var dishwasher_confirmed:=false
var appliance_page:=false
var floor_unit:=-1
var opening:=-1
var discussion:Control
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
	dishwasher_confirmed=state.get("confirmed",false)
	floor_unit=clampi(state.get("floor",-1),-1,1)
	opening=clampi(state.get("opening",-1),-1,1)
	appliance_page=state.get("page",false) and selections==Review.ITEMS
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
	Progress.consultation={"items":selections.duplicate(),"step":step,"reference":reference_index,"hood":hood_confirmed,"confirmed":dishwasher_confirmed,"floor":floor_unit,"opening":opening,"page":appliance_page,"mistakes":_mistakes,"elapsed":_elapsed}
	Progress._save()

func _reference_texture() -> Texture2D:
	return Sheets[3 if reference_index==2 and dishwasher_confirmed else reference_index]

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
	var portrait:=find_child("CustomerNamePlate",true,false).get_parent().get_child(0) as Control
	var hit:=Button.new()
	hit.name="CustomerChat"
	hit.flat=true
	hit.tooltip_text=_tr("Talk to customer","ဝယ်ယူသူနှင့် စကားပြောမည်","お客様と話す")
	hit.accessibility_name=hit.tooltip_text
	hit.mouse_default_cursor_shape=CURSOR_POINTING_HAND
	portrait.add_child(hit)
	hit.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	hit.pressed.connect(_talk)
	var badge:=PanelContainer.new()
	badge.mouse_filter=MOUSE_FILTER_IGNORE
	badge.add_theme_stylebox_override("panel",UI.box(Color("0672d8"),Color.WHITE,20,6))
	hit.add_child(badge)
	badge.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
	badge.offset_left=-40
	badge.offset_top=-40
	var icon:=TextureRect.new()
	icon.texture=UI.icon("planqa",25)
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.mouse_filter=MOUSE_FILTER_IGNORE
	badge.add_child(icon)
	var tip:=find_child("Stage4TopInstruction",true,false) as Label
	tip.text=_tr("Select each item from the request. Tap the customer portrait to clarify missing details.","စာရင်းအတိုင်း ပစ္စည်းရွေးပါ။ မရှင်းတာရှိရင် ဝယ်ယူသူပုံကို နှိပ်ပြီး မေးပါ။","依頼書に合わせて設備を選び、不明点はお客様の顔を押して確認してください。")
	if dishwasher_confirmed or (hood_confirmed and not appliance_page):
		_reply()
	if appliance_page:
		_build_appliances()
	_update_completion()

func _reply() -> void:
	if _question_reveal:_question_reveal.kill()
	_voice.stop()
	_customer_question.text=UI.bullet_text(_tr("Please keep the High Stocker. A pull-out dishwasher is fine.","High Stocker ပဲ ထားချင်ပါတယ်။ အံဆွဲလို ဆွဲဖွင့်ရတဲ့ ပန်းကန်ဆေးစက် ပြောင်းပေးပါရှင့်။","ハイストッカーを残して、引き出し式の食洗機にしてください。") if dishwasher_confirmed else _tr("Please choose a suitable hood for the island. I want to keep it in the middle of the room.","အခန်းအလယ်မှာပဲ Island ထားချင်ပါတယ်။ လိုက်ဖက်မယ့် Hood ကို ရွေးတပ်ပေးပါရှင့်။","アイランドに合うフードを選んでください。キッチンは部屋の中央のままが希望です。"))
	_question_reveal=_reveal_caption(_customer_question)
	_set_speech_ready(true)

func _talk() -> void:
	if not _last_result.is_empty() or not _speech_ready or is_instance_valid(discussion) or _feedback_pending or _completion_pending:return
	var shade:=ColorRect.new()
	discussion=shade
	shade.name="CustomerDiscussion"
	shade.color=Color(0.02,0.12,0.23,0.62)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var center:=CenterContainer.new()
	shade.add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var stack:=UI.card_stack(center)
	stack.custom_minimum_size.x=minf(660,size.x-100)
	stack.add_child(UI.label(_tr("What would you like to ask?","ဘာအကြောင်း မေးမလဲ။","何を確認しますか？"),20,true))
	var questions:=[
		_tr("Which hood would you like? The request has no selection.","စာရင်းမှာ Hood မရွေးထားလို့ ဘယ်လိုပုံစံ တပ်ပေးရမလဲရှင့်။","フードの指定がありません。どのタイプをご希望ですか？"),
		_tr("Should we move the island against a wall?","Island ကို နံရံဘက် ရွှေ့ပေးရမလားရှင့်။","キッチンを壁側に移動しましょうか？"),
		_tr("Would you like to change the faucet?","ရေပိုက်ခေါင်း ပြောင်းပေးရမလားရှင့်။","水栓を変更しますか？")]
	if appliance_page:
		questions=[
			_tr("Can we omit the dishwasher?","ပန်းကန်ဆေးစက် မတပ်ဘဲ ထားရမလားရှင့်။","食洗機を省いてもよいですか？"),
			_tr("Would you like a narrower machine?","စက်အကျယ်ကို လျှော့ပေးရမလားရှင့်။","幅の狭い機種に変更しますか？"),
			_tr("High Stocker and front-open are incompatible. Which should we keep?","High Stocker နဲ့ Front-open ကို တွဲမရလို့ ဘယ်တစ်ခုကို ဦးစားပေးရမလဲရှင့်။","ハイストッカーとフロントオープンは併用できません。どちらを優先しますか？")]
	for i in questions.size():
		var q:=UI.button(questions[i],_ask.bind(i),false,0,15)
		q.name="Question%d"%i
		q.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		q.custom_minimum_size.y=66
		stack.add_child(q)
	var response:=UI.label("",15,true,UI.MUTED)
	response.name="Reply"
	response.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(response)
	stack.add_child(UI.button(_tr("Close","ပိတ်မည်","閉じる"),_dismiss))

func _dismiss() -> void:
	discussion.queue_free()
	discussion=null

func _ask(i:int) -> void:
	if i!=(2 if appliance_page else 0):
		discussion.find_child("Reply",true,false).text=_tr("Please keep the other items as requested.","ကျန်တာတွေကို စာရင်းအတိုင်းပဲ ထားပေးပါရှင့်။","ほかの項目は依頼書どおりにしてください。")
		return
	_dismiss()
	if appliance_page:
		if not dishwasher_confirmed:opening=-1
		dishwasher_confirmed=true
	else:
		hood_confirmed=true
		_go_step(2)
	_change_reference(2)
	_reply()

func _select(option_id:String) -> void:
	if not _speech_ready or appliance_page or not _last_result.is_empty():return
	if step==2:
		if not hood_confirmed:
			_missing_label.text=_tr("No hood specified. Ask the customer.","Hood မရွေးထားပါ။ ဝယ်ယူသူကို မေးကြည့်ပါ။","フードの指定がありません。お客様に確認してください。")
			return
		if not super._equipment_unavailable_reason(2,option_id).is_empty():
			_missing_label.text=_tr("There is no mounting wall behind this cooktop.","မီးဖိုနောက်မှာ တပ်ဆင်ဖို့ နံရံမရှိပါ။","コンロの背面に取付用の壁がありません。")
			return
	super._select(option_id)

func _build_appliances() -> void:
	var workspace:=find_child("EquipmentWorkspace",true,false) as Control
	workspace.hide()
	var panel:=VBoxContainer.new()
	panel.name="DishwasherWorkspace"
	panel.size_flags_vertical=SIZE_EXPAND_FILL
	panel.add_theme_constant_override("separation",12)
	workspace.get_parent().add_child(panel)
	workspace.get_parent().move_child(panel,workspace.get_index())
	find_child("Stage4WorkspaceHeading",true,false).text=_tr("Dishwasher installation","ပန်းကန်ဆေးစက် တပ်ဆင်ခြင်း","食洗機の設置")
	find_child("Stage4TopInstruction",true,false).text=_tr("Compare the base unit and dishwasher in the request. Tap the portrait if they conflict.","စာရင်းထဲက အောက်ခံဗီရိုနဲ့ ပန်းကန်ဆေးစက်ကို တိုက်စစ်ပါ။ တွဲမရရင် ဝယ်ယူသူပုံကို နှိပ်ပြီး မေးပါ။","依頼書のフロアユニットと食洗機を比較し、併用できなければお客様に確認してください。")
	if not dishwasher_confirmed:
		_voice.stop()
		if _question_reveal:_question_reveal.kill()
		_customer_question.text=UI.bullet_text(_tr("I'd like a High Stocker and a front-opening dishwasher.","High Stocker နဲ့ ရှေ့ဘက်ကို လှန်ဖွင့်ရတဲ့ ပန်းကန်ဆေးစက် တပ်ချင်ပါတယ်ရှင့်။","ハイストッカーとフロントオープンの食洗機を希望します。"))
		_customer_question.visible_ratio=1
		_set_speech_ready(true)
	panel.add_child(UI.label(_tr("01   Base unit","01   အောက်ခံဗီရို","01   フロアユニット"),18,true))
	var units:=HBoxContainer.new()
	units.size_flags_vertical=SIZE_EXPAND_FILL
	panel.add_child(units)
	for i in 2:
		var column:=VBoxContainer.new()
		column.size_flags_horizontal=SIZE_EXPAND_FILL
		units.add_child(column)
		var photo:=TextureRect.new()
		photo.texture=load("res://Levels/Level6/Assets/Options/floor-%d.png"%i)
		photo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		photo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		photo.size_flags_vertical=SIZE_EXPAND_FILL
		column.add_child(photo)
		var button:=UI.button(["High Stocker","Low-profile"][i],_pick.bind(true,i),false,0,17)
		button.name="Floor%d"%i
		column.add_child(button)
		var hit:=Button.new()
		hit.flat=true
		hit.mouse_default_cursor_shape=CURSOR_POINTING_HAND
		hit.pressed.connect(button.pressed.emit)
		photo.add_child(hit)
		hit.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	panel.add_child(UI.label(_tr("02   Dishwasher","02   ပန်းကန်ဆေးစက်","02   食洗機")+"   /   W450",18,true))
	var machines:=HBoxContainer.new()
	panel.add_child(machines)
	for i in 2:
		var label:=_tr("Pull-out  ·  Sliding drawer","Pull-out  ·  အံဆွဲလို ဆွဲဖွင့်မည်","引き出し式") if i==0 else _tr("Front-open  ·  Hinged door","Front-open  ·  ရှေ့သို့ လှန်ဖွင့်မည်","フロントオープン式")
		var button:=UI.button(label,_pick.bind(false,i),false,0,17)
		button.name="Opening%d"%i
		button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		button.size_flags_horizontal=SIZE_EXPAND_FILL
		button.custom_minimum_size.y=70
		machines.add_child(button)
	var back:=UI.button(_tr("Back to equipment","ပစ္စည်းရွေးရန် ပြန်သွားမည်","設備選択に戻る"),_back_equipment,false,0,14)
	back.size_flags_horizontal=SIZE_SHRINK_BEGIN
	panel.add_child(back)

func _back_equipment() -> void:
	if not _last_result.is_empty():return
	appliance_page=false
	_save_session()
	_build()

func _pick(unit:bool,index:int) -> void:
	if not appliance_page or not _last_result.is_empty():return
	if unit:floor_unit=index
	else:opening=index
	_save_session()
	_update_completion()

func _update_completion() -> void:
	super._update_completion()
	if not is_instance_valid(_finish_button):return
	if not appliance_page:
		if _first_unselected()==Catalog.COUNT:
			_missing_label.text=_tr("Review your selections and continue to installation.","ရွေးထားတာတွေကို စစ်ပြီး တပ်ဆင်ဖို့ ဆက်သွားပါ။","選択内容を確認し、設置に進んでください。")
		elif selections==Catalog.empty_choices():
			_missing_label.text=_tr("Open the request to check each product.","ပစ္စည်းတစ်မျိုးချင်းစီကို တောင်းဆိုချက်ပုံမှာ အကျယ်ချဲ့ကြည့်နိုင်ပါတယ်။","依頼書を拡大して各製品を確認してください。")
		_missing_label.tooltip_text=_missing_label.text
		_finish_button.text=_tr("Continue","ဆက်သွားမည်","次へ")
		return
	var panel:=find_child("DishwasherWorkspace",true,false)
	if not panel:return
	for i in 2:
		for prefix in ["Floor","Opening"]:
			var button:=panel.find_child(prefix+str(i),true,false) as Button
			if button:UI.style_button(button,i==(floor_unit if prefix=="Floor" else opening),17)
	_progress_label.text="%d / 2"%(int(floor_unit>=0)+int(opening>=0))
	var ready:=floor_unit==0 and opening==0 and dishwasher_confirmed
	_finish_button.disabled=not ready or not _speech_ready or not _last_result.is_empty()
	if ready:
		_missing_label.text=_tr("Ready to check.","အဖြေစစ်နိုင်ပါပြီ။","回答を確認できます。")
	elif dishwasher_confirmed:
		_missing_label.text=_tr("Use the updated request to select both items.","ပြင်ထားတဲ့ တောင်းဆိုချက်အတိုင်း နှစ်မျိုးလုံး ရွေးပါ။","変更後の依頼書に合わせて選択してください。")
	elif floor_unit>=0 and opening>=0 and not Review.compatible(floor_unit,opening):
		_missing_label.text=_tr("Incompatible pair. Tap the customer portrait to ask which to keep.","ဒီနှစ်မျိုး တွဲမရပါ။ ဝယ်ယူသူပုံကို နှိပ်ပြီး ဘယ်ဟာကို ဦးစားပေးမလဲ မေးပါ။","併用できません。お客様の顔を押し、優先する設備を確認してください。")
	else:
		_missing_label.text=_tr("Confirm the change with the customer before installing.","မတပ်ဆင်ခင် ဝယ်ယူသူနဲ့ အတည်ပြုပါ။","設置前に変更をお客様に確認してください。")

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
	if wrong.is_empty() and not appliance_page:
		appliance_page=true
		reference_index=2
		_save_session()
		_build()
		return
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
	dishwasher_confirmed=false
	appliance_page=false
	floor_unit=-1
	opening=-1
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
	popup.feedback_items.append(_tr("The pull-out dishwasher lets the customer keep the High Stocker.","ဆွဲဖွင့်ရတဲ့ ပန်းကန်ဆေးစက်ကို ရွေးလိုက်လို့ ဝယ်ယူသူလိုချင်တဲ့ High Stocker ကို ဆက်သုံးနိုင်ပါတယ်။","引き出し式の食洗機なら、ご希望のハイストッカーを使えます。"))
	popup.configure("","","Stage 10","Level Menu")
	popup.next_requested.connect(_next9)
	popup.home_requested.connect(_go_home)
	popup.levels_requested.connect(_go_levels)
	popup.retry_requested.connect(_retry)
	add_child(popup)

func _next9() -> void:
	Progress.open_stage(10)
	get_tree().change_scene_to_file(Progress.scene_for_stage(10))
