extends RefCounted
const Gloss=preload("res://GlossSurfaces.gd")
const Progress = preload("res://GameProgress.gd")
const INK := Color("08235a")
const MUTED := Color("315678")
const TEAL := Color("086aea")
const PANEL := Color("ffffff")
const SPEECH := Color("eaf9ff")
const INPUT := Color("f4fcff")
const CANVAS := Color("fbfdff")
const EDGE := Color("4193f5")
const INPUT_EDGE := Color("3677ad")
const SUCCESS := Color("2da36b")
const FAILURE := Color("cd4c5e")
const FEEDBACK_TINT := 0.055
static var _fonts: Dictionary = {}
static var _font_files: Dictionary = {}
static var _pill_textures: Dictionary = {}
static var _backdrop_texture: Texture2D
static var _brand_texture: Texture2D

static func text(value: String) -> String:
	var tree := Engine.get_main_loop() as SceneTree
	var manager := tree.root.get_node_or_null("LocaleManager") if tree else null
	return str(manager.call("text",value)) if manager else value

static func _font_file(path: String) -> FontFile:
	if not _font_files.has(path):
		var file := load(path).duplicate() as FontFile
		# Rasterize UI text at the viewport's native oversampling factor.
		# Preserve fractional glyph positions for kerning and complex-script shaping.
		file.multichannel_signed_distance_field=false
		file.oversampling=0.0
		file.antialiasing=TextServer.FONT_ANTIALIASING_GRAY
		file.hinting=TextServer.HINTING_LIGHT if path.ends_with("Latin.ttf") else TextServer.HINTING_NORMAL
		file.subpixel_positioning=TextServer.SUBPIXEL_POSITIONING_AUTO
		_font_files[path]=file
	return _font_files[path]

static func font(bold: bool = false, language: String = "") -> FontVariation:
	var lang := language if language in ["jp","mm","en"] else Progress.get_language()
	var key := lang + str(bold)
	if not _fonts.has(key):
		var f := FontVariation.new()
		var path: String = {
			"en":"res://Font/NotoSans-Latin.ttf",
			"jp":"res://Font/NotoSansJP-VariableFont_wght.ttf",
			"mm":"res://Font/NotoSansMyanmar.ttf",
		}[lang]
		f.base_font = _font_file(path)
		# Prefer the bundled Latin face for missing Latin glyphs; retain CJK coverage.
		# Keep Myanmar line metrics confined to Myanmar and mixed-language controls.
		f.fallbacks = []
		if lang!="en":f.fallbacks.append(_font_file("res://Font/NotoSans-Latin.ttf"))
		if lang!="jp":f.fallbacks.append(_font_file("res://Font/NotoSansJP-VariableFont_wght.ttf"))
		var weight: float = (550.0 if bold else 450.0) if lang=="mm" else (600.0 if bold else 400.0)
		var axes := {2003265652:weight}
		if lang=="en":axes[2003072104]=95.0 # Noto Sans width axis
		f.variation_opentype = axes
		f.variation_embolden = 0.0
		_fonts[key] = f
	return _fonts[key]

# Choose the actual script, not just the selected menu language. This is
# important for language names, English labels in Japanese screens and mixed
# Burmese/English explanations. A Myanmar face retains its native marks.
static func text_locale(value: String) -> String:
	var japanese := false
	for i in range(value.length()):
		var cp := value.unicode_at(i)
		if (cp >= 0x1000 and cp <= 0x109F) or (cp >= 0xA9E0 and cp <= 0xA9FF) or (cp >= 0xAA60 and cp <= 0xAA7F):
			return "mm"
		if (cp >= 0x3040 and cp <= 0x30FF) or (cp >= 0x3400 and cp <= 0x9FFF) or (cp >= 0xFF66 and cp <= 0xFF9F):
			japanese = true
	if japanese: return "jp"
	if not value.strip_edges().is_empty(): return "en"
	return Progress.get_language()

static func font_for_text(value: String, bold: bool = false) -> FontVariation:
	return font(bold,text_locale(value))

static func language_code(value: String) -> String:
	return {"jp":"ja","mm":"my","en":"en"}[text_locale(value)]

# Fit custom icon-and-caption buttons to their allocated width without changing
# their accessible text or stretching glyphs.
static func fitted_caption_size(value: String, face: Font, requested: int, available: float, minimum: int = 10) -> int:
	var result := maxi(1,requested)
	while result > mini(requested,minimum) and face.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,result).x > available:
		result -= 1
	return result

# Shared name plates keep one size and font policy on first entry and after
# an in-game language change. Only the displayed text and its script change.
static func style_customer_name(control: Label) -> void:
	control.language = language_code(control.text)
	var face := font_for_text(control.text,true).duplicate() as FontVariation
	face.spacing_top=0
	face.spacing_bottom=0
	control.add_theme_font_override("font",face)
	control.add_theme_font_size_override("font_size",16)
	control.custom_minimum_size.y=40
	control.autowrap_mode=TextServer.AUTOWRAP_OFF
	control.clip_text=true
	control.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	control.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	control.set_meta("locale_font_role","customer_name")

static func style_dialogue_label(control: Label, lang: String) -> void:
	control.language={"jp":"ja","mm":"my","en":"en"}[lang]
	control.set_meta("locale_font_role","dialogue")
	control.add_theme_font_override("font",font(false,lang))
	control.add_theme_font_size_override("font_size",16)
	control.add_theme_constant_override("line_spacing",6)
	control.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY if lang in ["jp","mm"] else TextServer.AUTOWRAP_WORD_SMART

static func verdict_rule(correct: bool) -> Color:
	return Color("75bd9a") if correct else Color("eb6a77")

static func style_verdict_text(control: Label,correct: bool) -> void:
	style_dialogue_label(control,Progress.get_language())
	control.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	control.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	control.add_theme_color_override("font_color",Color("167044") if correct else Color("b91c1c"))
	control.add_theme_font_size_override("font_size",15)
	control.add_theme_constant_override("line_spacing",1)

static func refresh_language_theme(root: Control) -> void:
	if root.theme == null or root.theme.default_font != font():
		root.theme = make_theme()

