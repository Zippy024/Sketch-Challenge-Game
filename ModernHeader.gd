extends Control
const UI=preload("res://KitchenUI.gd")
const Look=preload("res://StagePickerStyle.gd")
const Welcome=preload("res://WelcomeStyle.gd")
const P=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
const REFERENCE_SIZE := Vector2(1172, 103)
const HEADER_ART_HEIGHT := 92.0
const HEADER_CENTER_Y := 27.0

var stage: int=1
var menu_action: Callable
var language_action: Callable # Kept for callers; the in-game language is display-only.
var retry_action: Callable
var design: Control
var frame: TextureRect
var _signature: String=""
var _stage_nodes: Array[Control]=[]
var _controls_ready: bool=false
var _fitting: bool=false
var _popup: Control
var _paused_audio: Array[AudioStreamPlayer]=[]

static func svg(source: String) -> Texture2D:
	return UI.Gloss.vector(source,3.0)

static func flag(language: String) -> Texture2D:
	var body='<rect width="30" height="20" fill="white"/><circle cx="15" cy="10" r="5.5" fill="#d92840"/>'
	if language=="mm":
		body='<path fill="#ffd432" d="M0 0H30V7H0Z"/><path fill="#34a753" d="M0 7H30V14H0Z"/><path fill="#e84742" d="M0 14H30V20H0Z"/><path fill="white" d="M15 3L17 8H23L18 12L20 18L15 14L10 18L12 12L7 8H13Z"/>'
	elif language=="en":
		body='<rect width="30" height="20" fill="white"/>'
		for stripe in range(0,13,2):body+='<rect y="%s" width="30" height="%s" fill="#b22234"/>'%[str(stripe*20.0/13),str(20.0/13)]
		body+='<rect width="12.5" height="10.8" fill="#3c3b6e"/>'
		for row in range(9):
			for column in range(6 if row%2==0 else 5):body+='<circle cx="%s" cy="%s" r=".28" fill="white"/>'%[str(1.1+column*2.0+(1.0 if row%2 else 0.0)),str(.7+row*1.15)]

	return svg('<svg xmlns="http://www.w3.org/2000/svg" width="30" height="20">'+body+'<rect x=".5" y=".5" width="29" height="19" fill="none" stroke="#6d9bbd" stroke-width=".7"/></svg>')

static func skin(kind: String,w: int,h: int) -> StyleBoxTexture:
	var result=StyleBoxTexture.new()
	result.texture=UI.Gloss.surface(kind,w,h)
	result.set_content_margin_all(3)
	return result

static func award_icon() -> Texture2D:
	return svg('<svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24"><circle cx="12" cy="12" r="10.4" fill="#ffd34c" stroke="#b77911" stroke-width="1.2"/><path d="M12 3L14.7 8.4L20.7 9.3L16.35 13.55L17.38 19.6L12 16.8L6.62 19.6L7.65 13.55L3.3 9.3L9.3 8.4Z" fill="#fff8df" stroke="#d79420" stroke-width=".8"/></svg>')

static func crown_icon() -> Texture2D:
	return svg('<svg xmlns="http://www.w3.org/2000/svg" width="48" height="38" viewBox="0 0 48 38"><path d="M4 11L15 17L24 4L33 17L44 11L39 31H9Z" fill="#ffd33d" stroke="#e58e0e" stroke-width="2" stroke-linejoin="round"/><path d="M10 29H38" stroke="#fff0a2" stroke-width="2" stroke-linecap="round"/><g fill="#ffcf31"><circle cx="4" cy="10" r="3"/><circle cx="24" cy="4" r="3"/><circle cx="44" cy="10" r="3"/></g></svg>')

static func clear_lock_icon() -> Texture2D:
	return svg('<svg xmlns="http://www.w3.org/2000/svg" width="12" height="12" viewBox="0 0 12 12"><path d="M4 5V3.2a2 2 0 0 1 4 0V5" fill="none" stroke="white" stroke-width="1.5"/><rect x="2.8" y="5" width="6.4" height="5.8" rx="1.1" fill="white"/><circle cx="6" cy="7.5" r=".65" fill="#164d72"/><path d="M5.6 7.6h.8v1.7h-.8z" fill="#164d72"/></svg>')

