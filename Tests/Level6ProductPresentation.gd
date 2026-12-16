extends Node
const Model=preload("res://Levels/Level6/KitchenModel.gd")
const Drawing=preload("res://Levels/Level6/TechnicalDrawing.gd")
const Profiles=preload("res://Levels/Level6/ProductProfiles.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
const Catalog=preload("res://Levels/Level4/EquipmentCatalog.gd")
const Art=preload("res://Levels/Level4/EquipmentPreview.gd")
const UI=preload("res://KitchenUI.gd")
class PlanPreview:
 extends "res://Levels/Level6/TechnicalDrawing.gd"
 func _draw() -> void:
  specification=Geometry.describe(configuration)
  draw_rect(Rect2(Vector2.ZERO,size),Color.WHITE)
  _top_view(Rect2(35,70,size.x-70,size.y-170))
func _ready() -> void:run.call_deferred()
func run() -> void:
 var sink_signatures:Array[int]=[]
 for category in [2,0,3]:
  var count:int=Catalog.CATEGORIES[category].options.size()
  var sheet:Image=Image.create(1440,400*count,false,Image.FORMAT_RGBA8);sheet.fill(Color.WHITE)
  for variant in range(count):
   var values:=Mission.defaults();values.layout=0;values.details=3 if category==2 and variant==2 else 0;values.plan=0;values.b=0
   if category==3:values.heating=1 if variant>=4 else 0;values.width=2 if variant>=6 else 1
   var choices:Array=Mission.ITEMS.duplicate();choices[category]=Catalog.CATEGORIES[category].options[variant][0]
   var vp:=SubViewport.new();vp.size=Vector2i(1440,400);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
   var page:=ColorRect.new();page.color=Color("f4f9fc");page.size=Vector2(1440,400);vp.add_child(page)
   var title:=UI.label(str(choices[category])+"  "+str(Catalog.CATEGORIES[category].options[variant][1]),18,true);title.position=Vector2(16,4);title.size=Vector2(1390,42);page.add_child(title)
   for column in range(3):
    var label:=UI.label(["SELECTION PICTURE","INSTALLED 3D","2D DRAWING"][column],15,true);label.position=Vector2(column*480+20,48);label.size=Vector2(440,32);page.add_child(label)
   var reference:=TextureRect.new();reference.texture=Art.product_texture(category,variant);reference.position=Vector2(15,85);reference.size=Vector2(440,285);reference.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;reference.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;page.add_child(reference)
   var model:=Model.new();model.configuration=values;model.choices.assign(choices);model.position=Vector2(480,80);model.size=Vector2(470,310);page.add_child(model)
   var drawing:Control=Drawing.new() if category==2 else PlanPreview.new();drawing.configuration=values;drawing.choices.assign(choices);drawing.position=Vector2(960,80);drawing.size=Vector2(470,310);page.add_child(drawing)
   for frame in range(5):await get_tree().process_frame
   var spec:Dictionary=model.specification
   var target:=Vector3.ZERO
   if category==2:
    var canopy:MeshInstance3D=model._groups[2].get_node("MountedHoodCanopy")
    var bounds:AABB=canopy.global_transform*canopy.get_aabb();target=bounds.get_center()+Vector3(0,.32,0)
    var expected:Dictionary=Profiles.hood(choices)
    assert(is_equal_approx(expected.cover_width,[.86,.86,.30,.86,.75,.42][variant]))
    if variant in [0,1,3]:
     var fascia:MeshInstance3D=model._groups[2].get_node("SmartHoodUpperFascia")
     var fb:AABB=fascia.get_aabb()
     var body:MeshInstance3D=model._groups[2].get_node("ThinHoodShallowCover" if variant==3 else "WallHoodBroadCover")
     var bb:AABB=body.get_aabb()
     assert(is_equal_approx(fascia.position.y+fb.position.y,body.position.y+bb.position.y),"Visible Smart Hood fascia must meet the canopy, not float over a narrow fan housing")
     assert(fb.size.x>bb.size.x)
     assert(model._groups[2].find_children("SmartHoodEndPanel*","MeshInstance3D",false,false).size()==2,"Both visible ends must be closed")
    if variant==4:
     var housing:MeshInstance3D=model._groups[2].get_node("BootHoodVentHousing")
     assert(is_equal_approx(housing.get_aabb().size.z,.345),"Boot upper housing must have a closed depth, not a floating sheet")
    model.camera.size=1.45
   elif category==0:
    var point:Vector2=Model.Geometry.fixture_point(spec,"sink");target=Vector3(point.x,spec.height-.05,point.y)
    var sink:Dictionary=Profiles.sink(choices)
    var mount:Vector3=model._groups[5].get_meta("mount_position")
    assert(is_equal_approx(mount.x-.75,float(sink.tap_x)),"Drawing tap hand must match the selected sink's real tap mount")
    var outline:=Profiles.sink_outline(choices,true);sink_signatures.append(hash(outline))
    model.camera.size=1.03
   else:
    var points:Array=model._groups[6].get_meta("burner_points")
    assert(points==Profiles.burner_points(choices,values,spec.appliance))
    assert(model._groups[6].get_meta("burner_count")==points.size())
    if variant in [4,5]:assert(points[2].y<0 and points[0].y>0,"Regular gas burners must use a triangular arrangement")
    if variant>=6:assert(points[0].y==points[2].y,"Wide gas burners must stay inline")
    var point:Vector2=Model.Geometry.fixture_point(spec,"stove");target=Vector3(point.x,spec.height-.05,point.y)
    model.camera.size=1.1
   model.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;model.camera.look_at_from_position(target+Vector3(.65,.45,2.4) if category==2 else target+Vector3(.12,1.5,1.25),target,Vector3.UP);model.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
   for frame in range(5):await get_tree().process_frame
   if DisplayServer.get_name()!="headless":
    await RenderingServer.frame_post_draw
    var row:Image=vp.get_texture().get_image();row.convert(Image.FORMAT_RGBA8);sheet.blit_rect(row,Rect2i(0,0,1440,400),Vector2i(0,variant*400))
    if category==2 and variant==4:row.save_png("res://DesignPreviews/LV6/boot-hood-fixed-comparison.png")
   vp.queue_free();await get_tree().process_frame
  if DisplayServer.get_name()!="headless":sheet.save_png("res://DesignPreviews/LV6/audit-%s.png"%{2:"hoods",0:"sinks",3:"cooktops"}[category])
 assert(sink_signatures.size()==6 and sink_signatures[0]!=sink_signatures[1] and sink_signatures[2]!=sink_signatures[3])
 print("LEVEL6_PRODUCT_PRESENTATION_PASS: six hood profiles, six shaped sink drawings and tap positions, eight cooker layouts")
 get_tree().quit()
