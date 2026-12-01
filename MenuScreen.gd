extends Control
signal action_requested(action: String)
signal stage_requested(stage: int)
const Progress = preload("res://GameProgress.gd")
const UI = preload("res://KitchenUI.gd")
const Rating = preload("res://StageRating.gd")
const Decor = preload("res://MenuAssets/MissionDecor.gd")
const Look=preload("res://CrystalAquaStyle.gd")
const Aqua = preload("res://AquaStyle.gd")
var levels: bool = false
var paused_game: bool = false
var selected_stage: int = 1
var _design: Control
var _logo: TextureRect
var _level_fonts: Dictionary = {}
static var _dream_skins: Dictionary={}

func _ready() -> void:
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
	button.add_theme_color_override("icon_normal_color",UI.INK)
	button.add_theme_color_override("icon_hover_color",UI.TEAL)
	button.add_theme_constant_override("h_separation",8)
	button.pressed.connect(func() -> void:action_requested.emit(action))
	return button

func _build() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	if levels:
		theme=UI.make_theme()
		UI.background(self)
	else:
		theme=UI.make_theme()
		var art:=TextureRect.new()
		art.name="RealKitchenIntroBackground"
		# Keep the existing clean kitchen painting; the new card supplies the cyan.
		art.texture=Aqua.artwork("res://UIAssets/AquaHome.png",preload("res://UIAssets/RealKitchenIntro.webp"))
		art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(art)
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var glaze:=ColorRect.new()
		glaze.name="DeepSkyArtworkWash"
		glaze.color=Color(0,0.62,1,.035)
		glaze.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(glaze)
		glaze.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
	_put(_design,language,Rect2(1150,22,180,40))
	var settings := UI.button("",func():action_requested.emit("settings"),false,44,16)
	settings.name="Settings"
	settings.icon=UI.icon("gear")
	settings.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
	settings.alignment=HORIZONTAL_ALIGNMENT_CENTER
	settings.add_theme_color_override("icon_normal_color",UI.INK)
	settings.add_theme_color_override("icon_hover_color",UI.TEAL)
	settings.add_theme_constant_override("icon_max_width",24)
	settings.tooltip_text=UI.text("Settings")
	_put(_design,settings,Rect2(1350,22,46,44))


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
	artwork.texture=ImageTexture.create_from_image(image)
	artwork.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	artwork.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode=TextureRect.STRETCH_SCALE
	artwork.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_put(_design,artwork,rect)

