extends Control

const UI = preload("res://KitchenUI.gd")
const Progress = preload("res://GameProgress.gd")
const Rating = preload("res://StageRating.gd")
const Data = preload("res://Levels/Level7/DoorData.gd")
const QuizDiagrams=preload("res://Levels/Level7/QuizIllustrations.gd")
const Diagrams = preload("res://Levels/Level7/DoorDiagrams.gd")

var step: int = Data.STEP_LEARN
var lesson_index: int = 0
var focus_door: int = 0
var demo_door_type: int = 0
var demo_inside_zone: bool = true
var selected_mm: int = 900
var lesson_playing: bool = true
var _lesson_autoplay:bool=true
var _lesson_clock:float=0.0
var _tour_clock:float=0.0
var _tour_index:int=-1
var _demo_phase:int=0
var question_index: int = 0
var question_order:Array[int]=[]
var number_answers:Array[String]=["","","","","","","",""]
var answers: Array[int] = [-1, -1, -1, -1, -1, -1, -1, -1]
var review_index: int = 0
var _came_from_quiz: bool = false
var _scored_questions: Array[bool] = [false, false, false, false, false, false, false, false]
var mistakes: int = 0
var _elapsed: float = 0.0
var _completion_shown: bool = false
var _editor_preview: bool = false
var _session_save_suspended: bool = false

var _speech_key:String=""
var _resume_question:=false
var _caption_elapsed:float=0.0
var _caption_duration:float=1.0
var _caption_boundaries:Array[int]=[]
var _caption_scroll:ScrollContainer
var _voice: AudioStreamPlayer
var _bubble: PanelContainer
var _question: Label
var _summary_values:Dictionary={}
var _door_view_3d:=false
var _lesson_video:VideoStreamPlayer
var _lesson_video_pending:bool=false
var _lesson_diagram: Diagrams
var _play_btn: Button
var _pause_menu: Control

func _ready() -> void:
	name = "Stage8"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UI.make_theme()
	if not _editor_preview:
		if Progress.resume_stage() != 8:
			Progress.open_stage(8, true)
		var saved: Dictionary = Progress.door_state()
		step = clampi(int(saved.get("step", Data.STEP_LEARN)), 0, Data.STEP_REVIEW)
		lesson_index = clampi(int(saved.get("lesson", 0)), 0, Data.LESSONS.size() - 1)
		selected_mm = int(saved.get("mm", 900))
		if selected_mm not in [900, 1200, 650, 2550]:
			selected_mm = 900
		question_index = clampi(int(saved.get("question", 0)), 0, Data.QUESTION_COUNT - 1)
		var saved_order:Array=saved.get("question_order",[])
		if saved_order.size()==Data.QUESTION_COUNT:
			var valid:=true
			for i in range(Data.QUESTION_COUNT):
				if not saved_order.has(i):valid=false
			if valid:question_order.assign(saved_order)
		var saved_ans: Variant = saved.get("answers", []) if int(saved.get("question_revision",0))==6 else []
		if not (saved_ans is Array and saved_ans.size() == Data.QUESTION_COUNT):
			step=Data.STEP_LEARN;lesson_index=0;question_index=0
		if saved_ans is Array and saved_ans.size() == Data.QUESTION_COUNT:
			var saved_numbers:Array=saved.get("number_answers",[])
			if saved_numbers.size()==Data.QUESTION_COUNT:
				for i in range(Data.QUESTION_COUNT):number_answers[i]=str(saved_numbers[i])
			for i: int in range(Data.QUESTION_COUNT):
				answers[i] = clampi(int(saved_ans[i]), -1, 1 if Data.QUESTIONS[i].input=="number" else Data.QUESTIONS[i].options.size()-1)
			var scored:Array=saved.get("scored_questions",[])
			if scored.size()==Data.QUESTION_COUNT:
				for i in range(Data.QUESTION_COUNT):_scored_questions[i]=bool(scored[i])
		mistakes = maxi(0, int(saved.get("mistakes", 0)))
		_elapsed=maxf(0,float(saved.get("elapsed",0)))
		if step == Data.STEP_REVIEW and answers.has(-1):
			step = Data.STEP_QUIZ
		Rating.begin(8)
	_build()

func _process(delta: float) -> void:
	_sync_caption(delta)
	_sync_answer_gate()
	_advance_teaching(delta)
	if step != Data.STEP_REVIEW or not _all_correct():
		_elapsed += maxf(0.0, delta)
		if not _editor_preview:
			Rating.advance(8, delta)

func _advance_teaching(delta:float) -> void:
	if step!=Data.STEP_LEARN or not lesson_playing or not _lesson_autoplay:return
	_lesson_clock+=delta
	if lesson_index==1:
		if _lesson_clock>=4.0 and _demo_phase==0:
			_demo_phase=1;demo_inside_zone=false;_refresh_teaching_demo()
		if _lesson_clock>=8.0 and _demo_phase==1:
			_demo_phase=2;demo_door_type=1;demo_inside_zone=true;_refresh_teaching_demo()
	if _lesson_video_pending:return
	var minimum:float=[7.5,24.0,8.0,14.0,9.0][lesson_index]
	if lesson_index<Data.LESSONS.size()-1 and _lesson_clock>=minimum and not _voice.playing:_select_lesson(lesson_index+1)
func _on_lesson_video_finished(video:VideoStreamPlayer)->void:
	if video == _lesson_video:
		_lesson_video_pending = false

func _sync_caption(delta:float)->void:
	if not is_instance_valid(_question) or not is_instance_valid(_voice) or _voice.stream_paused:return
	if _voice.playing:
		var audio_time:float=maxf(0.0,_voice.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency())
		_caption_elapsed=maxf(_caption_elapsed,audio_time)
	else:_caption_elapsed+=maxf(0.0,delta)
	var count:int=_caption_boundaries.size()
	if count==0:_question.visible_characters=-1;return
	var shown:int=clampi(floori(clampf((_caption_elapsed+.06)/maxf(.1,_caption_duration-.12),0.0,1.0)*count),0,count)
	var end:int=0 if shown==0 else _caption_boundaries[shown-1]
	if _caption_elapsed>=_caption_duration:end=_question.text.length()
	if _question.visible_characters!=end:
		_question.visible_characters=end
		_scroll_caption.call_deferred(end,_question.get_instance_id())

