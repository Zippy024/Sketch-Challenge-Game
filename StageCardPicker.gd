extends Control
signal resume_requested
signal stage_requested(stage: int)
signal main_menu_requested
const UI=preload("res://KitchenUI.gd")
const P=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
const Decor=preload("res://MenuAssets/MissionDecor.gd")
const Look=preload("res://StagePickerStyle.gd")
const PANEL_SIZE=Vector2(480,350)
var selected_stage: int=1
var _panel: PanelContainer
var _number: Label
var _title: Label
var _caption: Label
var _stars: Control
var _status: Label
var _start: Button
var _choices: Array[Button]=[]
var _crown: TextureRect
var _checks: Array[TextureRect]=[]
func put(parent: Node,node: Control,rect: Rect2) -> void:
	parent.add_child(node);node.position=rect.position;node.size=rect.size
func art(parent: Node,image: Texture2D,rect: Rect2) -> TextureRect:
	var n=TextureRect.new();n.texture=image;n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;n.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;n.mouse_filter=Control.MOUSE_FILTER_IGNORE;put(parent,n,rect);return n
func face(parent: Node,kind: String,rect: Rect2) -> PanelContainer:
	var n=PanelContainer.new();n.add_theme_stylebox_override("panel",Look.skin(kind,roundi(rect.size.x),roundi(rect.size.y)));put(parent,n,rect);return n
func caption(parent: Node,value: String,rect: Rect2,font_size: int=16,white: bool=false) -> Label:
	var n=UI.inline_label(value,font_size,true);n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;n.add_theme_color_override("font_color",Color.WHITE if white else UI.INK);put(parent,n,rect)
	# Bundled multilingual fallback metrics can make a Label taller than its
	# requested slot. Keep the actual line box centered after text/font changes.
	if not parent is Container:
		var align_caption=func():n.position=(rect.get_center()-n.size*.5).round()
		n.resized.connect(align_caption);align_caption.call()
	return n
func action(parent: Node,value: String,rect: Rect2,callback: Callable,kind: String="button",font_size: int=15) -> Button:
	var n=UI.button(value,callback,false,0,font_size);n.custom_minimum_size=Vector2.ZERO;put(parent,n,rect);n.alignment=HORIZONTAL_ALIGNMENT_CENTER;n.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER;Look.style_button(n,kind);return n
func _ready() -> void:
	name="StageCardPicker";theme=UI.make_theme();mouse_filter=Control.MOUSE_FILTER_STOP;set_meta("locale_ignore",true)
	var shade=ColorRect.new();shade.color=Color(.025,.13,.26,.43);add_child(shade);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel=face(self,"outer",Rect2(Vector2.ZERO,PANEL_SIZE));_panel.name="StagePickerPanel";_panel.resized.connect(_center)
	var design=Control.new();design.mouse_filter=Control.MOUSE_FILTER_IGNORE;_panel.add_child(design)
	var heading=face(design,"heading",Rect2(12,8,456,42));caption(heading,"Select a Level",Rect2(0,0,456,36),20,true)
	var card=PanelContainer.new();card.name="StagePreviewCard";card.add_theme_stylebox_override("panel",StyleBoxEmpty.new());put(design,card,Rect2(18,57,444,174))
	var content=Control.new();content.mouse_filter=Control.MOUSE_FILTER_IGNORE;card.add_child(content)
	face(content,"blue",Rect2(70,0,50,50))
	_number=caption(content,"",Rect2(70,1,50,46),24,true);_number.name="StageCardNumber"
	var number_font=UI.font(true,"en").duplicate();number_font.spacing_top=-10;number_font.spacing_bottom=-10;_number.add_theme_font_override("font",number_font)
	_title=caption(content,"",Rect2(136,-2,282,28),14);_title.name="StageCardTitle";_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	_caption=caption(content,"",Rect2(136,23,282,42),22);_caption.name="StageCardCaption";_caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT;_caption.clip_text=true
	_stars=Decor.new();_stars.name="StageCardStars";put(content,_stars,Rect2(177,76,90,24))
	_status=caption(content,"",Rect2(82,101,280,26),13);_status.name="StageCardStatus";_status.add_theme_color_override("font_color",Color("23754e"))
	_start=action(content,"Start",Rect2(14,132,416,40),_start_selected,"green",17 if P.get_language()=="mm" else 20);_start.name="StageCardStart"
	face(design,"bar",Rect2(12,248,456,52))
	var rail=ColorRect.new();rail.color=Color("6acdf0");rail.mouse_filter=Control.MOUSE_FILTER_IGNORE;put(design,rail,Rect2(34,273,414,3))
	for i in range(1,11):
		var b=action(design,"%02d"%i,Rect2(17+(i-1)*46,257,34,34),_select.bind(i));b.name="StagePopupChoice%02d"%i;b.set_meta("stage",i);_choices.append(b)
		_checks.append(art(design,Look.symbol("check"),Rect2(0,0,12,12)));_checks[-1].name="StagePopupCheck%02d"%i
	_crown=art(design,Look.symbol("crown"),Rect2(0,0,22,20));_crown.name="SelectedStageCrown"
	var back=action(design,"Return to Game",Rect2(18,310,216,32),func():resume_requested.emit(),"button",13 if P.get_language()=="mm" else 14);back.name="StagePickerReturn";Look.center_content(back,UI.icon("undo",16),UI.INK)
	var home=action(design,"Main Menu",Rect2(246,310,216,32),func():main_menu_requested.emit(),"button",13 if P.get_language()=="mm" else 14);home.name="StagePickerMainMenu";Look.center_content(home,UI.icon("home",16),UI.INK)
	resized.connect(_fit);_select(selected_stage);_fit.call_deferred()