static func language_menu_font() -> FontVariation:
	if not _fonts.has("language_menu"):
		var face := font(true,"en").duplicate() as FontVariation
		face.variation_opentype = {2003265652:500.0}
		face.fallbacks = [font(true,"jp"),font(true,"mm")]
		_fonts["language_menu"] = face
	return _fonts["language_menu"]

static func make_theme() -> Theme:
	var result := preload("res://WebBilingualTheme.tres").duplicate() as Theme
	result.default_font = font()
	result.default_font_size = 15
	return result

static func box(fill: Color = Color(0.80,0.93,1.0,0.95), edge: Color = Color(1,1,1,0.9), radius: int = 20, pad: int = 16) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.anti_aliasing=true
	s.anti_aliasing_size=1.0
	s.corner_detail=20
	s.set_content_margin_all(pad)
	s.shadow_color = Color(0.06,0.24,0.32,0.06)
	s.shadow_size = 2
	s.shadow_offset = Vector2(0,1)
	return s

static func label(value: String, size: int = 16, bold: bool = false, color: Color = INK) -> Label:
	var l := Label.new()
	l.text = text(value)
	l.language = language_code(l.text)
	l.add_theme_font_override("font",font_for_text(l.text,bold))
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func style_button(b: Button, primary: bool = false, size: int = 14, warning: bool = false) -> void:
	b.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.language = language_code(b.text)
	b.add_theme_font_override("font",font_for_text(b.text,true))
	b.add_theme_font_size_override("font_size",maxi(15,size))
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal","hover","pressed","disabled"]:
		var fill := TEAL if primary else (Color("fff0f1") if warning else INPUT)
		if state == "hover": fill = fill.darkened(0.05)
		if state == "pressed": fill = fill.darkened(0.11)
		if state == "disabled": fill = Color("dce8ed")
		var style := box(fill,Color("50c9f4") if primary else Color("88cce9"),20,4)
		style.content_margin_left = 14
		style.content_margin_right = 14
		style.content_margin_top=3
		style.content_margin_bottom=3
		style.shadow_size = 2 if primary else 0
		b.add_theme_stylebox_override(state,style)
	b.set_meta("uses_primary_gloss",false)
	var focus := box(Color.TRANSPARENT,TEAL,20,0)
	focus.set_border_width_all(2)
	focus.shadow_size = 0
	b.add_theme_stylebox_override("focus",focus)
	var ink := Color.WHITE if primary else (Color("a21d38") if warning else INK)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]: b.add_theme_color_override(state,ink)
	for state in ["icon_normal_color","icon_hover_color","icon_pressed_color","icon_focus_color"]:b.add_theme_color_override(state,ink)
	b.add_theme_color_override("icon_disabled_color",MUTED)
	b.add_theme_color_override("font_disabled_color",MUTED)
	b.add_theme_constant_override("icon_max_width",20)
	b.add_theme_constant_override("h_separation",8)
	Gloss.bind_button(b,primary,warning)

static func button(value: String, action: Callable, primary: bool = false, width: int = 110, size: int = 14) -> Button:
	var b := Button.new()
	b.text = text(value)
	b.custom_minimum_size = Vector2(width,38)
	style_button(b,primary,size)
	if action.is_valid(): b.pressed.connect(action)
	return b

static func answer_caption() -> String:
	return text("Check Answer")

static func style_answer_button(button: Button) -> void:
	Gloss.disable_button(button)
	button.text=answer_caption()
	button.set_meta("locale_ignore",true)
	button.custom_minimum_size=Vector2(190,44)
	button.icon=icon("check")
	button.add_theme_constant_override("icon_max_width",20)
	button.add_theme_constant_override("h_separation",8)
	button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	var face:=font_for_text(button.text,true).duplicate() as FontVariation
	face.spacing_top=0;face.spacing_bottom=0
	button.add_theme_font_override("font",face)
	button.add_theme_font_size_override("font_size",16)
	for state in ["normal","hover","pressed","disabled","focus"]:
		var fill:=Color("086aea")
		if state in ["hover","focus"]:fill=Color("007dcc")
		elif state=="pressed":fill=Color("006db4")
		elif state=="disabled":fill=Color("dce8ed")
		var skin:=box(fill,Color("8bbdd9") if state=="disabled" else Color("1689cf"),8,8)
		skin.shadow_size=0
		button.add_theme_stylebox_override(state,skin)
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","icon_normal_color","icon_hover_color","icon_pressed_color","icon_focus_color"]:button.add_theme_color_override(key,Color.WHITE)
	button.add_theme_color_override("font_disabled_color",MUTED)
	button.add_theme_color_override("icon_disabled_color",MUTED)

static func answer_button(action: Callable) -> Button:
	var result:=Button.new();style_answer_button(result)
	if action.is_valid():result.pressed.connect(action)
	return result

static func _backdrop() -> Texture2D:
	if _backdrop_texture != null: return _backdrop_texture
	# The photograph is static. Blur it once, then reuse the rendered texture
	# across pages instead of running 25 texture samples per pixel every frame.
	var viewport := SubViewport.new()
	viewport.name = "CachedKitchenBackdrop"
	viewport.size = Vector2i(960,540)
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	var photo := TextureRect.new()
	photo.texture = preload("res://AquaStyle.gd").artwork("res://UIAssets/AquaHome.png",preload("res://UIAssets/ConceptKitchen.webp"))
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	photo.size = Vector2(960,540)
	var material := ShaderMaterial.new()
	material.shader = preload("res://UIAssets/kitchen-soft.gdshader")
	photo.material = material
	viewport.add_child(photo)
	var tree := Engine.get_main_loop() as SceneTree
	var manager := tree.root.get_node_or_null("LocaleManager")
	if manager: manager.add_child(viewport)
	else: tree.root.call_deferred("add_child",viewport)
	_backdrop_texture = viewport.get_texture()
	return _backdrop_texture

static func background(parent: Control, workspace: bool=false) -> void:
	parent.theme = make_theme()
	var photo := TextureRect.new()
	photo.name = "MintWorkspace" if workspace else "KitchenBackdrop"
	photo.texture = preload("res://UIAssets/cobalt-workspace.svg") if workspace else _backdrop()
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_SCALE if workspace else TextureRect.STRETCH_KEEP_ASPECT_COVERED
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(photo)
	photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var wash := ColorRect.new()
	wash.color = Color(0.0,0.749,1.0,0.10 if not workspace else 0.0)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(wash)
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

