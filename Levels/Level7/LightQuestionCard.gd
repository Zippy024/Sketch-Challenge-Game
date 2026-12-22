extends PanelContainer
## Editable, localized question card matching the pale blue reference layout.
signal picked(index:int)
signal drawing_requested
const UI=preload("res://KitchenUI.gd")
const Data=preload("res://Levels/Level7/DoorData.gd")
const Progress=preload("res://GameProgress.gd")
var question:Dictionary={}
var index:int=0
var display_number:int=1
var selected:int=-1
var reviewed:bool=false
var _field:LineEdit
var _answer_area:VBoxContainer
var _textures:Array[Texture2D]=[]
func _label(text:String,sz:int=15,bold:bool=false)->Label:
 var label:=UI.label(text,sz,bold,Color("103657"));label.set_meta("locale_ignore",true);label.text=text
 label.add_theme_font_override("font",UI.font_for_text(text,bold));label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 return label
func _tr(en:String,mm:String,jp:String)->String:return {"en":en,"mm":mm,"jp":jp}.get(Progress.get_language(),en)
func _ready()->void:
 var style:=UI.box(Color.WHITE,Color("c4dcf5"),12,16);style.shadow_size=0;add_theme_stylebox_override("panel",style)
 var stack:=VBoxContainer.new();stack.add_theme_constant_override("separation",12);add_child(stack)
 var heading:=PanelContainer.new();heading.add_theme_stylebox_override("panel",UI.box(Color("edf7ff"),Color("d6eafa"),10,10));stack.add_child(heading)
 var heading_row:=HBoxContainer.new();heading_row.add_theme_constant_override("separation",12);heading.add_child(heading_row)
 var badge:=_label("%02d/08"%display_number,20,true);badge.custom_minimum_size=Vector2(68,48);badge.autowrap_mode=TextServer.AUTOWRAP_OFF;badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;badge.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 badge.add_theme_color_override("font_color",Color.WHITE);badge.add_theme_stylebox_override("normal",UI.box(Color("176db7"),Color.TRANSPARENT,9,6));heading_row.add_child(badge)
 var title:=_label(Data.text(question.prompt,Progress.get_language()),16 if index==7 else 18,true);title.name="Stage8QuestionPrompt";title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;heading_row.add_child(title)
 var content:=HBoxContainer.new();content.size_flags_vertical=Control.SIZE_EXPAND_FILL;content.add_theme_constant_override("separation",14);stack.add_child(content)
 var illustrated:bool=index in [0,1,5,6,7]
 if illustrated:
  var art:=PanelContainer.new();art.name="Stage8IllustrationFrame";art.size_flags_horizontal=Control.SIZE_EXPAND_FILL;art.size_flags_vertical=Control.SIZE_EXPAND_FILL
  var border:=UI.box(Color.WHITE,Color("d4e5f6"),10,0);border.shadow_size=0;art.add_theme_stylebox_override("panel",border);content.add_child(art)
  var image_stack:=VBoxContainer.new();image_stack.add_theme_constant_override("separation",0);art.add_child(image_stack)
  if index==0:
   var toolbar:=PanelContainer.new();toolbar.add_theme_stylebox_override("panel",UI.box(Color("f0f7ff"),Color("d4e5f6"),0,8));image_stack.add_child(toolbar)
   var tools_row:=HBoxContainer.new();toolbar.add_child(tools_row)
   var drawing_label:=_label("▫  Drawing",11);drawing_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;tools_row.add_child(drawing_label);tools_row.add_child(_label("2LDK",11))
  if index==7:
   var conflict:=preload("res://Levels/Level7/DoorCounterConflict.gd").new();conflict.size_flags_vertical=Control.SIZE_EXPAND_FILL;image_stack.add_child(conflict)
  elif index==5:
   var drawing:=preload("res://Levels/Level7/QuizIllustrations.gd").new();drawing.question_id=question.id;drawing.size_flags_vertical=Control.SIZE_EXPAND_FILL;image_stack.add_child(drawing)
  else:
   var path:String={0:"reference-door-plan.png",1:"bedroom-placement.png",6:"person-five-feet.png",7:"kitchen-door-conflict.png"}[index]
   var texture:=load("res://Levels/Level7/Assets/"+path) as Texture2D;_textures.append(texture)
   var image:=TextureRect.new();image.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if index==6 else CanvasItem.TEXTURE_FILTER_LINEAR;image.texture=texture;image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
   image.size_flags_vertical=Control.SIZE_EXPAND_FILL;image.size_flags_horizontal=Control.SIZE_EXPAND_FILL;image.custom_minimum_size=Vector2(180,180);image_stack.add_child(image)
   if index==0:
    var zoom:=Button.new();zoom.name="Stage8DrawingZoomButton";zoom.flat=true;zoom.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    zoom.tooltip_text=_tr("Click to enlarge drawing","Drawing အကြီးချဲ့ကြည့်ရန် နှိပ်ပါ","クリックで図面を拡大");image.add_child(zoom);zoom.pressed.connect(func():drawing_requested.emit())
    var source:=_label("Source: comfyroom.jp · 2LDK floor plan",11);source.add_theme_stylebox_override("normal",UI.box(Color("f6faff"),Color("d4e5f6"),0,8));image_stack.add_child(source)
 _answer_area=VBoxContainer.new();_answer_area.name="Stage8AnswerOptions";_answer_area.add_theme_constant_override("separation",10);content.add_child(_answer_area)
 if illustrated:_answer_area.custom_minimum_size.x=175 if index==0 else (250 if index==7 else 215)
 else:_answer_area.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 _answer_area.add_child(_label(_tr("Choose an answer","အဖြေရွေးပါ","回答を選ぶ") if question.input=="choice" else _tr("Enter your answer","အဖြေဖြည့်ပါ","回答を入力"),14,true))
 if index in [3,4]:
  var equation:=_label("3400 mm = ? inches" if index==3 else "10 mm  ?  1 inch",28,true);equation.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;equation.custom_minimum_size.y=90;_answer_area.add_child(equation)
 if question.input=="choice":
  var choices:=GridContainer.new();choices.columns=2 if index==3 else (3 if index==4 else 1);choices.size_flags_horizontal=Control.SIZE_EXPAND_FILL;choices.add_theme_constant_override("h_separation",10);choices.add_theme_constant_override("v_separation",10);_answer_area.add_child(choices)
  for i in range(question.options.size()):
   var button:=Button.new();button.name="Stage8Option_%d"%i;button.size_flags_horizontal=Control.SIZE_EXPAND_FILL;button.custom_minimum_size.y=72 if index==0 else 60;button.set_meta("custom_surface",true);button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
   var chosen:bool=selected==i
   button.disabled=reviewed
   for state in ["normal","hover","pressed","focus","disabled"]:
    var stylebox:=UI.box(Color("e7f4ff") if chosen or state=="hover" else Color.WHITE,Color("1685d2") if chosen else Color("c5def6"),9,10);stylebox.shadow_size=3;stylebox.shadow_color=Color("b7d7ed");stylebox.shadow_offset=Vector2(0,3)
    if reviewed and i==int(question.correct):stylebox.bg_color=Color("edf8f2");stylebox.border_color=Color("53b18c")
    elif reviewed and chosen:stylebox.bg_color=Color("fff2f2");stylebox.border_color=Color("db8585")
    button.add_theme_stylebox_override(state,stylebox)
   button.text=Data.text(question.options[i].label,Progress.get_language())
   button.set_meta("locale_ignore",true);button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;button.alignment=HORIZONTAL_ALIGNMENT_CENTER if index==0 else HORIZONTAL_ALIGNMENT_LEFT
   button.add_theme_font_override("font",UI.font_for_text(button.text,true));button.add_theme_font_size_override("font_size",28 if index==0 else 14)
   for state in ["normal","hover","pressed","focus","disabled"]:
    var option_style:StyleBoxFlat=button.get_theme_stylebox(state).duplicate();option_style.content_margin_left=40 if index!=0 else 12;option_style.content_margin_right=25;button.add_theme_stylebox_override(state,option_style)
   var letter:=_label(char(65+i),12,true);letter.mouse_filter=Control.MOUSE_FILTER_IGNORE;letter.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;letter.add_theme_stylebox_override("normal",UI.box(Color("def1ff"),Color.TRANSPARENT,4,3));button.add_child(letter)
   var radio:=_label("●" if chosen else "○",15);radio.mouse_filter=Control.MOUSE_FILTER_IGNORE;button.add_child(radio)
   button.resized.connect(_position_option_marks.bind(button,letter,radio))
   for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_disabled_color"]:button.add_theme_color_override(state,Color("103657"))
   if index==7:
    button.custom_minimum_size.y=70;button.add_theme_font_size_override("font_size",13)
   button.pressed.connect(func():picked.emit(i));choices.add_child(button)
 else:
  if not illustrated:_answer_area.alignment=BoxContainer.ALIGNMENT_CENTER
  if index==6:
   var equation:=_label("5 ft = ? mm",28,true);equation.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;_answer_area.add_child(equation)
  if is_instance_valid(_field):_place_field()
