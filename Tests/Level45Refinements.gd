extends Node
const Model=preload("res://Levels/Level4/EquipmentKitchenModel.gd")
const Drawing=preload("res://Levels/Level5/ReasoningDrawing.gd")
const Dimensions=preload("res://Levels/Level5/DimensionMission.gd")
func _ready() -> void:call_deferred("run")
func run() -> void:
	var request=preload("res://Levels/Level4/EquipmentRequest.gd")
	for category in range(8):assert(request.variant(category)>=2)
	for variant in range(6):
		var mesh:=load("res://Levels/Level4/Assets/Geometry/basin-%d.res"%variant) as ArrayMesh
		assert(mesh!=null)
		var arrays:=mesh.surface_get_arrays(0)
		var hash:=HashingContext.new();hash.start(HashingContext.HASH_SHA256)
		for index in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_INDEX]:hash.update(arrays[index].to_byte_array())
		assert(hash.finish().hex_encode()==Model.BASIN_GEOMETRY.data[str(variant)].sha256)
		assert(arrays[Mesh.ARRAY_VERTEX].size()==Model.BASIN_GEOMETRY.data[str(variant)].vertices)
	var reference:=Drawing.guide_color(false)
	assert(reference.r==0 and reference.g==0 and reference.b==0)
	var answer:=Drawing.guide_color(true)
	assert(answer.b>answer.g and answer.g>answer.r)
	assert(Drawing.answer_paths("").is_empty())
	for key in Dimensions.KEYS:assert(not Drawing.answer_paths(key).is_empty())
	for path in Drawing.answer_paths("right_cabinet"):
		for point in path:assert(point.x>=630 and point.x<=945 and point.y>=737)
	for path in Drawing.answer_paths("left_cabinet"):
		for point in path:assert(point.x>=180 and point.x<=495 and point.y>=737)
	assert(Drawing.guide_paths("right_cabinet")[0].has(Vector2(495,100)))
	print("LEVEL45_REFINEMENTS_OK: six original-geometry hashes preserved, black reference guides and blue answer-only spans")
	get_tree().quit()