static func command_icon(kind: String) -> Texture2D:
	var shape='<path d="M18.3 6.4A8 8 0 1 0 20 14" fill="none" stroke="white" stroke-width="3.3" stroke-linecap="round"/><path d="M14 3L22 5L19 12Z" fill="white"/>' if kind=="retry" else '<path fill="white" d="M3 5H21V8H3ZM3 11H21V14H3ZM3 17H21V20H3Z"/>'
	return svg('<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">'+shape+'</svg>')

static func ribbon_texture(kind: String,w: int,h: int) -> Texture2D:
	if kind=="header":
		return svg('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 1172 54"><defs><linearGradient id="n" x2="0" y2="1"><stop stop-color="#075ac5"/><stop offset="1" stop-color="#00368d"/></linearGradient></defs><rect x="1" y="1" width="1170" height="52" rx="10" fill="url(#n)"/><path d="M330 10V44M852 10V44M1014 10V44" stroke="#bcefff"/></svg>'%[w,h])

	if kind=="track":
		return svg('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 100 12" preserveAspectRatio="none"><path d="M1 6H99" stroke="#71b8ec" stroke-width="1.2" stroke-linecap="round"/></svg>'%[w,h])
	if kind in ["active","done","available","locked"]:
		var palette: Array = {
			"active":["#fff16a","#ffd42a","#ffe274"],
			"done":["#edfaff","#c7e8fd","#71aed7"],
			"available":["#ffffff","#e8f6ff","#4294d6"],
			"locked":["#5886ac","#416c91","#81a9cb"],
		}[kind]
		var mark := '<rect x="4" y="%d" width="%d" height="4" rx="2" fill="#ffc400"/>'%[h-4,w-8] if kind=="active" else ""
		return svg('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d"><defs><linearGradient id="tab" x2="0" y2="1"><stop stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient></defs><rect x="1" y="1" width="%d" height="%d" rx="10" fill="url(#tab)" stroke="%s" stroke-width="1.25"/>%s</svg>'%[w,h,palette[0],palette[1],w-2,h-6 if kind=="active" else h-3,palette[2],mark])

	return svg('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d"><rect x="1" y="1" width="%d" height="%d" rx="%s" fill="#135caa" stroke="#7eb7ec" stroke-width="1"/></svg>'%[w,h,w-2,h-2,str((h-2)*0.5)])

static func ribbon_skin(kind: String,w: int,h: int) -> StyleBoxTexture:
	var result=StyleBoxTexture.new();result.texture=ribbon_texture(kind,w,h)
	result.set_content_margin_all(6*float(h)/47.0 if kind=="locale" else 0)
	return result

func _ready() -> void:
	name="Stage1Header" if stage==1 else "GameHeader"
	custom_minimum_size.y=72
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	design=Control.new();design.name="LevelReachBar";design.size=REFERENCE_SIZE;design.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(design)
	frame=TextureRect.new();frame.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;frame.size=design.size;frame.mouse_filter=Control.MOUSE_FILTER_IGNORE;design.add_child(frame)
	resized.connect(_fit)
	_refresh();_build_controls();_controls_ready=true;_fit()

