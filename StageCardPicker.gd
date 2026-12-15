extends Control
signal resume_requested
signal stage_requested(stage: int)
signal main_menu_requested
const UI=preload("res://KitchenUI.gd")
const P=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
const Decor=preload("res://MenuAssets/MissionDecor.gd")
const Look=preload("res://CrystalAquaStyle.gd")
const Symbols=preload("res://StagePickerStyle.gd")
const Nav=preload("res://StageNavigationStyle.gd")
const PANEL_SIZE=Vector2(600,452)
var selected_stage: int=1
var _panel: PanelContainer
var _preview_lock: TextureRect
var _number: Label
var _title: Label
var _caption: Label
var _stars: Control
var _status: Label
var _start: Button
var _choices: Array[Button]=[]
var _crown: TextureRect
var _checks: Array[TextureRect]=[]
# Dedicated stage-picker artwork. Keep the original 520x386 layout and native controls.
static func popup_skin(kind: String,w: int,h: int) -> StyleBoxTexture:
	var top: String="#e8f8ff"
	var bottom: String="#bce6fa"
	var edge: String="#75b9d6"
	var radius: float=14.0
	match kind:
		"outer":
			top="#eaf8ff";bottom="#b5e3f9";edge="#63bedf";radius=30.0
		"heading":
			top="#19d0f8";bottom="#0757b5";edge="#0872ca";radius=h*.5-3.0
		"green":
			top="#3ee477";bottom="#008632";edge="#087b38";radius=h*.5-3.0
		"bar":
			top="#f1fbff";bottom="#cdeefb";edge="#74bbd9";radius=19.0
		"button":
			top="#f8fdff";bottom="#c6e8fa";edge="#75b9d6";radius=h*.5-3.0
		"locked":
			top="#e1ebf2";bottom="#a9c4d8";edge="#8aa9bf";radius=h*.5-3.0
	var defs: String='<defs><linearGradient id="face" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient></defs>'%[top,bottom]
	var body: String='<rect x="2" y="3" width="%d" height="%d" rx="%s" fill="#154e79" opacity=".15"/><rect x="1.5" y="1.5" width="%d" height="%d" rx="%s" fill="url(#face)" stroke="%s" stroke-width="1.5"/>'%[w-4,h-4,str(radius),w-3,h-5,str(radius),edge]
	if kind=="outer":
		body+='<rect x="4" y="4" width="%d" height="%d" rx="26" fill="none" stroke="#ffffff" stroke-width="3"/>'%[w-8,h-10]
	elif kind=="heading":
		body+='<rect x="3.5" y="3.5" width="%d" height="%d" rx="%s" fill="none" stroke="#e9fcff" stroke-width="1.2" opacity=".85"/>'%[w-7,h-9,str(radius-2.0)]
	var result:=StyleBoxTexture.new()
	# Rasterize this bounded popup artwork once, rather than relying on Web DPITexture
	# gradient rerasterization. Preserve its original size and palette.
	var prefix: String='<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">'%[w,h]
	var texture: Texture2D=UI.Gloss.icon(prefix+defs+body+'</svg>')
	var image: Image=texture.get_image()
	var expected: Color=Color(top).lerp(Color(bottom),0.5)
	var valid_fill: bool=false
	if image!=null and not image.is_empty():
		var center: Color=image.get_pixel(floori(image.get_width()*0.5),floori(image.get_height()*0.5))
		valid_fill=center.a>0.9 and absf(center.r-expected.r)<0.18 and absf(center.g-expected.g)<0.18 and absf(center.b-expected.b)<0.18
	if not valid_fill:
		# Defensive fallback: use the original palette's midpoint, never black.
		var fill: String="#"+expected.to_html(false)
		texture=UI.Gloss.icon(prefix+body.replace("url(#face)",fill)+'</svg>')
	result.texture=texture
	result.set_content_margin_all(0)
	return result