# Reference-matched native button skins. Text and actions remain live Godot controls.
func _dream_skin(w: int,h: int,primary: bool,state: String) -> StyleBoxTexture:
	var key: String="%d/%d/%s/%s"%[w,h,str(primary),state]
	if _dream_skins.has(key):return _dream_skins[key].duplicate()
	var top: String="#ffffff"
	var mid: String="#eafaff"
	var bottom: String="#bcebf7"
	var edge: String="#27b6d6"
	if primary:
		top="#14d3f0";mid="#008dbd";bottom="#03478e";edge="#f2ffff"
	if state=="hover":
		top="#ffffff" if not primary else "#49e5fa"
		bottom="#b3ecfa" if not primary else "#0765b1"
	elif state=="pressed":
		top="#dcf6fd" if not primary else "#08abd5"
		bottom="#addbe9" if not primary else "#043b78"
	elif state=="disabled":
		top="#f6fbfd";mid="#e8f5fa";bottom="#d4e9f0";edge="#b1d8e5"
	if w==h:
		var circle:=Image.new()
		var c: float=w*.5
		var radius: float=c-5.0
		var circle_svg: String='<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d"><defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="%s"/><stop offset=".55" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient></defs><circle cx="%s" cy="%s" r="%s" fill="#085879" opacity=".19"/><circle cx="%s" cy="%s" r="%s" fill="url(#g)" stroke="#00b6d8" stroke-width="2"/><circle cx="%s" cy="%s" r="%s" fill="none" stroke="#ffffff" stroke-width="1.2"/></svg>'%[w,h,w,h,top,mid,bottom,str(c),str(c+2),str(radius+1),str(c),str(c-2),str(radius),str(c),str(c-2),str(radius-2)]
		if circle.load_svg_from_buffer(circle_svg.to_utf8_buffer(),3.0)==OK:
			var sample:=circle.get_pixel(circle.get_width()/2,circle.get_height()/2)
			if sample.a>.95 and sample.b>.35 and sample.g>.15:
				var round_skin:=StyleBoxTexture.new()
				round_skin.texture=ImageTexture.create_from_image(circle)
				round_skin.set_content_margin_all(0)
				_dream_skins[key]=round_skin
				return round_skin.duplicate()
		return _dream_skin_fallback(w,h,primary,state)
	var fw: int=w-8
	var fh: int=h-10
	var rr: float=fh*.5
	# Godot's SVG rasterizer reliably supports numeric gradient endpoints.
	# Rasterize at 3x rather than relying on WebGL DPITexture paint servers.
	var defs: String='<defs><linearGradient id="face" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="%s"/><stop offset=".42" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient><linearGradient id="wave" x1="0" y1="0" x2="1" y2="0"><stop stop-color="#00b6de"/><stop offset=".54" stop-color="#04e1ef"/><stop offset="1" stop-color="#009cd4"/></linearGradient><clipPath id="round"><rect x="4" y="2" width="%d" height="%d" rx="%s"/></clipPath></defs>'%[top,mid,bottom,fw,fh,str(rr)]
	var body: String=""
	# Several low-opacity shadows give the edge a soft lifted appearance.
	for i in range(4,0,-1):
		body+='<rect x="%d" y="%d" width="%d" height="%d" rx="%s" fill="#09577b" opacity="%s"/>'%[4-i,3+i,w-8+2*i,fh+1,str(rr+i),str(.035 if i>1 else .10)]
	body+='<rect x="4" y="2" width="%d" height="%d" rx="%s" fill="url(#face)"/>'%[fw,fh,str(rr)]
	if primary and state!="disabled":
		body+='<g clip-path="url(#round)"><path d="M0 %s C%s %s %s %s %s %s S%s %s %s %s V%d H0Z" fill="url(#wave)"/><path d="M0 %s Q%s %s %s %s T%d %s V%d H0Z" fill="#56f4ff" opacity=".30"/></g>'%[str(h*.56),str(w*.18),str(h*.73),str(w*.34),str(h*.92),str(w*.53),str(h*.94),str(w*.86),str(h*.82),str(w),str(h*.56),h,str(h*.86),str(w*.26),str(h*.99),str(w*.53),str(h*.92),w,str(h*.86),h]
		body+='<rect x="6" y="4" width="%d" height="%d" rx="%s" fill="none" stroke="#58ecff" stroke-width="1.6"/>'%[fw-4,fh-4,str(rr-2)]
	body+='<rect x="4" y="2" width="%d" height="%d" rx="%s" fill="none" stroke="%s" stroke-width="%s"/>'%[fw,fh,str(rr),edge,"2.3" if primary else "1.5"]
	if not primary:
		body+='<path d="M%s 5 H%s" fill="none" stroke="#ffffff" stroke-width="1.4" stroke-linecap="round" opacity=".85"/>'%[str(4+rr),str(w-4-rr)]
	var source: String='<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">'%[w,h,w,h]+defs+body+'</svg>'
	var pixels:=Image.new()
	var skin: StyleBoxTexture
	if pixels.load_svg_from_buffer(source.to_utf8_buffer(),3.0)==OK:
		var middle_pixel:=pixels.get_pixel(pixels.get_width()/2,pixels.get_height()/2)
		if middle_pixel.a>.95 and middle_pixel.b>.35 and middle_pixel.g>.15:
			skin=StyleBoxTexture.new()
			skin.texture=ImageTexture.create_from_image(pixels)
			skin.set_content_margin_all(0)
	if skin==null:skin=_dream_skin_fallback(w,h,primary,state)
	if _dream_skins.size()>60:_dream_skins.clear()
	_dream_skins[key]=skin
	return skin.duplicate()