func _fit() -> void:
	if design==null or not _controls_ready or _fitting or size.x<1:return
	_fitting=true
	var factor: float=maxf(1.0,size.x-24.0)/REFERENCE_SIZE.x
	design.position=Vector2(12,6);design.size=(Vector2(REFERENCE_SIZE.x,54)*factor).round()
	frame.position=Vector2.ZERO
	frame.size=(Vector2(REFERENCE_SIZE.x,54)*factor).round()
	frame.texture=ribbon_texture("header",roundi(frame.size.x),roundi(frame.size.y))
	for child in design.get_children():
		if child==frame or not child is Control:continue
		if not child.has_meta("header_base_rect"):child.set_meta("header_base_rect",Rect2(child.position,child.size))
		var rect: Rect2=child.get_meta("header_base_rect")
		child.position=(Vector2(rect.position.x,HEADER_CENTER_Y-rect.size.y*0.5)*factor).round()
		child.size=(rect.size*factor).round()
		if child.has_meta("stage"):
			var kind="active" if child.get_meta("current") else ("locked" if child.get_meta("locked") else ("done" if child.get_meta("completed") else "available"))
			child.add_theme_stylebox_override("panel",ribbon_skin(kind,roundi(child.size.x),roundi(child.size.y)))
			var caption=child.get_child(0)
			var number_size=maxi(12,roundi((15 if not child.get_meta("locked") else 13)*factor))
			var number_font=UI.font(false,"en").duplicate()
			number_font.variation_opentype={2003265652:750.0 if child.get_meta("current") else 700.0}
			number_font.spacing_top=-roundi(number_size*.45);number_font.spacing_bottom=-roundi(number_size*.45)
			caption.add_theme_font_override("font",number_font);caption.add_theme_font_size_override("font_size",number_size)
			caption.size=Vector2(child.size.x,caption.get_minimum_size().y)
			caption.position=Vector2(0,roundf((child.size.y-caption.size.y)*0.5))
			var marker=child.get_node_or_null("ActiveStageMark")
			if marker:marker.visible=false
			for icon in child.find_children("*","TextureRect",true,false):
				var base: Rect2=icon.get_meta("decoration_rect")
				icon.position=(base.position*factor).round();icon.size=(base.size*factor).round()
			var lock:=child.get_node_or_null("LockedStageCorner") as TextureRect
			if lock:
				var gap:=roundf(2*factor)
				var top:=roundf((child.size.y-caption.size.y-lock.size.y-gap)*0.5)
				caption.position.y=top
				lock.position=Vector2(roundf((child.size.x-lock.size.x)*0.5),top+caption.size.y+gap)

		elif child.name=="HeaderBrandTitle":
			child.add_theme_font_size_override("font_size",maxi(10,roundi(16*factor)))

		elif child.has_meta("ribbon_surface"):
			child.texture=ribbon_texture(str(child.get_meta("ribbon_surface")),roundi(child.size.x),roundi(child.size.y))
			if child.name=="RibbonLevelBadge":
				var text:=child.get_node("RibbonLevelLabel") as Label
				var label_size:=maxi(10,roundi(12*factor))
				text.add_theme_font_size_override("font_size",label_size)
				var label_width:=ceilf(text.get_theme_font("font").get_string_size(text.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label_size).x)
				var star:=child.get_node("RibbonLevelStar") as TextureRect
				star.size=Vector2.ONE*roundf(17*factor)
				var gap:=roundf(5*factor)
				var left:=roundf((child.size.x-star.size.x-gap-label_width)*0.5)
				star.position=Vector2(left,roundf((child.size.y-star.size.y)*0.5))
				text.size=Vector2(label_width,text.get_minimum_size().y)
				text.position=Vector2(left+star.size.x+gap,roundf((child.size.y-text.size.y)*0.5))

		elif child.has_meta("header_command"):
			var button := child as Button
			button.add_theme_font_size_override("font_size",maxi(10,roundi(12*factor)))
			Welcome.button(button,false,button.size.y)
			for state in ["normal","hover","pressed","disabled"]:
				var outline := button.get_theme_stylebox(state) as StyleBoxFlat
				outline.set_border_width_all(1)
				outline.set_corner_radius_all(roundi(7*factor))
				outline.border_color=Color("71b6eb")
			Look.center_content(button,button.get_meta("command_icon"),Color("076fcd"))
			var row:=button.get_node("CenteredButtonContent") as HBoxContainer
			row.offset_top=0
			row.offset_bottom=0
			row.add_theme_constant_override("separation",roundi(5*factor))
			var icon:=row.get_node("ActionIcon") as TextureRect
			icon.custom_minimum_size=Vector2.ONE*roundi(14*factor)
			var caption:=row.get_node("ActionCaption") as Label
			caption.add_theme_color_override("font_color",UI.INK)
			caption.clip_text=true
			var caption_size:=button.get_theme_font_size("font_size")
			var available_width:=button.size.x-icon.custom_minimum_size.x-18*factor
			while caption_size>roundi(9*factor) and UI.font(true).get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,caption_size).x>available_width:
				caption_size-=1
			caption.add_theme_font_size_override("font_size",caption_size)
			caption.custom_minimum_size.x=minf(available_width,ceilf(UI.font(true).get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,caption_size).x))
			# Keep the accessible native name without its line box growing the pill.
			button.add_theme_font_size_override("font_size",1)
			button.size=(rect.size*factor).round()
			row.anchor_top=0.5;row.anchor_bottom=0.5
			var half_height=row.get_combined_minimum_size().y*0.5
			row.offset_top=-half_height;row.offset_bottom=half_height

		elif child.name=="GameLanguageStatus":
			var locale_skin:=Welcome.surface(Color("f1f8ff"),Color("519fe1"),roundi(child.size.y*0.5))
			locale_skin.set_border_width_all(1)
			child.add_theme_stylebox_override("panel",locale_skin)
			var label=child.find_child("LanguageCaption",true,false)
			label.add_theme_font_size_override("font_size",maxi(10,roundi(12*factor)))
			var slot=label.get_parent();slot.custom_minimum_size=Vector2(label.get_minimum_size().x,0)
			label.size=Vector2(slot.custom_minimum_size.x,label.get_minimum_size().y);label.position=Vector2(0,roundf((child.size.y-label.size.y)*.5))
			var flag_view:=child.find_child("LanguageFlag",true,false) as TextureRect
			flag_view.custom_minimum_size=(Vector2(18,12)*factor).round()
			flag_view.size_flags_vertical=Control.SIZE_SHRINK_CENTER
			child.get_child(0).add_theme_constant_override("separation",roundi(5*factor))
			child.find_child("LanguageChevron",true,false).custom_minimum_size=Vector2.ONE*roundi(8*factor)
	var height=roundf(66*factor)
	if not is_equal_approx(custom_minimum_size.y,height):custom_minimum_size.y=height
	_fitting=false

