extends SceneTree
const Progress=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
func _initialize() -> void: call_deferred("_run")
func _wait() -> void: await create_timer(0.3).timeout
func _home() -> Control:
	var header=current_scene.find_child("Stage1Header",true,false) if current_scene else null
	if header==null and current_scene:header=current_scene.find_child("GameHeader",true,false)
	if header!=null:
		header.call("_open_stage_card",Progress.resume_stage())
		await _wait()
		current_scene.find_child("StagePickerMainMenu",true,false).pressed.emit()
		await _wait()
		assert(not paused and current_scene.find_child("LanguageSelectionScreen",true,false)==null)
		var saved_home=current_scene.find_child("KitchenHomeScreen",true,false)
		assert(saved_home!=null)
		return saved_home
	Progress.show_levels_on_open=true
	change_scene_to_file("res://GameMenu.tscn")
	await _wait()
	current_scene.call("_show_home")
	await _wait()
	return current_scene.find_child("KitchenHomeScreen",true,false)
func _play_selected(menu: Node, stage: int) -> void:
	var screen=menu.find_child("LevelSelectionScreen",true,false)
	assert(screen!=null)
	screen.find_child("StageCard%02d"%stage,true,false).pressed.emit()
	await _wait()
	screen.find_child("SelectedPlayButton",true,false).pressed.emit()
	await _wait()

func _write_part(game: Node, index: int, value: String) -> void:
	game.call("_open_answer",index,true)
	var editor=game.get("_answer_popover")
	editor.input.text=value
	editor.input.text_changed.emit(value)
	editor.find_child("CheckPartAnswer",true,false).pressed.emit()

func _continue_phase() -> void:
	assert(current_scene.find_child("Stage3PhaseContinue",true,false)==null)
	for frame in range(30):
		if not current_scene.get("_transitioning"):break
		await create_timer(0.1).timeout
	assert(not current_scene.get("_transitioning"))
	await process_frame

