extends RefCounted
const Equipment=preload("res://Levels/Level4/EquipmentCatalog.gd")
const EquipmentRequest=preload("res://Levels/Level4/EquipmentRequest.gd")
const Rating=preload("res://StageRating.gd")
const Awareness=preload("res://Stage7/Stage7Data.gd")
const AVAILABLE_STAGE_IDS: Array[int]=[7,1,2,3,4,5,8,9,10]
const Parts=preload("res://Stage3Assets/Model/JapaneseParts.gd")
# Shared language and level progress. Works in desktop builds and in Web user:// storage.
# Scene IDs are permanent save keys. Only their positions are player-facing.
# Door and unit lessons retain save ID 8 and occupy player-facing Level 7.
const STAGE_IDS: Array[int] = [7,1,2,3,4,5,8,6,9,10]
const SAVE_PATH := "user://sketch_challenge_progress_v8.cfg"
static var _loaded: bool = false
static var _stage1_cleared: bool = false
static var _stage2_cleared: bool = false
static var _stage3_cleared: bool = false
static var _stage3_verified_pass: bool = false
const KITCHEN_CORRECT: Array[int]=[2,1]
static var _stage4_cleared: bool = false
static var _stage5_cleared: bool=false
static var _stage8_cleared:bool=false
static var _door_state:Dictionary={}
static var _stage9_cleared:=false
static var consultation:Dictionary={}
static var _stage10_cleared: bool=false
static var _dishwasher: Dictionary={}
static var _stage7_cleared: bool=false
static var _stage7_visited: Array[bool]=[false,false,false,false,false,false,false,false]
static var _stage7_lesson: int=0
static var _stage7_phase: int=0
static var _stage7_question: int=0
static var _stage7_order: Array[int]=[0,1,2,3,4,5]
static var _stage7_answers: Array[int]=[-1,-1,-1,-1,-1,-1]
static var _stage7_scored: bool=false
static var _equipment_choices: Array[String] = Equipment.empty_choices()
static var _equipment_step: int = 0
static var _last_played: int = 0
static var _resume_stage: int = 0
static var _stage1_draft: Array[PackedVector2Array] = []
static var _stage1_zoom: float = 1.0
static var _stage1_pan := Vector2(72,60)
static var _stage2_draft: String = ""
static var _stage3_choices: Array[int]=[-1,-1]
static var _stage3_choices_scored: bool=false
static var _stage3_step: int = 0
static var _stage3_answers: Array[String]=["","","","","","","",""]
static var _stage3_solved: Array[bool]=[false,false,false,false,false,false,false,false]
static var _stage3_submitted: Array[bool]=[false,false,false,false,false,false,false,false]
static var _stage3_parts_scored: bool=false
static var _stage3_confirmation_pending: bool=false
static var _language: String = "jp"
static var show_levels_on_open: bool = false
static var show_home_on_open: bool = false
# Set only by the Level Select button; skip the redundant Stage 1 intro screen.
static var launch_from_level_menu: bool = false

# Old failed_checks counted submissions, including attempts never retried.
# Start a separate per-stage history for explicit retries after a failed result.
static var _retry_counts:Dictionary={}

static func record_retry(stage:int) -> void:
	_ensure_loaded()
	_retry_counts[stage]=int(_retry_counts.get(stage,0))+1
	_save()

static func retry_count(stage:int) -> int:
	_ensure_loaded()
	return int(_retry_counts.get(stage,0))

static func retry_text(stage:int,preview:int=-1) -> String:
	var count:int=preview if preview>=0 else retry_count(stage)
	return {"mm":"ပြန်ကြိုးစားမှု %d ကြိမ်","jp":"再挑戦 %d 回","en":"Retries: %d"}.get(get_language(),"Retries: %d")%count

