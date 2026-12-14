extends ConfirmationDialog
const UI=preload("res://KitchenUI.gd")
var _language:String="en"
func _tr(en:String,mm:String,jp:String) -> String:
	return {"en":en,"mm":mm,"jp":jp}.get(_language,en)
func configure(stage:int,language:String) -> void:
	_language=language
	name="Stage%dRestartConfirmation"%stage
	stage=preload("res://GameProgress.gd").display_number(stage)
	borderless=true
	transparent_bg=true
	set_flag(Window.FLAG_TRANSPARENT,true)
	process_mode=Node.PROCESS_MODE_ALWAYS
	theme=UI.make_theme()
	var dialog_theme:=theme
	dialog_theme.default_font=UI.font(false,language)
	dialog_theme.default_font_size=16
	var surface:=UI.box(Color("f2f9ff"),Color("83b9e3"),16,20)
	surface.shadow_size=0
	dialog_theme.set_stylebox("panel","AcceptDialog",surface)
	dialog_theme.set_stylebox("panel","ConfirmationDialog",surface)
	var border:=UI.box(Color("e4f3ff"),Color("67aae0"),16,14)
	border.content_margin_top=40;border.shadow_size=8
	border.shadow_color=Color(0.05,0.18,0.3,0.18)
	dialog_theme.set_stylebox("embedded_border","Window",border)
	dialog_theme.set_stylebox("embedded_unfocused_border","Window",border)
	dialog_theme.set_color("title_color","Window",UI.INK)
	dialog_theme.set_color("title_unfocused_color","Window",UI.INK)
	dialog_theme.set_color("font_color","Label",UI.INK)
	dialog_theme.set_icon("close","Window",UI.icon("close"))
	title=_tr("Restart Stage %d?"%stage,"အစမှ ပြန်စမည်လား။","ステージ%dを最初からやり直しますか？"%stage)
	dialog_text=""
	get_label().hide()
	var content:=VBoxContainer.new()
	content.add_theme_constant_override("separation",14)
	content.custom_minimum_size=Vector2(470,0)
	var heading_row:=HBoxContainer.new()
	heading_row.add_theme_constant_override("separation",12)
	var badge:=PanelContainer.new()
	badge.add_theme_stylebox_override("panel",UI.box(Color("dfefff"),Color("b2d5ee"),10,8))
	var restart_icon:=TextureRect.new()
	restart_icon.texture=UI.icon("undo",28)
	restart_icon.custom_minimum_size=Vector2(28,28)
	restart_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	restart_icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	badge.add_child(restart_icon)
	heading_row.add_child(badge)
	content.add_child(heading_row)
	var heading:=Label.new()
	heading.text=title
	heading.add_theme_font_override("font",UI.font(true,language))
	heading.add_theme_font_size_override("font_size",22)
	heading_row.add_child(heading)
	var divider:=HSeparator.new()
	var rule:=StyleBoxLine.new()
	rule.color=Color("a8cce5");rule.thickness=1
	divider.add_theme_stylebox_override("separator",rule)
	content.add_child(divider)
	var message:=Label.new()
	message.name="RestartExplanation"
	message.text=_tr("Start Stage %d again? Your selections, mistake count and elapsed time will be reset."%stage,"Level %d ကို အစမှ ပြန်စပါမည်။ ရွေးထားသောပစ္စည်းများ၊ မှားခဲ့သောအကြိမ်ရေနှင့် ကစားချိန်ကို ရှင်းလင်းပါမည်။"%stage,"ステージ%dを最初からやり直します。選択した設備、間違えた回数、経過時間がリセットされます。"%stage)
	message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	message.custom_minimum_size=Vector2(438,0)
	var message_panel:=PanelContainer.new()
	message_panel.add_theme_stylebox_override("panel",UI.box(Color("e6f3ff"),Color("bad8ed"),10,16))
	message_panel.add_child(message)
	content.add_child(message_panel)
	add_child(content)
	get_ok_button().text=_tr("Restart","ပြန်စမည်","やり直す")
	get_cancel_button().text=_tr("Cancel","မပြန်စတော့ပါ","キャンセル")
	UI.style_button(get_ok_button(),true,16)
	UI.style_button(get_cancel_button(),false,16)
	get_ok_button().custom_minimum_size=Vector2(150,44)
	get_cancel_button().custom_minimum_size=Vector2(150,44)
	var actions:=HBoxContainer.new()
	actions.alignment=BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation",12)
	content.add_child(actions)
	get_cancel_button().reparent(actions)
	get_ok_button().reparent(actions)
