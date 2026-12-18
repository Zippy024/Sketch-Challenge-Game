extends Control
const UI=preload("res://KitchenUI.gd")
const Progress=preload("res://GameProgress.gd")
const SIZE=Vector2(500,350)
const HEADER="""<svg xmlns:xlink="http://www.w3.org/1999/xlink" xmlns="http://www.w3.org/2000/svg" width="656" height="169" viewBox="0 0 656 169">
 <defs><linearGradient id="b"><stop stop-color="#073f9f"/><stop offset="1" stop-color="#009fee"/></linearGradient><pattern id="grid" width="22" height="22" patternUnits="userSpaceOnUse"><path d="M22 0H0V22" fill="none" stroke="#fff" opacity=".13"/></pattern>
 <path id="head" d="M0 28Q0 0 28 0H628Q656 0 656 28V119Q328 209 0 119Z"/></defs>
 <use xlink:href="#head" fill="#c4ebff" transform="translate(0 5)"/><use xlink:href="#head" fill="url(#b)"/><use xlink:href="#head" fill="url(#grid)"/>
 <g stroke="#a9eaff" fill="none" stroke-width="1.8" opacity=".7" stroke-linejoin="round">
 <path d="M24 108H188M33 107V77H178V107M29 77H182V72H29ZM74 107V77M121 77V107M124 91H178M131 84H140M131 98H140M68 85V92M81 85V92M32 23H72V58H32ZM72 23H112V58H72ZM65 46V51M79 46V51M140 22H158V43L173 54H125L140 43ZM140 43H158M130 70H167M47 71V64Q47 57 55 64V67"/>
 <path d="M468 108H632M478 107V73H562V107M475 73V69H565V73ZM520 73V108M515 80V89M525 80V89M481 25H561V51H481ZM521 25V51M514 43H528M573 108V26Q573 22 577 22H616Q620 22 620 26V108ZM573 55H620M580 39V47M580 63V78M491 68V60H514V68M489 60H516M500 57H505"/>
 </g>
 <g fill="#ffda55"><path d="M236 31l3 9 9 3-9 3-3 9-3-9-9-3 9-3Z"/><path d="M418 75l3 8 8 3-8 3-3 8-3-8-8-3 8-3Z"/></g>
 <g fill="#fff"><circle cx="253" cy="90" r="3"/><circle cx="403" cy="31" r="3"/></g><g fill="#fff" transform="translate(43 0) scale(.869 1)"><circle cx="328" cy="66" r="47" stroke="#77dfff" stroke-width="4"/>
 <path d="M306 58A24 24 0 1 1 306 76M306 42V59H323" stroke="#006dee" stroke-linecap="round" stroke-linejoin="round" fill="none" stroke-width="6"/></g>
 </svg>"""
var card:=Control.new()
var retry:Callable
var previous_focus:Control
var was_paused:bool
var lang:String

static func present(parent:Control,stage:int,action:Callable) -> void:
 if parent.has_node("RestartConfirmation"):return
 var popup=load("res://Stage4Assets/RestartConfirmation.gd").new()
 popup.name="RestartConfirmation"
 popup.process_mode=Node.PROCESS_MODE_ALWAYS
 popup.retry=action
 popup.previous_focus=parent.get_viewport().gui_get_focus_owner()
 popup.was_paused=parent.get_tree().paused
 parent.add_child(popup)
 parent.get_tree().paused=true
 popup.build(Progress.display_number(stage))

func _tr(en:String,mm:String,jp:String) -> String:
 return {"mm":mm,"jp":jp}.get(lang,en)

func _put(node:Control,rect:Rect2) -> void:
 card.add_child(node)
 node.position=rect.position
 node.size=rect.size

func _panel(rect:Rect2,fill:String,radius:int) -> void:
 var panel:=Panel.new()
 var style:=StyleBoxFlat.new()
 style.bg_color=Color(fill)
 style.set_corner_radius_all(radius)
 style.corner_detail=32
 panel.add_theme_stylebox_override("panel",style)
 _put(panel,rect)

