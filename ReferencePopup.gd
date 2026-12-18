extends Control
const UI=preload("res://KitchenUI.gd")
var keep_on_close: bool=false
var close_button: Button

func _ready() -> void:
	z_index=100
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	set_meta("locale_ignore",true)

func build(view: Control, close_name: String="CloseReferencePlan", extra: Control=null) -> void:
	var shade:=ColorRect.new()
	shade.color=Color(0.035,0.09,0.16,0.67)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin:=MarginContainer.new()
	margin.name="ReferencePopupMargin"
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right"]:margin.add_theme_constant_override("margin_"+side,40)
	for side in ["top","bottom"]:margin.add_theme_constant_override("margin_"+side,36)
	var card:=PanelContainer.new()
	card.name="ReferencePopupCard"
	var frame:=UI.box(Color("f4f9ff"),Color("69a9df"),22,14)
	frame.shadow_size=8
	card.add_theme_stylebox_override("panel",frame)
	margin.add_child(card)
	var stack:=VBoxContainer.new()
	stack.add_theme_constant_override("separation",10)
	card.add_child(stack)
	var heading:=HBoxContainer.new()
	heading.name="ReferencePopupHeader"
	heading.custom_minimum_size.y=46
	heading.add_theme_constant_override("separation",12)
	stack.add_child(heading)
	var accent:=Panel.new()
	accent.custom_minimum_size=Vector2(7,36)
	accent.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var accent_skin:=UI.box(Color("0877da"),Color.TRANSPARENT,4,0)
	accent_skin.set_border_width_all(0)
	accent_skin.shadow_size=0
	accent.add_theme_stylebox_override("panel",accent_skin)
	heading.add_child(accent)
	var icon:=TextureRect.new()
	icon.texture=UI.icon("planqa",32)
	icon.modulate=Color("10365f")
	icon.custom_minimum_size=Vector2(32,32)
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	heading.add_child(icon)
	var title:=UI.inline_label("",25,true)
	title.name="ReferencePopupTitle"
	title.text="Reference Plan"
	title.language="en"
	title.add_theme_font_override("font",UI.font(true,"en"))
	title.add_theme_color_override("font_color",Color("10365f"))
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	close_button=Button.new()
	close_button.name=close_name
	close_button.set_meta("smooth_capsule",true)
	close_button.text="Close"
	close_button.language="en"
	close_button.icon=UI.icon("close",24)
	close_button.custom_minimum_size=Vector2(130,42)
	close_button.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	close_button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	close_button.add_theme_font_override("font",UI.font(true,"en"))
	close_button.add_theme_font_size_override("font_size",16)
	close_button.add_theme_constant_override("icon_max_width",20)
	close_button.add_theme_constant_override("h_separation",10)
	for state in ["normal","hover","pressed","disabled"]:
		var skin:=UI.box(Color("e3f1ff") if state=="hover" else Color("f8fbff"),Color("255b96"),22,8)
		skin.shadow_size=0
		close_button.add_theme_stylebox_override(state,skin)
	# Focus is painted over normal by Godot. Highlight the label and X instead of stroking the rim twice.
	close_button.add_theme_stylebox_override("focus",StyleBoxEmpty.new())
	for state in ["font_focus_color","icon_focus_color"]:
		close_button.add_theme_color_override(state,Color("005fc7"))
	for state in ["font_color","font_hover_color","font_pressed_color","icon_normal_color","icon_hover_color","icon_pressed_color"]:
		close_button.add_theme_color_override(state,Color("10365f"))
	close_button.pressed.connect(close_popup)
	heading.add_child(close_button)
	if extra!=null:stack.add_child(extra)
	var paper:=PanelContainer.new()
	paper.name="ReferencePopupPaper"
	paper.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var paper_skin:=UI.box(Color.WHITE,Color("508bc7"),18,8)
	paper_skin.shadow_size=0
	paper.add_theme_stylebox_override("panel",paper_skin)
	stack.add_child(paper)
	var body:=VBoxContainer.new()
	body.add_theme_constant_override("separation",4)
	paper.add_child(body)
	view.custom_minimum_size=Vector2.ZERO
	view.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	view.size_flags_vertical=Control.SIZE_EXPAND_FILL
	view.clip_contents=true
	body.add_child(view)
	var footer:=HBoxContainer.new()
	footer.alignment=BoxContainer.ALIGNMENT_END
	footer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.add_child(footer)
	var hint:=PanelContainer.new()
	hint.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var hint_skin:=UI.box(Color("d8eaff"),Color.TRANSPARENT,15,6)
	hint_skin.set_border_width_all(0)
	hint_skin.shadow_size=0
	hint.add_theme_stylebox_override("panel",hint_skin)
	footer.add_child(hint)
	var hint_text:=UI.inline_label("",14,true)
	hint_text.text="Scroll to zoom"
	hint_text.language="en"
	hint_text.add_theme_font_override("font",UI.font(true,"en"))
	hint_text.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hint.add_child(hint_text)
	if visible:close_button.grab_focus()

func open_popup() -> void:
	show()
	if is_instance_valid(close_button):close_button.grab_focus()

func close_popup() -> void:
	if keep_on_close:hide()
	else:queue_free()

func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close_popup()
		get_viewport().set_input_as_handled()
