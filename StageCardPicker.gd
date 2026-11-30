extends Control
signal resume_requested
signal stage_requested(stage: int)
signal main_menu_requested
const UI=preload("res://KitchenUI.gd")
const P=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
const Decor=preload("res://MenuAssets/MissionDecor.gd")
const Look=preload("res://StagePickerStyle.gd")
const PANEL_SIZE=Vector2(620,440)
var selected_stage: int=1
var _panel: PanelContainer
var _number: Label
var _title: Label
var _image: TextureRect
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
	var heading=face(design,"heading",Rect2(18,8,584,44));caption(heading,"Select a Level",Rect2(0,0,584,38),22,true)
	art(design,Look.symbol("spark"),Rect2(140,18,18,18));art(design,Look.symbol("spark"),Rect2(460,18,18,18))
	var card=face(design,"card",Rect2(18,62,584,238));card.name="StagePreviewCard"
	var content=Control.new();content.mouse_filter=Control.MOUSE_FILTER_IGNORE;card.add_child(content)
	face(content,"title",Rect2(246,6,324,46));face(content,"blue",Rect2(242,3,54,54))
	_number=caption(content,"",Rect2(242,7,54,43),26,true);_number.name="StageCardNumber";_number.add_theme_font_override("font",UI.font(true,"en"))
	_title=caption(content,"",Rect2(302,6,266,44),19 if P.get_language()=="mm" else 22);_title.name="StageCardTitle"
	var frame=face(content,"photo",Rect2(8,8,222,222))
	_image=TextureRect.new();_image.name="StageCardImage";_image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;_image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;_image.mouse_filter=Control.MOUSE_FILTER_IGNORE;frame.add_child(_image)
	_caption=caption(content,"",Rect2(246,62,322,40),17 if P.get_language()=="mm" else 20);_caption.name="StageCardCaption";_caption.clip_text=true
	_stars=Decor.new();_stars.name="StageCardStars";put(content,_stars,Rect2(353,110,90,24));_stars.scale=Vector2(1.2,1.2)
	face(content,"title",Rect2(310,145,194,29));_status=caption(content,"",Rect2(296,141,222,35),13);_status.name="StageCardStatus";_status.add_theme_color_override("font_color",Color("3c7da3"))
	_start=action(content,"Start",Rect2(246,187,322,44),_start_selected,"green",19 if P.get_language()=="mm" else 22);_start.name="StageCardStart";_start.icon=UI.icon("play",19);_start.add_theme_color_override("font_color",Color.WHITE);_start.add_theme_color_override("font_hover_color",Color.WHITE);_start.add_theme_color_override("font_pressed_color",Color.WHITE);_start.add_theme_color_override("icon_normal_color",Color.WHITE)
	face(design,"card",Rect2(18,322,584,58))
	var rail=ColorRect.new();rail.color=Color("6acdf0");rail.mouse_filter=Control.MOUSE_FILTER_IGNORE;put(design,rail,Rect2(45,349,522,4))
	for i in range(1,11):
		var b=action(design,"%02d"%i,Rect2(24+(i-1)*58,330,42,42),_select.bind(i));b.name="StagePopupChoice%02d"%i;b.set_meta("stage",i);_choices.append(b)
		_checks.append(art(design,Look.symbol("check"),Rect2(0,0,15,15)))
	_crown=art(design,Look.symbol("crown"),Rect2(0,0,27,27));_crown.name="SelectedStageCrown"
	var back=action(design,"Return to Game",Rect2(24,390,270,42),func():resume_requested.emit(),"button",14 if P.get_language()=="mm" else 16);back.name="StagePickerReturn";Look.center_content(back,UI.icon("undo",18),UI.INK)
	var home=action(design,"Main Menu",Rect2(326,390,270,42),func():main_menu_requested.emit(),"button",14 if P.get_language()=="mm" else 16);home.name="StagePickerMainMenu";Look.center_content(home,UI.icon("home",18),UI.INK)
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

func _thumbnail(stage: int) -> Texture2D:
	if stage==1:return preload("res://Refrence image.png")
	if stage==4:return preload("res://Stage4Assets/Products/Cooktops/JUASDS17WS.png")
	if not P.is_level_unlocked(stage):return UI.icon("lock")
	var atlas=preload("res://MenuAssets/mission-thumbnails.webp");var tile=AtlasTexture.new();var index=stage-2
	tile.atlas=atlas;tile.region=Rect2(Vector2(index%4,floori(float(index)/4))*Vector2(atlas.get_width()/4.0,atlas.get_height()/2.0),Vector2(atlas.get_width()/4.0,atlas.get_height()/2.0));tile.filter_clip=true;return tile

func _select(stage: int) -> void:
	selected_stage=stage;set_meta("selected_stage",stage)
	var available=P.is_level_unlocked(stage)
	_number.text="%02d"%stage;_title.text=UI.text("Stage %02d")%stage;_image.texture=_thumbnail(stage);_image.modulate=Color.WHITE if available else Color("7394af")
	_image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED if stage in [2,3] else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_caption.text=UI.text(["Draw the layout","Plan Q&A","Kitchen Selection"][stage-1]) if stage<=3 else (preload("res://Stage4Assets/ProductCatalog.gd").text("Kitchen parts") if stage==4 else UI.text("Coming soon"))
	_stars.visible=stage<=3;_stars.earned=int(Rating.best(stage).get("stars",0));_stars.set_meta("stars",_stars.earned);_stars.queue_redraw()
	_status.text=UI.text("Completed") if P.is_completed(stage) else (UI.text("Ready") if available else UI.text("Coming soon"))
	_start.disabled=not available;_start.text=UI.text("Start") if available else UI.text("Coming soon");_start_skin()
	for b in _choices:
		var n=int(b.get_meta("stage"));var locked=not P.is_level_unlocked(n);var active=n==stage;var done=P.is_completed(n)
		var side=50 if active else 42
		b.position=Vector2(45+(n-1)*58-side*.5,351-side*.5);b.size=Vector2.ONE*side
		b.add_theme_font_size_override("font_size",20 if active else 16);b.add_theme_font_override("font",UI.font(true,"en"))
		b.text="" if locked else "%02d"%n;b.icon=UI.icon("lock",15) if locked else null;b.add_theme_constant_override("icon_max_width",15)
		Look.style_button(b,"blue" if active else ("locked" if locked else ("done" if done else "button")))
		for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:b.add_theme_color_override(state,Color.WHITE if active else UI.INK)
		var check=_checks[n-1];check.visible=done and not active;check.position=b.position+Vector2(30,30)
	_crown.visible=available;_crown.position=Vector2(45+(stage-1)*58-13.5,300)
	var target=_start if available else find_child("StagePickerReturn",true,false);target.grab_focus.call_deferred();_fit.call_deferred()
func _start_skin() -> void:
	Look.style_button(_start,"green")
	Look.center_content(_start,UI.icon("play",20),Color("526c83") if _start.disabled else Color.WHITE)
func _start_selected() -> void:
	if P.is_level_unlocked(selected_stage):stage_requested.emit(selected_stage)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):resume_requested.emit();get_viewport().set_input_as_handled()