static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists("user://level10_testing.cfg"):
		var legacy:=ConfigFile.new()
		if legacy.load("user://level6_testing.cfg")==OK:legacy.save("user://level10_testing.cfg")
	_reset_awareness_attempt()
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		for id in AVAILABLE_STAGE_IDS:
			_retry_counts[id]=maxi(0,int(config.get_value("stage_retries",str(id),0)))
		_stage1_cleared = bool(config.get_value("progress", "stage1_cleared", false))
		_stage2_cleared = bool(config.get_value("progress", "stage2_cleared", false))
		_stage3_cleared = bool(config.get_value("progress", "stage3_cleared", false))
		_stage3_verified_pass=bool(config.get_value("progress","stage3_verified_pass",false))
		_stage4_cleared = bool(config.get_value("progress","stage4_cleared",false))
		_dishwasher=_validated_dishwasher_state(config.get_value("dishwasher","state",{}))
		_stage5_cleared=bool(config.get_value("progress","stage5_cleared",false)) and _dishwasher.phase==3
		_stage9_cleared=bool(config.get_value("progress","stage9_cleared",false))
		var saved9=config.get_value("session","consultation",{})
		consultation=saved9 if saved9 is Dictionary else {}
		_stage10_cleared=bool(config.get_value("progress","stage10_cleared",config.get_value("progress","stage6_cleared",false)))
		_stage7_cleared = bool(config.get_value("progress","stage7_cleared",false))
		var viewed: Variant=config.get_value("awareness","visited",[])
		if viewed is Array and viewed.size()==8:
			for i in range(8):_stage7_visited[i]=bool(viewed[i])
		_stage7_lesson=clampi(int(config.get_value("awareness","lesson",0)),0,7)
		_stage7_phase=clampi(int(config.get_value("awareness","phase",0)),0,2)
		_stage7_question=clampi(int(config.get_value("awareness","question",0)),0,5)
		var saved_order: Variant=config.get_value("awareness","order",[])
		if _valid_awareness_order(saved_order):_stage7_order.assign(saved_order)
		var quiz: Variant=config.get_value("awareness","answers",[])
		if quiz is Array and quiz.size()==6 and int(config.get_value("awareness","quiz_version",0))==4:
			for i in range(6):
				var answer: int=int(quiz[i])
				_stage7_answers[i]=answer if answer in Awareness.QUIZ_OPTIONS[i] else -1
		_stage7_scored=bool(config.get_value("awareness","scored",false)) and int(config.get_value("awareness","quiz_version",0))==4
		if int(config.get_value("awareness","quiz_version",0))!=4:
			_stage7_question=0
			_stage7_cleared=false
		if _stage7_visited.count(true)<8:_stage7_phase=0
		elif _stage7_phase==2 and _stage7_answers.has(-1):_stage7_phase=1
		_door_state=config.get_value("door","state",{}) if config.get_value("door","state",{}) is Dictionary else {}
		_stage8_cleared=bool(config.get_value("progress","stage8_cleared",false)) and _door_attempt_passed()
		var equipment: Variant = config.get_value("equipment","choices",[])
		if equipment is Array: _equipment_choices.assign(Equipment.migrate_choices(equipment,int(config.get_value("equipment","version",1))))
		_equipment_step = clampi(int(config.get_value("equipment","step",0)),0,Equipment.COUNT)
		if not EquipmentRequest.evaluate(_equipment_choices).correct: _stage4_cleared = false
		var saved_lang: String = str(config.get_value("settings", "language", "jp"))
		_language = saved_lang if saved_lang in ["jp", "mm", "en"] else "jp"
		# Migrate a removed-stage session without losing completed missions or drafts.
		_resume_stage = int(config.get_value("session","stage",0))
		if _resume_stage==6:_resume_stage=10
		if _resume_stage not in AVAILABLE_STAGE_IDS:_resume_stage=0
		_last_played=int(config.get_value("session","last_played",_resume_stage))
		_stage1_draft.clear()
		for segment in config.get_value("session","drawing",[]):
			if segment is PackedVector2Array and segment.size()==2: _stage1_draft.append(segment)
		_stage1_zoom = clampf(float(config.get_value("session","zoom",1.0)),0.1,8.0)
		_stage1_pan = config.get_value("session","pan",Vector2(72,60))
		_stage2_draft = str(config.get_value("session","answer",""))
		_stage3_step = clampi(int(config.get_value("session","step",0)),0,Parts.CHALLENGE_STEPS)
		_reset_kitchen_parts()
		var saved_choices: Variant=config.get_value("session","kitchen_choices",[-1,-1])
		if saved_choices is Array and saved_choices.size()==2:
			_stage3_choices.assign([clampi(int(saved_choices[0]),-1,4),clampi(int(saved_choices[1]),-1,3)])
		_stage3_choices_scored=bool(config.get_value("session","kitchen_choices_scored",false))
		var version: int=int(config.get_value("session","parts_version",0))
		if version in [1,2,3,4,5]:
			var answers: Variant=config.get_value("session","parts_answers",[])
			var solved: Variant=config.get_value("session","parts_solved",[])
			if answers is Array and solved is Array and answers.size()==solved.size() and answers.size() in [5,Parts.COUNT]:
				for i in range(mini(answers.size(),Parts.COUNT)):
					_stage3_answers[i]=str(answers[i])
					_stage3_solved[i]=bool(solved[i])
		else:
			# Preserve progress from the former sequential picture-selection challenge.
			var names: Array[String]=Parts.NAMES
			for i in range(clampi(_stage3_step-2,0,5)):
				_stage3_answers[i]=names[i]
				_stage3_solved[i]=true
		# Slot 4 changed from waist wall to drawer handle. Never reuse its old
		# answer or solved flag; keep the other seven slots and best results.
		if version<3:
			_stage3_answers[3]=""
			_stage3_solved[3]=false
		if version<4:
			# The former board is replaced by the handle; the former handle slot is now floor.
			var handle_answer: String=_stage3_answers[3]
			var handle_solved: bool=_stage3_solved[3]
			_stage3_answers[1]=handle_answer if version>=3 else ""
			_stage3_solved[1]=handle_solved if version>=3 else false
			_stage3_answers[3]=""
			_stage3_solved[3]=false
		for i in range(Parts.COUNT):
			if _stage3_solved[i] and not Parts.is_correct(i,_stage3_answers[i]):_stage3_solved[i]=false
		_stage3_submitted.assign(_stage3_solved)
		if version>=5:
			var submitted: Variant=config.get_value("session","parts_submitted",[])
			if submitted is Array and submitted.size()==Parts.COUNT:
				for i in range(Parts.COUNT):_stage3_submitted[i]=bool(submitted[i]) and not Parts.normalize(_stage3_answers[i]).is_empty()
		_stage3_parts_scored=bool(config.get_value("session","parts_scored",false)) if version>=5 else false
		_stage3_confirmation_pending=bool(config.get_value("session","parts_confirmation_pending",false)) and _stage3_submitted.count(true)==Parts.COUNT and not _stage3_parts_scored
		# Completed old attempts retain their results; partial attempts keep verified answers.
		if version<2 and _stage3_cleared and _stage3_step==7:
			_stage3_step=Parts.CHALLENGE_STEPS
		elif _stage3_step>=2 and (_stage3_step<Parts.CHALLENGE_STEPS or (version<4 and not _stage3_cleared)):
			_stage3_step=2+_stage3_submitted.count(true)
		# Existing verified saves remain resumable after this update.
		if _resume_stage==0 and (_stage1_cleared or _stage2_cleared or _stage3_cleared):
			_resume_stage = next_stage()
			if _stage3_cleared and completed_count()==3: _stage3_step=Parts.CHALLENGE_STEPS

		if _stage3_step>=2 and _stage3_submitted.count(true)<Parts.COUNT:_stage3_step=2+_stage3_submitted.count(true)
		# Previous versions completed Stage 3 even with wrong picture choices.
		# A verified pass persists across replays; unverified old completions must qualify.
		if not _stage3_verified_pass:_stage3_verified_pass=_stage3_cleared and kitchen_attempt_passed()
		_stage3_cleared=_stage3_verified_pass