func _run() -> void:
	# A legacy equipment session retains language, scores and drafts.
	var removed:=ConfigFile.new()
	removed.set_value("session","stage",4)
	removed.set_value("settings","language","mm")
	removed.set_value("progress","stage1_cleared",true)
	removed.set_value("session","answer","saved answer")
	removed.set_value("session","stage4_choices",[1,2,3,4])
	removed.save(Progress.SAVE_PATH)
	Progress._loaded=false
	assert(Progress.resume_stage()==4 and Progress.get_language()=="mm")
	assert(Progress.is_completed(1) and Progress.answer()=="saved answer")
	assert(Progress.is_level_unlocked(4) and not Progress.scene_for_stage(4).is_empty())
	Progress.open_stage(4)
	assert(Progress.resume_stage()==4)
	Progress._save()
	removed.clear()
	removed.load(Progress.SAVE_PATH)
	assert(not removed.has_section_key("session","stage4_choices"))
	# A save from the previous sequential selection game keeps verified progress.
	var legacy:=ConfigFile.new()
	legacy.set_value("session","stage",3)
	legacy.set_value("session","step",4)
	legacy.save(Progress.SAVE_PATH)
	Progress._loaded=false
	assert(Progress.kitchen_step()==3)
	assert(Progress.kitchen_parts().solved==[true,false,false,false,false,false,false,false])
	assert(Progress.kitchen_parts().answers[0]=="カウンター")
	Progress.reset_progress()
	Progress.set_language("en")
	var home=await _home()
	assert(home.find_child("ContinueGame",true,false).disabled)
	home.find_child("StartGame",true,false).pressed.emit()
	await _wait()
	assert(current_scene.find_child("LevelSelectionScreen",true,false)!=null and Progress.resume_stage()==0)
	await _play_selected(current_scene,1)
	var game=current_scene
	assert(Progress.resume_stage()==1 and Progress.completed_count()==0)
	var canvas=game.get("canvas")
	canvas.lines.append(PackedVector2Array([Vector2.ZERO,Vector2(1000,0)]))
	canvas.lines.append(PackedVector2Array([Vector2(1000,0),Vector2(1000,500)]))
	canvas.zoom_level=1.5
	canvas.pan=Vector2(88,97)
	game.call("_save_session")
	Rating.advance(1,125)
	Rating.mistake(1)
	Rating.checkpoint(true)
	Rating._loaded=false
	assert(float(Rating.current(1).elapsed)>=125 and int(Rating.current(1).mistakes)==1)
	Progress._loaded=false
	assert(Progress.drawing().size()==2 and Progress.drawing_view().pan==Vector2(88,97))
	# Continue in the pause menu resumes the same live game.
	var before_pause: float=float(Rating.current(1).elapsed)
	game.call("_open_game_menu")
	assert(paused)
	await _wait()
	Rating._loaded=false
	assert(absf(float(Rating.current(1).elapsed)-before_pause)<0.05)
	var overlay=game.get("_pause_menu")
	var levels_home=overlay.find_child("LevelsMainMenu",true,false)
	assert(levels_home!=null)
	levels_home.pressed.emit()
	await _wait()
	overlay.find_child("ContinueGame",true,false).pressed.emit()
	await _wait()
	assert(not paused and current_scene==game and canvas.lines.size()==2)
	# Continue after returning home restores the exact saved geometry and view.
	home=await _home()
	assert(not home.find_child("ContinueGame",true,false).disabled)
	home.find_child("ContinueGame",true,false).pressed.emit()
	await _wait()
	game=current_scene
	canvas=game.get("canvas")
	assert(canvas.lines.size()==2 and is_equal_approx(canvas.zoom_level,1.5) and canvas.pan==Vector2(88,97))
	assert(float(Rating.current(1).elapsed)>=125 and int(Rating.current(1).mistakes)==1)
	# Start opens level selection; the paused draft survives until Play confirms a new attempt.
	game.call("_open_game_menu")
	overlay=game.get("_pause_menu")
	overlay.call("_show_home")
	await _wait()
	overlay.find_child("StartGame",true,false).pressed.emit()
	await _wait()
	assert(paused and Progress.drawing().size()==2)
	await _play_selected(overlay,1)
	assert(not paused and current_scene.get("canvas").lines.is_empty() and Progress.drawing().is_empty())
	Progress.open_stage(2)
	change_scene_to_file("res://stage_2.tscn")
	await _wait()
	var draft="My answer: PS — လိုင်း ၁\nDo not translate player input."
	current_scene.get("answer_input").text=draft
	Rating.advance(2,77)
	Rating.mistake(2)
	current_scene.get("answer_input").text_changed.emit()
	await _wait()
	Progress._loaded=false
	assert(Progress.answer()==draft)
	home=await _home()
	home.find_child("ContinueGame",true,false).pressed.emit()
	await _wait()
	assert(current_scene.get("answer_input").text==draft and Progress.resume_stage()==2)
	assert(float(Rating.current(2).elapsed)>=77 and int(Rating.current(2).mistakes)==1)
	Progress.open_stage(3)
	change_scene_to_file("res://stage_3.tscn")
	await _wait()
	Rating.advance(3,14)
	current_scene.get("_speech").player.stop()
	current_scene.get("_speech").call("_finished")
	current_scene.call("_choose",0)
	current_scene.call("_choose",2)
	await create_timer(1.1).timeout
	await _continue_phase()
	current_scene.get("_speech").player.stop()
	current_scene.get("_speech").call("_finished")
	current_scene.call("_choose",1)
	await create_timer(1.1).timeout
	await _continue_phase()
	current_scene.get("_speech").player.stop()
	current_scene.get("_speech").call("_finished")
	_write_part(current_scene,0,"カウンター")
	assert(current_scene.get("step")==3)
	current_scene.call("_open_answer",1,true)
	current_scene.get("_answer_popover").input.text="きっちん"
	current_scene.get("_answer_popover").input.text_changed.emit("きっちん")
	Progress._loaded=false
	assert(Progress.kitchen_step()==3)
	home=await _home()
	home.find_child("ContinueGame",true,false).pressed.emit()
	await _wait()
	assert(current_scene.get("step")==3 and current_scene.find_child("KitchenPartsDiagram",true,false)!=null)
	current_scene.get("_speech").player.stop()
	current_scene.get("_speech").call("_finished")
	assert(float(Rating.current(3).elapsed)>=14 and int(Rating.current(3).mistakes)==0)
	current_scene.call("_open_answer",0,true)
	assert(current_scene.get("_answer_popover").visible and current_scene.get("_answer_popover").input.editable)
	assert(current_scene.get("_answer_popover").input.text=="カウンター")
	assert(current_scene.get("_parts_model")._pointers[0].visible and current_scene.get("_parts_model")._pointers[0].disabled)
	assert(current_scene.get("_parts_model").reviewed_part==0)
	assert(not current_scene.find_child("Stage3PartProgress1",true,false).disabled)
	current_scene.call("_open_answer",1,true)
	assert(current_scene.get("_answer_popover").input.text=="きっちん")
	home=await _home()
	Progress.complete(1)
	Progress.complete(2)
	current_scene.call("_show_home")
	await _wait()
	home=current_scene.find_child("KitchenHomeScreen",true,false)
	assert(home.find_child("HomeLastPlayed",true,false).get_meta("stage")==2 and Progress.resume_stage()==3)
	assert(home.find_child("HomeBestStars",true,false).get_meta("stars")==int(Rating.best(1).get("stars",0))+int(Rating.best(2).get("stars",0))+int(Rating.best(3).get("stars",0)))
	home.find_child("StartGame",true,false).pressed.emit()
	await _wait()
	assert(current_scene.find_child("LevelSelectionScreen",true,false)!=null and Progress.completed_count()==2)
	await _play_selected(current_scene,1)
	assert(Progress.completed_count()==2 and Progress.resume_stage()==1 and current_scene.get("canvas").lines.is_empty())
	for stage in range(1,4):await _check_retry(stage)
	# The new mission board reflects earned best stars, independently of retries.
	home=await _home()
	home.find_child("SelectLevel",true,false).pressed.emit()
	await _wait()
	var mission_board=current_scene.find_child("LevelSelectionScreen",true,false)
	assert(mission_board.find_child("LevelJourneyBestStars",true,false).get_meta("stars")==9)
	assert(mission_board.find_child("LevelJourneyCompleted",true,false).get_meta("completed")==3)
	for stage in range(1,4):
		assert(mission_board.find_child("StageCard%02d"%stage,true,false).find_child("StageStars",true,false).get_meta("stars")==3)
	# Replaying an earlier stage must start a fresh attempt in the following stage.
	Progress.open_stage(2)
	change_scene_to_file("res://stage_2.tscn")
	await _wait()
	await _win(2)
	current_scene.find_child("CompletionNext",true,false).pressed.emit()
	await _wait()
	assert(current_scene.get("step")==0 and not Rating.current(3).is_empty())
	assert(int(Rating.current(3).mistakes)==0 and float(Rating.current(3).elapsed)<2)
	assert(int(Rating.best(3).stars)==3)
	print("SESSION_FLOW_OK: fresh start, saved inputs and active timers, pause exclusion, three-stage Retry, persisted mistakes and best stars")
	quit()

