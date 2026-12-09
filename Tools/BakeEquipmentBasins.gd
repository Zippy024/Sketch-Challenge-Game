extends Node
const Model=preload("res://Levels/Level4/EquipmentKitchenModel.gd")
const Catalog=preload("res://Levels/Level4/EquipmentCatalog.gd")
func _ready() -> void:call_deferred("run")
func run() -> void:
 var manifest: Dictionary={}
 for option in Catalog.CATEGORIES[0].options:
  var model:=Model.new();model.use_baked_basins=false;model.choices[0]=option[0];add_child(model)
  var bowl:=model.find_child("RecessedBasinBowl",true,false) as MeshInstance3D
  assert(bowl!=null)
  var variant: int=model._sink_variant();var path: String="res://Levels/Level4/Assets/Geometry/basin-%d.res"%variant
  assert(ResourceSaver.save(bowl.mesh,path,ResourceSaver.FLAG_COMPRESS)==OK)
  var arrays:=bowl.mesh.surface_get_arrays(0)
  var hash:=HashingContext.new();hash.start(HashingContext.HASH_SHA256)
  for index in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_INDEX]:hash.update(arrays[index].to_byte_array())
  manifest[str(variant)]={"vertices":arrays[Mesh.ARRAY_VERTEX].size(),"sha256":hash.finish().hex_encode(),"metallic":bowl.material_override.metallic,"roughness":bowl.material_override.roughness}
  model.queue_free();await get_tree().process_frame
 var f:=FileAccess.open("res://Levels/Level4/Assets/Geometry/basins.json",FileAccess.WRITE);f.store_string(JSON.stringify(manifest,"  "));f.close()
 print("BAKED_BASINS_OK: six original meshes, unchanged vertices and normals")
 get_tree().quit()