func _caption(value:String,rect:Rect2,points:int,ink:String,bold:=true) -> Label:
 var label:=UI.inline_label(value,points,bold)
 label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 label.add_theme_color_override("font_color",Color(ink))
 _put(label,rect)
 return label

func _fit() -> void:
 var factor:=minf(1.0,minf(size.x/(SIZE.x+24),size.y/(SIZE.y+24)))
 card.scale=Vector2.ONE*factor
 card.position=((size-SIZE*factor)*0.5).round()

func build(stage:int) -> void:
 lang=Progress.get_language()
 set_meta("locale_ignore",true)
 z_index=200
 theme=UI.make_theme()
 set_anchors_and_offsets_preset(PRESET_FULL_RECT)
 var shade:=ColorRect.new()
 shade.color=Color("092647a8")
 add_child(shade)
 shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
 add_child(card)
 card.size=SIZE
 resized.connect(_fit)
 _fit()
 _panel(Rect2(Vector2.ZERO,SIZE),"ffffff",23)
 var art:=Image.new()
 art.load_svg_from_string(HEADER,2)
 art.generate_mipmaps()
 var banner:=TextureRect.new()
 banner.texture=ImageTexture.create_from_image(art)
 banner.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 banner.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 _put(banner,Rect2(0,0,500,112))
 _panel(Rect2(193,87,114,32),"ffdf61",16)
 _caption(_tr("Stage %02d","အဆင့် %02d","ステージ %02d")%stage,Rect2(193,87,114,32),15,"0a3267").name="RestartStage"
 _caption(_tr("Restart this stage?","အစကနေ ပြန်စမလား။","最初からやり直しますか？"),Rect2(8,123,484,44),22,"092e60")
 _caption(_tr("Restarting will reset the following:","ပြန်စရင် အောက်ပါအချက်တွေကို ရှင်းလင်းပါမယ်။","以下の内容がリセットされます。"),Rect2(6,168,488,34),16,"425e7f",false).name="RestartExplanation"
 var items:=[_tr("Progress","ဖြေထားသမျှ","進行状況"),_tr("Mistakes","အမှားအရေအတွက်","ミス回数"),_tr("Elapsed time","ကစားချိန်","経過時間")]
 for i in 3:
  var rect:=Rect2(19+156*i,211,150,48)
  _panel(rect,["eaf5ff","fff2eb","fff8df"][i],12)
  var ink:String=["096bc5","c44b24","936000"][i]
  var icon:=TextureRect.new()
  if i==2:
   var clock:=Image.new()
   clock.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24"><g fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 6V12L16 15"/></g></svg>',4)
   clock.generate_mipmaps()
   icon.texture=ImageTexture.create_from_image(clock)
  else:icon.texture=UI.icon("pencil" if i==0 else "close",20)
  icon.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
  icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
  icon.modulate=Color(ink)
  _put(icon,Rect2(rect.position.x+7,226,18,18))
  _caption(items[i],Rect2(rect.position.x+25,211,122,48),14,ink)
 var cancel:=UI.button(_tr("Keep playing","ဆက်ကစားမယ်","続ける"),_finish.bind(false),false,0,16)
 var confirm:=UI.button(_tr("Restart","အစကနေ ပြန်စမယ်","やり直す"),_finish.bind(true),true,0,16)
 cancel.name="CancelRestart"
 confirm.name="ConfirmRestart"
 for button in [cancel,confirm]:
  button.focus_mode=FOCUS_ALL
  button.add_theme_stylebox_override("focus",StyleBoxEmpty.new())
  button.add_theme_color_override("font_focus_color",Color("005ac5") if button==cancel else Color("ffe87d"))
  button.set_meta("smooth_capsule",true)
  _put(button,Rect2(19 if button==cancel else 257,280,224,50))
 cancel.grab_focus()

func _input(event:InputEvent) -> void:
 if event.is_action_pressed("ui_cancel"):
  get_viewport().set_input_as_handled()
  _finish(false)

func _finish(confirmed:bool) -> void:
 if not is_inside_tree():return
 get_tree().paused=was_paused
 get_parent().remove_child(self)
 queue_free()
 if confirmed and retry.is_valid():retry.call()
 elif is_instance_valid(previous_focus):previous_focus.grab_focus()