static func apply_popup_button(button: Button,kind: String) -> void:
	button.add_theme_stylebox_override("focus",StyleBoxEmpty.new())
	Look.style_button(button,kind)
	button.add_theme_stylebox_override("focus",StyleBoxEmpty.new())
	for state in ["normal","hover","pressed","disabled"]:
		var old: StyleBox=button.get_theme_stylebox(state)
		var skin:=popup_skin("locked" if state=="disabled" else kind,roundi(button.size.x),roundi(button.size.y))
		for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
			skin.set_content_margin(side,old.get_content_margin(side))
		if state=="hover":skin.modulate_color=Color(1.03,1.03,1.03)
		elif state=="pressed":skin.modulate_color=Color("d9eaff")
		button.add_theme_stylebox_override(state,skin)

func put(parent: Node,node: Control,rect: Rect2) -> void:
	parent.add_child(node);node.position=rect.position;node.size=rect.size
func art(parent: Node,image: Texture2D,rect: Rect2) -> TextureRect:
	var n=TextureRect.new();n.texture=image;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS;n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;n.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;n.mouse_filter=Control.MOUSE_FILTER_IGNORE;put(parent,n,rect);return n
static func _round_face(fill: Color,edge: Color,side: int) -> StyleBoxFlat:
	var style:=StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=edge
	style.set_border_width_all(3 if side>60 else 2)
	style.set_content_margin_all(0)
	style.set_corner_radius_all(roundi(side*.5))
	style.corner_detail=32
	return style

func face(parent: Node,kind: String,rect: Rect2) -> PanelContainer:
	var n=PanelContainer.new();n.add_theme_stylebox_override("panel",popup_skin(kind,roundi(rect.size.x),roundi(rect.size.y)));put(parent,n,rect);return n
func caption(parent: Node,value: String,rect: Rect2,font_size: int=16,white: bool=false) -> Label:
	var n=UI.inline_label(value,font_size,true);n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;n.add_theme_color_override("font_color",Color.WHITE if white else UI.INK);put(parent,n,rect)
	# Bundled multilingual fallback metrics can make a Label taller than its
	# requested slot. Keep the actual line box centered after text/font changes.
	if not parent is Container:
		var align_caption=func():n.position=(rect.get_center()-n.size*.5).round()
		n.resized.connect(align_caption);align_caption.call()
	return n
func action(parent: Node,value: String,rect: Rect2,callback: Callable,kind: String="button",font_size: int=15) -> Button:
	var n=UI.button(value,callback,false,0,font_size);n.custom_minimum_size=Vector2.ZERO;put(parent,n,rect);n.alignment=HORIZONTAL_ALIGNMENT_CENTER;n.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER;apply_popup_button(n,kind);return n