func _dream_skin_fallback(w: int,h: int,primary: bool,state: String) -> StyleBoxTexture:
	# Use a CPU-rasterized RGBA texture. Avoid DPITexture/SVG paint-server
	# differences between the native renderer and the browser WebGL renderer.
	var top:=Color("f3fdff")
	var middle:=Color("e4f8ff")
	var bottom:=Color("bcecf7")
	var edge:=Color("00afd4")
	if primary:
		top=Color("00c9e9");middle=Color("007cae");bottom=Color("004991");edge=Color("e9ffff")
	if state=="hover":
		top=top.lightened(.12);middle=middle.lightened(.10);bottom=bottom.lightened(.08)
	elif state=="pressed":
		top=top.darkened(.10);middle=middle.darkened(.10);bottom=bottom.darkened(.10)
	elif state=="disabled":
		top=Color("f2fcff");middle=Color("e2f3f8");bottom=Color("d6e9ef");edge=Color("add6e1")
	var pixels:=Image.create(w*2,h*2,false,Image.FORMAT_RGBA8)
	var radius: float=(h-9)*.5
	var center:=Vector2(w*.5,2+radius)
	var half_width: float=w*.5-3.0-radius
	for iy in range(pixels.get_height()):
		var y: float=(iy+.5)*.5
		for ix in range(pixels.get_width()):
			var x: float=(ix+.5)*.5
			var q:=Vector2(maxf(absf(x-center.x)-half_width,0.0),y-center.y)
			var d: float=q.length()-radius
			var shadow_q:=Vector2(q.x,q.y-4.0)
			var shadow_d: float=shadow_q.length()-radius
			var color:=Color(0.01,.25,.43,.25*clampf(1.0-shadow_d/3.0,0.0,1.0))
			if d<.6:
				var t: float=clampf((y-2.0)/(h-9.0),0.0,1.0)
				var fill: Color=top.lerp(middle,t/.42) if t<.42 else middle.lerp(bottom,(t-.42)/.58)
				# Cyan waves follow the rounded lower edge of the blue Start button.
				if primary and state!="disabled":
					var u: float=x/w
					var wave: float=.62+.27*sin(u*PI)
					if t>wave:fill=fill.lerp(Color("04cce8"),.93)
					if t>wave+.15:fill=fill.lerp(Color("23e6ef"),.56)
				if d>-1.8:fill=edge
				elif primary and d>-3.1:fill=fill.lerp(Color("91f6ff"),.74)
				elif not primary and t<.14:fill=fill.lightened(.15)
				fill.a=clampf(.6-d,0.0,1.0)
				color=color.blend(fill)
			pixels.set_pixel(ix,iy,color)
	var skin:=StyleBoxTexture.new()
	skin.texture=ImageTexture.create_from_image(pixels)
	skin.set_content_margin_all(0)
	return skin

func _welcome_content(button: Button, kind: String, ink: Color, icon_size: int, gap: int=8) -> void:
	Look.center_content(button,UI.icon(kind,96),ink)
	var row:=button.get_node("CenteredButtonContent") as HBoxContainer
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",gap)
	row.offset_top=-3
	row.offset_bottom=-3
	var icon:=row.get_node("ActionIcon") as TextureRect
	icon.custom_minimum_size=Vector2.ONE*icon_size
	icon.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	icon.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	icon.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	var caption:=row.get_node("ActionCaption") as Label
	var metrics:=UI.font(true).duplicate() as FontVariation
	metrics.spacing_glyph=0
	caption.add_theme_font_override("font",metrics)
	caption.add_theme_font_size_override("font_size",button.get_theme_font_size("font_size"))
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	caption.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	caption.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	caption.visible=not button.text.is_empty()
	caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
	if button.text.is_empty():
		row.offset_top=-2
		row.offset_bottom=-2

func _welcome_button(title: String, icon_key: String, rect: Rect2, primary: bool, callback: Callable) -> Button:
	var button:=Button.new()
	button.name=title.replace(" ","") if not title.is_empty() else "IconButton"
	button.text=title
	button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font",UI.font(true))
	button.add_theme_font_size_override("font_size",(27 if primary else 25) if Progress.get_language()!="mm" else (23 if primary else 20))
	button.pressed.connect(callback)
	_put(_design,button,rect)
	for state in ["normal","hover","pressed","disabled"]:
		button.add_theme_stylebox_override(state,_dream_skin(roundi(rect.size.x),roundi(rect.size.y),primary,state))
	var focus:=UI.box(Color.TRANSPARENT,Color("0879ae"),roundi(rect.size.y*.45),0)
	focus.shadow_size=0
	focus.set_border_width_all(2)
	button.add_theme_stylebox_override("focus",focus)
	_welcome_content(button,icon_key,Color.WHITE if primary else Color("0a285e"),34 if primary else 30,10)
	return button

