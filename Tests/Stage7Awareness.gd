extends SceneTree
const P=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
const Data=preload("res://Stage7/Stage7Data.gd")
const View=preload("res://Stage7/Stage7View.gd")
const EquipmentRequest=preload("res://Levels/Level4/EquipmentRequest.gd")
func _initialize() -> void:call_deferred("run")
func settle() -> void:await create_timer(.22).timeout
func run() -> void:
 root.size=Vector2i(1440,810)
 P.reset_progress();P.set_language("en")
 assert(P.available_stage_ids()==[1,2,3,4,7] and P.get_highest_unlocked()==7)
 for n in [5,6,8,9,10]:assert(not P.is_level_unlocked(n))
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
  for i in range(8):
   game._visit_lesson(i);await process_frame;await process_frame
   var plan=game.find_child("AwarenessOriginalPlan",true,false)
   assert(plan!=null and plan.question==-1 and plan.lesson==i)
   assert(game.find_child("AwarenessLessonTitle",true,false).text.contains(Data.text(Data.LESSONS[i].title,lang)))
   var annotations: Array=Data.LESSONS[i].annotations
   assert(plan._annotations.size()==annotations.size())
   for j in range(annotations.size()):
    var arrow=plan._annotations[j]
    assert(arrow.get_theme_stylebox("panel").bg_color==Color.WHITE)
    assert(arrow.find_child("AwarenessArrowText",true,false).text==Data.text(annotations[j].text,lang))
    assert(plan.get_global_rect().encloses(arrow.get_global_rect()))
   for node_name in ["AwarenessPhotoCard","AwarenessPlanCard","AwarenessExplanationCard","AwarenessLessonNote"]:
    assert(game.get_global_rect().encloses(game.find_child(node_name,true,false).get_global_rect()),"Overflow: %s %s %d"%[node_name,lang,i])
   var photo=game.find_child("AwarenessOriginalPhoto",true,false)
   assert(photo.texture is AtlasTexture and photo.texture_filter==CanvasItem.TEXTURE_FILTER_LINEAR)
   assert(photo.texture.atlas.get_width()>=1000)
   var note=game.find_child("AwarenessLessonNote",true,false)
   assert(note.text==Data.text(Data.LESSONS[i].note,lang) and bool(note.get_meta("pending"))==(i>=6))
   var explanation: Control=game.find_child("AwarenessExplanationCard",true,false)
   var heading: Label=game.find_child("AwarenessExplanationHeading",true,false)
   var visuals: Control=game.find_child("AwarenessVisuals",true,false)
   assert(heading.is_visible_in_tree() and note.is_visible_in_tree())
   assert(explanation.get_global_rect().position.y>=visuals.get_global_rect().end.y-1.0)
   if i==0:
    var first_headings: Dictionary={"en":"Why is this a wall-backed kitchen?","mm":"ဘာကြောင့် နံရံကပ်ပုံစံ ဖြစ်တာလဲ။","jp":"なぜ壁付けキッチンなの？"}
    assert(heading.text==first_headings[lang])
   for removed in ["AwarenessCompareButton","AwarenessCompareOverlay","AwarenessPhotoHotspot","AwarenessImageHotspot","AwarenessFeatureDetail"]:
    assert(game.find_child(removed,true,false)==null)
   assert(game.find_child("AwarenessWorkspace",true,false)!=null)
   assert(game.find_child("AwarenessLessons",true,false).get_child_count()==8)
   assert(game.find_child("AwarenessPhotoCard",true,false).size.y==game.find_child("AwarenessPlanCard",true,false).size.y)
  assert(not game.find_child("Stage7QuizTab",true,false).disabled)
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
 assert(game.find_child("Stage7Next",true,false).disabled)
 game._answer(1);await settle()
 assert(P.awareness_state().answers==[1,-1,-1])
 assert(not P.awareness_answer(0,0))
 assert(game.find_child("Stage7Answer1",true,false).get_meta("selected"))
 assert(game.find_child("Stage7ResultTitle",true,false)==null)
 assert(int(Rating.current(7).mistakes)==0)
 game._next();await settle();game._change_language("mm");await settle()
 assert(P.awareness_state().question==1 and P.awareness_state().answers==[1,-1,-1])
 game._suspend_session_save();P._loaded=false
 assert(P.resume_stage()==7 and P.awareness_state().visited.count(true)==8 and P.awareness_state().question==1)
 change_scene_to_file(P.scene_for_stage(7));await settle();game=current_scene
 game._answer(4);game._next();await settle()
 var original=game.find_child("Stage7QuizDrawing",true,false)
 assert(original.question==2 and original._texture.get_width()==preload("res://Refrence image.png").get_width())
 assert(original.find_child("AwarenessArrowLabel",true,false)==null)
 game._open_zoom(2);await settle()
 var zoom=game.find_child("Stage7EnlargedDrawing",true,false)
 assert(zoom!=null and zoom.question==2 and zoom.interactive)
 zoom.zoom_by(1.25);assert(zoom.view_zoom>1)
 game.find_child("Stage7CloseDrawing",true,false).pressed.emit();await settle()
 game._open_game_menu();await settle();assert(paused)
 var frozen: float=Rating.current(7).elapsed;await create_timer(.25,true).timeout
 assert(is_equal_approx(Rating.current(7).elapsed,frozen))
 game._resume_from_menu();await settle();assert(not paused)
 game._answer(2);game._next();await settle()
 assert(P.awareness_state().phase==2 and not P.is_completed(7) and not P.awareness_passed())
 assert(int(Rating.current(7).mistakes)==1 and Rating.best(7).is_empty())
 assert(not game.find_child("Stage7QuestionResult0",true,false).get_meta("correct"))
 assert(game.find_child("Stage7QuestionResult1",true,false).get_meta("correct"))
 assert(not P.awareness_submit())
 game._next();await settle()
 assert(P.awareness_state().answers==[-1,4,2] and P.awareness_state().visited.count(true)==8)
 game._answer(0);game._next();await settle();game._next();await settle();game._next();await settle()
 assert(P.awareness_passed() and P.is_completed(7) and P.completed_count()==1)
 assert(not Rating.best(7).is_empty() and int(Rating.best(7).stars)==2)
 assert(P.equipment_choices().choices==equipment and P.equipment_choices().step==2)
 var home=preload("res://HomeProgress.gd").new();root.add_child(home);await settle()
 assert(home.find_child("HomeBestStars",true,false).get_meta("stars")==2)
 assert(home.find_child("HomeLastPlayed",true,false).get_meta("stage")==7)
 assert(home.find_child("HomeBestStars",true,false).find_child("ProgressCaption",true,false).text.contains("12"))
 home.queue_free()
 game._go_levels();await create_timer(.5).timeout
 var menu=current_scene;var card=menu.find_child("StageCard07",true,false)
 assert(card!=null and not card.disabled)
 menu._start_level(7);await create_timer(.7).timeout
 assert(current_scene.get_script().resource_path=="res://Stage7/Stage7.gd")
 assert(P.is_completed(7) and P.awareness_state().phase==0 and P.awareness_state().visited.count(true)==1)
 print("STAGE7_AWARENESS_OK: original plans and blue edges; 8 lessons, 3 languages, deferred 3-question quiz, reference zoom, pause/resume, wrong-only retry, validated completion and menu launch")
 quit()
