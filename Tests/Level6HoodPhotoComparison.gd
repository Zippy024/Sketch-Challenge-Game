extends Node
const Model=preload("res://Levels/Level6/KitchenModel.gd")
const Mission=preload("res://Levels/Level6/Mission.gd")
const Art=preload("res://Levels/Level4/EquipmentPreview.gd")
const UI=preload("res://KitchenUI.gd")
func _ready() -> void:run.call_deferred()
func run() -> void:
 var sheet:=Image.create(1200,2520,false,Image.FORMAT_RGBA8);sheet.fill(Color("f4f9fc"))
 for variant in range(6):
  var vp:=SubViewport.new();vp.size=Vector2i(1200,420);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;add_child(vp)
  var page:=ColorRect.new();page.color=Color("f4f9fc");page.size=Vector2(1200,420);vp.add_child(page)
  for column in range(2):
   var title:=UI.label("%02d / %s"%[variant+1,"REFERENCE IMAGE" if column==0 else "IN-GAME 3D MODEL"],20,true);title.position=Vector2(20+column*600,12);title.size=Vector2(570,38);page.add_child(title)
  if variant==4:
   var note:=UI.label("Reference photo: silver / selected catalogue option: BLACK",13);note.position=Vector2(18,397);note.size=Vector2(1150,22);page.add_child(note)
  var image:=TextureRect.new();image.texture=Art.product_texture(2,variant);image.position=Vector2(15,65);image.size=Vector2(570,330);image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;page.add_child(image)
  var values:=Mission.defaults();values.layout=0;values.details=3 if variant==2 else 0
  var model:=Model.new();model.configuration=values;model.choices.assign(Mission.ITEMS);model.choices[2]="rh00%d"%(variant+1);model.choices[7]="wh0001";model.position=Vector2(610,60);model.size=Vector2(580,345);page.add_child(model)
  for frame in range(6):await get_tree().process_frame
  var canopy:MeshInstance3D=model._groups[2].get_node("MountedHoodCanopy")
  var bounds:AABB=canopy.global_transform*canopy.get_aabb();var target:Vector3=bounds.get_center()+Vector3(0,.30,0)
  model.camera.projection=Camera3D.PROJECTION_ORTHOGONAL;model.camera.size=1.30
  model.camera.look_at_from_position(target+Vector3(.85,-.40,2.8),target,Vector3.UP);model.viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  for frame in range(6):await get_tree().process_frame
  if DisplayServer.get_name()!="headless":
   await RenderingServer.frame_post_draw
   var row:=vp.get_texture().get_image();row.convert(Image.FORMAT_RGBA8)
   row.save_png("res://DesignPreviews/LV6/hood-photo-%02d.png"%(variant+1));sheet.blit_rect(row,Rect2i(0,0,1200,420),Vector2i(0,variant*420))
  vp.queue_free();await get_tree().process_frame
 if DisplayServer.get_name()!="headless":sheet.save_png("res://DesignPreviews/LV6/hood-photo-comparison.png")
 print("LEVEL6_HOOD_PHOTO_COMPARISON_RENDERED: six supplied catalogue pictures beside native installed meshes")
 get_tree().quit()