func _process(_delta: float) -> void:
	var key=P.get_language()+str(P.is_completed(1))+str(P.is_completed(2))+str(P.is_completed(3))+str(P.is_completed(4))
	if key!=_signature:_refresh()

func _refresh() -> void:
	if design==null:return
	_signature=P.get_language()+str(P.is_completed(1))+str(P.is_completed(2))+str(P.is_completed(3))+str(P.is_completed(4))
	for n in _stage_nodes:design.remove_child(n);n.queue_free()
	_stage_nodes.clear()
	for i in range(1,11):
		var active=i==stage;var done=P.is_completed(i);var locked=not P.is_level_unlocked(i)
		var point=Panel.new();point.name="ReachNode%02d"%i
		point.set_meta("stage",i);point.set_meta("current",active);point.set_meta("completed",done);point.set_meta("locked",locked)
		point.tooltip_text=UI.text("Stage %d")%i;point.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND;point.focus_mode=Control.FOCUS_ALL
		var tab_size:=Vector2(39,30)
		point.position=Vector2(430.0+(i-1)*44.0,27.0)-tab_size*0.5;point.size=tab_size;point.set_meta("header_base_rect",Rect2(point.position,point.size))
		point.gui_input.connect(_stage_pressed.bind(i));design.add_child(point);_stage_nodes.append(point)
		var caption=UI.inline_label("%02d"%i,11,true);caption.name="CurrentStageLabel" if active else "ReachStageLabel";caption.set_meta("locale_ignore",true);caption.clip_text=true;caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;caption.add_theme_color_override("font_color",Color.WHITE if locked else Color("08235a"));point.add_child(caption)
		point.mouse_entered.connect(func():point.self_modulate=Color(1.06,1.06,1.06,1))
		point.mouse_exited.connect(func():point.self_modulate=Color.WHITE)
		if active:
			_node_art(point,"CurrentStageCrown",crown_icon(),Rect2(10,-12,20,16))
		elif done:_node_art(point,"CompletedStageCheck",Look.symbol("check"),Rect2(28,21,10,10))
		if locked:_node_art(point,"LockedStageCorner",clear_lock_icon(),Rect2(13,15,14,13))

	var status=design.get_node_or_null("GameLanguageStatus")
	if status:
		status.set_meta("language",P.get_language());status.find_child("LanguageFlag",true,false).texture=flag(P.get_language());status.find_child("LanguageCaption",true,false).text={"jp":"Japan","mm":"Myanmar","en":"English"}[P.get_language()]
	_fit.call_deferred()