static func brand_logo() -> Texture2D:
	if _brand_texture==null:
		var source=preload("res://LoadingAssets/KitchenLogo.webp")
		var pixels=source.get_image()
		if pixels.is_compressed():pixels.decompress()
		# Header-sized logos need prefiltered levels rather than sampling a few
		# pixels from the full-size mark. Build once and share across all screens.
		pixels.generate_mipmaps()
		_brand_texture=ImageTexture.create_from_image(pixels)
	return _brand_texture

static var _brand_mark_texture: Texture2D
static func brand_mark() -> Texture2D:
	if _brand_mark_texture==null:
		var source=load("res://LoadingAssets/KitchenLogoMark.webp") as Texture2D
		var pixels=source.get_image()
		if pixels.is_compressed():pixels.decompress()
		pixels.generate_mipmaps()
		_brand_mark_texture=ImageTexture.create_from_image(pixels)
	return _brand_mark_texture

static func logo(width: int = 150, height: int = 54) -> TextureRect:
	var mark := TextureRect.new()
	mark.texture = brand_logo()
	mark.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mark.custom_minimum_size = Vector2(width,height)
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return mark

static func header(stage: int, _title: String, menu_action: Callable, language_action: Callable, retry_action: Callable=Callable()) -> Control:
	var header=load("res://ModernHeader.gd").new()
	header.stage=stage
	header.menu_action=menu_action
	header.language_action=language_action
	header.retry_action=retry_action
	return header

static func bullet_text(value: String) -> String:
	var lines:=PackedStringArray()
	var marker: String="•\u00a0" if Progress.get_language()=="jp" else "• "
	for source in value.split("\n"):
		var line:=source.strip_edges()
		if line.begins_with("•"):line=line.substr(1).strip_edges()
		if not line.is_empty():lines.append(marker+line)
	return "\n".join(lines)

static func level_reach(stage: int, in_header: bool=false) -> MarginContainer:
	var margin:=MarginContainer.new()
	margin.name="LevelReachBar"
	for side in ["left","right"]:margin.add_theme_constant_override("margin_"+side,0 if in_header else 18)
	margin.add_theme_constant_override("margin_top",0 if in_header else 4)
	margin.add_theme_constant_override("margin_bottom",0 if in_header else 4)
	var track=load("res://LevelReach.gd").new()
	track.current_stage=stage
	track.in_header=in_header
	margin.add_child(track)
	return margin

static func page(parent: Control, stage: int, title: String, menu_action: Callable, language_action: Callable, retry_action: Callable=Callable()) -> VBoxContainer:
	background(parent,true)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation",0)
	parent.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Only the header discards an in-progress attempt. Footer retries stay direct.
	var header_retry:=retry_action
	if retry_action.is_valid():
		header_retry=func():load("res://Stage4Assets/RestartConfirmation.gd").present(parent,stage,retry_action)
	root.add_child(header(stage,title,menu_action,language_action,header_retry))
	var margin := MarginContainer.new()
	for side in ["left","right"]: margin.add_theme_constant_override("margin_"+side,12)
	margin.add_theme_constant_override("margin_top",4)
	margin.add_theme_constant_override("margin_bottom",4)
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.name="GameWorkspaceBounds"
	root.add_child(margin)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",12)
	margin.add_child(content)
	content.set_meta("frame_root",root)
	# Stages 4/5 hide their legacy footer themselves; Stage 7 owns panel actions.
	if stage in [4,5]:
		var footer_margin:=MarginContainer.new()
		footer_margin.name="GameFooterBounds"
		footer_margin.custom_minimum_size.y=62
		footer_margin.add_theme_constant_override("margin_left",12)
		footer_margin.add_theme_constant_override("margin_right",12)
		footer_margin.add_theme_constant_override("margin_bottom",8)
		root.add_child(footer_margin)
		var footer:=PanelContainer.new()
		footer.add_theme_stylebox_override("panel",box(Color("e5f0ff"),Color("d6e8fc"),12,6))
		footer_margin.add_child(footer)
		var instruction:=label("Type your answer, then press OK." if stage==2 else "Select a kitchen and identify its components.",16,false,INK)
		instruction.name="GameFooterInstruction"
		instruction.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		instruction.autowrap_mode=TextServer.AUTOWRAP_OFF
		instruction.clip_text=true
		footer.add_child(instruction)
	return content

# Shared instruction styling for all stage workspaces, including future stages.
static func workspace_guidance(value: String, size: int=16) -> Label:
	var guidance:=label(value,size,true,INK)
	guidance.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	inset_text(guidance)
	return guidance

static func workspace_split(parent: Control, fixed_sidebar:=true) -> BoxContainer:
	var split:=BoxContainer.new()
	split.name="GameWorkspaceSplit"
	split.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	split.size_flags_vertical=Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation",14)
	parent.add_child(split)
	# A lesson can replace the entire workspace before a queued layout callback runs.
	var split_ref: WeakRef=weakref(split)
	var align_sidebar=func():
		var live_split:=split_ref.get_ref() as BoxContainer
		if live_split==null or not live_split.is_inside_tree() or live_split.is_queued_for_deletion():return
		if live_split.get_child_count()<2 or live_split.size.x<=0:return
		var sidebar:=live_split.get_child(0) as Control
		var workspace:=live_split.get_child(1) as Control
		if not sidebar or not workspace:return
		var portrait:=live_split.size.y>live_split.size.x
		live_split.vertical=portrait
		if portrait:
			if not live_split.has_meta("layout_flags"):
				live_split.set_meta("layout_flags",[sidebar.size_flags_vertical,workspace.size_flags_vertical])
			sidebar.size_flags_vertical=Control.SIZE_EXPAND_FILL
			workspace.size_flags_vertical=Control.SIZE_EXPAND_FILL
		elif live_split.has_meta("layout_flags"):
			var flags:Array=live_split.get_meta("layout_flags")
			sidebar.size_flags_vertical=flags[0]
			workspace.size_flags_vertical=flags[1]
			live_split.remove_meta("layout_flags")
		if fixed_sidebar:
			sidebar.size_flags_horizontal=Control.SIZE_EXPAND_FILL if portrait else Control.SIZE_FILL
			sidebar.custom_minimum_size.x=0 if portrait else roundf((live_split.size.x-14.0)/3.0)
			workspace.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	split.resized.connect(align_sidebar)
	split.child_order_changed.connect(align_sidebar)
	align_sidebar.call_deferred()
	return split