static func _save() -> void:
	var config := ConfigFile.new()
	for id in _retry_counts:config.set_value("stage_retries",str(id),_retry_counts[id])
	config.set_value("progress", "stage1_cleared", _stage1_cleared)
	config.set_value("progress", "stage2_cleared", _stage2_cleared)
	config.set_value("progress", "stage3_cleared", _stage3_cleared)
	config.set_value("progress","stage3_verified_pass",_stage3_verified_pass)
	config.set_value("progress","stage4_cleared",_stage4_cleared)
	config.set_value("progress","stage5_cleared",_stage5_cleared)
	config.set_value("door","state",_door_state)
	config.set_value("progress","stage8_cleared",_stage8_cleared)
	config.set_value("dishwasher","state",_dishwasher)
	config.set_value("progress","stage7_cleared",_stage7_cleared)
	config.set_value("progress","stage9_cleared",_stage9_cleared)
	config.set_value("session","consultation",consultation)
	config.set_value("progress","stage10_cleared",_stage10_cleared)
	config.set_value("awareness","visited",_stage7_visited)
	config.set_value("awareness","lesson",_stage7_lesson)
	config.set_value("awareness","phase",_stage7_phase)
	config.set_value("awareness","question",_stage7_question)
	config.set_value("awareness","answers",_stage7_answers)
	config.set_value("awareness","quiz_version",4)
	config.set_value("awareness","order",_stage7_order)
	config.set_value("awareness","scored",_stage7_scored)
	config.set_value("equipment","choices",_equipment_choices)
	config.set_value("equipment","step",_equipment_step)
	config.set_value("equipment","version",Equipment.SCHEMA_VERSION)
	config.set_value("settings", "language", _language)
	config.set_value("session","stage",_resume_stage)
	config.set_value("session","last_played",_last_played)
	config.set_value("session","drawing",_stage1_draft)
	config.set_value("session","zoom",_stage1_zoom)
	config.set_value("session","pan",_stage1_pan)
	config.set_value("session","answer",_stage2_draft)
	config.set_value("session","step",_stage3_step)
	config.set_value("session","kitchen_choices",_stage3_choices)
	config.set_value("session","kitchen_choices_scored",_stage3_choices_scored)
	config.set_value("session","parts_version",5)
	config.set_value("session","parts_submitted",_stage3_submitted)
	config.set_value("session","parts_scored",_stage3_parts_scored)
	config.set_value("session","parts_confirmation_pending",_stage3_confirmation_pending)
	config.set_value("session","parts_answers",_stage3_answers)
	config.set_value("session","parts_solved",_stage3_solved)
	var result := config.save(SAVE_PATH)
	if result != OK:
		push_warning("Could not save game progress: " + str(result))