func set_field(field:LineEdit)->void:
 _field=field
 if is_instance_valid(_answer_area):_place_field()
func _place_field()->void:
 _field.placeholder_text=_tr("Enter value","တန်ဖိုးဖြည့်ပါ","値を入力")
 _field.custom_minimum_size=Vector2(160,56);_field.add_theme_stylebox_override("normal",UI.box(Color("f5faff"),Color("70b4e6"),9,10));_field.add_theme_stylebox_override("focus",UI.box(Color.WHITE,Color("1685d2"),9,10))
 _field.add_theme_font_size_override("font_size",20);_field.alignment=HORIZONTAL_ALIGNMENT_CENTER
 if index==2:
  var center:=CenterContainer.new();_answer_area.add_child(center)
  var equation:=HBoxContainer.new();equation.add_theme_constant_override("separation",14);center.add_child(equation)
  var left:=_label("1 inch =",28,true);left.autowrap_mode=TextServer.AUTOWRAP_OFF;left.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;equation.add_child(left)
  _field.size_flags_horizontal=Control.SIZE_SHRINK_CENTER;_field.custom_minimum_size.x=230;_field.placeholder_text=_tr("Enter value","တန်ဖိုးဖြည့်ပါ","値を入力");equation.add_child(_field)
  var unit:=_label("mm",24,true);unit.autowrap_mode=TextServer.AUTOWRAP_OFF;unit.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;equation.add_child(unit)
 else:_answer_area.add_child(_field)

func _position_option_marks(button:Button,letter:Label,radio:Label)->void:
 letter.position=Vector2(7,7);letter.size=Vector2(25,22)
 radio.position=Vector2(button.size.x-23,button.size.y-25);radio.size=Vector2(18,20)
