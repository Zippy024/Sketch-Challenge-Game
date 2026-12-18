extends Control
signal action_requested(action: String)
signal stage_requested(stage: int)
const Progress = preload("res://GameProgress.gd")
const UI = preload("res://KitchenUI.gd")
const Rating = preload("res://StageRating.gd")
const Decor = preload("res://MenuAssets/MissionDecor.gd")
const Look=preload("res://CrystalAquaStyle.gd")
var levels: bool = false
var paused_game: bool = false
var selected_stage: int = 1
var _design: Control
var _logo: TextureRect
var _level_fonts: Dictionary = {}
const Welcome = preload("res://MenuWelcomeStyle.gd")
const WELCOME_SCALE := 0.85
const WELCOME_LANGUAGE_SIZE := Vector2(152, 39)
const WELCOME_CORNER_INSET := 27.0
const WELCOME_CORNER_CENTER_Y := 44.0

func _ready() -> void:
	add_to_group("classic_menu_surface")
	name = "LevelSelectionScreen" if levels else "KitchenHomeScreen"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	selected_stage = Progress.next_stage()
	_build()
	resized.connect(_fit)

func _box(fill: Color, edge: Color, radius: int = 24, glow: int = 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=edge
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(8)
	style.shadow_color=Color(0.0,0.8,0.95,0.24) if glow>0 else Color(0,0.05,0.09,0.25)
	style.shadow_size=glow if glow>0 else 6
	style.shadow_offset=Vector2(0,3)
	return style

func _put(parent: Control, child: Control, rect: Rect2) -> void:
	parent.add_child(child)
	child.position=rect.position
	child.size=rect.size

func _label(parent: Control, message: String, rect: Rect2, font_size: int, color: Color = Color.WHITE, center: bool = true) -> Label:
	var label := Label.new()
	_put(parent,label,rect)
	label.text=LocaleManager.text(message)
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",color)
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return label

func _button(message: String, primary: bool = false, font_size: int = 20) -> Button:
	return UI.button(message,Callable(),primary,110,font_size)

func _back_button(message: String, action: String) -> Button:
	var button := _button(message,false,15)
	button.icon=preload("res://MenuAssets/BackArrow.svg")
	button.add_theme_color_override("icon_normal_color",Color("071633"))
	button.add_theme_color_override("icon_hover_color",Color("008fe8"))
	button.add_theme_constant_override("h_separation",8)
	button.pressed.connect(func() -> void:action_requested.emit(action))
	return button

func _build() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	theme=UI.make_theme()
	var art:=TextureRect.new()
	art.name="RealKitchenIntroBackground"
	art.texture=Welcome.BACKGROUND
	art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if levels:
		var soft := ShaderMaterial.new()
		soft.shader = Shader.new()
		soft.shader.code = """
shader_type canvas_item;
void fragment(){
	vec2 d=TEXTURE_PIXEL_SIZE*2.0;
	vec4 c=texture(TEXTURE,UV)*4.0;
	c+=2.0*(texture(TEXTURE,UV+vec2(d.x,0.))+texture(TEXTURE,UV-vec2(d.x,0.))
		+texture(TEXTURE,UV+vec2(0.,d.y))+texture(TEXTURE,UV-vec2(0.,d.y)));
	c+=texture(TEXTURE,UV+d)+texture(TEXTURE,UV-d)+texture(TEXTURE,UV+vec2(d.x,-d.y))+texture(TEXTURE,UV+vec2(-d.x,d.y));
	COLOR=mix(c/16.0,vec4(1.,.96,.88,1.),.12);
}"""
		art.material=soft
	_design=Control.new()
	_design.size=Vector2(1440,810)
	add_child(_design)
	if levels:_build_levels()
	else:_build_home()
	_fit()

func _add_logo(rect: Rect2) -> void:
	_logo=TextureRect.new()
	_logo.texture=UI.brand_logo()
	_logo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_put(_design,_logo,rect)
	_logo.name="MenuLogo"
	_logo.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _top_controls() -> void:
	var language := UI.language_switcher(func(lang: String):
		Progress.set_language(lang)
		_build()
	,13)
	_put(_design,language,Rect2(1216,22,180,40))


func _welcome_copy(english: String, myanmar: String, japanese: String) -> String:
	match Progress.get_language():
		"mm":return myanmar
		"jp":return japanese
	return english

func _welcome_shape(name: String, rect: Rect2, svg: String) -> void:
	var image := Image.new()
	if image.load_svg_from_buffer(svg.to_utf8_buffer(),3.0) != OK:
		return
	var artwork := TextureRect.new()
	artwork.name=name
	artwork.texture=_welcome_texture(image)
	artwork.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	artwork.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode=TextureRect.STRETCH_SCALE
	artwork.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_put(_design,artwork,rect)

# Filter the supersampled curves at the scale at which they are drawn.
func _welcome_texture(image: Image) -> ImageTexture:
	image.fix_alpha_edges()
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

func _welcome_content(button: Button, kind: String, ink: Color, icon_size: int, gap: int=8) -> void:
	Look.center_content(button,_welcome_texture(UI.icon(kind,96).get_image()),ink)
	var row:=button.get_node("CenteredButtonContent") as HBoxContainer
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",gap)
	row.offset_top=0
	row.offset_bottom=0
	var icon:=row.get_node("ActionIcon") as TextureRect
	icon.custom_minimum_size=Vector2.ONE*icon_size
	icon.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	icon.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	icon.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var caption:=row.get_node("ActionCaption") as Label
	var metrics:=UI.font_for_text(button.text,true).duplicate() as FontVariation
	metrics.spacing_glyph=0
	caption.add_theme_font_override("font",metrics)
	var available := maxf(1.0,button.size.x-icon_size-gap-24.0)
	var fitted := UI.fitted_caption_size(button.text,metrics,button.get_theme_font_size("font_size"),available,14)
	caption.add_theme_font_size_override("font_size",fitted)
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	caption.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	caption.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	caption.visible=not button.text.is_empty()
	caption.mouse_filter=Control.MOUSE_FILTER_IGNORE

func _welcome_button(title: String, icon_key: String, rect: Rect2, primary: bool, callback: Callable) -> Button:
	var button:=Button.new()
	button.name=title.replace(" ","") if not title.is_empty() else "IconButton"
	button.text=title
	button.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	button.language=UI.language_code(title)
	button.add_theme_font_override("font",UI.font_for_text(title,true))
	button.add_theme_font_size_override("font_size",(39 if primary else 31) if Progress.get_language()!="mm" else (29 if primary else 24))
	button.pressed.connect(callback)
	Welcome.button(button,primary,rect.size.y,false,Color("004de0"))
	_put(_design,button,rect)
	_welcome_content(button,icon_key,Color.WHITE if primary else Color("08235a"),34 if primary else 30,10)
	# The visible label is drawn by the centered content. Its native duplicate
	# still provides the accessible name but should not inflate the button.
	var fit_button := func():
		button.add_theme_font_size_override("font_size", 1)
		button.size = rect.size
		var row := button.get_node("CenteredButtonContent") as HBoxContainer
		var half_height := row.get_combined_minimum_size().y * 0.5
		row.anchor_top = 0.5
		row.anchor_bottom = 0.5
		row.offset_top = -half_height
		row.offset_bottom = half_height
	fit_button.call_deferred()
	return button

func _welcome_bottom_action(name: String, title: String, icon_name: String, rect: Rect2, action: String) -> Button:
	var button:=_welcome_button(title,icon_name,rect,false,func():action_requested.emit(action))
	button.name=name
	button.add_theme_font_size_override("font_size",20 if Progress.get_language()!="mm" else 16)
	_welcome_content(button,icon_name,Color("08235a"),27,7)
	button.size=rect.size
	return button

func _build_home() -> void:
	# Match the mockup's asymmetric frame while keeping the controls live.
	var hero:=Control.new()
	hero.name="HomeHeroPanel"
	hero.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var frame:=Rect2(406,43,628,708)
	_put(_design,hero,frame)
	Welcome.lift(_design,Rect2(414,114,612,629),50,16)
	_welcome_shape("DreamGlassPanel",frame,Welcome.blueprint(771))
	_add_logo(Rect2(607,-6,226,226))
	_logo.texture=Welcome.BADGE
	var welcome:=Look.label(_design,_welcome_copy("Welcome!","ကြိုဆိုပါတယ်!","ようこそ！"),Rect2(430,229,580,83),43 if Progress.get_language()=="mm" else 72,true,Color("08235a"))
	welcome.name="HomeWelcomeTitle"
	Look.label(_design,_welcome_copy("Learn kitchen design as you play.","မီးဖိုချောင် ဒီဇိုင်းကို ကစားရင်း လေ့လာလိုက်ပါ","遊びながらキッチンの設計を学ぼう。"),Rect2(417,322,606,37),21 if Progress.get_language()=="mm" else 25,true,Color("08235a"))
	Welcome.lift(_design,Rect2(454,372,532,75),37,6)
	var start:=_welcome_button(_welcome_copy("Start Game","ဂိမ်းစတင်မည်","ゲーム開始"),"play",Rect2(452,370,536,76),true,func():action_requested.emit("new_game"))
	start.name="StartGame"
	start.tooltip_text=UI.text("Start Game")
	var resume:=_welcome_button(_welcome_copy("Continue Game","ဆက်ကစားမည်","続きから"),"layers",Rect2(452,462,536,67),false,func():action_requested.emit("continue"))
	resume.name="ContinueGame"
	resume.disabled=not paused_game and not Progress.has_session()
	resume.tooltip_text=UI.text("Resume your saved game") if not resume.disabled else UI.text("Start a game first")
	_welcome_content(resume,"layers",UI.MUTED if resume.disabled else Color("08235a"),32,10)
	var progress_surface:=Panel.new()
	progress_surface.name="HomeProgressSurface"
	progress_surface.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var score_skin:=UI.box(Color("fff6e9"),Color("fff6e9"),28,0)
	score_skin.set_border_width_all(2)
	score_skin.shadow_size=1
	progress_surface.add_theme_stylebox_override("panel",score_skin)
	_put(_design,progress_surface,Rect2(434,553,572,49))
	var progress:=preload("res://HomeProgress.gd").new()
	_put(_design,progress,Rect2(434,553,572,49))
	_welcome_bottom_action("SelectLevel",_welcome_copy("Select Level","အဆင့်ရွေးမည်","ステージ選択"),"layers",Rect2(452,630,258,49),"levels")
	_welcome_bottom_action("HomeProgressButton",_welcome_copy("Progress","တိုးတက်မှု","進捗"),"star",Rect2(730,630,258,49),"progress")
	var back:=_welcome_button(UI.text("Language"),"globe",Rect2(Vector2.ZERO,WELCOME_LANGUAGE_SIZE),false,func():action_requested.emit("language"))
	back.name="BackToLanguage"
	back.add_theme_font_size_override("font_size",15 if Progress.get_language()!="mm" else 13)
	_welcome_content(back,"globe",Color("08235a"),19,6)
	back.size=WELCOME_LANGUAGE_SIZE
	var language_row:=back.get_node("CenteredButtonContent") as HBoxContainer
	var arrow:=TextureRect.new()
	arrow.name="LanguageChevron"
	arrow.texture=_welcome_texture(UI.icon("chevron_down",96).get_image())
	arrow.modulate=Color("08235a")
	arrow.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	arrow.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	arrow.custom_minimum_size=Vector2(11,11)
	arrow.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	arrow.mouse_filter=Control.MOUSE_FILTER_IGNORE
	language_row.add_child(arrow)
	if paused_game:
		var back_to_game:=_welcome_button(UI.text("Back to Game"),"undo",Rect2(597,762,246,42),false,func():action_requested.emit("back"))
		back_to_game.name="ResumeGame"
		back_to_game.add_theme_font_size_override("font_size",16)
		_welcome_content(back_to_game,"undo",Color("071633"),20,7)

func _build_levels() -> void:
	_welcome_shape("LevelWave",Rect2(0,0,1440,116),"""<svg xmlns="http://www.w3.org/2000/svg" width="1440" height="116">
	<defs>
	<linearGradient id="ivory" x2="0" y2="1"><stop stop-color="#ffffff"/><stop offset="1" stop-color="#fff4e6"/></linearGradient>
	<path id="edge" d="M-4 84C154 29 208 110 398 84S698 130 932 98S1200 123 1444 65"/>
	</defs>
	<path fill="url(#ivory)" d="M-4 84C154 29 208 110 398 84S698 130 932 98S1200 123 1444 65V-4H-4Z"/>
	<use href="#edge" stroke="#a3d9ff" stroke-width="7" fill="none" transform="translate(0 3)"/>
	<use href="#edge" stroke="#0756df" stroke-width="4" fill="none"/>
	<g fill="none" stroke="#91baff" stroke-width="1.2">
	<path d="M294 72V47H440V72M294 51H440M311 46V18H437V46M314 20H434V43H314ZM354 20V43M395 20V43M310 51V72M403 51V72M362 51V72M323 47V40Q323 35 331 35V40M368 56H397V70H368ZM368 59H397M281 72H453"/>
	<path d="M1010 74V42H1142V74M1010 46H1142M1029 46V74M1120 46V74M1053 46V74M1095 46V74M1058 53H1090V71H1058ZM1058 57H1090M1064 8H1085V23L1108 31H1040L1064 23ZM1040 31V34H1108V31M1055 40H1093M1002 74H1150"/>
	</g></svg>""")
	_add_logo(Rect2(105,1,115,115))
	_logo.texture=Welcome.BADGE
	_top_controls()
	var heading:=_level_label(_design,_welcome_copy("Select a Level","ကစားမည့်အဆင့်ကို ရွေးချယ်ပါ","ステージを選択"),Rect2(342,8,756,78),31 if Progress.get_language()=="mm" else 38,Welcome.INK,true,true)
	heading.set_meta("locale_ignore",true)
	_build_level_journey()
	var board:=Panel.new()
	board.name="MissionBoard"
	board.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var board_style:=UI.box(Color("fff1df",0.96),Color("fffcf5"),28,0)
	board_style.shadow_size=12
	board.add_theme_stylebox_override("panel",board_style)
	_put(_design,board,Rect2(46,182,1348,546))
	for n in Progress.STAGE_IDS:
		var column: int=Progress.STAGE_IDS.find(n)%5
		var row:=floori(float(Progress.STAGE_IDS.find(n))/5.0)
		if column<4 and Progress.STAGE_IDS.find(n)+1<Progress.STAGE_IDS.size():
			var dots:=Decor.new()
			dots.kind=Decor.Kind.LINK
			_put(_design,dots,Rect2(323+column*260,316+row*264,14,4))
		_card(n,Rect2(78+column*260,198+row*264,244,248))
	var back:=_back_button("Back to Game" if paused_game else "Go to Main Menu","back")
	back.name="BackFromLevels"
	Welcome.button(back,false,42)
	for state in ["normal","hover","pressed","disabled","focus"]:
		var inset:=back.get_theme_stylebox(state).duplicate() as StyleBox
		inset.content_margin_left=18
		inset.content_margin_right=18
		back.add_theme_stylebox_override(state,inset)
	back.clip_text=true
	_put(_design,back,Rect2(54,754,248,42))
	if paused_game:
		var home:=_button("Go to Main Menu",false,15)
		home.name="LevelsMainMenu"
		home.clip_text=true
		home.icon=UI.icon("home")
		home.add_theme_color_override("icon_normal_color",Color("071633"))
		home.add_theme_color_override("icon_hover_color",Color("0754dc"))
		home.pressed.connect(func():action_requested.emit("home"))
		_put(_design,home,Rect2(1148,754,238,42))

func _build_level_journey() -> void:
	var strip:=Panel.new()
	strip.name="LevelJourneyProgress"
	strip.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var surface:=UI.box(Color("fff7eb",0.98),Color("ecd7be"),24,0)
	surface.shadow_size=5
	strip.add_theme_stylebox_override("panel",surface)
	_put(_design,strip,Rect2(220,120,1000,54))
	var ribbon:=Control.new()
	ribbon.name="LevelJourneyRibbon"
	ribbon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_put(strip,ribbon,Rect2(14,10,174,34))
	var ribbon_art:=TextureRect.new()
	ribbon_art.texture=preload("res://UIAssets/ribbon.svg")
	ribbon_art.modulate=Color(1,0.59,1.45)
	ribbon_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	ribbon_art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_put(ribbon,ribbon_art,Rect2(0,0,174,34))
	_level_label(ribbon,"Your journey",Rect2(22,-3,130,34),13,Color.WHITE,true,true)
	var track:=Decor.new()
	track.kind=Decor.Kind.JOURNEY
	track.current_stage=Progress.available_stage_ids().find(Progress.next_stage())+1
	for stage in Progress.available_stage_ids():track.completed.append(Progress.is_completed(stage))
	_put(strip,track,Rect2(210,10,470,34))
	var caption:=_level_label(strip,{"en":"%d / %d complete","mm":"%d / %d ပြီးဆုံး","jp":"%d / %d クリア"}.get(Progress.get_language(),"%d / %d complete")%[Progress.completed_count(),Progress.available_stage_ids().size()],Rect2(704,8,164,38),13,Color("071633"),true,true)
	caption.name="LevelJourneyCompleted"
	caption.set_meta("completed",Progress.completed_count())
	var total: int=0
	for stage in Progress.available_stage_ids():total+=int(Rating.best(stage).get("stars",0))
	var gold:=Decor.new()
	gold.kind=Decor.Kind.TOTAL_STAR
	_put(strip,gold,Rect2(877,13,24,26))
	var score:=_level_label(strip,"",Rect2(903,8,82,38),15,Color("071633"),true,true)
	score.name="LevelJourneyBestStars"
	score.set_meta("locale_ignore",true)
	score.set_meta("stars",total)
	score.text="%d / %d"%[total,Rating.TARGET_SECONDS.size()*3]

func _level_font(bold: bool = false) -> FontVariation:
	return UI.font(bold)


func _level_label(parent: Control, message: String, rect: Rect2, font_size: int, color: Color = Color.WHITE, center: bool = true, bold: bool = false) -> Label:
	var label := _label(parent,message,rect,font_size,color,center)
	label.language=UI.language_code(label.text)
	label.add_theme_font_override("font",UI.font_for_text(label.text,bold))
	label.size = rect.size
	return label


func _thumbnail(stage: int) -> Texture2D:
	if stage in [1,5]:return preload("res://Refrence image.png")
	if stage==7:return load("res://Stage7/Assets/lesson-06.png")
	var atlas:=preload("res://MenuAssets/mission-thumbnails.webp")
	var index: int=clampi(stage-2,0,7) if stage<10 else 1
	var tile:=AtlasTexture.new()
	tile.atlas=atlas
	tile.region=Rect2(Vector2(index%4,floori(float(index)/4.0))*Vector2(atlas.get_width()/4.0,atlas.get_height()/2.0),Vector2(atlas.get_width()/4.0,atlas.get_height()/2.0))
	tile.filter_clip=true
	return tile

func _level_card_style(fill: Color, edge: Color, selected: bool=false) -> StyleBoxFlat:
	var surface:=UI.box(fill,edge,19,0)
	surface.set_border_width_all(2)
	surface.shadow_color=Color(0.24,0.12,0.05,0.25)
	surface.shadow_size=8 if selected else 5
	surface.shadow_offset=Vector2(0,4)
	return surface

func _motion_allowed() -> bool:
	return not (OS.has_feature("web") and bool(JavaScriptBridge.eval("window.matchMedia('(prefers-reduced-motion: reduce)').matches",true)))

func _hover_card(card: Button, baseline: float, hovered: bool) -> void:
	if not is_instance_valid(card) or card.disabled:return
	var previous: Variant=card.get_meta("hover_tween") if card.has_meta("hover_tween") else null
	if previous is Tween and previous.is_valid():previous.kill()
	var target:=baseline-3.0 if hovered or card.has_focus() else baseline
	if _motion_allowed():
		var motion:=card.create_tween()
		card.set_meta("hover_tween",motion)
		motion.tween_property(card,"position:y",target,0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:card.position.y=target

func _card(stage: int, rect: Rect2) -> void:
	var available:=Progress.is_level_unlocked(stage)
	var selected:=available and stage==selected_stage
	var card:=Button.new()
	card.name="StageCard%02d"%stage
	card.set_meta("stage",stage)
	card.set_meta("selected",selected)
	card.disabled=not available
	card.text=""
	card.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if available else Control.CURSOR_ARROW
	card.add_theme_stylebox_override("normal",_level_card_style(Color("fff5e9"),Color("ecd7be"),selected))
	card.add_theme_stylebox_override("hover",_level_card_style(Color("ffffff"),Color("0754dc"),true))
	card.add_theme_stylebox_override("pressed",_level_card_style(Color("ffe8ca"),Color("0754dc"),true))
	card.add_theme_stylebox_override("disabled",_level_card_style(Color("f8ede1"),Color("abb5bf")))
	var focus:=UI.box(Color.TRANSPARENT,Color("0754dc"),19,0)
	focus.set_border_width_all(2)
	focus.shadow_size=0
	card.add_theme_stylebox_override("focus",focus)
	card.pressed.connect(func():
		selected_stage=stage
		StageWarmup.request(Progress.scene_for_stage(stage))
		_build()
	)
	card.mouse_entered.connect(_hover_card.bind(card,rect.position.y,true))
	card.mouse_exited.connect(_hover_card.bind(card,rect.position.y,false))
	card.focus_entered.connect(_hover_card.bind(card,rect.position.y,true))
	card.focus_exited.connect(_hover_card.bind(card,rect.position.y,false))
	_put(_design,card,rect)
	var inner:=Panel.new()
	inner.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var inner_style:=UI.box(Color.TRANSPARENT,Color("efe0ce"),15,0)
	inner_style.shadow_size=0
	inner.add_theme_stylebox_override("panel",inner_style)
	_put(card,inner,Rect2(4,4,236,240))
	if selected:
		var glow:=Panel.new()
		glow.name="SelectedStageGlow"
		glow.show_behind_parent=true
		glow.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var outline:=UI.box(Color.TRANSPARENT,Color("ffbc12"),23,0)
		outline.set_border_width_all(3)
		outline.shadow_color=Color(1,0.65,0.02,0.45)
		outline.shadow_size=10
		outline.shadow_offset=Vector2.ZERO
		glow.add_theme_stylebox_override("panel",outline)
		_put(card,glow,Rect2(-5,-5,254,258))
		var ring:=Panel.new()
		ring.name="SelectedStageOutline"
		ring.z_index=2
		ring.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var ring_style:=UI.box(Color.TRANSPARENT,Color("ffce24"),20,0)
		ring_style.set_border_width_all(4)
		ring_style.shadow_size=0
		ring.add_theme_stylebox_override("panel",ring_style)
		_put(card,ring,Rect2(-1,-1,246,250))
		var sparks:=Decor.new()
		sparks.kind=Decor.Kind.SPARKLES
		sparks.z_index=3
		_put(card,sparks,Rect2(-5,-5,254,258))
		if _motion_allowed():
			var pulse:=glow.create_tween().set_loops()
			pulse.tween_property(glow,"modulate:a",0.55,1.5).set_trans(Tween.TRANS_SINE)
			pulse.tween_property(glow,"modulate:a",1.0,1.5).set_trans(Tween.TRANS_SINE)
	var banner:=Panel.new()
	banner.name="StageCardHeader"
	banner.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var banner_style:=UI.box(Color("fffcf7",0.85),Color.TRANSPARENT,18,0)
	banner_style.corner_radius_bottom_left=0
	banner_style.corner_radius_bottom_right=0
	banner_style.shadow_size=0
	banner.add_theme_stylebox_override("panel",banner_style)
	_put(card,banner,Rect2(2,2,240,39))
	var number:=Decor.new()
	number.kind=Decor.Kind.NUMBER
	number.available=available
	if available:number.modulate=Color(1,0.62,1.42)
	_put(card,number,Rect2(1,1,57,42))
	var numeral:=_level_label(card,"",Rect2(2,2,43,33),20,Color.WHITE,true,true)
	numeral.set_meta("locale_ignore",true)
	numeral.text="%02d"%Progress.display_number(stage)
	var icon:=TextureRect.new()
	icon.name="StageSymbol"
	var symbol:=AtlasTexture.new()
	symbol.atlas=preload("res://MenuAssets/stage-symbols.svg")
	symbol.region=Rect2((stage-1)*32,0,32,32)
	icon.texture=symbol
	icon.modulate=Color("0754dc") if available else Color("638899")
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_put(card,icon,Rect2(62,10,24,24))
	var title:=_level_label(card,LocaleManager.text("Stage %02d")%Progress.display_number(stage),Rect2(88,7,146,29),15,Color("071633"),true,true)
	title.name="StageTitle"
	var image_frame:=Panel.new()
	image_frame.name="StageThumbnailFrame"
	image_frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	image_frame.clip_children=CanvasItem.CLIP_CHILDREN_AND_DRAW
	var image_style:=UI.box(Color("fffdf9"),Color("ddc9b4"),10,0)
	image_style.shadow_size=0
	image_frame.add_theme_stylebox_override("panel",image_style)
	_put(card,image_frame,Rect2(10,44,224,90))
	var image:=TextureRect.new()
	image.name="StageThumbnail"
	image.texture=_thumbnail(stage)
	image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED if stage==1 else TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_put(image_frame,image,Rect2(2,2,220,86))
	if not available:
		var wash:=ColorRect.new()
		wash.color=Color(1.0,0.96,0.9,0.30)
		wash.mouse_filter=Control.MOUSE_FILTER_IGNORE
		_put(image_frame,wash,Rect2(2,2,220,86))
	var caption: String=["Draw the layout","Plan Q&A","Kitchen Selection"][stage-1] if stage<=3 else ("Kitchen Parts" if stage==4 else (LocaleManager.text("Dishwasher & Kitchen Dimensions") if stage==5 else ({"en":"Layout Awareness","mm":"မီးဖိုချောင်ပုံစံများ လေ့လာမယ်","jp":"レイアウトを学ぼう"}.get(Progress.get_language(),"Layout Awareness") if stage==7 else "")))
	if stage==9:caption=preload("res://Levels/Level9/Consultation.gd").title(Progress.get_language())
	if stage==8:caption=LocaleManager.text("Door & Inch Basics")
	if stage==10:caption=LocaleManager.text("Kitchen Configuration & Equipment")
	# Measure the localized string, including Myanmar combining marks.
	caption=LocaleManager.text(caption)
	var myanmar:=Progress.get_language()=="mm"
	var face:=UI.font_for_text(caption,not myanmar)
	var caption_size:=UI.fitted_caption_size(caption,face,15 if myanmar else 14,224.0,10)
	var caption_view:=_level_label(card,caption,Rect2(7,137,230,31),caption_size,Color("071633"),true,not myanmar)
	caption_view.autowrap_mode=TextServer.AUTOWRAP_OFF
	caption_view.set_meta("locale_ignore",true)
	var align_caption:=func():
		caption_view.position.y=roundf(153.0-caption_view.size.y*0.5)
	caption_view.resized.connect(align_caption)
	align_caption.call()
	caption_view.name="StageCaption"
	if available:
		var stars:=Decor.new()
		stars.name="StageStars"
		stars.earned=int(Rating.best(stage).get("stars",0))
		stars.set_meta("stars",stars.earned)
		_put(card,stars,Rect2(54,170,136,18))
	elif not available:
		var medallion:=Panel.new()
		medallion.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var medal_style:=UI.box(Color("fffaf4"),Color("d9c7b5"),20,0)
		medal_style.shadow_size=3
		medallion.add_theme_stylebox_override("panel",medal_style)
		_put(card,medallion,Rect2(104,132,36,36))
		var lock:=TextureRect.new()
		lock.name="StageLock"
		lock.texture=preload("res://MenuAssets/level-lock.svg")
		lock.modulate=Color.WHITE
		lock.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		lock.mouse_filter=Control.MOUSE_FILTER_IGNORE
		_put(medallion,lock,Rect2(9,8,18,20))
	if selected:
		var tab:=Panel.new()
		tab.name="SelectedStageTag"
		tab.z_index=5
		tab.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var tab_style:=UI.box(Color("ffdf58"),Color("ffb710"),7,0)
		tab_style.shadow_size=2
		tab.add_theme_stylebox_override("panel",tab_style)
		_put(card,tab,Rect2(144,-10,99,22))
		tab.rotation=0.05
		_level_label(tab,"Selected",Rect2(3,0,93,22),10,Color("503609"),true,true)
		var play:=_button("Play",true,17)
		play.name="SelectedPlayButton"
		Welcome.button(play,true,42)
		play.pressed.connect(func():stage_requested.emit(stage))
		_put(card,play,Rect2(28,194,188,42))
		_welcome_content(play,"play",Color.WHITE,18,9)
		var row:=play.get_node("CenteredButtonContent") as HBoxContainer
		row.anchor_top=0.5
		row.anchor_bottom=0.5
		var half:=row.get_combined_minimum_size().y*0.5
		row.offset_top=-half
		row.offset_bottom=half
	else:
		var badge:=Panel.new()
		badge.name="StageStatusBadge"
		badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var badge_style:=UI.box(Color("fffcf7") if available else Color("fbf2e7"),Color("437ad1") if available else Color("cdbda9"),18,0)
		badge_style.shadow_size=2
		badge.add_theme_stylebox_override("panel",badge_style)
		_put(card,badge,Rect2(28,200,188,32))
		_level_label(badge,("Completed" if Progress.is_completed(stage) else "Ready") if available else ("Pass Stage 3" if stage==4 else "Coming soon"),Rect2(4,0,180,32),14 if Progress.get_language()=="en" else 12,Color("08235a"),true,true)

func _fit() -> void:
	if not is_instance_valid(_design):return
	var factor := minf(size.x/1440.0,size.y/810.0)
	var design_scale := factor if levels else factor * WELCOME_SCALE
	if not levels and size.y>size.x:
		design_scale=minf(size.x/740.0,size.y/960.0)
	_design.scale=Vector2.ONE*design_scale
	_design.position=((size-Vector2(1440,810)*design_scale)*0.5).round()
	if levels and factor>0.0:
		var wave:=_design.get_node_or_null("LevelWave") as TextureRect
		if wave:
			wave.position=-_design.position/design_scale
			wave.size=Vector2(size.x/design_scale,116-wave.position.y)
	if not levels and factor>0.0:
		# Corner buttons follow the actual viewport, not the centered card.
		var language_button:=_design.get_node_or_null("BackToLanguage") as Button
		if language_button:
			language_button.scale=Vector2.ONE/WELCOME_SCALE
			var corner:=Vector2(WELCOME_CORNER_INSET,WELCOME_CORNER_CENTER_Y-WELCOME_LANGUAGE_SIZE.y*0.5)*factor
			language_button.position=(corner-_design.position)/design_scale