static func get_language() -> String:
	_ensure_loaded()
	return _language

static func set_language(lang: String) -> void:
	_ensure_loaded()
	if lang not in ["jp", "mm", "en"]:
		return
	_language = lang
	_save()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("try { localStorage.setItem('kitchenLanguage',"+JSON.stringify(lang)+"); } catch(e) {}",true)
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		var manager := tree.root.get_node_or_null("LocaleManager")
		if manager != null: manager.call("set_language",lang)

static func is_level_unlocked(level: int) -> bool:
	_ensure_loaded()
	return level in AVAILABLE_STAGE_IDS

static func unlock_level(level: int) -> void:
	if level==2: complete(1)

static func display_number(stage: int) -> int:
	return STAGE_IDS.find(stage) + 1

static func last_played() -> int:
	_ensure_loaded()
	return _last_played if _last_played in AVAILABLE_STAGE_IDS else _resume_stage

static func available_stage_ids() -> Array[int]:
	return AVAILABLE_STAGE_IDS.duplicate()

static func get_highest_unlocked() -> int:
	_ensure_loaded()
	return 10

static func is_completed(stage: int) -> bool:
	_ensure_loaded()
	if stage==8:return _stage8_cleared
	if stage==9:return _stage9_cleared
	if stage==10:return _stage10_cleared
	return _stage1_cleared if stage == 1 else (_stage2_cleared if stage == 2 else (_stage3_cleared if stage == 3 else (_stage4_cleared if stage == 4 else (_stage5_cleared if stage==5 else (_stage7_cleared if stage==7 else false)))))