static func progress_strip(compact: bool = false) -> PanelContainer:
	var strip := PanelContainer.new()
	strip.name = "OverallProgressStrip"
	strip.add_theme_stylebox_override("panel",box(Color(0.96,0.99,1,0.85),Color.WHITE,18,8))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	strip.add_child(row)
	row.add_child(ribbon("Your progress",13))
	for n in Progress.available_stage_ids():
		var segment := PanelContainer.new()
		segment.name = "MissionSegment%d" % n
		segment.custom_minimum_size = Vector2(65,12)
		segment.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		segment.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(segment)
	var caption := label("",13)
	caption.name = "OverallProgressCaption"
	caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(caption)
	caption.visible = not compact
	update_progress(strip)
	return strip

static func update_progress(strip: Control) -> void:
	for n in Progress.available_stage_ids():
		var segment := strip.find_child("MissionSegment%d" % n,true,false) as PanelContainer
		segment.add_theme_stylebox_override("panel",box(TEAL if Progress.is_completed(n) else Color("c1d3dc"),Color.TRANSPARENT,6,0))
	strip.find_child("OverallProgressCaption",true,false).text = {"en":"%d of %d missions complete","mm":"အဆင့် %d / %d ပြီးဆုံးပါပြီ။","jp":"%d / %d ミッションクリア"}.get(Progress.get_language(),"%d of %d missions complete") % [Progress.completed_count(),Progress.available_stage_ids().size()]

static func portrait() -> TextureRect:
	return preload("res://CustomerPortrait.gd").new()

static func card_stack(parent: Control, expand: bool = false) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if expand: panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel",box(PANEL,EDGE))
	Gloss.bind_panel(panel,"panel",panel.get_theme_stylebox("panel"))
	parent.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",12)
	panel.add_child(stack)
	return stack

static func frame_style(kind: String) -> StyleBoxFlat:
	var style:=box(PANEL,EDGE,18,8 if kind=="workspace" else 10)
	style.content_margin_top=4
	style.content_margin_bottom=18 if kind=="workspace" else 12
	return style

static func reference_surface() -> StyleBoxFlat:
	var style:=box(Color("fdfefe"),Color("24a8eb"),18,7)
	style.shadow_color=Color(0.04,0.15,0.20,0.035)
	style.shadow_size=2
	style.shadow_offset=Vector2(0,1)
	return style

static func frame_card(stack: VBoxContainer,kind: String) -> void:
	var panel:=stack.get_parent() as PanelContainer
	var style:=frame_style(kind)
	panel.add_theme_stylebox_override("panel",style)
	Gloss.bind_panel(panel,"panel",style)
	stack.add_theme_constant_override("separation",8)

static func inset_text(control: Control,pixels: int=12) -> void:
	if control.has_meta("heading_decoration"):return
	var padding=StyleBoxEmpty.new();padding.content_margin_left=pixels;control.add_theme_stylebox_override("normal",padding)

# Draw the separator on a physical pixel, independently of fractional viewport scale.
static func heading_rule(control: Control) -> void:
	if control.has_meta("crisp_heading_rule"):return
	control.set_meta("crisp_heading_rule",true)
	control.draw.connect(func():
		var transform:=control.get_viewport_transform()*control.get_global_transform()
		var scale:=transform.get_scale().abs()
		if scale.x<=0.0 or scale.y<=0.0:return
		var origin:=transform.origin
		var left: float=(roundf(9.0*scale.x+origin.x)-origin.x)/scale.x
		var right: float=(roundf((control.size.x-3.0)*scale.x+origin.x)-origin.x)/scale.x
		var top: float=(floorf((control.size.y-1.0)*scale.y+origin.y)-origin.y)/scale.y
		if right>left and top>=0.0:
			control.draw_rect(Rect2(left,top,right-left,1.0/scale.y),Color("b4d2e3"))
	)
	control.resized.connect(control.queue_redraw)
	control.queue_redraw()

static func decorate_heading(control: Control, glyph: String = "planqa") -> void:
	if control.has_meta("heading_decoration"):return
	control.set_meta("heading_decoration",true)
	control.custom_minimum_size.y=maxf(control.custom_minimum_size.y,36)
	control.add_theme_font_size_override("font_size",20)
	heading_rule(control)
	var padding:=box(Color("d6f1ff"),Color.TRANSPARENT,6,0)
	padding.set_border_width_all(0)
	padding.shadow_size=0
	padding.content_margin_left=44
	control.add_theme_stylebox_override("normal",padding)
	control.add_theme_color_override("font_color",INK)
	var title_font=font(true).duplicate();title_font.spacing_top=0;title_font.spacing_bottom=0;control.add_theme_font_override("font",title_font)

	var decoration:=TextureRect.new()
	decoration.name="HeadingAccent"
	decoration.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	decoration.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	decoration.mouse_filter=Control.MOUSE_FILTER_IGNORE
	decoration.show_behind_parent=true
	control.add_child(decoration)
	var mark:=TextureRect.new()
	mark.texture=icon(glyph,20)
	mark.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mark.modulate=INK
	mark.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.mouse_filter=Control.MOUSE_FILTER_IGNORE
	decoration.add_child(mark)
	var control_ref: WeakRef=weakref(control)
	var decoration_ref: WeakRef=weakref(decoration)
	var mark_ref: WeakRef=weakref(mark)
	var refresh=func():
		var target=control_ref.get_ref()
		var background=decoration_ref.get_ref()
		var symbol=mark_ref.get_ref()
		if not is_instance_valid(target) or not is_instance_valid(background) or not is_instance_valid(symbol):return
		background.size=Vector2(target.size.x,target.size.y)
		if background.size.x>1 and background.size.y>1:
			background.texture=Gloss.surface("caption",roundi(background.size.x),roundi(background.size.y))
		symbol.size=Vector2(20,20)
		symbol.position=Vector2(9,roundf((target.size.y-symbol.size.y)*0.5))
	control.resized.connect(refresh)
	if control is Label:control.minimum_size_changed.connect(refresh)
	refresh.call_deferred()

