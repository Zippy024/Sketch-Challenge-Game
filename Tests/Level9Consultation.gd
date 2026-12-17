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
	game._talk()
	game._ask(0)
	game._select("rh001")
	assert(game.selections[2]=="")
	for i in 8:
		game._go_step(i)
		game._select(R.ITEMS[i])
	assert(game.selections==R.ITEMS)
	game._go_step(0)
	game._select("sk002")
	game._finish()
	assert(not game.appliance_page and game._last_result.mismatches==[0])
	for frame in 680:
		if game.find_child("FeedbackTryAgain",true,false):break
		await process_frame
	game.find_child("FeedbackTryAgain",true,false).pressed.emit()
	assert(P.retry_count(9)==1 and game.hood_confirmed and game.selections[2]=="rh003")
	game._select("sk001")
	game._finish()
	await process_frame
	assert(game.appliance_page)
	game._pick(true,0)
	game._pick(false,1)
	assert(not R.compatible(0,1) and R.compatible(1,1))
	game._finish()
	assert(not P.is_completed(9))
	game._talk()
	game._ask(2)
	assert(game.dishwasher_confirmed and game.opening==-1)
	game._pick(false,0)
	P._loaded=false
	P._ensure_loaded()
	assert(R.passed(P.consultation))
	game._finish()
	assert(P.is_completed(9) and P.resume_stage()==10)
	for frame in 680:
		if game.has_node("ConsultationComplete"):break
		await process_frame
	assert(game.get_node("ConsultationComplete").feedback_items.size()==3)
	assert(P.Rating.best(9).mistakes==1)
	game._retry()
	assert(not game.hood_confirmed and not game.dishwasher_confirmed and not game.appliance_page)
	assert(P.retry_count(9)==1 and game.selections[0]=="")
	print("Stage 9 passed")
	quit()