static func complete(stage: int) -> void:
	_ensure_loaded()
	if stage == 1: _stage1_cleared = true
	elif stage == 2: _stage2_cleared = true
	elif stage == 3:
		if _stage3_confirmation_pending or not kitchen_attempt_passed():return
		_stage3_cleared = true
		_stage3_verified_pass = true
	elif stage == 4:
		if not EquipmentRequest.evaluate(_equipment_choices).correct: return
		_stage4_cleared = true
	elif stage == 5:
		if _validated_dishwasher_state(_dishwasher).phase!=3:return
		_stage5_cleared=true
	elif stage == 8:
		if not _door_attempt_passed():return
		_stage8_cleared=true
	elif stage == 9:
		if not preload("res://Levels/Level9/Consultation.gd").passed(consultation):return
		_stage9_cleared=true
	elif stage == 10:
		var attempt:=ConfigFile.new()
		if attempt.load("user://level10_testing.cfg")!=OK:return
		if not preload("res://Levels/Level6/Mission.gd").evaluate(attempt.get_value("attempt","configuration",{}),attempt.get_value("attempt","items",[])).correct:return
		_stage10_cleared=true
	elif stage == 7:
		if not awareness_passed():return
		_stage7_cleared=true
	else: return
	_last_played = stage
	var index := AVAILABLE_STAGE_IDS.find(stage)
	_resume_stage = AVAILABLE_STAGE_IDS[index+1] if index+1 < AVAILABLE_STAGE_IDS.size() else next_stage()
	if stage==1:
		_stage1_draft.clear()
		_stage2_draft=""
	if stage==2:
		_stage2_draft=""
		_stage3_step=0
		_reset_kitchen_parts()
	if stage==3: _stage3_step=Parts.CHALLENGE_STEPS
	_save()

static func completed_count() -> int:
	_ensure_loaded()
	return int(_stage8_cleared)+int(_stage9_cleared)+int(_stage10_cleared)+int(_stage1_cleared)+int(_stage2_cleared)+int(_stage3_cleared)+int(_stage4_cleared)+int(_stage5_cleared)+int(_stage7_cleared)

static func next_stage() -> int:
	for stage in AVAILABLE_STAGE_IDS:
		if not is_completed(stage): return stage
	return AVAILABLE_STAGE_IDS.back()

# Testing option: reset level unlocks, keeping the chosen language.
static func reset_progress(keep_best_scores: bool=false) -> void:
	_ensure_loaded()
	Rating.reset_run(keep_best_scores)
	_retry_counts.clear()
	_stage1_cleared = false
	_stage2_cleared = false
	_stage3_cleared = false
	_stage3_verified_pass = false
	_stage4_cleared = false
	_stage5_cleared=false
	_stage8_cleared=false;_door_state.clear()
	_stage9_cleared=false
	consultation.clear()
	_stage10_cleared=false
	_dishwasher.clear()
	_stage7_cleared = false
	_reset_awareness_attempt()
	_equipment_choices.assign(Equipment.empty_choices())
	_equipment_step = 0
	_resume_stage = 0
	_last_played = 0
	_stage1_draft.clear()
	_stage1_zoom=1.0
	_stage1_pan=Vector2(72,60)
	_stage2_draft=""
	_stage3_step=0
	_reset_kitchen_parts()
	_save()

static func has_session() -> bool:
	_ensure_loaded()
	return _resume_stage in AVAILABLE_STAGE_IDS

static func resume_stage() -> int:
	_ensure_loaded()
	return _resume_stage

static func start_new_game() -> void:
	reset_progress(true)
	open_stage(AVAILABLE_STAGE_IDS[0])

static func open_stage(stage: int, resume: bool = false) -> void:
	_ensure_loaded()
	if stage not in AVAILABLE_STAGE_IDS or not is_level_unlocked(stage): return
	_resume_stage=stage
	_last_played=stage
	if not resume:
		Rating.begin(stage,true)
		if stage==1:
			_stage1_draft.clear()
			_stage1_zoom=1.0
			_stage1_pan=Vector2(72,60)
		if stage==2: _stage2_draft=""
		if stage==8:_door_state.clear()
		if stage==9:consultation.clear()
		if stage==10:ConfigFile.new().save("user://level10_testing.cfg")
		if stage==7:_reset_awareness_attempt()
		if stage==4:
			_equipment_choices.assign(Equipment.empty_choices())
			_equipment_step = 0
		if stage==3:
			_stage3_step=0
			_reset_kitchen_parts()
	_save()