static func reference_heading(control: Control, heading: String = "Reference Plan") -> void:
	control.name="ReferencePlanHeading"
	control.set_meta("locale_ignore",true)
	control.set_meta("reference_heading",true)
	control.text=heading
	control.language=language_code(heading)
	control.custom_minimum_size.y=36
	control.add_theme_font_override("font",font_for_text(heading,true))
	control.add_theme_font_size_override("font_size",20)
	control.add_theme_color_override("font_color",INK)
	var face:=box(Color("d6f1ff"),Color.TRANSPARENT,6,0)
	face.set_border_width_all(0)
	face.shadow_size=0
	face.content_margin_left=44
	control.add_theme_stylebox_override("normal",face)
	if control is Button:
		control.alignment=HORIZONTAL_ALIGNMENT_LEFT
		for state in ["hover","pressed","disabled","hover_pressed"]:
			control.add_theme_stylebox_override(state,face)
		for key in ["font_hover_color","font_pressed_color","font_focus_color","font_disabled_color"]:
			control.add_theme_color_override(key,INK)
		var focus:=box(Color.TRANSPARENT,TEAL,6,0)
		focus.draw_center=false
		focus.shadow_size=0
		control.add_theme_stylebox_override("focus",focus)
	elif control is Label:
		control.autowrap_mode=TextServer.AUTOWRAP_OFF
		control.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var mark:=TextureRect.new()
	mark.name="ReferencePlanIcon"
	mark.mouse_filter=Control.MOUSE_FILTER_IGNORE
	mark.texture=icon("plan",20)
	mark.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mark.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	mark.modulate=INK
	control.add_child(mark)
	mark.anchor_top=.5
	mark.anchor_bottom=.5
	mark.offset_left=12
	mark.offset_right=32
	mark.offset_top=-10
	mark.offset_bottom=10

static func customer_heading(parent: VBoxContainer) -> Label:
	var tag := PanelContainer.new()
	tag.name="CustomerRequestHeader"
	heading_rule(tag)
	tag.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	tag.custom_minimum_size=Vector2(0,36)
	tag.add_theme_stylebox_override("panel",request_plate())
	Gloss.bind_panel(tag,"caption",tag.get_theme_stylebox("panel"))
	parent.add_child(tag)
	var header_row:=HBoxContainer.new()
	header_row.add_theme_constant_override("separation",15)
	tag.add_child(header_row)
	var speech_icon:=TextureRect.new()
	speech_icon.texture=icon("chat",20)
	speech_icon.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	speech_icon.modulate=INK
	speech_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	speech_icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	speech_icon.custom_minimum_size=Vector2(20,20)
	header_row.add_child(speech_icon)
	var request_title:=label("Customer Request",20,true,INK)
	var request_font=font(true).duplicate();request_font.spacing_top=0;request_font.spacing_bottom=0;request_title.add_theme_font_override("font",request_font)
	request_title.autowrap_mode=TextServer.AUTOWRAP_OFF
	header_row.add_child(request_title)
	return request_title

static func customer(parent: Control) -> Dictionary:
	var stack := card_stack(parent)
	frame_card(stack,"sidebar")
	stack.get_parent().name = "CustomerCard"
	stack.get_parent().custom_minimum_size.y=285
	stack.get_parent().size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	stack.add_theme_constant_override("separation",6)
	var request_title:=customer_heading(stack)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	row.size_flags_vertical=Control.SIZE_EXPAND_FILL
	stack.add_child(row)
	var identity := VBoxContainer.new()
	identity.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	identity.custom_minimum_size.x = 160
	identity.add_theme_constant_override("separation",10)
	row.add_child(identity)
	identity.add_child(portrait())
	var plate := PanelContainer.new()
	plate.name="CustomerNamePlate"
	plate.add_theme_stylebox_override("panel",customer_plate())
	Gloss.bind_panel(plate,"name",plate.get_theme_stylebox("panel"))
	identity.add_child(plate)
	var customer_name := label("Ms. Hosokawa",16,true)
	style_customer_name(customer_name)
	plate.add_child(customer_name)
	var talk := VBoxContainer.new()
	talk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	talk.size_flags_vertical = Control.SIZE_EXPAND_FILL
	talk.add_theme_constant_override("separation",10)
	row.add_child(talk)
	var bubble := PanelContainer.new()
	bubble.name="CustomerConversation"
	bubble.add_theme_stylebox_override("panel",conversation_style())
	Gloss.bind_panel(bubble,"speech",bubble.get_theme_stylebox("panel"))
	bubble.size_flags_vertical=Control.SIZE_EXPAND_FILL
	talk.add_child(bubble)
	var scroller:=ScrollContainer.new()
	scroller.name="CustomerDialogueScroll"
	scroller.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroller.size_flags_vertical=Control.SIZE_EXPAND_FILL
	# Keep the result above the scrollable request in every customer panel.
	var shell:=VBoxContainer.new()
	shell.add_theme_constant_override("separation",8)
	bubble.add_child(shell)
	add_customer_feedback(bubble,shell)
	shell.add_child(scroller)
	var dialogue := VBoxContainer.new()
	dialogue.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	dialogue.add_theme_constant_override("separation",9)
	scroller.add_child(dialogue)
	var question := label("",16,false,Color("15335e"))
	question.set_script(preload("res://SharpDialogueLabel.gd"))
	style_dialogue_label(question,Progress.get_language())
	question.set_meta("locale_ignore",true)
	dialogue.add_child(question)
	bubble.set_meta("request_label",question)
	var voice := HBoxContainer.new()
	voice.name="ConversationSpeakingRow"
	voice.alignment=BoxContainer.ALIGNMENT_END
	voice.add_theme_constant_override("separation",7)
	dialogue.add_child(voice)
	return {"request_title":request_title,"name":customer_name,"bubble":bubble,"question":question,"dialogue":dialogue,"voice":voice}

static func customer_plate() -> StyleBoxTexture:
	var style:=StyleBoxTexture.new()
	style.texture=preload("res://UIAssets/customer-plate.svg")
	style.texture_margin_left=14
	style.texture_margin_right=14
	style.texture_margin_top=14
	style.texture_margin_bottom=14
	style.content_margin_left=12
	style.content_margin_right=12
	style.content_margin_top=1
	style.content_margin_bottom=3
	return style