func _welcome_bottom_action(name: String, title: String, icon_name: String, rect: Rect2, action: String) -> Button:
	var button:=_welcome_button(title,icon_name,rect,false,func():action_requested.emit(action))
	button.name=name
	button.add_theme_font_size_override("font_size",17 if Progress.get_language()!="mm" else 15)
	_welcome_content(button,icon_name,Color("0b376d"),27,7)
	return button

func _build_home() -> void:
	# The supplied reference is a single tall, centered aqua-glass card.
	# Decorative surfaces are separate artwork; no text, button or progress is baked in.
	var hero:=Control.new()
	hero.name="HomeHeroPanel"
	hero.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_put(_design,hero,Rect2(329,49,782,716))
	_welcome_shape("DreamGlassPanel",Rect2(329,43,782,733),'<svg xmlns="http://www.w3.org/2000/svg" width="782" height="733" viewBox="0 0 782 733"><defs><linearGradient id="glass" x1="0" y1="0" x2="0.80" y2="1"><stop offset="0" stop-color="#f0fdff"/><stop offset=".48" stop-color="#d8f7fc"/><stop offset="1" stop-color="#a8e8f5"/></linearGradient><linearGradient id="tab" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#29d9ef"/><stop offset=".52" stop-color="#079ed2"/><stop offset="1" stop-color="#005b9e"/></linearGradient><linearGradient id="footer" x1="0" y1="0" x2="1" y2=".24"><stop offset="0" stop-color="#00bce3"/><stop offset=".50" stop-color="#008bb9"/><stop offset="1" stop-color="#00cce5"/></linearGradient><clipPath id="panel"><path d="M9 112 C9 65 38 33 83 28 H102 C124 28 137 7 161 7 H665 C734 7 773 45 773 113 V625 C773 681 741 714 685 714 H97 C42 714 9 681 9 625 Z"/></clipPath></defs><path d="M9 112 C9 65 38 33 83 28 H102 C124 28 137 7 161 7 H665 C734 7 773 45 773 113 V625 C773 681 741 714 685 714 H97 C42 714 9 681 9 625 Z" transform="translate(0 8)" fill="#124d67" opacity=".15" stroke="#124d67" stroke-width="8" stroke-opacity=".08"/><path d="M9 112 C9 65 38 33 83 28 H102 C124 28 137 7 161 7 H665 C734 7 773 45 773 113 V625 C773 681 741 714 685 714 H97 C42 714 9 681 9 625 Z" fill="url(#glass)"/><g clip-path="url(#panel)"><path d="M-10 412 C170 256 419 220 790 30 V153 C530 320 248 365 -10 490Z" fill="#ffffff" opacity=".18"/><path d="M0 674 C157 604 259 694 399 686 C531 679 632 618 782 642 V733 H0Z" fill="#46d8eb"/><path d="M0 689 C133 630 258 701 395 703 C533 705 649 624 782 649 V733 H0Z" fill="url(#footer)" stroke="#d2ffff" stroke-width="1.4"/><path d="M34 40 C64 28 80 28 104 28 C126 28 138 7 161 7 H209 C181 14 169 39 142 40 Z" fill="url(#tab)"/></g><path d="M9 112 C9 65 38 33 83 28 H102 C124 28 137 7 161 7 H665 C734 7 773 45 773 113 V625 C773 681 741 714 685 714 H97 C42 714 9 681 9 625 Z" fill="none" stroke="#00b9db" stroke-width="5" stroke-linejoin="round"/><path d="M9 112 C9 65 38 33 83 28 H102 C124 28 137 7 161 7 H665 C734 7 773 45 773 113 V625 C773 681 741 714 685 714 H97 C42 714 9 681 9 625 Z" fill="none" stroke="#f4ffff" stroke-width="2.4" stroke-linejoin="round"/><path d="M209 14 H664 C727 14 765 50 765 113 V625 C765 676 737 706 685 706 H97 C46 706 17 676 17 625 V112 C17 70 42 41 84 36" fill="none" stroke="#efffff" stroke-opacity=".85" stroke-width="1.5" stroke-linecap="round"/></svg>')
	_welcome_shape("DreamLogoAccents",Rect2(366,158,708,32),'<svg xmlns="http://www.w3.org/2000/svg" width="620" height="32"><g fill="#22bdda"><path d="M0 29L24 2H51L27 29Z"/><path d="M34 29L58 2H82L58 29Z" opacity=".7"/><path d="M67 29L91 2H108L84 29Z" opacity=".4"/><path d="M512 29L536 2H553L529 29Z" opacity=".4"/><path d="M539 29L563 2H587L563 29Z" opacity=".7"/><path d="M571 29L595 2H620L596 29Z"/></g></svg>')
	_add_logo(Rect2(503,90,434,142))
	_welcome_shape("DreamWelcomeSparks",Rect2(514,250,412,45),'<svg xmlns="http://www.w3.org/2000/svg" width="376" height="45"><g fill="none" stroke="#06afda" stroke-width="4.5" stroke-linecap="round"><path d="M12 2L24 11M3 22L20 22M12 42L24 34M364 2L352 11M373 22L356 22M364 42L352 34"/></g></svg>')
	var welcome:=Look.label(_design,_welcome_copy("Welcome!","ကြိုဆိုပါတယ်!","ようこそ！"),Rect2(527,239,386,66),42 if Progress.get_language()=="mm" else 56,true,Color("071f59"))
	welcome.name="HomeWelcomeTitle"
	Look.label(_design,_welcome_copy("Design and decorate your dream kitchen.","သင့်စိတ်ကူးထဲက မီးဖိုချောင်ကို ဒီဇိုင်းဆွဲပါ။","理想のキッチンをデザインしましょう。"),Rect2(377,305,686,36),19 if Progress.get_language()=="mm" else 22,true,Color("31566e"))
	_welcome_shape("DreamCookwareDivider",Rect2(471,345,498,33),'<svg xmlns="http://www.w3.org/2000/svg" width="446" height="33"><g fill="none" stroke="#008ab9" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M1 16h181m82 0h181" opacity=".65"/><circle cx="182" cy="16" r="2" fill="#008ab9"/><circle cx="264" cy="16" r="2" fill="#008ab9"/><path d="M208 14h30l-3 15h-24zM205 14h36l-2-5h-32zM219 9V6a4 4 0 0 1 8 0v3M216 18v6"/></g></svg>')
	var start:=_welcome_button(_welcome_copy("Start Game","ဂိမ်းစတင်မည်","ゲーム開始"),"play",Rect2(423,386,594,80),true,func():action_requested.emit("new_game"))
	start.name="StartGame"
	start.tooltip_text=UI.text("Start Game")
	var resume:=_welcome_button(_welcome_copy("Continue Game","ဆက်ကစားမည်","続きから"),"layers",Rect2(423,475,594,65),false,func():action_requested.emit("continue"))
	resume.name="ContinueGame"
	resume.disabled=not paused_game and not Progress.has_session()
	resume.tooltip_text=UI.text("Resume your saved game") if not resume.disabled else UI.text("Start a game first")
	_welcome_content(resume,"layers",UI.MUTED if resume.disabled else Color("0a285e"),32,10)
	var progress_surface:=Panel.new()
	progress_surface.name="HomeProgressSurface"
	progress_surface.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var score_skin:=UI.box(Color("c9eff8"),Color("e8fcff"),28,0)
	score_skin.set_border_width_all(2)
	score_skin.shadow_size=1
	progress_surface.add_theme_stylebox_override("panel",score_skin)
	_put(_design,progress_surface,Rect2(411,555,618,57))
	var progress:=preload("res://HomeProgress.gd").new()
	_put(_design,progress,Rect2(411,555,618,57))
	_welcome_bottom_action("SelectLevel",_welcome_copy("Select Level","အဆင့်ရွေးမည်","ステージ選択"),"layers",Rect2(374,629,218,54),"levels")
	_welcome_bottom_action("HowToPlay",_welcome_copy("How to Play","ကစားနည်း","遊び方"),"help",Rect2(610,629,220,54),"guide")
	_welcome_bottom_action("HomeProgressButton",_welcome_copy("Progress","တိုးတက်မှု","進捗"),"star",Rect2(848,629,218,54),"progress")
	var back:=_welcome_button(UI.text("Language"),"globe",Rect2(42,22,214,62),false,func():action_requested.emit("language"))
	back.name="BackToLanguage"
	back.add_theme_font_size_override("font_size",21 if Progress.get_language()!="mm" else 19)
	_welcome_content(back,"globe",Color("0a285e"),32,8)
	var settings:=_welcome_button("","gear",Rect2(1332,22,70,70),false,func():action_requested.emit("settings"))
	settings.name="Settings"
	settings.tooltip_text=UI.text("Settings")
	_welcome_content(settings,"gear",Color("0a285e"),38,0)
	if paused_game:
		var back_to_game:=_welcome_button(UI.text("Back to Game"),"undo",Rect2(597,762,246,42),false,func():action_requested.emit("back"))
		back_to_game.name="ResumeGame"
		back_to_game.add_theme_font_size_override("font_size",16)
		_welcome_content(back_to_game,"undo",UI.INK,20,7)