func _win(stage: int) -> void:
	var game=current_scene
	if stage==1:
		game.call("_stop_voice")
		game.call("_on_voice_finished")
		var points=[Vector2(0,0),Vector2(7380,0),Vector2(7380,2360),Vector2(7680,2360),Vector2(7680,3400),Vector2(0,3400)]
		var canvas=game.get("canvas")
		canvas.lines.clear()
		for i in range(6):canvas.lines.append(PackedVector2Array([points[i],points[(i+1)%6]]))
		game.call("_confirm")
	elif stage==2:
		game.call("_stop_voice")
		game.call("_on_voice_finished")
		game.get("answer_input").text="PS is a vertical shaft for water supply and drainage pipes and cannot easily be moved during renovation."
		game.call("_check_demo_answer")
	else:
		game.get("_speech").player.stop()
		game.get("_speech").call("_finished")
		game.call("_choose",2)
		await create_timer(1.1).timeout
		await _continue_phase()
		game.get("_speech").player.stop()
		game.get("_speech").call("_finished")
		game.call("_choose",1)
		await create_timer(1.1).timeout
		await _continue_phase()
		game.get("_speech").player.stop()
		game.get("_speech").call("_finished")
		for i in range(8):_write_part(game,i,preload("res://Stage3Assets/Model/JapaneseParts.gd").NAMES[i])
		assert(Progress.kitchen_confirmation_pending())
		var submit=game.find_child("Stage3SubmitParts",true,false)
		assert(submit!=null and submit.visible and not submit.disabled)
		submit.pressed.emit()
	if stage<3:
		game.call("_stop_voice")
		game.call("_on_voice_finished")
	await create_timer(2.15 if stage==3 else 0.85).timeout