static func request_plate() -> StyleBoxTexture:
	var style:=StyleBoxTexture.new()
	style.texture=preload("res://UIAssets/request-tab.svg")
	style.texture_margin_left=20
	style.texture_margin_right=118
	style.texture_margin_top=30
	style.texture_margin_bottom=8
	style.content_margin_left=9
	style.content_margin_right=9
	style.content_margin_top=0
	style.content_margin_bottom=1
	return style

static func conversation_style(state: String="neutral") -> StyleBoxFlat:
	var fill:=SPEECH
	var edge:=EDGE
	if state=="incorrect":
		fill=Color("fff8f7")
		edge=Color("ed9a98")
	elif state=="correct":
		fill=Color("f4fcf8")
		edge=Color("64c5a0")
	var style:=box(fill,edge,18,12 if state=="neutral" else 9)
	style.set_border_width_all(2)
	style.shadow_size=0
	return style

static func verdict_texture(correct: bool) -> Texture2D:
	var color: String="#00855e" if correct else "#d83e48"
	var path: String="M6 12l4 4 8-8" if correct else "M8 8l8 8M16 8l-8 8"
	return Gloss.icon('<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24"><circle cx="12" cy="12" r="11.5" fill="%s"/><path d="%s" fill="none" stroke="white" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/></svg>'%[color,path])

static func verdict_icon(correct: bool,side: int=18) -> TextureRect:
	var mark:=TextureRect.new()
	mark.name="AnswerVerdictIcon"
	mark.custom_minimum_size=Vector2(side,side)
	mark.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	mark.mouse_filter=Control.MOUSE_FILTER_IGNORE
	mark.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mark.texture=verdict_texture(correct)
	return mark

static func add_customer_feedback(bubble: PanelContainer,feedback_parent: VBoxContainer) -> void:
	# A separate feedback chip below the request tab, above the speech text.
	var badge:=PanelContainer.new()
	badge.name="CustomerAnswerBadge"
	badge.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
	feedback_parent.add_child(badge)
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",7)
	badge.add_child(row)
	row.add_child(verdict_icon(true,20))
	var caption:=inline_label("",14,true)
	caption.name="CustomerAnswerLabel"
	caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	caption.add_theme_color_override("font_color",Color.WHITE)
	row.add_child(caption)
	badge.hide()
	# Keep the title frame and feedback frame independent.
	bubble.set_meta("feedback_badge",badge)
	bubble.set_meta("answer_state","neutral")
	bubble.set_meta("tint_strength",0.0)