func _ready() -> void:
	name="StageCardPicker";texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS;theme=UI.make_theme();mouse_filter=Control.MOUSE_FILTER_STOP;set_meta("locale_ignore",true)
	var shade=ColorRect.new();shade.color=Color(.025,.13,.26,.43);add_child(shade);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel=face(self,"outer",Rect2(Vector2.ZERO,PANEL_SIZE));_panel.name="StagePickerPanel";_panel.resized.connect(_center)
	var design=Control.new();design.mouse_filter=Control.MOUSE_FILTER_IGNORE;_panel.add_child(design)
	var heading=face(design,"heading",Rect2(12,10,576,46));caption(heading,"Select a Level",Rect2(8,0,560,40),23,true)
	var card=PanelContainer.new();card.name="StagePreviewCard";card.add_theme_stylebox_override("panel",StyleBoxEmpty.new());put(design,card,Rect2(58,64,484,146))
	var content=Control.new();content.mouse_filter=Control.MOUSE_FILTER_IGNORE;card.add_child(content)
	var number_face=Panel.new();number_face.add_theme_stylebox_override("panel",_round_face(Color("087dc8"),Color("f5ae19"),82));put(content,number_face,Rect2(44,10,82,82))
	_preview_lock=art(content,Nav.lock_icon(),Rect2(69,33,32,36))
	_number=caption(content,"",Rect2(44,10,82,78),32,true);_number.name="StageCardNumber"
	var number_font=UI.font(true,"en").duplicate();number_font.spacing_top=0;number_font.spacing_bottom=0;_number.add_theme_font_override("font",number_font)
	_title=caption(content,"",Rect2(146,8,332,28),16);_title.name="StageCardTitle";_title.add_theme_color_override("font_color",UI.MUTED);_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	_caption=caption(content,"",Rect2(146,40,332,44),29);_caption.name="StageCardCaption";_caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT;_caption.clip_text=true
	_stars=Decor.new();_stars.jewel_stars=true;_stars.name="StageCardStars";put(content,_stars,Rect2(197,96,90,24))
	_status=caption(content,"",Rect2(12,124,460,26),14);_status.name="StageCardStatus";_status.add_theme_color_override("font_color",Color("23754e"))
	_start=action(design,"Start",Rect2(192,226,216,44),_start_selected,"green",18 if P.get_language()=="mm" else 21);_start.name="StageCardStart"
	face(design,"bar",Rect2(12,286,576,72))
	var rail=ColorRect.new();rail.color=Color("1499d9");rail.mouse_filter=Control.MOUSE_FILTER_IGNORE;put(design,rail,Rect2(40,322,520,4))
	for i in P.STAGE_IDS:
		var b=action(design,"%02d"%P.display_number(i),Rect2(19+P.STAGE_IDS.find(i)*(520.0/maxi(1,P.STAGE_IDS.size()-1)),301,42,42),_select.bind(i));UI.Gloss.disable_button(b);b.set_meta("smooth_capsule",true);b.name="StagePopupChoice%02d"%i;b.set_meta("stage",i);_choices.append(b)
		var number=UI.inline_label("%02d"%P.display_number(i),18,true);number.name="StageChoiceNumber";number.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;number.add_theme_font_override("font",UI.font(true,"en"));put(b,number,Rect2(0,0,42,38))
		var lock=art(b,Nav.lock_icon(),Rect2(14,25,14,15));lock.name="StageChoiceLock"
		_checks.append(art(design,Symbols.symbol("check"),Rect2(0,0,14,14)));_checks[-1].name="StagePopupCheck%02d"%i
	_crown=art(design,Symbols.symbol("crown"),Rect2(0,0,22,18));_crown.name="SelectedStageCrown"
	var back=action(design,"Return to Game",Rect2(18,394,270,40),func():resume_requested.emit(),"button",13 if P.get_language()=="mm" else 14);back.name="StagePickerReturn";Look.center_content(back,UI.icon("undo",16),UI.INK)
	var home=action(design,"Main Menu",Rect2(312,394,270,40),func():main_menu_requested.emit(),"button",13 if P.get_language()=="mm" else 14);home.name="StagePickerMainMenu";Look.center_content(home,UI.icon("home",16),UI.INK)
	resized.connect(_fit);_select(selected_stage);_fit.call_deferred()

func _process(_delta: float) -> void:
	if not get_tree().paused:return
	var focus=get_viewport().gui_get_focus_owner()
	if focus==null or not is_ancestor_of(focus):
		_focus_selected()

func _focus_selected() -> void:
	# A scene change can remove the popup before its deferred focus runs.
	if not is_inside_tree() or is_queued_for_deletion():return
	var target=_start if not _start.disabled else find_child("StagePickerReturn",true,false)
	if is_instance_valid(target) and target.is_inside_tree() and not target.is_queued_for_deletion():target.grab_focus()

func _center() -> void:
	_panel.position=((size-_panel.size*_panel.scale)*.5).round()

func _fit() -> void:
	if not is_instance_valid(_panel):return
	_panel.custom_minimum_size=Vector2.ZERO;_panel.size=PANEL_SIZE
	var factor=minf(1.0,minf(maxf(24,size.x-24)/PANEL_SIZE.x,maxf(24,size.y-24)/PANEL_SIZE.y));_panel.scale=Vector2.ONE*factor;_center()

