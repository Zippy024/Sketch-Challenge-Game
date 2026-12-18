extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(1440, 810)
	await process_frame
	assert(root.has_node("UIRenderQuality"))
	var host := Control.new()
	host.scale = Vector2(1.25, 1.25)
	root.add_child(host)
	var panel := PanelContainer.new()
	panel.position = Vector2(10.25, 17.75)
	panel.size = Vector2(180.5, 64.25)
	var source := StyleBoxFlat.new()
	source.bg_color = Color("e1f3ff")
	source.border_color = Color("609ac8")
	source.set_border_width_all(2)
	source.set_corner_radius_all(14)
	source.set_content_margin_all(9)
	source.shadow_color = Color(0.1, 0.2, 0.3, 0.15)
	source.shadow_size = 2
	panel.add_theme_stylebox_override("panel", source)
	host.add_child(panel)
	var rect := panel.get_rect()
	for index in range(6): await process_frame
	for zoom in [1.25, 1.5, 2.0]:
		host.scale = Vector2.ONE * zoom
		root.size_changed.emit()
		for index in range(6): await process_frame
		var rendered := panel.get_theme_stylebox("panel") as StyleBoxFlat
		assert(rendered != null and rendered.anti_aliasing)
		assert(rendered.corner_detail>=20,"Rounded borders need smooth curve subdivisions")
		assert(rendered.bg_color == source.bg_color)
		assert(rendered.border_color == source.border_color)
		assert(rendered.shadow_color == source.shadow_color and rendered.shadow_size == source.shadow_size)
		assert(panel.get_rect() == rect)
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			assert(rendered.get_border_width(side) == source.get_border_width(side))
			assert(rendered.get_content_margin(side) == source.get_content_margin(side))
		for corner in [CORNER_TOP_LEFT, CORNER_TOP_RIGHT, CORNER_BOTTOM_LEFT, CORNER_BOTTOM_RIGHT]:
			assert(rendered.get_corner_radius(corner) == source.get_corner_radius(corner))
		var pixels := (panel.get_viewport_transform() * panel.get_global_transform()).get_scale().abs()
		assert(is_equal_approx(rendered.anti_aliasing_size * maxf(pixels.x, pixels.y), 1.25))
	for index in range(12): await process_frame
	assert(not root.get_node("UIRenderQuality").is_processing())
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="24"><rect width="32" height="24" rx="6" fill="#e1f3ff"/></svg>'
	var vector := preload("res://GlossSurfaces.gd").vector(svg)
	assert(vector is DPITexture and vector.get_size() == Vector2(32, 24))
	var cached := preload("res://AquaStyle.gd")._svg("rendering-quality-test", svg)
	assert(cached is DPITexture and cached.get_size() == Vector2(32, 24))
	var button:=Button.new();button.size=Vector2(180,44)
	var button_style:=StyleBoxFlat.new();button_style.bg_color=Color("f1f8ff");button_style.border_color=Color("abcde8");button_style.set_border_width_all(1);button_style.set_corner_radius_all(22);button_style.set_content_margin_all(8);button_style.shadow_size=3
	button.add_theme_stylebox_override("normal",button_style);host.add_child(button)
	for index in range(6):await process_frame
	var button_edge:=button.get_theme_stylebox("normal") as StyleBoxFlat
	assert(button_edge!=null and button_edge.get_border_width(SIDE_LEFT)==2 and button_edge.shadow_size==0)
	assert(button_edge.bg_color==button_style.bg_color and button_edge.get_corner_radius(CORNER_TOP_LEFT)==22 and button_edge.get_content_margin(SIDE_LEFT)==8)
	var button_pixels:Vector2=(button.get_viewport_transform()*button.get_global_transform()).get_scale().abs()
	assert(is_equal_approx(button_edge.anti_aliasing_size*maxf(button_pixels.x,button_pixels.y),1.0))
	var icon_button:=Button.new();icon_button.size=Vector2(30,30)
	var empty_face:=StyleBoxFlat.new();empty_face.bg_color=Color.TRANSPARENT;empty_face.set_border_width_all(0)
	icon_button.add_theme_stylebox_override("normal",empty_face);host.add_child(icon_button)
	for index in range(6):await process_frame
	assert(icon_button.get_theme_stylebox("normal").get_border_width(SIDE_LEFT)==0,"Keep intentionally borderless icon controls borderless")
	host.queue_free()
	await process_frame
	await _verify_scenes()
	print("RENDER_QUALITY_OK: stable layout; crisp native button borders; preserved panel metrics; physical-pixel AA")
	quit()