static func set_customer_feedback(bubble: PanelContainer,state: String,animate: bool=true) -> void:
	if not is_instance_valid(bubble):return
	var badge:=bubble.get_meta("feedback_badge",null) as PanelContainer
	if not is_instance_valid(badge):return
	var changed: bool=str(bubble.get_meta("answer_state","neutral"))!=state
	bubble.set_meta("answer_state",state)
	bubble.set_meta("tint_strength",0.0 if state=="neutral" else FEEDBACK_TINT)
	var surface:=conversation_style(state)
	bubble.set_meta("gloss_kind","")
	bubble.add_theme_stylebox_override("panel",surface)
	if state=="neutral":Gloss.bind_panel(bubble,"speech",surface)
	if bubble.has_meta("request_label"):
		var request: Label=bubble.get_meta("request_label")
		request.get_parent().add_theme_constant_override("separation",9 if state=="neutral" else 4)
		if state=="neutral":style_dialogue_label(request,Progress.get_language())
		else:
			request.add_theme_font_size_override("font_size",15)
			request.add_theme_constant_override("line_spacing",1)
	# Keep the audio meter on the status line, freeing space for the spoken text.
	var voice:=bubble.find_child("ConversationSpeakingRow",true,false) as HBoxContainer
	if voice:
		var row:=badge.get_child(0)
		if state!="neutral" and voice.get_parent()!=row:
			voice.set_meta("dialogue_parent",voice.get_parent())
			voice.reparent(row,false)
		elif state=="neutral" and voice.get_parent()==row:
			voice.reparent(voice.get_meta("dialogue_parent"),false)
			voice.remove_meta("dialogue_parent")
	badge.visible=state!="neutral"
	if not badge.visible:return
	var accent:=Color("006848") if state=="correct" else Color("a82432")
	var style:=box(Color("e7f6ee") if state=="correct" else Color("fff0f2"),Color("a5d9be") if state=="correct" else Color("e9b7c0"),10,4)
	style.content_margin_left=9
	style.content_margin_right=9
	style.shadow_size=0
	badge.add_theme_stylebox_override("panel",style)
	var verdict_label:=badge.find_child("CustomerAnswerLabel",true,false) as Label
	verdict_label.text=text("Correct" if state=="correct" else "Incorrect")
	verdict_label.add_theme_color_override("font_color",accent)
	var verdict_icon:=badge.find_child("AnswerVerdictIcon",true,false) as TextureRect
	verdict_icon.texture=verdict_texture(state=="correct")
	if changed and animate:
		badge.scale=Vector2(0.94,0.94)
		badge.modulate.a=0.3
		var pop:=badge.create_tween().set_parallel()
		pop.tween_property(badge,"scale",Vector2.ONE,0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		pop.tween_property(badge,"modulate:a",1.0,0.18)

# Stages 1 and 4 grade a batch of answers, without a narrated verdict.
static func review_summary(parent: VBoxContainer,correct: bool,message: Label) -> void:
	var panel:=PanelContainer.new()
	panel.name="ReviewSummary"
	parent.add_child(panel)
	var stack:=VBoxContainer.new()
	stack.add_theme_constant_override("separation",5)
	panel.add_child(stack)
	add_customer_feedback(panel,stack)
	set_customer_feedback(panel,"correct" if correct else "incorrect",false)
	var divider:=ColorRect.new()
	divider.custom_minimum_size.y=1
	divider.color=verdict_rule(correct)
	stack.add_child(divider)
	style_verdict_text(message,correct)
	stack.add_child(message)

static func go_home(owner: Node) -> void:
	if not is_instance_valid(owner):return
	if owner.has_method("_save_session"):owner.call("_save_session")
	if owner.has_method("_stop_voice"):owner.call("_stop_voice")
	Progress.show_home_on_open=true
	Progress.show_levels_on_open=false
	owner.get_tree().paused=false
	owner.get_tree().change_scene_to_file("res://GameMenu.tscn")

static func inline_label(value: String, size: int = 14, bold: bool = false) -> Label:
	var result := label(value,size,bold)
	result.autowrap_mode = TextServer.AUTOWRAP_OFF
	return result

static func icon(kind: String,logical_size: int=32) -> Texture2D:
	var shapes := {
		"star":'<path d="M12 2l3 6.5 7 1-5 5 .9 7-5.9-3.5L6 21.5l1-7-5-5 7-1z" fill="#ffffff"/>',
		"cabinet":'<path d="M3 4h18v17H3zM2 2h20v3H2zM3 11h18M12 11v10M7 8h3M7 15v3M16 15v3"/>',
		"chevron_down":'<path d="M6 9l6 6 6-6"/>',
		"globe":'<circle cx="12" cy="12" r="10"/><ellipse cx="12" cy="12" rx="4.5" ry="10"/><path d="M2 12h20M4 6h16M4 18h16"/>',
		"home":'<path d="M2 11L12 3l10 8M5 9v12h5v-7h4v7h5V9"/>',
		"close":'<path d="M6 6l12 12M18 6L6 18"/>',
		"planqa":'<path d="M3 3h14v12H3zM6 6h8v6H6zM8 8h3v2M12 11h9v8h-5l-4 3z"/>',
		"lock":'<rect x="5" y="10" width="14" height="11" rx="2"/><path d="M8 10V7a4 4 0 0 1 8 0v3M12 14v3"/>',
		"check":'<path d="M4 12l5 5L21 5" stroke-width="3.2"/>',
		"menu":'<path d="M4.5 6h15M4.5 12h15M4.5 18h15" stroke-width="2.625"/>',
		"play":'<path d="M8 4l13 8L8 20z" fill="currentColor" stroke="none"/>',
		"layers":'<path d="M12 3l10 6-10 6L2 9zM2 13l10 6 10-6M2 17l10 6 10-6"/>',
		"help":'<circle cx="12" cy="12" r="10"/><path d="M9 8a3 3 0 1 1 4 3c-1 1-1 2-1 3M12 17v1"/>',
		"gear":'<path d="M9.5 2h5l.6 3 1.4.8 2.9-1 2.5 4.3-2.3 2v1.8l2.3 2-2.5 4.3-2.9-1-1.4.8-.6 3h-5l-.6-3-1.4-.8-2.9 1L1.6 15l2.3-2v-1.8l-2.3-2 2.5-4.3 2.9 1 1.4-.8z"/><circle cx="12" cy="12" r="3.4"/>',
		"plan":'<path d="M3 3h18v18H3zM7 3v7h6v11M13 10h8M3 15h4"/>',
		"pencil":'<path d="M4 20l4.2-1 11-11-3.2-3.2-11 11L4 20zM13.8 7l3.2 3.2M5 16l3 3"/>',
		"chat":'<path d="M12 2C6.5 2 2 5.5 2 10c0 2.3 1.2 4.4 3.2 5.9L4 21l5.2-2.4c.9.2 1.8.4 2.8.4 5.5 0 10-4 10-9S17.5 2 12 2z"/><circle cx="7" cy="10" r=".8" fill="#ffffff"/><circle cx="12" cy="10" r=".8" fill="#ffffff"/><circle cx="17" cy="10" r=".8" fill="#ffffff"/>',
		"cube":'<path d="M12 2l10 6v10l-10 6-10-6V8zM2 8l10 6 10-6M12 14v10"/>',
		"undo":'<path d="M9 4L3 10l6 6M3 10h11a6 6 0 0 1 0 12"/>',
		"redo":'<path d="M15 4l6 6-6 6M21 10H10a6 6 0 0 0 0 12"/>',
		"trash":'<path d="M3 6h18M9 6V3h6v3M5 6l1 16h12l1-16M9 10v8M15 10v8"/>',
		"zoom":'<circle cx="10" cy="10" r="7"/><path d="M15 15l7 7M6 10h8M10 6v8"/>',
		"zoomout":'<circle cx="10" cy="10" r="7"/><path d="M15 15l7 7M6 10h8"/>',
		"clock":'<circle cx="12" cy="12" r="10"/><path d="M12 5v7l4 3"/>'
	}
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24"><g fill="none" stroke="#ffffff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">'+str(shapes.get(kind,shapes["layers"])).replace("currentColor","#ffffff")+'</g></svg>'
	if logical_size!=32:return Gloss.icon(svg.replace('width="32" height="32"','width="%d" height="%d"'%[logical_size,logical_size]))
	return Gloss.icon(svg)

static func _refresh_primary(button: Button) -> void:
	if not bool(button.get_meta("uses_primary_gloss",false)): return
	var height := maxi(38,roundi(button.size.y))
	if not _pill_textures.has(height):
		var radius := float(height)/2
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="320" height="%d"><defs><linearGradient id="a" x2="0" y2="1"><stop stop-color="#00bfff"/><stop offset=".45" stop-color="#009fd6"/><stop offset="1" stop-color="#006fa8"/></linearGradient></defs><rect x="1" y="1" width="318" height="%d" rx="%s" fill="url(#a)" stroke="#e6ffff" stroke-width="1.5"/></svg>'%[height,height-2,str(radius-1)]
		_pill_textures[height] = Gloss.vector(svg, 2.0)
	for state in ["normal","hover","pressed"]:
		var box := StyleBoxTexture.new()
		box.texture = _pill_textures[height]
		box.texture_margin_left = float(height)/2+2
		box.texture_margin_right = float(height)/2+2
		box.content_margin_left = 14
		box.content_margin_right = 14
		box.content_margin_top = 4
		box.content_margin_bottom = 4
		box.modulate_color = Color("e0f5ff") if state=="hover" else (Color("a6d8ef") if state=="pressed" else Color.WHITE)
		button.add_theme_stylebox_override(state,box)
	var sheen:=button.get_node_or_null("ButtonSheen") as ColorRect
	if sheen==null:
		sheen=ColorRect.new()
		sheen.name="ButtonSheen"
		sheen.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var material:=ShaderMaterial.new()
		material.shader=preload("res://UIAssets/button-sheen.gdshader")
		sheen.material=material
		button.add_child(sheen)
		sheen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	(sheen.material as ShaderMaterial).set_shader_parameter("extent",Vector2(maxf(button.size.x,100),height))

static func ribbon(value: String, size: int = 15) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxTexture.new()
	style.texture=preload("res://UIAssets/ribbon.svg")
	style.texture_margin_left=30
	style.texture_margin_right=30
	style.content_margin_left=23
	style.content_margin_right=23
	style.content_margin_top=2 if size<=13 else 4
	style.content_margin_bottom=2 if size<=13 else 4
	panel.add_theme_stylebox_override("panel",style)
	var caption := label(value,size,true,INK)
	caption.autowrap_mode=TextServer.AUTOWRAP_OFF
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(caption)
	return panel

static func _language_radio_icon(selected: bool) -> Texture2D:
	var fill:="#008bc4" if selected else "#ffffff"
	var svg:='<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 20 20"><circle cx="10" cy="10" r="7" fill="#ffffff" stroke="#67c8ec" stroke-width="1.8"/><circle cx="10" cy="10" r="3.5" fill="'+fill+'"/></svg>'
	return Gloss.icon(svg)

static func style_language_popup(popup: PopupMenu) -> void:
	# PopupMenu is a Window: it does not inherit the surrounding Control's local theme.
	# Style the popup directly so it stays light in the game and in Settings.
	var panel:=box(Color("edf9ff"),EDGE,13,8)
	panel.content_margin_left=10
	panel.content_margin_right=10
	panel.content_margin_top=8
	panel.content_margin_bottom=8
	panel.shadow_size=5
	panel.shadow_color=Color(0.02,0.22,0.27,0.16)
	popup.add_theme_stylebox_override("panel",panel)
	var hover:=box(Color("d5f1ff"),Color.TRANSPARENT,9,4)
	hover.set_border_width_all(0)
	hover.shadow_size=0
	popup.add_theme_stylebox_override("hover",hover)
	popup.add_theme_font_override("font",language_menu_font())
	popup.add_theme_font_size_override("font_size",15)
	popup.add_theme_color_override("font_color",INK)
	popup.add_theme_color_override("font_hover_color",Color("00658f"))
	popup.add_theme_color_override("font_disabled_color",MUTED)
	popup.add_theme_color_override("font_outline_color",Color.TRANSPARENT)
	popup.add_theme_constant_override("v_separation",10)
	popup.add_theme_constant_override("h_separation",9)
	popup.add_theme_constant_override("item_start_padding",6)
	popup.add_theme_constant_override("item_end_padding",6)
	popup.add_theme_icon_override("radio_checked",_language_radio_icon(true))
	popup.add_theme_icon_override("radio_unchecked",_language_radio_icon(false))
	popup.min_size=Vector2i(220,0)

static func language_switcher(action: Callable, size: int = 12) -> HBoxContainer:
	var row := HBoxContainer.new()
	var picker:=MenuButton.new()
	picker.name="LanguageMenu"
	picker.flat=false
	picker.set_meta("locale_ignore",true)
	picker.custom_minimum_size=Vector2(138,36)
	picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	picker.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	picker.icon=icon("globe")
	style_button(picker,false,size)
	for state in ["icon_normal_color","icon_hover_color","icon_pressed_color"]:picker.add_theme_color_override(state,TEAL)
	row.add_child(picker)
	var chevron:=TextureRect.new()
	chevron.name="LanguageChevron"
	chevron.texture=icon("chevron_down")
	chevron.modulate=MUTED
	chevron.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	chevron.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	chevron.mouse_filter=Control.MOUSE_FILTER_IGNORE
	picker.add_child(chevron)
	chevron.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	chevron.offset_left=-23
	chevron.offset_right=-11
	chevron.offset_top=-6
	chevron.offset_bottom=6
	var popup:=picker.get_popup()
	popup.set_meta("locale_ignore",true)
	style_language_popup(popup)
	popup.add_radio_check_item("日本語  ·  Japanese",0)
	popup.add_radio_check_item("မြန်မာ  ·  Myanmar",1)
	popup.add_radio_check_item("English",2)
	popup.id_pressed.connect(func(id: int):
		action.call(["jp","mm","en"][id])
		if is_instance_valid(row):update_language_switcher(row,Progress.get_language())
	)
	update_language_switcher(row,Progress.get_language())
	preload("res://AquaStyle.gd").button(picker)
	return row

static func update_language_switcher(row: Control, language: String) -> void:
	var picker:=row.find_child("LanguageMenu",true,false) as MenuButton
	if picker==null:return
	picker.text=str({"jp":"日本語","mm":"မြန်မာ","en":"English"}.get(language,"English"))
	picker.tooltip_text=text("Language")
	picker.language=language_code(picker.text)
	picker.add_theme_font_override("font",font_for_text(picker.text,true))
	# The popup always shows all three languages, regardless of selection.
	picker.get_popup().add_theme_font_override("font",language_menu_font())
	for i in range(3):picker.get_popup().set_item_checked(i,["jp","mm","en"][i]==language)

static func reference_action(button: Button) -> void:
	Gloss.disable_button(button)
	for state in ["normal","hover","pressed","disabled"]:
		var surface:=box(INPUT.lightened(0.03) if state=="hover" else INPUT,EDGE,8,6)
		surface.shadow_size=0
		button.add_theme_stylebox_override(state,surface)
	button.add_theme_stylebox_override("focus",StyleBoxEmpty.new())

static func retry_badge(stage:int, preview:int=-1) -> Label:
	var count:=preview if preview>=0 else Progress.retry_count(stage)
	var badge:=label(Progress.retry_text(stage,count),14,true,Color("914500"))
	badge.name="FailedCheckCount"
	badge.set_meta("locale_ignore",true)
	badge.visible=count>0
	badge.autowrap_mode=TextServer.AUTOWRAP_OFF
	badge.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var bg:=box(Color("fff4e0"),Color("f6ce8d"),14,3)
	bg.shadow_size=0
	bg.content_margin_left=12
	bg.content_margin_right=12
	badge.add_theme_stylebox_override("normal",bg)
	return badge

static func refresh_retry_badge(root:Control,stage:int) -> void:
	var badge:=root.find_child("FailedCheckCount",true,false) as Label
	if badge:
		badge.text=Progress.retry_text(stage)
		badge.visible=Progress.retry_count(stage)>0