func _node_art(parent: Control,title: String,texture: Texture2D,rect: Rect2) -> void:
	var icon=TextureRect.new();icon.name=title;icon.texture=texture;icon.set_meta("decoration_rect",rect);icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;icon.mouse_filter=Control.MOUSE_FILTER_IGNORE;parent.add_child(icon)

func _build_controls() -> void:
	var rail=TextureRect.new();rail.name="StageRibbonTrack";rail.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;rail.set_meta("ribbon_surface","track");rail.position=Vector2(430,22);rail.size=Vector2(396,10);rail.mouse_filter=Control.MOUSE_FILTER_IGNORE;design.add_child(rail);design.move_child(rail,1)
	var badge=TextureRect.new();badge.name="RibbonLevelBadge";badge.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;badge.set_meta("ribbon_surface","label");badge.position=Vector2(342,16);badge.size=Vector2(65,24);badge.mouse_filter=Control.MOUSE_FILTER_IGNORE;design.add_child(badge)
	var star=TextureRect.new();star.name="RibbonLevelStar";star.texture=Look.symbol("layers");star.modulate=Color.WHITE;star.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;star.mouse_filter=Control.MOUSE_FILTER_IGNORE;badge.add_child(star)
	var level=UI.inline_label("LEVEL",20,true);level.name="RibbonLevelLabel";level.set_meta("locale_ignore",true);level.clip_text=true;level.add_theme_color_override("font_color",Color.WHITE);badge.add_child(level)
	var mark=TextureRect.new();mark.name="Stage1Logo" if stage==1 else "GameLogo";mark.position=Vector2(19,12);mark.size=Vector2(44,44);mark.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;mark.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;mark.texture=svg('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="48" viewBox="0 0 64 48"><g fill="none" stroke="#ffffff" stroke-width="1.5" stroke-linejoin="round"><path d="M3 44V5Q3 2 6 2H58Q61 2 61 5V44ZM3 29H61M3 33H61M23 33V44M42 33V44M8 8H23V23H8ZM42 8H56V23H42ZM30 2V10L25 17H39L34 10V2M9 29V25H20V29M12 25V21H16M47 25H56M46 28H58M11 36V40M27 36V40M47 36V40"/></g></svg>');design.add_child(mark)
	var brand:=UI.inline_label("Kitchen Decoration Game",16,true);brand.name="HeaderBrandTitle";brand.set_meta("locale_ignore",true);brand.add_theme_font_override("font",UI.font(true,"en"));brand.add_theme_color_override("font_color",Color.WHITE);brand.position=Vector2(73,19);brand.size=Vector2(250,25);brand.clip_text=true;brand.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var brand_plate:=StyleBoxFlat.new();brand_plate.bg_color=Color("0a62c0");brand_plate.border_color=Color("478cdd");brand_plate.set_border_width_all(1);brand_plate.set_corner_radius_all(8);brand_plate.content_margin_left=6;brand_plate.content_margin_right=6;brand.add_theme_stylebox_override("normal",brand_plate);design.add_child(brand)
	_add_command("Stage%dRetry"%stage,"Retry","retry",retry_action,Rect2(859,16,72,24))
	_add_command("Stage1MenuButton" if stage==1 else "GameMenuButton","Menu","stage",menu_action,Rect2(937,16,72,24))
	var status=PanelContainer.new();status.name="GameLanguageStatus";status.set_meta("locale_ignore",true);status.set_meta("language",P.get_language());status.mouse_filter=Control.MOUSE_FILTER_IGNORE;status.position=Vector2(1020,16);status.size=Vector2(110,24);design.add_child(status)
	var row=HBoxContainer.new();row.alignment=BoxContainer.ALIGNMENT_CENTER;row.mouse_filter=Control.MOUSE_FILTER_IGNORE;status.add_child(row)
	var emblem=TextureRect.new();emblem.name="LanguageFlag";emblem.texture=flag(P.get_language());emblem.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;emblem.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;emblem.mouse_filter=Control.MOUSE_FILTER_IGNORE;row.add_child(emblem)
	var caption=UI.inline_label("",12,true);caption.name="LanguageCaption";caption.text={"jp":"Japan","mm":"Myanmar","en":"English"}[P.get_language()];caption.add_theme_font_override("font",UI.font(true,"en"));caption.set_meta("locale_ignore",true);var slot=Control.new();slot.name="LanguageTextSlot";slot.mouse_filter=Control.MOUSE_FILTER_IGNORE;row.add_child(slot);slot.add_child(caption)
	var chevron:=TextureRect.new()
	chevron.name="LanguageChevron"
	chevron.texture=UI.icon("chevron_down",96)
	chevron.modulate=UI.INK
	chevron.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	chevron.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	chevron.mouse_filter=Control.MOUSE_FILTER_IGNORE
	row.add_child(chevron)
	chevron.hide()