func _check_retry(stage: int) -> void:
	var scene=["res://main.tscn","res://stage_2.tscn","res://stage_3.tscn"][stage-1]
	Progress.open_stage(stage)
	Progress.launch_from_level_menu=true
	change_scene_to_file(scene)
	await _wait()
	Rating.advance(stage,float(Rating.TARGET_SECONDS[stage])-10.0)
	await _win(stage)
	var popup=current_scene.find_child("Stage%dCompleteOverlay"%stage,true,false)
	assert(popup!=null and int(Rating.latest[stage].stars)==3)
	var frozen: Dictionary=Rating.latest[stage].duplicate(true)
	await _wait()
	assert(Rating.latest[stage]==frozen)
	var retries_before_replay:=Progress.retry_count(stage)
	popup.find_child("CompletionRetry",true,false).pressed.emit()
	await _wait()
	assert(Progress.resume_stage()==stage and Progress.is_completed(stage))
	assert(Progress.retry_count(stage)==retries_before_replay)
	assert(float(Rating.current(stage).elapsed)<2 and int(Rating.current(stage).mistakes)==0)
	assert(int(Rating.best(stage).stars)==3)
	if stage==1:assert(current_scene.get("canvas").lines.is_empty())
	if stage==2:assert(current_scene.get("answer_input").text.is_empty())
	if stage==3:
		assert(current_scene.get("step")==0)
		assert(Progress.kitchen_parts().answers==["","","","","","","",""])
		assert(Progress.kitchen_parts().solved==[false,false,false,false,false,false,false,false])
		current_scene.get("_speech").player.stop()
		current_scene.get("_speech").call("_finished")
		current_scene.call("_choose",2)
		await create_timer(1.1).timeout
		await _continue_phase()
		Rating.advance(3,60)
		Rating.mistake(3)
		current_scene.find_child("Stage3Retry",true,false).pressed.emit()
		assert(paused)
		current_scene.find_child("ConfirmRestart",true,false).pressed.emit()
		await _wait()
		assert(current_scene.get("step")==0 and not current_scene.get("_transitioning"))
		assert(int(Rating.current(3).mistakes)==0 and float(Rating.current(3).elapsed)<2)
		assert(int(Rating.best(3).stars)==3)
		var home=await _home()
		home.find_child("ContinueGame",true,false).pressed.emit()
		await _wait()
		assert(current_scene.get("step")==0 and Progress.kitchen_step()==0)
	for i in range(3):Rating.mistake(stage)
	await _win(stage)
	assert(int(Rating.latest[stage].stars)==1 and int(Rating.best(stage).stars)==3)
	Rating._loaded=false
	assert(int(Rating.best(stage).stars)==3)
