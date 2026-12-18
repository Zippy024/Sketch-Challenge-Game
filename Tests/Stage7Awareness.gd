extends SceneTree
const P=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
const Data=preload("res://Stage7/Stage7Data.gd")
const View=preload("res://Stage7/Stage7View.gd")
const EquipmentRequest=preload("res://Levels/Level4/EquipmentRequest.gd")
func _initialize() -> void:call_deferred("run")
func settle() -> void:await create_timer(.22).timeout
func wall_contains(index: int,kind: int,point: Vector2) -> bool:
 for region in Data.LESSONS[index].wall_regions:
  if int(region.kind)!=kind:continue
  var polygon:=PackedVector2Array()
  for uv in region.points:polygon.append(Vector2(float(uv[0]),float(uv[1])))
  if Geometry2D.is_point_in_polygon(point,polygon):return true
 return false
func run() -> void:
 root.size=Vector2i(1440,810)
 assert(wall_contains(1,0,Vector2(.148,.32)),"Full-wall highlight must cover the gray block")
 assert(wall_contains(1,1,Vector2(.47,.32)) and wall_contains(1,1,Vector2(.645,.45)),"Half-wall highlight must cover both arms of the white band")
 assert(not wall_contains(1,0,Vector2(.148,.42)) and not wall_contains(1,1,Vector2(.47,.45)),"Wall highlights must not cover the stove or sink")
 P.reset_progress()
 var legacy:=ConfigFile.new();assert(legacy.load(P.SAVE_PATH)==OK)
 legacy.set_value("progress","stage7_cleared",true)
 legacy.set_value("awareness","visited",[true,true,true,true,true,true,true,true])
 legacy.set_value("awareness","phase",2);legacy.set_value("awareness","question",2)
 legacy.set_value("awareness","answers",[0,2,4,3,1]);legacy.set_value("awareness","scored",true);legacy.set_value("awareness","quiz_version",3)
 assert(legacy.save(P.SAVE_PATH)==OK);P._loaded=false
 var migrated:=P.awareness_state()
 assert(migrated.answers==[-1,-1,-1,-1,-1,-1] and migrated.question==0 and migrated.phase==1 and not migrated.scored)
 assert(not P.is_completed(7),"An older quiz result cannot clear the new picture-pair assessment")
 assert(migrated.visited.count(true)==8,"Quiz migration must retain the eight studied lessons")
 P.reset_progress();P.set_language("en")
 assert(P.available_stage_ids()==[7,1,2,3,4,5,8,9,10] and P.get_highest_unlocked()==10)
 assert(not P.is_level_unlocked(6) and P.is_level_unlocked(8))
 assert(P.is_level_unlocked(10))
 P.complete(7);assert(not P.is_completed(7))
 assert(not P.awareness_begin_quiz() and not P.awareness_answer(0,0))
 var equipment: Array[String]=[];equipment.assign(EquipmentRequest.CHOICES)
 P.save_equipment_choices(equipment,2)
 P.open_stage(7);change_scene_to_file(P.scene_for_stage(7));await settle()
 var game=current_scene
 assert(P.awareness_state().visited.count(true)==1)
 assert(game.find_child("Stage7QuizTab",true,false).disabled)
 for lang in ["en","mm","jp"]:
  game._change_language(lang);await settle()
  var baseline_frame:=Vector2.ZERO
  for i in range(8):
   game._visit_lesson(i);await settle()
   var plan=game.find_child("AwarenessOriginalPlan",true,false)
   assert(plan!=null and plan.question==-1 and plan.lesson==i)
   assert(game.find_child("AwarenessLessonTitle",true,false).text.contains(Data.text(Data.LESSONS[i].title,lang)))
   assert(game.find_child("AwarenessLessonCount",true,false).text=="%d / 8"%(i+1))
   var annotations: Array=Data.LESSONS[i].annotations
   assert(plan._annotations.size()==annotations.size())
   for j in range(annotations.size()):
    var arrow=plan._annotations[j]
    assert(arrow.get_theme_stylebox("panel").bg_color==Color.WHITE)
    assert(arrow.find_child("AwarenessArrowText",true,false).text==Data.text(annotations[j].text,lang))
    assert(plan.get_global_rect().encloses(arrow.get_global_rect()))
   for node_name in ["AwarenessPhotoCard","AwarenessPlanCard","AwarenessExplanationCard","AwarenessLessonNote"]:
    assert(game.get_global_rect().encloses(game.find_child(node_name,true,false).get_global_rect()),"Overflow: %s %s %d %s %s"%[node_name,lang,i,game.get_global_rect(),game.find_child(node_name,true,false).get_global_rect()])
   var indicator=game.find_child("AwarenessLesson%02d"%(i+1),true,false)
   assert(indicator.mouse_filter==Control.MOUSE_FILTER_IGNORE and indicator.find_child("AwarenessLessonCaption",true,false).text.contains(Data.text(Data.LESSONS[i].title,lang)))
   if i>0:
    var prior=game.find_child("AwarenessLesson%02d"%i,true,false)
    var mark=prior.find_child("LessonVisited",true,false)
    assert(mark is TextureRect and mark.size.x>=24)
    var pixels=mark.get_viewport_transform()*mark.get_global_rect()
    assert(mark.texture.get_size()==pixels.size.round())
    assert(prior.get_global_rect().end.x-mark.get_global_rect().end.x>=12)
   var caption=indicator.find_child("AwarenessLessonCaption",true,false)
   assert(caption.get_line_count()<=2 and indicator.get_global_rect().encloses(caption.get_global_rect()))
   assert(game.find_child("AwarenessLessonTitle",true,false).get_theme_font_size("font_size")<game.find_child("Stage7LearningHeading",true,false).get_theme_font_size("font_size"))
   assert(game.find_child("Stage7LearningHeading",true,false)!=null and game.find_child("Stage7LearnTab",true,false)==null)
   var instruction=game.find_child("Stage7LearningInstruction",true,false)
   var sidebar=game.find_child("AwarenessSidebar",true,false)
   assert(instruction!=null and game.find_child("AwarenessDetailPanel",true,false).is_ancestor_of(instruction),"Instructions belong in the detail panel")
   assert(game.find_child("GameFooterBounds",true,false)==null)
   assert(game.find_child("AwarenessDetailPanel",true,false).is_ancestor_of(game.find_child("Stage7Navigation",true,false)))
   assert(game.find_child("AwarenessDetailPanel",true,false).is_ancestor_of(game.find_child("Stage7LearningHeading",true,false)))
   var next_button=game.find_child("Stage7Next",true,false)
   assert(game.get_global_rect().encloses(next_button.get_global_rect()),"Next must stay visible below the images")
   assert(game.find_child("Stage7LearningHeading",true,false).get_theme_font_size("font_size")==20)
   assert(game.find_child("AwarenessLessonCaption",true,false).get_theme_font_size("font_size")==game._learning_font(17))
   assert(game.find_child("AwarenessLessonNote",true,false).get_theme_font_size("font_size")==game._learning_font(18))
   assert(game.find_child("Stage7Title",true,false)==null,"Learning must show only one heading")
   var photo=game.find_child("Kitchen3D",true,false)
   assert(photo!=null and photo.viewport.size.x>1)
   assert(game.find_child("AwarenessOriginalPhoto",true,false)==null)
   assert(game.find_child("Stage7EnlargePhoto",true,false)!=null and game.find_child("Stage7EnlargePlan",true,false)!=null)
   var note=game.find_child("AwarenessLessonNote",true,false)
   var note_slot=game.find_child("AwarenessNoteSlot",true,false)
   assert(note.get_parent()==note_slot and note.global_position.y<photo.global_position.y)
   assert(instruction.global_position.y>=photo.get_global_rect().end.y)
   var legend=game.find_child("AwarenessWallLegend",true,false)
   assert(game.find_child("AwarenessPlanCard",true,false).is_ancestor_of(legend))
   assert(legend.get_child_count()==3)
   for chip in legend.get_children():assert(chip.size==legend.get_child(0).size)
   assert(photo.lesson==i)
   assert(photo.highlight_walls)
   assert(photo.yaw==0 and photo.find_children("*","Button",true,false).is_empty())
   if i in [4,5]:
    assert(photo.is_processing())
    var glass:StandardMaterial3D=photo.materials[photo.COOKSCREEN]
    photo.pulse_time=0
    photo._process(0)
    assert(glass.albedo_color.is_equal_approx(Color(photo.COOKSCREEN)))
    photo._process(1.6)
    assert(glass.albedo_color.is_equal_approx(Color(photo.SCREEN_HIGHLIGHT)))
    photo._process(1.8)
    assert(glass.albedo_color.is_equal_approx(Color(photo.COOKSCREEN)))
   if i==2:
    photo.pulse_time=0
    photo._process(0)
    var white:Color=photo.materials[photo.BLUE].albedo_color
    assert(white==photo.materials[photo.GREEN].albedo_color)
    photo._process(1.6)
    assert(photo.materials[photo.BLUE].albedo_color.b>photo.materials[photo.BLUE].albedo_color.r)
    assert(photo.materials[photo.GREEN].albedo_color.g>photo.materials[photo.GREEN].albedo_color.r)
    photo._process(1.8)
    assert(photo.materials[photo.BLUE].albedo_color==white)
   assert(caption.text.contains(" _ "))
   assert(note_slot.get_child_count()==8,"Every localized note must reserve its actual layout height")
   for note_label in note_slot.get_children():
    assert(is_equal_approx(note_label.modulate.a,1.0 if note_label==note else 0.0),"Only the selected note may draw")
   assert(note.text==Data.text(Data.LESSONS[i].note,lang))
   assert(game.find_child("AwarenessCompareButton",true,false)==null)
   assert(game.find_child("AwarenessCompareOverlay",true,false)==null)
   var workspace: BoxContainer=game.find_child("AwarenessWorkspace",true,false)
   var details: PanelContainer=game.find_child("AwarenessDetailPanel",true,false)
   assert(not workspace.vertical)
   assert(workspace.get_child_count()==2 and workspace.get_child(0)==sidebar and workspace.get_child(1)==details,"Awareness must use two framed workspace columns")
   assert(absf(sidebar.size.x-roundf((workspace.size.x-14.0)/3.0))<=1.0,"Left panel must match other stages' one-third workspace width")
   assert(is_equal_approx(sidebar.size.y,details.size.y),"Both workspace columns must share the same height")
   assert(sidebar.is_ancestor_of(game.find_child("AwarenessLessons",true,false)),"The eight lessons belong in the left panel")
   for right_name in ["AwarenessLessonTitle","AwarenessPhotoCard","AwarenessPlanCard","AwarenessExplanationCard"]:
    assert(details.is_ancestor_of(game.find_child(right_name,true,false)),"The selected lesson content must stay inside the right panel: "+right_name)
   assert(game.find_child("AwarenessLessons",true,false).get_child_count()==8)
   var lessons=game.find_child("AwarenessLessons",true,false)
   assert(lessons.size.y<=lessons.get_parent().size.y+1,"All eight lesson names must fit without scrolling: %s %s %s"%[lang,lessons.size,lessons.get_parent().size])
   var photo_size: Vector2=game.find_child("AwarenessPhotoCard",true,false).size
   var plan_size: Vector2=game.find_child("AwarenessPlanCard",true,false).size
   assert(absf(photo_size.x-plan_size.x)<=1 and is_equal_approx(photo_size.y,plan_size.y),"Equal columns may differ by only one rounding pixel")
   var visuals=game.find_child("AwarenessVisuals",true,false)
   assert(absf(photo_size.x+plan_size.x+10-visuals.size.x)<=2,"Both cards must use the full available width")
   assert(game.find_child("AwarenessLessonTitle",true,false).text.contains(" _ "),"Kitchen type and installation style must appear together")
   if i==0:baseline_frame=photo_size
   assert(photo_size.is_equal_approx(baseline_frame),"All lesson frames must retain the same size: %s %d %s %s"%[lang,i,photo_size,baseline_frame])
   if i==7 and lang=="en":
    root.size=Vector2i(390,844);await settle()
    assert(workspace.vertical and sidebar.get_global_rect().end.y<=details.global_position.y)
    assert(is_equal_approx(sidebar.size.x,details.size.x))
    root.size=Vector2i(1440,810);await settle()
    assert(not workspace.vertical and sidebar.get_global_rect().end.x<=details.global_position.x)
  assert(not game.find_child("Stage7QuizTab",true,false).disabled)
 assert(game.find_child("LessonViewToggle",true,false)==null)
 var model=game.find_child("Kitchen3D",true,false)
 assert(model.lesson==7)
 var initial_yaw:float=model.yaw
 assert(initial_yaw==0 and model.find_children("*","Button",true,false).is_empty())
 model._orbit(Vector2(40,0),Vector2(40,0))
 var wheel:=InputEventMouseButton.new()
 wheel.button_index=MOUSE_BUTTON_WHEEL_UP
 wheel.pressed=true
 model._input_view(wheel)
 assert(model.yaw!=initial_yaw and model.zoom>1)
 var click:=InputEventMouseButton.new()
 click.button_index=MOUSE_BUTTON_LEFT
 click.pressed=true
 model._input_view(click)
 click.pressed=false
 model._input_view(click)
 await settle()
 var expanded=game._zoom_overlay.find_child("Kitchen3D",true,false)
 assert(expanded.yaw==model.yaw and expanded.zoom==model.zoom)
 assert(expanded.highlight_walls)
 expanded._action("Reset")
 game._zoom_overlay.queue_free();await settle()
 assert(model.yaw==initial_yaw and model.zoom==1)
 game.find_child("Stage7EnlargePhoto",true,false).pressed.emit();await settle()
 assert(game._zoom_overlay.find_child("Kitchen3D",true,false).lesson==7)
 var close_button=game.find_child("Stage7CloseLessonImage",true,false)
 assert(close_button.size.x<180 and close_button.global_position.x>root.size.x*.75,"Close must be a compact upper-right button")
 game.find_child("Stage7CloseLessonImage",true,false).pressed.emit();await settle()
 game.find_child("Stage7EnlargePlan",true,false).pressed.emit();await settle()
 assert(game.find_child("Stage7FullLessonPlan",true,false).lesson==7)
 game.find_child("Stage7CloseLessonImage",true,false).pressed.emit();await settle()
 assert(P.awareness_state().visited.count(true)==8)
 # Check imported vector pixels: dark diagram edges were specifically requested blue.
 for i in range(8):
  var img: Image=View.texture(Data.LESSONS[i].plan).get_image();img.resize(180,180)
  var blue: int=0;var black: int=0
  for y in range(img.get_height()):
   for x in range(img.get_width()):
    var color: Color=img.get_pixel(x,y)
    if color.a>.7 and color.b>color.r+.1 and color.b>color.g:blue+=1
    if color.a>.7 and maxf(color.r,maxf(color.g,color.b))<.08:black+=1
  assert(blue>40 and black<50,"Vector diagram lost blue outlines or retained black speech bubbles")
 game._change_language("en");game._start_quiz();await settle()
 assert(P.awareness_state().phase==1 and P.awareness_state().question==0)
 assert(not game.find_child("Stage7Back",true,false).visible,"Quiz must not expose lesson Back")
 game._back();game._show_lessons();await settle()
 assert(P.awareness_state().phase==1 and P.awareness_state().question==0,"Quiz cannot return to lessons")
 assert(Data.CORRECT.size()==6)
 for number in range(1,7):
  for lang in ["en","mm","jp"]:
   var clip=load("res://Stage7/Assets/Quiz/%s-%s.mp3"%["reference" if number==6 else "common",lang]) as AudioStream
   assert(clip!=null and clip.get_length()>1,"Each customer request needs packaged narration")
 assert(P.awareness_state().answers==[-1,-1,-1,-1,-1,-1])
 assert(not P.awareness_submit())
 var order: Array=P.awareness_state().order.duplicate()
 assert(P._valid_awareness_order(order) and order[5]==5)
 for position in range(6):
  var index: int=int(order[position])
  assert(P.awareness_state().question==position)
  assert(game.find_child("Stage7Next",true,false).disabled)
  var drawing=game.find_child("Stage7QuizDrawing",true,false)
  assert(drawing.question==index and drawing._texture!=null)
  if index<5:assert(drawing._texture is AtlasTexture and drawing._texture.atlas.resource_path==preload("res://Stage7/Stage7Questions.gd").QUESTIONS[index].plan)
  if index<5:
   assert(game.find_child("Kitchen3D",true,false).lesson==[0,1,2,3,5][index])
   assert(game.find_child("Stage7QuizPhoto",true,false)==null)
  else:assert(game.find_child("Kitchen3D",true,false)==null)
  assert(game.find_child("Stage7PauseRequest",true,false)==null and game.find_child("Stage7ReplayRequest",true,false)==null)
  assert(drawing._annotations.is_empty(),"Quiz drawings must not reveal answers through lesson callouts")
  for lang in ["en","mm","jp"]:
   game._change_language(lang);await settle()
   assert(game.find_child("Stage7CustomerSpeech",true,false).player.stream!=null)
   var narration=game.find_child("Stage7CustomerSpeech",true,false)
   if narration.player.playing:
    narration._reveal_at(narration.player.stream.get_length()*.5)
    assert(narration.caption.visible_characters>0 and narration.caption.visible_characters<narration.caption.get_total_character_count())
   assert(game.find_child("Stage7CustomerQuestion",true,false).text==game.UI.bullet_text(Data.text(preload("res://Stage7/Stage7Questions.gd").QUESTIONS[index].request,lang)))
   assert(game.find_child("CustomerRequestHeader",true,false)!=null)
   var question_panel=game.find_child("Stage7QuestionPanel",true,false)
   assert(question_panel is PanelContainer and question_panel.is_ancestor_of(game.find_child("Stage7Navigation",true,false)))
   assert(question_panel.is_ancestor_of(game.find_child("Stage7Title",true,false)))
   assert(question_panel.get_global_rect().encloses(game.find_child("Stage7Answer3",true,false).get_global_rect()))
   var portrait=game.find_child("Stage7CustomerPortrait",true,false)
   var plate=game.find_child("CustomerNamePlate",true,false)
   assert(plate.get_child(0).text=={"en":"Trainer","mm":"သင်ကြားသူ","jp":"トレーナー"}[lang],"Stage 7 quiz must show the localized trainer role")
   assert(plate.global_position.y>=portrait.get_global_rect().end.y,"Name stays below the portrait, like other stages")
   assert(game.find_child("CustomerConversation",true,false).global_position.x>portrait.get_global_rect().end.x)
   var photo_card=game.find_child("Stage7QuizPhotoCard",true,false)
   var plan_card=game.find_child("Stage7QuizPlanCard",true,false)
   assert(plan_card is PanelContainer)
   if index<5:
    assert(photo_card is PanelContainer)
    assert(plan_card.global_position.x-photo_card.get_global_rect().end.x>=12,"Photo and plan need distinct frames with a visible gap")
   else:
    for option in range(4):
     var lesson: int=[0,7,4,5][option]
     var expected:=Data.text(Data.LESSONS[lesson].title,lang)
     if option==2:
      expected=expected.split(" + ")[0].split("＋")[0]
     assert(game.find_child("Stage7Answer%d"%option,true,false).tooltip_text==expected)
    var stream=game.find_child("Stage7CustomerSpeech",true,false).player.stream
    assert(stream.resource_path=="res://Stage7/Assets/Quiz/reference-%s.mp3"%lang)
    assert(photo_card==null and game.find_child("Stage7QuestionPair",true,false).get_child_count()==1)
    assert(game.find_child("Stage7QuizDrawing",true,false)._texture.resource_path=="res://Levels/Level5/Assets/BuildingPlan.png")
   assert(game.find_child("CustomerCard",true,false).get_global_rect().end.x<game.find_child("Stage7QuestionCard",true,false).global_position.x)
   assert(game.get_global_rect().encloses(game.find_child("Stage7Answer3",true,false).get_global_rect()))
  if index<5:
   var tap:=InputEventScreenTouch.new()
   tap.pressed=true
   var quiz_model=game.find_child("Kitchen3D",true,false)
   assert(not quiz_model.highlight_walls and not quiz_model.is_processing())
   quiz_model._input_view(tap)
   tap.pressed=false
   quiz_model._input_view(tap)
   await settle()
   var full=game._zoom_overlay.find_child("Kitchen3D",true,false)
   assert(full.lesson==quiz_model.lesson)
   assert(not full.highlight_walls and not full.is_processing())
   full._action("In")
   assert(full.zoom>1)
   full._action("Out")
   assert(is_equal_approx(full.zoom,1))
   game.find_child("Stage7CloseQuestionPhoto",true,false).pressed.emit();await settle()
  game._open_zoom(index);await settle()
  var zoom=game.find_child("Stage7EnlargedDrawing",true,false)
  assert(game._zoom_overlay.find_children("*","Button",true,false).size()==1)
  assert(game._zoom_overlay.find_child("ReferencePopupCard",true,false)!=null)
  assert(zoom.question==index and zoom._texture!=null)
  zoom.zoom_by(1.25);assert(zoom.view_zoom>1)
  game.find_child("Stage7CloseDrawing",true,false).pressed.emit();await settle()
  var selected: int=Data.CORRECT[index] if position>0 else Data.QUIZ_OPTIONS[index][(Data.QUIZ_OPTIONS[index].find(Data.CORRECT[index])+1)%4]
  var option: int=Data.QUIZ_OPTIONS[index].find(selected)
  game.find_child("Stage7Answer%d"%((option+1)%4),true,false).pressed.emit();await settle()
  var replacement=game.find_child("Stage7Answer%d"%option,true,false)
  assert(not replacement.disabled)
  replacement.pressed.emit();await settle()
  var active_choice=game.find_child("Stage7Answer%d"%option,true,false)
  assert(active_choice.get_meta("selected"))
  for item in active_choice.find_children("*","Label",true,false):assert(not item.text.contains("✓"))
  assert(P.awareness_state().answers[index]==selected and not P.awareness_answer(index,selected))
  assert(game.find_child("Stage7ResultTitle",true,false)==null)
  if position==2:
   var answers=P.awareness_state().answers.duplicate()
   game._suspend_session_save();P._loaded=false
   assert(P.awareness_state().answers==answers and P.awareness_state().question==2 and P.awareness_state().order==order)
   change_scene_to_file(P.scene_for_stage(7));await settle();game=current_scene
   game._open_game_menu();await settle();assert(paused)
   game._resume_from_menu();await settle();assert(not paused)
  game._next();await settle()
 assert(P.awareness_state().phase==2 and not P.awareness_passed() and not P.is_completed(7))
 assert(game.find_child("Stage7CompleteOverlay",true,false)==null)
 assert(Rating.current(7).mistakes==1)
 assert(game.find_child("Stage7ResultReview",true,false)!=null)
 for pos in range(6):
  var result=game.find_child("Stage7QuestionResult%d"%pos,true,false)
  assert(result.get_meta("correct")==(pos!=0))
  var picked=Data.answer_name(int(P.awareness_state().answers[order[pos]]),game.language)
  assert(result.find_child("SelectedAnswer",true,false).text.ends_with(picked))
  assert(result.find_children("*","Label",true,false).size()==3)
 assert(game.find_child("Stage7ResultScore",true,false)!=null)
 var counter=game.find_child("FailedCheckCount",true,false)
 assert(not counter.visible and P.retry_count(7)==0)
 assert(game.find_child("Stage7PartHeading",true,false).size.y<90)
 assert(game.find_child("Stage7ResultPanel",true,false).get_global_rect().encloses(counter.get_global_rect()))
 assert(not P.awareness_submit())
 game.find_child("Stage7RetryAll",true,false).pressed.emit();await settle()
 var fresh=P.awareness_state()
 assert(game.find_child("FailedCheckCount",true,false).visible and P.retry_count(7)==1)
 assert(fresh.phase==1 and fresh.visited.count(true)==8 and fresh.question==0)
 assert(fresh.answers.count(-1)==0 and not fresh.scored and Rating.current(7).mistakes==1)
 game._retry_all();await settle()
 assert(not P.awareness_begin_quiz())
 for lesson in range(8):
  game._next();await settle()
 order=P.awareness_state().order
 for pos in range(6):
  game._answer(Data.CORRECT[order[pos]]);await settle()
  game._next();await settle()
 var popup=game.find_child("Stage7CompleteOverlay",true,false)
 assert(popup!=null and not popup.visible and popup.stage_index==7)
 var countdown=game.find_child("ReviewCountdown",true,false)
 assert(countdown.visible and countdown.text=="10s")
 var review_wheel=InputEventMouseButton.new()
 review_wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN
 review_wheel.pressed=true
 game._results.gui_input.emit(review_wheel)
 assert(not game._auto_scroll and game._review_time>0)
 game._process(game._review_time-0.5)
 assert(countdown.visible and countdown.text=="1s" and not popup.visible)
 game._process(0.51)
 assert(countdown.visible and countdown.text=="0s")
 assert(popup.visible)
 popup.find_child("ReviewAnswers",true,false).pressed.emit()
 assert(not popup.visible and game._review_time==0)
 assert(popup.find_child("CompletionTitle",true,false).text==game.UI.text("Stage %d complete!")%1)
 assert(not P.awareness_answer(order[0],Data.CORRECT[order[0]]))
 assert(P.awareness_passed() and P.is_completed(7) and P.completed_count()==1)
 assert(P.resume_stage()==1 and P.last_played()==7 and P.display_number(P.resume_stage())==2)
 assert(not Rating.best(7).is_empty() and Rating.best(7).stars==3)
 assert(P.equipment_choices().choices==equipment and P.equipment_choices().step==2)
 var home=preload("res://HomeProgress.gd").new();root.add_child(home);await settle()
 assert(home.find_child("HomeBestStars",true,false).get_meta("stars")==3)
 assert(home.find_child("HomeLastPlayed",true,false).get_meta("stage")==7)
 assert(home.find_child("HomeBestStars",true,false).find_child("ProgressCaption",true,false).text.contains(str(Rating.TARGET_SECONDS.size()*3)))
 home.queue_free()
 for pos in range(6):
  assert(game.find_child("Stage7QuestionResult%d"%pos,true,false).get_meta("correct"))
 game._change_language("mm");await settle()
 popup=game.find_child("Stage7CompleteOverlay",true,false)
 assert(not popup.visible)
 assert(game.find_child("ReviewCountdown",true,false).visible)
 game.find_child("Stage7NextStage",true,false).pressed.emit()
 assert(popup.visible)
 popup.find_child("CompletionNext",true,false).pressed.emit()

 await create_timer(.7).timeout
 assert(current_scene.scene_file_path==P.scene_for_stage(1) and P.resume_stage()==1)
 assert(current_scene.find_child("CurrentStageLabel",true,false).text=="02")
 P.show_levels_on_open=true
 change_scene_to_file("res://GameMenu.tscn");await create_timer(.5).timeout
 var menu=current_scene;var card=menu.find_child("StageCard07",true,false)
 assert(card!=null and not card.disabled)
 menu._start_level(7);await create_timer(.7).timeout
 assert(current_scene.get_script().resource_path=="res://Stage7/Stage7.gd")
 assert(P.is_completed(7) and P.awareness_state().phase==0 and P.awareness_state().visited.count(true)==1)
 assert(P.awareness_state().order!=order and P.awareness_state().order[5]==5,"Fresh attempts shuffle the first five; reference stays sixth")
 print("STAGE7_AWARENESS_OK: original plans and blue edges; 8 lessons, 3 languages, six customer questions with persisted shuffled order, reference zoom, pause/resume, full retry without answer disclosure, validated completion and menu launch")
 quit()

