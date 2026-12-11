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
			var stage_frames: Dictionary={}
			var action_workspace:=Rect2()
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
					rect(scene,"CustomerRequestHeader"),
					rect(scene,"ReferencePlanHeading"),
					rect(scene,"Stage1DrawingHeading" if stage==1 else ("Stage2QATitle" if stage==2 else "Stage3WorkspaceHeading"))]
				if stage==1:
					expected=frames
					action_workspace=rect(scene,"GameWorkspaceBounds")
					assert(scene.find_child("GameFooterBounds",true,false)==null,"Stage 1 must not reserve an outer footer")
					assert(scene.get("ok_button").is_visible_in_tree())
					var action=scene.find_child("Stage1AnswerFooter",true,false)
					assert(action!=null and action.is_ancestor_of(scene.get("ok_button")))
					assert(frames[3].encloses(scene.get("ok_button").get_global_rect()),"Check Answer must stay inside the drawing card")
					assert(is_equal_approx(frames[2].end.y,frames[3].end.y),"Reference and drawing cards must share the bottom edge")
					assert(scene.find_child("Stage1DrawingCard",true,false).is_ancestor_of(scene.get("status_panel")),"Guidance belongs above the drawing workspace")
				else:
					assert(scene.find_child("GameFooterBounds",true,false)==null,"No duplicate outer instruction footer")
					assert(rect(scene,"GameWorkspaceBounds").is_equal_approx(action_workspace),"Stage 1–3 must share the same outer workspace bounds")
					assert(is_equal_approx(frames[1].position.x,expected[1].position.x))
					assert(is_equal_approx(frames[1].size.x,expected[1].size.x))
				assert(frames[0].is_equal_approx(expected[0]),"Shared header must not move")
				if not stage_frames.has(stage):stage_frames[stage]=frames
				for i in range(frames.size()):
					assert(frames[i].is_equal_approx(stage_frames[stage][i]),"Frame moved: %s/%s/phase %d frame %d: %s vs %s"%[dimensions,language,phase,i,frames[i],stage_frames[stage][i]])
					assert(root.get_visible_rect().grow(1).encloses(frames[i]),"Frame outside viewport: %s in %s"%[frames[i],root.get_visible_rect()])
			var shared_workspace:=action_workspace
			var shared_header= current_scene.find_child("GameHeader",true,false)
			var shared_items: Dictionary={}
			for item in ["HeaderBrandTitle","ReachNode01","ReachNode07","GameMenuButton","GameLanguageStatus"]:
				shared_items[item]=rect(shared_header,item)
			P.open_stage(7)
			assert(change_scene_to_file(P.scene_for_stage(7))==OK)
			await settle()
			assert(rect(current_scene,"GameHeader").is_equal_approx(expected[0]),"Stage 7 must use the shared stage bar height and bounds")
			var learning_workspace:=rect(current_scene,"GameWorkspaceBounds")
			var learning_footer:=rect(current_scene,"GameFooterBounds")
			assert(learning_workspace.position.is_equal_approx(shared_workspace.position) and is_equal_approx(learning_workspace.size.x,shared_workspace.size.x),"Stage 7 must retain shared workspace alignment")
			assert(is_equal_approx(learning_workspace.end.y,learning_footer.position.y) and is_equal_approx(learning_footer.end.y,shared_workspace.end.y),"Stage 7 keeps its own navigation inside the common total height")
			for item in shared_items:
				assert(rect(current_scene,item).is_equal_approx(shared_items[item]),"Stage 7 header item differs: "+item)
			print("STAGE_FRAME_STABLE ",dimensions," ",language)
	print("STAGE_LAYOUT_OK: stable stage frames, shared header, aligned Stage 1–3 workspaces and preserved Stage 7 navigation")
	quit()