func _build_levels() -> void:
	_add_logo(Rect2(62,3,250,106))
	_top_controls()
	var eyebrow:=_level_label(_design,"Your kitchen design journey",Rect2(367,10,750,26),12,Color("126b99"),false,true)
	eyebrow.name="LevelJourneyEyebrow"
	_level_label(_design,"Choose your mission",Rect2(365,34,755,52),35 if Progress.get_language()=="mm" else 38,UI.INK,false,true)
	_level_label(_design,"Complete kitchen design missions to build your skills.",Rect2(369,88,750,28),15,UI.INK,false)
	_build_level_journey()
	var board:=Panel.new()
	board.name="MissionBoard"
	board.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var board_style:=UI.box(Color(0.68,0.88,1,0.90),Color("e8fcff"),28,0)
	board_style.shadow_size=12
	board.add_theme_stylebox_override("panel",board_style)
	_put(_design,board,Rect2(46,182,1348,546))
	for n in range(1,11):
		var column: int=(n-1)%5
		var row:=floori(float(n-1)/5.0)
		if column<4:
			var dots:=Decor.new()
			dots.kind=Decor.Kind.LINK
			_put(_design,dots,Rect2(323+column*260,316+row*264,14,4))
		_card(n,Rect2(78+column*260,198+row*264,244,248))
	var back:=_back_button("Back to Game" if paused_game else "Go to Main Menu","back")
	back.name="BackFromLevels"
	_put(_design,back,Rect2(54,754,248,42))
	if paused_game:
		var home:=_button("Go to Main Menu",false,15)
		home.name="LevelsMainMenu"
		home.icon=UI.icon("home")
		home.add_theme_color_override("icon_normal_color",UI.INK)
		home.add_theme_color_override("icon_hover_color",UI.TEAL)
		home.pressed.connect(func():action_requested.emit("home"))
		_put(_design,home,Rect2(1148,754,238,42))

