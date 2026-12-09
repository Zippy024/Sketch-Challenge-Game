extends SceneTree
const P=preload("res://GameProgress.gd")
func _initialize() -> void:call_deferred("run")
func settle() -> void:await create_timer(.3).timeout
func rect(scene: Node,name: String) -> Rect2:
	var control=scene.find_child(name,true,false) as Control
	assert(control!=null,name)
	return control.get_global_rect()
func run() -> void:
	P.reset_progress()
	for dimensions in [Vector2i(1440,810),Vector2i(1366,768),Vector2i(1920,1080)]:
		root.size=dimensions
		for language in ["en","jp","mm"]:
			P.set_language(language)
			var expected: Array[Rect2]=[]
			for phase in [1,2,3,4,5]:
				var stage=mini(phase,3)
				if current_scene and current_scene.has_method("_suspend_session_save"):current_scene.call("_suspend_session_save")
				P.open_stage(stage);P.launch_from_level_menu=true
				if phase>3:P.save_kitchen_step(phase-3)
				assert(change_scene_to_file(P.scene_for_stage(stage))==OK)
				await settle()
				var scene=current_scene
				var frames: Array[Rect2]=[
					rect(scene,"Stage1Header" if stage==1 else "GameHeader"),
					rect(scene,"Stage1CustomerCard" if stage==1 else "CustomerCard"),
					rect(scene,"Stage%dReferenceCard"%stage),
					rect(scene,"Stage1DrawingCard" if stage==1 else "Stage%dAnswerCard"%stage),
					rect(scene,"GameFooterBounds"),
					rect(scene,"CustomerRequestHeader"),
					rect(scene,"ReferencePlanHeading"),
					rect(scene,"Stage1DrawingHeading" if stage==1 else ("Stage2QATitle" if stage==2 else "Stage3WorkspaceHeading"))]
				if expected.is_empty():expected=frames
				for i in range(frames.size()):
					assert(frames[i].is_equal_approx(expected[i]),"Frame moved: %s/%s/phase %d frame %d: %s vs %s"%[dimensions,language,phase,i,frames[i],expected[i]])
					assert(root.get_visible_rect().grow(1).encloses(frames[i]),"Frame outside viewport: %s in %s"%[frames[i],root.get_visible_rect()])
			var shared_workspace:=rect(current_scene,"GameWorkspaceBounds")
			var shared_header= current_scene.find_child("GameHeader",true,false)
			var shared_items: Dictionary={}
			for item in ["HeaderBrandTitle","ReachNode01","ReachNode07","GameMenuButton","GameLanguageStatus"]:
				shared_items[item]=rect(shared_header,item)
			P.open_stage(7)
			assert(change_scene_to_file(P.scene_for_stage(7))==OK)
			await settle()
			assert(rect(current_scene,"GameHeader").is_equal_approx(expected[0]),"Stage 7 must use the shared stage bar height and bounds")
			assert(rect(current_scene,"GameWorkspaceBounds").is_equal_approx(shared_workspace),"Stage 7 must use the shared outer workspace bounds: %s vs %s"%[rect(current_scene,"GameWorkspaceBounds"),shared_workspace])
			assert(rect(current_scene,"GameFooterBounds").is_equal_approx(expected[4]),"Stage 7 must use the shared footer bounds: %s vs %s"%[rect(current_scene,"GameFooterBounds"),expected[4]])
			for item in shared_items:
				assert(rect(current_scene,item).is_equal_approx(shared_items[item]),"Stage 7 header item differs: "+item)
			print("STAGE_FRAME_STABLE ",dimensions," ",language)
	print("STAGE_LAYOUT_OK: identical header, customer, reference, workspace and footer bounds across all playable stages and phases")
	quit()