func _answers_unlocked()->bool:
	return step==Data.STEP_QUIZ and is_instance_valid(_voice) and not _voice.playing and not _voice.stream_paused and _caption_elapsed>=_caption_duration

func _sync_answer_gate()->void:
	if step!=Data.STEP_QUIZ:return
	var unlocked:=_answers_unlocked()
	var card:=find_child("Stage8ReferenceQuestion",true,false)
	if card!=null:
		for option in card.find_children("Stage8Option_*","Button",true,false):option.disabled=not unlocked
	var field:=find_child("Stage8NumberInput",true,false) as LineEdit
	if field!=null:
		field.editable=unlocked
		if not unlocked:
			field.set_meta("answer_auto_focused",false)
			if field.has_focus():field.release_focus()
		elif not bool(field.get_meta("answer_auto_focused",false)):
			field.set_meta("answer_auto_focused",true)
			field.grab_focus()
			field.caret_column=field.text.length()
	var action:=find_child("Stage8QuizActionButton",true,false) as Button
	if action!=null:action.disabled=not unlocked or not _current_answer_ready()

func _scroll_caption(end:int,label_id:int=0)->void:
	if not is_instance_valid(_question) or not is_instance_valid(_caption_scroll) or end<=0:return
	if label_id!=0 and _question.get_instance_id()!=label_id:return
	if _question.has_method("get_character_bounds"):
		var bounds:Rect2=_question.call("get_character_bounds",mini(end-1,_question.text.length()-1))
		_caption_scroll.scroll_vertical=maxi(0,int(bounds.end.y+_question.position.y-_caption_scroll.size.y+12))

func _finish_caption()->void:
	if is_instance_valid(_question):
		_caption_elapsed=_caption_duration;_question.visible_characters=-1
		_scroll_caption.call_deferred(_question.text.length(),_question.get_instance_id())
	_sync_answer_gate()

func _focus_teaching_door(index:int) -> void:
	focus_door=index
	if is_instance_valid(_lesson_diagram):_lesson_diagram.focus_on_door(index)
func _refresh_teaching_demo() -> void:
	if is_instance_valid(_lesson_diagram):
		_lesson_diagram.demo_inside_zone=demo_inside_zone;_lesson_diagram.demo_door_type=demo_door_type;_lesson_diagram.queue_redraw()

func _tr(en: String, mm: String, jp: String) -> String:
	return {"en": en, "mm": mm, "jp": jp}.get(Progress.get_language(), en)

func _label(text: String, font_size: int = 16, bold: bool = false, color: Color = UI.INK) -> Label:
	var lbl := UI.label(text, font_size, bold, color)
	lbl.set_meta("locale_ignore", true)
	lbl.text=text;lbl.language=UI.language_code(text);lbl.add_theme_font_override("font",UI.font_for_text(text,bold))
	return lbl

func _all_answered() -> bool:
	return not answers.has(-1)

func _all_correct() -> bool:
	for i: int in range(Data.QUESTION_COUNT):
		if answers[i] != int(Data.QUESTIONS[i].correct):
			return false
	return true

func _build() -> void:
	if question_order.is_empty():
		_shuffle_questions()
		question_index=question_order[0]
	_summary_values.clear()
	_lesson_clock=0;_tour_clock=0;_tour_index=-1;_demo_phase=0
	if not is_instance_valid(_voice):
		_voice = preload("res://Levels/Level7/Level7Narration.gd").new()
		_voice.finished.connect(_finish_caption)
		add_child(_voice)
	for child in get_children():
		if child == _voice:
			continue
		remove_child(child)
		child.queue_free()
	_lesson_video = null
	_lesson_video_pending = false
	_lesson_diagram = null
	_play_btn = null
	_completion_shown = false

	var page := UI.page(self, 8, _tr("Door & Inch Basics", "တံခါးနှင့် Inches-mm အခြေခံ", "ドア・インチ基礎"), _open_game_menu, _language, _retry)
	var frame_root := page.get_meta("frame_root", null) as Control
	var footer_bounds := frame_root.get_node_or_null("GameFooterBounds") as Control if frame_root != null else null
	if footer_bounds != null:
		for child in footer_bounds.get_children():
			footer_bounds.remove_child(child)
			child.queue_free()
		footer_bounds.custom_minimum_size.y = 0
		footer_bounds.visible = false

	if step == Data.STEP_REVIEW:
		var wrong:Array[int]=[]
		for i in question_order:
			if answers[i]!=int(Data.QUESTIONS[i].correct):wrong.append(i)
		if not wrong.is_empty() and not wrong.has(review_index):review_index=wrong[0]
		question_index=review_index

	var split := UI.workspace_split(page,false)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 6.2 if step == Data.STEP_LEARN else 6.0
	left.add_theme_constant_override("separation", 10)
	split.add_child(left)
	_build_left_column(left)

	var right:VBoxContainer
	if step==Data.STEP_LEARN:
		right=UI.card_stack(split,true);UI.frame_card(right,"workspace")
		right.get_parent().name="Stage8AnswerCard";right.get_parent().size_flags_stretch_ratio=14.0
		_build_workspace_header(right,Data.text(Data.LESSONS[lesson_index].title,Progress.get_language()))
		_build_learn_workspace(right)
	else:
		right=UI.card_stack(split,true);UI.frame_card(right,"workspace")
		right.name="Stage8QuestionPanelContent";right.get_parent().name="Stage8AnswerCard";right.get_parent().size_flags_stretch_ratio=14.0;right.add_theme_constant_override("separation",10)
		var header:=PanelContainer.new();header.add_theme_stylebox_override("panel",UI.box(Color("205f9e"),Color.TRANSPARENT,5,12));right.add_child(header)
		var nav:=HBoxContainer.new();nav.add_theme_constant_override("separation",8);header.add_child(nav)
		var quiz_title:=_label(_tr("⚑  Challenges","⚑  စိန်ခေါ်မှုများ","⚑  チャレンジ"),22,true);quiz_title.add_theme_color_override("font_color",Color.WHITE);quiz_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;nav.add_child(quiz_title)
		for tab_index in range(2):
			var tab:=UI.button(_tr("Learn","သင်ကြားရေး","解説") if tab_index==0 else _tr("Questions","မေးခွန်းများ","問題"),_jump_step.bind(Data.STEP_LEARN if tab_index==0 else Data.STEP_QUIZ),false,100,13)
			preload("res://GlossSurfaces.gd").disable_button(tab);tab.set_meta("custom_surface",true)
			for state in ["normal","hover","pressed","focus","disabled"]:tab.add_theme_stylebox_override(state,UI.box(Color("d9edff") if tab_index==1 else Color("12538e"),Color.TRANSPARENT,3,8))
			for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:tab.add_theme_color_override(state,Color("165f9d") if tab_index==1 else Color.WHITE)
			nav.add_child(tab)
		if step==Data.STEP_REVIEW:_build_review_view(right)
		else:_build_quiz_workspace(right)