func _build_level_journey() -> void:
	var strip:=Panel.new()
	strip.name="LevelJourneyProgress"
	strip.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var surface:=UI.box(Color(0.82,0.94,1.0,0.97),Color("a9e5ff"),24,0)
	surface.shadow_size=5
	strip.add_theme_stylebox_override("panel",surface)
	_put(_design,strip,Rect2(220,120,1000,54))
	var ribbon:=Control.new()
	ribbon.name="LevelJourneyRibbon"
	ribbon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_put(strip,ribbon,Rect2(14,10,174,34))
	var ribbon_art:=TextureRect.new()
	ribbon_art.texture=preload("res://UIAssets/ribbon.svg")
	ribbon_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	ribbon_art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_put(ribbon,ribbon_art,Rect2(0,0,174,34))
	_level_label(ribbon,"Your journey",Rect2(22,-3,130,34),13,Color.WHITE,true,true)
	var track:=Decor.new()
	track.kind=Decor.Kind.JOURNEY
	track.current_stage=Progress.next_stage()
	for stage in range(1,4):track.completed.append(Progress.is_completed(stage))
	_put(strip,track,Rect2(210,10,470,34))
	var caption:=_level_label(strip,LocaleManager.text("%d / 3 complete")%Progress.completed_count(),Rect2(704,8,164,38),13,UI.INK,true,true)
	caption.name="LevelJourneyCompleted"
	caption.set_meta("completed",Progress.completed_count())
	var total: int=0
	for stage in range(1,4):total+=int(Rating.best(stage).get("stars",0))
	var gold:=Decor.new()
	gold.kind=Decor.Kind.TOTAL_STAR
	_put(strip,gold,Rect2(877,13,24,26))
	var score:=_level_label(strip,"",Rect2(903,8,82,38),15,UI.INK,true,true)
	score.name="LevelJourneyBestStars"
	score.set_meta("locale_ignore",true)
	score.set_meta("stars",total)
	score.text="%d / 9"%total

