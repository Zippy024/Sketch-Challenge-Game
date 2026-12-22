extends "res://Levels/Level4/Level4.gd"
const Hoods=preload("res://Levels/Level6/HoodProducts.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
const SourceOptions=preload("res://Levels/Level6/SourceOptions.gd")
var _configuration_list:VBoxContainer
var _configuration_rebuild_pending:bool=false
var configuration:Dictionary={}
var in_room:bool=false
var reference_index:int=0
var _summary:Label
var _selection_summary:VBoxContainer
var _configuration_count:Label
var _next:Button
var _config_scroll:ScrollContainer
var _reference_picture:TextureRect
const ConfigRules=preload("res://Levels/Level6/ConfiguratorRules.gd")
const SESSION="user://level10_testing.cfg"

func _process(delta:float) -> void:
 if in_room:super._process(delta)
 else:_elapsed+=maxf(0.0,delta)

func _configure_model(model:Control) -> void:
 model.configuration=configuration.duplicate()
 if not preload("res://Levels/Level6/HoodCompatibility.gd").allowed(configuration,model.choices[2]):model.choices[2]=""
 if model.choices[3].is_empty() and not Mission.options(3,configuration).is_empty():model.choices[3]=Mission.options(3,configuration)[0][0]
func _create_technical_drawing() -> Control:
 var drawing:=preload("res://Levels/Level6/TechnicalDrawing.gd").new()
 drawing.configuration=configuration.duplicate()
 return drawing
func _set_front_3d_pose() -> void:
 if not is_instance_valid(_review_model):return
 var kind:int=int(configuration.get("layout",0))
 _review_model.yaw=PI*.5 if kind==3 else (.65 if kind==1 else .22)
 _review_model.pitch=.42 if kind==3 else (.32 if kind==1 else .16)
 _review_model._update_camera()
func _feedback_anchors_for(model:Control) -> Array[Vector2]:
 var spec:Dictionary=model.specification
 var geometry=preload("res://Levels/Level6/LayoutGeometry.gd")
 var sink:Vector2=geometry.fixture_point(spec,"sink");var stove:Vector2=geometry.fixture_point(spec,"stove")
 var points:Array=[Vector3(sink.x,spec.height,sink.y),Vector3(sink.x,spec.height+.2,sink.y),Vector3(stove.x,spec.height+1.1,stove.y),Vector3(stove.x,spec.height,stove.y),Vector3(0,spec.height,.2),Vector3(.2,.5,spec.depth*.5),Vector3(spec.maximum.x+.25,0,spec.maximum.y+.25),Vector3(.6,.4,spec.depth*.5)]
 var anchors:Array[Vector2]=[]
 for point in points:anchors.append(model.camera.unproject_position(point))
 var upper_point:=Vector3(stove.x,model.upper_band.top-.12,stove.y)
 var upper_mesh:Node=model._groups[7].find_child("UpperDoor",true,false)
 if upper_mesh is MeshInstance3D:upper_point=upper_mesh.global_transform*upper_mesh.get_aabb().get_center()
 var main:Dictionary=spec.runs[0]
 var dw:Vector2=geometry.point_on(main,Vector2(-main.length*.5+float(main.modules[0])+.225,main.depth*.5))
 var positions:Dictionary={"layout":points[0],"details":upper_point,"plan":points[4],"depth":points[4],"floor":Vector3(dw.x,.3,dw.y),"unit":Vector3(dw.x,.18,dw.y),"sink":points[0],"a":Vector3(sink.x,.08,sink.y),"b":Vector3(stove.x,.08,stove.y),"upper":upper_point,"counter":points[4],"dishwasher":Vector3(dw.x,.55,dw.y),"heating":points[3],"width":points[3],"wall":Vector3(stove.x,spec.wall,stove.y)}
 for field in Mission.FIELDS:anchors.append(model.camera.unproject_position(positions[field[0]]))
 return anchors
func _stage_number() -> int:return 10
func _customer_prompt() -> String:
 return _tr("I'd like to renovate my kitchen. Please use the reference drawings to create the design I want.","ကျွန်မ မီးဖိုချောင်ကို ပြန်ပြင်ချင်လို့ ပေးထားတဲ့ ပုံစာရွက်တွေကို ကြည့်ပြီး လိုချင်တဲ့ပုံရအောင် ဆွဲပြပေးပါ။","キッチンをリフォームしたいので、参考図面を見ながら希望どおりのプランを作ってください。")
func _ready() -> void:
 _kitchen_model_script=preload("res://Levels/Level6/KitchenModel.gd")
 theme=UI.make_theme()
 Progress.open_stage(10,true)
 var restore_empty_hood:=false
 var file:=ConfigFile.new()
 if file.load(SESSION)==OK and file.get_value("attempt","revision",0)==4:
  configuration=file.get_value("attempt","configuration",{})
  var saved:Array=file.get_value("attempt","items",[])
  selections.assign(Catalog.migrate_choices(saved,7))
  restore_empty_hood=saved.size()>2 and saved[2]==""
  if saved.size()>2 and Hoods.EXTRA.has(saved[2]):selections[2]=saved[2]
  _mistakes=int(file.get_value("attempt","mistakes",0))
 if selections[2]!="__not_applicable__" and not selections[2].is_empty() and not preload("res://Levels/Level6/HoodCompatibility.gd").allowed(configuration,selections[2]):selections[2]=""
 _ensure_default_configuration();_ensure_default_items(restore_empty_hood)
 _build()
func _equipment_unavailable_reason(category:int,option_id:String) -> String:
 if category!=2 or preload("res://Levels/Level6/HoodCompatibility.gd").allowed(configuration,option_id):return ""
 var mount:String=preload("res://Levels/Level6/LayoutGeometry.gd").describe(configuration).hood_mount
 if mount=="side":return _tr("Side-wall hood required.","ဘေးနံရံကပ် Hood လိုအပ်ပါသည်။","サイド取付タイプが必要です。")
 if mount=="ceiling":return _tr("Ceiling-mounted hood required.","မျက်နှာကြက်ကပ် Hood လိုအပ်ပါသည်။","天井取付タイプが必要です。")
 if mount=="none":return _tr("No hood in this layout.","ဤပုံစံတွင် Hood မပါပါ။","このプランにフードはありません。")
 return _tr("Rear-wall hood required.","နောက်နံရံကပ် Hood လိုအပ်ပါသည်။","背面壁取付タイプが必要です。")
func _valid_option(category:int,option_id:String) -> bool:
 if category==2 and _stage_number()==10:
  return preload("res://Levels/Level6/HoodCompatibility.gd").allowed(configuration,option_id)
 return super._valid_option(category,option_id)

func _option_preview(category:int,option:Array) -> TextureRect:
 if category!=2 or not Hoods.EXTRA.has(option[0]):return super._option_preview(category,option)
 var art:=TextureRect.new()
 art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 art.mouse_filter=Control.MOUSE_FILTER_IGNORE
 art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 art.texture=Hoods.thumbnail(option[0])
 return art

func _equipment_options(category:int) -> Array:return Mission.options(category,configuration)
func _option_label(option:Array) -> String:
 var id:String=str(option[0])
 if id.begins_with("rh") or id.begins_with("es") or id.begins_with("gs"):return str(option[1]).split(" ")[0]
 return Catalog.display_name(option,Progress.get_language())
func _reference_texture() -> Texture2D:
 var file:String="FloorPlan.png" if reference_index==0 else ("KitchenDrawing.png" if reference_index==1 else ("RequestJP.png" if Progress.get_language()=="jp" else "RequestEN.png"))
 return load("res://Levels/Level6/Assets/"+file)
func _add_reference_tabs(parent:Node) -> void:
 var tabs:=HFlowContainer.new()
 tabs.name="Stage10ReferenceTabs"
 parent.add_child(tabs)
 parent.move_child(tabs,1)
 for i in 3:
  tabs.add_child(UI.button(["Floor Plan","2D Drawing","Customer Request"][i],_change_reference.bind(i),i==reference_index,0,13))

func _change_reference(index:int) -> void:
 reference_index=index
 var tabs:=find_child("Stage10ReferenceTabs",true,false)
 if tabs:
  for i in 3:UI.style_button(tabs.get_child(i),i==index,13)
 var picture:TextureRect=find_child("EquipmentReferencePlan",true,false) as TextureRect if in_room else _reference_picture
 if is_instance_valid(picture):picture.texture=_reference_texture()
func _ensure_default_configuration() -> void:
 for field in Mission.FIELDS:
  if not configuration.has(field[0]):configuration[field[0]]=field[3]
 var details:Array=SourceOptions.details(int(configuration.layout))
 if not SourceOptions.valid(details,int(configuration.details)) and not details.is_empty():configuration.details=int(details[0][0])
 var plans:Array=SourceOptions.plans(configuration)
 if not SourceOptions.valid(plans,int(configuration.plan)) and not plans.is_empty():configuration.plan=int(plans[0][0])
 for field in Mission.FIELDS:
  var allowed:Array=ConfigRules.choices(str(field[0]),configuration)
  if not allowed.is_empty() and int(configuration[field[0]]) not in allowed:
   configuration[field[0]]=int(field[3]) if int(field[3]) in allowed else int(allowed[0])
 configuration.unit=1 if int(configuration.floor)==1 else 0
func _ensure_default_items(keep_empty_hood:bool=false) -> void:
 _sync_applicable_items()
 for category in Mission.required_categories(configuration):
  var options:Array=Mission.options(category,configuration)
  if category==2 and selections[2].is_empty() and keep_empty_hood:continue
  if not options.is_empty() and (selections[category].is_empty() or not selections[category] in options.map(func(option:Array):return str(option[0]))):selections[category]=str(options[0][0])
func _build() -> void:
 set_anchors_and_offsets_preset(PRESET_FULL_RECT)
 if in_room:
  super._build()
  var back:=UI.button(_tr("← Configuration","← ပြင်ဆင်ရန်","← 設定"),_back_to_configuration)
  back.size_flags_horizontal=SIZE_SHRINK_END
  _model_host.add_child(back);_model_host.move_child(back,0)
  var plan=find_child("EquipmentReferencePlan",true,false)
  if plan!=null:
   var brief:=plan.get_parent().get_parent()
   brief.get_node("ReferencePlanHeading").text="Reference Plan"
   _add_reference_tabs(brief)
  return
 var previous_text:String=_customer_question.text if is_instance_valid(_customer_question) else ""
 var previous_shown:int=_customer_question.visible_characters if is_instance_valid(_customer_question) else 0
 if _question_reveal!=null:_question_reveal.kill()
 if is_instance_valid(_voice):_voice.stop()
 _voice=null
 for child in get_children():remove_child(child);child.queue_free()
 var page:=UI.page(self,_stage_number(),_tr("Kitchen configuration","မီးဖိုချောင်ပုံစံ ရွေးချယ်ခြင်း","キッチンの設定"),_open_game_menu,_change_lang,_retry)
 var split:=UI.workspace_split(page)
 var left:=VBoxContainer.new();left.size_flags_horizontal=SIZE_EXPAND_FILL;left.size_flags_stretch_ratio=4;split.add_child(left)
 var customer:=UI.customer(left)
 customer.question.text=UI.bullet_text(_customer_prompt())
 _customer_question=customer.question
 _question_reveal=_reveal_caption(customer.question,previous_shown if previous_text==customer.question.text else 0)
 var reference:=UI.card_stack(left,true)
 var heading:=UI.label("Reference Plan",18,true)
 UI.reference_heading(heading)
 reference.add_child(heading)
 _add_reference_tabs(reference)
 var frame:=PanelContainer.new()
 frame.size_flags_vertical=Control.SIZE_EXPAND_FILL
 frame.add_theme_stylebox_override("panel",UI.reference_surface())
 reference.add_child(frame)
 var picture:=TextureRect.new();_reference_picture=picture;picture.texture=_reference_texture();picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;picture.size_flags_vertical=SIZE_EXPAND_FILL;picture.custom_minimum_size.y=180;frame.add_child(picture)
 picture.gui_input.connect(func(event:InputEvent):
  if event is InputEventMouseButton and event.pressed:_open_reference())
 var middle:=UI.card_stack(split,true);middle.get_parent().size_flags_stretch_ratio=8
 middle.add_child(UI.label(_tr("Select from the pictures","ပုံများကိုကြည့်ပြီး ရွေးပါ","画像を見て選択"),21,true))
 _config_scroll=ScrollContainer.new();_config_scroll.size_flags_vertical=SIZE_EXPAND_FILL;_config_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;middle.add_child(_config_scroll)
 var list:=VBoxContainer.new();list.size_flags_horizontal=SIZE_EXPAND_FILL;list.add_theme_constant_override("separation",14);_config_scroll.add_child(list);_configuration_list=list
 for field in Mission.FIELDS:_add_field(list,field)
 var footer:=HBoxContainer.new();middle.add_child(footer)
 _summary=UI.label("",13);_summary.size_flags_horizontal=SIZE_EXPAND_FILL;footer.add_child(_summary)
 _next=UI.button("Next → 3D Room",_enter_room,true);footer.add_child(_next)
 var right:=UI.card_stack(split,true);right.get_parent().size_flags_stretch_ratio=3
 right.custom_minimum_size.x=230;right.name="ConfigurationSelectedItems"
 right.add_child(UI.label(_tr("Selected Items","ရွေးထားသော အချက်များ","選択内容"),20,true))
 _configuration_count=UI.label("",14,true);right.add_child(_configuration_count)
 var summary_scroll:=ScrollContainer.new();summary_scroll.size_flags_vertical=SIZE_EXPAND_FILL;summary_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;right.add_child(summary_scroll)
 _selection_summary=VBoxContainer.new();_selection_summary.size_flags_horizontal=SIZE_EXPAND_FILL;_selection_summary.add_theme_constant_override("separation",10);summary_scroll.add_child(_selection_summary)
 _update_summary()
func _add_field(parent:Control,field:Array) -> void:
 if not SourceOptions.field_visible(str(field[0]),configuration):return
 if field[0]=="wall":return
 var card:=UI.card_stack(parent)
 card.name="ConfigurationSection_"+str(field[0])
 card.add_child(UI.label(str(Mission.FIELDS.find(field)+1).pad_zeros(2)+"  "+SourceOptions.field_name(str(field[0]),str(field[1]),Progress.get_language()),17,true))
 if str(field[4]).is_empty():
  var dropdown:=OptionButton.new();dropdown.name="Configuration_"+field[0];dropdown.add_item("— Select —");dropdown.set_item_id(0,-1)
  dropdown.custom_minimum_size=Vector2(240,38);dropdown.size_flags_horizontal=SIZE_SHRINK_BEGIN
  dropdown.add_theme_stylebox_override("normal",UI.box(Color.WHITE,UI.EDGE,6,8));dropdown.add_theme_stylebox_override("hover",UI.box(Color("e1f3ff"),UI.TEAL,6,8));dropdown.add_theme_color_override("font_color",Color("12314c"));dropdown.add_theme_color_override("font_hover_color",Color("12314c"))
  dropdown.get_popup().add_theme_stylebox_override("panel",UI.box(Color.WHITE,UI.EDGE,6,8));dropdown.get_popup().add_theme_color_override("font_color",Color("12314c"))
  var allowed:Array=ConfigRules.choices(str(field[0]),configuration)
  for index in range(field[2].size()):
   if not allowed.is_empty() and index not in allowed:continue
   dropdown.add_item(("650 × 650 mm" if field[0]=="depth" and int(configuration.get("layout",0))==1 and index==0 else str(field[2][index])),index)
  dropdown.selected=dropdown.get_item_index(int(configuration.get(field[0],-1)))
  dropdown.disabled=false
  dropdown.item_selected.connect(func(row:int):_choose(field[0],dropdown.get_item_id(row)))
  card.add_child(dropdown)
  if field[0]=="a" and int(configuration.get("a",-1))==26:
   var limits:=ConfigRules.custom_a_range(configuration)
   var custom:=SpinBox.new();custom.name="Configuration_custom_a";custom.min_value=limits.x;custom.max_value=limits.y;custom.step=10;custom.suffix=" mm";custom.value=configuration.get("a_mm",2550);card.add_child(custom)
   custom.value_changed.connect(func(value:float):configuration.a_mm=roundi(value);_save_session();_update_summary())
  return
 var options:Array=SourceOptions.entries(field,configuration)
 if options.size()==1 and int(options[0][0])==3 and field[0]=="plan":
  var unavailable:=TextureRect.new();unavailable.texture=SourceOptions.texture_for("plan-na","plan",3,configuration);unavailable.custom_minimum_size=Vector2(180,130);unavailable.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;unavailable.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;unavailable.size_flags_horizontal=SIZE_SHRINK_BEGIN;card.add_child(unavailable)
  card.add_child(UI.label(_tr("Cannot select","ရွေးချယ်၍မရပါ","選択できません"),13))
  return
 var hint:String=SourceOptions.instruction_hint(str(field[0]),Progress.get_language())
 if not hint.is_empty():card.add_child(UI.label(hint,14))
 var tile_width:float=170.0 if field[0] in ["layout","details"] else 180.0
 var grid:=GridContainer.new();grid.columns=mini(options.size(),3);grid.size_flags_horizontal=SIZE_SHRINK_BEGIN;grid.add_theme_constant_override("h_separation",8);grid.add_theme_constant_override("v_separation",8);card.add_child(grid)
 card.resized.connect(func():grid.columns=maxi(1,mini(mini(options.size(),3),int((card.size.x+8.0)/(tile_width+8.0)))))
 for option in options:
  var value:int=int(option[0])
  var button:=Button.new();button.name="Configuration_%s_%d"%[field[0],value];button.toggle_mode=true;button.button_pressed=configuration.get(field[0],-1)==value;button.size_flags_horizontal=SIZE_EXPAND_FILL;button.custom_minimum_size=Vector2(tile_width,238 if field[0]=="floor" else (210 if field[0]=="width" else 172))
  button.add_theme_stylebox_override("normal",UI.box(Color.WHITE,UI.EDGE,10,6));button.add_theme_stylebox_override("pressed",UI.box(Color("e1f3ff"),UI.TEAL,10,6));grid.add_child(button)
  if field[0]=="unit":button.mouse_filter=MOUSE_FILTER_IGNORE;button.focus_mode=Control.FOCUS_NONE
  if field[0]=="width" and not ConfigRules.legal("width",value,configuration):
   button.disabled=true
   button.add_theme_stylebox_override("disabled",UI.box(Color("eef3f7"),Color("c4d2dc"),10,6))
   button.tooltip_text=_tr("Not compatible with the selected plan or layout.","ရွေးထားသော Plan သို့မဟုတ် Layout နှင့် မကိုက်ညီပါ။","選択したプラン・レイアウトには対応していません。")
  button.pressed.connect(func():
   _choose(field[0],value)
   for peer in grid.get_children():peer.button_pressed=peer==button)
  var stack:=VBoxContainer.new();stack.mouse_filter=MOUSE_FILTER_IGNORE;button.add_child(stack);stack.set_anchors_and_offsets_preset(PRESET_FULL_RECT);stack.offset_left=6;stack.offset_right=-6;stack.offset_top=6;stack.offset_bottom=-6
  var art:=TextureRect.new();art.name="SourceIllustration_"+field[0]+"_"+str(value);art.mouse_filter=MOUSE_FILTER_IGNORE;art.custom_minimum_size.y=118;art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
  art.texture=SourceOptions.texture_for(str(option[2]),str(field[0]),value,configuration);stack.add_child(art)
  var caption:=UI.label(SourceOptions.display_name(str(option[1]),Progress.get_language()),13);caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;caption.mouse_filter=MOUSE_FILTER_IGNORE;stack.add_child(caption)
  var detail:String=SourceOptions.option_hint(str(field[0]),value,Progress.get_language())
  if not detail.is_empty():
   var explanation:=UI.label(detail,12);explanation.set_meta("locale_ignore",true);explanation.mouse_filter=MOUSE_FILTER_IGNORE;explanation.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;stack.add_child(explanation)

func _choose(key:String,index:int) -> void:
 configuration[key]=index
 if key=="a" and index==26:
  var limits:=ConfigRules.custom_a_range(configuration)
  configuration.a_mm=clampi(int(configuration.get("a_mm",2550)),limits.x,limits.y)
 _last_result.clear();_pending_review_categories.clear();_feedback_cache_key="";_feedback_texture=null
 if key=="layout":
  _review_pose={}
  configuration.erase("details");configuration.erase("plan")
 if key=="details":configuration.erase("plan")
 if not configuration.has("wall"):configuration.wall=1
 var details:Array=SourceOptions.details(int(configuration.get("layout",0)))
 if configuration.has("details") and not SourceOptions.valid(details,int(configuration.details)):configuration.erase("details")
 var plans:Array=SourceOptions.plans(configuration)
 if plans.size()==1:configuration.plan=int(plans[0][0])
 elif configuration.has("plan") and not SourceOptions.valid(plans,int(configuration.plan)):configuration.erase("plan")
 for field in Mission.FIELDS:
  var allowed:Array=ConfigRules.choices(str(field[0]),configuration)
  if allowed.is_empty():continue
  if configuration.has(field[0]) and int(configuration[field[0]]) not in allowed:configuration.erase(field[0])
  if allowed.size()==1 and field[0] in ["depth","b","upper","dishwasher"]:configuration[field[0]]=int(allowed[0])
 _ensure_default_configuration()
 configuration.unit=1 if int(configuration.get("floor",0))==1 else 0
 if key in ["layout","details","floor","plan","heating","width","a"] and not _configuration_rebuild_pending:
  _configuration_rebuild_pending=true;_rebuild_configuration.call_deferred()
 _sync_applicable_items()
 if key in ["heating","width","plan"] and not selections[3].is_empty() and selections[3]!="__not_applicable__":
  var allowed:=Mission.options(3,configuration).map(func(option:Array):return option[0])
  if selections[3] not in allowed:selections[3]=""
 if selections[2]!="__not_applicable__" and not selections[2].is_empty() and not preload("res://Levels/Level6/HoodCompatibility.gd").allowed(configuration,selections[2]):selections[2]=""
 _ensure_default_items(true)
 _save_session();_update_summary()
func _rebuild_configuration() -> void:
 var scroll_y:int=_config_scroll.scroll_vertical if is_instance_valid(_config_scroll) else 0
 _configuration_rebuild_pending=false
 if not is_instance_valid(_configuration_list):return
 for child in _configuration_list.get_children():_configuration_list.remove_child(child);child.queue_free()
 for field in Mission.FIELDS:_add_field(_configuration_list,field)
 _update_summary()
 _config_scroll.set_deferred("scroll_vertical",scroll_y)
func _update_summary() -> void:
 var missing:PackedStringArray=[]
 var selected_count:int=0
 if is_instance_valid(_selection_summary):
  for child in _selection_summary.get_children():_selection_summary.remove_child(child);child.queue_free()
 for field in Mission.FIELDS:
  var key:String=str(field[0])
  if key=="wall":continue
  var title:String=SourceOptions.field_name(key,str(field[1]),Progress.get_language())
  var id:int=int(configuration.get(key,-1))
  var valid:bool=id>=0 and id<field[2].size() and ConfigRules.legal(key,id,configuration)
  var value:String=str(field[2][id]) if valid else ""
  if key in ["details","plan","width"] and valid:
   valid=false
   for option in SourceOptions.entries(field,configuration):
    if int(option[0])==id:value=str(option[1]);valid=true;break
  if key=="a" and id==26:
   valid=ConfigRules.custom_a_valid(configuration)
   value=str(configuration.get("a_mm",0))+" mm"
  if key=="unit":
   valid=configuration.has("floor")
   value=ConfigRules.unit_name(configuration) if valid else _tr("Automatic after Floor Unit","Floor Unit ရွေးပြီး အလိုအလျောက်သတ်မှတ်မယ်","フロアユニット選択後に自動設定")
  elif not valid:missing.append(title)
  else:selected_count+=1
  if not valid and key!="unit":value=_tr("Not selected","မရွေးရသေးပါ","未選択")
  value=SourceOptions.display_name(value,Progress.get_language())
  if is_instance_valid(_selection_summary):
   var row:=VBoxContainer.new();row.add_theme_constant_override("separation",3);_selection_summary.add_child(row)
   row.add_child(UI.label(title,12,true))
   var label:=UI.label(value,13);label.name="SelectionSummary_"+key;label.add_theme_color_override("font_color",Color("19715c") if valid else Color("bd493f"));row.add_child(label)
   var rule:=HSeparator.new();row.add_child(rule)
 var fit:String=Mission.fit_message(configuration) if missing.is_empty() else ""
 if not ConfigRules.custom_a_valid(configuration):fit="Adjust the custom width within the permitted range, in 10 mm steps."
 if is_instance_valid(_configuration_count):_configuration_count.text=_tr("Selected: %d / %d","ရွေးပြီး: %d / %d","選択済み: %d / %d")%[selected_count,Mission.FIELDS.size()-2]
 _summary.text=(_tr("Still to select: ","ရွေးရန်ကျန်: ","未選択: ")+" | ".join(missing.slice(0,2))+(" (+%d)"%(missing.size()-2) if missing.size()>2 else "")) if not missing.is_empty() else (fit if not fit.is_empty() else _tr("Ready for 3D Room","3D Room သို့ သွားနိုင်ပါပြီ","3Dへ進めます"))
 _summary.add_theme_color_override("font_color",Color("bd493f") if not missing.is_empty() or not fit.is_empty() else Color("19715c"))
 # Catalog coverage must not prevent previewing an otherwise valid kitchen.
 _next.disabled=not Mission.complete(configuration);_next.tooltip_text=fit
func _enter_room() -> void:
 if not Mission.complete(configuration):return
 _sync_applicable_items()
 if step not in Mission.required_categories(configuration):step=_first_unselected()
 in_room=true;_view_mode="3d";_review_pose={};_build();_save_session()
func _back_to_configuration() -> void:
 if _feedback_pending or _feedback_opening or _completion_pending:return
 in_room=false
 if is_instance_valid(_voice):_voice.stop()
 _build()
func _select(option_id:String) -> void:
 if step not in Mission.required_categories(configuration):return
 if step==2 and not preload("res://Levels/Level6/HoodCompatibility.gd").allowed(configuration,option_id):return
 if step==3 and option_id not in Mission.options(3,configuration).map(func(option:Array):return option[0]):return
 super._select(option_id)
func _save_session() -> void:
 var file:=ConfigFile.new();file.set_value("attempt","revision",4);file.set_value("attempt","configuration",configuration);file.set_value("attempt","items",selections);file.set_value("attempt","mistakes",_mistakes);file.save(SESSION)
func _open_reference() -> void:
 var overlay:=preload("res://Stage4Assets/ReferencePlanOverlay.gd").new();add_child(overlay);overlay.viewer.texture=_reference_texture();overlay.viewer.show_boundary=false;overlay.viewer.queue_redraw()
func _finish() -> void:
 if not _speech_ready or _feedback_pending or _feedback_opening or not _last_result.is_empty():return
 if _first_unselected()<Catalog.COUNT:
  _missing_prompt_requested=true;_update_completion();return
 _last_result=Mission.evaluate(configuration,selections)
 _feedback_history.append(bool(_last_result.correct))
 if _last_result.correct:Progress.complete(10)
 else:
  _mistakes+=1
 _save_session();_update_completion()
 _show_result(true)
 if not _last_result.correct:_queue_feedback()
func _feedback_configuration_entries() -> Array[Dictionary]:
 var entries:Array[Dictionary]=[]
 var shown:PackedStringArray=[]
 for error in _last_result.get("configuration",[]):
  if str(error) in shown:continue
  shown.append(str(error))
  var title:String=str(error);var selected:String="";var anchor_index:int=-1;var pin_label:String=str(error)
  for field in Mission.FIELDS:
   if str(field[1])!=str(error):continue
   var key:String=str(field[0]);title=SourceOptions.field_name(key,str(field[1]),Progress.get_language())
   anchor_index=8+Mission.FIELDS.find(field)
   pin_label={"layout":"Layout","details":"Wall Units","plan":"Plan","depth":"Depth","floor":"Base Units","unit":"Stocker","sink":"Sink Position","a":"Length A","b":"Length B","upper":"Wall Height","counter":"Counter Height","dishwasher":"Dishwasher","heating":"Heating","width":"Cooker Width","wall":"Room Height"}.get(key,str(error))
   var id:int=int(configuration.get(key,-1))
   if id>=0 and id<field[2].size():selected=SourceOptions.display_name(str(field[2][id]),Progress.get_language())
   if not str(field[4]).is_empty():
    for option in SourceOptions.entries(field,configuration):
     if int(option[0])==id:selected=SourceOptions.display_name(str(option[1]),Progress.get_language());break
   if key=="a" and id==26:selected=str(configuration.get("a_mm",0))+" mm"
   break
  var note:String=_tr("This setting differs from the reference documents. Please check again.","ဤရွေးချယ်မှုက ပေးထားသော ပုံစာရွက်များနှင့် လွဲနေပါတယ်။ ပြန်စစ်ပေးပါ။","この設定は参考資料と異なります。再確認してください。")
  if str(error)=="Floor Unit":note=_tr("Check the dishwasher opening movement and storage space below it.","ပန်းကန်ဆေးစက် တံခါးဖွင့်ပုံနဲ့ အောက်ဘက်သိုလှောင်နေရာကို ပြန်စစ်ပါ။","食洗機の開き方と下部収納スペースを確認してください。")
  entries.append({"title":title,"selected":selected,"note":note,"anchor_index":anchor_index,"pin_label":pin_label})
 return entries

func _resume_after_feedback() -> void:
 var edit_configuration:bool=not _last_result.get("configuration",[]).is_empty()
 super._resume_after_feedback()
 if edit_configuration:_back_to_configuration()

func _try_again() -> void:
 _clear_attempt_feedback()
 in_room=false;configuration=Mission.defaults();selections=Catalog.empty_choices();step=0
 _feedback_cache_key="";_feedback_texture=null;_feedback_anchor_cache.clear();_review_pose={}
 _ensure_default_items();_save_session();_build()
func _retry() -> void:
 _mistakes=0;_elapsed=0;_try_again()
func _open_game_menu() -> void:
 super._open_game_menu()
 if is_instance_valid(_pause_menu):_pause_menu.pause_level=_stage_number()
func _show_completion() -> void:
 var popup:=preload("res://StageCompleteOverlay.gd").new();popup.stage_index=10;popup.result_override={"stars":3 if _mistakes==0 else 2,"seconds":maxi(1,ceili(_elapsed)),"mistakes":_mistakes};popup.configure("","","Finish","Level Menu");popup.next_requested.connect(_go_levels);popup.levels_requested.connect(_go_levels);popup.home_requested.connect(_go_home);popup.retry_requested.connect(_retry);add_child(popup)

func _sync_applicable_items() -> void:
 var required:Array=Mission.required_categories(configuration)
 for category in range(8):
  if category not in required:selections[category]="__not_applicable__"
  elif selections[category]=="__not_applicable__":selections[category]=""
func _update_completion() -> void:
 super._update_completion()
 if not in_room:return
 var required:Array=Mission.required_categories(configuration)
 var selected:int=0
 for category in required:
  if not selections[category].is_empty():selected+=1
 if is_instance_valid(_progress_label):_progress_label.text="%d / %d"%[selected,required.size()]
 if is_instance_valid(_sidebar):
  for category in range(8):
   var button:=_sidebar.rail.get_node_or_null("EquipmentCategory%d"%category) as Button
   if button!=null:
    if category==2 and _stage_number()==10:button.visible=category in required
    button.disabled=category not in required
    if button.disabled:button.tooltip_text=_tr("Not applicable to this layout.","ဤပုံစံအတွက် မလိုအပ်ပါ။","このレイアウトでは使用しません。")