static func save_drawing(lines: Array, zoom: float, pan: Vector2) -> void:
	_ensure_loaded()
	if _stage1_draft==lines and is_equal_approx(zoom,_stage1_zoom) and pan==_stage1_pan: return
	_stage1_draft.clear()
	for segment in lines: _stage1_draft.append(PackedVector2Array(segment))
	_stage1_zoom=zoom
	_stage1_pan=pan
	_save()

static func drawing() -> Array[PackedVector2Array]:
	_ensure_loaded()
	return _stage1_draft.duplicate(true)

static func drawing_view() -> Dictionary:
	_ensure_loaded()
	return {"zoom":_stage1_zoom,"pan":_stage1_pan}

static func save_answer(answer: String) -> void:
	_ensure_loaded()
	if _stage2_draft==answer: return
	_stage2_draft=answer
	_save()

static func answer() -> String:
	_ensure_loaded()
	return _stage2_draft

static func save_kitchen_step(step: int) -> void:
	_ensure_loaded()
	if _stage3_step==step: return
	_stage3_step=clampi(step,0,Parts.CHALLENGE_STEPS)
	_save()

static func kitchen_step() -> int:
	_ensure_loaded()
	return _stage3_step

static func _reset_kitchen_parts() -> void:
	_stage3_choices.assign([-1,-1])
	_stage3_choices_scored=false
	_stage3_answers.assign(["","","","","","","",""])
	_stage3_solved.assign([false,false,false,false,false,false,false,false])
	_stage3_submitted.assign([false,false,false,false,false,false,false,false])
	_stage3_parts_scored=false
	_stage3_confirmation_pending=false

static func kitchen_confirmation_pending() -> bool:
	_ensure_loaded()
	return _stage3_confirmation_pending

static func kitchen_parts() -> Dictionary:
	_ensure_loaded()
	return {"answers":_stage3_answers.duplicate(),"solved":_stage3_solved.duplicate(),"submitted":_stage3_submitted.duplicate()}

static func save_kitchen_parts(answers: Array[String], solved: Array[bool], submitted: Array[bool]=[], await_confirmation: bool=false) -> void:
	_ensure_loaded()
	if answers.size()!=Parts.COUNT or solved.size()!=Parts.COUNT:return
	var committed: Array[bool]=solved.duplicate() if submitted.is_empty() else submitted.duplicate()
	if committed.size()!=Parts.COUNT:return
	_stage3_answers=answers.duplicate()
	_stage3_submitted=committed
	_stage3_confirmation_pending=await_confirmation and committed.count(true)==Parts.COUNT
	for i in range(Parts.COUNT):_stage3_solved[i]=committed[i] and Parts.is_correct(i,answers[i])
	if _stage3_step>=2:_stage3_step=2+_stage3_submitted.count(true)
	_save()

static func score_kitchen_parts() -> void:
	_ensure_loaded()
	if _stage3_confirmation_pending or _stage3_parts_scored or _stage3_submitted.count(true)!=Parts.COUNT:return
	for i in range(Parts.COUNT):
		if not Parts.is_correct(i,_stage3_answers[i]):Rating.mistake(3)
	_stage3_parts_scored=true
	_save()


static func scene_for_stage(stage: int) -> String:
	return {1:"res://main.tscn",2:"res://stage_2.tscn",3:"res://stage_3.tscn",4:"res://Levels/Level4/Level4.tscn",5:"res://Levels/Level5/Level5.tscn",7:"res://Stage7/Stage7.tscn",8:"res://Levels/Level7/Level7.tscn",9:"res://Levels/Level9/Level9.tscn",10:"res://Levels/Level10/Level10.tscn"}.get(stage,"")


static func equipment_choices() -> Dictionary:
	_ensure_loaded()
	return {"choices":_equipment_choices.duplicate(), "step":_equipment_step}