func _apply_speaker_identity(left: VBoxContainer, customer: Dictionary, is_instructor: bool) -> void:
	var card := left.find_child("CustomerCard", true, false)
	if card == null:
		return
	var header := card.find_child("CustomerRequestHeader", true, false)
	if header != null:
		for child in header.get_children():
			if child is HBoxContainer:
				for sub in child.get_children():
					if sub is Label:
						var h_lbl := sub as Label
						if is_instructor:
							h_lbl.set_meta("locale_ignore", true)
							h_lbl.text = _tr("Instructor", "သင်ကြားရေးတာဝန်ခံ", "指導担当")
							h_lbl.add_theme_font_override("font", UI.font_for_text(h_lbl.text, true))
						else:
							h_lbl.set_meta("locale_ignore", true)
							h_lbl.text = _tr("Customer Request", "ဝယ်ယူသူ၏ တောင်းဆိုချက်", "お客様の要望")
							h_lbl.add_theme_font_override("font", UI.font_for_text(h_lbl.text, true))
	var name_lbl := customer.get("name", null) as Label
	if name_lbl != null:
		if is_instructor:
			name_lbl.set_meta("locale_ignore", true)
			name_lbl.text = _tr("San Kar War", "စံကားဝါ", "サンカーワー")
			name_lbl.language = UI.language_code(name_lbl.text)
			name_lbl.add_theme_font_override("font", UI.font_for_text(name_lbl.text, true))
		else:
			name_lbl.set_meta("locale_ignore", true)
			name_lbl.text = _tr("Ms. Hosokawa", "ဟိုဆိုကာဝါစံ", "細川さん（女性）")
			name_lbl.language = UI.language_code(name_lbl.text)
			name_lbl.add_theme_font_override("font", UI.font_for_text(name_lbl.text, true))
	for node in card.find_children("*", "TextureRect", true, false):
		var tr_rect := node as TextureRect
		if tr_rect.custom_minimum_size.x >= 100.0:
			var target_tex := Diagrams._load_tex("res://Levels/Level7/Assets/san_kar_war.png") if is_instructor else Diagrams._load_tex("res://customer_portrait.png")
			if target_tex != null:
				tr_rect.texture = target_tex

func _build_left_column(left: VBoxContainer) -> void:
	var customer := UI.customer(left)
	_apply_speaker_identity(left, customer, step == Data.STEP_LEARN)
	_bubble = customer.bubble
	_question = customer.question
	if step == Data.STEP_LEARN:
		if left.get_child_count() > 0 and left.get_child(0) is Control:
			(left.get_child(0) as Control).custom_minimum_size.y = 255
		_bubble.custom_minimum_size.y = 168
		_question.add_theme_font_size_override("font_size", 16)
	else:
		_bubble.custom_minimum_size.y = 146
	var meter := preload("res://SpeakingMeter.gd").new()
	meter.audio_player = _voice
	meter.size_flags_horizontal = Control.SIZE_SHRINK_END
	customer.voice.add_child(meter)

	var prompt_text := ""
	if step == Data.STEP_LEARN:
		var ls_cur: Dictionary = Data.LESSONS[lesson_index]
		prompt_text = Data.text(ls_cur.speech, Progress.get_language())
	elif step==Data.STEP_REVIEW:
		prompt_text=Data.text(Data.RESULT_SPEECH["correct" if _all_correct() else "wrong"],Progress.get_language())
	else:
		var q: Dictionary = Data.QUESTIONS[question_index]
		prompt_text = Data.text(q.prompt, Progress.get_language())
	_question.set_meta("locale_ignore",true)
	_question.text=prompt_text;_question.language=UI.language_code(prompt_text)
	_question.add_theme_font_override("font",UI.font_for_text(prompt_text,false))
	_question.add_theme_font_size_override("font_size",16)
	_question.visible_characters_behavior=TextServer.VC_CHARS_AFTER_SHAPING
	_caption_scroll=_bubble.find_child("CustomerDialogueScroll",true,false) as ScrollContainer
	var role:String="instructor" if step==Data.STEP_LEARN else "customer"
	var key:String=role+"|"+Progress.get_language()+"|"+str(step)+"|"+prompt_text
	_voice.set("speaker_role",role)
	if _resume_question:
		_resume_question=false
		_speech_key=key
		_caption_elapsed=_caption_duration
	elif key!=_speech_key:
		_speech_key=key;_caption_elapsed=0.0
		_voice.speak(prompt_text,Progress.get_language())
		_caption_duration=_voice.stream.get_length() if _voice.stream!=null else maxf(2.0,prompt_text.length()/18.0)
	_voice.stream_paused=step==Data.STEP_LEARN and not lesson_playing
	_caption_boundaries.clear()
	var grapheme:=RegEx.new();grapheme.compile("\\X")
	for match_item in grapheme.search_all(prompt_text):_caption_boundaries.append(match_item.get_end())
	_question.visible_characters=0
	_sync_caption(0.0)

	var lower := UI.card_stack(left, true)
	UI.frame_card(lower, "sidebar")
	lower.add_theme_constant_override("separation", 8)

	if step == Data.STEP_LEARN:
		lower.add_theme_constant_override("separation", 4)
		var chap_heading := _label(_tr("Teaching Steps (5)", "သင်ခန်းစာ အဆင့် (၅) ဆင့်", "学習ステップ（5段階）"), 14, true)
		UI.reference_heading(chap_heading, chap_heading.text)
		lower.add_child(chap_heading)
		var lesson_grid:=GridContainer.new();lesson_grid.columns=1;lesson_grid.add_theme_constant_override("h_separation",8);lesson_grid.add_theme_constant_override("v_separation",8);lower.add_child(lesson_grid)
		for i: int in range(Data.LESSONS.size()):
			var ls: Dictionary = Data.LESSONS[i]
			var selected: bool = i == lesson_index
			var btn := Button.new()
			btn.name = "Stage8LessonBtn_%d" % (i + 1)
			var title_text:String=Data.text(ls.title,Progress.get_language())
			var prefix:=RegEx.new();prefix.compile("^[0-9၀-၉]+[.။]\\s*")
			btn.text = "%02d  %s" % [i+1,prefix.sub(title_text, "")]
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			btn.custom_minimum_size.y = 58
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			btn.set_meta("locale_ignore", true)
			btn.add_theme_font_override("font", UI.font_for_text(btn.text, selected))
			btn.add_theme_font_size_override("font_size", 14)
			btn.add_theme_color_override("font_color", Color("0a589c") if selected else UI.INK)
			for st in ["normal", "hover", "pressed", "focus"]:
				var s := UI.box(Color("eaf5ff") if selected else Color("f8fcff"), Color("0e78cf") if selected else Color("cde1ef"), 8, 4)
				s.set_border_width_all(2 if selected else 1)
				s.shadow_size = 0
				btn.add_theme_stylebox_override(st, s)
			btn.pressed.connect(_select_lesson.bind(i))
			lesson_grid.add_child(btn)
	else:
		var prog_heading := _label(_tr("Questions (8)", "မေးခွန်း (၈) ခု", "問題一覧（8問）"), 15, true)
		UI.reference_heading(prog_heading, prog_heading.text)
		lower.add_child(prog_heading)

		var question_scroll:=ScrollContainer.new()
		question_scroll.name="Stage8QuestionListScroll"
		question_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
		question_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
		question_scroll.custom_minimum_size.y=120
		lower.add_child(question_scroll)
		var question_list:=VBoxContainer.new()
		question_list.name="Stage8QuestionList"
		question_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		question_list.add_theme_constant_override("separation",6)
		question_scroll.add_child(question_list)
		_add_mission_pills(question_list,0,Data.QUESTION_COUNT)