func _select(stage: int) -> void:
	selected_stage=stage;set_meta("selected_stage",stage)
	var available=P.is_level_unlocked(stage)
	_number.text="%02d"%P.display_number(stage);_title.text=UI.text("Stage %02d")%P.display_number(stage)
	_caption.text=UI.text(["Draw the layout","Plan Q&A","Kitchen Selection"][stage-1]) if stage<=3 else UI.text("Kitchen Parts") if stage==4 else {"en":"Kitchen Layout Awareness","mm":"မီးဖိုချောင်ပုံစံများ လေ့လာခြင်း","jp":"キッチンレイアウト学習"}.get(P.get_language(),"Kitchen Layout Awareness") if stage==7 else UI.text("Dishwasher & Kitchen Dimensions") if stage==5 else UI.text("Coming soon")
	var face := UI.font_for_text(_caption.text,true)
	_caption.language=UI.language_code(_caption.text)
	_caption.add_theme_font_override("font",face)
	var caption_size=UI.fitted_caption_size(_caption.text,face,25,332.0,13)
	_caption.add_theme_font_size_override("font_size",caption_size)
	_number.visible=available
	_preview_lock.visible=not available
	_stars.visible=available;_stars.earned=int(Rating.best(stage).get("stars",0));_stars.set_meta("stars",_stars.earned);_stars.queue_redraw()
	_status.text=UI.text("Completed") if P.is_completed(stage) else (UI.text("Ready") if available else UI.text("Pass Stage 3") if stage==4 else UI.text("Coming soon"))
	_start.disabled=not available;_start.text=UI.text("Start") if available else UI.text("Pass Stage 3") if stage==4 else UI.text("Coming soon");_start_skin()
	for b in _choices:
		var n=int(b.get_meta("stage"));var locked=not P.is_level_unlocked(n);var active=n==stage;var done=P.is_completed(n)
		var side=48 if active else 42
		b.position=Vector2(40+P.STAGE_IDS.find(n)*(520.0/maxi(1,P.STAGE_IDS.size()-1))-side*.5,324-side*.5);b.position=b.position.round();b.size=Vector2.ONE*side
		b.text="%02d"%P.display_number(n);b.add_theme_font_size_override("font_size",1);b.icon=null
		var fill:=Color("1688ce") if active else (Color("809fbd") if locked else (Color("91dd53") if done else Color("cfedff")))
		for state in ["normal","hover","pressed","disabled","focus"]:
			var color:=fill.lightened(.1) if state=="hover" else (fill.darkened(.1) if state=="pressed" else fill)
			b.add_theme_stylebox_override(state,_round_face(color,Color("1169ac"),side))
		for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:b.add_theme_color_override(state,Color.TRANSPARENT)
		var number=b.get_node("StageChoiceNumber");number.add_theme_font_size_override("font_size",20 if active else (15 if locked else 18));number.add_theme_color_override("font_color",Color.WHITE if active or locked else UI.INK)
		var number_font=UI.font(true,"en").duplicate();number_font.spacing_top=0;number_font.spacing_bottom=0;number.add_theme_font_override("font",number_font)
		number.visible=not locked
		number.size=Vector2(side,number.get_minimum_size().y);number.position=Vector2(0,roundf((side-4-number.size.y)*.5-(8 if locked else 0)))
		var lock=b.get_node("StageChoiceLock");lock.visible=locked;lock.position=Vector2((side-16)*.5,(side-18)*.5);lock.size=Vector2(16,18);UI.Gloss.fit_icon_pixels(lock)
		b.set_meta("completed",done)
		var check=_checks[P.STAGE_IDS.find(n)];check.visible=done and not active;check.position=b.position+Vector2(side-14,side-14)
	_crown.visible=available;_crown.position=Vector2(40+P.STAGE_IDS.find(stage)*(520.0/maxi(1,P.STAGE_IDS.size()-1))-11,282)
	_focus_selected.call_deferred();_fit.call_deferred()
func _start_skin() -> void:
	apply_popup_button(_start,"green")
	Look.center_content(_start,UI.icon("play",20),Color("526c83") if _start.disabled else Color.WHITE)
func _start_selected() -> void:
	if P.is_level_unlocked(selected_stage):stage_requested.emit(selected_stage)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):resume_requested.emit();get_viewport().set_input_as_handled()
