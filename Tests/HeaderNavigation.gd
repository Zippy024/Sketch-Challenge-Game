extends SceneTree
const P=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
func _initialize() -> void:call_deferred("run")
func settle() -> void:await create_timer(.3).timeout
func header(game: Node) -> Node:
	return game.find_child("Stage1Header",true,false) if game.has_method("_on_again_pressed") else game.find_child("GameHeader",true,false)
func click_tile(h: Node,stage: int) -> void:
	var event=InputEventMouseButton.new();event.button_index=MOUSE_BUTTON_LEFT;event.pressed=true
	h.find_child("ReachNode%02d"%stage,true,false).gui_input.emit(event)
func run() -> void:
	# Exercise pixel alignment at a real desktop backing resolution.
	root.size=Vector2i(1440,810)
	await process_frame
	# Check actual texture pixels, not just node geometry: a black gradient fill
	# previously passed the layout assertions while making the popup unreadable.
	var picker=preload("res://StageCardPicker.gd")
	for kind in ["outer","heading","green","bar","button","locked"]:
		var skin: StyleBoxTexture=picker.popup_skin(kind,520 if kind=="outer" else 216,386 if kind=="outer" else 42)
		var img: Image=skin.texture.get_image()
		assert(img!=null and not img.is_empty(),kind+" missing popup texture")
		var color: Color=img.get_pixel(floori(img.get_width()*0.5),floori(img.get_height()*0.5))
		assert(color.a>0.9 and maxf(color.r,maxf(color.g,color.b))>0.5,kind+" black popup fill")
	P.reset_progress();Rating.begin(1,true);Rating.finish(1);P.complete(1)
	for language in ["en","jp","mm"]:
		P.set_language(language)
		for stage in range(1,4):
			if current_scene and current_scene.has_method("_suspend_session_save"):current_scene.call("_suspend_session_save")
			P.open_stage(stage);P.launch_from_level_menu=stage==1
			change_scene_to_file(P.scene_for_stage(stage));await settle()
			var game=current_scene;var h=header(game)
			assert(h.find_child("ReachNode04",true,false)!=null)
			assert(h!=null and h.find_child("GameHomeButton",true,false)==null)
			assert(h.find_children("*","MenuButton",true,false).is_empty())
			assert(h.find_child("LanguageCaption",true,false)==null)
			assert(h.find_child("LanguageFlag",true,false).texture!=null)
			assert(h.find_child("HeaderBrandCaption",true,false).text=="Kitchen Layout Game")
			assert(h.find_child("BrandDivider",true,false)==null)
			var brand_caption=h.find_child("HeaderBrandCaption",true,false)
			var brand_icon=h.find_child("Stage1Logo" if stage==1 else "GameLogo",true,false)
			assert(brand_caption.global_position.x-brand_icon.get_global_rect().end.x<18)
			assert(h.find_child("BrandUnderline",true,false)==null)
			assert(game.find_child("Stage1ResetDrawing",true,false)==null)
			var retry=h.find_child("Stage%dRetry"%stage,true,false)
			var stages=h.find_child("Stage1MenuButton" if stage==1 else "GameMenuButton",true,false)
			var status=h.find_child("GameLanguageStatus",true,false)
			assert(status is PanelContainer and not status is Button and status.focus_mode==Control.FOCUS_NONE)
			assert(status.size.x>status.size.y and status.size.x<stages.size.x and status.size.y<stages.size.y)
			assert(not status.tooltip_text.is_empty() and status.find_children("*","Button",true,false).is_empty())
			for down in [true,false]:
				var flag_click:=InputEventMouseButton.new();flag_click.button_index=MOUSE_BUTTON_LEFT;flag_click.pressed=down;flag_click.position=status.get_global_rect().get_center();root.push_input(flag_click,true);await process_frame
			assert(P.get_language()==language and current_scene==game and not paused,"The compact flag must remain display-only")
			assert(retry.global_position.x<stages.global_position.x and stages.get_global_rect().end.x<status.global_position.x)
			assert(h.find_child("ReachNode01",true,false).size.x<60)
			assert(h.find_child("HeaderBrandTitle",true,false).get_meta("brand_name")=="Kitchen Layout Game")
			for n in P.STAGE_IDS:
				var tile=h.find_child("ReachNode%02d"%n,true,false)
				var number=tile.get_child(0)
				assert(number.visible==not tile.get_meta("locked") and number.text=="%02d"%P.display_number(n))
				var outline:=tile.get_theme_stylebox("panel") as StyleBoxFlat
				assert(outline!=null and outline.anti_aliasing and outline.corner_detail>=12)
				assert(outline.get_border_width(SIDE_LEFT)>=1 and outline.shadow_size==0)
				assert(outline.bg_color.a==1.0)
				for mark in tile.find_children("*","TextureRect",true,false):
					assert(mark.texture!=null)
					assert(mark.texture_filter==CanvasItem.TEXTURE_FILTER_LINEAR)
				if tile.get_meta("locked"):
					var lock=tile.get_node("LockedStageCorner")
					assert(lock.visible and not number.visible)
				if P.STAGE_IDS.find(n)+1<P.STAGE_IDS.size():
					var following=h.find_child("ReachNode%02d"%P.STAGE_IDS[P.STAGE_IDS.find(n)+1],true,false)
					assert(tile.get_global_rect().end.x<following.global_position.x,"overlap %d: %s and %s, viewport %s"%[n,tile.get_global_rect(),following.get_global_rect(),root.get_visible_rect()])
			assert(h.get_global_rect().encloses(retry.get_global_rect()) and h.get_global_rect().encloses(stages.get_global_rect()))
			if stage==1:
				var customer=game.find_child("Stage1CustomerCard",true,false)
				var drawing=game.find_child("Stage1DrawingCard",true,false)
				assert(absf(h.design.get_global_rect().position.x-customer.global_position.x)<2)
				assert(absf(h.design.get_global_rect().end.x-drawing.get_global_rect().end.x)<2)
				game.canvas.lines.append(PackedVector2Array([Vector2.ZERO,Vector2(100,0)]));game._save_session()
			if stage==2:game.answer_input.text="saved PS draft";game._save_session()
			var drawing=P.drawing().duplicate(true);var answer=P.answer()
			var elapsed=float(Rating.current(stage).get("elapsed",0))
			click_tile(h,stage);await settle()
			var popup=game.find_child("StageCardPicker",true,false)
			assert(paused and popup!=null and popup.selected_stage==stage)
			assert(popup.find_child("StagePopupChoice04",true,false)!=null)
			var panel=popup.find_child("StagePickerPanel",true,false)
			assert(panel.size.is_equal_approx(Vector2(600,452)), "Popup size %s (%s, stage %d), minimum %s"%[panel.size,language,stage,panel.get_combined_minimum_size()])
			assert(panel.position.is_equal_approx(((popup.size-panel.size)*.5).round()))
			assert(panel.size.x<=600 and panel.size.y<=452)
			for item in ["StageCardTitle","StageCardCaption","StageCardStart","StagePickerReturn","StagePickerMainMenu"]:
				assert(panel.get_global_rect().encloses(popup.find_child(item,true,false).get_global_rect()), item+" extends outside compact popup")
			for button_name in ["StageCardStart","StagePickerReturn","StagePickerMainMenu"]:
				var button=popup.find_child(button_name,true,false)
				var group=button.get_node_or_null("CenteredButtonContent")
				if group:
					var caption=group.get_node("ActionCaption")
					assert(caption.get_minimum_size().x+26<button.size.x, button_name+" translated caption does not fit")
					assert(absf(group.get_global_rect().get_center().x-button.get_global_rect().get_center().x)<1)
			assert(popup.find_child("StageCardImage",true,false)==null)
			assert(game.find_child("LevelSelectionScreen",true,false)==null)
			if stage==2:
				game.answer_input.grab_focus();await process_frame;await process_frame
				assert(popup.is_ancestor_of(root.gui_get_focus_owner()))
			assert(game.find_children("StagePreviewCard","PanelContainer",true,false).size()==1)
			# Decorative rail, crown and check marks must not intercept real clicks.
			var clicked_choice=popup.find_child("StagePopupChoice03",true,false)
			for down in [true,false]:
				var event=InputEventMouseButton.new();event.button_index=MOUSE_BUTTON_LEFT;event.pressed=down;event.position=clicked_choice.get_global_rect().get_center();root.push_input(event,true);await process_frame
			assert(popup.selected_stage==3)
			assert(popup.find_child("StagePopupChoice01",true,false).get_meta("completed"))
			assert(popup.find_child("StagePopupCheck01",true,false).visible)

			for choice in P.STAGE_IDS:
				popup.find_child("StagePopupChoice%02d"%choice,true,false).pressed.emit();await process_frame
				assert(panel.size.is_equal_approx(Vector2(600,452)), "Popup size %s (%s, stage %d), minimum %s"%[panel.size,language,stage,panel.get_combined_minimum_size()])
				assert(panel.position.is_equal_approx(((popup.size-panel.size)*.5).round()))
				assert(popup.selected_stage==choice and popup.find_child("StageCardTitle",true,false).text==preload("res://KitchenUI.gd").text("Stage %02d")%P.display_number(choice))
				assert(popup.find_child("StageCardStart",true,false).disabled==(not P.is_level_unlocked(choice)))
				assert(popup.find_child("StageCardStars",true,false).visible==P.is_level_unlocked(choice))
				if not P.is_level_unlocked(choice):
					popup.find_child("StageCardStart",true,false).pressed.emit()
					assert(current_scene==game and paused)
			popup.find_child("StagePopupChoice01",true,false).pressed.emit()
			assert(popup.find_child("StageCardStars",true,false).get_meta("stars")==int(Rating.best(1).get("stars",0)))
			assert(P.resume_stage()==stage and P.get_language()==language)
			assert(P.drawing()==drawing and P.answer()==answer)
			await create_timer(.5).timeout
			assert(absf(float(Rating.current(stage).get("elapsed",0))-elapsed)<.1)
			popup.find_child("StagePickerReturn",true,false).pressed.emit();await settle()
			assert(not paused and game.find_child("StageCardPicker",true,false)==null)
			click_tile(h,2);await settle();popup=game.find_child("StageCardPicker",true,false)
			popup.find_child("StageCardStart",true,false).pressed.emit();await settle()
			assert(not paused and current_scene.get_script().resource_path=="res://Stage2.gd")
			assert(P.get_language()==language and P.resume_stage()==2 and P.answer().is_empty())
			current_scene.answer_input.text="resume me";current_scene._save_session()
			header(current_scene).call("_open_stage_card",1);await settle()
			current_scene.find_child("StagePickerMainMenu",true,false).pressed.emit();await settle()
			assert(not paused and current_scene.find_child("KitchenHomeScreen",true,false)!=null)
			current_scene.find_child("ContinueGame",true,false).pressed.emit();await settle()
			assert(current_scene.get_script().resource_path=="res://Stage2.gd" and current_scene.answer_input.text=="resume me")
	print("HEADER_NAVIGATION_OK: compact tiles, Retry/Stage/read-only flag language, single-card popup, real stars, locked starts, pause/return, saved drafts, fresh start, Home/Continue across three languages")
	quit()