func _add_command(control_name: String,label: String,glyph: String,action: Callable,rect: Rect2) -> void:
	var button:=UI.button(label,action,false,0,14)
	button.name=control_name
	button.set_meta("command_icon",command_icon(glyph))
	button.tooltip_text=UI.text(label)
	button.custom_minimum_size=Vector2.ZERO
	button.clip_text=true
	button.set_meta("header_command",true)
	button.set_meta("header_base_rect",rect)
	UI.Gloss.disable_button(button)
	design.add_child(button)
	button.position=rect.position
	button.size=rect.size

func _stage_pressed(event: InputEvent,number: int) -> void:
	if (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT) or event.is_action_pressed("ui_accept"):_open_stage_card(number)

func _open_stage_card(number: int) -> void:
	if is_instance_valid(_popup):return
	var owner=menu_action.get_object()
	if not is_instance_valid(owner):return
	Rating.checkpoint(true)
	if owner.has_method("_save_session"):owner.call("_save_session")
	_paused_audio.clear()
	for player in owner.find_children("*","AudioStreamPlayer",true,false):
		if player.playing and not player.stream_paused:player.stream_paused=true;_paused_audio.append(player)
	_popup=load("res://StageCardPicker.gd").new();_popup.selected_stage=number;_popup.process_mode=Node.PROCESS_MODE_ALWAYS
	_popup.resume_requested.connect(_return_to_game);_popup.stage_requested.connect(_start_stage);_popup.main_menu_requested.connect(_main_menu)
	owner.add_child(_popup);_popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);get_tree().paused=true

func _return_to_game() -> void:
	get_tree().paused=false
	for player in _paused_audio:
		if is_instance_valid(player):player.stream_paused=false
	_paused_audio.clear()
	if is_instance_valid(_popup):_popup.queue_free()
	_popup=null

func _start_stage(number: int) -> void:
	if not P.is_level_unlocked(number):return
	var owner=menu_action.get_object()
	if owner.has_method("_suspend_session_save"):owner.call("_suspend_session_save")
	P.open_stage(number);P.launch_from_level_menu=number==1;get_tree().paused=false
	var result=get_tree().change_scene_to_file(P.scene_for_stage(number))
	if result==OK:preload("res://MenuExtras.gd").record_launch(number)
	else:
		if owner.get("_session_save_suspended")!=null:owner.set("_session_save_suspended",false)
		get_tree().paused=true

func _main_menu() -> void:
	UI.go_home(menu_action.get_object())
