extends Control
const UI=preload("res://KitchenUI.gd")
const Look=preload("res://StagePickerStyle.gd")
const Progress=preload("res://GameProgress.gd")
const Rating=preload("res://StageRating.gd")
var _pill: Panel
var _groups: Array[Control]=[]
var _divider: ColorRect
func _ready() -> void:
 name="HomeStageProgress";mouse_filter=Control.MOUSE_FILTER_IGNORE
 _pill=Panel.new();_pill.name="HomeProgressCombinedPill";_pill.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(_pill)
 _divider=ColorRect.new();_divider.name="HomeProgressDivider";_divider.color=Color("79bacc");_divider.mouse_filter=Control.MOUSE_FILTER_IGNORE;_pill.add_child(_divider)
 var total=0
 for stage in range(1,4):total+=int(Rating.best(stage).get("stars",0))
 for i in range(2):
  var tile=Control.new();tile.name="HomeBestStars" if i==0 else "HomeLastPlayed";tile.mouse_filter=Control.MOUSE_FILTER_IGNORE;_pill.add_child(tile);_groups.append(tile)
  var icon=TextureRect.new();icon.name="ProgressIcon";icon.texture=UI.icon("star" if i==0 else "plan",96);icon.modulate=Color("f4b71b") if i==0 else UI.TEAL;icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;icon.mouse_filter=Control.MOUSE_FILTER_IGNORE;tile.add_child(icon)
  var caption=UI.inline_label("",20 if i==0 else 12,true);caption.name="ProgressCaption";caption.add_theme_color_override("font_color",Color("0b285e"));caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;tile.add_child(caption)
  if i==0:caption.text="%d / 9 Stars"%total;tile.set_meta("stars",total)
  else:
   var stage=Progress.resume_stage() if Progress.has_session() else 0;tile.set_meta("stage",stage);caption.text=UI.text("Last Played:")
   var value=UI.inline_label(UI.text("Stage %d")%stage if stage>0 else UI.text("Not started"),20,true);value.name="ProgressValue";value.add_theme_color_override("font_color",Color("0b285e"));value.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;tile.add_child(value)
 resized.connect(_fit);_fit()
func _fit():
 if not is_instance_valid(_pill):return
 _pill.size=size;_pill.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
 _divider.position=Vector2(size.x*.5,(size.y-34)*.5);_divider.size=Vector2(1.5,34)
 for i in range(_groups.size()):
  var tile=_groups[i];tile.position=Vector2(i*size.x*.5,0);tile.size=Vector2(size.x*.5,size.y)
  var icon=tile.get_node("ProgressIcon");icon.position=Vector2(43,(size.y-30)*.5);icon.size=Vector2(30,30)
  var caption=tile.get_node("ProgressCaption");caption.position=Vector2(88,0 if i==0 else 2);caption.size=Vector2(tile.size.x-94,size.y if i==0 else 20)
  var value=tile.get_node_or_null("ProgressValue")
  if value:value.position=Vector2(88,21);value.size=Vector2(tile.size.x-94,30)
