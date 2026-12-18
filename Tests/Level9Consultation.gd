extends SceneTree
const P=preload("res://GameProgress.gd")
const R=preload("res://Levels/Level9/Consultation.gd")
func _initialize():
	run.call_deferred()
func run():
	P.reset_progress()
	P.set_language("mm")
	P.open_stage(9)
	P.complete(9)
	assert(not P.is_completed(9))
	var game=load(P.scene_for_stage(9)).instantiate()
	root.add_child(game)
	await process_frame
	game._voice.stop()
	game._set_speech_ready(true)
	game._go_step(2)
	game._select("rh003")
	assert(game.selections[2]=="")
	assert(game.find_child("HoodReasons",true,false).is_visible_in_tree())
	game._choose_reason(1)
	assert(not game.hood_confirmed)
	game.find_child("HoodReason0",true,false).pressed.emit()
	assert(game.hood_confirmed and not game._review_model.specification.dishwasher)
	game._select("rh001")
	assert(game.selections[2]=="")
	for i in 8:
		game._go_step(i)
		game._select(R.ITEMS[i])
	assert(game.selections==R.ITEMS)
	game._go_step(0)
	game._select("sk002")
	game._finish()
	assert(game._last_result.mismatches==[0])
	for frame in 680:
		if game.find_child("FeedbackTryAgain",true,false):break
		await process_frame
	game.find_child("FeedbackTryAgain",true,false).pressed.emit()
	assert(P.retry_count(9)==1 and game.hood_confirmed and game.selections[2]=="rh003")
	game._select("sk001")
	assert(not P.is_completed(9))
	# A saved session from the former installation page returns to equipment review.
	P.consultation["page"]=true
	P._save()
	game.queue_free()
	await process_frame
	P._loaded=false
	P._ensure_loaded()
	assert(R.passed(P.consultation))
	game=load(P.scene_for_stage(9)).instantiate()
	root.add_child(game)
	await process_frame
	assert(game.selections==R.ITEMS and game.hood_confirmed)
	assert(game.find_child("EquipmentWorkspace",true,false).is_visible_in_tree())
	game._finish()
	assert(P.is_completed(9) and P.resume_stage()==10)
	for frame in 680:
		if game.has_node("ConsultationComplete"):break
		await process_frame
	assert(game.get_node("ConsultationComplete").find_child("ResultPopupContent",true,false).visible)
	assert(P.Rating.best(9).mistakes==1)
	game._retry()
	assert(not game.hood_confirmed)
	assert(P.retry_count(9)==1 and game.selections[0]=="")
	print("Stage 9 passed")
	quit()