static func save_equipment_choices(choices: Array[String], step: int) -> void:
	_ensure_loaded()
	if choices.size() != Equipment.COUNT: return
	for i in range(Equipment.COUNT):
		if not choices[i].is_empty() and not Equipment.valid_selection(i,choices[i]): return
	_equipment_choices = choices.duplicate()
	if not EquipmentRequest.evaluate(_equipment_choices).correct: _stage4_cleared = false
	_equipment_step = clampi(step,0,Equipment.COUNT)
	_save()


static func kitchen_choices() -> Array[int]:
	_ensure_loaded()
	return _stage3_choices.duplicate()

static func record_kitchen_choice(phase: int,choice: int) -> bool:
	_ensure_loaded()
	if phase<0 or phase>1 or choice<0 or choice>(4 if phase==0 else 3):return false
	if _stage3_choices[phase]>=0:return false
	_stage3_choices[phase]=choice
	_save()
	return true

static func score_kitchen_choices() -> void:
	_ensure_loaded()
	if _stage3_choices_scored:return
	for i in range(2):
		if _stage3_choices[i]>=0 and _stage3_choices[i]!=KITCHEN_CORRECT[i]:Rating.mistake(3)
	_stage3_choices_scored=true
	_save()

static func kitchen_section_status() -> Array[bool]:
	_ensure_loaded()
	var components: bool=_stage3_solved.size()==Parts.COUNT and _stage3_solved.count(true)==Parts.COUNT
	for i in range(Parts.COUNT):
		if not Parts.is_correct(i,_stage3_answers[i]):components=false
	return [_stage3_choices[0]==KITCHEN_CORRECT[0],_stage3_choices[1]==KITCHEN_CORRECT[1],components]

static func kitchen_attempt_passed() -> bool:
	return kitchen_section_status().count(true)==3

static func next_kitchen_step() -> int:
	_ensure_loaded()
	for phase in range(2):
		if _stage3_choices[phase]<0:return phase
	return 2+_stage3_submitted.count(true)

static func kitchen_retry_available() -> bool:
	_ensure_loaded()
	return _stage3_parts_scored and not kitchen_attempt_passed()

static func retry_failed_kitchen_sections() -> int:
	_ensure_loaded()
	score_kitchen_choices()
	for phase in range(2):
		if _stage3_choices[phase]!=KITCHEN_CORRECT[phase]:_stage3_choices[phase]=-1
	_stage3_choices_scored=false
	for i in range(Parts.COUNT):
		if _stage3_solved[i] and not Parts.is_correct(i,_stage3_answers[i]):_stage3_solved[i]=false
	_stage3_submitted.assign(_stage3_solved)
	_stage3_parts_scored=false
	_stage3_confirmation_pending=false
	_stage3_step=next_kitchen_step()
	_resume_stage=3
	_save()
	return _stage3_step

static func kitchen_answered_count() -> int:
	_ensure_loaded()
	return int(_stage3_choices[0]>=0)+int(_stage3_choices[1]>=0)+_stage3_submitted.count(true)


static func _reset_awareness_attempt() -> void:
	_stage7_visited.assign([false,false,false,false,false,false,false,false])
	_stage7_lesson=0;_stage7_phase=0;_stage7_question=0
	var previous: Array[int]=_stage7_order.duplicate()
	_stage7_order.assign([0,1,2,3,4]);_stage7_order.shuffle()
	if _stage7_order==previous.slice(0,5):_stage7_order.append(_stage7_order.pop_front())
	_stage7_order.append(5)
	_stage7_answers.assign([-1,-1,-1,-1,-1,-1]);_stage7_scored=false

static func awareness_state() -> Dictionary:
	_ensure_loaded()
	return {"visited":_stage7_visited.duplicate(),"lesson":_stage7_lesson,"phase":_stage7_phase,"question":_stage7_question,"answers":_stage7_answers.duplicate(),"order":_stage7_order.duplicate(),"scored":_stage7_scored}

static func awareness_visit(index: int) -> void:
	_ensure_loaded()
	if index<0 or index>=8:return
	_stage7_lesson=index;_stage7_visited[index]=true
	_save()

static func awareness_show_lessons() -> void:
	_ensure_loaded();_stage7_phase=0;_save()