func _level_font(bold: bool = false) -> FontVariation:
	return UI.font(bold)


func _level_label(parent: Control, message: String, rect: Rect2, font_size: int, color: Color = Color.WHITE, center: bool = true, bold: bool = false) -> Label:
	var label := _label(parent,message,rect,font_size,color,center)
	label.add_theme_font_override("font",_level_font(bold))
	label.size = rect.size
	return label


func _thumbnail(stage: int) -> Texture2D:
	if stage==1:return preload("res://Refrence image.png")
	if stage==4:return preload("res://Stage4Assets/Products/Cooktops/JUASDS17WS.png")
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
	surface.shadow_color=Color(0.10,0.30,0.42,0.18)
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
	card.add_theme_stylebox_override("normal",_level_card_style(Color("d6f1ff"),Color("a9e5ff"),selected))
	card.add_theme_stylebox_override("hover",_level_card_style(Color("e5faff"),UI.TEAL,true))
	card.add_theme_stylebox_override("pressed",_level_card_style(Color("d6f0f7"),UI.TEAL,true))
	card.add_theme_stylebox_override("disabled",_level_card_style(Color(0.88,0.95,0.98,0.94),Color("e6f5fb")))
	var focus:=UI.box(Color.TRANSPARENT,UI.TEAL,19,0)
	focus.set_border_width_all(2)
	focus.shadow_size=0
	card.add_theme_stylebox_override("focus",focus)
	card.pressed.connect(func():
		selected_stage=stage
		_build()
	)
	card.mouse_entered.connect(_hover_card.bind(card,rect.position.y,true))
	card.mouse_exited.connect(_hover_card.bind(card,rect.position.y,false))
	card.focus_entered.connect(_hover_card.bind(card,rect.position.y,true))
	card.focus_exited.connect(_hover_card.bind(card,rect.position.y,false))
	_put(_design,card,rect)
	var inner:=Panel.new()
	inner.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var inner_style:=UI.box(Color.TRANSPARENT,Color("b9dce8"),15,0)
	inner_style.shadow_size=0
	inner.add_theme_stylebox_override("panel",inner_style)
	_put(card,inner,Rect2(4,4,236,240))
	if selected:
		var glow:=Panel.new()
		glow.name="SelectedStageGlow"
		glow.show_behind_parent=true
		glow.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var outline:=UI.box(Color.TRANSPARENT,UI.TEAL,23,0)
		outline.set_border_width_all(3)
		outline.shadow_color=Color(0,0.68,0.78,0.23)
		outline.shadow_size=10
		outline.shadow_offset=Vector2.ZERO
		glow.add_theme_stylebox_override("panel",outline)
		_put(card,glow,Rect2(-5,-5,254,258))
		var ring:=Panel.new()
		ring.name="SelectedStageOutline"
		ring.z_index=2
		ring.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var ring_style:=UI.box(Color.TRANSPARENT,UI.TEAL,20,0)
		ring_style.set_border_width_all(2)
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
	var banner_style:=UI.box(Color(0.94,0.99,1.0,0.75),Color.TRANSPARENT,18,0)
	banner_style.corner_radius_bottom_left=0
	banner_style.corner_radius_bottom_right=0
	banner_style.shadow_size=0
	banner.add_theme_stylebox_override("panel",banner_style)
	_put(card,banner,Rect2(2,2,240,39))
	var number:=Decor.new()
	number.kind=Decor.Kind.NUMBER
	number.available=available
	_put(card,number,Rect2(1,1,57,42))
	var numeral:=_level_label(card,"",Rect2(2,2,43,33),20,Color.WHITE,true,true)
	numeral.set_meta("locale_ignore",true)
	numeral.text="%02d"%stage
	var icon:=TextureRect.new()
	icon.name="StageSymbol"
	var symbol:=AtlasTexture.new()
	symbol.atlas=preload("res://MenuAssets/stage-symbols.svg")
	symbol.region=Rect2((stage-1)*32,0,32,32)
	icon.texture=symbol
	icon.modulate=UI.TEAL if available else Color("638899")
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_put(card,icon,Rect2(62,10,24,24))
	var title:=_level_label(card,LocaleManager.text("Stage %02d")%stage,Rect2(88,7,146,29),15,UI.INK,true,true)
	title.name="StageTitle"
	var image_frame:=Panel.new()
	image_frame.name="StageThumbnailFrame"
	image_frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	image_frame.clip_children=CanvasItem.CLIP_CHILDREN_AND_DRAW
	var image_style:=UI.box(Color("f7fdff"),Color("bfdfe9"),10,0)
	image_style.shadow_size=0
	image_frame.add_theme_stylebox_override("panel",image_style)
	_put(card,image_frame,Rect2(10,44,224,102))
	var image:=TextureRect.new()
	image.name="StageThumbnail"
	image.texture=_thumbnail(stage)
	image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED if stage==1 else TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_put(image_frame,image,Rect2(2,2,220,98))
	if not available:
		var wash:=ColorRect.new()
		wash.color=Color(0.86,0.95,0.99,0.54)
		wash.mouse_filter=Control.MOUSE_FILTER_IGNORE
		_put(image_frame,wash,Rect2(2,2,220,98))
	var caption: String=["Draw the layout","Plan Q&A","Kitchen Selection"][stage-1] if stage<=3 else (preload("res://Stage4Assets/ProductCatalog.gd").text("Kitchen parts") if stage==4 else "")
	var caption_view:=_level_label(card,caption,Rect2(7,147,230,28),12 if Progress.get_language()=="mm" else 14,UI.INK,true,true)
	caption_view.name="StageCaption"
	if available and stage<=3:
		var stars:=Decor.new()
		stars.name="StageStars"
		stars.earned=int(Rating.best(stage).get("stars",0))
		stars.set_meta("stars",stars.earned)
		_put(card,stars,Rect2(54,175,136,20))
	elif not available:
		var medallion:=Panel.new()
		medallion.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var medal_style:=UI.box(Color("f6fdff"),Color("a9d9e4"),20,0)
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
		var tab_style:=UI.box(Color("fff7da"),Color("d8c98e"),7,0)
		tab_style.shadow_size=2
		tab.add_theme_stylebox_override("panel",tab_style)
		_put(card,tab,Rect2(144,-10,99,22))
		tab.rotation=0.05
		_level_label(tab,"Selected",Rect2(3,0,93,22),10,Color("246c85"),true,true)
		var play:=_button("Play",true,15)
		play.name="SelectedPlayButton"
		play.icon=preload("res://MenuAssets/level-play.svg")
		play.pressed.connect(func():stage_requested.emit(stage))
		_put(card,play,Rect2(28,194,188,42))
	else:
		var badge:=Panel.new()
		badge.name="StageStatusBadge"
		badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var badge_style:=UI.box(Color("effbff") if available else Color("e5f2f7"),UI.EDGE if available else Color("bbdce6"),18,0)
		badge_style.shadow_size=2
		badge.add_theme_stylebox_override("panel",badge_style)
		_put(card,badge,Rect2(28,200,188,32))
		_level_label(badge,("Completed" if Progress.is_completed(stage) else "Ready") if available else "Coming soon",Rect2(4,0,180,32),12,Color("246d82"),true,true)

func _fit() -> void:
	if not is_instance_valid(_design):return
	var factor := minf(size.x/1440.0,size.y/810.0)
	_design.scale=Vector2.ONE*factor
	_design.position=((size-Vector2(1440,810)*factor)*0.5).round()
	if not levels and factor>0.0:
		# Corner buttons follow the actual viewport, not the centered card.
		var language_button:=_design.get_node_or_null("BackToLanguage") as Button
		var settings_button:=_design.get_node_or_null("Settings") as Button
		var inset:=_design.position/factor
		if language_button:language_button.position=Vector2(42-inset.x,22-inset.y)
		if settings_button:settings_button.position=Vector2(1440-32-settings_button.size.x+inset.x,22-inset.y)