func _add_mission_pills(parent: VBoxContainer, start_idx: int, end_idx: int) -> void:
	for position: int in range(start_idx, end_idx):
		var i:int=question_order[position]
		var answered: bool = answers[i] >= 0
		var active: bool = i == question_index and step!=Data.STEP_REVIEW
		var lbl := "%02d  %s%s" % [position+1,Data.text(Data.QUESTIONS[i].title,Progress.get_language())," ✓" if answered and not active and step!=Data.STEP_REVIEW else ""]
		var btn := UI.button(lbl, func():
			question_index = i
			_save_session()
			_build()
		, active, 0, 12)
		btn.name = "Stage8QuestionDot_%d" % (i + 1)
		preload("res://GlossSurfaces.gd").disable_button(btn)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size.y = 42
		btn.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		btn.alignment=HORIZONTAL_ALIGNMENT_LEFT
		for state in ["normal","hover","pressed","focus"]:
			var style:=UI.box(Color("e6f3ff") if active else Color("fbfdff"),Color("1285dc") if active else Color("c6def3"),8,8);style.shadow_size=0;btn.add_theme_stylebox_override(state,style)
		btn.add_theme_color_override("font_color",Color("0868a8") if active else UI.INK)
		for state in ["font_hover_color","font_pressed_color","font_focus_color"]:btn.add_theme_color_override(state,Color("0868a8") if active else UI.INK)
		if answered and not active and step!=Data.STEP_REVIEW:
			btn.add_theme_stylebox_override("normal", UI.box(Color("e6f6ee"), Color("74c298"), 10, 6))
			btn.add_theme_color_override("font_color", Color("146c43"))
		if step==Data.STEP_REVIEW:
			btn.disabled=true;btn.add_theme_stylebox_override("disabled",UI.box(Color("fbfdff"),Color("c6def3"),8,8));btn.add_theme_color_override("font_disabled_color",UI.INK)
		parent.add_child(btn)