func _snapshot(scene: Node) -> Dictionary:
	var result := {}
	for control in scene.find_children("*", "Control", true, false):
		var entry := {"minimum": control.custom_minimum_size}
		if control.is_visible_in_tree(): entry["rect"] = control.get_global_rect()
		if control is Label or control is Button:
			entry["font_size"] = control.get_theme_font_size("font_size")
		for state in ["panel", "normal", "hover", "pressed", "disabled", "focus"]:
			if control is BaseButton or control is TextEdit or control is LineEdit or bool(control.get_meta("crisp_button_like",false)):continue
			if not control.has_theme_stylebox(state): continue
			var style = control.get_theme_stylebox(state)
			if style.has_meta("capsule_source"): style=style.get_meta("capsule_source")
			if not style is StyleBoxFlat: continue
			var values := [style.bg_color, style.border_color, style.shadow_color, style.shadow_size]
			for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
				values.append(style.get_border_width(side))
				values.append(style.get_content_margin(side))
			for corner in [CORNER_TOP_LEFT, CORNER_TOP_RIGHT, CORNER_BOTTOM_LEFT, CORNER_BOTTOM_RIGHT]:
				values.append(style.get_corner_radius(corner))
			entry[state] = values
		result[str(scene.get_path_to(control))] = entry
	return result

func _verify_scenes() -> void:
	var quality := root.get_node("UIRenderQuality")
	var progress = preload("res://GameProgress.gd")
	progress.reset_progress()
	progress.set_language("en")
	for path in ["main", "Stage2", "Stage3", "GameMenu", "LanguageMenu", "HomeMenu", "SettingsMenu", "ProgressMenu"]:
		paused = false
		quality.process_mode = Node.PROCESS_MODE_DISABLED
		if path == "main" or path.ends_with("Menu"):
			if path.ends_with("Menu"):
				progress.show_home_on_open = path != "GameMenu"
				progress.show_levels_on_open = false
			var scene_path := "main" if path == "main" else "GameMenu"
			assert(change_scene_to_file("res://" + scene_path + ".tscn") == OK)
		else:
			if is_instance_valid(current_scene): current_scene.queue_free()
			await process_frame
			var stage: Node = load("res://" + path + ".gd").new()
			root.add_child(stage)
			current_scene = stage
		await create_timer(0.5).timeout
		if path == "LanguageMenu": current_scene.call("_show_language_select")
		if path == "SettingsMenu": current_scene.call("_show_settings")
		if path == "ProgressMenu": current_scene.call("_show_progress")
		if current_scene.has_method("_stop_voice"): current_scene.call("_stop_voice")
		if path == "main": current_scene.call("_on_voice_finished")
		var point := current_scene.find_child("ReachNode01", true, false)
		if point:
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = true
			point.gui_input.emit(click)
		await create_timer(0.4).timeout
		for node in current_scene.find_children("*", "Node", true, false): node.process_mode = Node.PROCESS_MODE_DISABLED
		current_scene.process_mode = Node.PROCESS_MODE_DISABLED
		paused = true
		var before := _snapshot(current_scene)
		quality.process_mode = Node.PROCESS_MODE_ALWAYS
		quality.set_process(true)
		for index in range(10): await process_frame
		var after := _snapshot(current_scene)
		assert(before.size() == after.size(), path + " control count changed")
		for key in before:
			assert(before[key] == after[key], path + ": visual metrics changed for " + key)
		print("RENDER_GEOMETRY_UNCHANGED: ", path, " ", before.size(), " controls")
	paused = false