func _process(_delta: float) -> void:
	if not get_tree().paused:return
	var focus=get_viewport().gui_get_focus_owner()
	if focus==null or not is_ancestor_of(focus):
		var target=_start if not _start.disabled else find_child("StagePickerReturn",true,false)
		target.grab_focus()

func _center() -> void:
	_panel.position=((size-_panel.size)*.5).round()

func _fit() -> void:
	if not is_instance_valid(_panel):return
	_panel.custom_minimum_size.y=PANEL_SIZE.y
	_panel.size=Vector2(minf(PANEL_SIZE.x,size.x-32),PANEL_SIZE.y)
	_center()

func _select(stage: int) -> void:
	selected_stage=stage;set_meta("selected_stage",stage)
	var available=P.is_level_unlocked(stage)
	_number.text="%02d"%stage;_title.text=UI.text("Stage %02d")%stage
	_caption.text=UI.text(["Draw the layout","Plan Q&A","Kitchen Selection"][stage-1]) if stage<=3 else (preload("res://Stage4Assets/ProductCatalog.gd").text("Kitchen parts") if stage==4 else UI.text("Coming soon"))
	var caption_size=17 if P.get_language()=="mm" else (20 if P.get_language()=="jp" else 22)
	while caption_size>13 and UI.font(true).get_string_size(_caption.text,HORIZONTAL_ALIGNMENT_LEFT,-1,caption_size).x>282:caption_size-=1
	_caption.add_theme_font_size_override("font_size",caption_size)
	_stars.visible=stage<=3;_stars.earned=int(Rating.best(stage).get("stars",0));_stars.set_meta("stars",_stars.earned);_stars.queue_redraw()
	_status.text=UI.text("Completed") if P.is_completed(stage) else (UI.text("Ready") if available else UI.text("Coming soon"))
	_start.disabled=not available;_start.text=UI.text("Start") if available else UI.text("Coming soon");_start_skin()
	for b in _choices:
		var n=int(b.get_meta("stage"));var locked=not P.is_level_unlocked(n);var active=n==stage;var done=P.is_completed(n)
		var side=40 if active else 34
		b.position=Vector2(34+(n-1)*46-side*.5,274-side*.5);b.size=Vector2.ONE*side
		b.add_theme_font_size_override("font_size",18 if active else 15);b.add_theme_font_override("font",UI.font(true,"en"))
		b.text="" if locked else "%02d"%n;b.icon=UI.icon("lock",15) if locked else null;b.add_theme_constant_override("icon_max_width",15)
		Look.style_button(b,"blue" if active else ("locked" if locked else ("done" if done else "button")))
		for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:b.add_theme_color_override(state,Color.WHITE if active else UI.INK)
		b.set_meta("completed",done)
		var check=_checks[n-1];check.visible=done and not active;check.position=b.position+Vector2(23,23)
	_crown.visible=available;_crown.position=Vector2(34+(stage-1)*46-11,232)
	var target=_start if available else find_child("StagePickerReturn",true,false);target.grab_focus.call_deferred();_fit.call_deferred()
func _start_skin() -> void:
	Look.style_button(_start,"green")
	Look.center_content(_start,UI.icon("play",20),Color("526c83") if _start.disabled else Color.WHITE)
func _start_selected() -> void:
	if P.is_level_unlocked(selected_stage):stage_requested.emit(selected_stage)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):resume_requested.emit();get_viewport().set_input_as_handled()