func _build_workspace_header(parent: VBoxContainer, heading_text: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	var heading := _label(heading_text, 19, true)
	heading.name = "Stage8WorkspaceHeading"
	heading.autowrap_mode = TextServer.AUTOWRAP_OFF
	UI.decorate_heading(heading, "plan")
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	UI.inset_text(heading)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(heading)

	var stepper := HBoxContainer.new()
	stepper.name = "Stage8Stepper"
	stepper.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stepper.add_theme_constant_override("separation", 6)
	row.add_child(stepper)
	var steps_meta := [
		[Data.STEP_LEARN, _tr("1. Learn (5)", "1. သင်ကြားရေး (၅)", "1. 解説 (5)")],
		[Data.STEP_QUIZ, _tr("2. Challenge (8)", "2. စိန်ခေါ်မှု (၈)", "2. 挑戦 (8)")],
	]
	for item in steps_meta:
		var s_idx: int = item[0]
		var active: bool = step == s_idx or (step == Data.STEP_REVIEW and s_idx == Data.STEP_QUIZ)
		var done: bool = (s_idx < step)
		var pill := UI.button(item[1], _jump_step.bind(s_idx), active, 0, 13)
		pill.name = "Stage8StepPill_%d" % (s_idx + 1)
		pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pill.custom_minimum_size = Vector2(0, 34)
		if done and not active:
			pill.add_theme_stylebox_override("normal", UI.box(Color("e6f6ee"), Color("74c298"), 14, 6))
			pill.add_theme_color_override("font_color", Color("146c43"))
		stepper.add_child(pill)

func _build_learn_workspace(parent: VBoxContainer) -> void:
	var ls: Dictionary = Data.LESSONS[lesson_index]

	var dia_frame := PanelContainer.new()
	dia_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dia_frame.custom_minimum_size = Vector2(0, 380)
	dia_frame.add_theme_stylebox_override("panel", UI.box(Color.WHITE, Color("b9d7ec"), 12, 6))
	parent.add_child(dia_frame)

	_lesson_diagram = Diagrams.new()
	_lesson_diagram.name = "Stage8LearnDiagram"
	_lesson_diagram.mode = Diagrams.Mode.INTERACTIVE_LEARN
	_lesson_diagram.lesson_index = [1,2,6,4,3][lesson_index]
	_lesson_diagram.focus_door = focus_door
	_lesson_diagram.demo_door_type = demo_door_type
	_lesson_diagram.demo_inside_zone = demo_inside_zone
	_lesson_diagram.selected_mm = selected_mm
	_lesson_diagram.playing = lesson_playing
	_lesson_diagram.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lesson_diagram.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lesson_diagram.learn_action.connect(_on_learn_action)
	if lesson_index in [0,1,2,4] or (lesson_index==3 and Progress.get_language()=="mm"):
		_lesson_diagram.hide()
		dia_frame.add_child(_lesson_diagram)
		var inset:=MarginContainer.new()
		inset.name="Stage8VideoInset"
		for edge in ["margin_left","margin_right"]:inset.add_theme_constant_override(edge,36)
		for edge in ["margin_top","margin_bottom"]:inset.add_theme_constant_override(edge,24)
		dia_frame.add_child(inset)
		var aspect:=AspectRatioContainer.new()
		aspect.ratio=1280.0/720.0 if lesson_index in [1,2] else 1080.0/(640.0 if lesson_index in [0,4] else 924.0)
		aspect.stretch_mode=AspectRatioContainer.STRETCH_FIT
		aspect.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		aspect.size_flags_vertical=Control.SIZE_EXPAND_FILL
		inset.add_child(aspect)
		_lesson_video=VideoStreamPlayer.new()
		_lesson_video.name={0:"Stage8DoorSymbolVideo",1:"Stage8DoorClearanceVideo",2:"Stage8UnitsCompareVideo",3:"Stage8UnitConversionVideo",4:"Stage8HouseHeightVideo"}[lesson_index]
		_lesson_video.expand=true
		_lesson_video.stream=load({0:"res://Levels/Level7/Assets/door-symbol.ogv",1:"res://Levels/Level7/Assets/door-clearance.ogv",2:"res://Levels/Level7/Assets/mm-vs-feet-units.ogv",3:"res://Levels/Level7/Assets/inch-foot-mm-v5.ogv",4:"res://Levels/Level7/Assets/house-15ft-4572mm.ogv"}[lesson_index])
		_lesson_video_pending = _lesson_video.stream != null
		_lesson_video.finished.connect(_on_lesson_video_finished.bind(_lesson_video))
		_lesson_video.autoplay=true
		_lesson_video.volume_db=-80.0
		aspect.add_child(_lesson_video)
		_lesson_video.paused=not lesson_playing
	else:
		dia_frame.add_child(_lesson_diagram)

	var rule_box := PanelContainer.new()
	rule_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rule_box.add_theme_stylebox_override("panel", UI.box(Color("eaf5ff"), Color("8dc2ea"), 8, 8))
	parent.add_child(rule_box)
	var rule_lbl := _label(Data.text(ls.rule, Progress.get_language()), 13, true, Color("0a4b82"))
	rule_lbl.name = "Stage8LessonRule"
	rule_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rule_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule_box.add_child(rule_lbl)

	var nav_row := HBoxContainer.new()
	nav_row.alignment = BoxContainer.ALIGNMENT_END
	nav_row.add_theme_constant_override("separation", 10)
	parent.add_child(nav_row)

	if step==Data.STEP_LEARN:
		_play_btn = UI.button(_tr("⏸ Pause", "⏸ ရပ်မည်", "⏸ 停止") if lesson_playing else _tr("▶ Play", "▶ ဖွင့်မည်", "▶ 再生"), _toggle_lesson_play, false, 100, 13)
		_play_btn.name = "Stage8LessonPlayPause"
		nav_row.add_child(_play_btn)
	if lesson_index in [0,1,2,4] or (lesson_index==3 and Progress.get_language()=="mm"):
		var replay:=UI.button(_tr("Replay","ပြန်ကြည့်မည်","もう一度見る"),func():_select_lesson(lesson_index),false,130,13)
		replay.name="Stage8ReplayTour";nav_row.add_child(replay)
	if lesson_index > 0:
		var prev_ls := UI.button(_tr("‹ Back", "‹ အနောက်", "‹ 戻る"), func():
			_select_lesson(lesson_index - 1)
		, false, 120, 14)
		prev_ls.name = "Stage8PrevLessonButton"
		nav_row.add_child(prev_ls)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav_row.add_child(sp)
	if lesson_index < Data.LESSONS.size() - 1:
		var next_ls := UI.button(_tr("Next Step ›", "နောက်တစ်ဆင့် ›", "次へ ›"), func():
			_select_lesson(lesson_index + 1)
		, true, 160, 15)
		next_ls.name = "Stage8NextLessonButton"
		nav_row.add_child(next_ls)

	var start_lbl := _tr("Back to Challenge →", "စိန်ခေါ်မှုသို့ ပြန်သွားမည် →", "挑戦に戻る →") if _came_from_quiz else _tr("Play 8 Questions →", "စိန်ခေါ်မှု (၈) ခု ဆော့မည် →", "8問に挑む →")
	var start_quiz := UI.button(start_lbl, func():
		step = Data.STEP_QUIZ
		_came_from_quiz = false
		_save_session()
		_build()
	, lesson_index == Data.LESSONS.size() - 1, 210, 14)
	start_quiz.name = "Stage8StartQuizButton"
	nav_row.add_child(start_quiz)
	start_quiz.visible = lesson_index == Data.LESSONS.size()-1 or _came_from_quiz

func _build_quiz_workspace(parent:VBoxContainer)->void:
	var q:Dictionary=Data.QUESTIONS[question_index]
	var centered:=VBoxContainer.new();centered.name="Stage8ExerciseCenter";centered.size_flags_vertical=Control.SIZE_EXPAND_FILL;centered.size_flags_horizontal=Control.SIZE_EXPAND_FILL;parent.add_child(centered)
	var body:=HBoxContainer.new();body.name="Stage8ExerciseBody";body.add_theme_constant_override("separation",12);centered.add_child(body)
	body.size_flags_vertical=Control.SIZE_EXPAND_FILL;body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	body.custom_minimum_size=Vector2(0,430)
	var view:=preload("res://Levels/Level7/LightQuestionCard.gd").new();view.name="Stage8ReferenceQuestion";view.question=q;view.index=question_index;view.display_number=question_order.find(question_index)+1;view.selected=answers[question_index]
	view.size_flags_horizontal=Control.SIZE_EXPAND_FILL;view.size_flags_vertical=Control.SIZE_EXPAND_FILL;view.picked.connect(_pick_answer);view.drawing_requested.connect(_show_drawing_zoom);body.add_child(view)
	if str(q.input)=="number":view.set_field(_make_number_input(q))
	_build_answer_summary(body)
	var bottom:=HBoxContainer.new();parent.add_child(bottom)
	bottom.add_theme_constant_override("separation",10)
	var spacer:=Control.new();spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL;bottom.add_child(spacer)
	var action:=UI.button(_tr("Finish ✓","Finish ✓","完了 ✓") if _all_inputs_ready() else _tr("Next →","Next →","次へ →"),_advance_question,true,130,15)
	action.name="Stage8QuizActionButton";action.custom_minimum_size.y=40;action.disabled=not _current_answer_ready();bottom.add_child(action)
	_sync_answer_gate()

func _show_drawing_zoom()->void:
	if find_child("Stage8DrawingZoom",true,false)!=null:return
	var target:Control=find_child("Stage8AnswerCard",true,false)
	if target==null:return
	var viewer:=preload("res://Levels/Level7/DrawingZoom.gd").new()
	target.add_child(viewer)

func _build_review_view(parent:VBoxContainer)->void:
	parent.name="Stage8ReviewCard"
	if _all_correct():
		_show_completion.call_deferred()
		return
	_build_wrong_review(parent)

func _build_wrong_review(parent:VBoxContainer)->void:
	parent.add_child(_label(_tr("Answer review","အဖြေစစ်ဆေးချက်","回答の確認"),19,true))
	var table:=PanelContainer.new();table.name="Stage8ResultPanel";table.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var style:=UI.box(Color.WHITE,Color("c5dff5"),10,0);style.shadow_size=0;table.add_theme_stylebox_override("panel",style);parent.add_child(table)
	var scroll:=ScrollContainer.new();scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;table.add_child(scroll)
	var rows:=VBoxContainer.new();rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL;rows.add_theme_constant_override("separation",0);scroll.add_child(rows)
	var header:=HBoxContainer.new();header.custom_minimum_size.y=40;header.add_theme_constant_override("separation",12)
	var head_panel:=PanelContainer.new();head_panel.add_theme_stylebox_override("panel",UI.box(Color("e5f2ff"),Color.TRANSPARENT,0,10));rows.add_child(head_panel);head_panel.add_child(header)
	var headings:Array=[_tr("No.","နံပါတ်","番号"),_tr("Your answer","သင့်အဖြေ","あなたの回答"),_tr("Result","မှား / မှန်","正誤"),_tr("Feedback","Feedback","フィードバック")]
	for column in range(4):_result_cell(header,headings[column],column,true)
	for position in range(Data.QUESTION_COUNT):
		var i:int=question_order[position];var correct:bool=answers[i]==int(Data.QUESTIONS[i].correct)
		var panel:=PanelContainer.new();panel.name="Stage8ResultRow_%d"%i
		var row_style:=UI.box(Color.WHITE if correct else Color("fff6f6"),Color("d7e6f3"),0,10);row_style.set_border_width_all(0);row_style.border_width_bottom=1
		if not correct:row_style.border_width_left=3;row_style.border_color=Color("e78686")
		row_style.shadow_size=0;panel.add_theme_stylebox_override("panel",row_style);rows.add_child(panel)
		var row:=HBoxContainer.new();row.custom_minimum_size.y=36;row.add_theme_constant_override("separation",12);panel.add_child(row)
		_result_cell(row,"%02d"%[position+1],0,true)
		_result_cell(row,char(65+answers[i]) if i==7 else _answer_text(i),1)
		var status:=_result_cell(row,_tr("✓ Correct","✓ မှန်","✓ 正解") if correct else _tr("× Incorrect","× မှား","× 不正解"),2,true)
		status.add_theme_color_override("font_color",Color("168273") if correct else Color("bb4c43"))
		var feedback:String="—"
		if not correct:
			feedback=_tr("Check the drawing and your choice again.","ပုံနဲ့ ရွေးထားတဲ့အဖြေကို ပြန်စစ်ကြည့်ပါ။","図と選んだ答えを見直してください。")
			if Data.QUESTIONS[i].input=="number":feedback=_tr("Check the entered value again.","ဖြည့်ထားတဲ့ တန်ဖိုးကို ပြန်စစ်ကြည့်ပါ။","入力した数値を見直してください。")
			if i==6:feedback=_tr("Check the feet-to-mm conversion.","ပေမှ မီလီမီတာ ပြောင်းတွက်ထားတာကို ပြန်စစ်ပါ။","フィートからmmへの換算を確認してください。")
		_result_cell(row,feedback,3)
	var bottom:=HBoxContainer.new();bottom.alignment=BoxContainer.ALIGNMENT_END;parent.add_child(bottom)
	var retry:=UI.button(_tr("Restart ↻","ပြန်စမည် ↻","最初から回答 ↻"),_restart_questions,true,150,14);retry.name="Stage8RetryWrongButton";bottom.add_child(retry)

func _result_cell(row:HBoxContainer,value:String,column:int,bold:bool=false)->Label:
	var cell:=_label(value,14,bold);cell.size_flags_horizontal=Control.SIZE_EXPAND_FILL;cell.size_flags_stretch_ratio=[1.0,2.2,1.5,3.2][column]
	cell.custom_minimum_size.x=[60,120,95,170][column];cell.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;row.add_child(cell)
	return cell

func _shuffle_questions()->void:
	var previous:=question_order.duplicate()
	question_order.assign(range(Data.QUESTION_COUNT));question_order.shuffle()
	if question_order==previous:
		question_order.append(question_order.pop_front())

func _restart_questions()->void:
	if not _editor_preview and step==Data.STEP_REVIEW and not _all_correct():Progress.record_retry(8)
	if is_instance_valid(_voice):_voice.stop()
	_shuffle_questions()
	_resume_question=false
	_speech_key=""
	step=Data.STEP_QUIZ
	question_index=question_order[0]
	review_index=0
	answers.fill(-1)
	number_answers.fill("")
	_scored_questions.fill(false)
	_completion_shown=false;_save_session();_build()

func _on_learn_action(action: String, val: int) -> void:
	_lesson_autoplay=false
	if action == "focus_door":
		focus_door = clampi(val, 0, 3)
		if is_instance_valid(_lesson_diagram):
			_lesson_diagram.focus_on_door(focus_door)
	elif action == "door_type":
		demo_door_type = clampi(val, 0, 2)
		if is_instance_valid(_lesson_diagram):
			_lesson_diagram.demo_door_type = demo_door_type
			_lesson_diagram.queue_redraw()
	elif action == "cupboard_pos":
		demo_inside_zone = val == 1
		if is_instance_valid(_lesson_diagram):
			_lesson_diagram.demo_inside_zone = demo_inside_zone
			_lesson_diagram.queue_redraw()
	elif action == "select_mm":
		selected_mm = val
		_save_session()
		_build()

func _select_lesson(idx: int) -> void:
	_speech_key=""
	lesson_index = clampi(idx, 0, Data.LESSONS.size() - 1)
	lesson_playing = true;_lesson_autoplay=true
	if lesson_index==0:focus_door=0
	if lesson_index==1:demo_door_type=0;demo_inside_zone=true
	_save_session()
	_build()

func _toggle_lesson_play() -> void:
	lesson_playing = not lesson_playing
	if is_instance_valid(_voice):_voice.stream_paused=not lesson_playing
	if is_instance_valid(_lesson_video):_lesson_video.paused=not lesson_playing
	if is_instance_valid(_lesson_diagram):
		_lesson_diagram.set_playing(lesson_playing)
	if is_instance_valid(_play_btn):
		_play_btn.text = _tr("⏸ Pause", "⏸ ရပ်မည်", "⏸ 停止") if lesson_playing else _tr("▶ Play", "▶ ဖွင့်မည်", "▶ 再生")

func _jump_step(target: int) -> void:
	step = clampi(target, Data.STEP_LEARN, Data.STEP_QUIZ)
	_came_from_quiz = false
	_save_session()
	_build()

func _make_number_input(q:Dictionary)->LineEdit:
	var input:=LineEdit.new();input.name="Stage8NumberInput";input.placeholder_text=_number_placeholder(q);input.max_length=14
	input.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_NUMBER_DECIMAL
	input.text=number_answers[question_index];input.size_flags_horizontal=Control.SIZE_EXPAND_FILL;input.custom_minimum_size.y=52
	input.add_theme_stylebox_override("normal",UI.box(Color("f3faff"),Color("3d9fc2"),9,10))
	input.add_theme_stylebox_override("focus",UI.box(Color.WHITE,Color("1685cf"),9,10))
	input.add_theme_color_override("font_color",Color("193950"));input.add_theme_color_override("font_placeholder_color",Color("6b879c"))
	input.add_theme_font_size_override("font_size",16);input.add_theme_font_override("font",UI.font_for_text(input.placeholder_text,false))
	input.text_submitted.connect(func(_value:String):_advance_question())
	input.text_changed.connect(func(value:String):
		number_answers[question_index]=value;answers[question_index]=-1
		var action=find_child("Stage8QuizActionButton",true,false)
		if action!=null:
			action.disabled=not _answers_unlocked() or not _current_answer_ready()
			action.text=_tr("Finish ✓","Finish ✓","完了 ✓") if _all_inputs_ready() else _tr("Next →","Next →","次へ →")
		_refresh_answer_summary()
		_save_session()
	)
	return input

func _number_placeholder(q:Dictionary)->String:
	match str(q.id):
		"v2_3400":return _tr("Answer to two decimal places","အဖြေကို ဒသမ နှစ်နေရာအထိ ယူပေးပါ","小数第2位まで入力してください")
		"v2_count":return _tr("Enter the total number of doors","တံခါး စုစုပေါင်းအရေအတွက်ကို ဖြည့်ပါ","ドアの合計数を入力してください")
		"v2_inch","v2_person":return _tr("Enter the answer in millimeters","အဖြေကို မီလီမီတာဖြင့် ဖြည့်ပါ","答えをミリメートルで入力してください")
	return _tr("Enter your answer","အဖြေကို ရေးပါ","答えを入力してください")

func _normalized_number(value:String)->String:
	var normalized:=value.strip_edges().replace(",",".")
	for i in range(10):normalized=normalized.replace("၀၁၂၃၄၅၆၇၈၉"[i],str(i))
	return normalized

func _valid_number(value:String)->bool:
	var normalized:=_normalized_number(value)
	return normalized.is_valid_float() and normalized.to_float()>=0 and is_finite(normalized.to_float())

func _commit_number(value:String)->bool:
	if not _valid_number(value):return false
	var normalized:=_normalized_number(value)
	var parsed:float=normalized.to_float()
	number_answers[question_index]=str(int(parsed)) if parsed==floor(parsed) else str(parsed)
	var q:Dictionary=Data.QUESTIONS[question_index]
	answers[question_index]=0 if absf(normalized.to_float()-float(q.expected))<=float(q.tolerance) else 1
	return true

func _submit_number(value:String)->void:
	if _commit_number(value):_save_session();_build()

func _current_answer_ready()->bool:
	if str(Data.QUESTIONS[question_index].input)=="number":return _valid_number(number_answers[question_index])
	return answers[question_index]>=0

func _all_inputs_ready()->bool:
	for i in range(Data.QUESTION_COUNT):
		if i==question_index:
			if not _current_answer_ready():return false
		elif answers[i]<0:return false
	return true

func _advance_question()->void:
	if not _answers_unlocked() or not _current_answer_ready():return
	if str(Data.QUESTIONS[question_index].input)=="number":
		if not _commit_number(number_answers[question_index]):return
	_save_session()
	if _all_answered():_submit_quiz();return
	for offset in range(1,Data.QUESTION_COUNT+1):
		var idx:int=question_order[(question_order.find(question_index)+offset)%Data.QUESTION_COUNT]
		if answers[idx]<0:
			question_index=idx;_save_session();_build();return

func _build_answer_summary(parent:HBoxContainer)->void:
	var panel:=PanelContainer.new();panel.name="Stage8AnswerSummary";panel.custom_minimum_size.x=210;panel.size_flags_vertical=Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel",UI.box(Color("e3eff9"),Color("abcfe9"),4,12));parent.add_child(panel)
	var stack:=VBoxContainer.new();stack.add_theme_constant_override("separation",6);panel.add_child(stack)
	var heading:=_label(_tr("Your Answer","သင့်အဖြေ","あなたの回答"),16,true);heading.name="Stage8SummaryHeading";stack.add_child(heading)
	var count:=0
	for i in range(Data.QUESTION_COUNT):
		if answers[i]>=0:count+=1
	var counter:=_label("%02d / 08"%count,25,true);counter.name="Stage8SummaryCount";counter.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;counter.custom_minimum_size.y=48;counter.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;counter.add_theme_color_override("font_color",Color("d8efff"));counter.add_theme_stylebox_override("normal",UI.box(Color("193e5d"),Color.TRANSPARENT,3,6));stack.add_child(counter)
	for position in range(Data.QUESTION_COUNT):
		var i:int=question_order[position]
		var active:bool=i==question_index
		var row_panel:=PanelContainer.new();row_panel.add_theme_stylebox_override("panel",UI.box(Color("257abc") if active else Color("d1e5f6"),Color("add0ed"),3,4));stack.add_child(row_panel)
		var row:=HBoxContainer.new();row.custom_minimum_size.y=26;row.add_theme_constant_override("separation",6);row_panel.add_child(row)
		var number:=_label("%02d"%[position+1],12,active);number.custom_minimum_size.x=30;number.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;number.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;number.add_theme_color_override("font_color",Color.WHITE if active else Color("22679c"));row.add_child(number)
		var value:=_label("—",12,false);value.name="Stage8SummaryValue_%d"%i;value.custom_minimum_size.x=100;value.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		value.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;value.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;value.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;value.add_theme_stylebox_override("normal",UI.box(Color.WHITE,Color("b6d8f1"),1,3));row.add_child(value);_summary_values[i]=value
	_refresh_answer_summary()

func _refresh_answer_summary()->void:
	for i in _summary_values:
		var value:Label=_summary_values[i]
		var q:Dictionary=Data.QUESTIONS[i]
		var text:String="—"
		if str(q.input)=="number":
			if not number_answers[i].strip_edges().is_empty():text=number_answers[i]+(" "+str(q.unit) if not str(q.unit).is_empty() else "")
		elif answers[i]>=0:text=Data.text(q.options[answers[i]].label,Progress.get_language())
		value.text=text
		value.add_theme_color_override("font_color",Color("126fa6") if text!="—" else Color("8ca2b2"))

func _answer_text(index:int)->String:
	var q:Dictionary=Data.QUESTIONS[index]
	if str(q.input)=="number":return number_answers[index]+(" "+str(q.unit) if not str(q.unit).is_empty() else "")
	return Data.text(q.options[answers[index]].label,Progress.get_language())

func _pick_answer(option_idx: int) -> void:
	if not _answers_unlocked():return
	answers[question_index] = option_idx
	_save_session()
	_build()

func _submit_quiz() -> void:
	for i: int in range(Data.QUESTION_COUNT):
		if answers[i] != int(Data.QUESTIONS[i].correct):
			if not _scored_questions[i]:
				mistakes += 1
				if not _editor_preview:
					Rating.mistake(8)
				_scored_questions[i] = true
	if _all_correct():
		step = Data.STEP_REVIEW
		if not _editor_preview:
			Progress.save_door_state({"step": step, "lesson": lesson_index, "mm": selected_mm, "question": question_index, "answers": answers, "number_answers":number_answers, "question_revision":6, "question_order":question_order, "scored_questions":_scored_questions, "mistakes": mistakes})
			Progress.complete(8)
			Rating.finish(8)
		_build()
	else:
		step = Data.STEP_REVIEW
		review_index = 0
		for i: int in range(Data.QUESTION_COUNT):
			if answers[i] != int(Data.QUESTIONS[i].correct):
				review_index = i
				break
		_save_session()
		_build()

func _show_completion() -> void:
	if find_child("Stage8CompleteOverlay",true,false)!=null:return
	_completion_shown=true
	var popup:=preload("res://StageCompleteOverlay.gd").new();popup.name="Stage8CompleteOverlay";popup.stage_index=8
	var stars:int=3 if mistakes==0 else (2 if mistakes<=2 else 1)
	popup.result_override={"stars":stars,"seconds":maxi(1,ceili(_elapsed)),"mistakes":mistakes}
	popup.configure("","",_tr("View Levels","အဆင့်များကြည့်မည်","ステージ一覧"),"Main Menu")
	popup.next_requested.connect(_go_levels);popup.levels_requested.connect(_go_levels);popup.home_requested.connect(_go_home);popup.retry_requested.connect(_retry)
	add_child(popup)

func _save_session() -> void:
	if _editor_preview or _session_save_suspended:
		return
	Progress.save_door_state({
		"step": step,
		"lesson": lesson_index,
		"mm": selected_mm,
		"question": question_index,
		"answers": answers, "number_answers":number_answers, "question_revision":6, "question_order":question_order, "scored_questions":_scored_questions,
		"mistakes": mistakes, "elapsed":_elapsed,
	})

func _suspend_session_save() -> void:
	_session_save_suspended = true

func _retry() -> void:
	_speech_key=""
	if is_instance_valid(_voice):
		_voice.stop()
	step = Data.STEP_LEARN
	lesson_index = 0
	demo_door_type = 0
	demo_inside_zone = true
	selected_mm = 900
	lesson_playing = true
	_shuffle_questions()
	question_index = question_order[0]
	answers.assign([-1, -1, -1, -1, -1, -1, -1, -1])
	number_answers.assign(["","","","","","","",""])
	_scored_questions.assign([false, false, false, false, false, false, false, false])
	mistakes = 0
	_elapsed = 0.0
	_completion_shown = false
	_came_from_quiz = false
	if not _editor_preview:
		Rating.begin(8, true)
	_save_session()
	_build()

func _language(value: String) -> void:
	if _editor_preview:
		Progress._language = value
	else:
		Progress.set_language(value)
	_build()

func _go_levels() -> void:
	_save_session()
	get_tree().paused = false
	Progress.show_levels_on_open = true
	get_tree().change_scene_to_file("res://GameMenu.tscn")

func _go_home() -> void:
	_save_session()
	get_tree().paused = false
	Progress.show_home_on_open = true
	Progress.show_levels_on_open = false
	get_tree().change_scene_to_file("res://GameMenu.tscn")

func _open_game_menu() -> void:
	if is_instance_valid(_pause_menu):
		return
	_save_session()
	var menu := preload("res://GameMenu.gd").new()
	menu.is_pause_overlay = true
	menu.pause_level = 8
	menu.process_mode = Node.PROCESS_MODE_ALWAYS
	var previous_language:String=Progress.get_language()
	menu.resume_requested.connect(func():
		get_tree().paused = false
		menu.queue_free()
		_pause_menu = null
		if previous_language!=Progress.get_language():_build()
	)
	_pause_menu = menu
	add_child(menu)
	get_tree().paused = true