static func awareness_begin_quiz() -> bool:
	_ensure_loaded()
	if _stage7_visited.count(true)!=8:return false
	_stage7_phase=1
	var unanswered: int=_awareness_first_unanswered()
	_stage7_question=maxi(0,unanswered)
	_save();return true

static func awareness_set_question(index: int) -> void:
	_ensure_loaded()
	if index<0 or index>5 or _stage7_phase!=1:return
	_stage7_question=index;_save()

static func awareness_answer(index: int, value: int) -> bool:
	_ensure_loaded()
	if _stage7_phase!=1 or _stage7_visited.count(true)!=8 or index!=_stage7_order[_stage7_question]:return false
	if value not in Awareness.QUIZ_OPTIONS[index] or _stage7_answers[index]==value:return false
	_stage7_answers[index]=value;_save();return true

static func awareness_passed() -> bool:
	_ensure_loaded()
	return _stage7_visited.count(true)==8 and _stage7_answers==Awareness.CORRECT

static func retry_awareness_answers() -> void:
	if _stage7_phase!=2 or awareness_passed():return
	record_retry(7)
	_stage7_phase=1
	_stage7_scored=false
	for pos in range(_stage7_order.size()):
		var index:int=_stage7_order[pos]
		if _stage7_answers[index]!=Awareness.CORRECT[index]:
			_stage7_question=pos
			break
	_save()

static func awareness_submit() -> bool:
	_ensure_loaded()
	if _stage7_phase!=1 or _stage7_visited.count(true)!=8 or _stage7_answers.has(-1):return false
	if not _stage7_scored:
		for i in range(6):
			if _stage7_answers[i]!=Awareness.CORRECT[i]:Rating.mistake(7)
		_stage7_scored=true
	_stage7_phase=2;_save();return true

static func _validated_dishwasher_state(value: Dictionary) -> Dictionary:
	var choice: String = str(value.get("drawing",""))
	if choice not in ["match","plain_drawer","middle_drawers"]: choice=""
	var dimensions: Dictionary={}
	var raw: Variant=value.get("dimensions",{})
	if raw is Dictionary:
		for key in ["left_cabinet","right_cabinet","hood_width","wall_from_floor","overall_height","total"]:dimensions[key]=str(raw.get(key,"")).substr(0,5)
	var phase: int=1
	if choice=="match" and int(value.get("phase",1))>=2:phase=2
	if phase==2 and int(value.get("phase",1))==3 and preload("res://Levels/Level5/DimensionMission.gd").evaluate(dimensions).correct:phase=3
	return {"version":7,"phase":phase,"drawing":choice,"dimensions":dimensions,"seed":maxi(1,int(value.get("seed",1))),"mistakes":maxi(0,int(value.get("mistakes",0)))}

static func dishwasher_state() -> Dictionary:
	_ensure_loaded()
	return _dishwasher.duplicate(true)

static func save_dishwasher_state(value: Dictionary) -> void:
	_ensure_loaded()
	_dishwasher = _validated_dishwasher_state(value)
	if _dishwasher.phase!=3:_stage5_cleared=false
	_save()


static func _awareness_first_unanswered() -> int:
	for position in range(6):
		if _stage7_answers[_stage7_order[position]]<0:return position
	return -1

static func _valid_awareness_order(value: Variant) -> bool:
	if not value is Array or value.size()!=6 or int(value[5])!=5:return false
	var ordered: Array=value.duplicate();ordered.sort()
	return ordered==[0,1,2,3,4,5]


static func door_state() -> Dictionary:
	_ensure_loaded()
	return _door_state.duplicate(true)

static func save_door_state(value: Dictionary) -> void:
	_ensure_loaded()
	_door_state = value.duplicate(true)
	if not _door_attempt_passed(): _stage8_cleared = false
	_save()

static func _door_attempt_passed() -> bool:
	var door_data := preload("res://Levels/Level7/DoorData.gd")
	if int(_door_state.get("question_revision",0))!=6:return false
	var ans: Variant = _door_state.get("answers", [])
	if not (ans is Array) or ans.size() != door_data.QUESTION_COUNT: return false
	for i in range(door_data.QUESTION_COUNT):
		if int(ans[i]) != int(door_data.QUESTIONS[i].correct): return false
	return true
